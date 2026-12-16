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
# Recipe Bottle Foundry Director Build - registry preflight body (guard-free
# cluster, sourced by rbfd0_director): the host-side registry preflight chain,
# the one support shared across operations — build, mirror and graft each call
# zrbfdp_registry_preflight after vessel load and authentication, and beneath it
# zrbfdp_preflight_reliquary verifies the reliquary tool cohort against GAR.
# Owns no build-submission or step-composition machinery; reads the entry's
# ZRBFD0_PREFLIGHT_PREFIX kindle constant for its probe files.

set -euo pipefail

######################################################################
# Internal Functions (zrbfdp_*)

# Verify reliquary tool images exist in GAR.
# Args: token vessel_dir
zrbfdp_preflight_reliquary() {
  zrbfd0_sentinel

  local -r zSECRET_token="${1:-}"
  local -r z_vessel_dir="${2:-}"
  test -n "${zSECRET_token}"      || buc_die_now "zrbfdp_preflight_reliquary: token required"
  test -n "${z_vessel_dir}" || buc_die_now "zrbfdp_preflight_reliquary: vessel_dir required"

  local -r z_reliquary="${RBRV_RELIQUARY:-}"
  test -n "${z_reliquary}" || buc_die_now "RBRV_RELIQUARY required on every ordain-path vessel — yoke a reliquary touchmark via tt/${RBZ_YOKE_RELIQUARY}.sh before ordaining"

  buc_step "Verifying reliquary tool images exist in GAR"

  local -r z_canonical_tools=(
    "${RBGC_RELIQUARY_TOOL_GCLOUD}"
    "${RBGC_RELIQUARY_TOOL_DOCKER}"
    "${RBGC_RELIQUARY_TOOL_ALPINE}"
    "${RBGC_RELIQUARY_TOOL_SYFT}"
    "${RBGC_RELIQUARY_TOOL_BINFMT}"
    "${RBGC_RELIQUARY_TOOL_BUILDKIT}"
    "${RBGC_RELIQUARY_TOOL_GCRANE}"
  )

  local z_missing=()
  local z_tool=""
  local z_pkg=""
  local z_tag=""
  local z_status_file=""
  local z_response_file=""
  local z_stderr_file=""
  local z_http_code=""

  for z_tool in "${z_canonical_tools[@]}"; do
    z_pkg="${RBGL_LODES_ROOT}/${z_reliquary}"
    z_tag="${RBGC_LODE_TAG_SPRUE}${z_tool}"
    z_status_file="${ZRBFD0_PREFLIGHT_PREFIX}reliquary_${z_tool}_status.txt"
    z_response_file="${ZRBFD0_PREFLIGHT_PREFIX}reliquary_${z_tool}_response.txt"
    z_stderr_file="${ZRBFD0_PREFLIGHT_PREFIX}reliquary_${z_tool}_stderr.txt"

    local z_curl_status=0
    rbuh_request "HEAD" "${ZRBFC0_REGISTRY_API_BASE}/${z_pkg}/manifests/${z_tag}" "${zSECRET_token}" \
        "${z_response_file}" "${z_status_file}" "${z_stderr_file}" "" "Accept: ${ZRBFC0_ACCEPT_MANIFEST_MTYPES}" "" \
      || z_curl_status=$?
    test "${z_curl_status}" -eq 0 \
      || buc_die_now "HEAD request failed for reliquary tool: ${z_pkg}:${z_tag} (curl exit ${z_curl_status}) — see ${z_stderr_file}"

    z_http_code=$(<"${z_status_file}") || buc_die_now "Failed to read: ${z_status_file}"
    test -n "${z_http_code}" || buc_die_now "HTTP status code is empty for reliquary check: ${z_tool}"

    case "${z_http_code}" in
      200) buc_log_args "Reliquary tool present: ${z_tool}" ;;
      404) z_missing+=("${z_tool}") ;;
      *)   buc_die_now "Unexpected HTTP ${z_http_code} when checking reliquary tool: ${z_pkg}:${z_tag}" ;;
    esac
  done

  if test "${#z_missing[@]}" -eq 0; then
    buc_info "Reliquary verified: ${z_reliquary} (${#z_canonical_tools[@]}/${#z_canonical_tools[@]} tools present)"
    return 0
  fi

  buc_warn "Reliquary integrity check failed: ${z_reliquary} (${#z_missing[@]}/${#z_canonical_tools[@]} tools missing)"
  buc_bare "  The reliquary is a co-versioned set of builder tool images (gcloud, docker,"
  buc_bare "  syft, alpine, binfmt, buildkit, gcrane) captured from upstream into your private GAR."
  buc_bare "  From the airgap worker pool, no registry outside Google that was tried"
  buc_bare "  answered when measured: the reliquary stages these tools in your GAR, and"
  buc_bare "  every build step takes them from there. Piecemeal jettison is"
  buc_bare "  allowed but unrecoverable surgically: re-conclave the whole cohort."
  buc_bare ""
  for z_tool in "${z_missing[@]}"; do
    buc_bare "  PRECHECK: GAR image not found at ${RBGL_LODES_ROOT}/${z_reliquary}:${RBGC_LODE_TAG_SPRUE}${z_tool}"
    buc_bare "    Required by ${RBRV_SIGIL}'s RBRV_RELIQUARY=${z_reliquary}."
  done
  buc_bare ""
  buc_bare "  Recover by re-conclaving the reliquary, then re-yoking and re-ordaining:"
  buc_tabtarget "${RBZ_CONCLAVE_RELIQUARY}"
  buc_tabtarget "${RBZ_YOKE_RELIQUARY}" "<new-touchmark>"
  buc_tabtarget "${RBZ_ORDAIN_HALLMARK}" "${z_vessel_dir}"
  buc_die_now "Registry preflight failed — ${#z_missing[@]} of ${#z_canonical_tools[@]} reliquary tool images missing from GAR"
}


# Internal: the host-side registry preflight (reliquary layer, then base-image layer).
# Must be called after vessel load (reads RBRV_RELIQUARY, RBRV_IMAGE_*_ANCHOR)
# and authentication (needs token for registry API).
zrbfdp_registry_preflight() {
  zrbfd0_sentinel

  local -r zSECRET_token="${1:-}"
  local -r z_vessel_dir="${2:-}"
  test -n "${zSECRET_token}"      || buc_die_now "zrbfdp_registry_preflight: token required"
  test -n "${z_vessel_dir}" || buc_die_now "zrbfdp_registry_preflight: vessel_dir required"

  # --- Layer 1: Reliquary tool images ---
  zrbfdp_preflight_reliquary "${zSECRET_token}" "${z_vessel_dir}"

  # --- Layer 2: Base images — anchor check ---

  buc_step "Verifying base images exist in GAR"

  local z_n=""
  local z_anchor_var=""
  local z_anchor=""
  local z_pkg_path=""
  local z_tag=""
  local z_origin_var=""
  local z_origin=""
  local z_any_checked="false"
  local z_status_file=""
  local z_response_file=""
  local z_stderr_file=""
  local z_http_code=""

  local -r z_name_lead="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz_"
  for z_n in 1 2 3; do
    z_origin_var="RBRV_IMAGE_${z_n}_ORIGIN"
    z_anchor_var="RBRV_IMAGE_${z_n}_ANCHOR"
    [[ "${z_origin_var}" =~ ^[${z_name_lead}][${z_name_lead}0123456789]*$ ]] \
      || buc_die_now "Invalid variable name: ${z_origin_var}"
    [[ "${z_anchor_var}" =~ ^[${z_name_lead}][${z_name_lead}0123456789]*$ ]] \
      || buc_die_now "Invalid variable name: ${z_anchor_var}"
    z_origin="${!z_origin_var:-}"
    z_anchor="${!z_anchor_var:-}"

    # Skip slots without an origin (no base image to capture).
    test -n "${z_origin}" || continue

    # Egress-mode anchor rule.
    if test -z "${z_anchor}"; then
      if test "${RBRV_EGRESS_MODE:-}" = "rbnve_airgap"; then
        # Bole vs hallmark-pin discrimination.
        if test -d "${RBRR_VESSEL_DIR}/${z_origin}"; then
          buc_warn "Airgap vessel ${RBRV_SIGIL} has empty ${z_anchor_var}; origin ${z_origin} names a producer vessel"
          buc_bare "  ${z_anchor_var} is a hallmark-pin, not a bole locator — ensconce is not invoked on this vessel."
          buc_bare "  Ordain the producer vessel first, then write its hallmark into ${z_anchor_var}."
          buc_bare "  Canonical handbook path:"
          buc_tabtarget "${RBZ_ONBOARD_DIR_AIRGAP}"
          buc_bare "  Minimal manual sequence:"
          buc_tabtarget "${RBZ_ORDAIN_HALLMARK}" "${RBRR_VESSEL_DIR}/${z_origin}"
          buc_bare "    export PRODUCER_HALLMARK=\$(cat \${BURD_OUTPUT_DIR}/${RBF_FACT_HALLMARK})"
          buc_bare "    # set ${z_anchor_var}=rbi_hm/\${PRODUCER_HALLMARK}/image:\${PRODUCER_HALLMARK}"
          buc_bare "    # in ${z_vessel_dir}/rbrv.env, then:"
          buc_tabtarget "${RBZ_ORDAIN_HALLMARK}" "${z_vessel_dir}"
          buc_die_now "Registry preflight failed — airgap vessel missing hallmark-pin anchor"
        else
          buc_warn "Airgap vessel ${RBRV_SIGIL} has empty ${z_anchor_var} but non-empty ${z_origin_var}=${z_origin}"
          buc_bare "  An airgap conjure asks for an unanchored base of its upstream registry, and"
          buc_bare "  Docker Hub gave no answer from the airgap worker pool when measured:"
          buc_bare "  capture the base first. The anchor locator points at the captured"
          buc_bare "  base Lode inside GAR."
          buc_bare "  ${RBCG_LODE_ENSCONCE_BASE_LETTRINE} the base, then ${RBCG_DIRECTOR_FEOFF_BASE} its touchmark into ${z_anchor_var} straight after,"
          buc_bare "  before you run anything else from tt/; commit the ${RBCC_rbrv_file} change, then ${RBCG_ARK_ORDAIN_BASE} again:"
          buc_tabtarget "${RBZ_ENSCONCE_BOLE}" "${z_vessel_dir}"
          buc_tabtarget "${RBZ_FEOFF_BOLE}" "${z_vessel_dir}"
          buc_bare "    # commit ${z_vessel_dir}/${RBCC_rbrv_file}, then:"
          buc_tabtarget "${RBZ_ORDAIN_HALLMARK}" "${z_vessel_dir}"
          buc_die_now "Registry preflight failed — airgap vessel missing required anchor"
        fi
      fi
      continue
    fi

    case "${z_anchor}" in
      *:*) : ;;
      *)   buc_die_now "Invalid ${z_anchor_var} locator format (expected package-path:tag): ${z_anchor}" ;;
    esac
    z_pkg_path="${z_anchor%:*}"
    z_tag="${z_anchor##*:}"
    test -n "${z_pkg_path}" || buc_die_now "Package path is empty in ${z_anchor_var}: ${z_anchor}"
    test -n "${z_tag}"      || buc_die_now "Tag is empty in ${z_anchor_var}: ${z_anchor}"

    z_any_checked="true"
    z_status_file="${ZRBFD0_PREFLIGHT_PREFIX}base_${z_n}_status.txt"
    z_response_file="${ZRBFD0_PREFLIGHT_PREFIX}base_${z_n}_response.txt"
    z_stderr_file="${ZRBFD0_PREFLIGHT_PREFIX}base_${z_n}_stderr.txt"

    local z_curl_status=0
    rbuh_request "HEAD" "${ZRBFC0_REGISTRY_API_BASE}/${z_pkg_path}/manifests/${z_tag}" "${zSECRET_token}" \
        "${z_response_file}" "${z_status_file}" "${z_stderr_file}" "" "Accept: ${ZRBFC0_ACCEPT_MANIFEST_MTYPES}" "" \
      || z_curl_status=$?
    test "${z_curl_status}" -eq 0 \
      || buc_die_now "HEAD request failed for base image: ${z_anchor} (curl exit ${z_curl_status}) — see ${z_stderr_file}"

    z_http_code=$(<"${z_status_file}") || buc_die_now "Failed to read: ${z_status_file}"
    test -n "${z_http_code}" || buc_die_now "HTTP status code is empty for base image check"

    if test "${z_http_code}" = "404"; then
      case "${z_pkg_path}" in
        "${RBGL_HALLMARKS_ROOT}"/*)
          buc_warn "Base hallmark not found: ${z_anchor} (from ${z_origin})"
          buc_bare "  ${z_anchor_var} is a hallmark-pin, and that hallmark is not in GAR — it was ${RBCG_ARK_ABJURE_PAST} or never built."
          buc_bare "  An ${RBCG_LODE_ENSCONCE_BASE} does not refill a hallmark-pin. ${RBCG_ARK_ORDAIN_BASE_LETTRINE} the producer vessel, write its"
          buc_bare "  hallmark into ${z_anchor_var}, commit the change, then ${RBCG_ARK_ORDAIN_BASE} this vessel again:"
          if test -d "${RBRR_VESSEL_DIR}/${z_origin}"; then
            buc_tabtarget "${RBZ_ORDAIN_HALLMARK}" "${RBRR_VESSEL_DIR}/${z_origin}"
          fi
          buc_bare "    export PRODUCER_HALLMARK=\$(cat \${BURD_OUTPUT_DIR}/${RBF_FACT_HALLMARK})"
          buc_bare "    # set ${z_anchor_var}=${RBGL_HALLMARKS_ROOT}/\${PRODUCER_HALLMARK}/image:\${PRODUCER_HALLMARK}"
          buc_bare "    # in ${z_vessel_dir}/${RBCC_rbrv_file}, commit it, then:"
          buc_tabtarget "${RBZ_ORDAIN_HALLMARK}" "${z_vessel_dir}"
          buc_die_now "Registry preflight failed — base hallmark missing from GAR"
          ;;
      esac
      buc_warn "Base image Lode not found: ${z_anchor} (from ${z_origin})"
      buc_bare "  Ensconce captures upstream base images (e.g., busybox:latest from Docker Hub) into"
      buc_bare "  a bole Lode in your private GAR, pinned by content hash. Like the reliquary, this"
      buc_bare "  lets an airgap build take its base from your GAR rather than ask a public"
      buc_bare "  registry for it. The anchor locator is"
      buc_bare "  stable until you deliberately re-ensconce to pick up a newer upstream version."
      buc_bare "  Multiple vessels sharing the same base image reuse one Lode."
      buc_bare "  ${RBCG_LODE_ENSCONCE_BASE_LETTRINE} the base, then ${RBCG_DIRECTOR_FEOFF_BASE} its touchmark into ${z_anchor_var} straight after,"
      buc_bare "  before you run anything else from tt/; commit the ${RBCC_rbrv_file} change, then ${RBCG_ARK_ORDAIN_BASE} again:"
      buc_tabtarget "${RBZ_ENSCONCE_BOLE}" "${z_vessel_dir}"
      buc_tabtarget "${RBZ_FEOFF_BOLE}" "${z_vessel_dir}"
      buc_bare "    # commit ${z_vessel_dir}/${RBCC_rbrv_file}, then:"
      buc_tabtarget "${RBZ_ORDAIN_HALLMARK}" "${z_vessel_dir}"
      buc_die_now "Registry preflight failed — base image Lode missing from GAR"
    elif test "${z_http_code}" != "200"; then
      buc_die_now "Unexpected HTTP ${z_http_code} when checking base image: ${z_anchor}"
    fi

    buc_log_args "Base image verified: ${z_anchor}"
  done

  if test "${z_any_checked}" = "true"; then
    buc_info "All base images verified in GAR"
  fi
}

# eof
