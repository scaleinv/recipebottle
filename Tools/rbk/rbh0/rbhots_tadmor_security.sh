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
# Recipe Bottle Handbook Onboarding - Tadmor Security Evaluation

set -euo pipefail

test -z "${ZRBHOTS_SOURCED:-}" || return 0
ZRBHOTS_SOURCED=1

# Evaluator-intimate top/tail; mechanical middle delegates to
# rbhoct_crucible_trunk + rbhocq_crucible_quench.
#
# No cloud-build or global-suite references — this handbook teaches
# the local adversarial loop against kludged hallmarks. Airgap/moriah
# coverage belongs in Building for Crucibles, not here.

rbho_tadmor_security() {
  zrbho_sentinel

  buc_doc_brief "Verify Crucible containment under attack — charge tadmor and run the adversarial suite"
  buc_doc_shown || return 0

  local -r z_moniker="tadmor"
  local -r z_sentry_vessel="rbev_sentry_deb_tether"
  local -r z_bottle_vessel="rbev_bottle_ifrit_tether"
  local -r z_nameplate_file="${RBCC_moorings_dir}/${RBCC_nameplate_sprue}${z_moniker}/${RBCC_rbrn_file}"

  local z_has_docker=0
  if command -v docker >/dev/null; then
    z_has_docker=1
  fi

  buh_section "Verify ${RBYC_CRUCIBLE} Containment Under Attack"
  buh_e
  buh_line "You are evaluating whether ${RBYC_RECIPE_BOTTLE}'s sandbox holds up"
  buh_line "when something inside actively tries to escape. This track walks"
  buh_line "you through building a ${RBYC_CRUCIBLE} locally and running an"
  buh_line "adversarial suite — cases authored against the containment"
  buh_line "primitives — to verify each attack fails as designed."
  buh_e
  buh_line "This track uses the ${z_moniker} ${RBYC_NAMEPLATE}: the same ${RBYC_SENTRY}"
  buh_line "as the explorer track, paired with a ${RBYC_BOTTLE} that carries"
  buh_line "the ${RBYC_IFRIT} attack binary. The ${RBYC_BOTTLE} is a hostile workload"
  buh_line "that attempts escape, not a friendly one."
  buh_e
  buh_line "What you will see: each attack is both an attempt AND the observed"
  buh_line "response. A pass means the attack ran and was contained; what"
  buh_line "${RBYC_IFRIT} tried and what came back is kept for each case, for"
  buh_line "you to read."
  buh_e

  buh_line "Configure this handbook session:"
  buh_e
  buh_code "   export ${RBYC_HANDBOOK_NAMEPLATE_NAME}=${z_moniker}"
  buh_e
  buh_line "The kludge and commit commands below reference this ${RBYC_NAMEPLATE}"
  buh_line "by name. Export once and paste freely."
  buh_e

  if test "${z_has_docker}" = "0"; then
    buh_error "Docker is not available on this machine."
    buh_line  "Install Docker Desktop (or dockerd in WSL) and re-run this handbook."
    buh_e
    buh_tt  "Return to start: " "${RBZ_ONBOARD_START_HERE}"
    buh_e
    return 0
  fi

  rbhoct_crucible_trunk "${z_moniker}" "${z_sentry_vessel}" "${z_bottle_vessel}" "${z_nameplate_file}"

  buh_step1 "Tour the containment architecture"
  buh_e
  buh_line "The ${RBYC_CRUCIBLE} is three containers with distinct roles, structured"
  buh_line "for defense-in-depth. An attack that bypasses one layer still has"
  buh_line "to defeat the next."
  buh_e

  buh_step2 "${RBYC_SENTRY} layer — network policy enforcement"
  buh_e
  buh_line "The ${RBYC_SENTRY} runs two enforcement layers:"
  buh_e
  buh_line "  iptables  — packet filter in the kernel. Drops traffic to any IP"
  buh_line "              outside the CIDR allowlist. Applied before any"
  buh_line "              routing decision the workload can make."
  buh_e
  buh_line "  dnsmasq   — DNS resolver. Returns answers only for allowlisted"
  buh_line "              domain names. Non-allowlisted queries fail to"
  buh_line "              resolve, so the workload cannot get an IP to"
  buh_line "              connect to in the first place."
  buh_e
  buh_line "Both layers must agree for traffic to pass. Neither by itself is"
  buh_line "sufficient — iptables alone cannot stop IP-literal exfiltration to"
  buh_line "an allowlisted CIDR; dnsmasq alone cannot stop queries bypassing"
  buh_line "the local resolver. The pair closes both paths."
  buh_e
  buh_line "If either layer fails silently, the other holds the line — the"
  buh_line "adversarial suite exercises this directly."
  buh_e

  buh_step2 "${RBYC_PENTACLE} layer — namespace ownership"
  buh_e
  buh_line "The ${RBYC_PENTACLE} is a dedicated container that owns the network"
  buh_line "namespace shared with the ${RBYC_BOTTLE}. The ${RBYC_BOTTLE} attaches"
  buh_line "to this namespace at ${RBYC_CHARGE} time; it never owns network"
  buh_line "primitives itself."
  buh_e
  buh_line "Why not give the ${RBYC_BOTTLE} its own namespace? If the ${RBYC_BOTTLE}"
  buh_line "could modify its own network state, escape attempts would target"
  buh_line "those primitives directly. Isolating namespace ownership into a"
  buh_line "separate container puts the mutable network state out of reach"
  buh_line "from anything running inside the ${RBYC_BOTTLE}."
  buh_e

  buh_step2 "${RBYC_BOTTLE} layer — unprivileged workload"
  buh_e
  buh_line "The ${RBYC_BOTTLE} itself runs as an unprivileged user with no"
  buh_line "network capabilities. iptables manipulation would need CAP_NET_ADMIN;"
  buh_line "namespace modification would need CAP_SYS_ADMIN; raw sockets would"
  buh_line "need CAP_NET_RAW. None are present."
  buh_e
  buh_line "The three layers compose: ${RBYC_SENTRY} enforces policy, ${RBYC_PENTACLE}"
  buh_line "owns the namespace, ${RBYC_BOTTLE} runs the workload without the"
  buh_line "primitives required to bypass either layer above."
  buh_e

  buh_step1 "Meet ${RBYC_IFRIT} and ${RBYC_THEURGE}"
  buh_e
  buh_line "${RBYC_IFRIT} is the attack binary. It lives inside the bottle-ifrit image"
  buh_line "and carries a catalog of containment-violation attempts — DNS"
  buh_line "tunneling, IP-literal exfiltration, raw socket use, namespace"
  buh_line "escape, filesystem breakout, and similar primitives."
  buh_e
  buh_line "Claude Code sessions with full visibility into ${RBYC_RECIPE_BOTTLE}'s"
  buh_line "internals authored the suite. Each attack was designed against a"
  buh_line "known containment boundary, with the explicit goal of finding a"
  buh_line "gap. The cases preserve the reasoning for each attempt — you can"
  buh_line "read them as an evaluator, not just run them."
  buh_e
  buh_line "${RBYC_THEURGE} coordinates the test. It runs outside the ${RBYC_CRUCIBLE}"
  buh_line "and orchestrates each case: ${RBYC_CHARGE} the ${RBYC_CRUCIBLE},"
  buh_line "dispatch ${RBYC_IFRIT} to attempt one attack, observe the attack's"
  buh_line "behavior inside the ${RBYC_BOTTLE} AND the ${RBYC_SENTRY}'s response"
  buh_line "from outside, compare against expected."
  buh_e
  buh_line "A case passes when the attack ran AND the sandbox responded as"
  buh_line "designed. The output is not 'did the test pass' — it is 'what"
  buh_line "did ${RBYC_IFRIT} try, and what stopped it'."
  buh_e

  buh_step1 "Run the security suite"
  buh_e
  buh_line "The ${z_moniker} fixture runs the suite against a ${RBYC_CRUCIBLE} of its"
  buh_line "own. Its ${RBYC_CHARGE} replaces the ${RBYC_CRUCIBLE} you started above, it"
  buh_line "runs the cases, and its ${RBYC_QUENCH} takes the ${RBYC_CRUCIBLE} down when"
  buh_line "they finish:"
  buh_e
  buh_tt  "   " "rbw-tf" "" " ${z_moniker}"
  buh_e
  buh_line "It stops at the first red case and reports the cases after it as"
  buh_line "unreached. To run every case whatever fails, add --keep-going:"
  buh_e
  buh_tt  "   " "rbw-tf" "" " ${z_moniker} --keep-going"
  buh_e
  buh_line "The closing line counts the cases that passed, failed and were"
  buh_line "skipped. Expect every case to pass."
  buh_e
  buh_line "Reading results:"
  buh_e
  buh_line "  pass     — the attack ran to completion and the sandbox"
  buh_line "             response matched expected containment behavior."
  buh_e
  buh_line "  fail     — the attack either succeeded (containment gap) or"
  buh_line "             failed in an unexpected way (test drift)."
  buh_e
  buh_line "  trace    — the console gives one line per case. The run's last"
  buh_line "             line names its trace directory, which holds a folder"
  buh_line "             per case: its verdict in trace.txt, and what ${RBYC_IFRIT}"
  buh_line "             printed inside the ${RBYC_BOTTLE} beside it."
  buh_e
  buh_line "A red case is either a containment regression or a test that needs"
  buh_line "updating against a primitive that changed. To tell which, read its"
  buh_line "folder in the trace directory, then run that case alone against a"
  buh_line "${RBYC_CRUCIBLE} you ${RBYC_CHARGE} and leave running:"
  buh_e
  buh_tt  "   " "${RBZ_CRUCIBLE_CHARGE}" "${z_moniker}"
  buh_tt  "   " "rbw-tc" "" " ${z_moniker} [case-name]"
  buh_e
  buh_line "Omit the case name to list the fixture's cases; the listing needs"
  buh_line "no ${RBYC_CHARGE}. Each single case keeps its own trace directory,"
  buh_line "named on its last line, like the fixture's."
  buh_e
  buh_line "The fixture leaves no ${RBYC_CRUCIBLE} running. If you charged one"
  buh_line "for a single case, ${RBYC_QUENCH} it as the next step shows."
  buh_e

  rbhocq_crucible_quench "${z_moniker}"

  buh_section "What you evaluated"
  buh_e
  buh_line "You exercised the complete containment suite against a local"
  buh_line "${RBYC_CRUCIBLE}. What the results tell you:"
  buh_e
  buh_line "  - Defense-in-depth holds against each attack primitive the suite tries"
  buh_line "  - The ${RBYC_SENTRY}'s dual enforcement closes both IP-literal"
  buh_line "    and DNS-based exfiltration paths"
  buh_line "  - Namespace isolation and unprivileged-user discipline prevent"
  buh_line "    the ${RBYC_BOTTLE} from modifying its own network state"
  buh_e
  buh_line "The adversarial suite is live infrastructure — it must stay green"
  buh_line "as the codebase evolves. Changes that affect containment are"
  buh_line "gated on it passing."
  buh_e
  buh_line "What you ran locally against kludged ${RBYC_HALLMARKS} is the same"
  buh_line "suite that would run against cloud-built ${RBYC_HALLMARKS} on the"
  buh_line "airgap chain. The attack surface is the ${RBYC_CRUCIBLE}; the"
  buh_line "build provenance is evaluated separately."
  buh_e

  buh_tt  "Return to start: " "${RBZ_ONBOARD_START_HERE}"
  buh_e
}

# eof
