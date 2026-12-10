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
# Recipe Bottle GCP Governor - Project Orchestration


# ----------------------------------------------------------------------
# Operational Invariants (RBGG is single writer; 409 is fatal)
#
# - Single admin actor: All RBGG operations are executed by a single admin
#   identity. There are no concurrent writers in the same project.
# - Pristine-state expectation: RBGG init/creation flows assume the project
#   is pristine for the resources they manage. If a resource "already exists"
#   (HTTP 409), that's treated as state drift or prior manual activity.
# - Policy: All HTTP 409 Conflict responses are fatal (buc_die_now). We do not
#   treat 409 as idempotent success anywhere in RBGG.
#   If you see a 409, resolve state drift first (destroy/reset), then rerun.
# ----------------------------------------------------------------------

set -euo pipefail

# Multiple inclusion detection
test -z "${ZRBGG_SOURCED:-}" || buc_die_now "Module rbgg multiply sourced - check sourcing hierarchy"
ZRBGG_SOURCED=1

######################################################################
# Internal Functions (zrbgg_*)

zrbgg_kindle() {
  test -z "${ZRBGG_KINDLED:-}" || buc_die_now "Module rbgg already kindled"

  test -n "${RBDC_DEPOT_PROJECT_ID:-}"     || buc_die_now "RBDC_DEPOT_PROJECT_ID is not set"
  test   "${#RBDC_DEPOT_PROJECT_ID}" -gt 0 || buc_die_now "RBDC_DEPOT_PROJECT_ID is empty"

  buc_log_args 'Ensure dependencies are kindled first'
  zrbgc_sentinel
  zrbgo_sentinel
  zrbuh_sentinel
  zrbgi_sentinel

  # Infix values for HTTP operations
  readonly ZRBGG_INFIX_LIST_LIENS="list_liens"
  readonly ZRBGG_INFIX_PROJECT_DELETE="project_delete"
  readonly ZRBGG_INFIX_PROJECT_STATE="project_state"
  readonly ZRBGG_INFIX_PROJECT_RESTORE="project_restore"

  readonly ZRBGG_KINDLED=1
}

zrbgg_sentinel() {
  test "${ZRBGG_KINDLED:-}" = "1" || buc_die_now "Module rbgg not kindled - call zrbgg_kindle first"
}

######################################################################
# External Functions (rbgg_*)

rbgg_destroy_project() {
  zrbgg_sentinel
  buc_doc_brief "DEPRECATED: Use rbgp_project_delete instead - moved to Payor module for billing/destructive ops"
  buc_doc_shown || return 0

  buc_warn "========================================================================"
  buc_warn "DEPRECATION NOTICE: rbgg_destroy_project is deprecated"
  buc_warn "========================================================================"
  buc_warn ""
  buc_warn "Project deletion has been moved to the Payor module which handles"
  buc_warn "all billing and destructive lifecycle operations."
  buc_warn ""
  buc_warn "Use instead:"
  buc_warn "  rbgp_project_delete - Full project deletion with proper safeguards"
  buc_warn ""
  buc_warn "The Payor module provides additional features like lien management,"
  buc_warn "billing detachment, and project restoration capabilities."
  buc_warn "========================================================================"

  buc_die_now "Function moved to Payor module - use rbgp_project_delete"

  if test "${DEBUG_ONLY:-0}" != "1"; then
    buc_die_now "This dangerous operation requires DEBUG_ONLY=1 environment variable"
  fi

  buc_step 'Mint admin OAuth token'
  local zSECRET_token
  zSECRET_token=$(rbau_token_capture "${RBCC_mantle_governor}") || rbau_don_die "${RBCC_mantle_governor}"

  buc_step 'Triple confirmation required'
  buc_warn ""
  buc_warn "========================================================================"
  buc_warn "CRITICAL WARNING: You are about to PERMANENTLY DELETE the entire project:"
  buc_warn "  Project: ${RBDC_DEPOT_PROJECT_ID}"
  buc_warn "This will:"
  buc_warn "  - Delete ALL resources in the project"
  buc_warn "  - Delete ALL data permanently"
  buc_warn "  - Break billing associations"
  buc_warn "  - Make the project unusable immediately"
  buc_warn "  - Cannot be undone after 30-day grace period"
  buc_warn "========================================================================"
  buc_warn ""

  buc_require "Type the exact project ID to confirm deletion" "${RBDC_DEPOT_PROJECT_ID}"
  buc_require "Confirm you understand this DELETES EVERYTHING in the project" "DELETE-EVERYTHING"
  buc_require "Final confirmation - type OBLITERATE to proceed" "OBLITERATE"

  buc_step 'Check for liens (will block deletion)'
  rbuh_json "GET" "${RBGC_API_ROOT_CRM}${RBGC_CRM_V1}/liens?parent=projects/${RBDC_DEPOT_PROJECT_ID}" "${zSECRET_token}" "${ZRBGG_INFIX_LIST_LIENS}"
  rbuh_require_ok "List liens" "${ZRBGG_INFIX_LIST_LIENS}"

  local z_lien_count
  z_lien_count=$(rbuh_json_field_capture "${ZRBGG_INFIX_LIST_LIENS}" '.liens // [] | length') || buc_die_now "Failed to parse liens response"

  if test "${z_lien_count}" -gt 0; then
    buc_step 'BLOCKED: Liens exist on project'
    buc_warn "Project has ${z_lien_count} lien(s) that prevent deletion"
    buc_warn "You must remove all liens first:"
    buc_code "  gcloud resource-manager liens list --project=${RBDC_DEPOT_PROJECT_ID}"
    buc_code "  gcloud resource-manager liens delete LIEN_NAME --project=${RBDC_DEPOT_PROJECT_ID}"
    buc_warn "Then re-run this command."
    buc_die_now "Cannot proceed with active liens"
  fi

  buc_step 'Delete project (immediate lifecycle change to DELETE_REQUESTED)'
  rbuh_json "DELETE" "${RBGD_API_CRM_DELETE_PROJECT}" "${zSECRET_token}" "${ZRBGG_INFIX_PROJECT_DELETE}"
  rbuh_require_ok "Delete project" "${ZRBGG_INFIX_PROJECT_DELETE}"

  buc_step 'Verify deletion state'
  rbuh_json "GET" "${RBGD_API_CRM_GET_PROJECT}" "${zSECRET_token}" "${ZRBGG_INFIX_PROJECT_STATE}"
  rbuh_require_ok "Get project state" "${ZRBGG_INFIX_PROJECT_STATE}"

  local z_lifecycle_state
  z_lifecycle_state=$(rbuh_json_field_capture "${ZRBGG_INFIX_PROJECT_STATE}" '.lifecycleState // "UNKNOWN"') || buc_die_now "Failed to parse project state"

  if test "${z_lifecycle_state}" = "DELETE_REQUESTED"; then
    buc_success "Project successfully marked for deletion"
    buc_step "Project Status: ${z_lifecycle_state}"
    buc_step "Grace period: Up to 30 days"
    buc_code "To restore (if still possible): rbgg_restore_project"
    buc_step "WARNING: Project is now unusable but may remain visible in listings"
  else
    buc_die_now "Unexpected project state after deletion: ${z_lifecycle_state}"
  fi
}

rbgg_restore_project() {
  zrbgg_sentinel
  buc_doc_brief "Attempt to restore a deleted project within the 30-day grace period"
  buc_doc_shown || return 0

  buc_step 'Mint admin OAuth token'
  local zSECRET_token
  zSECRET_token=$(rbau_token_capture "${RBCC_mantle_governor}") || rbau_don_die "${RBCC_mantle_governor}"

  buc_step 'Check current project state'
  rbuh_json "GET" "${RBGD_API_CRM_GET_PROJECT}" "${zSECRET_token}" "${ZRBGG_INFIX_PROJECT_STATE}"

  if ! rbuh_code_ok_predicate "${ZRBGG_INFIX_PROJECT_STATE}"; then
    buc_die_now "Cannot access project - it may have been permanently deleted or never existed"
  fi

  local z_lifecycle_state
  z_lifecycle_state=$(rbuh_json_field_capture "${ZRBGG_INFIX_PROJECT_STATE}" '.lifecycleState // "UNKNOWN"') || buc_die_now "Failed to parse project state"

  if test "${z_lifecycle_state}" != "DELETE_REQUESTED"; then
    buc_die_now "Project state is ${z_lifecycle_state} - can only restore projects in DELETE_REQUESTED state"
  fi

  buc_step 'Confirm restoration'
  buc_log_args "Project Status: ${z_lifecycle_state}"
  buc_log_args "Attempting to restore project: ${RBDC_DEPOT_PROJECT_ID}"
  buc_log_args "WARNING: Restore may fail if deletion process has already started"
  buc_require "Confirm restoration of project" "RESTORE"

  buc_step 'Attempt project restoration'
  rbuh_json "POST" "${RBGD_API_CRM_UNDELETE_PROJECT}" "${zSECRET_token}" "${ZRBGG_INFIX_PROJECT_RESTORE}"
  if rbuh_code_ok_predicate                                                    "${ZRBGG_INFIX_PROJECT_RESTORE}"; then
    buc_step 'Verify restoration'
    rbuh_json "GET" "${RBGD_API_CRM_GET_PROJECT}" "${zSECRET_token}" "${ZRBGG_INFIX_PROJECT_STATE}"
    rbuh_require_ok "Get restored project state"               "${ZRBGG_INFIX_PROJECT_STATE}"

    z_lifecycle_state=$(rbuh_json_field_capture "${ZRBGG_INFIX_PROJECT_STATE}" '.lifecycleState // "UNKNOWN"') || buc_die_now "Failed to parse restored project state"

    if test "${z_lifecycle_state}" = "${RBGC_STATE_ACTIVE}"; then
      buc_success "Project successfully restored to ACTIVE state"
      buc_log_args "Project Status: ${z_lifecycle_state}"
      buc_log_args "Project is now usable again"
    else
      buc_die_now "Restoration completed but project state is unexpected: ${z_lifecycle_state}"
    fi
  else
    local z_error_msg
    local z_error_msg_status=0
    z_error_msg=$(rbuh_json_field_capture "${ZRBGG_INFIX_PROJECT_RESTORE}" '.error.message // "Unknown error"') || z_error_msg_status=$?
    test "${z_error_msg_status}" -eq 0 || z_error_msg="Failed to parse error"
    buc_die_now "Project restoration failed: ${z_error_msg}"
  fi
}

# eof

