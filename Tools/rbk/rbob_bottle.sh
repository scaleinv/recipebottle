#!/bin/bash
#
# Copyright 2025 Scale Invariant, Inc.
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
# RBOB - Recipe Bottle Orchestration Bottle
# Container lifecycle management via Docker Compose
#
# Requires: buc_command.sh sourced
# Requires: rbrn_regime.sh sourced
# Requires: rbrr_regime.sh sourced
# Requires: rbrd_regime.sh sourced

set -euo pipefail

# Multiple inclusion detection
test -z "${ZRBOB_SOURCED:-}" || buc_die_now "Module rbob multiply sourced - check sourcing hierarchy"
ZRBOB_SOURCED=1


######################################################################
# Compose-env Validation

# The nameplate is read by two readers: by bash, as its regime kindles for this
# door, and by compose, from its --env-file, for interpolation and for the values
# the containers receive. Refuse the shapes where the two readers would disagree:
# a quote, and a ${VAR} reference, which compose expands. Fields compose never
# reads (e.g., RBRN_DESCRIPTION) are exempt.
zrbob_validate_compose_env() {
  # Explicit list of compose-consumed field names (the nameplate↔compose contract)
  local z_compose_fields=(
    "RBRN_MONIKER"
    "RBRN_RUNTIME"
    "RBRN_SENTRY_VESSEL"
    "RBRN_BOTTLE_VESSEL"
    "RBRN_SENTRY_HALLMARK"
    "RBRN_BOTTLE_HALLMARK"
    "RBRN_ENTRY_MODE"
    "RBRN_ENTRY_PORT_WORKSTATION"
    "RBRN_ENTRY_PORT_ENCLAVE"
    "RBRN_ENCLAVE_BASE_IP"
    "RBRN_ENCLAVE_NETMASK"
    "RBRN_ENCLAVE_SENTRY_IP"
    "RBRN_ENCLAVE_BOTTLE_IP"
    "RBRN_UPLINK_PORT_MIN"
    "RBRN_UPLINK_DNS_MODE"
    "RBRN_UPLINK_ACCESS_MODE"
    "RBRN_UPLINK_ALLOWED_CIDRS"
    "RBRN_UPLINK_ALLOWED_DOMAINS"
  )

  local -r z_name_lead="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz_"
  local z_field=""
  for z_field in "${z_compose_fields[@]}"; do
    [[ "${z_field}" =~ ^[${z_name_lead}][${z_name_lead}0123456789]*$ ]] \
      || buc_die_now "Invalid variable name: ${z_field}"
    local z_value="${!z_field:-}"
    # Refuse quotes: bash and compose read the nameplate under different quoting rules
    case "${z_value}" in
      *\"*|*\'*)
        buc_die_now "Compose compatibility: ${z_field} contains a quote — bash reads this nameplate value for this door and compose reads the same nameplate from its --env-file under its own quoting rules, so the value the containers receive could differ from the one this door holds"
        ;;
    esac
    # Check for ${VAR} references (compose interpolates them)
    case "${z_value}" in
      *'${'*)
        buc_die_now "Compose compatibility: ${z_field} contains a \${VAR} reference — bash reads this nameplate value literally for this door and compose interpolates the same nameplate from its --env-file, so the value the containers receive could differ from the one this door holds"
        ;;
    esac
  done
}

######################################################################
# Kindle and Sentinel

zrbob_kindle() {
  test -z "${ZRBOB_KINDLED:-}" || buc_die_now "Module rbob already kindled"

  # Verify RBRN regime is kindled (provides nameplate config)
  zrbrn_sentinel

  # Validate compose-consumed fields before proceeding
  zrbob_validate_compose_env

  # Verify RBRR regime is kindled (provides repo config like DNS_SERVER)
  zrbrr_sentinel

  # Runtime command (docker or podman)
  case "${RBRN_RUNTIME}" in
    docker) readonly ZRBOB_RUNTIME="docker" ;;
    podman) readonly ZRBOB_RUNTIME="podman" ;;
    *) buc_die_now "Unknown RBRN_RUNTIME: ${RBRN_RUNTIME}" ;;
  esac

  # Compose project identity for this nameplate. The runtime-prefixed moniker
  # is the authoritative project name compose labels containers and networks
  # under; every -p invocation and every container/network name derives from it.
  readonly ZRBOB_PROJECT="${RBRR_RUNTIME_PREFIX}${RBRN_MONIKER}"

  # Provenance: the charging working tree's root path — derived, never
  # declared. The launcher pins the working directory to the repo root, and
  # pwd -P canonicalizes symlinks so equality comparisons are stable. Stamped
  # onto every container as the RBCC_label_provenance label (via the codicil
  # below) and read back by the charge/quench provenance gates.
  local z_provenance=""
  z_provenance=$(pwd -P) || buc_die_now "Cannot resolve working tree root for provenance"
  readonly ZRBOB_PROVENANCE="${z_provenance}"

  # Temp-file prefix for the currency gate; the gate appends its discriminator.
  readonly ZRBOB_CURRENCY_PREFIX="${BURD_TEMP_DIR}/zrbob_currency_"

  # Container names (for connect and info commands)
  readonly ZRBOB_SENTRY="${ZRBOB_PROJECT}-${RBCC_container_sentry}"
  readonly ZRBOB_PENTACLE="${ZRBOB_PROJECT}-${RBCC_container_pentacle}"
  readonly ZRBOB_BOTTLE="${ZRBOB_PROJECT}-${RBCC_container_bottle}"

  # Network name (compose names as {project}_{network}; used by observe and info)
  readonly ZRBOB_NETWORK="${ZRBOB_PROJECT}_enclave"

  # Base compose file and the compose-quoting probe are kit machinery, not
  # consumer config — they live with the kit (RBCC_kit_dir), not in moorings.
  readonly ZRBOB_COMPOSE_BASE="${RBCC_kit_dir}/rbob_compose.yml"
  test -f "${ZRBOB_COMPOSE_BASE}" || buc_die_now "Base compose file not found: ${ZRBOB_COMPOSE_BASE}"

  readonly ZRBOB_COMPOSE_FRAGMENT="${RBCC_moorings_dir}/${RBCC_nameplate_sprue}${RBRN_MONIKER}/rbnnh_compose.yml"
  # Fragment is optional — existence checked at compose invocation time

  readonly ZRBOB_ENVOI="${RBCC_moorings_dir}/${RBCC_nameplate_sprue}${RBRN_MONIKER}/rbnnh_envoi.sh"
  # Envoi is optional — checked in the charge preflight, run through bash at the charge tail

  # Env file paths (for compose --env-file: YAML interpolation + container env forwarding)
  readonly ZRBOB_ENV_RBRR="${RBCC_rbrr_file}"
  readonly ZRBOB_ENV_RBJE="${RBCC_kit_dir}/rbje_compose_probe.env"
  readonly ZRBOB_ENV_RBRN="${RBCC_moorings_dir}/${RBCC_nameplate_sprue}${RBRN_MONIKER}/${RBCC_rbrn_file}"

  # Per-vessel image refs (computed once; used by compose via the codicil
  # below, by charge preflight, and by auto-summon). A kludge hallmark
  # lives in the local kludge namespace — no depot identity in its ref —
  # while an ordained hallmark resolves into the depot's GAR repository. The
  # GAR base composes from RBRD-derived strings that may be unenforced here;
  # it is consumed only when a hallmark is ordained, which is exactly when
  # the furnish gate has enforced RBRD (rbob_cli differential enforce).
  local z_gar_base="${RBGD_GAR_LOCATION}${RBGC_GAR_HOST_SUFFIX}/${RBGD_GAR_PROJECT_ID}/${RBDC_GAR_REPOSITORY}"
  local z_sentry_base="${z_gar_base}"
  if zrbob_hallmark_is_kludge_predicate "${RBRN_SENTRY_HALLMARK}"; then
    z_sentry_base="${RBGC_KLUDGE_REGISTRY_ROOT}"
  fi
  local z_bottle_base="${z_gar_base}"
  if zrbob_hallmark_is_kludge_predicate "${RBRN_BOTTLE_HALLMARK}"; then
    z_bottle_base="${RBGC_KLUDGE_REGISTRY_ROOT}"
  fi
  readonly ZRBOB_SENTRY_IMAGE="${z_sentry_base}/${RBGL_HALLMARKS_ROOT}/${RBRN_SENTRY_HALLMARK}/${RBGC_ARK_BASENAME_IMAGE}:${RBRN_SENTRY_HALLMARK}"
  readonly ZRBOB_BOTTLE_IMAGE="${z_bottle_base}/${RBGL_HALLMARKS_ROOT}/${RBRN_BOTTLE_HALLMARK}/${RBGC_ARK_BASENAME_IMAGE}:${RBRN_BOTTLE_HALLMARK}"

  # Vouch references (local presence verified on every start)
  readonly ZRBOB_SENTRY_VOUCH="${z_sentry_base}/${RBGL_HALLMARKS_ROOT}/${RBRN_SENTRY_HALLMARK}/${RBGC_ARK_BASENAME_VOUCH}:${RBRN_SENTRY_HALLMARK}"
  readonly ZRBOB_BOTTLE_VOUCH="${z_bottle_base}/${RBGL_HALLMARKS_ROOT}/${RBRN_BOTTLE_HALLMARK}/${RBGC_ARK_BASENAME_VOUCH}:${RBRN_BOTTLE_HALLMARK}"

  # Host UID/GID for bind-mount ownership alignment.
  # The person running charge IS the host identity — no configuration needed.
  local -r z_host_uid="${EUID}"
  local -r z_host_gid="${GROUPS[0]}"
  test -n "${z_host_uid}" || buc_die_now "Failed to determine host UID"
  test -n "${z_host_gid}" || buc_die_now "Failed to determine host GID"

  # Load bottle vessel user for compose and SSH (optional — empty means image default)
  local z_bottle_rbrv="${RBRR_VESSEL_DIR}/${RBRN_BOTTLE_VESSEL}/${RBCC_rbrv_file}"
  local z_bottle_user=""
  if test -f "${z_bottle_rbrv}"; then
    local z_rbrv_line=""
    while IFS= read -r z_rbrv_line || test -n "${z_rbrv_line}"; do
      case "${z_rbrv_line}" in
        RBRV_USER=*)
          z_bottle_user="${z_rbrv_line}"
          break
          ;;
      esac
    done < "${z_bottle_rbrv}"
    z_bottle_user="${z_bottle_user#*=}"
    z_bottle_user="${z_bottle_user%%=*}"
  fi
  readonly ZRBOB_BOTTLE_USER="${z_bottle_user}"

  # The codicil (rbscc_codicil): the values only this kindle derives, handed to
  # compose as an env file beside the regime files. Compose takes every value it
  # interpolates or forwards bare from those files, and this process exports
  # none of them. An empty vessel user is written empty: the image's default.
  local -r z_codicil="${BURD_TEMP_DIR}/rbscc_codicil.env"
  printf 'RBOB_SENTRY_IMAGE=%s\nRBOB_BOTTLE_IMAGE=%s\nRBOB_CHARGE_PROVENANCE=%s\nRBRV_USER=%s\nRBOB_HOST_UID=%s\nRBOB_HOST_GID=%s\n' \
    "${ZRBOB_SENTRY_IMAGE}" "${ZRBOB_BOTTLE_IMAGE}" "${ZRBOB_PROVENANCE}" \
    "${ZRBOB_BOTTLE_USER}" "${z_host_uid}" "${z_host_gid}" > "${z_codicil}" \
    || buc_die_now "Failed to write compose env file: ${z_codicil}"
  readonly ZRBOB_ENV_CODICIL="${z_codicil}"

  readonly ZRBOB_KINDLED=1
}

zrbob_sentinel() {
  test "${ZRBOB_KINDLED:-}" = "1" || buc_die_now "Module rbob not kindled - call zrbob_kindle first"
}

######################################################################
# Compose Command Helper

# Build and execute a compose command with standard args
# Usage: zrbob_compose <compose_subcommand> [args...]
zrbob_compose() {
  zrbob_sentinel

  # Under Cygwin the runtime is Windows-native docker; the compose CLI opens
  # -f / --env-file / --project-directory as Windows paths, so a /cygdrive
  # absolute is misread ("does not exist") exactly as docker build/cp were.
  # Normalize every path arg to drive-letter form first; off Cygwin each
  # capture is identity. Pinning --project-directory to the native form
  # additionally makes compose resolve the fragment's relative volume mounts to
  # Windows-native paths — what Docker Desktop's WSL2 backend needs to bind-mount.
  local z_native_projdir=""
  z_native_projdir=$(buc_native_path_capture "${RBCC_moorings_dir}") \
    || buc_die_now "Cannot normalize compose --project-directory: ${RBCC_moorings_dir}"
  local z_native_rbrr=""
  z_native_rbrr=$(buc_native_path_capture "${ZRBOB_ENV_RBRR}") \
    || buc_die_now "Cannot normalize compose --env-file (RBRR): ${ZRBOB_ENV_RBRR}"
  local z_native_codicil=""
  z_native_codicil=$(buc_native_path_capture "${ZRBOB_ENV_CODICIL}") \
    || buc_die_now "Cannot normalize compose --env-file: ${ZRBOB_ENV_CODICIL}"
  local z_native_rbje=""
  z_native_rbje=$(buc_native_path_capture "${ZRBOB_ENV_RBJE}") \
    || buc_die_now "Cannot normalize compose --env-file (RBJE): ${ZRBOB_ENV_RBJE}"
  local z_native_rbrn=""
  z_native_rbrn=$(buc_native_path_capture "${ZRBOB_ENV_RBRN}") \
    || buc_die_now "Cannot normalize compose --env-file (RBRN): ${ZRBOB_ENV_RBRN}"
  local z_native_base=""
  z_native_base=$(buc_native_path_capture "${ZRBOB_COMPOSE_BASE}") \
    || buc_die_now "Cannot normalize compose -f base: ${ZRBOB_COMPOSE_BASE}"

  local z_args=()
  z_args+=("compose")
  # Pin the project directory to the moorings (consumer-config) root. Compose
  # otherwise derives it from the first -f file's location — and the base
  # compose now lives with the kit (Tools/rbk), not in moorings. Nameplate
  # fragment (rbnnh_compose.yml) relative paths — env_file, volume mounts —
  # are authored relative to this root, so it must be set explicitly. CLI
  # --env-file paths resolve against CWD (repo root) and are unaffected.
  z_args+=("--project-directory" "${z_native_projdir}")
  z_args+=("--env-file" "${z_native_rbrr}")
  z_args+=("--env-file" "${z_native_codicil}")
  z_args+=("--env-file" "${z_native_rbje}")
  z_args+=("--env-file" "${z_native_rbrn}")
  z_args+=("-f" "${z_native_base}")

  # Include nameplate fragment if it exists (existence checked on the POSIX
  # path; the normalized native form is what compose receives)
  if test -f "${ZRBOB_COMPOSE_FRAGMENT}"; then
    local z_native_fragment=""
    z_native_fragment=$(buc_native_path_capture "${ZRBOB_COMPOSE_FRAGMENT}") \
      || buc_die_now "Cannot normalize compose -f fragment: ${ZRBOB_COMPOSE_FRAGMENT}"
    z_args+=("-f" "${z_native_fragment}")
  fi

  z_args+=("-p" "${ZRBOB_PROJECT}")
  z_args+=("$@")

  buc_log_args "${ZRBOB_RUNTIME} ${z_args[*]}"
  local z_compose_status=0
  "${ZRBOB_RUNTIME}" "${z_args[@]}" || z_compose_status=$?
  test "${z_compose_status}" -eq 0 \
    || buc_die_now "${ZRBOB_RUNTIME} compose $* failed (status ${z_compose_status})"
}

######################################################################
# Auto-Summon Helpers

# Discriminate kludge hallmarks (local-only, no GAR presence) from conjure /
# annex / graft hallmarks. Used by charge preflight to redirect the diagnostic
# away from the summon path, which is guaranteed to fail for kludge stamps.
zrbob_hallmark_is_kludge_predicate() {
  case "${1}" in
    "${RBGC_HALLMARK_PREFIX_KLUDGE}"*) return 0 ;;
    *) return 1 ;;
  esac
}

# Refuse a charge whose pinned kludge image no longer matches its source.
#
# A kludge hallmark names the tree it was built from: its trailing field is the
# short sha of HEAD at mint time, taken on a clean tree. So currency is one git
# question — has the vessel source moved since that sha — and the sha is read
# through the grammar rather than by splitting on a dash, so a mark of another
# shape refuses instead of yielding a plausible fragment.
#
# The compared set is exactly what the pinned vessel's image is built from: its
# rbrv.env, the Dockerfile that file declares, and the build context it
# declares. The vessel's own directory is in the set only where it is itself the
# declared context. A vessel directory typically holds only rbrv.env while its
# context is a shared sibling under the root (common-sentry-context,
# common-ifrit-context), so the declared context is in the set whole: an edit to
# a shared input stales every pin that declares it, and an edit to another
# vessel's directory or to a file at the root stales none. The rbrv.env is read
# by sourcing it in an isolation subshell; one that is absent or declares
# neither path is compared alone, and one that fails to source dies.
#
# Refuses and never performs: kludge rewrites the nameplate's hallmark, and
# charge requires a committed nameplate, so charge cannot remedy this itself.
# Usage: zrbob_kludge_currency_gate <vessel> <hallmark> <producer_colophon>
zrbob_kludge_currency_gate() {
  zrbob_sentinel

  local -r z_vessel="${1:-}"
  local -r z_hallmark="${2:-}"
  local -r z_colophon="${3:-}"

  test -n "${z_vessel}"   || buc_die_now "zrbob_kludge_currency_gate: vessel required"
  test -n "${z_hallmark}" || buc_die_now "zrbob_kludge_currency_gate: hallmark required"
  test -n "${z_colophon}" || buc_die_now "zrbob_kludge_currency_gate: producer colophon required"

  # Currency is a kludge question alone — the c/b/g modes name registry-pulled
  # immutable releases, which no working tree can outrun.
  zrbob_hallmark_is_kludge_predicate "${z_hallmark}" || return 0

  local -r z_grammar="^${RBGC_HALLMARK_PREFIX_KLUDGE}[0-9]{12}-([0-9a-f]{7,})$"
  [[ "${z_hallmark}" =~ ${z_grammar} ]] \
    || buc_die_now "Kludge hallmark for vessel ${z_vessel} does not match the k-mode grammar: ${z_hallmark}"
  local -r z_sha="${BASH_REMATCH[1]}"

  # Resolve before diffing so an unreachable or ambiguous sha refuses in git's
  # own words rather than surfacing as a diff failure.
  local -r z_verify_file="${ZRBOB_CURRENCY_PREFIX}verify_${z_vessel}.txt"
  git rev-parse --verify --quiet "${z_sha}^{commit}" > "${z_verify_file}" 2>&1 \
    || buc_die_now "Kludge hallmark for vessel ${z_vessel} names an unresolvable commit ${z_sha} — see ${z_verify_file}"

  local -r z_rbrv_file="${RBRR_VESSEL_DIR}/${z_vessel}/${RBCC_rbrv_file}"
  local -r z_dockerfile_file="${ZRBOB_CURRENCY_PREFIX}dockerfile_${z_vessel}.txt"
  local -r z_context_file="${ZRBOB_CURRENCY_PREFIX}context_${z_vessel}.txt"
  local z_dockerfile=""
  local z_context=""
  if test -f "${z_rbrv_file}"; then
    (
      source "${z_rbrv_file}" || buc_die_now "Failed to source vessel rbrv.env: ${z_rbrv_file}"
      printf '%s' "${RBRV_CONJURE_DOCKERFILE:-}" > "${z_dockerfile_file}" \
        || buc_die_now "Failed to write: ${z_dockerfile_file}"
      printf '%s' "${RBRV_CONJURE_BLDCONTEXT:-}" > "${z_context_file}" \
        || buc_die_now "Failed to write: ${z_context_file}"
    ) || buc_die_now "Failed to read the build inputs declared by: ${z_rbrv_file}"
    z_dockerfile=$(<"${z_dockerfile_file}") || buc_die_now "Failed to read: ${z_dockerfile_file}"
    z_context=$(<"${z_context_file}") || buc_die_now "Failed to read: ${z_context_file}"
  fi
  local z_pathspec=("${z_rbrv_file}")
  test -z "${z_dockerfile}" || z_pathspec+=("${z_dockerfile}")
  test -z "${z_context}" || z_pathspec+=("${z_context}")

  local -r z_diff_stderr="${ZRBOB_CURRENCY_PREFIX}diff_${z_vessel}_stderr.txt"
  local z_diff_status=0
  git diff --quiet "${z_sha}" -- "${z_pathspec[@]}" 2>"${z_diff_stderr}" || z_diff_status=$?
  test "${z_diff_status}" -ne 0 || return 0
  test "${z_diff_status}" -eq 1 \
    || buc_die_now "Currency diff for vessel ${z_vessel} against ${z_sha} failed (status ${z_diff_status}) — see ${z_diff_stderr}"

  buc_warn "Kludge image for vessel ${z_vessel} is stale: ${z_hallmark}"
  buc_bare "  The pin was built from ${z_sha}; ${RBRR_VESSEL_DIR} has changed since."
  buc_bare "  Charge refuses rather than rebuilding: kludge rewrites the nameplate's"
  buc_bare "  hallmark, and charge requires a committed nameplate."
  buc_bare ""
  buc_bare "  Rebuild the vessel and commit the pin it mitres, then recharge:"
  buc_tabtarget "${z_colophon}" "${RBRN_MONIKER}"
  buc_bare ""
  buc_die_now "Stale kludge pin for vessel ${z_vessel}: ${z_hallmark}"
}

# Pull all three arks (image, about, vouch) for a hallmark to local runtime.
# Used when charge detects a missing local artifact and needs to bootstrap.
# Mirrors rbfr_summon's all-three-arks semantics; called inline rather than
# as a tabtarget invocation because rbob is the sole caller and avoids the
# launcher-dispatch round-trip.
zrbob_summon_full_hallmark() {
  zrbob_sentinel

  local z_hallmark="${1:-}"

  test -n "${z_hallmark}" || buc_die_now "zrbob_summon_full_hallmark: hallmark required"

  local z_gar_base="${RBGD_GAR_LOCATION}${RBGC_GAR_HOST_SUFFIX}/${RBGD_GAR_PROJECT_ID}/${RBDC_GAR_REPOSITORY}"
  local z_image_ref="${z_gar_base}/${RBGL_HALLMARKS_ROOT}/${z_hallmark}/${RBGC_ARK_BASENAME_IMAGE}:${z_hallmark}"
  local z_about_ref="${z_gar_base}/${RBGL_HALLMARKS_ROOT}/${z_hallmark}/${RBGC_ARK_BASENAME_ABOUT}:${z_hallmark}"
  local z_vouch_ref="${z_gar_base}/${RBGL_HALLMARKS_ROOT}/${z_hallmark}/${RBGC_ARK_BASENAME_VOUCH}:${z_hallmark}"

  local z_registry_host="${RBGD_GAR_LOCATION}${RBGC_GAR_HOST_SUFFIX}"

  local zSECRET_token
  zSECRET_token=$(rbau_token_capture "${RBCC_mantle_retriever}") || rbau_don_die "${RBCC_mantle_retriever}"

  buc_step "Auto-summoning hallmark ${z_hallmark} (image + about + vouch)"

  rbgo_docker_login "${zSECRET_token}" "${z_registry_host}"

  local z_pull_image_status=0
  docker pull "${z_image_ref}" || z_pull_image_status=$?
  local z_pull_about_status=0
  docker pull "${z_about_ref}" || z_pull_about_status=$?
  local z_pull_vouch_status=0
  docker pull "${z_vouch_ref}" || z_pull_vouch_status=$?
  local z_logout_status=0
  rbgo_docker_logout_predicate "${z_registry_host}" || z_logout_status=$?
  test "${z_pull_image_status}" -eq 0 \
    || buc_die_now "Failed to pull image ark: ${z_image_ref} (status ${z_pull_image_status})"
  test "${z_pull_about_status}" -eq 0 \
    || buc_die_now "Failed to pull about ark: ${z_about_ref} (status ${z_pull_about_status})"
  test "${z_pull_vouch_status}" -eq 0 \
    || buc_die_now "Failed to pull vouch ark: ${z_vouch_ref} (status ${z_pull_vouch_status})"
  test "${z_logout_status}" -eq 0 \
    || buc_die_now "Docker logout from ${z_registry_host} failed — the credential may still stand in docker's store — see the transcript"

  buc_info "Auto-summoned: ${z_hallmark}"
}

# Pull a single image ref to local runtime — used by the image-only auto-summon
# branch in rbob_charge as defense-in-depth for partial-state cases (vouch
# present but image missing). The full-hallmark helper above covers the common
# path where all arks are missing together.
# Usage: zrbob_vouch_gate_and_summon <vessel> <hallmark> <image_ref>
zrbob_vouch_gate_and_summon() {
  zrbob_sentinel

  local z_vessel="${1:-}"
  local z_hallmark="${2:-}"
  local z_image_ref="${3:-}"

  test -n "${z_vessel}"       || buc_die_now "zrbob_vouch_gate_and_summon: vessel required"
  test -n "${z_hallmark}" || buc_die_now "zrbob_vouch_gate_and_summon: hallmark required"
  test -n "${z_image_ref}"    || buc_die_now "zrbob_vouch_gate_and_summon: image_ref required"

  local z_registry_host="${RBGD_GAR_LOCATION}${RBGC_GAR_HOST_SUFFIX}"

  local zSECRET_token
  zSECRET_token=$(rbau_token_capture "${RBCC_mantle_retriever}") || rbau_don_die "${RBCC_mantle_retriever}"

  # Pull the image
  buc_step "Auto-summoning ${z_image_ref}"

  rbgo_docker_login "${zSECRET_token}" "${z_registry_host}"

  local z_pull_status=0
  docker pull "${z_image_ref}" || z_pull_status=$?
  local z_logout_status=0
  rbgo_docker_logout_predicate "${z_registry_host}" || z_logout_status=$?
  test "${z_pull_status}" -eq 0 \
    || buc_die_now "Failed to pull image: ${z_image_ref} (status ${z_pull_status})"
  test "${z_logout_status}" -eq 0 \
    || buc_die_now "Docker logout from ${z_registry_host} failed — the credential may still stand in docker's store — see the transcript"

  buc_info "Auto-summoned: ${z_image_ref}"
}

######################################################################
# Provenance Gate — own-and-stale versus foreign-and-live

# Verdict for one container: may the caller destroy it? Predicate —
# returns 0 (destroyable) or 1 (a live foreign crucible holds it), no dying.
# On 1, the owner path is left in zrbob_provenance_owner for the caller's
# message. Destroyable: the container is not running (debris), carries no
# provenance label (pre-label debris), carries our own label (self-recycle,
# the standing kindness), or carries a label whose path no longer exists
# (its owning tree is gone, so the claim died with it). Only a running
# container labeled by a working tree that still stands is protected.
zrbob_provenance_destroyable_predicate() {
  zrbob_sentinel

  local -r z_container="${1:-}"
  test -n "${z_container}" || return 1
  local -r z_inspect_file="${BURD_TEMP_DIR}/zrbob_provenance_inspect_${z_container}.txt"
  local -r z_inspect_stderr="${BURD_TEMP_DIR}/zrbob_provenance_inspect_stderr_${z_container}.txt"

  zrbob_provenance_owner=""

  # A container that cannot be inspected (already gone) is trivially destroyable
  "${ZRBOB_RUNTIME}" inspect "${z_container}" \
    --format '{{.State.Running}} {{index .Config.Labels "'"${RBCC_label_provenance}"'"}}' \
    > "${z_inspect_file}" 2>"${z_inspect_stderr}" \
    || return 0

  local z_running=""
  local z_owner=""
  read -r z_running z_owner < "${z_inspect_file}" || return 0

  test "${z_running}" = "true"            || return 0
  test -n "${z_owner}"                    || return 0
  test "${z_owner}" != "<no value>"       || return 0
  test "${z_owner}" != "${ZRBOB_PROVENANCE}" || return 0
  test -d "${z_owner}"                    || return 0

  zrbob_provenance_owner="${z_owner}"
  return 1
}

# Gate the destroyer doors on this nameplate's own three container names.
# Creed "charge": a live foreign crucible refuses outright — destruction may
# never be a side effect of starting one's own. Creed "quench": the owner is
# disclosed loudly (even under BURE_CONFIRM=skip the disclosure has already
# printed), then the typed confirm gate decides — quench's stated purpose is
# teardown, so it may widen to the whole nameplate, eyes open.
zrbob_provenance_gate() {
  zrbob_sentinel

  local -r z_creed="${1:-}"
  test -n "${z_creed}" || buc_die_now "zrbob_provenance_gate: creed required"
  local z_container=""
  local z_foreign_owner=""

  for z_container in "${ZRBOB_SENTRY}" "${ZRBOB_PENTACLE}" "${ZRBOB_BOTTLE}"; do
    if ! zrbob_provenance_destroyable_predicate "${z_container}"; then
      z_foreign_owner="${zrbob_provenance_owner}"
      buc_warn "Crucible '${RBRN_MONIKER}' is already up and live, owned by: ${z_foreign_owner}"
      break
    fi
  done

  test -n "${z_foreign_owner}" || return 0

  case "${z_creed}" in
    charge)
      buc_die_now "Refusing to start over a live crucible owned by ${z_foreign_owner} — take it down from its own tree, or wait for its run to finish"
      ;;
    quench)
      buc_require "About to tear down the live crucible owned by ${z_foreign_owner}." "${RBRN_MONIKER}"
      ;;
    *) buc_die_now "Unknown provenance gate creed: ${z_creed}" ;;
  esac
}

######################################################################
# Charge Invariant — Subnet-Keyed Reclaim

# At most one crucible per nameplate per system. A crucible's subnet derives
# from the nameplate (RBRN_ENCLAVE_BASE_IP), not from the project prefix, so
# two same-nameplate crucibles can never coexist on one daemon. Free the
# nameplate's subnet by tearing down whatever network occupies it — regardless
# of prefix or how the network was created (compose or manual `docker network
# create`). Match on the subnet, a structural fact, not on inferred name
# lineage. Our own compose network is excluded; compose-down already handled it.
zrbob_reclaim_subnet() {
  zrbob_sentinel

  local -r z_target_subnet="${RBRN_ENCLAVE_BASE_IP}/${RBRN_ENCLAVE_NETMASK}"
  local -r z_networks_file="${BURD_TEMP_DIR}/zrbob_reclaim_networks.txt"
  local -r z_networks_stderr="${BURD_TEMP_DIR}/zrbob_reclaim_networks_stderr.txt"
  local -r z_inspect_prefix="${BURD_TEMP_DIR}/zrbob_reclaim_inspect_"
  local -r z_containers_prefix="${BURD_TEMP_DIR}/zrbob_reclaim_containers_"
  local -r z_crm_prefix="${BURD_TEMP_DIR}/zrbob_reclaim_crm_"
  local -r z_nrm_prefix="${BURD_TEMP_DIR}/zrbob_reclaim_nrm_"

  local z_networks_status=0
  "${ZRBOB_RUNTIME}" network ls --format '{{.Name}}' \
    > "${z_networks_file}" 2>"${z_networks_stderr}" \
    || z_networks_status=$?
  test "${z_networks_status}" -eq 0 \
    || buc_die_now "Failed to list Docker networks (status ${z_networks_status}) — see ${z_networks_stderr}"

  # Load network names (load-then-iterate; names are captured before any
  # reclaim, so removing networks mid-loop cannot disturb the iteration)
  local z_names=()
  local z_line=""
  while IFS= read -r z_line || test -n "${z_line}"; do
    test -n "${z_line}" || continue
    z_names+=("${z_line}")
  done < "${z_networks_file}"

  local z_index=0
  local z_name=""
  local z_subnet_file=""
  local z_subnet_stderr=""
  local z_subnet=""
  local z_containers_file=""
  local z_containers_stderr=""
  local z_crm_file=""
  local z_nrm_file=""

  if (( ${#z_names[@]} )); then
    for z_name in "${z_names[@]}"; do
      z_subnet_file="${z_inspect_prefix}${z_index}.txt"
      z_subnet_stderr="${z_inspect_prefix}${z_index}_stderr.txt"
      z_containers_file="${z_containers_prefix}${z_index}.txt"
      z_containers_stderr="${z_containers_prefix}${z_index}_stderr.txt"
      z_crm_file="${z_crm_prefix}${z_index}.txt"
      z_nrm_file="${z_nrm_prefix}${z_index}.txt"
      z_index=$((z_index + 1))

      # Skip our own compose network — compose down already handled it
      test "${z_name}" != "${ZRBOB_NETWORK}" || continue

      # A network in the list may vanish or lack IPAM config between ls and
      # inspect; tolerate by skipping (stderr preserved for forensics)
      "${ZRBOB_RUNTIME}" network inspect "${z_name}" \
        --format '{{range .IPAM.Config}}{{.Subnet}}{{end}}' \
        > "${z_subnet_file}" 2>"${z_subnet_stderr}" \
        || continue

      local z_subnet_status=0
      z_subnet=$(<"${z_subnet_file}") || z_subnet_status=$?
      test "${z_subnet_status}" -eq 0 || continue
      test "${z_subnet}" = "${z_target_subnet}" || continue

      buc_warn "Subnet ${z_target_subnet} occupied by stale network '${z_name}' — reclaiming"

      local z_ps_status=0
      "${ZRBOB_RUNTIME}" ps -aq --filter "network=${z_name}" \
        > "${z_containers_file}" 2>"${z_containers_stderr}" \
        || z_ps_status=$?
      test "${z_ps_status}" -eq 0 \
        || buc_die_now "Failed to list containers on '${z_name}' (status ${z_ps_status}) — see ${z_containers_stderr}"

      local z_containers=()
      local z_cline=""
      while IFS= read -r z_cline || test -n "${z_cline}"; do
        test -n "${z_cline}" || continue
        z_containers+=("${z_cline}")
      done < "${z_containers_file}"

      # Provenance gate: reclaim frees the subnet from debris and from our own
      # prior state, never from a live peer — a container running under a
      # foreign label whose tree still stands is someone's work in flight,
      # and destroying it may not be a side effect of starting ours.
      local z_reclaim_container=""
      for z_reclaim_container in ${z_containers[@]+"${z_containers[@]}"}; do
        zrbob_provenance_destroyable_predicate "${z_reclaim_container}" \
          || buc_die_now "Subnet ${z_target_subnet} is held by a live crucible owned by ${zrbob_provenance_owner} — refusing to reclaim; take it down from its own tree, or wait for its run to finish"
      done

      # Force-remove attached containers first (a mid-run-killed crucible may
      # leave them running). Non-fatal: a container may already be exiting; the
      # network rm below is the real gate — if removal truly failed there, that
      # rm fails and dies.
      if (( ${#z_containers[@]} )); then
        # Non-fatal by grant: the network rm beneath it is the gate, as the comment above says
        "${ZRBOB_RUNTIME}" rm -f "${z_containers[@]}" \
          > "${z_crm_file}" 2>&1 \
          || buc_warn "Some containers on '${z_name}' resisted removal — see ${z_crm_file}"
      fi

      local z_nrm_status=0
      "${ZRBOB_RUNTIME}" network rm "${z_name}" \
        > "${z_nrm_file}" 2>&1 \
        || z_nrm_status=$?
      test "${z_nrm_status}" -eq 0 \
        || buc_die_now "Failed to reclaim subnet ${z_target_subnet}: could not remove network '${z_name}' (status ${z_nrm_status}) — see ${z_nrm_file}"

      buc_info "Reclaimed subnet ${z_target_subnet} from '${z_name}'"
    done
  fi
}

######################################################################
# Public API

# Start the crucible (sentry + pentacle + bottle) via compose
# Requires: RBOB kindled (which requires RBRN and RBRR)
rbob_charge() {
  zrbob_sentinel

  buc_step "Starting Crucible: ${RBRN_MONIKER}"

  local -r z_charge_prefix="${BURD_TEMP_DIR}/zrbob_charge_"

  # Gate: nameplate must have no uncommitted changes
  if ! git diff --quiet -- "${ZRBOB_ENV_RBRN}" 2>"${z_charge_prefix}nameplate_diff_stderr.txt"; then
    buc_die_now "Nameplate has uncommitted changes: ${ZRBOB_ENV_RBRN} — commit before charging (see ${z_charge_prefix}nameplate_diff_stderr.txt)"
  fi

  # Cross-nameplate validation (silent on success, dies on conflict)
  rbrn_preflight

  # Vacancy gate: hallmarks enroll min-0 (blank is the canonical marshal-zero
  # state), so consumption is where an unarmed nameplate must refuse — quench
  # and the exec verbs stay legal on a vacant nameplate. The gate is homed in
  # the rbrn regime module (the hallmarks' own home); charge cites it.
  rbrn_require_armed "${RBRN_MONIKER}" "${RBRN_SENTRY_HALLMARK}" "${RBRN_BOTTLE_HALLMARK}"

  # Envoi gate: a present envoi must be a regular readable file that bash
  # parses, refused here ahead of any compose so a broken one starts no
  # container (rbnnh_envoi). Absence is silent.
  if test -e "${ZRBOB_ENVOI}" || test -L "${ZRBOB_ENVOI}"; then
    test -f "${ZRBOB_ENVOI}" || buc_die_now "Not a regular file: ${ZRBOB_ENVOI}"
    test -r "${ZRBOB_ENVOI}" || buc_die_now "Not a readable file: ${ZRBOB_ENVOI}"
    local z_parse_status=0
    bash -n "${ZRBOB_ENVOI}" 2>"${z_charge_prefix}syntax_stderr.txt" \
      || z_parse_status=$?
    test "${z_parse_status}" -eq 0 \
      || buc_die_now "Bash cannot parse ${ZRBOB_ENVOI} (status ${z_parse_status}) — see ${z_charge_prefix}syntax_stderr.txt"
  fi

  # Currency gate: a pinned kludge image whose source has moved is stale, and
  # stands ahead of the presence preflight below — a stale pin that happens to
  # be present locally would otherwise charge silently.
  zrbob_kludge_currency_gate "${RBRN_SENTRY_VESSEL}" "${RBRN_SENTRY_HALLMARK}" "${RBZ_CRUCIBLE_KLUDGE_SENTRY}"
  zrbob_kludge_currency_gate "${RBRN_BOTTLE_VESSEL}" "${RBRN_BOTTLE_HALLMARK}" "${RBZ_CRUCIBLE_KLUDGE_BOTTLE}"

  # Preflight: ensure all hallmark arks exist locally. Vouch presence is the
  # hallmark-level signal — if vouch is missing, the full hallmark is treated
  # as not-yet-summoned and all three arks are pulled together. Image-only
  # auto-summon below is defense-in-depth for partial-state cases.
  if ! "${ZRBOB_RUNTIME}" image inspect "${ZRBOB_SENTRY_VOUCH}" > "${z_charge_prefix}inspect_sentry_vouch.txt" 2>&1; then
    if zrbob_hallmark_is_kludge_predicate "${RBRN_SENTRY_HALLMARK}"; then
      buc_die_now "Kludge Sentry hallmark not built locally: ${RBRN_SENTRY_HALLMARK}"
    fi
    buc_warn "Sentry vouch artifact missing locally: ${ZRBOB_SENTRY_VOUCH}"
    zrbob_summon_full_hallmark "${RBRN_SENTRY_HALLMARK}"
  fi

  if ! "${ZRBOB_RUNTIME}" image inspect "${ZRBOB_BOTTLE_VOUCH}" > "${z_charge_prefix}inspect_bottle_vouch.txt" 2>&1; then
    if zrbob_hallmark_is_kludge_predicate "${RBRN_BOTTLE_HALLMARK}"; then
      buc_die_now "Kludge Bottle hallmark not built locally: ${RBRN_BOTTLE_HALLMARK}"
    fi
    buc_warn "Bottle vouch artifact missing locally: ${ZRBOB_BOTTLE_VOUCH}"
    zrbob_summon_full_hallmark "${RBRN_BOTTLE_HALLMARK}"
  fi

  if ! "${ZRBOB_RUNTIME}" image inspect "${ZRBOB_SENTRY_IMAGE}" > "${z_charge_prefix}inspect_sentry_image.txt" 2>&1; then
    if zrbob_hallmark_is_kludge_predicate "${RBRN_SENTRY_HALLMARK}"; then
      buc_die_now "Kludge Sentry hallmark not built locally: ${RBRN_SENTRY_HALLMARK}"
    fi
    buc_warn "Sentry image not found locally: ${ZRBOB_SENTRY_IMAGE}"
    zrbob_vouch_gate_and_summon "${RBRN_SENTRY_VESSEL}" "${RBRN_SENTRY_HALLMARK}" "${ZRBOB_SENTRY_IMAGE}"
  fi

  if ! "${ZRBOB_RUNTIME}" image inspect "${ZRBOB_BOTTLE_IMAGE}" > "${z_charge_prefix}inspect_bottle_image.txt" 2>&1; then
    if zrbob_hallmark_is_kludge_predicate "${RBRN_BOTTLE_HALLMARK}"; then
      buc_die_now "Kludge Bottle hallmark not built locally: ${RBRN_BOTTLE_HALLMARK}"
    fi
    buc_warn "Bottle image not found locally: ${ZRBOB_BOTTLE_IMAGE}"
    zrbob_vouch_gate_and_summon "${RBRN_BOTTLE_VESSEL}" "${RBRN_BOTTLE_HALLMARK}" "${ZRBOB_BOTTLE_IMAGE}"
  fi

  # Provenance gate: a live crucible owned by another working tree refuses
  # the charge outright — starting ours may never destroy theirs en passant.
  zrbob_provenance_gate charge

  # Tear down any prior state (tolerates missing project)
  buc_step "Cleaning up any prior state (quenching any preexisting can take a couple of minutes)"
  # Non-fatal by grant: nothing may be up to take down
  ( zrbob_compose --profile sessile down --remove-orphans ) 2>"${z_charge_prefix}down_stderr.txt" \
    || buc_warn "No prior state taken down — see ${z_charge_prefix}down_stderr.txt"

  # Charge invariant: at most one crucible per nameplate per system. A
  # crucible's subnet derives from the nameplate, not the prefix, so freeing
  # the nameplate's subnet — tearing down whatever network occupies it,
  # regardless of prefix or creation method — is sufficient and subsumes any
  # name-lineage collision check.
  zrbob_reclaim_subnet

  # Start services via compose (--profile sessile includes bottle)
  # --wait blocks until all health checks pass (sentry → pentacle → bottle chain)
  buc_step "Starting services via compose"
  zrbob_compose --profile sessile up -d --wait

  buc_step "Crucible started: ${RBRN_MONIKER}"

  if test "${RBRN_BOTTLE_READINESS_DELAY_SEC}" -gt 0; then
    buc_step "Waiting ${RBRN_BOTTLE_READINESS_DELAY_SEC}s for Bottle service readiness"
    sleep "${RBRN_BOTTLE_READINESS_DELAY_SEC}" \
      || buc_die_now "Failed to wait for Bottle service readiness"
  fi

  # The envoi runs last, after the readiness wait, through bash, so its
  # executable bit is never consulted; charge promises it no value by argument
  # or environment, and its output is raw (rbnnh_envoi).
  if test -f "${ZRBOB_ENVOI}"; then
    buc_step "Running ${ZRBOB_ENVOI}"
    local z_envoi_status=0
    bash "${ZRBOB_ENVOI}" || z_envoi_status=$?
    test "${z_envoi_status}" -eq 0 \
      || buc_die_now "${ZRBOB_ENVOI} exited with status ${z_envoi_status}"
  fi
}

# Check whether the crucible is charged — sentry, pentacle, and bottle must each
# be individually `running`. Predicate: returns 0 if charged, 1 if not.
# Never dies, no output. Compose stderr captured to BURD_TEMP_DIR for operator
# inspection on verify-active failures.
rbob_charged_predicate() {
  zrbob_sentinel

  local z_service=""
  local z_ids_file=""
  local z_stderr_file=""

  for z_service in "${RBCC_container_sentry}" "${RBCC_container_pentacle}" "${RBCC_container_bottle}"; do
    z_ids_file="${BURD_TEMP_DIR}/zrbob_charged_${z_service}_ids.txt"
    z_stderr_file="${BURD_TEMP_DIR}/zrbob_charged_${z_service}_stderr.txt"

    "${ZRBOB_RUNTIME}" compose -p "${ZRBOB_PROJECT}" ps "${z_service}" --status running -q \
      > "${z_ids_file}" 2>"${z_stderr_file}" \
      || return 1

    test -s "${z_ids_file}" || return 1
  done

  return 0
}

# Stop the crucible via compose
rbob_quench() {
  zrbob_sentinel

  buc_step "Stopping Crucible: ${RBRN_MONIKER}"

  # Provenance gate: quench's stated purpose is teardown, so a live foreign
  # crucible does not refuse it — but the owner is disclosed first (the line
  # prints even when BURE_CONFIRM=skip bypasses the typed gate), so a kill
  # always leaves a confession in the killer's log.
  zrbob_provenance_gate quench

  zrbob_compose --profile sessile down --remove-orphans

  buc_step "Crucible stopped: ${RBRN_MONIKER}"
}

# Hail sentry — call out to the guard (interactive shell)
rbob_hail() {
  zrbob_sentinel
  buc_step "Hailing Sentry: ${ZRBOB_SENTRY}"
  exec "${ZRBOB_RUNTIME}" exec -it "${ZRBOB_SENTRY}" /bin/bash \
    || buc_die_now "Failed to exec ${ZRBOB_RUNTIME} into ${ZRBOB_SENTRY}"
}

# SSH into bottle — proper terminal session via sentry DNAT
rbob_ssh() {
  zrbob_sentinel
  local z_ssh_user="${ZRBOB_BOTTLE_USER:-root}"
  buc_step "SSH to Bottle via port ${RBRN_ENTRY_PORT_WORKSTATION} as ${z_ssh_user}"
  exec ssh -t -p "${RBRN_ENTRY_PORT_WORKSTATION}" \
    -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
    "${z_ssh_user}@localhost" \
    || buc_die_now "Failed to exec ssh to Bottle"
}

# Rack bottle — compel the demon to reveal state (interactive shell)
rbob_rack() {
  zrbob_sentinel
  buc_step "Racking Bottle: ${ZRBOB_BOTTLE}"
  exec "${ZRBOB_RUNTIME}" exec -it "${ZRBOB_BOTTLE}" /bin/bash \
    || buc_die_now "Failed to exec ${ZRBOB_RUNTIME} into ${ZRBOB_BOTTLE}"
}

# Writ sentry — non-interactive command execution in sentry
rbob_writ() {
  zrbob_sentinel
  buc_step "Writ to Sentry: ${ZRBOB_SENTRY}"
  exec "${ZRBOB_RUNTIME}" exec "${ZRBOB_SENTRY}" "$@" \
    || buc_die_now "Failed to exec ${ZRBOB_RUNTIME} into ${ZRBOB_SENTRY}"
}

# Fiat pentacle — non-interactive command execution in pentacle
rbob_fiat() {
  zrbob_sentinel
  buc_step "Fiat to Pentacle: ${ZRBOB_PENTACLE}"
  exec "${ZRBOB_RUNTIME}" exec "${ZRBOB_PENTACLE}" "$@" \
    || buc_die_now "Failed to exec ${ZRBOB_RUNTIME} into ${ZRBOB_PENTACLE}"
}

# Bark bottle — non-interactive command execution in bottle
rbob_bark() {
  zrbob_sentinel
  buc_step "Bark to Bottle: ${ZRBOB_BOTTLE}"
  exec "${ZRBOB_RUNTIME}" exec "${ZRBOB_BOTTLE}" "$@" \
    || buc_die_now "Failed to exec ${ZRBOB_RUNTIME} into ${ZRBOB_BOTTLE}"
}

# Run ifrit sortie adjutant inside bottle (security test dispatch)
rbob_ifrit_sortie() {
  zrbob_sentinel
  buc_step "Running ifrit sortie adjutant in Bottle: ${ZRBOB_BOTTLE}"
  local z_sortie_status=0
  "${ZRBOB_RUNTIME}" exec -w "${RBRR_BOTTLE_WORKSPACE}" "${ZRBOB_BOTTLE}" \
    python3 rbtia_adjutant.py "$@" \
    || z_sortie_status=$?
  return "${z_sortie_status}"
}

######################################################################
# Kludge Bottle — build bottle vessel locally and `mitre` hallmark into nameplate

rbob_kludge_bottle() {
  zrbob_sentinel
  zrbfc0_sentinel

  buc_doc_brief "Kludge Bottle vessel and mitre hallmark into nameplate"
  buc_doc_shown || return 0

  buc_step "Kludge: ${RBRN_MONIKER} (${RBRN_BOTTLE_VESSEL})"

  BUZ_FOLIO="${RBRN_BOTTLE_VESSEL}" rbfk_kludge_build

  # Read the hallmark the in-process build head just wrote to current/ and `mitre`
  # it express into this nameplate. Express, not chain: the build head ran in THIS
  # tabtarget, so its fact sits in BURD_OUTPUT_DIR, not the previous-dispatch chain
  # a standalone `mitre` reads — this is what keeps the local kludge one-shot.
  local z_hallmark=""
  z_hallmark=$(<"${BURD_OUTPUT_DIR}/${RBF_FACT_HALLMARK}") \
    || buc_die_now "Failed to read hallmark from kludge output"
  test -n "${z_hallmark}" || buc_die_now "Empty hallmark from kludge output"

  BUZ_FOLIO="${RBRN_MONIKER}" rbrn_mitre bottle "${z_hallmark}"

  buc_success "Kludge installed: ${z_hallmark} → ${RBRN_MONIKER}"
}

######################################################################
# Kludge Sentry — build sentry vessel locally and `mitre` hallmark into nameplate

rbob_kludge_sentry() {
  zrbob_sentinel
  zrbfc0_sentinel

  buc_doc_brief "Kludge Sentry vessel and mitre hallmark into nameplate"
  buc_doc_shown || return 0

  buc_step "Kludge: ${RBRN_MONIKER} (${RBRN_SENTRY_VESSEL})"

  BUZ_FOLIO="${RBRN_SENTRY_VESSEL}" rbfk_kludge_build

  # Read the hallmark the in-process build head just wrote to current/ and `mitre`
  # it express into this nameplate (see rbob_kludge_bottle for the express-not-
  # chain rationale that keeps the local kludge one-shot).
  local z_hallmark=""
  z_hallmark=$(<"${BURD_OUTPUT_DIR}/${RBF_FACT_HALLMARK}") \
    || buc_die_now "Failed to read hallmark from kludge output"
  test -n "${z_hallmark}" || buc_die_now "Empty hallmark from kludge output"

  BUZ_FOLIO="${RBRN_MONIKER}" rbrn_mitre sentry "${z_hallmark}"

  buc_success "Kludge installed: ${z_hallmark} → ${RBRN_MONIKER}"
}

# eof
