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
# RBRD CLI - Command line interface for RBRD depot regime operations

set -euo pipefail

source "${BURD_BUK_DIR}/buc_command.sh" || exit 1
source "${BURD_BUK_DIR}/buym_yelp.sh" || buc_die_now "Failed to source buym_yelp.sh"

######################################################################
# Command Functions

# Command: validate - enrollment-based validation report
rbrd_validate() {
  buc_doc_brief "Validate RBRD depot regime configuration via enrollment report"
  buc_doc_shown || return 0

  buc_step "Validating RBRD depot regime file: ${RBCC_rbrd_file}"
  buv_report RBRD "Depot Regime"
  buc_step "RBRD depot regime valid"
}

# Command: render - diagnostic display of all RBRD fields
rbrd_render() {
  buc_doc_brief "Display diagnostic view of RBRD depot regime configuration"
  buc_doc_shown || return 0

  buv_render RBRD "RBRD - Recipe Bottle Regime Depot" "${RBCC_rbrd_file}"
}

######################################################################
# Furnish and Main

# Local regime CLI — validate/render only. The tripwire pair (rbw-rdi /
# rbw-rdc) dispatches into rbgp_cli.sh, where the payor-credentialed
# standalone entries live; nothing here reaches the network.
zrbrd_furnish() {
  buc_doc_env_row "BURD_BUK_DIR          " "BUK module directory (dispatch-provided)"
  buc_doc_env_done || return 0

  local -r z_rbk_kit_dir="${BASH_SOURCE[0]%/*/*}"

  source "${BURD_BUK_DIR}/bupr_regime.sh" || buc_die_now "Failed to source bupr_regime.sh"
  source "${z_rbk_kit_dir}/rbc0/rbcc_constants.sh" || buc_die_now "Failed to source rbcc_constants.sh"
  source "${z_rbk_kit_dir}/rbr0/rbrd_regime.sh" || buc_die_now "Failed to source rbrd_regime.sh"
  source "${RBCC_rbrd_file}" || buc_die_now "Failed to source ${RBCC_rbrd_file}"

  zburd_enforce
  zrbcc_kindle

  zrbrd_kindle
  zrbrd_enforce

  zbupr_kindle
}

buc_execute rbrd_ "Recipe Bottle Depot Regime" zrbrd_furnish "$@"

# eof
