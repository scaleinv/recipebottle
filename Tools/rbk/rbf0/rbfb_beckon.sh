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
# Recipe Bottle Foundry - beckon cluster (guard-free): the per-fact "next
# tabtargets" signpost — after a fact is written, the emitter for that fact
# announces the tabtargets that CONSUME it. One emitter per fact type owns its
# consumer roster; today only the hallmark fact (RBF_FACT_HALLMARK) has one,
# with a narrower roster for the local hallmark a kludge writes.
# Composes the BUK buc_tabtarget primitive — no BUK change. Sourced by the
# hallmark-fact producers (rbfd director ordain, rbfk kludge).

set -euo pipefail

test -z "${ZRBFB_SOURCED:-}" || buc_die_now "Module rbfb multiply sourced - check sourcing hierarchy"
ZRBFB_SOURCED=1

source "${BASH_SOURCE[0]%/*}/../rbc0/rbcg_breviary.sh" || buc_die_now "Failed to source rbcg_breviary.sh"

######################################################################
# Beckon (rbfb_*)

# Announce the consumers of the hallmark fact an ordain just wrote.
#
# The roster is exactly the RBF_FACT_HALLMARK chain consumers: the rbsbc_palpate readers (summon, plumb, rekon)
# and the rbsbc_enchase writers that resolve THIS fact (anoint, `mitre`). It MUST
# agree with that enumeration — a consumer added there without a line here (or
# vice versa) is the drift this single home exists to prevent.
#
# Light context filtering, never a predicate farm: a consumer whose folio IS
# the hallmark gets it filled; a consumer taking a different folio prints a
# placeholder. No per-mode branching — every consumer is listed uniformly.
#
# Args: hallmark (the tag the HEAD just wrote)
rbfb_hallmark() {
  local -r z_hallmark="${1:-}"
  test -n "${z_hallmark}" || buc_die_now "rbfb_hallmark: hallmark required"

  buc_bare ""
  buc_bare "  This hallmark feeds:"

  # rbsbc_palpate readers of RBF_FACT_HALLMARK — folio IS the hallmark, fill it
  buc_tabtarget "${RBZ_SUMMON_HALLMARK}" "${z_hallmark}"
  buc_tabtarget "${RBZ_PLUMB_COMPACT}"   "${z_hallmark}"
  buc_tabtarget "${RBZ_PLUMB_FULL}"      "${z_hallmark}"
  buc_tabtarget "${RBZ_REKON_HALLMARK}"  "${z_hallmark}"

  # rbsbc_enchase writers of RBF_FACT_HALLMARK — folio is a different target,
  # so show a placeholder (anoint reads the hallmark with an empty express;
  # `mitre`'s folio is the nameplate to receive it)
  buc_tabtarget "${RBZ_ANOINT_GRAFT}"    "<graft-vessel>"
  buc_tabtarget "${RBZ_MITRE_HALLMARK}"  "<nameplate> ${RBCG_BOTTLE_BASE}|${RBCG_SENTRY_BASE}"
}

# Announce the consumers of a local hallmark the kludge door just wrote.
#
# A local hallmark stands in no registry, so the registry readers and the graft
# writer of the roster above cannot reach it: of the RBF_FACT_HALLMARK chain
# consumers, only `mitre` resolves it, writing it into a nameplate's sentry or
# bottle field. The crucible kludge doors mitre it themselves and raise no
# beckon.
#
# Args: hallmark (the tag the kludge just wrote)
rbfb_kludge_hallmark() {
  buc_doc_brief "Announce the consumers of a local hallmark the ${RBCG_ARK_KLUDGE_BASE} door just wrote"
  buc_doc_param "hallmark" "The tag the ${RBCG_ARK_KLUDGE_BASE} just wrote"
  buc_doc_shown || return 0

  local -r z_hallmark="${1:-}"
  test -n "${z_hallmark}" || buc_die_now "rbfb_kludge_hallmark: hallmark required"

  buc_bare ""
  buc_bare "  This hallmark feeds:"

  # rbsbc_enchase writer of RBF_FACT_HALLMARK — folio is the nameplate to receive it
  buc_tabtarget "${RBZ_MITRE_HALLMARK}"  "<nameplate> <${RBCG_SENTRY_BASE}|${RBCG_BOTTLE_BASE}>"
}

# eof
