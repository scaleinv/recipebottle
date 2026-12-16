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
# Recipe Bottle Foundry Ledger - kindle entry: the single rbfl inclusion-guard and
# kindle/sentinel, sourcing the Foundry Core entry (rbfck_) and the guard-free body
# clusters (rbfla_ anoint, rbfly_ yoke, rbflf_ feoff, rbfls_ seise, rbfld_ delete,
# rbfln_ inventory, rbflw_ wrest).
# The readonly ZRBFL0_* constants the kindle sets are read globally.

set -euo pipefail

# Multiple inclusion detection
test -z "${ZRBFL0_SOURCED:-}" || buc_die_now "Module rbfl multiply sourced - check sourcing hierarchy"
ZRBFL0_SOURCED=1

# Source shared Foundry Core entry and the guard-free body clusters
source "${BASH_SOURCE[0]%/*}/rbfc0_core.sh" || buc_die_now "Failed to source rbfc0_core.sh"
source "${BASH_SOURCE[0]%/*}/rbfla_anoint.sh" || buc_die_now "Failed to source rbfla_anoint.sh"
source "${BASH_SOURCE[0]%/*}/rbfly_yoke.sh" || buc_die_now "Failed to source rbfly_yoke.sh"
source "${BASH_SOURCE[0]%/*}/rbflf_feoff.sh" || buc_die_now "Failed to source rbflf_feoff.sh"
source "${BASH_SOURCE[0]%/*}/rbfls_seise.sh" || buc_die_now "Failed to source rbfls_seise.sh"
source "${BASH_SOURCE[0]%/*}/rbfld_delete.sh" || buc_die_now "Failed to source rbfld_delete.sh"
source "${BASH_SOURCE[0]%/*}/rbfln_inventory.sh" || buc_die_now "Failed to source rbfln_inventory.sh"
source "${BASH_SOURCE[0]%/*}/rbflw_wrest.sh" || buc_die_now "Failed to source rbflw_wrest.sh"

# Cross-source from the rbld (Lode) family: abjure dispatches its GAR package
# delete cloud-side through the build-assembly spine and the shared cloud-delete
# body, exactly as banish does (the cinch-blessed narrow cross into made-side
# delete); yoke reaches the touchmark kind-decode for its reliquary kind gate.
# All three carry their own inclusion guards, so this single-source-per-process
# reach raises no double-source; they read only rbfc-level state (zrbfc0_sentinel),
# which this process kindles.
source "${BASH_SOURCE[0]%/*}/../rbl0/rbldk_kind.sh" || buc_die_now "Failed to source rbldk_kind.sh"
source "${BASH_SOURCE[0]%/*}/../rbl0/rblds_spine.sh" || buc_die_now "Failed to source rblds_spine.sh"
source "${BASH_SOURCE[0]%/*}/../rbl0/rbldd_delete.sh" || buc_die_now "Failed to source rbldd_delete.sh"

######################################################################
# Internal Functions (zrbfl0_*)

zrbfl0_kindle() {
  test -z "${ZRBFL0_KINDLED:-}" || buc_die_now "Module rbfl already kindled"

  buc_log_args 'Validate Foundry Core is kindled'
  zrbfc0_sentinel

  buc_log_args 'Define delete operation file prefix'
  readonly ZRBFL0_DELETE_PREFIX="${BURD_TEMP_DIR}/rbfl_delete_"
  readonly ZRBFL0_INSPECT_PREFIX="${BURD_TEMP_DIR}/rbfl_inspect_"

  readonly ZRBFL0_KINDLED=1
}

zrbfl0_sentinel() {
  zrbfc0_sentinel
  test "${ZRBFL0_KINDLED:-}" = "1" || buc_die_now "Module rbfl not kindled - call zrbfl0_kindle first"
}

# eof
