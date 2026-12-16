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
# Recipe Bottle Lode - kindle entry: the single rbld inclusion-guard and kindle,
# sourcing the guard-free body clusters (rbldl_ lifecycle, rblds_ capture spine,
# rbldb_ bole). The readonly ZRBLD0_* constants the kindle sets are read globally
# by the clusters.

set -euo pipefail

# Multiple inclusion detection
test -z "${ZRBLD0_SOURCED:-}" || buc_die_now "Module rbld multiply sourced - check sourcing hierarchy"
ZRBLD0_SOURCED=1

# Source shared Foundry Core module
source "${BASH_SOURCE[0]%/*}/../rbf0/rbfc0_core.sh" || buc_die_now "Failed to source rbfc0_core.sh"

# Lode body clusters, sourced once here at the single rbld entry. Most are
# guard-free; rblds_ (build-assembly spine) and rbldd_ (cloud delete) are
# multiply-sourced — rbfl0_ledger cross-sources them for made-side abjure
# — so they carry their own inclusion guards.
source "${BASH_SOURCE[0]%/*}/rbldk_kind.sh" || buc_die_now "Failed to source rbldk_kind.sh"
source "${BASH_SOURCE[0]%/*}/rbldl_lifecycle.sh" || buc_die_now "Failed to source rbldl_lifecycle.sh"
source "${BASH_SOURCE[0]%/*}/rblds_spine.sh" || buc_die_now "Failed to source rblds_spine.sh"
source "${BASH_SOURCE[0]%/*}/rbldd_delete.sh" || buc_die_now "Failed to source rbldd_delete.sh"
source "${BASH_SOURCE[0]%/*}/rbldb_bole.sh" || buc_die_now "Failed to source rbldb_bole.sh"
source "${BASH_SOURCE[0]%/*}/rbldr_reliquary.sh" || buc_die_now "Failed to source rbldr_reliquary.sh"
source "${BASH_SOURCE[0]%/*}/rbldw_underpin.sh" || buc_die_now "Failed to source rbldw_underpin.sh"
source "${BASH_SOURCE[0]%/*}/rbldv_immure.sh" || buc_die_now "Failed to source rbldv_immure.sh"

######################################################################
# Internal Functions (zrbld0_*)

zrbld0_kindle() {
  test -z "${ZRBLD0_KINDLED:-}" || buc_die_now "Module rbld already kindled"

  buc_log_args 'Validate Foundry Core is kindled'
  zrbfc0_sentinel

  buc_log_args 'RBGJL ensconce step scripts (same Tools directory)'
  local z_self_dir="${BASH_SOURCE[0]%/*}"
  readonly ZRBLD0_RBGJL_STEPS_DIR="${z_self_dir}/../rbgjl0"
  test -d "${ZRBLD0_RBGJL_STEPS_DIR}" || buc_die_now "RBGJL steps directory not found: ${ZRBLD0_RBGJL_STEPS_DIR}"

  buc_log_args 'Define ensconce operation file prefix'
  readonly ZRBLD0_ENSCONCE_PREFIX="${BURD_TEMP_DIR}/rbld_ensconce_"

  buc_log_args 'Define conclave operation file prefix'
  readonly ZRBLD0_CONCLAVE_PREFIX="${BURD_TEMP_DIR}/rbld_conclave_"

  buc_log_args 'Define underpin operation file prefix'
  readonly ZRBLD0_UNDERPIN_PREFIX="${BURD_TEMP_DIR}/rbld_underpin_"

  buc_log_args 'Define immure operation file prefix'
  readonly ZRBLD0_IMMURE_PREFIX="${BURD_TEMP_DIR}/rbld_immure_"

  # gcrane builder — crane's Google-auth sibling (same cp/manifest/tag engine).
  # CONCLAVE-ONLY: conclave captures the reliquary tool cohort itself, so it cannot
  # resolve its builders from a reliquary (the bootstrap it would be creating); both
  # conclave steps ride this floating Google-hosted gcrane. gcrane authenticates GAR
  # (*.pkg.dev) ambiently through google.Keychain -> ADC -> the GCE metadata server
  # as the Mason SA, so the step needs no token fetch, no crane auth login, and no
  # credential-helper image. The :debug variant carries /busybox/sh and busybox
  # sha256sum for the orchestration (the non-debug image is distroless — no shell).
  # gcr.io is Google's own registry, which answered even from the airgap pool when
  # measured, and the persistent :debug
  # tag is the name we ride — version-freezing belongs to the reliquary gather, not a
  # bash-frozen digest here. This is the sole floating capture builder: bole and the
  # vessel-less substrate captures (underpin, immure) resolve pinned builders from a
  # reliquary; only conclave, which produces the reliquary, may not (RBr_p7c).
  buc_log_args 'Define Google-hosted gcrane builder image (conclave-only)'
  readonly ZRBLD0_GCRANE_BUILDER="gcr.io/go-containerregistry/gcrane:debug"

  buc_log_args 'Define divine operation file prefix'
  readonly ZRBLD0_DIVINE_PREFIX="${BURD_TEMP_DIR}/rbld_divine_"

  buc_log_args 'Define augur operation file prefix'
  readonly ZRBLD0_AUGUR_PREFIX="${BURD_TEMP_DIR}/rbld_augur_"

  buc_log_args 'Define banish operation file prefix'
  readonly ZRBLD0_BANISH_PREFIX="${BURD_TEMP_DIR}/rbld_banish_"

  readonly ZRBLD0_KINDLED=1
}

zrbld0_sentinel() {
  zrbfc0_sentinel
  test "${ZRBLD0_KINDLED:-}" = "1" || buc_die_now "Module rbld not kindled - call zrbld0_kindle first"
}

# eof
