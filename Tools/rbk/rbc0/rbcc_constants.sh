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
# Recipe Bottle Common Constants - File paths and naming conventions

set -euo pipefail

# Multiple inclusion detection
test -z "${ZRBCC_SOURCED:-}" || buc_die_now "Module rbcc multiply sourced - check sourcing hierarchy"
ZRBCC_SOURCED=1

# Kit directory — source-time self-location. rbcc stands in the kit's rbc0
# folder, so the kit dir is its directory's parent. No launcher environment dependency;
# available the instant this file is sourced (canon: rbt0/rbte_cli.sh).
readonly RBCC_kit_dir="${BASH_SOURCE[0]%/*/*}"

# Generated zipper-derived artifacts — the theurge build materializes both
# (write-on-change), rbq's gates verify them. Absolute, composed from the
# readonly kit dir (source-time, no kindle dependency).
readonly RBCC_rbtdgc_consts_file="${RBCC_kit_dir}/rbt0/src/rbtgec_consts.rs"
readonly RBCC_tabtarget_context_file="${RBCC_kit_dir}/rbai0/rbaie_tabtarget.md"

# ── Moorings inventory constants ──────────────────────────────────────────
# Moorings-relative path values. Source-time literals, no kindle dependency.
readonly RBCC_moorings_dir="rbmm_moorings"
readonly RBCC_launchers_subdir="buml_launchers"
readonly RBCC_vessels_subdir="rbmv_vessels"
readonly RBCC_foedera_subdir="rbmf_foedera"
# Nameplate inscription sprue — the family head every nameplate directory
# stands under, carried with its separator so a call site composes
# "${RBCC_moorings_dir}/${RBCC_nameplate_sprue}${moniker}/". The foedera need no
# such constant because RBRR_ACTIVE_FOEDUS names the whole sprued inscription,
# but a nameplate's moniker is also its compose project, its container names and
# its tabtarget imprint, so the moniker stays bare and the directory wears the
# sprue. Every dirname-to-moniker derivation therefore strips this prefix, and
# every moniker-to-path composition adds it.
readonly RBCC_nameplate_sprue="rben_"
# Foedera library root — the moorings subdirectory holding one rbef_ subdirectory
# per standing foedus. The single home for "where the foedera live": the
# library DIRECTORY is a distinct fact from any one foedus's rbrf.env, and the
# enumeration sites (canvass, the foedus-identity validator) need it as such.
# rbcc_rbrf_file_flint_capture below composes the per-foedus file off this same root, so
# the moorings/foedera join lives here once and nowhere else.
readonly RBCC_foedera_dir="${RBCC_moorings_dir}/${RBCC_foedera_subdir}"
readonly RBCC_rbrr_file="${RBCC_moorings_dir}/rbrr.env"
readonly RBCC_rbrp_file="${RBCC_moorings_dir}/rbrp.env"
readonly RBCC_rbrm_file="${RBCC_moorings_dir}/rbrm.env"
# Workforce regime file — the manor's ONE workforce pool identity.
# Manor-level (axrd_singleton, one per manor), so it sits flat at the moorings
# root, a sibling of the rbmf_foedera library rather than a member of it — where
# the per-foedus rbrf.env files live. Holds the pool coordinates (org, pool id,
# session), which no per-foedus federation regime carries.
readonly RBCC_rbrw_file="${RBCC_moorings_dir}/rbrw.env"
# Federation regime file — resolved from the ACTIVE foedus's selector, NOT a
# source-time constant. The foedera library (RBCC_foedera_subdir) holds one
# rbef_ subdirectory per standing foedus; RBRR_ACTIVE_FOEDUS names the
# active one. That selector is only populated once rbrr.env is sourced during
# furnish — AFTER this module — so the path cannot be constant-folded here.
# rbcc_rbrf_file_flint_capture (below) composes it post-rbrr; every consumer sources
# rbrf.env only after sourcing rbrr.env, so the selector is live at the call
# site. No-repo-regime contexts never call the resolver, so nothing breaks
# where RBRR_ACTIVE_FOEDUS is unset.
readonly RBCC_rbrd_basename="rbrd.env"
readonly RBCC_rbrd_file="${RBCC_moorings_dir}/${RBCC_rbrd_basename}"

# Literal constants (pure string literals, no variable expansion — available at source time)
readonly RBCC_rbrn_file="rbrn.env"
readonly RBCC_rbro_file="rbro.env"
# Vessel regime file — a bare basename, not a moorings-rooted path: the regime is
# manifold (one per vessel), so each call site composes the vessel directory from
# RBRR_VESSEL_DIR. Placement and contract are homed at the rbrv_regime quoin.
# Sibling to the basename-style RBCC_rbrn_file / RBCC_rbro_file above.
readonly RBCC_rbrv_file="rbrv.env"

# Account composition labels — bare fragments that compose GCP SA account-ids/
# emails AND local secret-directory names. These stay bare: a derived
# resource-name string in cloud/filesystem space, structurally like the SA
# email and the -tether/-airgap pool suffixes the heat keeps bare. The unhewn
# infix records that bareness IN THE NAME — an unhewn stone is used undressed:
# do not sprue (an underscore is forbidden in an SA-id, RFC1035) and do not
# consolidate these into the sprued mantle class. rbcc_emit_consts strips the
# unhewn_ segment on emit, so the projected RBTGEC_ACCOUNT_* names are unchanged.
readonly RBCC_account_unhewn_governor="governor"
readonly RBCC_account_unhewn_retriever="retriever"
readonly RBCC_account_unhewn_director="director"
readonly RBCC_account_unhewn_payor="payor"
readonly RBCC_account_unhewn_mason="mason"

# Mantle service-account names — the three impersonatable federation identities
# (governor / director / retriever) established at depot levy. Hardcoded literals
# for grep. The rbma- prefix is hyphenated because a GCP service-account id admits
# only lowercase letters, digits, and hyphens (RFC1035) — the underscore sprue form
# cannot appear in this field; grep rbma still finds all three.
readonly RBCC_account_mantle_governor="rbma-governor"
readonly RBCC_account_mantle_director="rbma-director"
readonly RBCC_account_mantle_retriever="rbma-retriever"

# Mantle identity tokens — THE canonical name for "which mantle to don", carried
# by every credential-mint surface (rbau_token_capture / rbau_don_capture, the
# rbw-am folio, and the theurge patrol) as one form, never a bare-vs-sprued
# two-form. The VALUE carries the pallium value-sprue rbpa_ so an identity token
# is self-typing under grep and can never be mistaken for an SA-id fragment: the
# underscore the sprue mandates is forbidden in a GCP SA id (RFC1035), so the
# token resolves to the mantle SA only through the rbau_don_capture case and the
# raw sprued form never reaches a resource name. Distinct from the bare
# RBCC_account_mantle_* SA-name fragments above (which compose rbma-<role>@… SA
# emails), and from the bare role word the polity and terrier names keep.
readonly RBCC_mantle_governor="rbpa_governor"
readonly RBCC_mantle_director="rbpa_director"
readonly RBCC_mantle_retriever="rbpa_retriever"
readonly RBCC_onboarding_nameplate="tadmor"

# Operation-verb tinder — the canonical bash home for RBK operation verbs.
# Members are bare verb tokens; the group carries one author here so it is
# projectable under the single-canonical-author rule. Two surfaces:
#
#   SA-management (defrock/enrobe/roster) — composed into the fact-extension
#   constants below; consumed by the governor/director account surface.
readonly RBCC_verb_defrock="defrock"
readonly RBCC_verb_enrobe="enrobe"
readonly RBCC_verb_roster="roster"
#
#   Image/build lifecycle (anoint/inscribe/kludge/`mitre`/ordain/yoke) — name the
#   registry and build operations, homed here so the group has a single owner
#   rather than being spelled across rbfd*/rbfl*/rbfk_/rbob_/rbrn_.
readonly RBCC_verb_anoint="anoint"
readonly RBCC_verb_inscribe="inscribe"
readonly RBCC_verb_kludge="kludge"
readonly RBCC_verb_mitre="mitre"
readonly RBCC_verb_ordain="ordain"
readonly RBCC_verb_yoke="yoke"

# Governed-noun tinder — the canonical bash home for RBK governed nouns that
# printed strings must spell. Members are bare noun tokens carrying one author
# here, the noun counterpart of the operation-verb group above: a message cites
# this declaration rather than spelling the word a second time, so a rename
# moves one line instead of every string that prints it. Sentence-initial
# positions cite the capitalized twin, RBCC_noun_sederunt_lettrine.
readonly RBCC_noun_sederunt="sederunt"
readonly RBCC_noun_sederunt_lettrine="Sederunt"

# Creed tinder — RB convictions supplied as the rationale (creed) parameter to
# the kit-agnostic BUG clean-tree gate bug_require_clean_tree_creed, keeping the
# opinion RB-side and out of BUK. Each creed continues the gate's canonical
# grievance ("… uncommitted changes — <creed>"), so it reads as the site's
# reason for demanding a clean tree plus a commit-first directive. One creed per
# rationale family (sites sharing a rationale share a creed). Consumed only by
# bash gate sites (no theurge assertion), so none is projected to the Rust band —
# the band itself (BUBG_CLEAN_DENTIL) is the theurge stream's assertion target.
#   clean_build   — image builds that stamp HEAD into the image (conjure, mirror, kludge)
#   clean_capture — Lode captures whose provenance envelope must be committed code (ensconce, conclave, immure, underpin)
#   clean_inscribe — the tripwire ships committed depot-regime bytes as the drift reference (inscribe)
#   clean_affiance — the seated provider must answer to a committed name (affiance)
readonly RBCC_creed_clean_build="a container image built from an uncommitted tree cannot be traced to a commit; commit before building"
readonly RBCC_creed_clean_capture="a Lode's provenance envelope must be the product of committed code; commit before capturing"
readonly RBCC_creed_clean_inscribe="the tripwire ships the tracked depot-regime bytes as the depot's permanent drift reference, so the inscribed state must be committed; commit before inscribing"
readonly RBCC_creed_clean_affiance="the seated provider must answer to a committed name — its id, redirect-URI and STS audience are read from committed federation config; commit before affiancing"

# Fact-file extension tinder — multi-fact registry for buf_write_fact_multi.
# Producers emit "<basename>.<extension>" via filesystem-as-data-bus pattern;
# consumers walk fact files in BURD_OUTPUT_DIR / BURD_TEMP_DIR keyed on extension.
# Roster extensions composed from earlier tinder.
readonly RBCC_fact_ext_depot="depot"
readonly RBCC_fact_ext_depot_project="depot-project"
readonly RBCC_fact_ext_roster_retriever="${RBCC_verb_roster}-${RBCC_account_unhewn_retriever}"
readonly RBCC_fact_ext_roster_director="${RBCC_verb_roster}-${RBCC_account_unhewn_director}"
readonly RBCC_fact_ext_audit_hallmark="audit-hallmark"
# Foedus descry health verdict — descry writes <foedus>.foedus-health carrying
# one of healthy / provider-absent / coordinate-drift (provider-grain
# verdicts) for the reuse-or-establish fixture to branch on (reuse iff healthy).
readonly RBCC_fact_ext_foedus_health="foedus-health"
# Foedus canvass census — canvass writes one <foedus>.foedus per provider under
# the manor pool (stem: the matched rbef_ library name, or the bare provider id
# when the Manor holds a provider the library does not know), carrying
# provider=/state=/selected= lines; selected marks the RBRR_ACTIVE_FOEDUS foedus.
readonly RBCC_fact_ext_foedus="foedus"
# Sederunt espy verdict — the read-only probe (rbau_espy_sederunt) writes
# <foedus>.sederunt carrying verdict= (live / lapsed / absent) and, when the
# cache holds an expiry, runway= (whole seconds remaining) — for the theurge
# gate arc to branch on before the may-prompt baseline avow.
readonly RBCC_fact_ext_sederunt="sederunt"

# Tweak-name tinder — RB-owned BURE_TWEAK_NAME values (buo sprue). The credless guard is the reveille-tier slot reservation: theurge
# sets it on every tabtarget a reveille-tier fixture spawns, and the Payor OAuth
# token mint (rbgp_authenticate_capture) refuses under it before any credential
# touch, its callers' guard (rbgp_authenticate_die) rejecting with
# RBCG_CREDLESS_DENTIL — a passing reveille run can never use credentials.
readonly RBCC_tweak_credless_guard="buorb_credless_guard"

# HTTP fault-injection seam — the regime-poison analogue for HTTP. Under this
# tweak name, BURE_TWEAK_VALUE is "INFIX=CODE": rbuh's one membrane
# (zrbuh_fault_apply in rbuh_json) overwrites the captured HTTP code for the
# named request infix, so a negative case can drive a caller's error path and
# assert its band code (the terrier gates RBCG_ENGROSS_DENTIL/expunge/peruse are
# the founding consumers).
readonly RBCC_tweak_http_fault="buorb_http_fault"

# Mid-flight re-don cadence override. Under this tweak name, BURE_TWEAK_VALUE
# is a positive poll count replacing ZRBFC0_BUILD_POLL_REDON_CADENCE at the
# build-completion poll's one membrane (zrbfcb_wait_build_completion), so a
# short real build exercises the re-don tick without an hour on the clock.
readonly RBCC_tweak_redon_cadence="buorb_redon_cadence"

# Probe-branch tinder — the one name of the throwaway branch the release
# ceremony cuts to feign a station on. The feign door refuses every other
# branch, and the ceremony that cuts the branch reads this same declaration
# from the clone it cuts in. Not projected to Rust: no theurge reads it.
readonly RBCC_probe_branch="probe"

# Voorloper tinder — the one tincture the prepare door writes into a fresh
# clone's station file, the same in every clone it prepares and distinct from
# any station a maintainer keeps beside it. Projected to Rust: the theurge's
# voorloper fixture asserts the station file wears it.
readonly RBCC_voorloper_tincture="vw"

# Container-role tinder — the canonical bash home for the crucible's container
# roles. Bare role tokens; the crucible is sentry + pentacle + bottle and every
# container name / compose service derives from these. Distinct from the
# RBCC_account_unhewn_* composition labels above (bare fragments for SA names +
# secret dirs). None of these words are reused across families, keeping each token
# monosemous.
readonly RBCC_container_bottle="bottle"
readonly RBCC_container_pentacle="pentacle"
readonly RBCC_container_sentry="sentry"

# Provenance label key — stamped onto every crucible container at charge (the
# compose file carries the same key as a YAML literal; the two must agree).
# The value is the charging working tree's root path, derived at kindle and
# never declared. Read by the charge/quench provenance gates in rbob.
readonly RBCC_label_provenance="rbob.provenance"

######################################################################
# Federation regime resolver (rbcc_rbrf_file_flint_capture)

# rbcc_rbrf_file_flint_capture foedus — echo the path to that foedus's rbrf.env
# in the moorings foedera library. A runtime caller passes the
# RBRR_ACTIVE_FOEDUS selector, live once rbrr.env is sourced; a caller that
# names its foedus passes the name (the Entra guide names the interactive
# rbef_entrada it teaches). Returns nonzero without emitting when the name is
# empty, for the caller's guard to surface.
rbcc_rbrf_file_flint_capture() {
  local -r z_foedus="${1:-}"
  test -n "${z_foedus}" || return 1
  printf '%s\n' "${RBCC_foedera_dir}/${z_foedus}/rbrf.env"
}

# rbcc_source_active_rbrf_flint foedus — resolve the active foedus's rbrf.env
# and source it, dying loud on an empty selector or an unreadable file. The
# single home for sourcing the active federation regime: a furnish calls it
# after sourcing rbrr.env, passing RBRR_ACTIVE_FOEDUS. Sourcing here lands the RBRF_* fields in the
# caller's global scope exactly as an inline source would (bare assignments in
# the sourced file, sourced within a function, remain global).
rbcc_source_active_rbrf_flint() {
  local -r z_foedus="${1:-}"

  buc_doc_brief "Source the active foedus's federation regime file"
  buc_doc_param "foedus" "The active foedus, as RBRR_ACTIVE_FOEDUS names it"
  buc_doc_shown || return 0

  local z_rbrf
  z_rbrf=$(rbcc_rbrf_file_flint_capture "${z_foedus}") || buc_die_now "No active foedus resolved — RBRR_ACTIVE_FOEDUS unset or blank"
  source "${z_rbrf}" || buc_die_now "Failed to source the active foedus RBRF: ${z_rbrf}"
}

######################################################################
# Rust const projection (rbcc single-homed set → RBTGEC_)

# rbcc_emit_consts() - Emit the RBCC-owned co-maintained constants as Rust
# string consts to stdout, one `pub const` line per name/value pair via the
# shared buz_emit_const_str primitive (BUK must be kindled). The single-homed set:
# moorings/vessels dirs, account labels, mantle identity tokens, .env filenames,
# operation verbs, and container roles. Each Rust const is
# RBTGEC_ + the RBCC stem (RBCC_ prefix stripped) uppercased; the value is
# carried verbatim. Bash stays mixed-case (RBCC_moorings_dir); the generated
# Rust is SCREAMING (RBTGEC_MOORINGS_DIR) per Rust convention. Two mechanical
# name transforms — no per-entry mapping, no drift: the RBCC_ prefix strip +
# uppercase (universal), and a strip of the unhewn_ bare-marker infix so the
# RBCC_account_unhewn_* family projects to RBTGEC_ACCOUNT_* (the marker records
# "stay bare" in the bash name without leaking into the Rust mirror). rbtd's
# lib.rs paths, the manifest account-label mirror, and the
# rbtdrk/rbtdrp .env consts all source these instead of hand-copying.
# A second section projects BUBC string tinder (the regime-poison tweak name)
# through the same transform via the string primitive. The exit codes theurge
# asserts are not projected here: it cites the gate codes from its own
# breviary.
rbcc_emit_consts() {
  zrbcc_sentinel

  buc_doc_brief "Emit the RBCC co-maintained constants and the BUBC regime-poison name as Rust consts on stdout"
  buc_doc_shown || return 0

  printf '%s\n' "// RBCC constants (rbcc_constants.sh single-homed set)" \
    || buc_die_now "rbcc_emit_consts: failed to write the RBCC section header"

  local z_name=""
  for z_name in \
    RBCC_moorings_dir    \
    RBCC_vessels_subdir  \
    RBCC_account_unhewn_governor   \
    RBCC_account_unhewn_retriever  \
    RBCC_account_unhewn_director   \
    RBCC_account_unhewn_payor      \
    RBCC_account_unhewn_mason      \
    RBCC_mantle_governor    \
    RBCC_mantle_director    \
    RBCC_mantle_retriever   \
    RBCC_rbrr_file       \
    RBCC_rbrp_file       \
    RBCC_rbrm_file       \
    RBCC_rbrd_basename   \
    RBCC_rbrd_file       \
    RBCC_rbrn_file       \
    RBCC_rbro_file       \
    RBCC_rbrv_file       \
    RBCC_foedera_subdir  \
    RBCC_nameplate_sprue \
    RBCC_fact_ext_foedus_health \
    RBCC_fact_ext_foedus \
    RBCC_fact_ext_sederunt \
    RBCC_verb_defrock     \
    RBCC_verb_enrobe     \
    RBCC_verb_roster     \
    RBCC_verb_anoint     \
    RBCC_verb_mitre      \
    RBCC_verb_inscribe   \
    RBCC_verb_kludge     \
    RBCC_verb_ordain     \
    RBCC_verb_yoke       \
    RBCC_noun_sederunt   \
    RBCC_container_bottle    \
    RBCC_container_pentacle  \
    RBCC_container_sentry    \
    RBCC_tweak_credless_guard \
    RBCC_tweak_http_fault \
    RBCC_tweak_redon_cadence \
    RBCC_voorloper_tincture \
  ; do
    zrbcc_emit_const str RBCC_ "${z_name}"
  done

  printf '%s\n' "" \
    || buc_die_now "rbcc_emit_consts: failed to write the section break"
  printf '%s\n' "// BUBC regime-poison tweak (bubc_constants.sh) — string" \
    || buc_die_now "rbcc_emit_consts: failed to write the BUBC tweak header"
  zrbcc_emit_const str BUBC_ BUBC_tweak_regime_poison
}

######################################################################
# Internal Functions (zrbcc_*)

zrbcc_kindle() {
  test -z "${ZRBCC_KINDLED:-}" || buc_die_now "Module rbcc already kindled"

  # Curl timeout bounds — all actionable curl sites use these
  readonly RBCC_CURL_CONNECT_TIMEOUT_SEC=10
  readonly RBCC_CURL_MAX_TIME_SEC=60

  # Yawp group return slot (zrbcc_upper_yawp)
  z_rbcc_upper=""

  readonly ZRBCC_KINDLED=1
}

zrbcc_sentinel() {
  test "${ZRBCC_KINDLED:-}" = "1" || buc_die_now "Module rbcc not kindled - call zrbcc_kindle first"
}

# zrbcc_emit_const kind prefix name — one RBTGEC_ const line for one
# co-maintained name: the prefix and the unhewn_ bare-marker infix stripped, the
# stem uppercased, the named variable's value carried verbatim through the str or
# i32 primitive.
zrbcc_emit_const() {
  zrbcc_sentinel

  local -r z_kind="${1:-}"
  local -r z_prefix="${2:-}"
  local -r z_name="${3:-}"
  test -n "${z_prefix}" || buc_die_now "rbcc_emit_consts: a name prefix is required"

  local -r z_name_lead="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz_"
  [[ "${z_name}" =~ ^[${z_name_lead}][${z_name_lead}0123456789]*$ ]] \
    || buc_die_now "rbcc_emit_consts: invalid variable name: ${z_name}"

  local z_stem="${z_name#"${z_prefix}"}"
  z_stem="${z_stem/unhewn_/}"
  zrbcc_upper_yawp "${z_stem}"; local -r z_upper="${z_rbcc_upper}"
  case "${z_kind}" in
    str) buz_emit_const_str "RBTGEC_${z_upper}" "${!z_name}" \
           || buc_die_now "rbcc_emit_consts: emit failed for ${z_name}" ;;
    i32) buz_emit_const_i32 "RBTGEC_${z_upper}" "${!z_name}" \
           || buc_die_now "rbcc_emit_consts: emit failed for ${z_name}" ;;
    *)   buc_die_now "rbcc_emit_consts: unknown const kind '${z_kind}' for ${z_name}" ;;
  esac
}

# zrbcc_upper_yawp text — the text with a–z mapped to A–Z, by position against
# the two alphabets (bash 3.2 has no case mapping and the external mappers are evicted)
# → local -r z_upper="${z_rbcc_upper}"
zrbcc_upper_yawp() {
  zrbcc_sentinel
  local -r z_in="${1:-}"
  local -r z_from="abcdefghijklmnopqrstuvwxyz"
  local -r z_onto="ABCDEFGHIJKLMNOPQRSTUVWXYZ"
  local z_out=""
  local z_c=""
  local z_head=""
  local z_i=0
  while test "${z_i}" -lt "${#z_in}"; do
    z_c="${z_in:${z_i}:1}"
    z_head="${z_from%%"${z_c}"*}"
    test "${#z_head}" -eq "${#z_from}" || z_c="${z_onto:${#z_head}:1}"
    z_out="${z_out}${z_c}"
    z_i=$((z_i + 1))
  done
  z_rbcc_upper="${z_out}"
}

# eof
