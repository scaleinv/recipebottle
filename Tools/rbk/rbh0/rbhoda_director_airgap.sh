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
# Recipe Bottle Handbook Onboarding - Director Airgap Cloud Build
#
# Sequel to Your First Cloud Build (rbhodf). Teaches the airgap
# supply chain: ensconce upstream and feoff it into the forge, conjure
# the forge tethered, conjure the airgap ifrit from the forge, kludge
# moriah's Sentry, mitre the airgap Hallmark into moriah, run the
# security suite, and plumb the forge beside the airgap Bottle.

set -euo pipefail

test -z "${ZRBHODA_SOURCED:-}" || return 0
ZRBHODA_SOURCED=1

# The verb words this module prints, from rb's generated constants. The
# sourced file carries its own inclusion guard, so a sibling sourcing it costs
# nothing.
source "${BASH_SOURCE[0]%/*}/../rbc0/rbcg_breviary.sh" || buc_die_now "Failed to source rbcg_breviary.sh"

rbho_director_airgap() {
  zrbho_sentinel

  buc_doc_brief "${RBHO_TRACK_AIRGAP} — ${RBCG_LODE_ENSCONCE_BASE} and ${RBCG_DIRECTOR_FEOFF_BASE}, conjure base, conjure airgap, charge moriah, compare plumb"
  buc_doc_shown || return 0

  local -r z_moniker="moriah"
  local -r z_tether_moniker="tadmor"
  local -r z_forge_vessel="rbev_bottle_ifrit_forge"
  local -r z_airgap_vessel="rbev_bottle_ifrit_airgap"
  local -r z_forge_rbrv="${RBRR_VESSEL_DIR}/${z_forge_vessel}/${RBCC_rbrv_file}"
  local -r z_airgap_rbrv="${RBRR_VESSEL_DIR}/${z_airgap_vessel}/${RBCC_rbrv_file}"
  local -r z_moriah_rbrn="${RBCC_moorings_dir}/${RBCC_nameplate_sprue}${z_moniker}/${RBCC_rbrn_file}"

  local z_has_depot=0
  if test -f "${RBCC_rbrd_file}"; then
    local z_line=""
    while IFS= read -r z_line || test -n "${z_line}"; do
      case "${z_line}" in RBRD_DEPOT_MONIKER=?*) z_has_depot=1; break ;; esac
    done < "${RBCC_rbrd_file}"
  fi

  local z_forge_base_anchored=0
  if test -f "${z_forge_rbrv}"; then
    local z_forge_anchor=""
    local z_forge_anchor_status=0
    z_forge_anchor=$(zrbho_po_extract_capture "${z_forge_rbrv}" "RBRV_IMAGE_1_ANCHOR") || z_forge_anchor_status=$?
    test "${z_forge_anchor_status}" -eq 0 || z_forge_anchor=""
    test -z "${z_forge_anchor}" || z_forge_base_anchored=1
  fi

  local z_airgap_base_anchored=0
  if test -f "${z_airgap_rbrv}"; then
    local z_anchor=""
    local z_anchor_status=0
    z_anchor=$(zrbho_po_extract_capture "${z_airgap_rbrv}" "RBRV_IMAGE_1_ANCHOR") || z_anchor_status=$?
    test "${z_anchor_status}" -eq 0 || z_anchor=""
    test -z "${z_anchor}" || z_airgap_base_anchored=1
  fi

  local z_sentry_ready=0
  local z_airgap_ordained=0
  if test -f "${z_moriah_rbrn}"; then
    local z_sentry_hallmark=""
    local z_sentry_hallmark_status=0
    z_sentry_hallmark=$(zrbho_po_extract_capture "${z_moriah_rbrn}" "RBRN_SENTRY_HALLMARK") || z_sentry_hallmark_status=$?
    test "${z_sentry_hallmark_status}" -eq 0 || z_sentry_hallmark=""
    test -z "${z_sentry_hallmark}" || z_sentry_ready=1
    local z_moriah_hallmark=""
    local z_moriah_hallmark_status=0
    z_moriah_hallmark=$(zrbho_po_extract_capture "${z_moriah_rbrn}" "RBRN_BOTTLE_HALLMARK") || z_moriah_hallmark_status=$?
    test "${z_moriah_hallmark_status}" -eq 0 || z_moriah_hallmark=""
    test -z "${z_moriah_hallmark}" || z_airgap_ordained=1
  fi

  buym_link_yawp "${RBRR_PUBLIC_DOCS_URL}" "Vessel"    "${z_forge_vessel}";   local -r z_lk_forge="${z_buym_yelp}"
  buym_link_yawp "${RBRR_PUBLIC_DOCS_URL}" "Vessel"    "${z_airgap_vessel}";  local -r z_lk_airgap="${z_buym_yelp}"
  buym_link_yawp "${RBRR_PUBLIC_DOCS_URL}" "Nameplate" "${z_moniker}";        local -r z_lk_moriah="${z_buym_yelp}"
  buym_link_yawp "${RBRR_PUBLIC_DOCS_URL}" "Nameplate" "${z_tether_moniker}"; local -r z_lk_tadmor="${z_buym_yelp}"

  buh_section "${RBHO_TRACK_AIRGAP} — Your Own Supply Chain"
  buh_e
  buh_line "In ${RBHO_TRACK_FIRST_BUILD} you ${RBYC_ORDAIN}ed a ${RBYC_VESSEL} on the"
  buh_line "${RBYC_TETHERED} pool — Cloud Build pulled base images from the"
  buh_line "public internet during the build. The ${RBYC_AIRGAP} pool removes that"
  buh_line "dependency: every input is pre-staged in your ${RBYC_DEPOT}, and when"
  buh_line "measured on 261201 none of the addresses outside Google tried from"
  buh_line "that pool answered."
  buh_e
  buh_line "This track builds ${z_lk_airgap} — the ${RBYC_BOTTLE} variant that"
  buh_line "matches the ifrit you met in the ${z_lk_tadmor} adversarial suite,"
  buh_line "now with full supply-chain discipline. The chain has three links:"
  buh_e
  buh_line "  1. Capture the rust base from upstream into your ${RBYC_DEPOT} (${RBCG_LODE_ENSCONCE_BASE} into"
  buh_line "     a bole Lode), then ${RBCG_DIRECTOR_FEOFF_BASE} it into the toolchain ${RBYC_VESSEL}"
  buh_line "  2. Build a project-authored toolchain ${RBYC_VESSEL} ${RBYC_TETHERED}"
  buh_line "  3. Build the airgap ${RBYC_BOTTLE} ${RBYC_AIRGAP} from the ${z_lk_forge} ${RBYC_HALLMARK}"
  buh_e
  buh_line "Then ${RBCG_NAMEPLATE_MITRE_BASE} the resulting ${RBYC_HALLMARK} into the ${z_lk_moriah}"
  buh_line "${RBYC_NAMEPLATE} beside a ${RBYC_KLUDGE_D} ${RBYC_SENTRY}, and run against it the"
  buh_line "same security suite you ran against ${z_lk_tadmor}."
  buh_e

  buh_line "Prerequisites:"
  buh_e
  if test "${z_has_depot}" = "1"; then
    buh_line "${RBYC_PROBE_YES}${RBYC_DEPOT} configured (RBRD_DEPOT_MONIKER populated)"
  else
    buh_line "${RBYC_PROBE_NO}${RBYC_DEPOT} not configured — the ${RBYC_PAYOR} must establish the ${RBYC_DEPOT}:"
    buh_tt "      " "${RBZ_ONBOARD_PAYOR_HB}"
  fi
  buh_e
  buh_line "This track assumes you have completed ${RBHO_TRACK_FIRST_BUILD} —"
  buh_line "the ${RBYC_RELIQUARY} is conclaved and you have ${RBYC_ORDAIN}ed at least"
  buh_line "one ${RBYC_VESSEL} on the ${RBYC_TETHERED} pool."
  buh_e

  if test "${z_has_depot}" = "0"; then
    buh_error "Complete the prerequisites above before continuing."
    buh_e
    buh_tt "Return to start: " "${RBZ_ONBOARD_START_HERE}"
    buh_e
    return 0
  fi

  buh_step_style "Step " " — "

  buh_step1 "${RBCG_LODE_ENSCONCE_BASE_LETTRINE} the upstream base, then ${RBCG_DIRECTOR_FEOFF_BASE} it into ${z_lk_forge}"
  buh_e
  buh_line "The airgap chain starts with ownership. ${RBCG_LODE_ENSCONCE_BASE_LETTRINE} captures an"
  buh_line "upstream image — here rust:slim-bookworm — into a bole Lode in your"
  buh_line "${RBYC_DEPOT}, recording the digest it captured, and names the Lode by a"
  buh_line "touchmark: a stamp of the capture's time, such as b261201070619."
  buh_e
  buh_line "The ${z_lk_forge} ${RBYC_VESSEL} declares its upstream base in"
  buh_line "its ${RBYC_RBRV} file:"
  buh_e
  buh_code "   RBRV_IMAGE_1_ORIGIN=rust:slim-bookworm"
  buh_code "   RBRV_IMAGE_1_ANCHOR="
  buh_e
  buh_line "ORIGIN names where the image comes from. ANCHOR stands blank until"
  buh_line "you ${RBCG_DIRECTOR_FEOFF_BASE} it below."
  buh_e
  buh_line "${RBCG_LODE_ENSCONCE_BASE_LETTRINE} refuses on a dirty working tree, so commit anything"
  buh_line "pending first. Then ${RBCG_LODE_ENSCONCE_BASE} ${z_lk_forge}:"
  buh_e
  buh_tt "   " "${RBZ_ENSCONCE_BOLE}" "" " ${z_forge_vessel}"
  buh_e
  buh_line "${RBCG_LODE_ENSCONCE_BASE_LETTRINE} inspects the current upstream image and captures it into"
  buh_line "a bole Lode in your ${RBYC_DEPOT}. Re-ensconcing captures current"
  buh_line "upstream — if upstream rotates, the next capture records a different"
  buh_line "digest under a new touchmark, and that is the operation surfacing the change."
  buh_e
  buh_line "${RBCG_LODE_ENSCONCE_BASE_LETTRINE} writes no ${RBYC_RBRV}. ${RBCG_DIRECTOR_FEOFF_BASE_LETTRINE} is the act that elects the"
  buh_line "captured touchmark into ${z_lk_forge}'s ANCHOR. Run it straight after the"
  buh_line "${RBCG_LODE_ENSCONCE_BASE}, before anything else from tt/, and it reads the touchmark the"
  buh_line "${RBCG_LODE_ENSCONCE_BASE} handed forward:"
  buh_e
  buh_tt "   " "${RBZ_FEOFF_BOLE}" "" " ${z_forge_vessel}"
  buh_e
  buh_line "If you ran anything else in between, give it the touchmark the"
  buh_line "${RBCG_LODE_ENSCONCE_BASE} printed as a second argument instead. Success is a line"
  buh_line "opening ${RBCG_DIRECTOR_FEOFF_PAST_LETTRINE} ${z_forge_vessel}: RBRV_IMAGE_1_ANCHOR= and the Lode's locator."
  buh_e
  buh_line "Commit the ${RBYC_RBRV} change — ${RBYC_ORDAIN} below refuses on an uncommitted tree."
  buh_e
  if test "${z_forge_base_anchored}" = "1"; then
    buh_line "${RBYC_PROBE_YES}${z_lk_forge} base anchor elected"
  else
    buh_line "${RBYC_PROBE_NO}${z_lk_forge} base anchor blank — ${RBCG_LODE_ENSCONCE_BASE} and ${RBCG_DIRECTOR_FEOFF_BASE} above, then commit"
  fi
  buh_e

  buh_step1 "${RBYC_CONJURE} ${z_lk_forge} ${RBYC_TETHERED}, then point the airgap ${RBYC_BOTTLE} at it"
  buh_e
  buh_line "It is a project-authored toolchain image that pre-stages"
  buh_line "apt packages and warms the cargo cache so the airgap build"
  buh_line "downstream has nothing to fetch."
  buh_e
  buh_line "Build it on the ${RBYC_TETHERED} pool — its ${RBYC_RBRV} declares:"
  buh_e
  buh_code "   RBRV_EGRESS_MODE=rbnve_tether"
  buh_e
  buh_line "${RBYC_ORDAIN} reads this and routes to the ${RBYC_TETHERED} pool:"
  buh_e
  buh_tt "   " "${RBZ_ORDAIN_HALLMARK}" "" " ${z_forge_vessel}"
  buh_e
  buh_line "Wall-clock: about 5-10 minutes across the declared platforms, the"
  buh_line "${RBYC_VOUCH} at its end included. This ${RBYC_VESSEL} is toolchain plumbing"
  buh_line "that your customer code will be built against — it is not itself"
  buh_line "customer code, which is why ${RBYC_TETHERED} build is acceptable at this layer."
  buh_e
  buh_line "Now bridge: the airgap ${RBYC_VESSEL} ${z_lk_airgap} declares"
  buh_line "${z_lk_forge} as its base:"
  buh_e
  buh_code "   RBRV_IMAGE_1_ORIGIN=rbev_bottle_ifrit_forge"
  buh_code "   RBRV_IMAGE_1_ANCHOR="
  buh_e
  buh_line "ORIGIN names the producer ${RBYC_VESSEL} (lineage); ANCHOR will hold"
  buh_line "the locator pointing at the just-built ${RBYC_HALLMARK} inside"
  buh_line "your ${RBYC_DEPOT}'s hallmark namespace. ${RBYC_ORDAIN} wrote that"
  buh_line "${RBYC_HALLMARK} to the fact file — straight after the ${RBYC_ORDAIN}, before"
  buh_line "you run anything else from tt/, capture it:"
  buh_e
  buh_code "   export FORGE_HALLMARK=\$(cat ${BURD_OUTPUT_DIR}/${RBF_FACT_HALLMARK})"
  buh_e
  buh_line "Open the airgap ${RBYC_RBRV} and set ANCHOR to that ${RBYC_HALLMARK}'s locator:"
  buh_e
  buh_code "   RBRV_IMAGE_1_ANCHOR=rbi_hm/\${FORGE_HALLMARK}/image:\${FORGE_HALLMARK}"
  buh_e
  buh_line "Substitute the captured hallmark into the locator, and commit the"
  buh_line "change — the airgap ${RBYC_ORDAIN} below refuses on an uncommitted tree."
  buh_e
  buh_line "Ensconce is not invoked on the airgap ${RBYC_VESSEL} — its"
  buh_line "${RBYC_RBRV}'s ANCHOR points at ${z_lk_forge}'s ${RBYC_HALLMARK}"
  buh_line "subtree, and the hallmark's existence in your ${RBYC_DEPOT} is"
  buh_line "established by ${z_lk_forge}'s ${RBYC_ORDAIN} success above. Conjure"
  buh_line "resolves the locator at airgap-bottle build time."
  buh_e
  if test "${z_airgap_base_anchored}" = "1"; then
    buh_line "${RBYC_PROBE_YES}Airgap base anchor populated — base ${RBYC_HALLMARK} ready"
  else
    buh_line "${RBYC_PROBE_NO}Airgap base anchor empty — ${RBYC_CONJURE} ${z_lk_forge}, then write the locator into the airgap ${RBYC_RBRV}"
  fi
  buh_e

  buh_step1 "${RBYC_CONJURE} the airgap ${RBYC_BOTTLE} ${RBYC_AIRGAP}"
  buh_e
  buh_line "Now the airgap build has everything it needs inside your"
  buh_line "${RBYC_DEPOT} — rust toolchain, apt packages, cargo cache, all"
  buh_line "pre-staged in the ${z_lk_forge} base ${RBYC_HALLMARK}."
  buh_e
  buh_line "The airgap ${RBYC_VESSEL}'s Dockerfile starts FROM that ${RBYC_HALLMARK}:"
  buh_e
  buh_code "   ARG RBF_IMAGE_1"
  buh_code "   FROM \${RBF_IMAGE_1}"
  buh_e
  buh_line "RBF_IMAGE_1 is resolved from RBRV_IMAGE_1_ANCHOR at build time."
  buh_line "The ${RBYC_AIRGAP} pool has no public egress: when measured on 261201,"
  buh_line "none of the addresses outside Google tried from it answered, while"
  buh_line "Google's own services did, its mirror of Docker Hub among them."
  buh_e
  buh_line "${RBYC_ORDAIN}:"
  buh_e
  buh_tt "   " "${RBZ_ORDAIN_HALLMARK}" "" " ${z_airgap_vessel}"
  buh_e
  buh_line "Another 5-10 minutes. The ${RBYC_VOUCH} at the end verifies the"
  buh_line "SLSA ${RBYC_PROVENANCE} chain; it says nothing of the pool the"
  buh_line "build ran on."
  buh_e
  buh_line "Straight after the ${RBYC_ORDAIN}, before you run anything else from tt/,"
  buh_line "read the airgap ${RBYC_BOTTLE}'s ${RBYC_HALLMARK} from the fact file ${RBYC_ORDAIN} wrote:"
  buh_e
  buh_code "   export ${RBYC_HANDBOOK_HALLMARK_NAME}=\$(cat ${BURD_OUTPUT_DIR}/${RBF_FACT_HALLMARK})"
  buh_e

  buh_step1 "Ready a ${RBYC_SENTRY} for ${z_lk_moriah}"
  buh_e
  buh_line "Before you can ${RBYC_CHARGE} ${z_lk_moriah}, its ${RBYC_NAMEPLATE} needs a ${RBYC_SENTRY}"
  buh_line "${RBYC_HALLMARK} as well as a ${RBYC_BOTTLE} one. ${RBYC_KLUDGE} the ${RBYC_SENTRY} locally:"
  buh_line "the host builds the image and ${RBCG_NAMEPLATE_MITRE_THIRD_SINGULAR} its ${RBYC_HALLMARK} into"
  buh_line "${z_lk_moriah}. ${RBYC_KLUDGE} refuses on a dirty working tree, so commit"
  buh_line "anything pending first:"
  buh_e
  buh_tt "   " "${RBZ_CRUCIBLE_KLUDGE_SENTRY}" "" " ${z_moniker}"
  buh_e
  buh_line "Commit the ${RBYC_RBRN} change — ${RBYC_CHARGE} refuses a ${RBYC_NAMEPLATE} with"
  buh_line "uncommitted changes."
  buh_e
  buh_line "This is a teaching convenience, a shortcut: the ${RBYC_KLUDGE_D} ${RBYC_SENTRY} is a"
  buh_line "local build with no ${RBYC_VOUCH}. The airgap claim of this track is of the"
  buh_line "${RBYC_BOTTLE}, not the ${RBYC_SENTRY}. Outside a lesson, the road is a ${RBYC_SENTRY}"
  buh_line "built in the cloud and ${RBCG_NAMEPLATE_MITRE_PAST} into the ${RBYC_NAMEPLATE}."
  buh_e
  if test "${z_sentry_ready}" = "1"; then
    buh_line "${RBYC_PROBE_YES}${z_lk_moriah} ${RBYC_SENTRY} hallmark installed"
  else
    buh_line "${RBYC_PROBE_NO}${z_lk_moriah} ${RBYC_SENTRY} hallmark is blank — ${RBYC_KLUDGE} it above"
  fi
  buh_e

  buh_step1 "Install the ${RBYC_HALLMARK} into ${z_lk_moriah} and run the security suite"
  buh_e
  buh_line "The cloud-built ${RBYC_HALLMARK} is now in your ${RBYC_DEPOT}. The"
  buh_line "${z_lk_moriah} ${RBYC_NAMEPLATE} names how that ${RBYC_HALLMARK} runs as"
  buh_line "a ${RBYC_CRUCIBLE}. ${RBYC_HALLMARK} and ${RBYC_NAMEPLATE} are separate"
  buh_line "artifacts — one is the build product, the other is the deployment"
  buh_line "config."
  buh_e
  buh_line "${RBCG_NAMEPLATE_MITRE_BASE_LETTRINE} the ${RBYC_HALLMARK} you read after the airgap ${RBYC_ORDAIN} into"
  buh_line "${z_lk_moriah}'s ${RBYC_BOTTLE} hallmark, which stands blank until you do —"
  buh_line "${RBCG_NAMEPLATE_MITRE_NOMINALIZATION} writes the ${RBYC_RBRN} for you:"
  buh_e
  buh_tt "   " "${RBZ_MITRE_HALLMARK}" "" " ${z_moniker} ${RBCG_BOTTLE_BASE} ${RBYC_HANDBOOK_HALLMARK_REF}"
  buh_e
  buh_line "Commit the change."
  buh_e
  if test "${z_airgap_ordained}" = "1"; then
    buh_line "${RBYC_PROBE_YES}${z_lk_moriah} ${RBYC_BOTTLE} hallmark installed"
  else
    buh_line "${RBYC_PROBE_NO}${z_lk_moriah} ${RBYC_BOTTLE} hallmark is blank — ${RBCG_NAMEPLATE_MITRE_BASE} it above"
  fi
  buh_e
  buh_line "Run the security suite — the same suite you ran"
  buh_line "against ${z_lk_tadmor} with kludged ${RBYC_HALLMARKS}:"
  buh_e
  buh_tt "   " "rbw-tf" "" " ${z_moniker}"
  buh_e
  buh_line "The fixture ${RBCG_CHARGE_THIRD_SINGULAR} ${z_lk_moriah}, runs its security cases"
  buh_line "against it, and ${RBCG_QUENCH_THIRD_SINGULAR} it again at the end."
  buh_e
  buh_line "Expect green across the board. Same attacks, same containment"
  buh_line "boundaries, same expected responses — now against a ${RBYC_BOTTLE}"
  buh_line "built with full airgap supply-chain discipline."
  buh_e
  buh_line "This closes the loop: you built the validated airgap security"
  buh_line "infrastructure yourself. Containment holds regardless of how the"
  buh_line "${RBYC_HALLMARK} was produced."
  buh_e
  buh_line "To bring ${z_lk_moriah} up for yourself afterwards, ${RBYC_CHARGE} it:"
  buh_e
  buh_tt "   " "${RBZ_CRUCIBLE_CHARGE}" "${z_moniker}"
  buh_e

  buh_step1 "Compare ${RBYC_PLUMB} output — the ${RBYC_TETHERED} toolchain beside the ${RBYC_AIRGAP} ${RBYC_BOTTLE}"
  buh_e
  buh_line "${RBYC_PLUMB} displays the ${RBYC_PROVENANCE} evidence attached to a"
  buh_line "${RBYC_HALLMARK}. This track left two ${RBYC_CONJURED} ${RBYC_HALLMARKS} in your"
  buh_line "${RBYC_DEPOT}: the ${z_lk_forge} toolchain, built ${RBYC_TETHERED}, and the"
  buh_line "airgap ${RBYC_BOTTLE} built from it. ${RBYC_PLUMB} takes a ${RBYC_HALLMARK} alone."
  buh_e
  buh_line "Airgap ${RBYC_BOTTLE} — the ${RBYC_HALLMARK} you ${RBCG_NAMEPLATE_MITRE_PAST} into ${z_lk_moriah}:"
  buh_e
  buh_tt "   " "${RBZ_PLUMB_FULL}" "" " ${RBYC_HANDBOOK_HALLMARK_REF}"
  buh_e
  buh_line "${RBYC_TETHERED} toolchain — the ${z_lk_forge} ${RBYC_HALLMARK} you captured as FORGE_HALLMARK:"
  buh_e
  buh_tt "   " "${RBZ_PLUMB_FULL}" "" " \${FORGE_HALLMARK}"
  buh_e
  buh_line "What to look for, side by side:"
  buh_e
  buh_line "  Base Image  Each shows a resolved base, signed into its attest"
  buh_line "              image and pinned by @sha256 digest. The toolchain's"
  buh_line "              names the bole Lode you ${RBCG_LODE_ENSCONCE_PAST} (rbi_ld/...); the"
  buh_line "              airgap ${RBYC_BOTTLE}'s names the toolchain ${RBYC_HALLMARK}'s"
  buh_line "              image (rbi_hm/...)."
  buh_e
  buh_line "  ${RBYC_SBOM}        The package count and types syft found in each image."
  buh_e
  buh_line "  ${RBYC_VOUCH}       Both are ${RBYC_CONJURED}: each reads method dsse-envelope"
  buh_line "              and a per-platform verdict of pass."
  buh_e
  buh_line "  ${RBYC_PROVENANCE}  Both carry an SLSA chain of the same kind. Neither"
  buh_line "              ${RBYC_VOUCH} names the pool its build ran on."
  buh_e
  buh_line "For the same sections without the package inventory, licensing and Dockerfile:"
  buh_e
  buh_tt "   " "${RBZ_PLUMB_COMPACT}" "" " ${RBYC_HANDBOOK_HALLMARK_REF}"
  buh_e

  buh_step1 "The pattern"
  buh_e
  buh_line "An airgap supply chain has three links. Any future airgap build"
  buh_line "follows the same shape:"
  buh_e
  buh_line "   1. ${RBCG_LODE_ENSCONCE_BASE_LETTRINE} the upstream base into a bole Lode in your ${RBYC_DEPOT},"
  buh_line "      ${RBCG_DIRECTOR_FEOFF_BASE} its touchmark into the toolchain's ANCHOR, and commit"
  buh_line "   2. ${RBYC_CONJURE} ${z_lk_forge} ${RBYC_TETHERED}, write its ${RBYC_HALLMARK} locator"
  buh_line "      into the consumer's ${RBYC_RBRV} ANCHOR, and commit"
  buh_line "   3. ${RBYC_CONJURE} the final ${RBYC_BOTTLE} ${RBYC_AIRGAP} from the ${z_lk_forge} ${RBYC_HALLMARK}"
  buh_e
  buh_line "${RBYC_PLUMB} shows the chain in each ${RBYC_HALLMARK}'s resolved base: the"
  buh_line "toolchain's names the bole Lode, the ${RBYC_BOTTLE}'s names the toolchain"
  buh_line "${RBYC_HALLMARK}. A ${RBYC_KLUDGE_D} ${RBYC_HALLMARK}, like the ${RBYC_SENTRY} above, has no"
  buh_line "${RBYC_VOUCH} and cannot be ${RBCG_ARK_PLUMB_PAST}."
  buh_e

  buh_tt "Return to start: " "${RBZ_ONBOARD_START_HERE}"
  buh_e
}

# eof
