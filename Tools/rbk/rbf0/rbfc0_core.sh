#!/bin/bash
#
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
# Author: Brad Hyslop <bhyslop@scaleinvariant.org>
#
# Recipe Bottle Foundry Core - kindle entry: the single rbfc inclusion-guard and
# kindle/sentinel, sourcing the build-host primitives (rbfcb_) and the guard-free
# body clusters (rbfcv_ vessel-resolution, rbfca_ step-assembly, rbfcg_ GAR-REST,
# rbfcp_ plumb). The readonly ZRBFC0_* constants the kindle sets are read globally
# by the clusters; the mutable z_rbfc_tool_* refs live in the kindle, populated
# downstream by zrbfca_resolve_tool_images.

set -euo pipefail

# Multiple inclusion guard (silent skip - rbfc is sourced by multiple child modules)
test -z "${ZRBFC0_SOURCED:-}" || return 0
ZRBFC0_SOURCED=1

# Build-host primitives and the guard-free body clusters; sourced here so every
# rbfc consumer reaches them unchanged.
source "${BASH_SOURCE[0]%/*}/rbfcb_host.sh" || buc_die_now "Failed to source rbfcb_host.sh"
source "${BASH_SOURCE[0]%/*}/rbfcv_resolve.sh" || buc_die_now "Failed to source rbfcv_resolve.sh"
source "${BASH_SOURCE[0]%/*}/rbfca_assembly.sh" || buc_die_now "Failed to source rbfca_assembly.sh"
source "${BASH_SOURCE[0]%/*}/rbfcg_gar.sh" || buc_die_now "Failed to source rbfcg_gar.sh"
source "${BASH_SOURCE[0]%/*}/rbfcp_plumb.sh" || buc_die_now "Failed to source rbfcp_plumb.sh"

######################################################################
# Internal Functions (zrbfc0_*)

zrbfc0_kindle() {
  test -z "${ZRBFC0_KINDLED:-}" || buc_die_now "Module rbfc already kindled"

  # Validate environment
  zburd_sentinel

  buc_log_args 'Check required GCB/GAR environment variables'
  zrbgc_sentinel

  buc_log_args 'Module Variables (ZRBFC0_*)'
  readonly ZRBFC0_GCB_API_BASE="https://cloudbuild.googleapis.com/v1"
  readonly ZRBFC0_GAR_API_BASE="https://artifactregistry.googleapis.com/v1"
  readonly ZRBFC0_CLOUD_QUERY_BASE="https://console.cloud.google.com/cloud-build/builds"

  readonly ZRBFC0_GCB_PROJECT_BUILDS_URL="${ZRBFC0_GCB_API_BASE}/projects/${RBGD_GCB_PROJECT_ID}/locations/${RBGD_GCB_REGION}/builds"
  readonly ZRBFC0_GAR_PACKAGE_BASE="projects/${RBGD_GAR_PROJECT_ID}/locations/${RBGD_GAR_LOCATION}/repositories/${RBDC_GAR_REPOSITORY}"

  buc_log_args 'Trigger dispatch endpoints'
  readonly ZRBFC0_TRIGGERS_URL="${RBGC_API_ROOT_CLOUDBUILD}${RBGC_CLOUDBUILD_V1}/projects/${RBDC_DEPOT_PROJECT_ID}/locations/${RBGD_GCB_REGION}/triggers"

  buc_log_args 'Registry API endpoints'
  readonly ZRBFC0_REGISTRY_HOST="${RBGD_GAR_LOCATION}${RBGC_GAR_HOST_SUFFIX}"
  readonly ZRBFC0_REGISTRY_PATH="${RBGD_GAR_PROJECT_ID}/${RBDC_GAR_REPOSITORY}"
  readonly ZRBFC0_REGISTRY_API_BASE="https://${ZRBFC0_REGISTRY_HOST}/v2/${ZRBFC0_REGISTRY_PATH}"

  buc_log_args 'Media types for registry operations'
  readonly ZRBFC0_ACCEPT_MANIFEST_MTYPES="application/vnd.docker.distribution.manifest.v2+json,application/vnd.docker.distribution.manifest.list.v2+json,application/vnd.oci.image.index.v1+json,application/vnd.oci.image.manifest.v1+json"

  buc_log_args 'Define build polling files'
  readonly ZRBFC0_BUILD_ID_FILE="${BURD_TEMP_DIR}/rbfc_build_id.txt"
  readonly ZRBFC0_BUILD_STATUS_FILE="${BURD_TEMP_DIR}/rbfc_build_status.json"
  readonly ZRBFC0_BUILD_START_FILE="${BURD_TEMP_DIR}/rbfc_build_start.txt"
  readonly ZRBFC0_BUILD_FINISH_FILE="${BURD_TEMP_DIR}/rbfc_build_finish.txt"

  buc_log_args 'Per-poll-attempt temp file prefixes (suffixed by poll counter for forensics)'
  readonly ZRBFC0_POLL_RESPONSE_PREFIX="${BURD_TEMP_DIR}/rbfc_poll_response_"
  readonly ZRBFC0_POLL_CODE_PREFIX="${BURD_TEMP_DIR}/rbfc_poll_code_"
  readonly ZRBFC0_POLL_STDERR_PREFIX="${BURD_TEMP_DIR}/rbfc_poll_stderr_"
  readonly ZRBFC0_POLL_ERR_CHECK_PREFIX="${BURD_TEMP_DIR}/rbfc_poll_err_check_"
  readonly ZRBFC0_POLL_STATUS_PREFIX="${BURD_TEMP_DIR}/rbfc_poll_status_"

  buc_log_args 'Define git info file (used by stitch)'
  readonly ZRBFC0_GIT_INFO_FILE="${BURD_TEMP_DIR}/rbfc_git_info.json"

  buc_log_args 'Define git metadata files (shared across about/mirror submissions)'
  readonly ZRBFC0_GIT_PREFIX="${BURD_TEMP_DIR}/rbfc_git_"
  readonly ZRBFC0_GIT_COMMIT_FILE="${ZRBFC0_GIT_PREFIX}commit.txt"
  readonly ZRBFC0_GIT_BRANCH_FILE="${ZRBFC0_GIT_PREFIX}branch.txt"
  readonly ZRBFC0_GIT_REPO_FILE="${ZRBFC0_GIT_PREFIX}repo.txt"

  buc_log_args 'Vessel-related files'
  readonly ZRBFC0_VESSEL_SIGIL_FILE="${BURD_TEMP_DIR}/rbfc_vessel_sigil.txt"
  readonly ZRBFC0_VESSEL_RESOLVED_DIR_FILE="${BURD_TEMP_DIR}/rbfc_vessel_resolved_dir.txt"

  buc_log_args 'Define output files (BURD_OUTPUT_DIR — persists after dispatch)'
  readonly ZRBFC0_OUTPUT_VESSEL_DIR="${BURD_OUTPUT_DIR}/rbfc_vessel_dir.txt"

  buc_log_args 'Scratch file for sequential temp-file patterns'
  readonly ZRBFC0_SCRATCH_FILE="${BURD_TEMP_DIR}/rbfc_scratch.txt"
  readonly ZRBFC0_PLUMB_PREFIX="${BURD_TEMP_DIR}/plumb"

  buc_log_args 'GAR package enumeration output (zrbfcg_list_packages_capture)'
  readonly ZRBFC0_PACKAGE_LIST_FILE="${BURD_TEMP_DIR}/rbfc_package_list.txt"

  buc_log_args 'Step script directories (used by shared about/vouch/preflight assembly)'
  local z_self_dir="${BASH_SOURCE[0]%/*}"
  readonly ZRBFC0_RBGJA_STEPS_DIR="${z_self_dir}/../rbgja0"
  test -d "${ZRBFC0_RBGJA_STEPS_DIR}" || buc_die_now "RBGJA steps directory not found: ${ZRBFC0_RBGJA_STEPS_DIR}"
  readonly ZRBFC0_RBGJV_STEPS_DIR="${z_self_dir}/../rbgjv0"
  test -d "${ZRBFC0_RBGJV_STEPS_DIR}" || buc_die_now "RBGJV steps directory not found: ${ZRBFC0_RBGJV_STEPS_DIR}"
  readonly ZRBFC0_RBGJR_STEPS_DIR="${z_self_dir}/../rbgjr0"
  test -d "${ZRBFC0_RBGJR_STEPS_DIR}" || buc_die_now "RBGJR steps directory not found: ${ZRBFC0_RBGJR_STEPS_DIR}"

  buc_log_args 'Shared cloud-step snippet library (zrbfcb_expand_includes #@rbgjs_include)'
  readonly ZRBFC0_RBGJS_SNIPPETS_DIR="${z_self_dir}/../rbgjs0"
  test -d "${ZRBFC0_RBGJS_SNIPPETS_DIR}" || buc_die_now "RBGJS snippets directory not found: ${ZRBFC0_RBGJS_SNIPPETS_DIR}"

  buc_log_args 'Tool image refs — mutable kindle state, populated by zrbfca_resolve_tool_images'
  z_rbfc_tool_gcloud=""
  z_rbfc_tool_docker=""
  z_rbfc_tool_alpine=""
  z_rbfc_tool_syft=""
  z_rbfc_tool_binfmt=""
  z_rbfc_tool_buildkit=""
  z_rbfc_tool_gcrane=""

  # Foundry build LRO poll policy — host-side wait_build_completion governance,
  # two bounded clocks. CEILING_QUEUE is a shared budget for the pre-WORKING
  # queue phase (PENDING/QUEUED polls before the worker pool starts the build);
  # each per-kind *_CEILING bounds execution only, counted from the first
  # WORKING. Worst-case wall clock = (QUEUE + kind ceiling) × INTERVAL_SEC.
  # Splitting the clocks keeps a queue burst (pool-capacity weather, not our
  # build) from eating the execution budget. RETRY_TOLERANCE absorbs transient
  # curl/empty-response glitches before declaring the poll fatal. Distinct from
  # the pool-build policy in rbgp (ZRBGP_POOL_BUILD_POLL_*) — foundry builds
  # carry user payload; pool builds are diagnostic.
  readonly ZRBFC0_BUILD_POLL_INTERVAL_SEC=5
  readonly ZRBFC0_BUILD_POLL_RETRY_TOLERANCE=3
  readonly ZRBFC0_BUILD_POLL_CEILING_QUEUE=180
  readonly ZRBFC0_BUILD_POLL_CEILING_CAPTURE_HEAVY=120
  readonly ZRBFC0_BUILD_POLL_CEILING_CAPTURE_LIGHT=50
  readonly ZRBFC0_BUILD_POLL_CEILING_CONJURE=960
  readonly ZRBFC0_BUILD_POLL_CEILING_MIRROR=100
  readonly ZRBFC0_BUILD_POLL_CEILING_ABOUT_VOUCH=100
  readonly ZRBFC0_BUILD_POLL_CEILING_ABOUT=50
  readonly ZRBFC0_BUILD_POLL_CEILING_VOUCH=150  # large multi-arch annex vouch runs ~8min; 50 (~4min) false-timed-out even on GCB success
  # Mid-flight re-don cadence: the poll re-dons the director mantle every
  # this-many polls, so the held token never ages past the mantle's ~60-minute
  # generateAccessToken ceiling. 360 polls × 5 s = 30 min — 2× margin under
  # the ceiling; the worst-case conjure budget (QUEUE 180 + CONJURE 960 polls
  # ≈ 95 min) spans ~3 re-dons.
  # Test seam: RBCC_tweak_redon_cadence.
  readonly ZRBFC0_BUILD_POLL_REDON_CADENCE=360
  # Cloud-dispatched tool-plane delete (banish/abjure). The host waits for one
  # build that loops the package list in-pool (one build per abjure, never per
  # package), each package a convergence loop (rbgjl06: fire deletes, poll the
  # package GET to 404); generous so a multi-package hallmark abjure clears
  # within the budget.
  readonly ZRBFC0_BUILD_POLL_CEILING_DELETE=600

  # Digest-pinned bootstrap builder for the cloud-dispatched delete step (RBr_p7c).
  # The step's needs are frozen (python3 + urllib + json), so refresh the digest
  # deliberately as a reviewed one-line change (digest of
  # gcr.io/cloud-builders/gcloud:latest, resolved 2026-06-10). rbfc-level (not
  # ZRBLD0_) because the delete body rbldd_ runs in both the rbld and rbfl processes
  # and both kindle rbfc.
  readonly ZRBFC0_DELETE_BUILDER="gcr.io/cloud-builders/gcloud@sha256:8da9de84573d9a2ab150fd10a1ed38fdb27065f8020bcfe1cb49f8456db42ced"

  readonly ZRBFC0_KINDLED=1
}

zrbfc0_sentinel() {
  test "${ZRBFC0_KINDLED:-}" = "1" || buc_die_now "Module rbfc not kindled - call zrbfc0_kindle first"
}

# eof
