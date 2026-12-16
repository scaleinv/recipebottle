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
# RBW Workbench - Routes Recipe Bottle commands to CLIs via zipper registry
#
# All commands dispatch via buz_exec_lookup (see rbz_zipper.sh for colophon mapping).
# Qualification gate runs for rbw-cC (crucible charge) and rbw-fO (hallmark ordain) before dispatch.

set -euo pipefail

# Get the kit directory, the parent of this script's folder
RBW_SCRIPT_DIR="${BASH_SOURCE[0]%/*/*}"

# Source dependencies
source "${BURD_BUK_DIR}/buc_command.sh" || exit 1
source "${BURD_BUK_DIR}/buym_yelp.sh" || buc_die_now "Failed to source buym_yelp.sh"
source "${BURD_BUK_DIR}/buz_zipper.sh" || buc_die_now "Failed to source buz_zipper.sh"
source "${RBW_SCRIPT_DIR}/rbz0/rbz_zipper.sh" || buc_die_now "Failed to source rbz_zipper.sh"

# Show filename on each displayed line
buc_context "${0##*/}"

# The workbench's head: a name of the kit standing exported is refused save
# the hand-offs every level declares.
buv_export_sentinel "${BURD_TARGET}"

# Kindle the zipper registry; the command module kindled the dispatch regime
zbuz_kindle
zrbz_kindle

# Verbose output if BURE_VERBOSE is set
rbw_show() {
  test "${BURE_VERBOSE:-0}" != "1" || echo "RBWSHOW: $*"
}

######################################################################
# Routing

rbw_route() {
  local z_command="${1:-}"
  shift || buc_die_now "rbw_route: command required"

  rbw_show "Routing command: ${z_command} with args: $*"

  zburd_sentinel

  rbw_show "BURD environment verified"

  # Qualification gate for commands that need it
  case "${z_command}" in
    "${RBZ_CRUCIBLE_CHARGE}"|"${RBZ_ORDAIN_HALLMARK}")
      "${RBW_SCRIPT_DIR}/rbq0/rbq_cli.sh" rbq_fast || buc_die_now "Qualification gate failed"
      ;;
  esac

  buz_exec_lookup "${z_command}" "${RBW_SCRIPT_DIR}" "$@"
}

rbw_main() {
  local z_command="${1:-}"
  test "$#" -eq 0 || shift

  test -n "${z_command}" || buc_die_now "No command specified"

  rbw_route "${z_command}" "$@"
}

rbw_main "$@"

# eof
