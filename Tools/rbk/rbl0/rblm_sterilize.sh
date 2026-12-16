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
# RBLM Sterilize - lustrate a tree and regenerate its derived files, IN PLACE.
#
# Run as a whole process against one tree, never sourced. Expede invokes THE
# CANDIDATE'S OWN COPY of this script — the clone runs itself — and that is the
# whole design:
#
#   The freehold subject lives in two homes: rbpc_constants.sh, and the Rust the
#   build GENERATES from it. Regenerating the derived files from the maintainer's
#   live values would therefore write the operator's Entra oid into the candidate's
#   generated Rust no matter how thoroughly the tree was lustrated first. The
#   proscription says as much: regeneration comes AFTER lustration, and it must
#   read the lustrated values.
#
#   A process cannot read the lustrated values unless its modules ARE the lustrated
#   modules. So this script resolves every module it sources relative to its own
#   BASH_SOURCE, and works the tree that contains it. Invoked as the clone's copy,
#   it is structurally incapable of reaching the maintainer's rbpc_constants.sh —
#   the guarantee is a property of where the file sits, not of a rule someone
#   remembered to follow.
#
# The candidate clone gets NO station and NO secrets directory. It never needed
# one: rbz_generate_context and rbz_generate_consts both take explicit target
# paths, so the derived files can be rewritten without a build, without a
# launcher, and without a credential anywhere near the one tree whose entire
# charter is to carry none of the operator.
#
# Proof of erasure remains damnatio's alone. This script asserts nothing about its
# own result — a verb that grades itself is not a gate.

set -euo pipefail

# The tree this script belongs to; every path below is resolved from it.
ZRBLM_STERILIZE_KIT_DIR="${BASH_SOURCE[0]%/*/*}"
# RBr_ufc
cd "${ZRBLM_STERILIZE_KIT_DIR}/../.." || exit 1
ZRBLM_STERILIZE_ROOT="${PWD}"
ZRBLM_STERILIZE_BUK_DIR="${ZRBLM_STERILIZE_ROOT}/Tools/buk"

test -n "${BURD_BURD_FILE:-}" || { echo "rblm_sterilize: BURD_BURD_FILE not set" >&2 || exit 1; exit 1; }
test -n "${BURD_BUK_DIR:-}"   || { echo "rblm_sterilize: BURD_BUK_DIR not set"   >&2 || exit 1; exit 1; }

# The kit this process sources is the one beneath the tree it is about to rewrite,
# and the kit it is handed must be that same one: a caller handing another tree's
# kit has mistaken which tree this is.
test "${BURD_BUK_DIR}" -ef "${ZRBLM_STERILIZE_BUK_DIR}" \
  || { echo "rblm_sterilize: BURD_BUK_DIR (${BURD_BUK_DIR}) is not this tree's own kit (${ZRBLM_STERILIZE_BUK_DIR})" >&2 || exit 1; exit 1; }

source "${ZRBLM_STERILIZE_BUK_DIR}/buc_command.sh" || { echo "rblm_sterilize: failed to source buc_command.sh" >&2 || exit 1; exit 1; }
test "${BURD_BUK_DIR}" -ef "${ZRBLM_STERILIZE_BUK_DIR}" \
  || buc_die_now "The dispatch file's BURD_BUK_DIR (${BURD_BUK_DIR}) is not this tree's own kit (${ZRBLM_STERILIZE_BUK_DIR})"
test -n "${BURD_TEMP_DIR:-}" || buc_die_now "The dispatch file names no temp dir: ${BURD_BURD_FILE}"
source "${ZRBLM_STERILIZE_BUK_DIR}/buym_yelp.sh" || buc_die_now "Failed to source buym_yelp.sh"
source "${ZRBLM_STERILIZE_BUK_DIR}/buh_handbook.sh" || buc_die_now "Failed to source buh_handbook.sh"
source "${ZRBLM_STERILIZE_BUK_DIR}/buz_zipper.sh" || buc_die_now "Failed to source buz_zipper.sh"
source "${ZRBLM_STERILIZE_BUK_DIR}/buwz_zipper.sh" || buc_die_now "Failed to source buwz_zipper.sh"

# Only the cut's clone may be lustrated, and the cut severs it from its origin
# before it sterilizes: a tree still naming a remote is some other tree.
ZRBLM_STERILIZE_REMOTES=$(git -C "${ZRBLM_STERILIZE_ROOT}" remote) \
  || buc_die_now "Failed to read the remotes of ${ZRBLM_STERILIZE_ROOT}"
test -z "${ZRBLM_STERILIZE_REMOTES}" \
  || buc_die_now "Refusing to lustrate ${ZRBLM_STERILIZE_ROOT}: it names remote(s) ${ZRBLM_STERILIZE_REMOTES//$'\n'/ }, and only the severed clone may be lustrated"

# The tabtarget directory the context is regenerated from is the dispatch-provided
# BURD_TABTARGET_DIR, and it must stand inside this tree: an absolute path or a
# parent segment would resolve out of it, and a missing directory would regenerate
# an empty reference. Checked here so a refusal leaves the tree as it stood.
test -n "${BURD_TABTARGET_DIR:-}" || buc_die_now "BURD_TABTARGET_DIR not set - launch via tabtarget"
case "${BURD_TABTARGET_DIR}" in
  /*) buc_die_now "BURD_TABTARGET_DIR is absolute (${BURD_TABTARGET_DIR}) — it would resolve outside the tree being sterilized" ;;
  ..|../*|*/..|*/../*) buc_die_now "BURD_TABTARGET_DIR carries a parent segment (${BURD_TABTARGET_DIR}) — it would resolve outside the tree being sterilized" ;;
esac
test -d "${BURD_TABTARGET_DIR}" \
  || buc_die_now "BURD_TABTARGET_DIR names no directory beneath ${ZRBLM_STERILIZE_ROOT}: ${BURD_TABTARGET_DIR}"

source "${ZRBLM_STERILIZE_ROOT}/Tools/rbk/rbc0/rbcc_constants.sh" || buc_die_now "Failed to source rbcc_constants.sh"
source "${ZRBLM_STERILIZE_ROOT}/Tools/rbk/rbg0/rbgc_constants.sh" || buc_die_now "Failed to source rbgc_constants.sh"
source "${ZRBLM_STERILIZE_ROOT}/Tools/rbk/rbz0/rbz_zipper.sh" || buc_die_now "Failed to source rbz_zipper.sh"
source "${ZRBLM_STERILIZE_ROOT}/Tools/rbk/rbl0/rblm_proscription.sh" || buc_die_now "Failed to source rblm_proscription.sh"

zbuz_kindle
zrbz_kindle
zbuwz_kindle
zrbcc_kindle
zrbgc_kindle
zrblm_kindle

buc_step "Lustrating ${ZRBLM_STERILIZE_ROOT}"
rblm_lustrate_apply

# rbpc is sourced HERE, after lustration and not before, because lustration
# rewrites its file. The generated Rust carries the freehold subject, so the value
# this process holds when it regenerates must be the value lustration just wrote —
# not the one that was in the file when the process started. Sourcing late is the
# whole mechanism: there is no re-read, no second copy, and no way to regenerate
# from a live subject even by mistake.
source "${ZRBLM_STERILIZE_ROOT}/Tools/rbk/rbp0/rbpc_constants.sh" || buc_die_now "Failed to source rbpc_constants.sh"

# Repo-relative targets: this process already stands at the tree's root, and the
# generators resolve from where they stand. The context generator reads the
# tabtarget directory it is handed, so pointing it at THIS tree's tabtargets is
# what makes the delivered reference document the delivered tabtargets — the
# withheld families are absent from it because they are absent from the tree, not
# because a list said to drop them.
buc_step "Regenerating derived files"

rbz_generate_context "${BURD_TABTARGET_DIR}" "${RBCC_tabtarget_context_file}" \
  || buc_die_now "Failed to regenerate tabtarget context"
rbz_generate_consts  "${RBCC_rbtdgc_consts_file}" \
  || buc_die_now "Failed to regenerate colophon consts"

buc_success "Tree lustrated and derived files regenerated"

# eof
