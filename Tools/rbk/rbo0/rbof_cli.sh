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
# Recipe Bottle Foedus - test-bed cardinality verbs CLI (descry / instate / canvass)

set -euo pipefail

source "${BURD_BUK_DIR}/buc_command.sh" || exit 1
source "${BURD_BUK_DIR}/buym_yelp.sh" || exit 1

zrbof_furnish() {
  buc_doc_env_row "BURD_BUK_DIR          " "BUK module directory (dispatch-provided)"
  buc_doc_env_row "BURD_TEMP_DIR         " "Bash Dispatch Utility provided temporary directory, empty at start of command"
  buc_doc_env_row "BURD_OUTPUT_DIR       " "Bash Dispatch Utility provided output directory (fact files)"
  buc_doc_env_done || return 0

  local -r z_command="${1:-}"

  local z_rbk_kit_dir="${BASH_SOURCE[0]%/*/*}"

  # Light core — sufficient for instate (a pure rbrr.env single-field rewrite)
  # and the foedus-resolution shared by both verbs.
  source "${BURD_BUK_DIR}/buf_fact.sh" || buc_die_now "Failed to source buf_fact.sh"
  source "${z_rbk_kit_dir}/rbc0/rbcc_constants.sh" || buc_die_now "Failed to source rbcc_constants.sh"
  source "${z_rbk_kit_dir}/rbo0/rbof_foedus.sh" || buc_die_now "Failed to source rbof_foedus.sh"

  zrbcc_kindle
  zrbof_kindle

  case "${z_command}" in
    rbof_descry|rbof_canvass)
      # descry and canvass read the org-level workforce-pool surface from the
      # Manor — the same payor-OAuth credential and IAM-REST stack affiance/jilt
      # use. instate needs none of this, so it is sourced/kindled only here.
      source "${z_rbk_kit_dir}/rbg0/rbgc_constants.sh" || buc_die_now "Failed to source rbgc_constants.sh"
      source "${z_rbk_kit_dir}/rbr0/rbrr_regime.sh" || buc_die_now "Failed to source rbrr_regime.sh"
      source "${z_rbk_kit_dir}/rbr0/rbrd_regime.sh" || buc_die_now "Failed to source rbrd_regime.sh"
      source "${z_rbk_kit_dir}/rbd0/rbdc_derived.sh" || buc_die_now "Failed to source rbdc_derived.sh"
      source "${z_rbk_kit_dir}/rbr0/rbrp_regime.sh" || buc_die_now "Failed to source rbrp_regime.sh"
      source "${z_rbk_kit_dir}/rbg0/rbgo_oauth.sh" || buc_die_now "Failed to source rbgo_oauth.sh"
      source "${z_rbk_kit_dir}/rbu0/rbuh_http.sh" || buc_die_now "Failed to source rbuh_http.sh"
      source "${z_rbk_kit_dir}/rbg0/rbge_rest.sh" || buc_die_now "Failed to source rbge_rest.sh"
      source "${z_rbk_kit_dir}/rbg0/rbgi_iam.sh" || buc_die_now "Failed to source rbgi_iam.sh"
      source "${z_rbk_kit_dir}/rba0/rbau_auth.sh" || buc_die_now "Failed to source rbau_auth.sh"
      source "${z_rbk_kit_dir}/rbg0/rbgp_payor.sh" || buc_die_now "Failed to source rbgp_payor.sh"
      source "${RBCC_rbrr_file}" || buc_die_now "Failed to source RBRR: ${RBCC_rbrr_file}"
      source "${RBCC_rbrd_file}" || buc_die_now "Failed to source RBRD: ${RBCC_rbrd_file}"
      source "${RBCC_rbrp_file}" || buc_die_now "Failed to source RBRP: ${RBCC_rbrp_file}"

      # RBDC derives the payor's credential path and the sederunt directory from
      # the repo regime's secrets directory alone, and the depot's identity
      # (project, repository, pools) from the depot regime, so RBRD must be
      # kindled before RBDC even though descry reads no depot resource.
      zrbgc_kindle
      zrbrr_kindle
      zrbrr_enforce
      zrbrd_kindle
      zrbrd_enforce
      zrbdc_kindle
      zrbrp_kindle
      zrbrp_enforce
      zrbgo_kindle
      zrbuh_kindle
      zrbge_kindle
      zrbgi_kindle
      zrbau_kindle
      zrbgp_kindle
      ;;
    rbof_instate)
      : # the light core (rbcc + burd + rbof) is all instate needs
      ;;
    *)
      buc_die_now "rbof: unknown command '${z_command}'"
      ;;
  esac
}

buc_execute rbof_ "Recipe Bottle Foedus" zrbof_furnish "$@"

# eof
