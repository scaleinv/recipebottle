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
# Recipe Bottle Utility HTTP - JSON REST, polling, and shared temp-file machinery

set -euo pipefail

# The curl codes this module branches on, from rb's generated constants. The
# sourced file carries its own inclusion guard, so a sibling sourcing it costs
# nothing.
source "${BASH_SOURCE[0]%/*}/../rbc0/rbcg_breviary.sh" || buc_die_now "Failed to source rbcg_breviary.sh"

# Multiple inclusion detection
test -z "${ZRBUH_SOURCED:-}" || buc_die_now "Module rbuh multiply sourced - check sourcing hierarchy"
ZRBUH_SOURCED=1

# The word rbuh_json_field_capture prints ahead of its return 1 when the field
# reads empty or null, so a caller parts a field the response lacks from a read
# that failed, which prints nothing.
readonly RBUH_refusal_absent="absent"

######################################################################
# Internal Functions (zrbuh_*)

zrbuh_kindle() {
  test -z "${ZRBUH_KINDLED:-}" || buc_die_now "Module rbuh already kindled"

  buv_dir_exists "${BURD_TEMP_DIR}"

  # Ensure dependencies kindled first
  zrbgc_sentinel
  zrbgo_sentinel

  # Module prefix for temp files (rbuh owns the shared HTTP temp-file machinery)
  readonly ZRBUH_PREFIX="${BURD_TEMP_DIR}/rbuh_"

  # Infix postfixes for HTTP operations
  readonly ZRBUH_POSTFIX_JSON="_u_resp.json"
  readonly ZRBUH_POSTFIX_CODE="_u_code.txt"

  # Validate eventual consistency settings from rbgc
  test -n "${RBGC_EVENTUAL_CONSISTENCY_SEC:-}" || buc_die_now "RBGC_EVENTUAL_CONSISTENCY_SEC unset"
  test -n "${RBGC_MAX_CONSISTENCY_SEC:-}"      || buc_die_now "RBGC_MAX_CONSISTENCY_SEC unset"
  test -n "${RBGC_GONE_CONFIRM_STREAK:-}"      || buc_die_now "RBGC_GONE_CONFIRM_STREAK unset"

  readonly ZRBUH_KINDLED=1
}

zrbuh_sentinel() {
  test "${ZRBUH_KINDLED:-}" = "1" || buc_die_now "Module rbuh not kindled - call zrbuh_kindle first"
}

# HTTP fault-injection seam (buorb_ is RB's buo segment) —
# the regime-poison analogue for HTTP. The seam is one membrane in rbuh_json,
# the single JSON-REST path every Google call crosses, applied after the
# transport succeeds and before the code file is registered for capture. Under
# RBCC_tweak_http_fault, BURE_TWEAK_VALUE is "INFIX=CODE": when this request's
# infix equals INFIX, the captured HTTP code is overwritten with CODE, so every
# downstream reader (rbuh_code_capture, rbuh_require_ok, rbuh_code_ok_predicate)
# sees the forced code and the caller's error path runs for real. The spec is
# validated before the infix match, so a malformed value dies loud even when
# aimed elsewhere; any other infix, and any other tweak occupying the slot,
# rides inert. BURE_TWEAK_NAME is the optional test-seam slot, so its presence
# check is guarded; the tweak name is rbcc tinder sourced before rbuh, so its
# reference stays unguarded — a typo dies under set -u rather than silently
# matching nothing.
zrbuh_fault_apply() {
  zrbuh_sentinel

  local -r z_infix="${1:-}"
  local -r z_code_file="${2:-}"
  test -n "${z_infix}"     || buc_die_now "http fault: infix required"
  test -n "${z_code_file}" || buc_die_now "http fault: code file required"
  test -n "${BURE_TWEAK_NAME:-}" || return 0
  test "${BURE_TWEAK_NAME}" = "${RBCC_tweak_http_fault}" || return 0

  local -r z_spec="${BURE_TWEAK_VALUE:-}"
  test -n "${z_spec}" || buc_die_now "http fault: BURE_TWEAK_VALUE required ('INFIX=CODE')"
  local -r z_target="${z_spec%%=*}"
  local -r z_forced="${z_spec#*=}"
  test "${z_target}" != "${z_spec}" || buc_die_now "http fault: BURE_TWEAK_VALUE must be 'INFIX=CODE', got '${z_spec}'"
  test -n "${z_target}"             || buc_die_now "http fault: empty INFIX in '${z_spec}'"
  [[ "${z_forced}" =~ ^[0-9]{3}$ ]] \
    || buc_die_now "http fault: forced code must be a 3-digit HTTP code, got '${z_forced}'"

  test "${z_infix}" = "${z_target}" || return 0

  printf '%s' "${z_forced}" > "${z_code_file}" || buc_die_now "http fault: cannot write forced code"
  buc_log_args "http fault: forced HTTP ${z_forced} for infix ${z_infix}"
}

# The one road a bearer request takes. curl reads its header list from its
# standard input through the secret pipe, the Authorization header first and
# the caller's further header lines after it, so the token stands in no
# process's arguments; the response body goes to the response file by curl's
# own output option, and the HTTP code comes back on the substitution's stdout
# and is written to the code file. HEAD is sent as curl's head request, every
# other method by name. The further headers are the caller's whole lines,
# newline-separated, or none when empty; a body file is sent as given, never
# from standard input, which carries the headers; follow makes curl follow
# redirects. Returns curl's own status for the caller to classify.
# Args: method url token headers resp_file code_file stderr_file body_file follow
zrbuh_bearer_request() {
  zrbuh_sentinel

  local -r z_method="${1:-}"
  local -r z_url="${2:-}"
  local -r zSECRET_token="${3:-}"
  local -r z_headers="${4:-}"
  local -r z_resp_file="${5:-}"
  local -r z_code_file="${6:-}"
  local -r z_stderr_file="${7:-}"
  local -r z_body_file="${8:-}"
  local -r z_follow="${9:-}"

  test -n "${z_method}"        || buc_die_now "zrbuh_bearer_request: method required"
  test -n "${z_url}"           || buc_die_now "zrbuh_bearer_request: url required"
  test -n "${zSECRET_token}"   || buc_die_now "zrbuh_bearer_request: token required"
  test -n "${z_resp_file}"     || buc_die_now "zrbuh_bearer_request: resp_file required"
  test -n "${z_code_file}"     || buc_die_now "zrbuh_bearer_request: code_file required"
  test -n "${z_stderr_file}"   || buc_die_now "zrbuh_bearer_request: stderr_file required"
  test "${z_body_file}" != "-" || buc_die_now "zrbuh_bearer_request: the body cannot ride stdin, which carries the headers"

  local -a z_curl_options=("-sS" --connect-timeout "${RBCC_CURL_CONNECT_TIMEOUT_SEC}" --max-time "${RBCC_CURL_MAX_TIME_SEC}" -H @-)
  if test "${z_method}" = "HEAD"; then
    z_curl_options+=("--head")
  else
    z_curl_options+=("-X" "${z_method}")
  fi
  test -z "${z_body_file}" || z_curl_options+=("-d" @"${z_body_file}")
  case "${z_follow}" in
    "")     ;;
    follow) z_curl_options+=("-L") ;;
    *)      buc_die_now "zrbuh_bearer_request: follow must be empty or 'follow', got '${z_follow}'" ;;
  esac
  z_curl_options+=("-o" "${z_resp_file}" -w "%{http_code}")

  local zSECRET_headers="Authorization: Bearer ${zSECRET_token}"
  test -z "${z_headers}" || zSECRET_headers="${zSECRET_headers}"$'\n'"${z_headers}"
  local z_curl_status=0
  local z_code=""
  z_code=$(printf '%s' "${zSECRET_headers}" | curl "${z_curl_options[@]}" "${z_url}" 2>"${z_stderr_file}") || z_curl_status=$?
  printf '%s' "${z_code}" > "${z_code_file}" \
    || buc_die_now "zrbuh_bearer_request: cannot write the HTTP code to ${z_code_file} (curl exit ${z_curl_status})"

  return "${z_curl_status}"
}

######################################################################
# Predicate Functions

rbuh_json_valid_predicate() {
  zrbuh_sentinel
  local -r z_infix="${1:-}"
  test -n "${z_infix}" || return 1

  local -r z_json_file="${ZRBUH_PREFIX}${z_infix}${ZRBUH_POSTFIX_JSON}"
  test -f "${z_json_file}" || return 1

  jq -e . "${z_json_file}" >/dev/null 2>"${ZRBUH_PREFIX}${z_infix}_valid_stderr.txt" || return 1
}

# Boolean: true (0) when the captured HTTP code for an infix is a 2xx success
# (200/201/204 — the same success set rbuh_require_ok accepts). Unlike
# rbuh_require_ok it does not buc_die_now on failure; callers branch on the result.
rbuh_code_ok_predicate() {
  zrbuh_sentinel
  local -r z_infix="${1:-}"
  test -n "${z_infix}" || return 1

  local z_code
  z_code=$(rbuh_code_capture "${z_infix}") || return 1
  case "${z_code}" in
    200|201|204) return 0 ;;
    *)           return 1 ;;
  esac
}

######################################################################
# Capture Functions

rbuh_urlencode_capture() {
  zrbuh_sentinel
  local -r z_s="${1:-}"
  local z_out=""
  local z_i=0
  local z_c=""
  local z_hex=""

  buc_log_args "Percent encoding -> ${z_s}"

  while test "${z_i}" -lt "${#z_s}"; do
    z_c="${z_s:${z_i}:1}"
    case "${z_c}" in
      [ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._~-]) z_out="${z_out}${z_c}" ;;
      *) printf -v z_hex '%%%02X' "'${z_c}" || return 1; z_out="${z_out}${z_hex}" ;;
    esac
    z_i=$((z_i + 1))
  done

  buc_log_args "Encoded ${z_out}"
  test -n "${z_out}" || return 1
  echo "${z_out}"
}

# rbuh_json_field_capture INFIX JQ — the field the filter reads from an infix's
# response. A field reading empty or null refuses with RBUH_refusal_absent; a
# failed read refuses with nothing printed. A response that is empty or
# whitespace alone holds no document, so it is a failed read and never the
# absent word, though jq would read it without complaint.
rbuh_json_field_capture() {
  zrbuh_sentinel
  local -r z_infix="${1:-}"
  local -r z_jq="${2:-}"
  test -n "${z_infix}" || return 1
  test -n "${z_jq}"    || return 1
  local -r z_json_file="${ZRBUH_PREFIX}${z_infix}${ZRBUH_POSTFIX_JSON}"
  local z_body
  z_body=$(<"${z_json_file}")                           || return 1
  case "${z_body}" in
    *[![:space:]]*) : ;;
    *)              return 1 ;;
  esac
  local z_result
  z_result=$(jq -r "${z_jq}" "${z_json_file}")          || return 1
  local z_out="${z_result}"
  local z_refused=0
  if test -z "${z_result}" || test "${z_result}" = "null"; then
    z_out="${RBUH_refusal_absent}"
    z_refused=1
  fi
  echo "${z_out}"
  return "${z_refused}"
}

rbuh_code_capture() {
  zrbuh_sentinel
  local -r z_infix="${1:-}"
  test -n "${z_infix}" || return 1
  local -r z_file="${ZRBUH_PREFIX}${z_infix}${ZRBUH_POSTFIX_CODE}"
  local z_code
  z_code=$(<"${z_file}") || return 1
  test -n "${z_code}"    || return 1
  echo "${z_code}"
}

# rbuh_request_capture METHOD URL TOKEN HEADERS STDERR_FILE [BODY_FILE] — one
# bearer request whose response carries a secret, so it is held in memory and
# never written under the dispatch roots. The header list rides curl's
# standard input as on the module's bearer road, the Authorization header
# first and the caller's further lines, newline-separated, after it; a body
# file is sent as given. Emits the response body, a newline, then the HTTP
# code; a request curl cannot complete refuses, its exit status on the
# transcript.
rbuh_request_capture() {
  zrbuh_sentinel

  local -r z_method="${1:-}"
  local -r z_url="${2:-}"
  local -r zSECRET_token="${3:-}"
  local -r z_headers="${4:-}"
  local -r z_stderr_file="${5:-}"
  local -r z_body_file="${6:-}"

  test -n "${z_method}"        || return 1
  test -n "${z_url}"           || return 1
  test -n "${zSECRET_token}"   || return 1
  test -n "${z_stderr_file}"   || return 1
  test "${z_body_file}" != "-" || return 1

  local -a z_curl_options=("-sS" --connect-timeout "${RBCC_CURL_CONNECT_TIMEOUT_SEC}" --max-time "${RBCC_CURL_MAX_TIME_SEC}" -H @- -X "${z_method}")
  test -z "${z_body_file}" || z_curl_options+=("-d" @"${z_body_file}")
  z_curl_options+=("-w" "\n%{http_code}")

  local zSECRET_headers="Authorization: Bearer ${zSECRET_token}"
  test -z "${z_headers}" || zSECRET_headers="${zSECRET_headers}"$'\n'"${z_headers}"
  local z_curl_status=0
  local zSECRET_response=""
  zSECRET_response=$(printf '%s' "${zSECRET_headers}" | curl "${z_curl_options[@]}" "${z_url}" 2>"${z_stderr_file}") || z_curl_status=$?
  test "${z_curl_status}" -eq 0 \
    || { buc_log_args "Bearer request ${z_method} ${z_url} failed (curl exit ${z_curl_status}); see ${z_stderr_file}"; return 1; }

  echo "${zSECRET_response}"
}

######################################################################
# External Functions (rbuh_*)

# JSON REST helper through the bearer road: JSON accept and content-type
# headers on every request, a body or none
# Args: method url token infix [body_file]
rbuh_json() {
  zrbuh_sentinel

  local -r z_method="${1:-}"
  local -r z_url="${2:-}"
  local -r zSECRET_token="${3:-}"
  local -r z_infix="${4:-}"
  local -r z_body_file="${5:-}"

  buc_doc_brief "Send one JSON REST request, retrying transient curl failures, and register its response under the infix"
  buc_doc_param "method"    "HTTP method"
  buc_doc_param "url"       "Request URL"
  buc_doc_param "token"     "OAuth bearer token"
  buc_doc_param "infix"     "Temp-file infix the response and code register under"
  buc_doc_oparm "body_file" "Request body file, sent as JSON"
  buc_doc_shown || return 0

  test -n "${z_method}"      || buc_die_now "rbuh_json: method required"
  test -n "${z_url}"         || buc_die_now "rbuh_json: url required"
  test -n "${zSECRET_token}" || buc_die_now "rbuh_json: token required"
  test -n "${z_infix}"       || buc_die_now "rbuh_json: infix required"

  local -r z_headers="Accept: application/json"$'\n'"Content-Type: application/json"
  local z_curl_status=0
  local z_attempt=0
  local z_infix_u=""
  local z_resp_file=""
  local z_code_file=""
  local z_code_errs=""

  while :; do
    z_curl_status=0
    z_attempt=$((z_attempt + 1))

    # Each attempt writes to uniquely-suffixed files; the last is registered under the bare infix below.
    # The '+' joins no infix, so an attempt's files never stand where another infix registers its own.
    z_infix_u="${z_infix}+${z_attempt}"
    z_resp_file="${ZRBUH_PREFIX}${z_infix_u}${ZRBUH_POSTFIX_JSON}"
    z_code_file="${ZRBUH_PREFIX}${z_infix_u}${ZRBUH_POSTFIX_CODE}"
    z_code_errs="${ZRBUH_PREFIX}${z_infix_u}${ZRBUH_POSTFIX_CODE}.stderr"

    zrbuh_bearer_request "${z_method}" "${z_url}" "${zSECRET_token}" "${z_headers}" \
        "${z_resp_file}" "${z_code_file}" "${z_code_errs}" "${z_body_file}" "" \
      || z_curl_status=$?

    buc_log_args 'Curl status' "${z_curl_status}"
    buc_log_pipe < "${z_code_errs}"

    # Success — break out of retry loop
    test "${z_curl_status}" -ne 0 || break

    rbgo_curl_status_is_transient_predicate "${z_curl_status}" \
      || buc_die_now "HTTP request failed (curl exit ${z_curl_status})"

    # A timeout (28) or a receive failure (56) can fall after the server took the
    # request, so only a read is sent again; a connect failure (7) or a TLS
    # handshake failure (35) falls before the send and is replayed for every method.
    case "${z_curl_status}" in
      "${RBCG_TIMEOUT_ANTA}" |\
      "${RBCG_RECEIVE_ANTA}")
        case "${z_method}" in
          GET|HEAD) : ;;
          *) buc_die_now "HTTP ${z_method} failed after the request may have been sent (curl exit ${z_curl_status}): the server may have acted, so it is not sent again" ;;
        esac
        ;;
      *) : ;;
    esac

    test "${z_attempt}" -lt "${RBGC_HTTP_TRANSIENT_RETRY_ATTEMPTS}" \
      || buc_die_now "HTTP request failed after ${RBGC_HTTP_TRANSIENT_RETRY_ATTEMPTS} attempts (curl exit ${z_curl_status})"

    buc_log_args "Transient curl error (exit ${z_curl_status}), retry ${z_attempt}/${RBGC_HTTP_TRANSIENT_RETRY_ATTEMPTS} in ${RBGC_HTTP_TRANSIENT_RETRY_SLEEP_SEC}s"
    sleep "${RBGC_HTTP_TRANSIENT_RETRY_SLEEP_SEC}" || buc_die_now "Failed to pause before curl retry ${z_attempt}"
  done

  zrbuh_fault_apply "${z_infix}" "${z_code_file}"

  # Register successful attempt under bare infix for capture functions
  cp "${z_resp_file}" "${ZRBUH_PREFIX}${z_infix}${ZRBUH_POSTFIX_JSON}" \
    || buc_die_now "Failed to register response ${z_resp_file} under infix ${z_infix}"
  cp "${z_code_file}" "${ZRBUH_PREFIX}${z_infix}${ZRBUH_POSTFIX_CODE}" \
    || buc_die_now "Failed to register code ${z_code_file} under infix ${z_infix}"

  local z_code
  z_code=$(<"${z_code_file}") || buc_die_now "Failed to read code file"
  test -n "${z_code}"         || buc_die_now "Empty HTTP code from curl"

  buc_log_args "HTTP ${z_method} ${z_url} returned code ${z_code}"
}

# Single HTTP request through the bearer road, returning curl's own status (no
# buc_die_now — the caller decides policy). The further header is the
# caller's whole line, Accept: application/json when empty; a body file adds
# the JSON content type; follow makes curl follow redirects. This is the
# primitive — the caller supplies the temp file paths, so per-attempt
# numbering is the caller's choice.
# Args: method url token resp_file code_file stderr_file [body_file] [header] [follow]
rbuh_request() {
  zrbuh_sentinel

  local -r z_method="${1:-}"
  local -r z_url="${2:-}"
  local -r zSECRET_token="${3:-}"
  local -r z_resp_file="${4:-}"
  local -r z_code_file="${5:-}"
  local -r z_stderr_file="${6:-}"
  local -r z_body_file="${7:-}"
  local -r z_header_arg="${8:-}"
  local -r z_follow="${9:-}"

  buc_doc_brief "Send one HTTP request through the bearer road and return curl's own status for the caller to classify"
  buc_doc_param "method"      "HTTP method; HEAD is sent as curl's head request"
  buc_doc_param "url"         "Request URL"
  buc_doc_param "token"       "OAuth bearer token"
  buc_doc_param "resp_file"   "File the response body is written to"
  buc_doc_param "code_file"   "File the HTTP code is written to"
  buc_doc_param "stderr_file" "File curl's stderr is written to"
  buc_doc_oparm "body_file"   "Request body file, sent as JSON"
  buc_doc_oparm "header"      "One further header line, Accept: application/json when empty"
  buc_doc_oparm "follow"      "The word follow, to follow redirects"
  buc_doc_shown || return 0

  test -n "${z_method}"      || buc_die_now "rbuh_request: method required"
  test -n "${z_url}"         || buc_die_now "rbuh_request: url required"
  test -n "${zSECRET_token}" || buc_die_now "rbuh_request: token required"
  test -n "${z_resp_file}"   || buc_die_now "rbuh_request: resp_file required"
  test -n "${z_code_file}"   || buc_die_now "rbuh_request: code_file required"
  test -n "${z_stderr_file}" || buc_die_now "rbuh_request: stderr_file required"

  local z_headers="Accept: application/json"
  test -z "${z_header_arg}" || z_headers="${z_header_arg}"
  test -z "${z_body_file}"  || z_headers="${z_headers}"$'\n'"Content-Type: application/json"

  local z_curl_status=0
  zrbuh_bearer_request "${z_method}" "${z_url}" "${zSECRET_token}" "${z_headers}" \
      "${z_resp_file}" "${z_code_file}" "${z_stderr_file}" "${z_body_file}" "${z_follow}" \
    || z_curl_status=$?

  return "${z_curl_status}"
}

rbuh_require_ok() {
  zrbuh_sentinel
  local -r z_ctx="${1:-}"
  local -r z_infix="${2:-}"
  local -r z_warn_code="${3:-}"
  local -r z_warn_message="${4:-already exists}"

  buc_doc_brief "Die naming the API error unless the infix's HTTP code is a 2xx success or the tolerated warn code"
  buc_doc_param "ctx"          "Context the die and warn messages open with"
  buc_doc_param "infix"        "Infix whose registered response is judged"
  buc_doc_oparm "warn_code"    "An HTTP code accepted with a warning instead of a die"
  buc_doc_oparm "warn_message" "The warning for the warn code, by default 'already exists'"
  buc_doc_shown || return 0

  test -n "${z_ctx}"   || buc_die_now "rbuh_require_ok: ctx required"
  test -n "${z_infix}" || buc_die_now "rbuh_require_ok: infix required"

  local z_code
  z_code=$(rbuh_code_capture "${z_infix}") \
    || buc_die_now "${z_ctx}: failed to read HTTP code"

  case "${z_code}" in
    200|201|204) return 0 ;;
  esac

  if test -n "${z_warn_code}" && test "${z_code}" = "${z_warn_code}"; then
    buc_warn "${z_ctx}: ${z_warn_message}"
    return 0
  fi

  local z_err=""
  local -r z_response_file="${ZRBUH_PREFIX}${z_infix}${ZRBUH_POSTFIX_JSON}"

  if rbuh_json_valid_predicate "${z_infix}"; then
    local z_err_status=0
    z_err=$(rbuh_json_field_capture "${z_infix}" '.error.message') || z_err_status=$?
    test "${z_err_status}" -eq 0 || z_err="Unknown error"
  else
    local z_content_status=0
    local z_content
    z_content=$(<"${z_response_file}") || z_content_status=$?
    test "${z_content_status}" -eq 0 || z_content=""
    z_err="${z_content:0:200}"
    z_err="${z_err//$'\n'/ }"
    z_err="${z_err//$'\r'/ }"
    test -n "${z_err}" || z_err="Non-JSON error body"
  fi

  buc_die_now "${z_ctx} (HTTP ${z_code}): ${z_err}"
}

# Poll endpoint until HTTP 200 (for IAM/resource propagation waits)
rbuh_poll_until_ok() {
  zrbuh_sentinel

  local -r z_label="${1:-}"
  local -r z_url="${2:-}"
  local -r zSECRET_token="${3:-}"
  local -r z_infix="${4:-}"
  local -r z_timeout="${5:-${RBGC_MAX_CONSISTENCY_SEC}}"

  buc_doc_brief "Poll a GET endpoint until it answers HTTP 200, dying at the timeout"
  buc_doc_param "label"   "What is awaited, for the log and the die message"
  buc_doc_param "url"     "Endpoint polled with GET"
  buc_doc_param "token"   "OAuth bearer token"
  buc_doc_param "infix"   "Temp-file infix each poll's ordinal extends"
  buc_doc_oparm "timeout" "Seconds before the poll dies, by default RBGC_MAX_CONSISTENCY_SEC"
  buc_doc_shown || return 0

  test -n "${z_label}" || buc_die_now "rbuh_poll_until_ok: label required"
  test -n "${z_url}"   || buc_die_now "rbuh_poll_until_ok: url required"
  test -n "${zSECRET_token}" || buc_die_now "rbuh_poll_until_ok: token required"
  test -n "${z_infix}" || buc_die_now "rbuh_poll_until_ok: infix required"
  case "${z_timeout}" in ''|*[!0123456789]*) buc_die_now "rbuh_poll_until_ok: timeout must be decimal seconds, got: ${z_timeout}" ;; esac

  # Elapsed is read off the wall clock, through a file since bash 3.2 carries no
  # clock variable, so the time each request takes counts toward the timeout as
  # the sleeps do.
  local -r z_clock_file="${ZRBUH_PREFIX}${z_infix}_clock.txt"
  date +%s > "${z_clock_file}" || buc_die_now "${z_label}: failed to read the clock"
  local z_start
  z_start=$(<"${z_clock_file}") || buc_die_now "${z_label}: failed to read: ${z_clock_file}"
  case "${z_start}" in ''|*[!0123456789]*) buc_die_now "${z_label}: the clock read is not decimal: ${z_start}" ;; esac
  local z_now=""
  local z_elapsed=0
  local z_poll=0
  local z_poll_infix=""
  while :; do
    z_poll=$((z_poll + 1))
    z_poll_infix="${z_infix}-poll${z_poll}"
    rbuh_json "GET" "${z_url}" "${zSECRET_token}" "${z_poll_infix}"
    date +%s > "${z_clock_file}" || buc_die_now "${z_label}: failed to read the clock"
    z_now=$(<"${z_clock_file}") || buc_die_now "${z_label}: failed to read: ${z_clock_file}"
    case "${z_now}" in ''|*[!0123456789]*) buc_die_now "${z_label}: the clock read is not decimal: ${z_now}" ;; esac
    z_elapsed=$(( 10#${z_now} - 10#${z_start} ))

    local z_code_status=0
    local z_code
    z_code=$(rbuh_code_capture "${z_poll_infix}") || z_code_status=$?
    test "${z_code_status}" -eq 0 || z_code=""

    if test "${z_code}" = "200"; then
      buc_log_args "${z_label} ready after ${z_elapsed} seconds"
      return 0
    fi

    test "${z_elapsed}" -lt "${z_timeout}" || buc_die_now "${z_label}: timeout after ${z_timeout}s"
    buc_log_args "${z_label} not ready (HTTP ${z_code}), waiting ${RBGC_EVENTUAL_CONSISTENCY_SEC}s..."
    sleep "${RBGC_EVENTUAL_CONSISTENCY_SEC}" || buc_die_now "${z_label}: failed to pause between polls"
  done
}

# Inverse of rbuh_poll_until_ok: poll a GET endpoint until it returns HTTP 404
# RBGC_GONE_CONFIRM_STREAK times in a row. Used after a DELETE to confirm the
# resource is durably gone (not merely delete-accepted) before a same-name
# recreate. GCP IAM's SA read path is multi-replica eventually-consistent: a
# post-DELETE GET flaps 200<->404 for seconds as replicas converge, so a single
# 404 is not durable proof — observed live as DELETE->200, GET->200,200,404
# ("gone"), then the recreate's preflight GET ->200 two seconds later, failing
# fail-loud on a stale read. Requiring consecutive 404s debounces that flap; any
# intervening 200 resets the streak. Total wait stays bounded by
# RBGC_MAX_CONSISTENCY_SEC.
rbuh_poll_until_gone() {
  zrbuh_sentinel

  local -r z_label="${1:-}"
  local -r z_url="${2:-}"
  local -r zSECRET_token="${3:-}"
  local -r z_infix="${4:-}"

  buc_doc_brief "Poll a GET endpoint until it answers HTTP 404 the confirming streak of times in a row, dying at the consistency timeout"
  buc_doc_param "label" "What is awaited, for the log and the die message"
  buc_doc_param "url"   "Endpoint polled with GET"
  buc_doc_param "token" "OAuth bearer token"
  buc_doc_param "infix" "Temp-file infix each poll's ordinal extends"
  buc_doc_shown || return 0

  test -n "${z_label}" || buc_die_now "rbuh_poll_until_gone: label required"
  test -n "${z_url}"   || buc_die_now "rbuh_poll_until_gone: url required"
  test -n "${zSECRET_token}" || buc_die_now "rbuh_poll_until_gone: token required"
  test -n "${z_infix}" || buc_die_now "rbuh_poll_until_gone: infix required"

  # Elapsed is read off the wall clock, as rbuh_poll_until_ok reads it.
  local -r z_clock_file="${ZRBUH_PREFIX}${z_infix}_clock.txt"
  date +%s > "${z_clock_file}" || buc_die_now "${z_label}: failed to read the clock"
  local z_start
  z_start=$(<"${z_clock_file}") || buc_die_now "${z_label}: failed to read: ${z_clock_file}"
  case "${z_start}" in ''|*[!0123456789]*) buc_die_now "${z_label}: the clock read is not decimal: ${z_start}" ;; esac
  local z_now=""
  local z_elapsed=0
  local z_poll=0
  local z_streak=0
  local z_poll_infix=""
  while :; do
    z_poll=$((z_poll + 1))
    z_poll_infix="${z_infix}-poll${z_poll}"
    rbuh_json "GET" "${z_url}" "${zSECRET_token}" "${z_poll_infix}"
    date +%s > "${z_clock_file}" || buc_die_now "${z_label}: failed to read the clock"
    z_now=$(<"${z_clock_file}") || buc_die_now "${z_label}: failed to read: ${z_clock_file}"
    case "${z_now}" in ''|*[!0123456789]*) buc_die_now "${z_label}: the clock read is not decimal: ${z_now}" ;; esac
    z_elapsed=$(( 10#${z_now} - 10#${z_start} ))

    local z_code_status=0
    local z_code
    z_code=$(rbuh_code_capture "${z_poll_infix}") || z_code_status=$?
    test "${z_code_status}" -eq 0 || z_code=""

    if test "${z_code}" = "404"; then
      z_streak=$((z_streak + 1))
      if test "${z_streak}" -ge "${RBGC_GONE_CONFIRM_STREAK}"; then
        buc_log_args "${z_label} durably gone after ${z_elapsed}s (${z_streak} consecutive 404s)"
        return 0
      fi
      buc_log_args "${z_label} read-gone (HTTP 404, streak ${z_streak}/${RBGC_GONE_CONFIRM_STREAK}); confirming in ${RBGC_EVENTUAL_CONSISTENCY_SEC}s..."
    else
      test "${z_streak}" -eq 0 \
        || buc_log_args "${z_label} reappeared (HTTP ${z_code}) — deletion not yet propagated, streak reset"
      z_streak=0
      buc_log_args "${z_label} still present (HTTP ${z_code}), waiting ${RBGC_EVENTUAL_CONSISTENCY_SEC}s..."
    fi

    test "${z_elapsed}" -lt "${RBGC_MAX_CONSISTENCY_SEC}" \
      || buc_die_now "${z_label}: not durably gone after ${RBGC_MAX_CONSISTENCY_SEC}s (last HTTP ${z_code}, streak ${z_streak}/${RBGC_GONE_CONFIRM_STREAK})"
    sleep "${RBGC_EVENTUAL_CONSISTENCY_SEC}" || buc_die_now "${z_label}: failed to pause between polls"
  done
}

# eof
