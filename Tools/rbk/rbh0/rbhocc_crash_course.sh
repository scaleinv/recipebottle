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
# Recipe Bottle Handbook Onboarding - Crash Course (configure repo environment)

set -euo pipefail

test -z "${ZRBHOCC_SOURCED:-}" || return 0
ZRBHOCC_SOURCED=1

rbho_crash_course() {
  zrbho_sentinel

  buc_doc_brief "Configure your Repo's Environment — tabtargets, regimes, station setup, logs"
  buc_doc_shown || return 0

  local z_rbrd_moniker=""
  local z_rbrd_populated=0
  if test -f "${RBCC_rbrd_file}"; then
    local z_rbrd_moniker_status=0
    z_rbrd_moniker=$(zrbho_po_extract_capture "${RBCC_rbrd_file}" "RBRD_DEPOT_MONIKER") || z_rbrd_moniker_status=$?
    test "${z_rbrd_moniker_status}" -eq 0 || z_rbrd_moniker=""
    test -z "${z_rbrd_moniker}" || z_rbrd_populated=1
  fi

  local z_station_present=0
  local z_log_dir=""
  if test -n "${BURD_STATION_FILE:-}" && test -f "${BURD_STATION_FILE}"; then
    z_station_present=1
    local z_log_dir_status=0
    z_log_dir=$(zrbho_po_extract_capture "${BURD_STATION_FILE}" "BURS_LOG_DIR") || z_log_dir_status=$?
    test "${z_log_dir_status}" -eq 0 || z_log_dir=""
  fi

  buh_section "Recipe Bottle — Configure your Repo's Environment"
  buh_e
  buh_step_style "Step " " — "

  buh_step1 "What you ran to get here"
  buh_e
  buh_line "The command you just ran is a ${RBYC_TABTARGET} — a launcher script"
  buh_line "in the ${BURC_TABTARGET_DIR}/ directory. Tab completion narrows by prefix: type \`${BURC_TABTARGET_DIR}/rbw-<TAB>\` to see every"
  buh_line "${RBYC_RECIPE_BOTTLE} command."
  buh_e
  buh_line "Each ${RBYC_TABTARGET} finds the root of your clone by itself, so it runs"
  buh_line "from any directory. The plain commands these tracks give, like the"
  buh_line "\`mkdir -p\` in Step 5, and any file path you hand a ${RBYC_TABTARGET}, are"
  buh_line "written from the root of your clone, so they must be run from there."
  buh_line "Run everything from the root, as \`${BURC_TABTARGET_DIR}/...\`, and both hold."
  buh_e

  buh_step1 "View the project config"
  buh_e
  buh_line "A ${RBYC_REGIME} is a configuration file with a schema, a renderer,"
  buh_line "and a validator. Run the renderer for the project config regime:"
  buh_e
  buh_tt   "   " "${BUWZ_RC_RENDER}"
  buh_e
  buh_line "${RBYC_BURC} is checked into git — shared project settings that every"
  buh_line "clone gets. It tells the launcher where to find tools and where"
  buh_line "to look for your personal station file."
  buh_e

  buh_step1 "View your personal station"
  buh_e
  buh_line "${RBYC_BURS} is your per-developer station file: it stands outside your"
  buh_line "clone, where no ignore rule reaches it, and holds things that vary per machine."
  buh_e
  buh_line "On a genuinely fresh clone there is no station file yet. Create one"
  buh_line "with the fresh-station bootstrap:"
  buh_e
  buh_tt   "   " "buw-SI"
  buh_e
  buh_line "This writes a complete ${RBYC_BURS} file with every required field"
  buh_line "and a purpose comment for each. Where a ${BUBG_STATION_BASE} file already stands,"
  buh_line "it overwrites it with the defaults, losing every value set in it."
  buh_line "Then run the renderer:"
  buh_e
  buh_tt   "   " "${BUWZ_RS_RENDER}"
  buh_e
  buh_line "The repo-vs-personal split is deliberate: ${RBYC_BURC} travels with the code; ${RBYC_BURS} stays on your machine."
  buh_e

  buh_step1 "Validate your station"
  buh_e
  buh_line "Every ${RBYC_REGIME} has a validate tabtarget that checks the file against"
  buh_line "its schema. This may fail if your station file is missing fields"
  buh_line "beyond the minimum the launcher required — that is expected."
  buh_line "Run it:"
  buh_e
  buh_tt   "   " "${BUWZ_RS_VALIDATE}"
  buh_e
  buh_line "Read the error if it fails — it names the field that failed. That is"
  buh_line "the mark of an expected failure: it names a field. A failure that"
  buh_line "names no field is a real problem, not setup residue — stop and read it."
  buh_e
  buh_line "A live probe of this machine — [*] holds, [ ] needs action:"
  if test "${z_station_present}" = "1"; then
    buym_cmd_yawp " [*] ";              local -r z_mark="${z_buym_yelp}"
    buym_cmd_yawp "${BURD_STATION_FILE}"; local -r z_path="${z_buym_yelp}"
    buh_line "${z_mark} Station file present at ${z_path}"
  else
    zrbho_po_status 0 "Station file not found"
  fi
  buh_e

  buh_step1 "Validate the repo and depot regimes"
  buh_e
  buh_line "The repository regime (${RBYC_RBRR}) holds installation-wide settings —"
  buh_line "runtime container prefix, vessel directory, Cloud Build timeouts."
  buh_line "The depot regime (${RBYC_RBRD}) holds your team's ${RBYC_DEPOT} identity —"
  buh_line "the GCP project where container images are built and stored, frozen at ${RBYC_LEVY}."
  buh_e
  buh_line "${RBYC_RBRR} names a secrets directory, RBRR_SECRETS_DIR, kept outside"
  buh_line "the clone and never committed, and the bootstrap above does not create"
  buh_line "it. Make it now, with the client_secrets subdirectory the ${RBYC_PAYOR}'s"
  buh_line "OAuth client will be saved into:"
  buh_e
  buh_code "   mkdir -p ${RBRR_SECRETS_DIR}/client_secrets"
  buh_e
  buh_line "A second folder, ${RBCC_account_unhewn_payor}, for the ${RBYC_PAYOR}'s credential, also comes to"
  buh_line "stand in the secrets directory, and you do not make it: once that"
  buh_line "directory stands, ${RBYC_TABTARGETS} you run in Step 7 make it themselves."
  buh_e
  buh_line "Run the validators:"
  buh_e
  buh_tt   "   " "${RBZ_VALIDATE_REPO}"
  buh_tt   "   " "${RBZ_VALIDATE_DEPOT}"
  buh_e
  buh_line "On a bare fork, ${RBYC_RBRD} fields are blank and validation will fail —"
  buh_line "the ${RBYC_PAYOR} must establish a ${RBYC_MANOR} and ${RBYC_LEVY} a ${RBYC_DEPOT} to populate them."
  buh_line "On a team repo, they are already populated and validation passes."
  buh_line "Either way, read the output — it tells you exactly what state you're in."
  buh_e
  buh_line "A blank ${RBYC_RBRD} does not block local ${RBYC_CRUCIBLE} work — the next track"
  buh_line "on the start menu kludges and charges the ${RBYC_CCYOLO} ${RBYC_NAMEPLATE} entirely"
  buh_line "on Docker, no cloud identity required. ${RBYC_RBRD} only gates ${RBYC_DEPOT}-backed"
  buh_line "builds (Cloud Build, GAR-hosted images) — the ${RBYC_PAYOR} track further down."
  buh_e
  if test "${z_rbrd_populated}" = "1"; then
    zrbho_po_status 1 "${RBYC_RBRD} populated — depot moniker: ${z_rbrd_moniker}"
  else
    zrbho_po_status 0 "${RBYC_RBRD} not populated — depot identity fields are blank"
  fi
  buh_e

  buh_step1 "Check your logs"
  buh_e
  buh_line "When you ran the validators in Step 5, each printed file paths at the"
  buh_line "top of its output. Read-only or state-changing, most commands write"
  buh_line "three ${RBYC_LOG} files to ${RBYC_BURS}_LOG_DIR:"
  buh_e
  if test -n "${z_log_dir}"; then
    buym_cmd_yawp "${z_log_dir}/${BURC_LOG_LAST}.${BURC_LOG_EXT}"; local -r z_log_path="${z_buym_yelp}"
    buh_line "   stable    ${z_log_path}  (always the same path, great for Claude)"
  else
    buh_line "   stable    always the same path — tooling reads this one"
  fi
  buh_line "   per-cmd   same-<cmd>.${BURC_LOG_EXT} — same filename across runs, diff between executions"
  buh_line "   history   hist-<cmd>-<date>-<time>-<pid>-<n>.${BURC_LOG_EXT} — permanent record, never overwritten"
  buh_e
  buh_line "Here <cmd> is the first and third dot-separated parts of the ${RBYC_TABTARGET}'s"
  buh_line "file name, joined by a hyphen. In a name with two dots the third part is sh,"
  buh_line "so for the repo validator of Step 5, <cmd> is ${RBZ_VALIDATE_REPO}-sh."
  buh_line "<date> and <time> say when it ran, <pid> is its process id, and <n> is a"
  buh_line "number below 1000."
  buh_e
  buh_line "Some commands also write a ${RBYC_TRANSCRIPT} — a single file"
  buh_line "capturing key decision points and state transitions. When a"
  buh_line "command fails, the transcript is the first thing to read."
  buh_e
  buh_line "A few commands are marked to keep no ${RBYC_LOGS} and print no paths, each"
  buh_line "marked for its own reason. The ${RBYC_BURC} and ${RBYC_BURS} ${RBYC_REGIME} commands can run"
  buh_line "before a ${BUBG_STATION_BASE} file stands, and so can the onboarding"
  buh_line "${RBYC_TABTARGETS}, this one among them, whose teaching output is ephemeral."
  buh_line "The payor install takes a secret, the SSH door needs its terminal, and"
  buh_line "the ${RBYC_NAMEPLATE} listing was held not worth a ${RBYC_LOG}. Every other command"
  buh_line "keeps ${RBYC_LOGS}, a command that reads a secret included, and so do the ${RBYC_PAYOR} guides."
  buh_line "The ${RBYC_BURC} and ${RBYC_BURS} commands you ran in Steps 2 to 4 wrote none,"
  buh_line "the ${BUBG_STATION_BASE} bootstrap of Step 3 dispatching nothing to log,"
  buh_line "so the validators of Step 5 were the first to print them."
  buh_e

  buh_step1 "The pattern"
  buh_e
  buh_line "Every ${RBYC_REGIME} has a render and a validate tabtarget."
  buh_line "The letter after \`r\` is all that changes:"
  buh_e
  buym_tt_yawp "${BUWZ_RC_RENDER}";       local -r z_rc_r="${z_buym_yelp}"
  buym_tt_yawp "${BUWZ_RC_VALIDATE}";      local -r z_rc_v="${z_buym_yelp}"
  buym_tt_yawp "${BUWZ_RS_RENDER}";        local -r z_rs_r="${z_buym_yelp}"
  buym_tt_yawp "${BUWZ_RS_VALIDATE}";      local -r z_rs_v="${z_buym_yelp}"
  buym_tt_yawp "${RBZ_RENDER_REPO}";       local -r z_rr_r="${z_buym_yelp}"
  buym_tt_yawp "${RBZ_VALIDATE_REPO}";     local -r z_rr_v="${z_buym_yelp}"
  buym_tt_yawp "${RBZ_RENDER_DEPOT}";      local -r z_rd_r="${z_buym_yelp}"
  buym_tt_yawp "${RBZ_VALIDATE_DEPOT}";    local -r z_rd_v="${z_buym_yelp}"
  buym_tt_yawp "${RBZ_RENDER_PAYOR}";      local -r z_rp_r="${z_buym_yelp}"
  buym_tt_yawp "${RBZ_VALIDATE_PAYOR}";    local -r z_rp_v="${z_buym_yelp}"
  buym_tt_yawp "${RBZ_RENDER_OAUTH}";      local -r z_ro_r="${z_buym_yelp}"
  buym_tt_yawp "${RBZ_VALIDATE_OAUTH}";    local -r z_ro_v="${z_buym_yelp}"
  buym_tt_yawp "${RBZ_RENDER_VESSEL}";     local -r z_rv_r="${z_buym_yelp}"
  buym_tt_yawp "${RBZ_VALIDATE_VESSEL}";   local -r z_rv_v="${z_buym_yelp}"
  buym_tt_yawp "${RBZ_RENDER_NAMEPLATE}";  local -r z_rn_r="${z_buym_yelp}"
  buym_tt_yawp "${RBZ_VALIDATE_NAMEPLATE}";local -r z_rn_v="${z_buym_yelp}"
  buh_line "   c  ${RBYC_BURC}  ${z_rc_r}   ${z_rc_v}"
  buh_line "   s  ${RBYC_BURS}  ${z_rs_r}  ${z_rs_v}"
  buh_line "   r  ${RBYC_RBRR}  ${z_rr_r}     ${z_rr_v}"
  buh_line "   d  ${RBYC_RBRD}  ${z_rd_r}    ${z_rd_v}"
  buh_line "   p  ${RBYC_RBRP}  ${z_rp_r}    ${z_rp_v}"
  buh_line "   o  ${RBYC_RBRO}  ${z_ro_r}    ${z_ro_v}"
  buh_e
  buh_line "On a clone no ${RBYC_PAYOR} has set up, the d, p and o"
  buh_line "${RBYC_TABTARGETS} refuse, each naming the first blank field it meets:"
  buh_line "the ${RBYC_PAYOR} track fills them. The o ${RBYC_TABTARGETS} read"
  buh_line "${RBYC_RBRD} before their own file, so they name a depot field first."
  buh_e
  buh_line "These take a target name after the command, a vessel or a nameplate:"
  buh_e
  buh_line "   v  ${RBYC_RBRV}  ${z_rv_r}     ${z_rv_v}"
  buh_line "   n  ${RBYC_RBRN}  ${z_rn_r}  ${z_rn_v}"
  buh_e
  buh_line "List the names they take:"
  buh_e
  buh_tt   "   " "${RBZ_LIST_VESSELS}"
  buh_tt   "   " "${RBZ_LIST_NAMEPLATES}"
  buh_e
  buh_line "Then hand one to the ${RBYC_TABTARGET}, as here for the vessel and"
  buh_line "${RBYC_NAMEPLATE} of ${RBYC_CCYOLO}, the ${RBYC_CRUCIBLE} the next track uses:"
  buh_e
  buh_tt   "   " "${RBZ_VALIDATE_VESSEL}" "" " rbev_bottle_ccyolo"
  buh_tt   "   " "${RBZ_VALIDATE_NAMEPLATE}" "" " ccyolo"
  buh_e
  buh_line "Learn the letter — you can find any regime's tools from it."
  buh_line "One wrinkle: ${RBYC_BURC}/${RBYC_BURS} tools carry the buw- prefix, the Recipe"
  buh_line "Bottle regimes rbw- — the letter rule holds within each family."
  buh_e

  buh_step1 "Next steps"
  buh_e
  if test "${z_rbrd_populated}" = "1"; then
    buh_line "Your repo environment is configured. The tools work, errors explain"
    buh_line "themselves, and ${RBYC_LOGS} land where you told them to."
  else
    buh_line "Your local tooling is configured — the tools work, errors explain"
    buh_line "themselves, and ${RBYC_LOGS} land where you told them to. The depot"
    buh_line "probe above found ${RBYC_RBRD} blank, so team-facing builds stay out"
    buh_line "of reach until the ${RBYC_PAYOR} establishes a ${RBYC_MANOR} and a ${RBYC_DEPOT} —"
    buh_line "that is the ${RBYC_PAYOR} track on the start menu."
  fi
  buh_e
  buh_line "Return to the start menu for what to do next:"
  buh_tt   "   " "${RBZ_ONBOARD_START_HERE}"
  buh_e
}

# eof
