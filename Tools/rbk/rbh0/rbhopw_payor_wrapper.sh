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
# Recipe Bottle Handbook Onboarding - Payor Handbook (establish Manor and Depot)

set -euo pipefail

test -z "${ZRBHOPW_SOURCED:-}" || return 0
ZRBHOPW_SOURCED=1

rbho_payor_handbook() {
  zrbho_sentinel

  buc_doc_brief "Payor — establish a Manor and provision the Depot"
  buc_doc_shown || return 0

  buh_section "Payor — Establish a Manor and Provision the Depot"
  buh_e
  buh_line "The ${RBYC_PAYOR} establishes a ${RBYC_MANOR} — an administrative seat"
  buh_line "holding the billing account, OAuth client, and operator identity."
  buh_line "The ${RBYC_PAYOR} authenticates via OAuth, representing the human"
  buh_line "project owner. Every other role is keyless: a mantle that a"
  buh_line "signed-in citizen dons — no service account keys anywhere."
  buh_e
  buh_line "By the end of this handbook you will have a ${RBYC_MANOR}, a ${RBYC_DEPOT}"
  buh_line "funded under it, its trust affianced to your identity provider,"
  buh_line "and a founding ${RBYC_GOVERNOR} girded to administer it."
  buh_e

  buh_line "The steps are ordered so each vendor console is visited as one contiguous"
  buh_line "stretch: the two founding guides (organization, then the identity-provider"
  buh_line "registration) come first, then the manor setup, then a scripted block that"
  buh_line "needs no console. Later guides depend on values the earlier ones yield."
  buh_e
  buh_line "The scripted block runs about 30 minutes; the two founding guides add"
  buh_line "console time, and the organization guide's DNS verification bakes on its"
  buh_line "own clock. If you already administer a GCP organization, run its guide anyway"
  buh_line "and do only that guide's steps 4 to 6, which read, save and validate the"
  buh_line "organization's numeric ID and commit the settings file."
  buh_e
  buh_line "Bring these before you start:"
  buh_line "  * A DNS domain you control, to found the GCP organization over"
  buh_line "    (not needed if you already administer an organization)."
  buh_line "  * An identity-provider tenant you administer. The guide shown is"
  buh_line "    Microsoft Entra; its free signup asks for a payment card."
  buh_line "  * A Google Cloud billing account, or a payment method to open one"
  buh_line "    in Step 3; the ${RBYC_MANOR} and every ${RBYC_DEPOT} are funded under it."
  buh_e
  buh_line "Each ${RBYC_TABTARGET} finds the root of your clone by itself and runs from"
  buh_line "any directory. The plain commands and file paths these steps give are"
  buh_line "written from that root, so run everything from the root of your clone."
  buh_e

  buh_step_style "Step " " — "

  buh_step1 "Found your GCP organization"
  buh_e
  buh_line "The manor's one workforce identity pool is owned by a GCP organization —"
  buh_line "a resource node founded by a Cloud Identity signup over a DNS domain you"
  buh_line "control. The guide yields RBRW_ORG_ID."
  buh_e
  buh_line "Run the guided setup:"
  buh_tt  "  " "${RBZ_PAYOR_ORGANIZATION}"
  buh_e
  buh_line "If you already administer a GCP organization, run the guide anyway and do only"
  buh_line "its steps 4 to 6, which read, save and validate the organization's numeric ID"
  buh_line "and commit the settings file."
  buh_line "Domain verification propagates on DNS's clock (minutes to hours); you may"
  buh_line "leave it baking and start Step 2, which touches a different vendor."
  buh_e

  buh_step1 "Register the federation application"
  buh_e
  buh_line "Keyless sign-in rides a standing trust between the ${RBYC_MANOR} and your"
  buh_line "identity provider — a foedus. Register the application at the IdP's own"
  buh_line "console now (guided walk, Entra shown); the trust is pledged later, in the"
  buh_line "scripted block, once the workforce pool exists."
  buh_e
  buh_tt  "  " "${RBZ_FEDERATION_ENTRA}"
  buh_e
  buh_line "From this track, follow that guide through its step 7, which validates and"
  buh_line "commits, and stop there. Its step 8 reads a citizen's Object ID, which this"
  buh_line "track's Step 7 sends you back for as the ${RBYC_GOVERNOR}'s subject; its step 9"
  buh_line "is this track's Step 6."
  buh_e
  buh_line "The walk yields the foedus's core trust values, landing in the committed"
  buh_line "federation ${RBYC_REGIME}. This is Microsoft-side console work — you may run"
  buh_line "it while Step 1's DNS verification is still baking."
  buh_e

  buh_step1 "Establish the Manor"
  buh_e
  buh_line "The ${RBYC_MANORS} GCP project hosts the OAuth client and billing"
  buh_line "account. It must be created before any infrastructure can be"
  buh_line "provisioned — created inside the organization from Step 1, so its"
  buh_line "OAuth consent screen can be Internal."
  buh_e
  buh_line "Run the guided setup:"
  buh_tt  "  " "${RBZ_PAYOR_ESTABLISH}"
  buh_e
  buh_line "This guides you through creating the ${RBYC_MANORS} GCP project,"
  buh_line "choosing a billing account, and configuring the OAuth consent screen."
  buh_line "The ${RBYC_MANOR} identity is recorded in ${RBYC_RBRP}."
  buh_e

  buh_step1 "Install OAuth credentials"
  buh_e
  buh_line "Step 3's guide has you move the JSON client secret file you downloaded"
  buh_line "into its durable home - the client_secrets/ subdirectory of your secrets"
  buh_line "directory (RBRR_SECRETS_DIR in ${RBCC_rbrr_file}), making that"
  buh_line "subdirectory if it is absent. It must be the client created inside your"
  buh_line "own payor project."
  buh_e
  buh_line "Install enforces the repository and depot ${RBYC_REGIMES}, so fill"
  buh_line "${RBYC_RBRD} (${RBCC_rbrd_file}) first: RBRD_CLOUD_PREFIX (2 to 11"
  buh_line "characters, lowercase, starting with a letter and ending in a hyphen,"
  buh_line "as acme-) and RBRD_DEPOT_MONIKER; RBRD_GCP_REGION and"
  buh_line "RBRD_GCB_MACHINE_TYPE ship set."
  buh_line "Together they name your ${RBYC_DEPOT}'s project, and they freeze at ${RBYC_LEVY}."
  buh_line "Once the file is filled, commit it, ${RBCC_rbrd_file}, with your usual"
  buh_line "workflow, before you install."
  buh_e
  buh_line "Install it, naming that one file in the client_secrets/ subdirectory of"
  buh_line "RBRR_SECRETS_DIR by its full name, its path written from the root of your"
  buh_line "clone (or in full from /), whatever folder you run the command from:"
  buh_e
  buh_tt  "  " "${RBZ_PAYOR_INSTALL}" "" " «secrets-dir»/client_secrets/«client-secret-file»"
  buh_e
  buh_line "This walks you through the OAuth authorization flow, stores the"
  buh_line "credential securely, and checks that it reaches your payor project."
  buh_line "You enable no API by hand for it: Step 5 does that."
  buh_e

  buh_step1 "Instaurate the Manor"
  buh_e
  buh_line "One idempotent command readies the ${RBYC_MANORS} scriptable"
  buh_line "substrate: it enables the payor-project APIs, links billing, seats"
  buh_line "the workforce identity pool, and provisions the terrier bucket."
  buh_e
  buh_line "Two regimes must stand filled first:"
  buh_line "  * ${RBYC_RBRD} — RBRD_CLOUD_PREFIX, RBRD_DEPOT_MONIKER and RBRD_GCP_REGION,"
  buh_line "    filled before Step 4 (the depot regime is enforced; the terrier"
  buh_line "    bucket's region rides RBRD_GCP_REGION)."
  buh_line "  * the workforce ${RBYC_REGIME} (${RBCC_rbrw_file}) —"
  buh_line "    you fill RBRW_WORKFORCE_POOL_ID (4 to 32 characters of lowercase"
  buh_line "    letters, digits and hyphens, starting with a letter, not ending in a"
  buh_line "    hyphen and never starting with gcp-, as acme-manor). RBRW_ORG_ID stands"
  buh_line "    there from Step 1, and RBRW_SESSION_DURATION ships set; you may change"
  buh_line "    it within the bounds that ${RBYC_REGIME} enforces. This command founds"
  buh_line "    the pool from all three (ensure-exists)."
  buh_e
  buh_line "The pool is your organization's lasting identity for ${RBYC_RECIPE_BOTTLE}."
  buh_line "It is founded once and outlives any payor project: never point"
  buh_line "RBRW_WORKFORCE_POOL_ID at a pool used for anything else."
  buh_e
  buh_line "An organization holds one ${RBYC_MANOR}. If yours already holds one, set"
  buh_line "RBRW_WORKFORCE_POOL_ID to the ID of the pool it stands on: this command takes"
  buh_line "up that pool, and refuses to found a second under any other ID. It takes up"
  buh_line "only a pool ${RBYC_RECIPE_BOTTLE} founded: any other standing at the ID is"
  buh_line "refused, and the remedy is a free ID. Its closing report says which it did,"
  buh_line "founded a pool or took one up."
  buh_e
  buh_line "Replacing the payor project costs you the terrier, which says who holds what."
  buh_line "The terrier bucket goes with the payor project, and with it the muniment of every"
  buh_line "admission and every ${RBYC_DEPOT}'s folder, and so does the OAuth client; under a"
  buh_line "new payor project this command founds a fresh, empty terrier bucket. The pool"
  buh_line "lives on, and each admission's grants, standing in the depot projects, live on"
  buh_line "too, while the muniment saying who holds them does not."
  buh_e
  buh_line "Safe to re-run at any time:"
  buh_e
  buh_tt  "  " "${RBZ_INSTAURATE_MANOR}"
  buh_e

  buh_step1 "Affiance the foedus"
  buh_e
  buh_line "Step 2 registered the application at the IdP and landed the foedus's"
  buh_line "core trust values in the committed federation ${RBYC_REGIME}. Now that the"
  buh_line "workforce pool stands, pledge the trust — seat the foedus's provider"
  buh_line "under the pool."
  buh_e
  buh_line "Commit everything pending first, the settings files you filled in the"
  buh_line "steps above included; this command refuses on a dirty working tree:"
  buh_e
  buh_tt  "  " "${RBZ_AFFIANCE_MANOR}" "" " <foedus>"
  buh_e
  buh_line "The <foedus> is the name of a foedus's directory in the foedera library,"
  buh_line "${RBCC_foedera_dir}: the one whose file Step 2's guide has you fill in its"
  buh_line "step 6. The shipped one is rbef_entrada, and the command refuses a name that"
  buh_line "does not start with rbef_."
  buh_e
  buh_line "Once per foedus — every citizen sign-in afterward rides this trust."
  buh_line "Its closing lines name how the trust is proven, by a sign-in through it, once"
  buh_line "RBRR_ACTIVE_FOEDUS names this foedus. That setting stands in"
  buh_line "${RBCC_rbrr_file} and ships naming the standing foedus, rbef_entrada,"
  buh_line "so for that one it already does."
  buh_line "On this track that sign-in is the one that ends Step 7, so go on to Step 7."
  buh_e

  buh_step1 "Provision the Depot"
  buh_e
  buh_line "A ${RBYC_DEPOT} is the facility where container images are built and"
  buh_line "stored — a GCP project with a container repository, storage bucket,"
  buh_line "and build infrastructure, funded under the ${RBYC_MANORS} billing account."
  buh_line "A ${RBYC_GOVERNOR} administers the ${RBYC_DEPOT} — brevetting the"
  buh_line "citizens who build and retrieve container images onto the"
  buh_line "${RBYC_DIRECTOR} and ${RBYC_RETRIEVER} mantles."
  buh_e
  buh_line "${RBYC_PAYOR} creates the Depot — commit anything pending first;"
  buh_line "the tripwire inscribe at the end of ${RBYC_LEVY} refuses on a dirty"
  buh_line "working tree, so the inscribed ${RBYC_RBRD} is a committed state:"
  buh_tt  "  " "${RBZ_LEVY_DEPOT}"
  buh_e
  buh_line "This enables APIs, creates the Artifact Registry repository and"
  buh_line "Cloud Storage bucket, and configures Cloud Build."
  buh_e
  buh_line "${RBYC_PAYOR} can list Depots for verification:"
  buh_tt  "  " "${RBZ_LIST_DEPOT}"
  buh_e

  buh_line "At the end of a successful ${RBYC_LEVY}, the depot-immutable"
  buh_line "settings in ${RBYC_RBRD} (cloud prefix, depot moniker, region, and"
  buh_line "Cloud Build machine type) are inscribed into the Depot as a"
  buh_line "tripwire image. Every later cloud build pulls that image and"
  buh_line "byte-compares it against your local ${RBYC_RBRD} file before"
  buh_line "submitting, so an accidental post-levy edit fails loud instead of"
  buh_line "silently pointing builds at the wrong project or worker pool."
  buh_e
  buh_line "Three failure modes you may meet, and how to recover:"
  buh_e
  buh_warn "Drift — a cloud build dies reporting a ${RBYC_RBRD} mismatch."
  buh_line "  Your local ${RBYC_RBRD} no longer matches what the Depot was"
  buh_line "  levied with. Restore the file to its inscribed contents (the"
  buh_line "  failure prints a diff), or if the change is intentional, unmake"
  buh_line "  and re-levy the Depot — ${RBYC_RBRD} is frozen for its lifetime."
  buh_line "  Commit the change first: ${RBYC_LEVY} refuses on a dirty working tree"
  buh_line "  only at its end, after the new project is made:"
  buh_tt  "    " "${RBZ_UNMAKE_DEPOT}" "" " <depot-project-id>"
  buh_tt  "    " "${RBZ_LEVY_DEPOT}"
  buh_e
  buh_warn "Missing tripwire — a cloud build dies reporting the image is absent."
  buh_line "  The Depot was levied before the tripwire existed, or the image"
  buh_line "  was removed. Incuse it once against the current ${RBYC_RBRD}"
  buh_line "  (self-authenticates as ${RBYC_PAYOR}). Commit anything pending first;"
  buh_line "  it refuses on a dirty working tree:"
  buh_tt  "    " "${RBZ_INCUSE_DEPOT}"
  buh_e
  buh_warn "Re-inscribe refused — re-running levy on an inscribed Depot dies."
  buh_line "  The tripwire is already present and is never overwritten in"
  buh_line "  place. To refresh it, commit anything pending first, then unmake"
  buh_line "  the Depot and levy fresh:"
  buh_tt  "    " "${RBZ_UNMAKE_DEPOT}" "" " <depot-project-id>"
  buh_tt  "    " "${RBZ_LEVY_DEPOT}"
  buh_e
  buh_line "To verify alignment at any time without submitting a build:"
  buh_tt  "  " "${RBZ_COLLATE_DEPOT}"
  buh_e
  buh_line "${RBYC_PAYOR} girds the first ${RBYC_GOVERNOR} of this ${RBYC_DEPOT} —"
  buh_line "seating a citizen as its founding governor. The <subject> is that"
  buh_line "user's object id at your identity provider: for Entra, the user's"
  buh_line "Object ID, read in Step 2's guide (its citizen sign-in step):"
  buh_tt  "  " "${RBZ_GIRD_POLITY}" "" " <subject>"
  buh_e
  buh_line "No key file is created or handed over: the ${RBYC_GOVERNOR} signs in"
  buh_line "(avows) by opening a ${RBCC_noun_sederunt} at this door, the one way to sign in:"
  buh_tt  "  " "${RBZ_NOVATE_SEDERUNT}"
  buh_line "and then dons the governor mantle to administer this ${RBYC_DEPOT},"
  buh_line "admitting ${RBYC_RETRIEVER} and ${RBYC_DIRECTOR} citizens independently."
  buh_e
  buh_line "The ${RBYC_PAYORS} job for this ${RBYC_DEPOT} is done unless billing or"
  buh_line "project-level changes are needed."
  buh_e

  buh_tt  "Return to start: " "${RBZ_ONBOARD_START_HERE}"
  buh_e
}

# eof
