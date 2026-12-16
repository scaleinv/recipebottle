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
# RBQ CLI - Command line interface for RBQ qualification operations

set -euo pipefail

source "${BURD_BUK_DIR}/buc_command.sh" || exit 1
source "${BURD_BUK_DIR}/buym_yelp.sh" || buc_die_now "Failed to source buym_yelp.sh"

######################################################################
# Furnish and Main

zrbq_furnish() {
  buc_doc_env_row "BURD_BUK_DIR          " "BUK module directory (dispatch-provided)"
  buc_doc_env_done || return 0

  local z_rbk_kit_dir="${BASH_SOURCE[0]%/*/*}"
  source "${BURD_BUK_DIR}/buq_qualify.sh" || buc_die_now "Failed to source buq_qualify.sh"
  source "${BURD_BUK_DIR}/buz_zipper.sh" || buc_die_now "Failed to source buz_zipper.sh"
  source "${BURD_BUK_DIR}/buwz_zipper.sh" || buc_die_now "Failed to source buwz_zipper.sh"
  source "${z_rbk_kit_dir}/rbz0/rbz_zipper.sh" || buc_die_now "Failed to source rbz_zipper.sh"
  source "${z_rbk_kit_dir}/rbc0/rbcc_constants.sh" || buc_die_now "Failed to source rbcc_constants.sh"
  source "${z_rbk_kit_dir}/rbp0/rbpc_constants.sh" || buc_die_now "Failed to source rbpc_constants.sh"
  source "${z_rbk_kit_dir}/rbg0/rbgc_constants.sh" || buc_die_now "Failed to source rbgc_constants.sh"
  source "${BURD_BUK_DIR}/buf_fact.sh" || buc_die_now "Failed to source buf_fact.sh"
  source "${z_rbk_kit_dir}/rbr0/rbrn_regime.sh" || buc_die_now "Failed to source rbrn_regime.sh"
  source "${z_rbk_kit_dir}/rbq0/rbq_qualify.sh" || buc_die_now "Failed to source rbq_qualify.sh"

  zbuz_kindle
  zrbz_kindle
  zbuwz_kindle
  zrbcc_kindle
  zrbgc_kindle
  zrbrn_kindle
  zrbq_kindle
}

buc_execute rbq_ "Recipe Bottle Qualification" zrbq_furnish "$@"

# eof
