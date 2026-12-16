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
# Recipe Bottle Handbook Onboarding - Director Annex Mode
#
# Teaches annex mode using rbev_bottle_plantuml: pin an upstream image
# by digest into GAR, no Dockerfile, no build context, no SLSA. The
# pluml Crucible deliberately mixes a kludged Sentry with an annexed
# Bottle — two build roads cohabiting in one Crucible is the
# expected shape, not a defect.

set -euo pipefail

test -z "${ZRBHODB_SOURCED:-}" || return 0
ZRBHODB_SOURCED=1

# The vessel-mode words this module prints, from rb's generated constants. The
# sourced file carries its own inclusion guard, so a sibling sourcing it costs
# nothing.
source "${BASH_SOURCE[0]%/*}/../rbc0/rbcg_breviary.sh" || buc_die_now "Failed to source rbcg_breviary.sh"

rbho_director_annex() {
  zrbho_sentinel

  buc_doc_brief "${RBCG_VESSEL_MODE_ANNEX_BASE_LETTRINE} Cloud Build — pin upstream image by digest, mode-mixture pluml Crucible"
  buc_doc_shown || return 0

  local -r z_moniker="pluml"
  local -r z_vessel="rbev_bottle_plantuml"
  local -r z_vessel_rbrv="${RBRR_VESSEL_DIR}/${z_vessel}/${RBCC_rbrv_file}"
  local -r z_pluml_rbrn="${RBCC_moorings_dir}/${RBCC_nameplate_sprue}${z_moniker}/${RBCC_rbrn_file}"


  local z_has_depot=0
  if test -f "${RBCC_rbrd_file}"; then
    local z_line=""
    while IFS= read -r z_line || test -n "${z_line}"; do
      case "${z_line}" in RBRD_DEPOT_MONIKER=?*) z_has_depot=1; break ;; esac
    done < "${RBCC_rbrd_file}"
  fi

  local z_sentry_ready=0
  if test -f "${z_pluml_rbrn}"; then
    local z_sentry_hallmark=""
    local z_sentry_hallmark_status=0
    z_sentry_hallmark=$(zrbho_po_extract_capture "${z_pluml_rbrn}" "RBRN_SENTRY_HALLMARK") || z_sentry_hallmark_status=$?
    test "${z_sentry_hallmark_status}" -eq 0 || z_sentry_hallmark=""
    case "${z_sentry_hallmark}" in
      ""|PENDING-*) ;;
      *) z_sentry_ready=1 ;;
    esac
  fi

  local z_bottle_bound=0
  if test -f "${z_pluml_rbrn}"; then
    local z_bottle_hallmark=""
    local z_bottle_hallmark_status=0
    z_bottle_hallmark=$(zrbho_po_extract_capture "${z_pluml_rbrn}" "RBRN_BOTTLE_HALLMARK") || z_bottle_hallmark_status=$?
    test "${z_bottle_hallmark_status}" -eq 0 || z_bottle_hallmark=""
    case "${z_bottle_hallmark}" in
      ""|PENDING-*) ;;
      *) z_bottle_bound=1 ;;
    esac
  fi

  local z_vessel_yoked=0
  if test -f "${z_vessel_rbrv}"; then
    local z_vessel_stamp=""
    local z_vessel_stamp_status=0
    z_vessel_stamp=$(zrbho_po_extract_capture "${z_vessel_rbrv}" "RBRV_RELIQUARY") || z_vessel_stamp_status=$?
    test "${z_vessel_stamp_status}" -eq 0 || z_vessel_stamp=""
    test -z "${z_vessel_stamp}" || z_vessel_yoked=1
  fi

  buym_link_yawp "${RBRR_PUBLIC_DOCS_URL}" "Vessel"    "${z_vessel}";   local -r z_lk_vessel="${z_buym_yelp}"
  buym_link_yawp "${RBRR_PUBLIC_DOCS_URL}" "Nameplate" "${z_moniker}";  local -r z_lk_pluml="${z_buym_yelp}"

  buh_section "${RBHO_TRACK_ANNEX} — Pin Upstream by Digest"
  buh_e
  buh_line "${RBHO_TRACK_FIRST_BUILD} taught ${RBYC_CONJURE} — Cloud Build constructs"
  buh_line "the ${RBYC_VESSEL} image from the project's Dockerfile, and SLSA"
  buh_line "${RBYC_PROVENANCE} attests the build chain. ${RBYC_ANNEX} is the simplest"
  buh_line "${RBYC_ORDAIN} mode: no Dockerfile, no build context, no image build —"
  buh_line "Cloud Build runs gcrane to copy the digest-pinned upstream image into"
  buh_line "your ${RBYC_DEPOT}, then about/vouch records what was mirrored."
  buh_e
  buh_line "This track ${RBCG_VESSEL_MODE_ANNEX_THIRD_SINGULAR} ${z_lk_vessel} — the PlantUML server image. PlantUML"
  buh_line "renders diagrams, but its Docker Hub source could phone home if run"
  buh_line "naked. ${RBYC_ANNEX} pins it by content hash; the ${RBYC_SENTRY} blocks all"
  buh_line "egress at runtime. You get the tool without the risk."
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

  if test "${z_has_depot}" = "0"; then
    buh_error "Complete the prerequisites above before continuing."
    buh_e
    buh_tt "Return to start: " "${RBZ_ONBOARD_START_HERE}"
    buh_e
    return 0
  fi

  buh_section "Mixed build roads — name them explicitly"
  buh_e
  buh_line "The ${z_lk_pluml} ${RBYC_CRUCIBLE} in this track pairs a ${RBYC_KLUDGE_D}"
  buh_line "${RBYC_SENTRY} with an ${RBYC_ANNEX}-pinned PlantUML ${RBYC_BOTTLE}. A ${RBYC_KLUDGE} is no"
  buh_line "${RBYC_ORDAIN} mode — it builds on this machine — so two build roads"
  buh_line "cohabit in one ${RBYC_CRUCIBLE}: the expected shape, not a defect. The"
  buh_line "${RBCG_VESSEL_MODE_ANNEX_PAST_LETTRINE} ${RBYC_BOTTLE} carries its own ${RBYC_VOUCH} verdict, the ${RBYC_KLUDGE_D}"
  buh_line "${RBYC_SENTRY} carries none, and a ${RBYC_NAMEPLATE} can pin ${RBYC_HALLMARKS} of"
  buh_line "either road without conflict."
  buh_e
  buh_line "The ${RBYC_SENTRY} enforces network policy regardless of how it was"
  buh_line "built; the policy is what's load-bearing, not the build road behind"
  buh_line "it. The ${RBCG_VESSEL_MODE_ANNEX_BASE} lesson is about what happens to the ${RBYC_BOTTLE} image."
  buh_e

  buh_step_style "Step " " — "

  buh_step1 "Yoke every ${RBYC_VESSEL} to a ${RBYC_RELIQUARY}"
  buh_e
  buh_line "Every ${RBYC_ORDAIN}-path ${RBYC_VESSEL} — ${RBYC_CONJURE}, ${RBYC_ANNEX}, and"
  buh_line "${RBYC_GRAFT} — needs a ${RBYC_RELIQUARY} touchmark in its ${RBYC_RBRV}. ${RBYC_ANNEX}"
  buh_line "uses gcrane from the ${RBYC_RELIQUARY} to copy the upstream image into"
  buh_line "your ${RBYC_DEPOT}, and the about/vouch pipeline that follows runs on"
  buh_line "${RBYC_RELIQUARY} tool images regardless of mode."
  buh_e
  buh_line "If the probe at the end of this step shows the touchmark set, every"
  buh_line "${RBYC_VESSEL} is already ${RBCG_DIRECTOR_YOKE_PAST}: skip to the next step."
  buh_e
  buh_line "If you completed ${RBHO_TRACK_FIRST_BUILD}, your ${RBYC_RELIQUARY} is already"
  buh_line "conclaved. Otherwise conclave it now — once per ${RBYC_DEPOT}, shared"
  buh_line "across every ${RBYC_VESSEL}:"
  buh_e
  buh_tt "   " "${RBZ_CONCLAVE_RELIQUARY}"
  buh_e
  buym_cmd_yawp "r260324193326"; local -r z_ds_example="${z_buym_yelp}"
  buh_line "Conclave prints a stamp (e.g., ${z_ds_example}). Yoke wildcard-fans the"
  buh_line "stamp into every ${RBYC_VESSEL}'s ${RBYC_RBRV} under \${RBRR_VESSEL_DIR}"
  buh_line "in one pass — there is no per-vessel argument:"
  buh_e
  buh_tt "   " "${RBZ_YOKE_RELIQUARY}" "" " <stamp>"
  buh_e
  buh_line "Yoke validates the stamp once against GAR, then rewrites RBRV_RELIQUARY"
  buh_line "in every ${RBYC_VESSEL}'s ${RBYC_RBRV}. Commit the changes."
  buh_e
  buh_line "${RBCG_DIRECTOR_YOKE_BASE_LETTRINE} comes before the ${RBYC_KLUDGE} of the next step: it rewrites the ${RBYC_SENTRY}"
  buh_line "${RBYC_VESSEL}'s ${RBYC_RBRV}, and ${RBYC_CHARGE} refuses a ${RBYC_KLUDGE} pinned before that"
  buh_line "rewrite as stale."
  buh_e
  buh_line "Reminder: yoking links the new ${RBYC_RELIQUARY} into the ${RBYC_VESSEL}"
  buh_line "${RBYC_REGIME}, but existing ${RBYC_VESSEL} images still embed the old tool"
  buh_line "versions until you rebuild them via ${RBYC_ORDAIN}."
  buh_e
  if test "${z_vessel_yoked}" = "1"; then
    buh_line "${RBYC_PROBE_YES}${z_lk_vessel} ${RBYC_RELIQUARY} touchmark set"
  else
    buh_line "${RBYC_PROBE_NO}${z_lk_vessel} ${RBYC_RELIQUARY} touchmark not set — yoke above before ${RBYC_ORDAIN}"
  fi
  buh_e

  buh_step1 "Ready a ${RBYC_SENTRY} for the ${z_lk_pluml} ${RBYC_CRUCIBLE}"
  buh_e
  buh_line "Before you can ${RBYC_CHARGE} ${z_lk_pluml}, the ${RBYC_NAMEPLATE} needs a"
  buh_line "${RBYC_SENTRY} ${RBYC_HALLMARK}. ${RBYC_KLUDGE} the ${RBYC_SENTRY} locally — the same"
  buh_line "pattern you met in ${RBHO_TRACK_FIRST_CRUCIBLE}: the host builds the"
  buh_line "image and writes the resulting ${RBYC_HALLMARK} into the ${z_lk_pluml}"
  buh_line "${RBYC_NAMEPLATE} automatically. ${RBYC_KLUDGE} refuses on a dirty working tree,"
  buh_line "so commit anything pending first:"
  buh_e
  buh_tt "   " "${RBZ_CRUCIBLE_KLUDGE_SENTRY}" "" " ${z_moniker}"
  buh_e
  buh_line "Commit the ${RBYC_RBRN} change — ${RBYC_CHARGE} below refuses a ${RBYC_NAMEPLATE}"
  buh_line "with uncommitted changes."
  buh_e
  buh_line "A ${RBYC_KLUDGE_D} ${RBYC_SENTRY} is fine for learning ${RBYC_ANNEX}. The ${RBCG_VESSEL_MODE_ANNEX_BASE}"
  buh_line "lesson is about the ${RBYC_BOTTLE}, not the ${RBYC_SENTRY}."
  buh_e
  if test "${z_sentry_ready}" = "1"; then
    buh_line "${RBYC_PROBE_YES}${z_lk_pluml} ${RBYC_SENTRY} ${RBYC_HALLMARK} installed"
  else
    buh_line "${RBYC_PROBE_NO}${z_lk_pluml} ${RBYC_SENTRY} ${RBYC_HALLMARK} not set — ${RBYC_KLUDGE} it above"
  fi
  buh_e

  buh_step1 "${RBYC_ANNEX} the PlantUML ${RBYC_BOTTLE}"
  buh_e
  buh_line "${RBYC_ANNEX} mode mirrors an upstream image into your ${RBYC_DEPOT} by"
  buh_line "content hash. The ${RBYC_VESSEL} ${RBYC_RBRV} declares the upstream digest:"
  buh_e
  buh_code "   RBRV_VESSEL_MODE=rbnve_annex"
  buh_code "   RBRV_ANNEX_IMAGE=docker.io/plantuml/plantuml-server@sha256:cd3d67a..."
  buh_e
  buh_line "${RBYC_ORDAIN} reads the mode from the ${RBYC_RBRV} and routes accordingly."
  buh_line "For ${RBYC_ANNEX}, that means: a Cloud Build job runs gcrane (from your"
  buh_line "${RBYC_RELIQUARY}) to copy the digest-pinned image from upstream into"
  buh_line "your ${RBYC_DEPOT} under a ${RBYC_HALLMARK} tag, then the about steps assemble"
  buh_line "${RBYC_SBOM} and metadata. No project Dockerfile, no ${RBYC_POUCH} —"
  buh_line "the image bytes are upstream's, not yours."
  buh_e
  buh_line "Three ${RBYC_ORDAIN} modes, three trust contracts:"
  buh_e
  buh_line "  ${RBYC_CONJURE}  Cloud Build constructs the image from project Dockerfile."
  buh_line "            Trust the build chain (SLSA ${RBYC_PROVENANCE})."
  buh_line "  ${RBYC_ANNEX}    Mirror upstream image by digest. Trust the upstream"
  buh_line "            publisher; the digest pins what you got."
  buh_line "  ${RBYC_GRAFT}    Push a locally-built image. Trust the local machine."
  buh_e
  buh_line "${RBYC_ORDAIN} ${z_lk_vessel} — commit anything pending first; the"
  buh_line "mirror refuses on a dirty working tree:"
  buh_e
  buh_tt "   " "${RBZ_ORDAIN_HALLMARK}" "" " ${z_vessel}"
  buh_e
  buh_line "Wall-clock: ~5-10 minutes — gcrane copy plus about/vouch metadata."
  buh_line "Faster than ${RBYC_CONJURE} because there is no image build, just a"
  buh_line "digest-addressed copy."
  buh_e

  buh_step1 "${RBCG_NAMEPLATE_MITRE_BASE_LETTRINE} the ${RBYC_HALLMARK} into ${z_lk_pluml}"
  buh_e
  buh_line "${RBYC_ORDAIN} writes no ${RBYC_NAMEPLATE}: the ${z_lk_pluml} ${RBYC_BOTTLE} ${RBYC_HALLMARK}"
  buh_line "stays unset until you ${RBCG_NAMEPLATE_MITRE_BASE} it in. Straight after the ${RBYC_ORDAIN},"
  buh_line "before you run anything else from tt/, read the ${RBYC_HALLMARK} from the"
  buh_line "fact file ${RBYC_ORDAIN} wrote:"
  buh_e
  buh_code "   export ${RBYC_HANDBOOK_HALLMARK_NAME}=\$(cat ${BURD_OUTPUT_DIR}/${RBF_FACT_HALLMARK})"
  buh_e
  buh_line "${RBCG_NAMEPLATE_MITRE_BASE_LETTRINE} it into ${z_lk_pluml}'s ${RBYC_BOTTLE} hallmark — ${RBCG_NAMEPLATE_MITRE_NOMINALIZATION} writes the ${RBYC_RBRN} for you:"
  buh_e
  buh_tt "   " "${RBZ_MITRE_HALLMARK}" "" " ${z_moniker} ${RBCG_BOTTLE_BASE} ${RBYC_HANDBOOK_HALLMARK_REF}"
  buh_e
  buh_line "Success is a line opening ${RBCG_NAMEPLATE_MITRE_PAST_LETTRINE} ${z_moniker}: RBRN_BOTTLE_HALLMARK= and"
  buh_line "your ${RBYC_HALLMARK}. Anything else: stop. Both lines are safe to run twice."
  buh_e
  buh_line "Commit the change — ${RBYC_CHARGE} below refuses a ${RBYC_NAMEPLATE} with"
  buh_line "uncommitted changes."
  buh_e

  buh_step1 "Inspect the ${RBYC_VOUCH} verdict"
  buh_e
  buh_line "${RBYC_VOUCH} is mode-aware. For ${RBYC_CONJURED} ${RBYC_HALLMARKS} it verifies"
  buh_line "the SLSA ${RBYC_PROVENANCE} chain. For ${RBYC_ANNEX}, the verdict is honest:"
  buh_line "there is no SLSA chain because the project did not build the image —"
  buh_line "Cloud Build only copied it. The ${RBYC_VOUCH} verdict reads DIGEST_PIN_VERIFIED,"
  buh_line "by the method digest-pin — what's attested is that the image in"
  buh_line "your ${RBYC_DEPOT} matches the upstream digest exactly."
  buh_e
  buh_line "The ${RBYC_ORDAIN} above ran the ${RBYC_VOUCH} at its end, so nothing is left"
  buh_line "to ${RBCG_ARK_VOUCH_BASE}. This door is for a build interrupted before its ${RBYC_VOUCH};"
  buh_line "otherwise it reports 0 hallmarks processed:"
  buh_e
  buh_tt "   " "${RBZ_VOUCH_HALLMARKS}"
  buh_e
  buh_line "${RBYC_TALLY} reads each ${RBYC_HALLMARK}'s health — look for the PlantUML"
  buh_line "${RBYC_HALLMARK} as ${RBCG_ARK_VOUCH_PAST}:"
  buh_e
  buh_tt "   " "${RBZ_TALLY_HALLMARKS}"
  buh_e
  buh_line "${RBYC_PLUMB} shows the verdict itself:"
  buh_e
  buh_tt "   " "${RBZ_PLUMB_COMPACT}" "" " ${RBYC_HANDBOOK_HALLMARK_REF}"
  buh_e
  buh_line "Its ${RBYC_VOUCH} Results read Method digest-pin and Verdict DIGEST_PIN_VERIFIED."
  buh_line "The image is pinned by content hash, but the project did not build"
  buh_line "it — that is what the verdict honestly reports."
  buh_e
  if test "${z_bottle_bound}" = "1"; then
    buh_line "${RBYC_PROBE_YES}${z_lk_pluml} ${RBYC_BOTTLE} ${RBYC_HALLMARK} ${RBCG_VESSEL_MODE_ANNEX_PAST} and recorded"
  else
    buh_line "${RBYC_PROBE_NO}${z_lk_pluml} ${RBYC_BOTTLE} ${RBYC_HALLMARK} not set — ${RBYC_ORDAIN} above"
  fi
  buh_e

  buh_step1 "${RBYC_CHARGE} the ${z_lk_pluml} ${RBYC_CRUCIBLE}"
  buh_e
  buh_line "Now both ${RBYC_HALLMARKS} stand ready — a ${RBYC_KLUDGE_D} ${RBYC_SENTRY} in this"
  buh_line "machine's local image store, and an ${RBYC_ANNEX}-pinned PlantUML ${RBYC_BOTTLE}"
  buh_line "in your ${RBYC_DEPOT}."
  buh_line "${RBYC_CHARGE} the ${RBYC_CRUCIBLE} to assemble them at runtime:"
  buh_e
  buh_tt "   " "${RBZ_CRUCIBLE_CHARGE}" "${z_moniker}"
  buh_e
  buh_line "The ${RBYC_SENTRY} container starts first and installs the network"
  buh_line "policy. The ${RBYC_PENTACLE} starts next and holds the shared network"
  buh_line "namespace. The ${RBYC_BOTTLE} container starts third, behind the ${RBYC_SENTRY}"
  buh_line "— it can only reach what the ${RBYC_SENTRY} permits. PlantUML's"
  buh_line "Docker Hub image cannot phone home from inside the ${RBYC_CRUCIBLE}"
  buh_line "regardless of what the upstream image contains."
  buh_e
  buh_line "PlantUML listens on its container port; the ${RBYC_NAMEPLATE} maps"
  buh_line "workstation port 8001 to it. Open a browser:"
  buh_e
  buh_code "   http://localhost:8001"
  buh_e
  buh_line "Render a diagram. The ${RBYC_BOTTLE} can serve the request because"
  buh_line "it does not need outbound network for that — only the inbound"
  buh_line "request from your workstation. The ${RBYC_SENTRY} blocks egress"
  buh_line "regardless of what the ${RBYC_BOTTLE} image might attempt."
  buh_e
  buh_line "When you are done:"
  buh_e
  buh_tt "   " "${RBZ_CRUCIBLE_QUENCH}" "${z_moniker}"
  buh_e

  buh_step1 "The pattern"
  buh_e
  buh_line "Three ${RBYC_ORDAIN} modes, three trust contracts. ${RBYC_VOUCH} is mode-aware;"
  buh_line "its verdict names where trust for this ${RBYC_HALLMARK} comes from."
  buh_e
  buh_line "   ${RBYC_CONJURE}  project Dockerfile built by Cloud Build; SLSA ${RBYC_PROVENANCE}"
  buh_line "   ${RBYC_ANNEX}    upstream image mirrored by digest; trust the publisher"
  buh_line "   ${RBYC_GRAFT}    locally-built image pushed to GAR; trust this machine"
  buh_e
  buh_line "Read the ${RBYC_VOUCH} verdict with ${RBYC_PLUMB}: a per-platform pass by"
  buh_line "dsse-envelope / DIGEST_PIN_VERIFIED / GRAFTED tells you which contract"
  buh_line "holds. A ${RBYC_NAMEPLATE} can mix build roads freely — runtime"
  buh_line "containment is the ${RBYC_SENTRY}'s job, not the build chain's."
  buh_e

  buh_tt "Return to start: " "${RBZ_ONBOARD_START_HERE}"
  buh_e
}

# eof
