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
# Recipe Bottle Handbook Onboarding - Start Here (menu)

set -euo pipefail

test -z "${ZRBHO0_SOURCED:-}" || return 0
ZRBHO0_SOURCED=1

# The vessel-mode words this module prints, from rb's generated constants. The
# sourced file carries its own inclusion guard, so a sibling sourcing it costs
# nothing.
source "${BASH_SOURCE[0]%/*}/../rbc0/rbcg_breviary.sh" || buc_die_now "Failed to source rbcg_breviary.sh"

# rbho_start_here — menu into the handbook family. The menu itself is
# static prose; each track opens with its own filesystem probes, so
# state-awareness lives in the tracks, not here.
rbho_start_here() {
  zrbho_sentinel

  buc_doc_brief "Menu — route learner into the handbook track that fits their state"
  buc_doc_shown || return 0

  local -r z_docs="${RBRR_PUBLIC_DOCS_URL}"
  buym_link_yawp "${z_docs}" "ccyolo"; local -r z_ccyolo="${z_buym_yelp}"
  buym_link_yawp "${z_docs}" "tadmor"; local -r z_tadmor="${z_buym_yelp}"

  buh_section "Recipe Bottle — Onboarding Start"
  buh_e
  buh_line "  ${RBYC_RECIPE_BOTTLE} builds container images with supply-chain provenance"
  buh_line "  and runs untrusted containers behind enforced network isolation."
  buh_e
  buh_line "  This menu points you at handbook tracks — self-describing teaching"
  buh_line "  documents that explain concepts and show you live probe status."
  buh_e
  buh_line "  New to ${RBYC_RECIPE_BOTTLE}? Begin with Configure your Repo's Environment,"
  buh_line "  under Foundation below. It sets up your ${BUBG_STATION_BASE} file and the secrets"
  buh_line "  directory that every other track relies on, the ${RBYC_PAYOR} track among"
  buh_line "  them. Not sure it was done on this clone? Show it again: showing a"
  buh_line "  track changes nothing, and its live probes report what already stands."
  buh_line "  Then pick Kludged ${RBYC_CRUCIBLES} (local, no cloud) or Director subtracks"
  buh_line "  (requires ${RBYC_PAYOR} + ${RBYC_DEPOT})."
  buh_e

  buh_section "Foundation"
  buh_e
  buh_line "  Foundation sets up two things on your workstation: the repository"
  buh_line "  ${RBYC_REGIME} (${RBYC_RBRR}, shared project settings) and the station ${RBYC_REGIME}"
  buh_line "  (${RBYC_BURS}, per-developer local settings). Local-only — no cloud ceremony yet."
  buh_e
  buh_line "    Configure your Repo's Environment (~5 min)"
  buh_line "      Universal prerequisite. ${RBYC_TABTARGETS}, ${RBYC_REGIMES},"
  buh_line "      ${RBYC_BURS} setup, validation, ${RBYC_LOGS}. Local-only, no cloud."
  buh_tt   "        " "${RBZ_ONBOARD_CRASH_COURSE}"
  buh_e

  buh_section "Kludged ${RBYC_CRUCIBLES}"
  buh_e
  buh_line "  A ${RBYC_CRUCIBLE} is this project's container sandbox: a ${RBYC_BOTTLE} runs"
  buh_line "  the workload, a ${RBYC_SENTRY} gates egress, and a ${RBYC_PENTACLE} owns their"
  buh_line "  shared network namespace. ${z_ccyolo} and ${z_tadmor} below both start"
  buh_line "  the same way:"
  buh_e
  buh_line "    * Build images locally — ${RBYC_KLUDGE} ${RBYC_SENTRY}/${RBYC_PENTACLE} and ${RBYC_BOTTLE}"
  buh_line "    * Start the sandbox    — ${RBYC_CHARGE} the ${RBYC_CRUCIBLE}"
  buh_e
  buh_line "  They diverge on what happens once the ${RBYC_CRUCIBLE} is ${RBYC_CHARGE_D}:"
  buh_e
  buh_line "    Inhabit the sandbox — explorer track (~20 min)"
  buh_line "      The ${RBYC_CCYOLO} ${RBYC_CRUCIBLE} runs Claude Code in a ${RBYC_BOTTLE} that"
  buh_line "      can only reach Anthropic. Requires a Claude OAuth subscription."
  buh_line "      After ${RBYC_CHARGE}:"
  buh_line "        * Run Claude Code in the sandbox (SSH into the ${RBYC_BOTTLE})"
  buh_line "        * Verify network containment     (manual curl against the allowlist)"
  buh_tt   "        " "${RBZ_ONBOARD_FIRST_CRUCIBLE}"
  buh_e
  buh_line "    Prove containment under attack — evaluator track (~15 min)"
  buh_line "      The tadmor ${RBYC_CRUCIBLE} pairs the same ${RBYC_SENTRY} with a hostile"
  buh_line "      ${RBYC_BOTTLE} carrying the ${RBYC_IFRIT} attack binary; >30 authored cases"
  buh_line "      exercise the containment primitives."
  buh_line "      After ${RBYC_CHARGE}:"
  buh_line "        * Tour the architecture      — ${RBYC_SENTRY}/${RBYC_PENTACLE}/${RBYC_BOTTLE} layers, defense-in-depth"
  buh_line "        * Run the adversarial suite  — ${RBYC_THEURGE} + ${RBYC_IFRIT}, per-case result reading"
  buh_tt   "        " "${RBZ_ONBOARD_TADMOR_SECURITY}"
  buh_e

  buh_section "Create Payor and Depot"
  buh_e
  buh_line "  A ${RBYC_DEPOT} is the facility where the team's container images are"
  buh_line "  built and stored — the ground truth other tracks rest on."
  buh_e
  buh_line "    ${RBYC_PAYOR} — establish a ${RBYC_MANOR} and provision the ${RBYC_DEPOT} (~30 min)"
  buh_tt   "        " "${RBZ_ONBOARD_PAYOR_HB}"
  buh_e

  buh_section "Director Subtracks"
  buh_e
  buh_line "  All tracks below require a provisioned ${RBYC_DEPOT} and a citizen"
  buh_line "  brevetted onto the ${RBYC_DIRECTOR} mantle, and onto the ${RBYC_RETRIEVER} mantle"
  buh_line "  that ${RBYC_TALLY}, ${RBYC_PLUMB} and ${RBYC_SUMMON} wear — donned at sign-in, no key file."
  buh_e
  buh_line "    ${RBHO_TRACK_FIRST_BUILD} (~30 min, under 10 of which is Cloud Build wall-clock)"
  buh_line "      Build your first image in the cloud with verified provenance."
  buh_line "      Steps:"
  buh_line "        * Provision the builder toolchain (Conclave the ${RBYC_RELIQUARY})"
  buh_line "        * Run your first tethered build   (${RBYC_CONJURE} a ${RBYC_SENTRY})"
  buh_line "        * Inspect images and SLSA         (${RBYC_TALLY}, ${RBYC_VOUCH}, ${RBYC_PLUMB}, ${RBYC_POUCH})"
  buh_line "        * Pull the image locally          (${RBYC_SUMMON} the ${RBYC_HALLMARK})"
  buh_line "        * Clean up                        (${RBYC_ABJURE}, ${RBYC_REKON})"
  buh_tt   "        " "${RBZ_ONBOARD_DIR_FIRST_BUILD}"
  buh_e
  buh_line "    ${RBYC_AIRGAP} Cloud Build (two Cloud Builds of 5-10 min each)"
  buh_line "      Build a ${RBYC_BOTTLE} on the ${RBYC_AIRGAP} pool, which has no public egress:"
  buh_line "      when measured on 261201, no address outside Google tried from it answered."
  buh_line "      Pre-stage every input in the ${RBYC_DEPOT} first — rust upstream base,"
  buh_line "      then a project-authored toolchain ${RBYC_VESSEL} — then build the"
  buh_line "      airgap ${RBYC_BOTTLE} against those pre-staged layers."
  buh_line "      Steps:"
  buh_line "        * Capture the upstream base                (${RBCG_LODE_ENSCONCE_BASE_LETTRINE} into the ${RBYC_DEPOT}, ${RBCG_DIRECTOR_FEOFF_BASE_LETTRINE} the toolchain ${RBYC_VESSEL})"
  buh_line "        * Build the toolchain as the new base      (${RBYC_CONJURE} the toolchain ${RBYC_VESSEL} ${RBYC_TETHERED}, point the airgap ${RBYC_BOTTLE} at it)"
  buh_line "        * Build the final image on the airgap pool (${RBYC_CONJURE} the airgap ${RBYC_BOTTLE} in ${RBYC_AIRGAP} mode)"
  buh_line "        * Ready the guard image                    (${RBYC_KLUDGE} moriah's ${RBYC_SENTRY} — a teaching shortcut)"
  buh_line "        * Attack the sandbox                       (run the adversarial suite, which ${RBCG_CHARGE_THIRD_SINGULAR} moriah)"
  buh_line "        * Compare provenance side by side          (${RBYC_PLUMB} the toolchain and the airgap ${RBYC_BOTTLE})"
  buh_tt   "        " "${RBZ_ONBOARD_DIR_AIRGAP}"
  buh_e
  buh_line "    ${RBYC_ANNEX} — Safe PlantUML Container (~10 min)"
  buym_link_yawp "${z_docs}" "pluml" "pluml"; local -r z_pluml="${z_buym_yelp}"
  buh_line "      Mirror an upstream image by digest — no Dockerfile, no build."
  buh_line "      PlantUML renders diagrams but its Docker Hub image could"
  buh_line "      phone home. ${RBYC_ANNEX} pins it; the ${RBYC_SENTRY} blocks all egress."
  buh_line "      The ${z_pluml} ${RBYC_CRUCIBLE} deliberately mixes a ${RBYC_KLUDGE_D} ${RBYC_SENTRY} with"
  buh_line "      an ${RBCG_VESSEL_MODE_ANNEX_PAST} ${RBYC_BOTTLE} — two build roads in one ${RBYC_CRUCIBLE} is the"
  buh_line "      expected shape, not a defect."
  buh_line "      Steps:"
  buh_line "        * Prepare the guard image                  (${RBYC_KLUDGE} the ${RBYC_SENTRY})"
  buh_line "        * Pin the upstream image by digest         (${RBYC_ANNEX} PlantUML)"
  buh_line "        * Check the provenance verdict             (${RBYC_PLUMB} reads DIGEST_PIN_VERIFIED — image not built here)"
  buh_line "        * Render a diagram behind the ${RBYC_SENTRY}   (${RBYC_CHARGE} the ${z_pluml} ${RBYC_CRUCIBLE})"
  buh_tt   "        " "${RBZ_ONBOARD_DIR_ANNEX}"
  buh_e
  buh_line "    ${RBYC_GRAFT} — Local Image Publishing (~10 min)"
  buh_line "      Push a locally-built image to the Depot. The ${RBYC_DIRECTOR} owns"
  buh_line "      the entire build — SLSA cannot vouch for this image. The Vouch"
  buh_line "      verdict reads GRAFTED: an explicit signal that provenance stops"
  buh_line "      at the local machine. Development and prototyping workflow, not"
  buh_line "      the enterprise path for production supply chain."
  buh_line "      Steps:"
  buh_line "        * Tag a local image            (busybox, pulled and tagged on your machine)"
  buh_line "        * Publish the local image      (${RBYC_GRAFT} it to the ${RBYC_DEPOT})"
  buh_line "        * Check the provenance verdict (${RBYC_PLUMB} reads GRAFTED, no chain)"
  buh_tt   "        " "${RBZ_ONBOARD_DIR_GRAFT}"
  buh_e

}

# eof
