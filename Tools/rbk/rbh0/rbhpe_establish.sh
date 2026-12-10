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
# Recipe Bottle Handbook Payor - Establish ceremony function

set -euo pipefail

test -z "${ZRBHPE_SOURCED:-}" || return 0
ZRBHPE_SOURCED=1

rbhpe_establish() {
  zrbhp0_sentinel

  buc_doc_brief "Display the manual Payor Establishment procedure for OAuth authentication"
  buc_doc_shown || return 0

  # Yawped once and reused at every site below; readonly capture survives later
  # buym_cmd_yawp calls overwriting the shared z_buym_yelp scratch.
  buym_cmd_yawp "${RBGC_PAYOR_APP_NAME}"; local -r z_cmd_app_name="${z_buym_yelp}"

  buh_section  "Manual Payor OAuth Establishment Procedure"
  buh_line     "${RBGC_PAYOR_APP_NAME} authorizes its payor through OAuth 2.0, under a Google account of"
  buh_line     "your organization: the payor project made below stands inside the GCP organization"
  buh_line     "the organization guide founded."
  buh_e
  buh_section  "Key:"
  buym_ui_yawp "precise words you see on the web page."; local -r z_ui_key_words="${z_buym_yelp}"
  buh_line     "   Magenta text refers to ${z_ui_key_words}"
  buym_cmd_yawp "something you might copy from here."; local -r z_cmd_key_copy="${z_buym_yelp}"
  buh_line     "   Cyan text is ${z_cmd_key_copy}"
  buym_href_yawp "https://example.com/" "EXAMPLE DOT COM"; local -r z_href_key_example="${z_buym_yelp}"
  buh_line     "   Clickable links look like ${z_href_key_example} (often, ${ZRBHP0_CLICK_MOD} + mouse click)"
  buh_e
  buh_section  "1. Confirm Payor Regime:"
  buym_cmd_yawp "${ZRBHP0_RBRP_FILE}"; local -r z_cmd_rbrp_file="${z_buym_yelp}"
  buh_line     "   File: ${z_cmd_rbrp_file}"
  if ! [[ "${RBRP_PAYOR_PROJECT_ID}" =~ ${RBGC_GLOBAL_PAYOR_REGEX} ]]; then
    if test -n "${RBRP_PAYOR_PROJECT_ID}"; then
      buym_cmd_yawp "${RBRP_PAYOR_PROJECT_ID}"; local -r z_cmd_malformed_id="${z_buym_yelp}"
      buh_line   "   RBRP_PAYOR_PROJECT_ID is ${z_cmd_malformed_id}, which is not a payor project ID."
    else
      buh_line   "   RBRP_PAYOR_PROJECT_ID is blank: first time setup sets it here."
    fi
    local z_project_stamp
    z_project_stamp=$(date "${RBGC_GLOBAL_TIMESTAMP_FORMAT}") || buc_die_now "Failed to compute project ID timestamp"
    buh_line     "   Edit the file so the field reads this fresh timestamped ID:"
    buh_code     "   RBRP_PAYOR_PROJECT_ID=${RBGC_GLOBAL_PREFIX}-${RBGC_GLOBAL_TYPE_PAYOR}-${z_project_stamp}"
    buh_line     "   (${RBGC_GLOBAL_PREFIX}-${RBGC_GLOBAL_TYPE_PAYOR}- and a yymmddHHMMSS stamp; the stamp keeps it unique)"
    buh_e
    buh_line     "   Once the field is set, re-display this procedure:"
    buh_tt       "      " "${RBZ_PAYOR_ESTABLISH}"
    buh_e
    return 0
  fi
  buym_cmd_yawp "${RBRP_PAYOR_PROJECT_ID}"; local -r z_cmd_payor_project_id="${z_buym_yelp}"
  buh_line     "   RBRP_PAYOR_PROJECT_ID: ${z_cmd_payor_project_id}"
  if test -n "${RBRP_BILLING_ACCOUNT_ID:-}"; then
    buym_cmd_yawp "${RBRP_BILLING_ACCOUNT_ID:-}"; local -r z_cmd_billing_account_value="${z_buym_yelp}"
    buh_line     "   RBRP_BILLING_ACCOUNT_ID: ${z_cmd_billing_account_value}"
  else
    buh_line     "   (You will discover RBRP_BILLING_ACCOUNT_ID later in step 5)"
  fi
  buh_e
  buh_section  "2. Check if Project Already Exists:"
  buh_line     "   Before creating a new project, verify the configured ID is not already in use:"
  buym_href_yawp "https://console.cloud.google.com/cloud-resource-manager" "https://console.cloud.google.com/cloud-resource-manager"; local -r z_href_project_list="${z_buym_yelp}"
  buh_line     "   1. Check existing projects: ${z_href_project_list}"
  buym_ui_yawp "${RBRP_PAYOR_PROJECT_ID}"; local -r z_ui_payor_project_id="${z_buym_yelp}"
  buh_line     "   2. Look for a project with ID ${z_ui_payor_project_id}"
  buh_line     "      - Hover over project IDs to verify the full ID matches your configured value"
  buym_cmd_yawp "find the project"; local -r z_cmd_find_project="${z_buym_yelp}"
  buh_line     "   3. If you ${z_cmd_find_project} with matching ID, it already exists - blank the field in"
  buh_line     "      ${z_cmd_rbrp_file} and re-display this procedure for a fresh ID"
  buh_line     "   4. If you don't find it, proceed to step 3 to create it"
  buh_e
  buh_section  "3. Create Payor Project:"
  buym_href_yawp "https://console.cloud.google.com/projectcreate" "https://console.cloud.google.com/projectcreate"; local -r z_href_project_create="${z_buym_yelp}"
  buh_line     "   1. Open browser to: ${z_href_project_create}"
  buh_line     "   2. Ensure signed in with intended Google account (check top-right avatar)"
  buh_line     "   3. Configure new project:"
  buh_line     "      - Project name: ${z_cmd_app_name}"
  buh_line     "      - Project ID: Google will auto-generate a value"
  buym_ui_yawp "Organization"; local -r z_ui_organization="${z_buym_yelp}"
  buym_ui_yawp "No organization"; local -r z_ui_no_organization="${z_buym_yelp}"
  buym_ui_yawp "Parent resource"; local -r z_ui_parent_resource="${z_buym_yelp}"
  buh_line     "      - ${z_ui_organization} and ${z_ui_parent_resource}: set both to the organization founded"
  buh_line     "        in the organization guide — NOT ${z_ui_no_organization}. The consent screen's Internal"
  buh_line     "        audience (step 6) is only offered on an org-hosted project, and the"
  buh_line     "        manor-setup finisher gates on it."
  buym_ui_yawp "Edit"; local -r z_ui_edit="${z_buym_yelp}"
  buh_line     "   4. Click ${z_ui_edit} next to the auto-generated Project ID"
  buym_cmd_yawp "${RBRP_PAYOR_PROJECT_ID}"; local -r z_cmd_payor_project_id_edit="${z_buym_yelp}"
  buh_line     "   5. Replace it with: ${z_cmd_payor_project_id_edit}"
  buym_ui_yawp "Create"; local -r z_ui_create_project="${z_buym_yelp}"
  buh_line     "   6. Click ${z_ui_create_project}"
  buym_ui_yawp "Creating project..."; local -r z_ui_creating_project="${z_buym_yelp}"
  buh_line     "   7. Wait for ${z_ui_creating_project} notification to complete"
  buh_e
  buh_section  "4. Verify Project Creation:"
  buh_line     "   Verify that ${z_cmd_rbrp_file} matches the created project:"
  buym_href_yawp "https://console.cloud.google.com/apis/dashboard?project=${RBRP_PAYOR_PROJECT_ID}" "https://console.cloud.google.com/apis/dashboard?project=${RBRP_PAYOR_PROJECT_ID}"; local -r z_href_apis_dashboard_verify="${z_buym_yelp}"
  buh_line     "   1. Test this link: ${z_href_apis_dashboard_verify}"
  buym_ui_yawp "Project Picker"; local -r z_ui_project_picker="${z_buym_yelp}"
  buym_ui_yawp "ID"; local -r z_ui_picker_id="${z_buym_yelp}"
  buh_line     "   2. The page is correct when the ${z_ui_project_picker} button reads ${z_cmd_app_name}"
  buh_line     "      and, clicked, lists that project with the ${z_ui_picker_id} ${z_cmd_payor_project_id_edit}."
  buh_line     "      More than one of your projects may wear that name; only the ${z_ui_picker_id} tells"
  buh_line     "      them apart."
  buym_ui_yawp "You need additional access"; local -r z_ui_need_additional_access="${z_buym_yelp}"
  buh_line     "   3. If you see ${z_ui_need_additional_access}, wait a few minutes and refresh the page"
  buym_href_yawp "https://cloud.google.com/iam/docs/access-change-propagation" "https://cloud.google.com/iam/docs/access-change-propagation"; local -r z_href_access_propagation="${z_buym_yelp}"
  buh_line     "      GCP IAM changes are eventually consistent: ${z_href_access_propagation}"
  buh_e
  buh_section  "5. Configure Billing Account:"
  buh_line     "   A billing account is required: the payor project and every depot are funded"
  buh_line     "   under it. Your new payor project is linked to no account yet, and here you"
  buh_line     "   only choose the account and copy its ID; you need not link it by hand. The"
  buh_line     "   manor-setup finisher links it to the payor project, and each depot is"
  buh_line     "   linked to it as the depot is provisioned."
  buym_href_yawp "https://console.cloud.google.com/billing" "https://console.cloud.google.com/billing"; local -r z_href_billing="${z_buym_yelp}"
  buh_line     "   1. Go to: ${z_href_billing}"
  buh_line     "      If no billing accounts exist:"
  buym_ui_yawp "Create account"; local -r z_ui_create_account="${z_buym_yelp}"
  buh_line     "          a. Click ${z_ui_create_account}"
  buh_line     "          b. Configure payment method and submit"
  buym_ui_yawp "Account ID"; local -r z_ui_account_id_new="${z_buym_yelp}"
  buh_line     "          c. Copy new ${z_ui_account_id_new} from table"
  buym_ui_yawp "Active"; local -r z_ui_active="${z_buym_yelp}"
  buh_line     "      else if single ${z_ui_active} account exists:"
  buym_ui_yawp "Account ID"; local -r z_ui_account_id_single="${z_buym_yelp}"
  buh_line     "          a. Copy the ${z_ui_account_id_single} value"
  buh_line     "      else if multiple ${z_ui_active} accounts exist:"
  buh_line     "          a. Choose the one to fund Recipe Bottle: the payor project and"
  buh_line     "             every depot bill to it"
  buym_ui_yawp "Account ID"; local -r z_ui_account_id_chosen="${z_buym_yelp}"
  buh_line     "          b. Copy chosen ${z_ui_account_id_chosen} value"
  buh_line     "   2. Save the billing account ID to ${z_cmd_rbrp_file}"
  buym_cmd_yawp "RBRP_BILLING_ACCOUNT_ID="; local -r z_cmd_billing_account_id="${z_buym_yelp}"
  buym_ui_yawp "Value from Account ID column"; local -r z_ui_account_id_value="${z_buym_yelp}"
  buh_line     "      Record as: ${z_cmd_billing_account_id} # ${z_ui_account_id_value}"
  buh_line     "   3. Re-display this procedure: step 1 then shows the ID you saved."
  buh_e
  buh_section  "6. Configure OAuth Consent Screen:"
  buym_href_yawp "https://console.cloud.google.com/apis/credentials/consent?project=${RBRP_PAYOR_PROJECT_ID}" "https://console.cloud.google.com/apis/credentials/consent?project=${RBRP_PAYOR_PROJECT_ID}"; local -r z_href_oauth_consent="${z_buym_yelp}"
  buh_line     "   Go to: ${z_href_oauth_consent}"
  buym_ui_yawp "Google Auth Platform not configured yet"; local -r z_ui_auth_not_configured="${z_buym_yelp}"
  buh_line     "   1. The console displays ${z_ui_auth_not_configured}"
  buym_ui_yawp "Get started"; local -r z_ui_get_started="${z_buym_yelp}"
  buh_line     "   2. Click ${z_ui_get_started}"
  buh_line     "   3. Complete the Project Configuration wizard:"
  buh_line     "      Step 1 - App Information:"
  buh_line     "        - App name: ${z_cmd_app_name}"
  buh_line     "        - User support email: the address of the Google account you are signed in as"
  buym_ui_yawp "Next"; local -r z_ui_next_step1="${z_buym_yelp}"
  buh_line     "        - Click ${z_ui_next_step1}"
  buh_line     "      Step 2 - Audience:"
  buym_ui_yawp "Internal"; local -r z_ui_internal="${z_buym_yelp}"
  buh_line     "        - Select ${z_ui_internal} (the manor-setup finisher gates on it;"
  buh_line     "          your GCP organization makes it available - External leaves"
  buh_line     "          the test-user gate and 7-day token expiry in force)"
  buym_ui_yawp "Next"; local -r z_ui_next_step2="${z_buym_yelp}"
  buh_line     "        - Click ${z_ui_next_step2}"
  buh_line     "      Step 3 - Contact Information:"
  buh_line     "        - Email addresses: the address of the Google account you are signed in as,"
  buh_line     "          then press Enter"
  buym_ui_yawp "Next"; local -r z_ui_next_step3="${z_buym_yelp}"
  buh_line     "        - Click ${z_ui_next_step3}"
  buh_line     "      Step 4 - Finish:"
  buym_ui_yawp "I agree to the Google API Services: User Data Policy"; local -r z_ui_agree_policy="${z_buym_yelp}"
  buh_line     "        - Read the linked terms, then (if you accept) check ${z_ui_agree_policy}"
  buym_ui_yawp "Continue"; local -r z_ui_continue="${z_buym_yelp}"
  buh_line     "        - Click ${z_ui_continue}"
  buym_ui_yawp "Create"; local -r z_ui_create_consent="${z_buym_yelp}"
  buh_line     "        - Click ${z_ui_create_consent}"
  buh_e
  buh_section  "7. Create OAuth 2.0 Client ID:"
  buym_href_yawp "https://console.cloud.google.com/apis/credentials?project=${RBRP_PAYOR_PROJECT_ID}" "https://console.cloud.google.com/apis/credentials?project=${RBRP_PAYOR_PROJECT_ID}"; local -r z_href_credentials="${z_buym_yelp}"
  buym_warn_yawp "Create a NEW client here, inside this payor project. Never reuse one:"; local -r z_warn_new_client="${z_buym_yelp}"
  buh_line     "   ${z_warn_new_client}"
  buh_line     "   a client_secret_*.json copied from another installation's secrets directory"
  buh_line     "   belongs to another payor project, and install refuses a client whose"
  buh_line     "   project is not ${z_cmd_payor_project_id}."
  buh_line     "   Go to: ${z_href_credentials}"
  buym_ui_yawp "APIs & Services"; local -r z_ui_apis_services="${z_buym_yelp}"
  buym_ui_yawp "Credentials"; local -r z_ui_credentials="${z_buym_yelp}"
  buh_line     "   The link lands on ${z_ui_apis_services} > ${z_ui_credentials}."
  buym_ui_yawp "Create credentials"; local -r z_ui_create_credentials="${z_buym_yelp}"
  buym_ui_yawp "OAuth client ID"; local -r z_ui_oauth_client_id="${z_buym_yelp}"
  buh_line     "   1. Start a new OAuth client: ${z_ui_create_credentials} > ${z_ui_oauth_client_id}"
  buym_ui_yawp "Desktop app"; local -r z_ui_desktop_app="${z_buym_yelp}"
  buh_line     "   2. Application type: ${z_ui_desktop_app}"
  buh_line     "   3. Name: ${z_cmd_app_name}"
  buh_line     "      The page also carries a checkbox for an AI-powered agent: leave it unchecked."
  buym_ui_yawp "Create"; local -r z_ui_create_client="${z_buym_yelp}"
  buh_line     "   4. Click ${z_ui_create_client}"
  buym_ui_yawp "OAuth client created"; local -r z_ui_oauth_client_created="${z_buym_yelp}"
  buh_line     "   5. Popup titled ${z_ui_oauth_client_created} displays client ID and secret"
  buym_ui_yawp "Download JSON"; local -r z_ui_download_json="${z_buym_yelp}"
  buh_line     "   6. Click ${z_ui_download_json}"
  buym_ui_yawp "OK"; local -r z_ui_ok="${z_buym_yelp}"
  buym_ui_yawp "client_secret_[id].apps.googleusercontent.com.json"; local -r z_ui_client_secret_filename="${z_buym_yelp}"
  buh_line     "   7. Click ${z_ui_ok} ; browser downloads ${z_ui_client_secret_filename}"
  buym_warn_yawp "CRITICAL: Save securely - contains client secret"; local -r z_warn_save_securely="${z_buym_yelp}"
  buh_line     "      ${z_warn_save_securely}"
  buh_line     "   8. Move the download to its durable home - the client_secrets/"
  buh_line     "      subdirectory of your secrets directory (RBRR_SECRETS_DIR in"
  buh_line     "      ${RBCC_rbrr_file}), creating that subdirectory if it is absent:"
  buh_code     "      mkdir -p ${RBRR_SECRETS_DIR}/client_secrets"
  buh_line     "      Install and every future re-install read it there. Keep only this"
  buh_line     "      project's client there."
  buh_e
  buh_section  "8. Write the Client ID and Operator Email:"
  buh_line     "   Install checks both before it stores anything, the client ID against the"
  buh_line     "   client file and the email against the account that authorizes it, and"
  buh_line     "   refuses where either differs; so write both into ${z_cmd_rbrp_file} first:"
  buym_cmd_yawp "RBRP_OAUTH_CLIENT_ID="; local -r z_cmd_oauth_client_id="${z_buym_yelp}"
  buh_line     "   1. Set: ${z_cmd_oauth_client_id} # the client ID, which the file step 7 downloaded"
  buh_line     "      carries in its name: everything after client_secret_ and before .json,"
  buh_line     "      ending in .apps.googleusercontent.com"
  buym_cmd_yawp "RBRP_OPERATOR_EMAIL="; local -r z_cmd_operator_email="${z_buym_yelp}"
  buh_line     "   2. Set: ${z_cmd_operator_email} # the address of the Google account you are"
  buh_line     "      signed in as (top-right avatar), the one that will authorize install"
  buh_line     "   3. Save the file, and commit it with your usual workflow."
  buh_e
  buh_section  "9. Install OAuth Credentials:"
  buh_line     "   Run this, naming the file you moved into the client_secrets/ subdirectory"
  buh_line     "   of RBRR_SECRETS_DIR in step 7 by its full name, its path written from the"
  buh_line     "   root of your clone (or in full from /), whatever folder you run it from:"
  buh_tt       "      " "${RBZ_PAYOR_INSTALL}" "" " «secrets-dir»/client_secrets/«client-secret-file»"
  buh_line     "   This will guide you through OAuth authorization, store the credential,"
  buh_line     "   and check that it reaches the payor project. You enable no API by hand"
  buh_line     "   for it."
  buh_line     "   Install then points you at the manor-setup finisher, which enables"
  buh_line     "   the payor project's APIs and links billing automatically."

}

# eof
