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
# RBRW CLI - Command line interface for RBRW workforce regime operations

set -euo pipefail

source "${BURD_BUK_DIR}/buc_command.sh" || exit 1
source "${BURD_BUK_DIR}/buym_yelp.sh" || buc_die_now "Failed to source buym_yelp.sh"

######################################################################
# Command Functions

# Command: validate - enrollment-based validation report
rbrw_validate() {
  buc_doc_brief "Validate RBRW workforce regime configuration via enrollment report"
  buc_doc_shown || return 0

  buc_step "Validating RBRW workforce regime file: ${RBCC_rbrw_file}"
  buv_report RBRW "Workforce Regime"
  buc_step "RBRW workforce regime valid"
}

# Command: render - diagnostic display of all RBRW fields
rbrw_render() {
  buc_doc_brief "Display diagnostic view of RBRW workforce regime configuration"
  buc_doc_shown || return 0

  buv_render RBRW "RBRW - Recipe Bottle Regime Workforce" "${RBCC_rbrw_file}"
}

######################################################################
# Furnish and Main

zrbrw_furnish() {
  buc_doc_env_row "BURD_BUK_DIR          " "BUK module directory (dispatch-provided)"
  buc_doc_env_done || return 0

  local -r z_rbk_kit_dir="${BASH_SOURCE[0]%/*/*}"

  source "${BURD_BUK_DIR}/bupr_regime.sh" || buc_die_now "Failed to source bupr_regime.sh"
  source "${z_rbk_kit_dir}/rbc0/rbcc_constants.sh" || buc_die_now "Failed to source rbcc_constants.sh"
  source "${z_rbk_kit_dir}/rbr0/rbrw_regime.sh" || buc_die_now "Failed to source rbrw_regime.sh"
  source "${RBCC_rbrw_file}" || buc_die_now "Failed to source ${RBCC_rbrw_file}"

  zburd_enforce
  zrbcc_kindle

  zrbrw_kindle
  zrbrw_enforce

  zbupr_kindle
}

buc_execute rbrw_ "Recipe Bottle Workforce Regime" zrbrw_furnish "$@"

# eof
