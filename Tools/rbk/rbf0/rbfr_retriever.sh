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
# Recipe Bottle Foundry Retriever - summon operation
# Retriever credentials

set -euo pipefail

# The gate codes this module rejects with, from rb's generated constants. The
# sourced file carries its own inclusion guard, so a sibling sourcing it costs
# nothing.
source "${BASH_SOURCE[0]%/*}/../rbc0/rbcg_breviary.sh" || buc_die_now "Failed to source rbcg_breviary.sh"

# Multiple inclusion detection
test -z "${ZRBFR_SOURCED:-}" || buc_die_now "Module rbfr multiply sourced - check sourcing hierarchy"
ZRBFR_SOURCED=1

######################################################################
# Internal Functions (zrbfr_*)

zrbfr_kindle() {
  test -z "${ZRBFR_KINDLED:-}" || buc_die_now "Module rbfr already kindled"

  buc_log_args 'Validate Foundry Core is kindled'
  zrbfc0_sentinel

  buc_log_args 'Define retriever temp file prefix'
  readonly ZRBFR_TEMP_PREFIX="${BURD_TEMP_DIR}/rbfr_"

  readonly ZRBFR_KINDLED=1
}

zrbfr_sentinel() {
  zrbfc0_sentinel
  test "${ZRBFR_KINDLED:-}" = "1" || buc_die_now "Module rbfr not kindled - call zrbfr_kindle first"
}

######################################################################
# Public Functions (rbfr_*)

rbfr_summon() {
  zrbfr_sentinel

  local -r z_express="${BUZ_FOLIO:-}"

  # Documentation block
  buc_doc_brief "Summon an ark (pull -image, -about, and -vouch artifacts as a coherent unit)"
  buc_doc_param "hallmark" "Full hallmark (e.g., c260305133650-r260305160530); optional — absent, falls back to the hallmark the prior build chained forward"
  buc_doc_shown || return 0

  # Relay-then-read (RBr_3e7): forward the chain baton before any read or failure point.
  buf_relay || buc_die_now "Failed to relay chained facts"

  # Resolve the hallmark express-or-chain: an express argument wins; absent, fall
  # back to the hallmark a prior build (ordain or kludge) handed forward through
  # the depth-1 chain — so a no-arg summon immediately after a build pulls the
  # just-built hallmark.
  local z_hallmark=""
  local z_hallmark_status=0
  z_hallmark=$(buf_elect_fact_capture "${z_express}" "${RBF_FACT_HALLMARK}") || z_hallmark_status=$?
  test "${z_hallmark_status}" -eq 0 \
    || buc_reject "${RBCG_CHAIN_DENTIL}" "No hallmark — pass one (use rbw-ft to tally vouched hallmarks) or run a build immediately before summon"

  buc_step "Authenticating for retrieval"
  local zSECRET_token
  zSECRET_token=$(rbau_token_capture "${RBCC_mantle_retriever}") || rbau_don_die "${RBCC_mantle_retriever}"

  # Ark package paths — all basename siblings under the hallmark subtree
  local -r z_image_pkg="${RBGL_HALLMARKS_ROOT}/${z_hallmark}/${RBGC_ARK_BASENAME_IMAGE}"
  local -r z_about_pkg="${RBGL_HALLMARKS_ROOT}/${z_hallmark}/${RBGC_ARK_BASENAME_ABOUT}"
  local -r z_vouch_pkg="${RBGL_HALLMARKS_ROOT}/${z_hallmark}/${RBGC_ARK_BASENAME_VOUCH}"

  buc_step "Verifying ark existence"

  # Check if image ark exists (tag = hallmark)
  local z_image_status_file="${ZRBFR_TEMP_PREFIX}summon_image_status.txt"
  local z_image_response_file="${ZRBFR_TEMP_PREFIX}summon_image_response.json"
  local -r z_image_stderr_file="${ZRBFR_TEMP_PREFIX}summon_image_stderr.txt"

  local z_curl_status=0
  rbuh_request "HEAD" "${ZRBFC0_REGISTRY_API_BASE}/${z_image_pkg}/manifests/${z_hallmark}" "${zSECRET_token}" \
      "${z_image_response_file}" "${z_image_status_file}" "${z_image_stderr_file}" "" "Accept: ${ZRBFC0_ACCEPT_MANIFEST_MTYPES}" "" \
    || z_curl_status=$?
  test "${z_curl_status}" -eq 0 || buc_die_now "HEAD request failed for image ark (curl exit ${z_curl_status}) — see ${z_image_stderr_file}"

  local z_image_http_code
  z_image_http_code=$(<"${z_image_status_file}") || buc_die_now "Failed to read: ${z_image_status_file}"
  test -n "${z_image_http_code}" || buc_die_now "HTTP status code is empty for image ark"

  local z_image_exists=false
  if test "${z_image_http_code}" = "200"; then
    z_image_exists=true
  elif test "${z_image_http_code}" != "404"; then
    buc_die_now "Unexpected HTTP status ${z_image_http_code} when checking image ark"
  fi

  # Check if about ark exists
  local z_about_status_file="${ZRBFR_TEMP_PREFIX}summon_about_status.txt"
  local z_about_response_file="${ZRBFR_TEMP_PREFIX}summon_about_response.json"
  local -r z_about_stderr_file="${ZRBFR_TEMP_PREFIX}summon_about_stderr.txt"

  rbuh_request "HEAD" "${ZRBFC0_REGISTRY_API_BASE}/${z_about_pkg}/manifests/${z_hallmark}" "${zSECRET_token}" \
      "${z_about_response_file}" "${z_about_status_file}" "${z_about_stderr_file}" "" "Accept: ${ZRBFC0_ACCEPT_MANIFEST_MTYPES}" "" \
    || z_curl_status=$?
  test "${z_curl_status}" -eq 0 || buc_die_now "HEAD request failed for about ark (curl exit ${z_curl_status}) — see ${z_about_stderr_file}"

  local z_about_http_code
  z_about_http_code=$(<"${z_about_status_file}") || buc_die_now "Failed to read: ${z_about_status_file}"
  test -n "${z_about_http_code}" || buc_die_now "HTTP status code is empty for about ark"

  local z_about_exists=false
  if test "${z_about_http_code}" = "200"; then
    z_about_exists=true
  elif test "${z_about_http_code}" != "404"; then
    buc_die_now "Unexpected HTTP status ${z_about_http_code} when checking about ark"
  fi

  # Check if vouch ark exists
  local z_vouch_status_file="${ZRBFR_TEMP_PREFIX}summon_vouch_status.txt"
  local z_vouch_response_file="${ZRBFR_TEMP_PREFIX}summon_vouch_response.json"
  local -r z_vouch_stderr_file="${ZRBFR_TEMP_PREFIX}summon_vouch_stderr.txt"

  rbuh_request "HEAD" "${ZRBFC0_REGISTRY_API_BASE}/${z_vouch_pkg}/manifests/${z_hallmark}" "${zSECRET_token}" \
      "${z_vouch_response_file}" "${z_vouch_status_file}" "${z_vouch_stderr_file}" "" "Accept: ${ZRBFC0_ACCEPT_MANIFEST_MTYPES}" "" \
    || z_curl_status=$?
  test "${z_curl_status}" -eq 0 || buc_die_now "HEAD request failed for vouch ark (curl exit ${z_curl_status}) — see ${z_vouch_stderr_file}"

  local z_vouch_http_code
  z_vouch_http_code=$(<"${z_vouch_status_file}") || buc_die_now "Failed to read: ${z_vouch_status_file}"
  test -n "${z_vouch_http_code}" || buc_die_now "HTTP status code is empty for vouch ark"

  local z_vouch_exists=false
  if test "${z_vouch_http_code}" = "200"; then
    z_vouch_exists=true
  elif test "${z_vouch_http_code}" != "404"; then
    buc_die_now "Unexpected HTTP status ${z_vouch_http_code} when checking vouch ark"
  fi

  # Evaluate ark state
  if test "${z_image_exists}" = "false" && test "${z_about_exists}" = "false"; then
    buc_reject "${RBCG_VACANT_DENTIL}" "Hallmark not found: neither image nor about ark exists"
  fi

  if test "${z_image_exists}" = "true" && test "${z_about_exists}" = "false"; then
    buc_warn "Orphaned artifact detected: image ark exists but about is missing"
  elif test "${z_image_exists}" = "false" && test "${z_about_exists}" = "true"; then
    buc_warn "Orphaned artifact detected: about ark exists but image is missing"
  fi

  buc_step "Logging into container registry"

  # Docker login to GAR
  rbgo_docker_login "${zSECRET_token}" "${ZRBFC0_REGISTRY_HOST}"

  # Pull each ark that exists, capturing every status so the logout stands
  # ahead of the first die
  local z_pull_image_status=0
  local z_pull_about_status=0
  local z_pull_vouch_status=0

  # Pull image ark if exists
  if test "${z_image_exists}" = "true"; then
    buc_step "Pulling image ark"

    local z_image_ref="${ZRBFC0_REGISTRY_HOST}/${ZRBFC0_REGISTRY_PATH}/${z_image_pkg}:${z_hallmark}"
    docker pull "${z_image_ref}" || z_pull_image_status=$?
    test "${z_pull_image_status}" -ne 0 || buc_info "Retrieved: ${z_image_ref}"
  fi

  # Pull about ark if exists
  if test "${z_about_exists}" = "true"; then
    buc_step "Pulling about ark"

    local z_about_ref="${ZRBFC0_REGISTRY_HOST}/${ZRBFC0_REGISTRY_PATH}/${z_about_pkg}:${z_hallmark}"
    docker pull "${z_about_ref}" || z_pull_about_status=$?
    test "${z_pull_about_status}" -ne 0 || buc_info "Retrieved: ${z_about_ref}"
  fi

  # Pull vouch ark if exists
  if test "${z_vouch_exists}" = "true"; then
    buc_step "Pulling vouch ark"

    local z_vouch_ref="${ZRBFC0_REGISTRY_HOST}/${ZRBFC0_REGISTRY_PATH}/${z_vouch_pkg}:${z_hallmark}"
    docker pull "${z_vouch_ref}" || z_pull_vouch_status=$?
    test "${z_pull_vouch_status}" -ne 0 || buc_info "Retrieved: ${z_vouch_ref}"
  fi

  local z_logout_status=0
  rbgo_docker_logout_predicate "${ZRBFC0_REGISTRY_HOST}" || z_logout_status=$?
  test "${z_pull_image_status}" -eq 0 || buc_die_now "Failed to pull image ark (status ${z_pull_image_status})"
  test "${z_pull_about_status}" -eq 0 || buc_die_now "Failed to pull about ark (status ${z_pull_about_status})"
  test "${z_pull_vouch_status}" -eq 0 || buc_die_now "Failed to pull vouch ark (status ${z_pull_vouch_status})"
  test "${z_logout_status}" -eq 0 || buc_die_now "Docker logout from ${ZRBFC0_REGISTRY_HOST} failed — the credential may still stand in docker's store — see the transcript"

  # Display results
  echo "" || buc_die_now
  buc_success "Hallmark summoned: ${z_hallmark}"
  if test "${z_image_exists}" = "true"; then
    echo "  - ${RBGC_GAR_CATEGORY_HALLMARKS}/${z_hallmark}/${RBGC_ARK_BASENAME_IMAGE} retrieved" || buc_die_now
  fi
  if test "${z_about_exists}" = "true"; then
    echo "  - ${RBGC_GAR_CATEGORY_HALLMARKS}/${z_hallmark}/${RBGC_ARK_BASENAME_ABOUT} retrieved" || buc_die_now
  fi
  if test "${z_vouch_exists}" = "true"; then
    echo "  - ${RBGC_GAR_CATEGORY_HALLMARKS}/${z_hallmark}/${RBGC_ARK_BASENAME_VOUCH} retrieved" || buc_die_now
  fi
}

# eof
