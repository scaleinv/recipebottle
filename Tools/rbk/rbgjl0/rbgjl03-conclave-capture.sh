#!/bin/bash
# Copyright 2026 Scale Invariant, Inc.
# SPDX-License-Identifier: Apache-2.0
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
# RBGJL Step 03: Conclave the build-tool cohort into a Lode (capture) via gcrane
# Builder: gcr.io/go-containerregistry/gcrane:debug (Google-hosted, always pullable —
#          conclave captures the reliquary tools themselves, so it cannot bootstrap
#          from a reliquary; gcrane authenticates GAR ambiently via its google.Keychain
#          -> ADC -> the GCE metadata server as the Mason SA, no explicit login. The
#          :debug variant carries /busybox/sh for the orchestration)
# Substitutions: _RBGL_GAR_HOST, _RBGL_GAR_PATH, _RBGL_LODES_ROOT, _RBGL_LODE_STAMP,
#                _RBGL_TAG_SPRUE, _RBGL_TRUST_GRADE, _RBGL_VOUCH_SCHEMA,
#                _RBGL_ACQUIRED_BY
#
# Pull each build-tool image from upstream, tag it into ONE GAR package
# rbi_ld/<stamp> under the clean member tag :rbi_<tool>, and push. Author the
# batch provenance envelope (members[] one per tool — the cardinality axis) and
# stage it for step 02 (the :rbi_vouch artifact) and for the host capture-file via
# /builder/outputs/output. Single-platform (linux/amd64) — tool images run on amd64
# workers, as GCB steps or as the container a step's buildx builder runs; gcrane cp
# --platform linux/amd64 copies just the amd64
# manifest registry->registry (daemonless — no docker daemon, no pull/tag/push).
#
# Package shape:  <host>/<path>/<LODES_ROOT>/<stamp>     (one package = one Lode)
# Member tags on that package, each a distinct tool manifest:
#   :<TAG_SPRUE><tool>   e.g. rbi_gcloud, rbi_gcrane   (clean scheme — no digest layer)
# The :rbi_vouch tag is a separate manifest pushed by step 02.

set -euo pipefail
echo "=== Conclave build-tool cohort into a Lode ==="

STAMP="${_RBGL_LODE_STAMP}"
test -n "${STAMP}" || { echo "FATAL: _RBGL_LODE_STAMP missing" >&2; exit 1; }

PKG="${_RBGL_GAR_HOST}/${_RBGL_GAR_PATH}/${_RBGL_LODES_ROOT}/${STAMP}"
echo "Lode package: ${PKG}"

# Tool image cohort (short-name|upstream-ref) — the authoritative co-versioned set
# for GCB step execution, buildkit being the image every step's buildx builder runs.
# gcloud, docker, and gcrane are Google-hosted (gcr.io); the rest are third-party. gcrane
# rides the :debug variant so the resolved cohort member keeps the /busybox/sh shell
# its capture steps need.
# The cohort is the word list of the `for SPEC in` loop below — this step runs
# under /busybox/sh (gcrane:debug's only shell), which has no bash arrays, so the
# cohort cannot be expressed as a bash `MANIFEST=( … )` array; a `for` over quoted
# `|`-split words is the POSIX form.

# Acquisition moment, attested once for the whole cohort.
ACQUIRED_AT=$(date -u +%Y-%m-%dT%H:%M:%SZ)

# Bounded retry around each member's registry calls. GAR's upload endpoint has been
# seen answering every blob PATCH 503 for ~90s, outlasting gcrane's own internal
# retry, then recovering: the same fresh large-layer upload succeeded in seconds on
# the next build. Both wrapped calls are idempotent under retry (CBi_103) — a re-run
# cp skips blobs already standing and re-tags the same digest, and digest only reads.
# Three attempts with linear backoff keep a member's worst case near five minutes,
# inside the host's capture-heavy poll ceiling. gcrane's --jobs is not lowered: it
# bounds only a --recursive copy, never a single image's layer uploads.
RETRY_ATTEMPTS=3
RETRY_BACKOFF_SEC=20

# zrbgjl_retry LABEL CMD [ARG...] — run CMD, re-running a failure until
# RETRY_ATTEMPTS have been spent; returns CMD's last exit status. CMD's stdout
# passes through from every attempt, failed ones included, so a value CMD yields
# is read from a file each attempt truncates (zrbgjl_digest_to), never captured
# around zrbgjl_retry.
zrbgjl_retry() {
  test "$#" -ge 2 || { echo "FATAL: zrbgjl_retry needs a label and a command" >&2; exit 1; }
  z_label="$1"
  shift
  z_attempt=1
  while :; do
    z_rc=0
    "$@" || z_rc=$?
    test "${z_rc}" -ne 0 || return 0
    test "${z_attempt}" -lt "${RETRY_ATTEMPTS}" || return "${z_rc}"
    z_wait=$((RETRY_BACKOFF_SEC * z_attempt))
    echo "${z_label}: attempt ${z_attempt}/${RETRY_ATTEMPTS} failed (exit ${z_rc}); retrying in ${z_wait}s" >&2
    sleep "${z_wait}" || { echo "FATAL: ${z_label}: backoff sleep failed" >&2; exit 1; }
    z_attempt=$((z_attempt + 1))
  done
}

# zrbgjl_digest_to REF FILE — one gcrane digest attempt, its stdout truncating FILE.
zrbgjl_digest_to() {
  gcrane digest "$1" > "$2"
}

# Accumulate the envelope members[] as we capture (one element per tool). No jq
# dependency — values are controlled (tool name, upstream ref, hex digest, SA
# email, build id, ISO timestamp); none can carry a literal quote.
MEMBERS=''
MFIRST=true

for SPEC in \
  'gcloud|gcr.io/cloud-builders/gcloud:latest' \
  'docker|gcr.io/cloud-builders/docker:latest' \
  'alpine|docker.io/library/alpine:latest' \
  'syft|docker.io/anchore/syft:latest' \
  'binfmt|docker.io/tonistiigi/binfmt:latest' \
  'buildkit|docker.io/moby/buildkit:buildx-stable-1' \
  'gcrane|gcr.io/go-containerregistry/gcrane:debug' \
; do
  NAME="${SPEC%%|*}"
  UPSTREAM="${SPEC#*|}"
  test -n "${NAME}" || continue
  MEMBER_TAG="${_RBGL_TAG_SPRUE}${NAME}"
  DEST="${PKG}:${MEMBER_TAG}"

  echo "--- ${NAME}: ${UPSTREAM} -> ${DEST} ---"

  # gcrane cp copies registry->registry by digest, daemonless (no docker pull/tag/push).
  # --platform linux/amd64 flattens a multi-arch upstream to the SINGLE amd64 manifest.
  # This is conclave-ONLY and must not leak to other Lode kinds (bole/wsl keep full-
  # fidelity capture): the reliquary cohort is consumed solely on amd64 workers, as GCB
  # step images or as the container a buildx builder runs, so the other platforms are
  # dead bytes — and a full multi-arch index
  # makes the Lode package a parent-index/child-manifest web, where GAR refuses to
  # delete a child while its parent index exists (FAILED_PRECONDITION, "referenced by
  # parent manifests") and a single packages.delete removes nothing — banish then
  # needs multiple convergence rounds instead of one.
  zrbgjl_retry "gcrane cp ${NAME}" gcrane --platform linux/amd64 cp "${UPSTREAM}" "${DEST}" \
    || { echo "FATAL: gcrane cp failed for ${UPSTREAM} -> ${DEST} after ${RETRY_ATTEMPTS} attempts" >&2; exit 1; }

  # Record the upstream manifest-list digest for the envelope. gcrane digest (no
  # --platform) streams the tag's stored index digest (sha256:...) — the same canonical
  # value docker's RepoDigests reported, unchanged by the single-platform copy above, so
  # recorded digests stay identical to the pre-eviction docker path. CBb_101 applies.
  DIGEST_FILE="/workspace/conclave_digest_${NAME}.txt"
  zrbgjl_retry "gcrane digest ${NAME}" zrbgjl_digest_to "${UPSTREAM}" "${DIGEST_FILE}" \
    || { echo "FATAL: gcrane digest failed for ${UPSTREAM} after ${RETRY_ATTEMPTS} attempts" >&2; exit 1; }
  DIGEST=$(cat "${DIGEST_FILE}") \
    || { echo "FATAL: cannot read ${DIGEST_FILE}" >&2; exit 1; }
  test -n "${DIGEST}" || { echo "FATAL: empty digest for ${UPSTREAM}" >&2; exit 1; }

  echo "${NAME} captured: ${DEST} (${DIGEST})"

  if [ "${MFIRST}" = "true" ]; then MFIRST=false; else MEMBERS="${MEMBERS},"; fi
  MEMBERS="${MEMBERS}{"
  MEMBERS="${MEMBERS}\"rblv_name\":\"${MEMBER_TAG}\","
  MEMBERS="${MEMBERS}\"rblv_origin\":\"${UPSTREAM}\","
  MEMBERS="${MEMBERS}\"rblv_digest\":\"${DIGEST}\","
  MEMBERS="${MEMBERS}\"rblv_verification\":\"oci-digest\","
  MEMBERS="${MEMBERS}\"rblv_tags\":[\"${MEMBER_TAG}\"]"
  MEMBERS="${MEMBERS}}"
done

# Author the batch provenance envelope (identical content lands in :rbi_vouch and
# the host capture-file). rblv_members[] is the cardinality axis — N for the reliquary
# cohort, where bole carries 1.
ENVELOPE='{'
ENVELOPE="${ENVELOPE}\"rblv_schema\":\"${_RBGL_VOUCH_SCHEMA}\","
ENVELOPE="${ENVELOPE}\"rblv_kind\":\"reliquary\","
ENVELOPE="${ENVELOPE}\"rblv_lode\":\"${STAMP}\","
ENVELOPE="${ENVELOPE}\"rblv_acquired_at\":\"${ACQUIRED_AT}\","
ENVELOPE="${ENVELOPE}\"rblv_acquired_by\":\"${_RBGL_ACQUIRED_BY}\","
ENVELOPE="${ENVELOPE}\"rblv_capture_build\":\"${BUILD_ID:-}\","
ENVELOPE="${ENVELOPE}\"rblv_trust_grade\":\"${_RBGL_TRUST_GRADE}\","
ENVELOPE="${ENVELOPE}\"rblv_signature\":null,"
ENVELOPE="${ENVELOPE}\"rblv_members\":[${MEMBERS}]}"

# Stage the envelope for step 02 (pushes it as the :rbi_vouch artifact). The
# stamps file is the step-02 contract; conclave produces exactly one Lode.
printf '%s' "${ENVELOPE}" > "/workspace/lode_${STAMP}_vouch.json"
: > /workspace/lode_stamps.txt
echo "${STAMP}" >> /workspace/lode_stamps.txt

# Host-facing result (the capture-file carries the same envelope). One slot —
# conclave produces exactly one Lode (RBGC_RELIQUARY_TOOL_* / RBGC_LODE_TAG_SPRUE).
RESULT="{\"rbls_slot_1\":{\"rbls_stamp\":\"${STAMP}\",\"rbls_vouch\":${ENVELOPE}}}"

echo "=== Writing capture results ==="
echo "${RESULT}"

# Write to buildStepOutputs channel (host extracts the touchmark -> capture-file).
mkdir -p /builder/outputs
printf '%s' "${RESULT}" > /builder/outputs/output

echo "=== Conclave capture step complete ==="
