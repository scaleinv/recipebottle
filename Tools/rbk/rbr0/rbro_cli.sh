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
# RBRO CLI - Command line interface for RBRO OAuth operations

set -euo pipefail

source "${BURD_BUK_DIR}/buc_command.sh" || exit 1
source "${BURD_BUK_DIR}/buym_yelp.sh" || buc_die_now "Failed to source buym_yelp.sh"

######################################################################
# Command Functions

# Command: validate - enrollment-based validation (dies on first error)
# SECURITY: buv_report shows raw values — use enforce + manual report for secrets
rbro_validate() {
  buc_doc_brief "Validate RBRO OAuth credential file via enrollment enforcement"
  buc_doc_shown || return 0

  buc_step "Validating RBRO OAuth credential file: ${RBDC_PAYOR_RBRO_FILE}"
  buc_step "  PASS  RBRO_zSECRET_CLIENT_SECRET=[REDACTED - ${#RBRO_zSECRET_CLIENT_SECRET} chars] [string]"
  buc_step "  PASS  RBRO_zSECRET_REFRESH_TOKEN=[REDACTED - ${#RBRO_zSECRET_REFRESH_TOKEN} chars] [string]"
  buc_step "RBRO OAuth credential file valid"
}

# Command: render - diagnostic display with secret masking
# SECURITY: Temporarily masks secret values before calling buv_render
rbro_render() {
  buc_doc_brief "Display diagnostic view of RBRO OAuth regime configuration"
  buc_doc_shown || return 0

  buym_format_yawp "${BUYC_BRIGHT_WHITE}" "RBRO - Recipe Bottle OAuth Regime"; local -r z_title="${z_buym_format}"
  echo "" || buc_die_now "Failed to echo render lead line"
  echo "${z_title}" || buc_die_now "Failed to echo render title"
  echo "" || buc_die_now "Failed to echo render title break"
  buc_step "  RBRO_zSECRET_CLIENT_SECRET=[REDACTED - ${#RBRO_zSECRET_CLIENT_SECRET} chars] [string]"
  buc_step "  RBRO_zSECRET_REFRESH_TOKEN=[REDACTED - ${#RBRO_zSECRET_REFRESH_TOKEN} chars] [string]"
}

######################################################################
# Furnish and Main

zrbro_furnish() {
  buc_doc_env_row "BURD_BUK_DIR          " "BUK module directory (dispatch-provided)"
  buc_doc_env_done || return 0

  local -r z_rbk_kit_dir="${BASH_SOURCE[0]%/*/*}"
  source "${BURD_BUK_DIR}/bupr_regime.sh" || buc_die_now "Failed to source bupr_regime.sh"
  source "${z_rbk_kit_dir}/rbc0/rbcc_constants.sh" || buc_die_now "Failed to source rbcc_constants.sh"
  source "${z_rbk_kit_dir}/rbg0/rbgc_constants.sh" || buc_die_now "Failed to source rbgc_constants.sh"
  source "${z_rbk_kit_dir}/rbr0/rbrr_regime.sh" || buc_die_now "Failed to source rbrr_regime.sh"
  source "${z_rbk_kit_dir}/rbr0/rbrd_regime.sh" || buc_die_now "Failed to source rbrd_regime.sh"
  source "${z_rbk_kit_dir}/rbd0/rbdc_derived.sh" || buc_die_now "Failed to source rbdc_derived.sh"
  source "${z_rbk_kit_dir}/rbr0/rbro_regime.sh" || buc_die_now "Failed to source rbro_regime.sh"

  zburd_enforce
  zrbcc_kindle

  source "${RBCC_rbrr_file}" || buc_die_now "Failed to source RBRR: ${RBCC_rbrr_file}"
  source "${RBCC_rbrd_file}" || buc_die_now "Failed to source RBRD: ${RBCC_rbrd_file}"
  zrbrr_kindle
  zrbrd_kindle
  zrbrr_enforce
  zrbrd_enforce
  zrbdc_kindle

  zrbro_kindle
  zrbro_enforce

  zbupr_kindle
}

buc_execute rbro_ "Recipe Bottle OAuth Regime" zrbro_furnish "$@"

# eof
