// Copyright 2026 Scale Invariant, Inc.
// SPDX-License-Identifier: Apache-2.0
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// Author: Brad Hyslop <bhyslop@scaleinvariant.org>
//
// RBTDRQ — damnatio: the delivered-tree identity assay.
//
// Damnatio memoriae is the erasure of a person from the public record. This
// fixture is that erasure's proof: it asserts, of a tree that has been stripped
// and lustrated, that the maintainer's site — their cloud, their billing, their
// federated identity — is nowhere in it. Sibling of pyx in method (deterministic
// tree-invariants over committed files, a matcher that proves itself before its
// verdict is trusted) and its complement in subject: pyx assays what the tree
// must NOT carry of any secret, damnatio assays what it must not carry of THIS
// OPERATOR.
//
// A MEMBER OF NO SUITE, and that is the whole point. Every case here is true
// only of a stripped, sterilized candidate; run against the maintainer's working
// tree it is red by construction, because that tree is SUPPOSED to hold the
// operator's live configuration. It takes no parameter and means one thing
// wherever it runs: this tree is fit to publish. The release ceremony invokes it
// by name after the strip; nothing else does.
//
// Two nets, and they are complementary because identity comes in two forms.
//
//   SHAPED identity — a UUID, a billing account, an OAuth client id — has a form
//   the sweep can hunt anywhere in the tree, including homes nobody thought to
//   declare. That is the net for the unknown leak.
//
//   SHAPELESS identity — a workforce pool id, a GCP project id, an org number —
//   is an opaque token no form distinguishes from any other. No sweep can find
//   it. The proscription (Tools/rbk/rbl0/rblm_proscription.sh) declares every enrolled
//   field site-scoped or common, and the value case asserts each site-scoped one
//   sterile. That is the net for the declared leak, and the completeness case is
//   what keeps the declaration honest: it reads the LIVE enrollment rolls, so a
//   field enrolled tomorrow reddens tomorrow until someone judges it.
//
// NO EXEMPTION TABLE. Not one path, in any case. Where a needle collided with
// something innocent, the needle was sharpened until it did not — never the file
// excused. The three collisions, all real, all still in the tree, all now passed
// over by the matcher itself rather than by a list:
//
//   - Jupyter cell ids and the caged Keycloak realm's entity id are UUIDs. Both
//     are JSON members whose key is exactly "id" — a document-internal id, which
//     is what nbformat and Keycloak mint. Every leaked UUID, by contrast, is a
//     shell/Rust/env assignment or a URL path segment. So the sweep reads those
//     files whole, byte for byte — a tenant GUID pasted into a notebook markdown
//     cell still reddens — and passes over only the bookkeeping.
//   - A log basename carries a run of digit groups a naive billing-account shape
//     matches inside. The shape matches only as a whole token, so it cannot.
//   - The payor regime's own validator, and a handbook's filename example, both
//     name the OAuth client-id suffix. The shape requires the numeric project
//     prefix that makes a client id a client id, so neither fires.
//
// The needles are structural forms, never literals: this source ships, and a
// literal needle would be the very leak it hunts. The self-proof's positives are
// assembled from fragments and are synthetic throughout.

use std::collections::{
    BTreeMap,
    BTreeSet, //
};
use std::path::Path;

use crate::rbtcee_case;
use crate::rbtcee_engine::{
    rbtcee_Case,
    rbtcee_Disposition,
    rbtcee_Fixture,
    rbtcee_Tariff,
    rbtcee_Verdict, //
};
use crate::rbtcem_manifest::RBTCEM_FIXTURE_DAMNATIO;
use crate::rbtchf_fast::{
    rbtchf_run_bash,
    RBTCHF_BUV_VALIDATION,
    RBTCHF_RBK_ROOT, //
};
use crate::rbtchx_pyx::{
    zrbtchx_Finding,
    zrbtchx_report,
    zrbtchx_root,
    zrbtchx_walk, //
};

// ── The swept corpus ────────────────────────────────────────

/// Repo-relative roots walked by the identity sweep — the trees that reach a
/// consumer. `diagrams/` rides here because a rendered diagram displays its
/// source text: a project id baked into a committed `.svg` is read by someone who
/// greps nothing. Each root is existence-tolerant, so the same case holds on the
/// maintainer's tree and on the stripped candidate.
pub(crate) const ZRBTCHD_IDENTITY_ROOTS: &[&str] = &[
    "Tools/buk",
    "Tools/rbk",
    "tt",
    "rbmm_moorings",
    "diagrams", //
];

/// The delivered tree's root context document, hunted for site-shaped identity by
/// the identity sweep below. It is the consumer's own context in every tree: the
/// candidate carries the maintainer tree's committed file byte for byte, so the
/// sweep reads the same document wherever it runs.
pub(crate) const ZRBTCHD_ROOT_CLAUDE: &str = "CLAUDE.md";

/// Repo-relative single files added to the sweep — the consumer-facing documents
/// at the repo root. Scanning the root path covers whichever tree we are standing
/// in.
pub(crate) const ZRBTCHD_IDENTITY_FILES: &[&str] = &[
    "README.md",
    ZRBTCHD_ROOT_CLAUDE, //
];

/// Directories the identity sweep never descends: build output, and `vov_veiled`
/// — a maintainer-only tree that never reaches a consumer, so skipping it changes
/// nothing on the delivered tree and only spares the maintainer's own run from a
/// design document that names the project on purpose.
pub(crate) const ZRBTCHD_IDENTITY_SKIP_DIRS: &[&str] = &[
    "target",
    "vov_veiled", //
];

// ── The needles ─────────────────────────────────────────────

pub(crate) const ZRBTCHD_DETAIL_UUID: &str =
    "UUID bound as a value — a federated tenant, client or subject identity";
pub(crate) const ZRBTCHD_DETAIL_BILLING: &str = "GCP billing-account id";
pub(crate) const ZRBTCHD_DETAIL_OAUTH: &str = "Google OAuth client id";

/// The suffix every Google OAuth client id ends with. Present in this source as a
/// structural marker, not as anyone's identity.
pub(crate) const ZRBTCHD_OAUTH_SUFFIX: &str = ".apps.googleusercontent.com";

/// The JSON key whose value is a document-internal entity id rather than a
/// principal: what nbformat mints per notebook cell, and Keycloak per realm
/// entity. A UUID bound to THIS key, and only this key, is bookkeeping.
pub(crate) const ZRBTCHD_JSON_ID_KEY: &str = "\"id\"";

/// Group lengths of a UUID: 8-4-4-4-12 hexadecimal, hyphen-separated.
pub(crate) const ZRBTCHD_UUID_GROUPS: &[usize] = &[
    8,
    4,
    4,
    4,
    12, //
];

/// Group lengths of a GCP billing-account id: three six-character groups of
/// uppercase hexadecimal.
pub(crate) const ZRBTCHD_BILLING_GROUPS: &[usize] = &[
    6,
    6,
    6, //
];

/// True when the byte may sit inside a hyphenated identifier — the class whose
/// presence on either side of a candidate means we are looking at a fragment of
/// something longer, not the token itself.
fn zrbtchd_is_token_byte(byte: u8) -> bool {
    byte.is_ascii_alphanumeric() || byte == b'-' || byte == b'_'
}

/// True when the span [start, end) stands alone — no identifier character abuts
/// it on either side. This is what keeps a shape from matching a window inside a
/// longer run: a log basename's `…-20260709-212119-1862763-…` holds six-digit
/// groups, but every candidate window has a digit or a hyphen against it.
fn zrbtchd_stands_alone(bytes: &[u8], start: usize, end: usize) -> bool {
    if start > 0 && zrbtchd_is_token_byte(bytes[start - 1]) {
        return false;
    }
    if end < bytes.len() && zrbtchd_is_token_byte(bytes[end]) {
        return false;
    }
    true
}

/// Match hyphen-separated groups of a byte class at `start`. Returns the end
/// offset of the whole run, or None. `admits` decides the class per group, so one
/// walker serves both the UUID (any-case hex) and the billing account (uppercase
/// hex).
fn zrbtchd_groups_at(
    bytes: &[u8],
    start: usize,
    groups: &[usize],
    admits: fn(u8) -> bool,
) -> Option<usize> {
    let mut cursor = start;
    for (index, width) in groups.iter().enumerate() {
        if index > 0 {
            if cursor >= bytes.len() || bytes[cursor] != b'-' {
                return None;
            }
            cursor += 1;
        }
        if cursor + width > bytes.len() {
            return None;
        }
        for offset in 0..*width {
            if !admits(bytes[cursor + offset]) {
                return None;
            }
        }
        cursor += width;
    }
    Some(cursor)
}

fn zrbtchd_admits_hex(byte: u8) -> bool {
    byte.is_ascii_hexdigit()
}

fn zrbtchd_admits_upper_hex(byte: u8) -> bool {
    byte.is_ascii_digit() || (b'A'..=b'F').contains(&byte)
}

/// True when the text preceding a UUID binds it as a JSON `"id"` member — the
/// document-internal entity id. Peels the opening quote, the colon, and the
/// whitespace around them, then demands the key be exactly `"id"`: a
/// `"client_id"` or a `"tenant_id"` ends with different bytes and is NOT passed
/// over.
fn zrbtchd_bound_as_json_id(prefix: &str) -> bool {
    let head = prefix.trim_end();
    let head = match head.strip_suffix('"') {
        Some(rest) => rest,
        None => return false,
    };
    let head = head.trim_end();
    let head = match head.strip_suffix(':') {
        Some(rest) => rest,
        None => return false,
    };
    head.trim_end().ends_with(ZRBTCHD_JSON_ID_KEY)
}

/// True when the token running back from `at` is a Google OAuth client id's
/// numeric-project-and-body prefix: digits, a hyphen, then the body. The bare
/// suffix is not enough — the payor regime's own validator names it, and a
/// handbook example names it inside a filename; neither carries the prefix that
/// makes a client id.
fn zrbtchd_oauth_prefixed(line: &str, at: usize) -> bool {
    let bytes = line.as_bytes();
    let mut start = at;
    while start > 0 && zrbtchd_is_token_byte(bytes[start - 1]) {
        start -= 1;
    }
    let token = &line[start..at];

    let (digits, body) = match token.split_once('-') {
        Some(split) => split,
        None => return false,
    };
    !digits.is_empty()
        && digits.bytes().all(|b| b.is_ascii_digit())
        && !body.is_empty()
        && body
            .bytes()
            .all(|b| b.is_ascii_alphanumeric() || b == b'-' || b == b'_')
}

/// Scan one file's text for every identity needle, appending findings.
pub(crate) fn zrbtchd_identity_scan_text(
    rel: &str,
    text: &str,
    findings: &mut Vec<zrbtchx_Finding>,
) {
    for (index, line) in text.lines().enumerate() {
        let bytes = line.as_bytes();

        for start in 0..bytes.len() {
            if let Some(end) =
                zrbtchd_groups_at(bytes, start, ZRBTCHD_UUID_GROUPS, zrbtchd_admits_hex)
            {
                if zrbtchd_stands_alone(bytes, start, end)
                    && !zrbtchd_bound_as_json_id(&line[..start])
                {
                    findings.push(zrbtchx_Finding {
                        file: rel.to_string(),
                        line: index + 1,
                        detail: ZRBTCHD_DETAIL_UUID.to_string(),
                    });
                }
            }

            if let Some(end) = zrbtchd_groups_at(
                bytes,
                start,
                ZRBTCHD_BILLING_GROUPS,
                zrbtchd_admits_upper_hex,
            ) {
                if zrbtchd_stands_alone(bytes, start, end) {
                    findings.push(zrbtchx_Finding {
                        file: rel.to_string(),
                        line: index + 1,
                        detail: ZRBTCHD_DETAIL_BILLING.to_string(),
                    });
                }
            }
        }

        let mut cursor = 0;
        while let Some(at) = line[cursor..].find(ZRBTCHD_OAUTH_SUFFIX) {
            let absolute = cursor + at;
            if zrbtchd_oauth_prefixed(line, absolute) {
                findings.push(zrbtchx_Finding {
                    file: rel.to_string(),
                    line: index + 1,
                    detail: ZRBTCHD_DETAIL_OAUTH.to_string(),
                });
            }
            cursor = absolute + ZRBTCHD_OAUTH_SUFFIX.len();
        }
    }
}

/// The matcher's self-proof, run before its live-tree verdict is trusted. Each
/// positive is assembled at runtime from synthetic fragments, so no identity —
/// nobody's, real or invented — appears whole as a literal in this shipping
/// source. Each negative is one of the three real collisions the tree contains:
/// they are the reason the needles have the edges they have, and if a needle is
/// ever blunted back, its collision reappears here first.
fn zrbtchd_identity_self_proof() -> Vec<zrbtchx_Finding> {
    let mut findings = Vec::new();

    let uuid = format!(
        "{}-{}-{}-{}-{}",
        "0f1e2d3c",
        "4b5a",
        "6978",
        "8796",
        "a5b4c3d2e1f0", //
    );
    let assigned = format!(
        "SOME_IDP_CLIENT_ID={}",
        uuid, //
    );
    let in_url = format!(
        "https://login.example/{}/v2.0",
        uuid, //
    );
    let quoted = format!(
        "pub const SOME_SUBJECT: &str = \"{}\";",
        uuid, //
    );
    let billing = format!(
        "SOME_BILLING_ACCOUNT_ID={}-{}-{}",
        "0A1B2C",
        "3D4E5F",
        "6789AB", //
    );
    let oauth = format!(
        "SOME_OAUTH_CLIENT_ID={}-{}{}",
        "123456789012",
        "abcdefghijklm",
        ZRBTCHD_OAUTH_SUFFIX, //
    );

    let positives: &[&str] = &[&assigned, &in_url, &quoted, &billing, &oauth];
    for probe in positives {
        let mut hits = Vec::new();
        zrbtchd_identity_scan_text("self-proof", probe, &mut hits);
        if hits.is_empty() {
            findings.push(zrbtchx_Finding {
                file: RBTCHD_DAMNATIO_SELF.to_string(),
                line: 0,
                detail: format!(
                    "matcher missed a known identity shape: {:?}",
                    probe, //
                ),
            });
        }
    }

    let json_id = format!(
        "   \"id\": \"{}\",",
        uuid, //
    );
    let negatives: &[&str] = &[
        // A notebook cell id and a Keycloak realm entity id — document
        // bookkeeping, the only UUID binding the sweep passes over.
        &json_id,
        // A log basename: six-character digit groups, but never as a whole token.
        "hist-rbw-ts-reveille-20260709-212119-1862763-785.txt",
        // The payor regime's own validator, naming the suffix with no client id.
        "  [[ \"${RBRP_OAUTH_CLIENT_ID}\" =~ \\.apps\\.googleusercontent\\.com$ ]] \\",
        // A handbook's filename example, likewise.
        "client_secret_[id].apps.googleusercontent.com.json",
        // A git object name: forty hex characters, no group structure.
        "commit b63eba327c9d4e1a8f5b2c7d0e3a6f9b1c4d7e0a",
    ];
    for probe in negatives {
        let mut hits = Vec::new();
        zrbtchd_identity_scan_text("self-proof", probe, &mut hits);
        if !hits.is_empty() {
            findings.push(zrbtchx_Finding {
                file: RBTCHD_DAMNATIO_SELF.to_string(),
                line: 0,
                detail: format!(
                    "matcher fired on a benign line: {:?}",
                    probe, //
                ),
            });
        }
    }

    findings
}

/// This module's own source — the file a self-proof finding points at. It is NOT
/// an exemption: this source is swept like any other, and it survives the sweep
/// because it spells no identity, only shapes.
pub(crate) const RBTCHD_DAMNATIO_SELF: &str = "Tools/rbk/rbt0/src/rbtchd_damnatio.rs";

// ── Case: identity shapes ───────────────────────────────────

/// No shipping file may carry a shaped site identity. The matcher proves itself
/// first, and a matcher failure is a finding exactly as a tree failure is — so a
/// blunted checker can never report a clean tree.
fn rbtchd_identity_shapes(dir: &Path) -> rbtcee_Verdict {
    let root = match zrbtchx_root() {
        Ok(r) => r,
        Err(e) => return rbtcee_Verdict::Fail(e),
    };

    let mut findings = zrbtchd_identity_self_proof();
    let mut inventory = BTreeSet::new();

    let mut files = Vec::new();
    for sub in ZRBTCHD_IDENTITY_ROOTS {
        let path = root.join(sub);
        if path.is_dir() {
            zrbtchx_walk(&path, ZRBTCHD_IDENTITY_SKIP_DIRS, &mut files);
        }
    }
    for sub in ZRBTCHD_IDENTITY_FILES {
        let path = root.join(sub);
        if path.is_file() {
            files.push(path);
        }
    }

    for path in files {
        let rel = crate::rbtcep_platform::rbtcep_repo_rel(&root, &path);
        inventory.insert(rel.clone());
        let bytes = match std::fs::read(&path) {
            Ok(b) => b,
            Err(_) => continue,
        };
        let text = String::from_utf8_lossy(&bytes);
        zrbtchd_identity_scan_text(&rel, &text, &mut findings);
    }

    zrbtchx_report(
        dir,
        "identity",
        &findings,
        &inventory,
        "site-identity violation(s)",
    )
}

// ── The proscription, read from its one home ────────────────

/// One judged field: the regime that enrolls it, and what the delivered tree must
/// hold.
struct zrbtchd_Judgment {
    scope: String,
    var: String,
    disposition: String,
    sterile: String,
}

pub(crate) const ZRBTCHD_DISPOSITION_SITE: &str = "site";

/// Section markers in the bash reach's output.
const ZRBTCHD_MARK_ROLLS: &str = "##ROLLS";
const ZRBTCHD_MARK_PROSCRIPTION: &str = "##PROSCRIPTION";
const ZRBTCHD_MARK_HOMES: &str = "##HOMES";
const ZRBTCHD_MARK_HARDPOINTS: &str = "##HARDPOINTS";
const ZRBTDRQ_MARK_HELD: &str = "##HELD";

/// The state words of a held row: what bash found the field to be once the file
/// was sourced. The reach hands them to the value read as shell variables, so the
/// words have this one home.
const ZRBTDRQ_STATE_HOLDS: &str = "holds";
const ZRBTDRQ_STATE_UNSET: &str = "unset";
const ZRBTDRQ_STATE_UNWIREABLE: &str = "unwireable";
const ZRBTDRQ_STATE_UNSOURCED: &str = "unsourced";

/// The value read's one function, spliced into the reach after the proscription
/// kindles and before any regime kindles, and into the reader's self-proof alone.
/// Each home and each hardpoint is sourced in a child shell that holds no kindled
/// regime, so no readonly mark stands in the way of its assignments. The child
/// reads the file as the regimes read it, after the repo regime file, which a
/// vessel's paths expand from; then every judged field is unset, so a field the
/// file does not assign reads unset rather than inheriting a value. Bash, never a
/// text match, decides what the file holds. A value carrying a tab or a newline
/// cannot cross the tab-separated wire and is reported as such rather than split.
const ZRBTDRQ_HELD_ROWS: &str = r#"zrbtdrq_held_rows() {
  local -r z_file="$1"
  shift
  (
    if ! source "${RBCC_rbrr_file}"; then
      printf '%s\t\t%s\n' "${z_file}" "${z_state_unsourced}"
      exit 0
    fi
    for z_var in "$@"; do unset "${z_var}"; done
    if ! source "${z_file}"; then
      printf '%s\t\t%s\n' "${z_file}" "${z_state_unsourced}"
      exit 0
    fi
    for z_var in "$@"; do
      if test -z "${!z_var+x}"; then
        printf '%s\t%s\t%s\n' "${z_file}" "${z_var}" "${z_state_unset}"
        continue
      fi
      z_value="${!z_var}"
      case "${z_value}" in
        *$'\t'*|*$'\n'*) printf '%s\t%s\t%s\n' "${z_file}" "${z_var}" "${z_state_unwireable}" ;;
        *) printf '%s\t%s\t%s\t%s\n' "${z_file}" "${z_var}" "${z_state_holds}" "${z_value}" ;;
      esac
    done
  )
}
"#;

/// The value read's loops: every home with the site fields its scope judges, then
/// every hardpoint, each handed to the held-rows function above.
const ZRBTDRQ_HOME_LOOPS: &str = r#"for z_h in "${!z_rblm_home_file_roll[@]}"; do
  z_vars=()
  for z_j in "${!z_rblm_var_roll[@]}"; do
    test "${z_rblm_scope_roll[${z_j}]}" = "${z_rblm_home_scope_roll[${z_h}]}" || continue
    test "${z_rblm_disposition_roll[${z_j}]}" = "${RBLM_disposition_site}" || continue
    z_vars+=("${z_rblm_var_roll[${z_j}]}")
  done
  test "${#z_vars[@]}" -eq 0 || zrbtdrq_held_rows "${z_rblm_home_file_roll[${z_h}]}" "${z_vars[@]}"
done
for z_h in "${!z_rblm_hardpoint_var_roll[@]}"; do
  zrbtdrq_held_rows "${z_rblm_hardpoint_path_roll[${z_h}]}" "${z_rblm_hardpoint_var_roll[${z_h}]}"
done
"#;

/// The state words handed to the value read as shell variables, one assignment
/// per line. Ends with a newline.
fn zrbtdrq_state_words() -> String {
    format!(
        "z_state_holds='{}'\n\
         z_state_unset='{}'\n\
         z_state_unwireable='{}'\n\
         z_state_unsourced='{}'\n",
        ZRBTDRQ_STATE_HOLDS,
        ZRBTDRQ_STATE_UNSET,
        ZRBTDRQ_STATE_UNWIREABLE,
        ZRBTDRQ_STATE_UNSOURCED, //
    )
}

/// The value reader's self-proof planted files: one in a regime home's shape, a
/// bare assignment, and one in a hardpoint's, a readonly quoted assignment. The
/// names and values are synthetic and carry no identity of any shape.
const ZRBTDRQ_PLANT_REGIME_FILE: &str = "zqplant-regime.env";
const ZRBTDRQ_PLANT_HARDPOINT_FILE: &str = "zqplant-hardpoint.sh";
const ZRBTDRQ_PLANT_REPO_FILE: &str = "zqplant-repo.env";
const ZRBTDRQ_PLANT_REGIME_VAR: &str = "ZQPLANT_SITE_FIELD";
const ZRBTDRQ_PLANT_REGIME_VALUE: &str = "zqregimeplant";
const ZRBTDRQ_PLANT_HARDPOINT_VAR: &str = "ZQPLANT_HARDPOINT";
const ZRBTDRQ_PLANT_HARDPOINT_VALUE: &str = "zqhardpointplant";

/// The trace prefix of the self-proof's bash run.
pub(crate) const ZRBTDRQ_VALUE_SELF_TRACE: &str = "zqreader-assay";

/// A self-proof finding: it points at this module's own source.
fn zrbtdrq_self_finding(detail: String) -> zrbtchx_Finding {
    zrbtchx_Finding {
        file: RBTCHD_DAMNATIO_SELF.to_string(),
        line: 0,
        detail,
    }
}

/// The value reader's self-proof, run before its verdict is trusted wherever the
/// value read runs. Two files are planted, each in one of the shapes the read
/// meets — a regime line and a readonly hardpoint line — and the held-rows
/// function the reach splices is called over each. Each must come back holding
/// its planted value; anything else is a finding against this module, so a
/// reader gone blind can never report a sterile tree.
fn zrbtdrq_value_self_proof(dir: &Path) -> Vec<zrbtchx_Finding> {
    let mut findings = Vec::new();

    let regime = dir.join(ZRBTDRQ_PLANT_REGIME_FILE);
    let hardpoint = dir.join(ZRBTDRQ_PLANT_HARDPOINT_FILE);
    let repo = dir.join(ZRBTDRQ_PLANT_REPO_FILE);
    let plants = [
        (
            &regime,
            format!(
                "{}={}\n",
                ZRBTDRQ_PLANT_REGIME_VAR,
                ZRBTDRQ_PLANT_REGIME_VALUE, //
            ),
        ),
        (
            &hardpoint,
            format!(
                "readonly {}=\"{}\"\n",
                ZRBTDRQ_PLANT_HARDPOINT_VAR,
                ZRBTDRQ_PLANT_HARDPOINT_VALUE, //
            ),
        ),
        (&repo, String::new()),
    ];
    for (path, body) in &plants {
        if let Err(e) = std::fs::write(path, body) {
            findings.push(zrbtdrq_self_finding(format!(
                "value reader self-proof cannot plant {}: {}",
                path.display(),
                e, //
            )));
            return findings;
        }
    }

    let regime_p = crate::rbtcep_platform::rbtcep_native_to_posix(&regime);
    let hardpoint_p = crate::rbtcep_platform::rbtcep_native_to_posix(&hardpoint);
    let script = format!(
        "set -euo pipefail\n\
         {states}\
         RBCC_rbrr_file='{repo}'\n\
         {held_rows}\
         zrbtdrq_held_rows '{regime}' '{regime_var}'\n\
         zrbtdrq_held_rows '{hardpoint}' '{hardpoint_var}'\n",
        states = zrbtdrq_state_words(),
        repo = crate::rbtcep_platform::rbtcep_native_to_posix(&repo),
        held_rows = ZRBTDRQ_HELD_ROWS,
        regime = regime_p,
        regime_var = ZRBTDRQ_PLANT_REGIME_VAR,
        hardpoint = hardpoint_p,
        hardpoint_var = ZRBTDRQ_PLANT_HARDPOINT_VAR, //
    );
    let stdout = match rbtchf_run_bash(dir, &script, dir, ZRBTDRQ_VALUE_SELF_TRACE) {
        Ok((0, stdout, _)) => stdout,
        Ok((code, _, stderr)) => {
            findings.push(zrbtdrq_self_finding(format!(
                "value reader self-proof exited {}: {}",
                code,
                stderr.trim(), //
            )));
            return findings;
        }
        Err(e) => {
            findings.push(zrbtdrq_self_finding(format!(
                "value reader self-proof could not run: {}",
                e, //
            )));
            return findings;
        }
    };

    let expected = [
        (
            &regime_p,
            ZRBTDRQ_PLANT_REGIME_VAR,
            ZRBTDRQ_PLANT_REGIME_VALUE, //
        ),
        (
            &hardpoint_p,
            ZRBTDRQ_PLANT_HARDPOINT_VAR,
            ZRBTDRQ_PLANT_HARDPOINT_VALUE, //
        ),
    ];
    for (file, var, value) in expected {
        let held = stdout.lines().any(|line| {
            let fields: Vec<&str> = line.split('\t').collect();
            fields.len() == 4
                && fields[0] == file.as_str()
                && fields[1] == var
                && fields[2] == ZRBTDRQ_STATE_HOLDS
                && fields[3] == value
        });
        if !held {
            findings.push(zrbtdrq_self_finding(format!(
                "value reader missed a planted value: {} in {} should hold {:?}",
                var,
                file,
                value, //
            )));
        }
    }
    findings
}

/// What bash found one field to hold.
enum zrbtdrq_Held {
    Set(String),
    Unset,
    Unwireable,
}

/// What the bash reach hands back: the live enrollment rolls, the proscription
/// that judges them, the regime files those judgments apply to, the hardpoint
/// constants no roll can reach, and the value each of those files holds for each
/// field judged against it, keyed by file and field.
struct zrbtchd_Reach {
    rolls: Vec<(String, String)>,
    proscription: Vec<zrbtchd_Judgment>,
    homes: Vec<(String, String)>,
    hardpoints: Vec<(String, String, String)>,
    held: BTreeMap<(String, String), zrbtdrq_Held>,
    unsourced: BTreeSet<String>,
}

/// Reach into bash for everything that must not be a second copy in Rust.
///
/// The enrollment rolls are the LIVE ones — buv's parallel arrays, populated by
/// the very `buv_*_enroll` calls the regime modules make at kindle. Nothing here
/// re-parses a regime source, so no static grep can drift from what the system
/// actually enrolls. Kindling needs each regime's values in the environment, so
/// the tree's own regime files are sourced first; RBRO alone is fed a probe store,
/// because its file lives outside the repository by design and the fixture must
/// not require the operator's secrets to run. RBRO's kindle sources its store
/// from rbdc's kindle constant, which no rbdc kindle sets here, so the reach
/// places the probe store's path there by prefix assignment.
///
/// The proscription, the scope-to-file mapping and the hardpoints are read back
/// from the lustration module — the same table the transform writes from, so the
/// judgment the fixture enforces and the judgment the verb applies cannot drift.
///
/// The reach takes one of two shapes, since its two cases ask different things of
/// the tree. Kindling the regimes reads the live rolls, which the completeness
/// case needs; it also validates the tree, so a planted or malformed value stops
/// it before anything is judged. The value case therefore takes the other shape:
/// no regime kindles, and the values the homes and hardpoints hold are read by
/// bash sourcing each file, so the case compares what bash would hold, never a
/// line shape, and names every field it finds unsanctioned.
///
/// Two roots, which coincide on every tree save a scratch copy: the kit is
/// sourced from `kit_root`, and the child starts in `homes_root`, where the
/// homes and the hardpoints resolve, each named relative to the tree it judges.
fn zrbtchd_reach(
    kit_root: &Path,
    homes_root: &Path,
    dir: &Path,
    kindle_regimes: bool,
) -> Result<zrbtchd_Reach, String> {
    let buv = crate::rbtcep_platform::rbtcep_native_to_posix(&kit_root.join(RBTCHF_BUV_VALIDATION));
    let rbk = crate::rbtcep_platform::rbtcep_native_to_posix(&kit_root.join(RBTCHF_RBK_ROOT));
    let moorings = crate::rbtgec_consts::RBTGEC_MOORINGS_DIR;
    // The rbrf and rbrn kindles name their temp paths off BURD_TEMP_DIR, which
    // no dispatch supplies here, so the case's own scratch directory stands in.
    let dir_p = crate::rbtcep_platform::rbtcep_native_to_posix(dir);
    let rbro_probe = dir.join("rbro-probe.env");
    std::fs::write(
        &rbro_probe,
        "RBRO_zSECRET_CLIENT_SECRET=probe\nRBRO_zSECRET_REFRESH_TOKEN=probe\n",
    )
    .map_err(|e| {
        format!(
            "failed to write the RBRO probe store: {}",
            e, //
        )
    })?;
    let rbro_probe_p = crate::rbtcep_platform::rbtcep_native_to_posix(&rbro_probe);

    let prologue = format!(
        "set -euo pipefail\n\
         export BURD_TEMP_DIR='{dir_p}'\n\
         source '{buv}'\n\
         source '{rbk}/rbc0/rbcc_constants.sh'\n\
         source '{rbk}/rbl0/rblm_proscription.sh'\n\
         source '{rbk}/rbr0/rbrr_regime.sh'\n\
         source '{rbk}/rbr0/rbrd_regime.sh'\n\
         source '{rbk}/rbr0/rbrp_regime.sh'\n\
         source '{rbk}/rbr0/rbrw_regime.sh'\n\
         source '{rbk}/rbr0/rbrf_regime.sh'\n\
         source '{rbk}/rbr0/rbro_regime.sh'\n\
         source '{rbk}/rbr0/rbrv_regime.sh'\n\
         source '{rbk}/rbr0/rbrn_regime.sh'\n\
         zbuv_kindle\n\
         zrblm_kindle\n\
         echo '{mark_proscription}'\n\
         rblm_emit_proscription\n\
         echo '{mark_homes}'\n\
         rblm_emit_homes\n\
         echo '{mark_hardpoints}'\n\
         rblm_emit_hardpoints\n",
        dir_p = dir_p,
        buv = buv,
        rbk = rbk,
        mark_proscription = ZRBTCHD_MARK_PROSCRIPTION,
        mark_homes = ZRBTCHD_MARK_HOMES,
        mark_hardpoints = ZRBTCHD_MARK_HARDPOINTS, //
    );
    let held = format!(
        "{states}\
         echo '{mark_held}'\n\
         {held_rows}\
         {home_loops}",
        states = zrbtdrq_state_words(),
        mark_held = ZRBTDRQ_MARK_HELD,
        held_rows = ZRBTDRQ_HELD_ROWS,
        home_loops = ZRBTDRQ_HOME_LOOPS, //
    );
    let rolls = format!(
        "source '{moorings}/rbrr.env'\n\
         zrbrr_kindle\n\
         source '{moorings}/rbrd.env'\n\
         zrbrd_kindle\n\
         source '{moorings}/rbrp.env'\n\
         zrbrp_kindle\n\
         source '{moorings}/rbrw.env'\n\
         zrbrw_kindle\n\
         source \"{moorings}/rbmf_foedera/${{RBRR_ACTIVE_FOEDUS}}/rbrf.env\"\n\
         zrbrf_kindle\n\
         RBDC_PAYOR_RBRO_FILE='{rbro_probe_p}' zrbro_kindle\n\
         for z_probe in {moorings}/rbmv_vessels/*/rbrv.env; do source \"${{z_probe}}\"; break; done\n\
         zrbrv_kindle\n\
         for z_probe in {moorings}/*/rbrn.env; do source \"${{z_probe}}\"; break; done\n\
         zrbrn_kindle\n\
         echo '{mark_rolls}'\n\
         for z_i in \"${{!z_buv_scope_roll[@]}}\"; do \
           printf '%s\\t%s\\n' \"${{z_buv_scope_roll[$z_i]}}\" \"${{z_buv_varname_roll[$z_i]}}\"; done\n",
        rbro_probe_p = rbro_probe_p,
        moorings = moorings,
        mark_rolls = ZRBTCHD_MARK_ROLLS, //
    );
    let script = format!(
        "{}{}",
        prologue,
        if kindle_regimes { rolls } else { held }, //
    );

    let stdout = match rbtchf_run_bash(homes_root, &script, dir, "damnatio-reach")? {
        (0, stdout, _) => stdout,
        (code, _, stderr) => {
            return Err(format!(
                "regime reach failed (exit {}): {}",
                code,
                stderr.trim(), //
            ));
        }
    };

    let mut reach = zrbtchd_Reach {
        rolls: Vec::new(),
        proscription: Vec::new(),
        homes: Vec::new(),
        hardpoints: Vec::new(),
        held: BTreeMap::new(),
        unsourced: BTreeSet::new(),
    };
    let mut section = "";

    for line in stdout.lines() {
        match line {
            ZRBTCHD_MARK_ROLLS
            | ZRBTCHD_MARK_PROSCRIPTION
            | ZRBTCHD_MARK_HOMES
            | ZRBTCHD_MARK_HARDPOINTS
            | ZRBTDRQ_MARK_HELD => {
                section = line;
                continue;
            }
            _ => {}
        }
        if line.is_empty() {
            continue;
        }
        let fields: Vec<&str> = line.split('\t').collect();
        match section {
            ZRBTCHD_MARK_ROLLS if fields.len() >= 2 => {
                reach
                    .rolls
                    .push((fields[0].to_string(), fields[1].to_string()));
            }
            ZRBTCHD_MARK_PROSCRIPTION if fields.len() >= 3 => {
                reach.proscription.push(zrbtchd_Judgment {
                    scope: fields[0].to_string(),
                    var: fields[1].to_string(),
                    disposition: fields[2].to_string(),
                    sterile: fields.get(3).unwrap_or(&"").to_string(),
                });
            }
            ZRBTCHD_MARK_HOMES if fields.len() >= 2 => {
                reach
                    .homes
                    .push((fields[0].to_string(), fields[1].to_string()));
            }
            ZRBTCHD_MARK_HARDPOINTS if fields.len() >= 3 => {
                reach.hardpoints.push((
                    fields[0].to_string(),
                    fields[1].to_string(),
                    fields[2].to_string(),
                ));
            }
            ZRBTDRQ_MARK_HELD if fields.len() >= 3 => {
                let held = match fields[2] {
                    ZRBTDRQ_STATE_HOLDS => {
                        zrbtdrq_Held::Set(fields.get(3).unwrap_or(&"").to_string())
                    }
                    ZRBTDRQ_STATE_UNSET => zrbtdrq_Held::Unset,
                    ZRBTDRQ_STATE_UNWIREABLE => zrbtdrq_Held::Unwireable,
                    ZRBTDRQ_STATE_UNSOURCED => {
                        reach.unsourced.insert(fields[0].to_string());
                        continue;
                    }
                    other => {
                        return Err(format!(
                            "the value read printed an unknown state '{}': {}",
                            other,
                            line, //
                        ));
                    }
                };
                reach
                    .held
                    .insert((fields[0].to_string(), fields[1].to_string()), held);
            }
            _ => {}
        }
    }

    if kindle_regimes && reach.rolls.is_empty() {
        return Err("the enrollment rolls came back empty — the reach kindled nothing".to_string());
    }
    if reach.proscription.is_empty() {
        return Err("the proscription came back empty — the reach read nothing".to_string());
    }

    Ok(reach)
}

// ── Case: proscribed values ─────────────────────────────────

/// A finding for a field the value read could not judge: a file bash could not
/// source, a value the wire could not carry, or a row the read never printed.
/// None of these is passed over — an unjudged field is not a sterile one.
fn zrbtdrq_unjudged(reach: &zrbtchd_Reach, file: &str, var: &str) -> Option<zrbtchx_Finding> {
    let detail = if reach.unsourced.contains(file) {
        format!(
            "{} cannot be judged — bash could not source the file",
            var, //
        )
    } else {
        match reach.held.get(&(file.to_string(), var.to_string())) {
            Some(zrbtdrq_Held::Unwireable) => {
                format!(
                    "{} holds a value carrying a tab or a newline, which cannot be judged",
                    var, //
                )
            }
            Some(_) => return None,
            None => format!(
                "{} cannot be judged — the value read printed nothing for it",
                var, //
            ),
        }
    };
    Some(zrbtchx_Finding {
        file: file.to_string(),
        line: 0,
        detail,
    })
}

/// Every site-scoped field, in every instance of its regime, must hold its sterile
/// value — and so must every hardpoint constant. This is the net for identity that
/// has no shape: a workforce pool id, a project id, an org number are opaque
/// tokens no sweep can recognize, and this case is the only thing standing between
/// them and the upstream.
///
/// The value judged is the one bash holds after sourcing the file, read in the
/// reach; this case reads no file text. A field a home does not assign is not an
/// error — an annex vessel carries no graft image, a conjure vessel no annex image —
/// while a hardpoint that is not assigned is.
///
/// The value reader proves itself first, its findings leading the case's, so a
/// blind reader can never report a sterile tree.
fn rbtchd_proscribed_values(dir: &Path) -> rbtcee_Verdict {
    let root = match zrbtchx_root() {
        Ok(r) => r,
        Err(e) => return rbtcee_Verdict::Fail(e),
    };
    zrbtdrq_proscribed_verdict(&root, &root, dir)
}

/// The detail a site field holding an unsanctioned value is named with, after the
/// field's own name.
pub(crate) const ZRBTDRQ_DETAIL_UNSANCTIONED: &str =
    "is site-scoped and holds a value the proscription did not sanction";

/// The value case's verdict over a tree whose homes stand under `homes_root`,
/// the kit sourced from `kit_root`: the findings reported to the case's traces.
pub(crate) fn zrbtdrq_proscribed_verdict(
    kit_root: &Path,
    homes_root: &Path,
    dir: &Path,
) -> rbtcee_Verdict {
    match zrbtdrq_proscribed_findings(kit_root, homes_root, dir) {
        Ok((findings, inventory)) => zrbtchx_report(
            dir,
            "proscribed",
            &findings,
            &inventory,
            "unsterilized site value(s)",
        ),
        Err(e) => rbtcee_Verdict::Fail(e),
    }
}

/// The value case's findings and inventory over a tree whose homes stand under
/// `homes_root`, the kit sourced from `kit_root`, the reader's self-proof leading.
pub(crate) fn zrbtdrq_proscribed_findings(
    kit_root: &Path,
    homes_root: &Path,
    dir: &Path,
) -> Result<(Vec<zrbtchx_Finding>, BTreeSet<String>), String> {
    let mut findings = zrbtdrq_value_self_proof(dir);
    let reach = zrbtchd_reach(kit_root, homes_root, dir, false)?;
    let mut inventory = BTreeSet::new();

    for judgment in &reach.proscription {
        if judgment.disposition != ZRBTCHD_DISPOSITION_SITE {
            continue;
        }
        for (scope, home) in &reach.homes {
            if *scope != judgment.scope {
                continue;
            }
            if let Some(finding) = zrbtdrq_unjudged(&reach, home, &judgment.var) {
                findings.push(finding);
                continue;
            }
            let held = match reach.held.get(&(home.clone(), judgment.var.clone())) {
                Some(zrbtdrq_Held::Set(v)) => v,
                _ => continue,
            };
            inventory.insert(format!(
                "{}\t{}\t{:?}",
                home,
                judgment.var,
                held, //
            ));
            if *held != judgment.sterile {
                findings.push(zrbtchx_Finding {
                    file: home.clone(),
                    line: 0,
                    detail: format!(
                        "{} {}",
                        judgment.var,
                        ZRBTDRQ_DETAIL_UNSANCTIONED, //
                    ),
                });
            }
        }
    }

    for (path, var, sterile) in &reach.hardpoints {
        if let Some(finding) = zrbtdrq_unjudged(&reach, path, var) {
            findings.push(finding);
            continue;
        }
        let held = match reach.held.get(&(path.clone(), var.clone())) {
            Some(zrbtdrq_Held::Set(v)) => v,
            _ => {
                findings.push(zrbtchx_Finding {
                    file: path.clone(),
                    line: 0,
                    detail: format!(
                        "hardpoint {} is absent — the proscription names a home that moved",
                        var, //
                    ),
                });
                continue;
            }
        };
        inventory.insert(format!(
            "{}\t{}\t{:?}",
            path,
            var,
            held, //
        ));
        if held != sterile {
            findings.push(zrbtchx_Finding {
                file: path.clone(),
                line: 0,
                detail: format!(
                    "hardpoint {} still holds site identity",
                    var, //
                ),
            });
        }
    }

    Ok((findings, inventory))
}

// ── Case: proscription completeness ─────────────────────────

/// Every enrolled regime field must be judged, and every judgment must name an
/// enrolled field. The first direction is the one that matters: a field enrolled
/// tomorrow is site-scoped or common by nobody's decision until someone makes it,
/// and until then this reddens rather than shipping the field unexamined. The
/// second direction keeps the table from rotting: a judgment naming a field that
/// no longer exists is a row nobody has read in a long time.
///
/// The enrolled set is the LIVE roll, never a hand list and never a grep of the
/// regime sources — which is why this case caught three nameplate fields the
/// author's own reading of those sources had missed.
fn rbtchd_proscription_complete(dir: &Path) -> rbtcee_Verdict {
    let root = match zrbtchx_root() {
        Ok(r) => r,
        Err(e) => return rbtcee_Verdict::Fail(e),
    };
    let reach = match zrbtchd_reach(&root, &root, dir, true) {
        Ok(r) => r,
        Err(e) => return rbtcee_Verdict::Fail(e),
    };

    let mut findings = Vec::new();
    let mut inventory = BTreeSet::new();

    let mut judged: BTreeMap<(String, String), String> = BTreeMap::new();
    for judgment in &reach.proscription {
        let key = (judgment.scope.clone(), judgment.var.clone());
        if judged.insert(key, judgment.disposition.clone()).is_some() {
            findings.push(zrbtchx_Finding {
                file: ZRBTCHD_PROSCRIPTION_HOME.to_string(),
                line: 0,
                detail: format!(
                    "{} is judged twice",
                    judgment.var, //
                ),
            });
        }
    }

    let mut enrolled = BTreeSet::new();
    for (scope, var) in &reach.rolls {
        enrolled.insert((scope.clone(), var.clone()));
        match judged.get(&(scope.clone(), var.clone())) {
            Some(disposition) => {
                inventory.insert(format!(
                    "{}\t{}\t{}",
                    scope,
                    var,
                    disposition, //
                ));
            }
            None => findings.push(zrbtchx_Finding {
                file: ZRBTCHD_PROSCRIPTION_HOME.to_string(),
                line: 0,
                detail: format!(
                    "{} is enrolled in {} but unjudged — declare it site-scoped or common",
                    var,
                    scope, //
                ),
            }),
        }
    }

    for (scope, var) in judged.keys() {
        if !enrolled.contains(&(scope.clone(), var.clone())) {
            findings.push(zrbtchx_Finding {
                file: ZRBTCHD_PROSCRIPTION_HOME.to_string(),
                line: 0,
                detail: format!(
                    "{} is judged but no longer enrolled in {}",
                    var,
                    scope, //
                ),
            });
        }
    }

    zrbtchx_report(
        dir,
        "completeness",
        &findings,
        &inventory,
        "unjudged or stale field(s)",
    )
}

/// The proscription's one home — the file a completeness finding points at.
pub(crate) const ZRBTCHD_PROSCRIPTION_HOME: &str = "Tools/rbk/rbl0/rblm_proscription.sh";

// ── Cases and fixture ───────────────────────────────────────

pub static RBTCHD_CASES_DAMNATIO: &[rbtcee_Case] = &[
    rbtcee_case!(rbtchd_identity_shapes),
    rbtcee_case!(rbtchd_proscribed_values),
    rbtcee_case!(rbtchd_proscription_complete), //
];

pub static RBTCHD_FIXTURE_DAMNATIO: rbtcee_Fixture = rbtcee_Fixture {
    name: RBTCEM_FIXTURE_DAMNATIO,
    disposition: rbtcee_Disposition::Independent,
    setup: None,
    teardown: None,
    cases: RBTCHD_CASES_DAMNATIO,
    credless: true,
    tariff: rbtcee_Tariff {
        min_secs: None,
        max_secs: None,
        invocations: Some(0),
    },
};
