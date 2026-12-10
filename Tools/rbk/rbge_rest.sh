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
# Recipe Bottle Google REST - LRO polling and API-enable patterns over rbuh

set -euo pipefail

# Multiple inclusion detection
test -z "${ZRBGE_SOURCED:-}" || buc_die_now "Module rbge multiply sourced - check sourcing hierarchy"
ZRBGE_SOURCED=1

######################################################################
# Internal Functions (zrbge_*)

zrbge_kindle() {
  test -z "${ZRBGE_KINDLED:-}" || buc_die_now "Module rbge already kindled"

  # Ensure dependency kindled first (rbuh owns the HTTP temp-file machinery rbge consumes)
  zrbuh_sentinel

  readonly ZRBGE_KINDLED=1
}

zrbge_sentinel() {
  test "${ZRBGE_KINDLED:-}" = "1" || buc_die_now "Module rbge not kindled - call zrbge_kindle first"
}

######################################################################
# Capture Functions

rbge_error_message_capture() {
  zrbge_sentinel
  local -r z_infix="${1:-}"
  test -n "${z_infix}" || return 1
  rbuh_json_valid_predicate "${z_infix}" || return 1

  local z_message
  z_message=$(rbuh_json_field_capture "${z_infix}" '.error.message') || return 1
  echo "${z_message}"
}

######################################################################
# External / RBTOE Pattern Functions

# Apply a propagation delay when the infix's response says the resource was newly created
rbge_newly_created_delay() {
  zrbge_sentinel

  local -r z_infix="${1:-}"
  local -r z_resource="${2:-}"
  local -r z_delay="${3:-}"

  buc_doc_brief "Wait out propagation when the infix's response says the resource was newly created"
  buc_doc_param "infix"    "Infix whose registered HTTP code is read"
  buc_doc_param "resource" "Resource named in the step message"
  buc_doc_param "delay"    "Seconds to wait for propagation"
  buc_doc_shown || return 0

  test -n "${z_infix}"    || buc_die_now "rbge_newly_created_delay: infix required"
  test -n "${z_resource}" || buc_die_now "rbge_newly_created_delay: resource required"
  test -n "${z_delay}"    || buc_die_now "rbge_newly_created_delay: delay required"

  local z_code
  z_code=$(rbuh_code_capture "${z_infix}") || buc_die_now "rbge_newly_created_delay: failed to read HTTP code for ${z_infix}"

  if test "${z_code}" = "200" || test "${z_code}" = "201"; then
    buc_step "Resource ${z_resource} newly created, waiting ${z_delay}s for propagation"
    sleep "${z_delay}" || buc_die_now "rbge_newly_created_delay: failed to wait ${z_delay}s for ${z_resource}"
  fi
}

# zrbge_lro_error_check LABEL INFIX — a done operation reports its failure by
# carrying an error, whatever the error holds, so the error's presence is read
# and never its message alone: a present error dies, naming its message where
# one reads and the error itself otherwise; an absent one returns; a read that
# fails dies.
zrbge_lro_error_check() {
  zrbge_sentinel

  local -r z_label="${1:-}"
  local -r z_infix="${2:-}"
  test -n "${z_label}" || buc_die_now "zrbge_lro_error_check: label required"
  test -n "${z_infix}" || buc_die_now "zrbge_lro_error_check: infix required"

  local -r z_resp_file="${ZRBUH_PREFIX}${z_infix}${ZRBUH_POSTFIX_JSON}"
  local z_error=""
  local z_error_status=0
  z_error=$(rbuh_json_field_capture "${z_infix}" '.error | tojson') || z_error_status=$?
  if test "${z_error_status}" -ne 0; then
    test "${z_error}" = "${RBUH_refusal_absent}" \
      || buc_die_now "${z_label}: the operation's error could not be read — response saved: ${z_resp_file}"
    return 0
  fi

  local z_message=""
  local z_message_status=0
  z_message=$(rbuh_json_field_capture "${z_infix}" '.error.message') || z_message_status=$?
  test "${z_message_status}" -eq 0 || z_message="${z_error}"
  buc_warn "${z_label}: LRO completed with error — response saved: ${z_resp_file}"
  buc_die_now "${z_label}: ${z_message}"
}

# POST + strict LRO handling (no heuristics)
rbge_lro_ok() {
  zrbge_sentinel

  local -r z_label="${1:-}"
  local -r zSECRET_token="${2:-}"
  local -r z_post_url="${3:-}"
  local -r z_infix="${4:-}"
  local -r z_body="${5:-}"
  local -r z_name_jq="${6:-}"
  local -r z_poll_root="${7:-}"
  local -r z_op_prefix="${8:-}"
  local -r z_poll_interval="${9:-${RBGC_EVENTUAL_CONSISTENCY_SEC}}"
  local -r z_timeout="${10:-${RBGC_MAX_CONSISTENCY_SEC}}"

  buc_doc_brief "POST a request and await its long-running operation, dying on any error the operation reports"
  buc_doc_param "label"         "What the request does, for the log and the die message"
  buc_doc_param "token"         "OAuth bearer token"
  buc_doc_param "post_url"      "URL the request is POSTed to"
  buc_doc_param "infix"         "Temp-file infix the POST registers under, and the polls extend"
  buc_doc_oparm "body"          "Request body file; empty sends no body"
  buc_doc_param "name_jq"       "jq path to the operation name in the POST response"
  buc_doc_param "poll_root"     "Versioned API root the operation is polled under"
  buc_doc_oparm "op_prefix"     "Prefix a legacy bare operation name is polled under; empty applies none"
  buc_doc_oparm "poll_interval" "Seconds between polls, by default RBGC_EVENTUAL_CONSISTENCY_SEC"
  buc_doc_oparm "timeout"       "Seconds before the poll dies, by default RBGC_MAX_CONSISTENCY_SEC"
  buc_doc_shown || return 0

  test -n "${z_label}"     || buc_die_now "rbge_lro_ok: label required"
  test -n "${zSECRET_token}"     || buc_die_now "rbge_lro_ok: token required"
  test -n "${z_post_url}"  || buc_die_now "rbge_lro_ok: post_url required"
  test -n "${z_infix}"     || buc_die_now "rbge_lro_ok: infix required"
  test -n "${z_name_jq}"   || buc_die_now "rbge_lro_ok: name_jq required"
  test -n "${z_poll_root}" || buc_die_now "rbge_lro_ok: poll_root required"
  case "${z_poll_interval}" in ''|*[!0123456789]*) buc_die_now "rbge_lro_ok: poll_interval must be decimal seconds, got: ${z_poll_interval}" ;; esac
  case "${z_timeout}"       in ''|*[!0123456789]*) buc_die_now "rbge_lro_ok: timeout must be decimal seconds, got: ${z_timeout}" ;; esac

  buc_log_args '1) POST the request'
  rbuh_json "POST" "${z_post_url}" "${zSECRET_token}" "${z_infix}" "${z_body}"
  rbuh_require_ok "${z_label}" "${z_infix}"

  local z_post_code
  z_post_code=$(rbuh_code_capture "${z_infix}") || buc_die_now "${z_label}: failed to read HTTP code for ${z_infix}"
  if test "${z_post_code}" = "204"; then
    buc_log_args 'HTTP 204 carries no body -> non-LRO success'
    return 0
  fi

  local z_done=""
  local z_done_status=0
  z_done=$(rbuh_json_field_capture "${z_infix}" ".done") || z_done_status=$?
  test "${z_done_status}" -eq 0 || z_done=""
  if test "${z_done}" = "true"; then
    zrbge_lro_error_check "${z_label}" "${z_infix}"
    buc_log_args 'Immediate-done response -> success (no polling)'
    return 0
  fi

  buc_log_args '2) Extract op name (or return if not an LRO)'
  local z_name_status=0
  local z_name
  z_name=$(rbuh_json_field_capture "${z_infix}" "${z_name_jq}") || z_name_status=$?
  if test "${z_name_status}" -ne 0; then
    test "${z_name}" = "${RBUH_refusal_absent}" \
      || buc_die_now "${z_label}: failed to read the operation name from ${z_infix}"
    buc_log_args 'No LRO name present - treat as non-LRO success'
    return 0
  fi
  buc_log_args '3) Build poll URL based on operation name format'
  local z_poll_url=""
  if [[ "${z_name}" =~ ^projects/.*/locations/.*/operations/ ]]; then
    buc_log_args '  Regional operation with fully-qualified name'
    z_poll_url="${z_poll_root}/${z_name}"
  elif [[ "${z_name}" =~ ^projects/.*/operations/ ]]; then
    buc_log_args '  Global operation with project prefix'
    z_poll_url="${z_poll_root}/${z_name}"
  elif test -n "${z_op_prefix}" && [[ ! "${z_name}" =~ ^"${z_op_prefix}" ]]; then
    buc_log_args '  Legacy format - apply prefix (not already present)'
    z_poll_url="${z_poll_root}/${z_op_prefix}${z_name}"
  else
    buc_log_args '  Use name as-is under versioned root'
    z_poll_url="${z_poll_root}/${z_name}"
  fi
  buc_log_args "Poll URL: ${z_poll_url}"

  buc_log_args '4) Poll until done or timeout'
  local z_elapsed=0
  local z_poll_infix=""
  while :; do
    sleep "${z_poll_interval}" || buc_die_now "${z_label}: failed to pause between polls"
    z_elapsed=$((z_elapsed + 10#${z_poll_interval}))

    z_poll_infix="${z_infix}-poll-${z_elapsed}s"
    rbuh_json "GET" "${z_poll_url}" "${zSECRET_token}" "${z_poll_infix}"

    local z_code=""
    local z_code_status=0
    z_code=$(rbuh_code_capture "${z_poll_infix}") || z_code_status=$?
    test "${z_code_status}" -eq 0 || z_code=""
    test "${z_code}" = "200" || buc_die_now "${z_label}: poll failed (HTTP ${z_code})"

    local z_done_status=0
    z_done=$(rbuh_json_field_capture "${z_poll_infix}" ".done") || z_done_status=$?
    test "${z_done_status}" -eq 0 || z_done=""
    if test "${z_done}" = "true"; then
      zrbge_lro_error_check "${z_label}" "${z_poll_infix}"
      buc_log_args "${z_label}: operation completed after ${z_elapsed}s"
      return 0
    fi

    test "${z_elapsed}" -lt "${z_timeout}" || buc_die_now "${z_label}: timeout after ${z_timeout}s"
    buc_log_args "Still running at ${z_elapsed}s..."
  done
}

# RBTOE: API Enable Pattern
# Ensures a specified Google Cloud API is enabled in a project with idempotent behavior
rbge_api_enable() {
  zrbge_sentinel

  local -r z_api_service="${1:-}"
  local -r z_project_id="${2:-}"
  local -r zSECRET_token="${3:-}"

  buc_doc_brief "Enable a Google Cloud API in a project, idempotently, and confirm it reads enabled"
  buc_doc_param "api_service" "API service name, without its googleapis.com suffix"
  buc_doc_param "project_id"  "Project the API is enabled in"
  buc_doc_param "token"       "OAuth bearer token"
  buc_doc_shown || return 0

  test -n "${z_api_service}" || buc_die_now "rbge_api_enable: API service name required"
  test -n "${z_project_id}" || buc_die_now "rbge_api_enable: project ID required"
  test -n "${zSECRET_token}" || buc_die_now "rbge_api_enable: access token required"

  buc_log_args "Enabling API ${z_api_service} in project ${z_project_id}"

  local -r z_enable_url="https://serviceusage.googleapis.com/v1/projects/${z_project_id}/services/${z_api_service}.googleapis.com:enable"
  local -r z_poll_root="https://serviceusage.googleapis.com/v1"

  # Whole-attempt retry over the serviceusage INTERNAL flake — RBr_4e7
  # (signature) / RBr_d21 (membrane).
  local z_attempt=1
  local z_infix=""
  local z_lro_resp_file=""
  while :; do
    z_infix="api-enable-${z_api_service}-a${z_attempt}"

    # Attempt to enable the API
    rbuh_json "POST" "${z_enable_url}" "${zSECRET_token}" "${z_infix}" ""

    local z_code
    z_code=$(rbuh_code_capture "${z_infix}") || buc_die_now "rbge_api_enable: failed to read HTTP code"

    case "${z_code}" in
      200|201|204)
        buc_log_args "API enable request successful (HTTP ${z_code})"
        ;;
      400)
        # Check if already enabled
        local z_err_status=0
        local z_err
        z_err=$(rbge_error_message_capture "${z_infix}") || z_err_status=$?
        test "${z_err_status}" -eq 0 || z_err="Unknown error"
        if [[ "${z_err}" =~ already.enabled ]]; then
          buc_log_args "API ${z_api_service} already enabled"
          return 0
        else
          buc_die_now "rbge_api_enable (HTTP ${z_code}): ${z_err}"
        fi
        ;;
      *)
        local z_err_status=0
        local z_err
        z_err=$(rbge_error_message_capture "${z_infix}") || z_err_status=$?
        test "${z_err_status}" -eq 0 || z_err="Unknown error"
        buc_die_now "rbge_api_enable (HTTP ${z_code}): ${z_err}"
        ;;
    esac

    # Await the enable LRO inline when one was returned (non-LRO response -> done)
    local z_final_infix="${z_infix}"
    local z_operation_name_status=0
    local z_operation_name
    z_operation_name=$(rbuh_json_field_capture "${z_infix}" ".name") || z_operation_name_status=$?
    test "${z_operation_name_status}" -eq 0 || z_operation_name=""

    if test -n "${z_operation_name}"; then
      local z_done_status=0
      local z_done
      z_done=$(rbuh_json_field_capture "${z_final_infix}" ".done") || z_done_status=$?
      test "${z_done_status}" -eq 0 || z_done=""

      local z_elapsed=0
      while test "${z_done}" != "true"; do
        test "${z_elapsed}" -lt "${RBGC_MAX_CONSISTENCY_SEC}" || buc_die_now "API Enable ${z_api_service}: timeout after ${z_elapsed}s"
        sleep "${RBGC_EVENTUAL_CONSISTENCY_SEC}" || buc_die_now "API Enable ${z_api_service}: failed to pause between polls"
        z_elapsed=$((z_elapsed + RBGC_EVENTUAL_CONSISTENCY_SEC))

        z_final_infix="${z_infix}-poll-${z_elapsed}s"
        rbuh_json "GET" "${z_poll_root}/${z_operation_name}" "${zSECRET_token}" "${z_final_infix}"

        local z_poll_code_status=0
        local z_poll_code
        z_poll_code=$(rbuh_code_capture "${z_final_infix}") || z_poll_code_status=$?
        test "${z_poll_code_status}" -eq 0 || z_poll_code=""
        test "${z_poll_code}" = "200" || buc_die_now "API Enable ${z_api_service}: poll failed (HTTP ${z_poll_code})"

        local z_done_status=0
        z_done=$(rbuh_json_field_capture "${z_final_infix}" ".done") || z_done_status=$?
        test "${z_done_status}" -eq 0 || z_done=""
      done
    fi

    local z_lro_error_status=0
    local z_lro_error
    z_lro_error=$(rbuh_json_field_capture "${z_final_infix}" '.error.message // empty') || z_lro_error_status=$?
    test "${z_lro_error_status}" -eq 0 || z_lro_error=""

    test -n "${z_lro_error}" || break

    z_lro_resp_file="${ZRBUH_PREFIX}${z_final_infix}${ZRBUH_POSTFIX_JSON}"
    buc_warn "API Enable ${z_api_service}: LRO completed with error — response saved: ${z_lro_resp_file}"

    local z_lro_code_status=0
    local z_lro_code
    z_lro_code=$(rbuh_json_field_capture "${z_final_infix}" '.error.code // empty') || z_lro_code_status=$?
    test "${z_lro_code_status}" -eq 0 || z_lro_code=""

    test "${z_lro_code}" = "13" || buc_die_now "API Enable ${z_api_service}: ${z_lro_error}"
    test "${z_attempt}" -lt "${RBGC_API_ENABLE_RETRY_ATTEMPTS}" || buc_die_now "API Enable ${z_api_service}: INTERNAL persisted through ${z_attempt} attempts: ${z_lro_error}"

    buc_warn "API Enable ${z_api_service}: transient INTERNAL (attempt ${z_attempt}/${RBGC_API_ENABLE_RETRY_ATTEMPTS}) — retrying in ${RBGC_API_ENABLE_RETRY_PAUSE_SEC}s"
    sleep "${RBGC_API_ENABLE_RETRY_PAUSE_SEC}" || buc_die_now "API Enable ${z_api_service}: failed to pause before retry"
    z_attempt=$((z_attempt + 1))
  done

  # Verify API is enabled
  local -r z_verify_infix="api-verify-${z_api_service}"
  local -r z_verify_url="https://serviceusage.googleapis.com/v1/projects/${z_project_id}/services/${z_api_service}.googleapis.com"

  rbuh_json "GET" "${z_verify_url}" "${zSECRET_token}" "${z_verify_infix}" ""
  rbuh_require_ok "API Enable Verify ${z_api_service}" "${z_verify_infix}"

  local z_state
  z_state=$(rbuh_json_field_capture "${z_verify_infix}" ".state") || buc_die_now "Failed to read API state"

  if test "${z_state}" != "ENABLED"; then
    buc_die_now "API ${z_api_service} not enabled after request (state: ${z_state})"
  fi

  buc_log_args "API ${z_api_service} confirmed enabled"
}

# The first read of an API this run just enabled, a GET registered under the
# infix. While it is answered 403 in the surveyed words of an API not yet
# enabled (RBGC_API_DISABLED_SIGNATURE), the read is asked again under the
# propagation backoff, said once on the console, and at the deadline dies in
# Google's words. Any other answer returns at once, registered under the infix
# for the caller to judge, so a true refusal still dies there in Google's words
# — RBr_a5m (signature) / RBr_m50 (membrane).
rbge_api_first_read() {
  zrbge_sentinel

  local -r z_label="${1:-}"
  local -r z_url="${2:-}"
  local -r zSECRET_token="${3:-}"
  local -r z_infix="${4:-}"

  buc_doc_brief "GET the first read of an API just enabled, asking again while Google answers that the API is not yet enabled"
  buc_doc_param "label" "What the read is, for the console and the die message"
  buc_doc_param "url"   "Endpoint read with GET"
  buc_doc_param "token" "OAuth bearer token"
  buc_doc_param "infix" "Temp-file infix the last answer registers under"
  buc_doc_shown || return 0

  test -n "${z_label}"       || buc_die_now "rbge_api_first_read: label required"
  test -n "${z_url}"         || buc_die_now "rbge_api_first_read: url required"
  test -n "${zSECRET_token}" || buc_die_now "rbge_api_first_read: token required"
  test -n "${z_infix}"       || buc_die_now "rbge_api_first_read: infix required"

  # Elapsed is read off the wall clock, as rbuh_poll_until_ok reads it.
  local -r z_clock_file="${ZRBUH_PREFIX}${z_infix}_first_read_clock.txt"
  date +%s > "${z_clock_file}" || buc_die_now "${z_label}: failed to read the clock"
  local z_start
  z_start=$(<"${z_clock_file}") || buc_die_now "${z_label}: failed to read: ${z_clock_file}"
  case "${z_start}" in ''|*[!0123456789]*) buc_die_now "${z_label}: the clock read is not decimal: ${z_start}" ;; esac

  local z_now=""
  local z_elapsed=0
  local z_delay="${RBGC_PROPAGATION_INITIAL_DELAY_SEC}"
  local z_said_wait=0
  local z_code=""
  local z_message=""
  while :; do
    rbuh_json "GET" "${z_url}" "${zSECRET_token}" "${z_infix}"

    local z_code_status=0
    z_code=$(rbuh_code_capture "${z_infix}") || z_code_status=$?
    test "${z_code_status}" -eq 0 || return 0
    test "${z_code}" = "403" || return 0

    local z_message_status=0
    z_message=$(rbge_error_message_capture "${z_infix}") || z_message_status=$?
    test "${z_message_status}" -eq 0 || return 0
    [[ "${z_message}" =~ ${RBGC_API_DISABLED_SIGNATURE} ]] || return 0

    date +%s > "${z_clock_file}" || buc_die_now "${z_label}: failed to read the clock"
    z_now=$(<"${z_clock_file}") || buc_die_now "${z_label}: failed to read: ${z_clock_file}"
    case "${z_now}" in ''|*[!0123456789]*) buc_die_now "${z_label}: the clock read is not decimal: ${z_now}" ;; esac
    z_elapsed=$(( 10#${z_now} - 10#${z_start} ))

    test "${z_elapsed}" -lt "${RBGC_PROPAGATION_DEADLINE_SEC}" \
      || buc_die_now "${z_label} (HTTP ${z_code}), still refused after ${z_elapsed}s: ${z_message}"

    if test "${z_said_wait}" = "0"; then
      buc_info "${z_label}: Google answers that the API is not yet enabled, the enable still reaching it; waiting up to ${RBGC_PROPAGATION_DEADLINE_SEC}s"
      z_said_wait=1
    fi
    buc_log_args "${z_label}: not yet enabled at ${z_elapsed}s, asking again in ${z_delay}s"
    sleep "${z_delay}" || buc_die_now "${z_label}: failed to pause between reads"
    z_delay=$((z_delay * 2))
    test "${z_delay}" -le "${RBGC_PROPAGATION_MAX_DELAY_SEC}" || z_delay="${RBGC_PROPAGATION_MAX_DELAY_SEC}"
  done
}

# eof
