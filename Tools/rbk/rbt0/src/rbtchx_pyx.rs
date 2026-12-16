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
// RBTDRQ — pyx: the release-hygiene tree-invariant fixture.
//
// The Trial of the Pyx is the ceremonial assay in which sample coins are drawn
// from a sealed box and tested for purity before the coinage is let out. This
// fixture is that trial for a release candidate: the checks a maintainer would
// otherwise perform by hand before letting a tree out to the upstream, run as
// standing reveille cases so the tree is continuously fit to cut. Sibling of the
// cupel fixture in both asterism and method — cupellation is the assay performed
// in the trial itself — and in the pattern of a hand-curated allowlist as the
// single source of truth.
//
// Every case here is a DETERMINISTIC TREE-INVARIANT: same tree, same verdict.
// The fixture reads committed files only. It runs no tool, opens no socket,
// consults no live service. That is what admits it to reveille (credless, no
// external dependency) and what lets the release ceremony re-run it on the
// STRIPPED candidate tree, where the non-shipping specs and kits are gone. Every
// corpus root below is therefore existence-tolerant: a root absent from the
// stripped tree is skipped, not failed.
//
// The known-vulnerability advisory audit is deliberately NOT here. Its verdict
// moves with a live advisory database while the tree stands still, so it is not
// a tree-invariant and cannot be a fixture without making reveille's greenness a
// function of the network. It remains a ceremony step, owned by the operator at
// cut time.
//
// The crate-license case reads Cargo.lock, NOT `cargo metadata`. Resolving the
// dependency graph pulls manifests for every target platform, including the
// Windows- and Redox-only crates a macOS or Linux build never fetches; offline
// it fails outright, and `--filter-platform` makes the verdict a function of the
// host rather than the tree. Cargo.lock is a committed file naming the exact
// resolved graph on every platform at once, so the check becomes a pure
// tree-invariant reading with no external tool at all.
//
// Checker proves itself (the rbtchn_conformance precedent).
// The secret-shape matcher is exercised against known in-memory positives and
// negatives before its verdict on the live tree is trusted, as are the .adoc and
// em-dash checks, and the license allowlist is proved internally consistent — every vetted expression drawn from
// the approved set — so a typo in the table cannot quietly widen it. No case
// plants a real violation in the repo.

use std::collections::BTreeSet;
use std::path::{
    Path,
    PathBuf, //
};

use crate::rbtcee_case;
use crate::rbtcee_engine::{
    rbtcee_Case,
    rbtcee_Disposition,
    rbtcee_Fixture,
    rbtcee_Tariff,
    rbtcee_Verdict, //
};
use crate::rbtcem_manifest::RBTCEM_FIXTURE_PYX;

// ── Crate-license allowlist ─────────────────────────────────

/// Repo-relative lockfile naming the exact resolved dependency graph of the one
/// Rust crate that ships in the consumer release. The other crates under Tools/
/// are stripped from the candidate, so their graphs are not release surface.
pub(crate) const ZRBTCHX_LOCKFILE: &str = "Tools/rbk/rbt0/Cargo.lock";

/// SPDX expressions vetted as acceptable for a dependency of an Apache-2.0
/// release. Every expression admits at least one permissive license under which
/// the dependency may be taken; none is copyleft, and none imposes a term the
/// Apache-2.0 distribution cannot satisfy. An expression absent from this set is
/// a deliberate rejection: adding one is an operator act, not a maintenance
/// chore, because it widens what may enter the release.
///
/// Exact-string membership, not SPDX parsing. Two expressions naming the same
/// disjunction in different order ("MIT OR Apache-2.0" versus "Apache-2.0 OR
/// MIT") are distinct entries here on purpose — a parser would be a second
/// source of truth about license meaning, and its bugs would silently admit what
/// this set exists to gate. The cost is a few near-duplicate rows.
pub(crate) const ZRBTCHX_ALLOWED_LICENSES: &[&str] = &[
    "(MIT OR Apache-2.0) AND Unicode-3.0",
    "0BSD OR MIT OR Apache-2.0",
    "Apache-2.0",
    "Apache-2.0 OR MIT",
    "Apache-2.0 WITH LLVM-exception OR Apache-2.0 OR MIT",
    "BSD-2-Clause OR Apache-2.0 OR MIT",
    "BSD-3-Clause OR Apache-2.0",
    "BSL-1.0",
    "MIT",
    "MIT OR Apache-2.0",
    "MIT OR Apache-2.0 OR Zlib",
    "MIT OR Zlib OR Apache-2.0",
    "MIT/Apache-2.0",
    "Unlicense OR MIT",
    "Zlib OR Apache-2.0 OR MIT", //
];

/// Every crate the lockfile draws from a registry (or any other source), with
/// the SPDX expression vetted for it. The lock's sourced package set must be a subset of these
/// names: a crate absent here has never been license-vetted, and the case fails
/// until an operator vets it and adds the row. A crate the lock resolves with no
/// source is a path dependency — this project's own root crate among them — and
/// takes no row: a path dependency is first-party by construction in this
/// estate, because the parcel is the one road a path crate arrives by and
/// nothing is vendored.
///
/// Keyed by crate NAME, not name+version. A version bump does not redden the
/// fixture; only a NEW dependency does. The residual risk this accepts is
/// relicensing — an existing crate changing its terms under a version bump —
/// judged rare against the certainty that a version-keyed table would redden on
/// every routine bump and be rubber-stamped, which is worse than not having it.
/// The vetted expression on each row is the license as declared by that crate's
/// manifest at vetting time.
pub(crate) const ZRBTCHX_CRATE_LICENSES: &[(&str, &str)] = &[
    ("adler2", "0BSD OR MIT OR Apache-2.0"),
    ("arboard", "MIT OR Apache-2.0"),
    ("autocfg", "Apache-2.0 OR MIT"),
    ("bitflags", "MIT OR Apache-2.0"),
    ("block-buffer", "MIT OR Apache-2.0"),
    ("bytemuck", "Zlib OR Apache-2.0 OR MIT"),
    ("byteorder", "Unlicense OR MIT"),
    ("byteorder-lite", "Unlicense OR MIT"),
    ("bytes", "MIT"),
    ("cfg-if", "MIT OR Apache-2.0"),
    ("clipboard-win", "BSL-1.0"),
    ("cpufeatures", "MIT OR Apache-2.0"),
    ("crc32fast", "MIT OR Apache-2.0"),
    ("crunchy", "MIT"),
    ("crypto-common", "MIT OR Apache-2.0"),
    ("data-encoding", "MIT"),
    ("digest", "MIT OR Apache-2.0"),
    ("dispatch2", "Zlib OR Apache-2.0 OR MIT"),
    ("errno", "MIT OR Apache-2.0"),
    ("error-code", "BSL-1.0"),
    ("fax", "MIT"),
    ("fdeflate", "MIT OR Apache-2.0"),
    ("flate2", "MIT OR Apache-2.0"),
    ("generic-array", "MIT"),
    ("gethostname", "Apache-2.0"),
    ("getrandom", "MIT OR Apache-2.0"),
    ("half", "MIT OR Apache-2.0"),
    ("http", "MIT OR Apache-2.0"),
    ("httparse", "MIT OR Apache-2.0"),
    ("image", "MIT OR Apache-2.0"),
    ("itoa", "MIT OR Apache-2.0"),
    ("libc", "MIT OR Apache-2.0"),
    (
        "linux-raw-sys",
        "Apache-2.0 WITH LLVM-exception OR Apache-2.0 OR MIT",
    ),
    ("lock_api", "MIT OR Apache-2.0"),
    ("log", "MIT OR Apache-2.0"),
    ("miniz_oxide", "MIT OR Zlib OR Apache-2.0"),
    ("moxcms", "BSD-3-Clause OR Apache-2.0"),
    ("num-traits", "MIT OR Apache-2.0"),
    ("objc2", "MIT"),
    ("objc2-app-kit", "Zlib OR Apache-2.0 OR MIT"),
    ("objc2-core-foundation", "Zlib OR Apache-2.0 OR MIT"),
    ("objc2-core-graphics", "Zlib OR Apache-2.0 OR MIT"),
    ("objc2-encode", "MIT"),
    ("objc2-foundation", "MIT"),
    ("objc2-io-surface", "Zlib OR Apache-2.0 OR MIT"),
    ("parking_lot", "MIT OR Apache-2.0"),
    ("parking_lot_core", "MIT OR Apache-2.0"),
    ("percent-encoding", "MIT OR Apache-2.0"),
    ("png", "MIT OR Apache-2.0"),
    ("ppv-lite86", "MIT OR Apache-2.0"),
    ("proc-macro2", "MIT OR Apache-2.0"),
    ("pxfm", "BSD-3-Clause OR Apache-2.0"),
    ("quick-error", "MIT/Apache-2.0"),
    ("quote", "MIT OR Apache-2.0"),
    ("rand", "MIT OR Apache-2.0"),
    ("rand_chacha", "MIT OR Apache-2.0"),
    ("rand_core", "MIT OR Apache-2.0"),
    ("redox_syscall", "MIT"),
    (
        "rustix",
        "Apache-2.0 WITH LLVM-exception OR Apache-2.0 OR MIT",
    ),
    ("scopeguard", "MIT OR Apache-2.0"),
    ("sha1", "MIT OR Apache-2.0"),
    ("simd-adler32", "MIT"),
    ("smallvec", "MIT OR Apache-2.0"),
    ("syn", "MIT OR Apache-2.0"),
    ("thiserror", "MIT OR Apache-2.0"),
    ("thiserror-impl", "MIT OR Apache-2.0"),
    ("tiff", "MIT"),
    ("tungstenite", "MIT OR Apache-2.0"),
    ("typenum", "MIT OR Apache-2.0"),
    ("unicode-ident", "(MIT OR Apache-2.0) AND Unicode-3.0"),
    ("utf-8", "MIT OR Apache-2.0"),
    ("version_check", "MIT/Apache-2.0"),
    (
        "wasi",
        "Apache-2.0 WITH LLVM-exception OR Apache-2.0 OR MIT",
    ),
    ("weezl", "MIT OR Apache-2.0"),
    ("windows-link", "MIT OR Apache-2.0"),
    ("windows-sys", "MIT OR Apache-2.0"),
    ("windows-targets", "MIT OR Apache-2.0"),
    ("windows_aarch64_gnullvm", "MIT OR Apache-2.0"),
    ("windows_aarch64_msvc", "MIT OR Apache-2.0"),
    ("windows_i686_gnu", "MIT OR Apache-2.0"),
    ("windows_i686_gnullvm", "MIT OR Apache-2.0"),
    ("windows_i686_msvc", "MIT OR Apache-2.0"),
    ("windows_x86_64_gnu", "MIT OR Apache-2.0"),
    ("windows_x86_64_gnullvm", "MIT OR Apache-2.0"),
    ("windows_x86_64_msvc", "MIT OR Apache-2.0"),
    ("x11rb", "MIT OR Apache-2.0"),
    ("x11rb-protocol", "MIT OR Apache-2.0"),
    ("zerocopy", "BSD-2-Clause OR Apache-2.0 OR MIT"),
    ("zerocopy-derive", "BSD-2-Clause OR Apache-2.0 OR MIT"),
    ("zune-core", "MIT OR Apache-2.0 OR Zlib"),
    ("zune-jpeg", "MIT OR Apache-2.0 OR Zlib"), //
];

// ── Root LICENSE ────────────────────────────────────────────

/// Repo-relative path of the license the distribution is made under.
pub(crate) const ZRBTCHX_LICENSE_FILE: &str = "LICENSE";

/// Phrases the root LICENSE must carry. A LICENSE file that exists but names
/// some other license is the failure this looks for — an empty or truncated file
/// passes a mere existence check and ships a distribution with no terms.
pub(crate) const ZRBTCHX_LICENSE_PHRASES: &[&str] = &[
    "Apache License",
    "Version 2.0", //
];

// ── Secret-shape scan ───────────────────────────────────────

/// Repo-relative roots walked for secret shapes — the trees that ship to a
/// consumer, and `vov_veiled`, which does not. The veiled tree rides here on
/// the operator's ruling: it reaches no consumer, but a credential committed
/// there is still a credential in this repository's history, so this is the one
/// hygiene walk that follows the tree out of the kit to the root. Each root is
/// existence-tolerant, so a tree carrying no veiled half walks nothing. `Study/`
/// and `Memos/` are absent because they never ship and carry no such ruling, and
/// `rbmm_moorings/` is here because the operator's regime and vessel context
/// files are exactly where a credential would land by accident.
pub(crate) const ZRBTCHX_SECRET_ROOTS: &[&str] = &[
    "Tools/buk",
    "Tools/rbk",
    "tt",
    "rbmm_moorings",
    "vov_veiled", //
];

/// Repo-relative single files added to the secret-scan corpus alongside the
/// roots above — the consumer-facing documents at the repo root.
pub(crate) const ZRBTCHX_SECRET_FILES: &[&str] = &[
    "README.md",
    "RELEASE.md", //
];

/// This module's own source. Named as a constant because it is both an exempt
/// path below and the file a table-consistency finding points at.
pub(crate) const ZRBTCHX_SELF_EXEMPT: &str = "Tools/rbk/rbt0/src/rbtchx_pyx.rs";

/// Repo-relative paths exempt from the secret-shape scan, each with the reason
/// it is exempt. An exemption is an OPERATOR ACT, not a maintenance chore: every
/// row here is a place the scan has been told to stay silent, so a row added to
/// quiet a finding rather than to record a judgment is how this check dies. The
/// list is exact-path, never a prefix — a directory exemption would silently
/// cover files that do not yet exist.
pub(crate) const ZRBTCHX_EXEMPT: &[(&str, &str)] = &[
    // The shape table necessarily spells the prefixes it hunts for, and the PEM
    // shape is a bare literal that matches itself. Safe precisely because the
    // matcher is proved against in-memory positives and negatives in its own
    // case: the live-tree verdict rests on a matcher checked elsewhere, not on a
    // file that excuses itself.
    (
        ZRBTCHX_SELF_EXEMPT,
        "the shape table spells the shapes it hunts",
    ),
    // Caged test scaffolding, committed deliberately (993985c91). This key signs
    // RFC 7523 assertions to the fdkyclk Keycloak realm, whose baked
    // publicKeySignatureVerifier is this key's public half. It grants authority
    // over nothing but an ephemeral local container, and the realm cannot be
    // exercised without it. A real credential never belongs beside it.
    (
        "rbmm_moorings/rben_fdkyclk/fdkyclk-asserter-key.pem",
        "caged asserter key for the local Keycloak test realm; no live authority",
    ), //
];

/// Directory basenames skipped by the secret-shape walk. Build output is
/// untracked, never ships, and holds enough compiled bytes that walking it turns
/// a sub-second fixture into a multi-minute one.
pub(crate) const ZRBTCHX_SKIP_DIRS: &[&str] = &["target"];

/// File extensions skipped by the secret-shape walk — compiled, compressed, or
/// raster payloads in which a token shape cannot be authored by hand and a
/// byte-coincidence would be a false positive.
pub(crate) const ZRBTCHX_SKIP_EXTS: &[&str] = &[
    "gz",
    "ico",
    "jpg",
    "jpeg",
    "lock",
    "png",
    "tar",
    "tgz",
    "webp",
    "zip", //
];

/// Per-file byte cap for the secret-shape walk. A file above this size is not a
/// hand-authored source or config and reading it whole would make a fast fixture
/// slow.
pub(crate) const ZRBTCHX_SIZE_CAP: u64 = 1_048_576;

/// The character class of a credential body: what may follow a shape's prefix
/// and still be part of the same token.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub(crate) enum zrbtchx_Body {
    /// No body requirement — the prefix literal alone is the finding.
    Literal,
    /// Base64url-ish: the alphabet of nearly every bearer token in circulation.
    Token,
    /// Uppercase letters and digits.
    Shout,
}

/// One credential shape: a literal prefix, the class its body must be drawn
/// from, and how long that body must run before the match is credited. The
/// body-length floor is what keeps a shape from firing on prose that merely
/// mentions the prefix.
pub(crate) struct zrbtchx_Shape {
    pub(crate) label: &'static str,
    pub(crate) prefix: &'static str,
    pub(crate) body: zrbtchx_Body,
    pub(crate) body_min: usize,
}

/// The hunted shapes. Deliberately NOT a gitleaks reimplementation: this is a
/// short, curated set of high-signal token forms whose presence in a shipping
/// tree is never innocent. Entropy heuristics and generic `password =` matching
/// are excluded on purpose — they are the false-positive engine that trains an
/// operator to wave a scanner through, which is worse than not scanning.
///
/// The PEM shape matches the closing half of the armor line, so it fires on both
/// the BEGIN and END markers of any private-key block while a PUBLIC key block —
/// which is not a secret — goes untouched.
pub(crate) const ZRBTCHX_SHAPES: &[zrbtchx_Shape] = &[
    zrbtchx_Shape {
        label: "PEM private key block",
        prefix: "PRIVATE KEY-----",
        body: zrbtchx_Body::Literal,
        body_min: 0,
    },
    zrbtchx_Shape {
        label: "service-account private key",
        prefix: "\"private_key\":",
        body: zrbtchx_Body::Literal,
        body_min: 0,
    },
    zrbtchx_Shape {
        label: "Google API key",
        prefix: "AIza",
        body: zrbtchx_Body::Token,
        body_min: 35,
    },
    zrbtchx_Shape {
        label: "Google OAuth client secret",
        prefix: "GOCSPX-",
        body: zrbtchx_Body::Token,
        body_min: 20,
    },
    zrbtchx_Shape {
        label: "Google OAuth access token",
        prefix: "ya29.",
        body: zrbtchx_Body::Token,
        body_min: 20,
    },
    zrbtchx_Shape {
        label: "AWS access key id",
        prefix: "AKIA",
        body: zrbtchx_Body::Shout,
        body_min: 16,
    },
    zrbtchx_Shape {
        label: "GitHub personal token",
        prefix: "ghp_",
        body: zrbtchx_Body::Token,
        body_min: 36,
    },
    zrbtchx_Shape {
        label: "GitHub fine-grained token",
        prefix: "github_pat_",
        body: zrbtchx_Body::Token,
        body_min: 20,
    },
    zrbtchx_Shape {
        label: "Slack bot token",
        prefix: "xoxb-",
        body: zrbtchx_Body::Token,
        body_min: 10,
    },
    zrbtchx_Shape {
        label: "Anthropic API key",
        prefix: "sk-ant-",
        body: zrbtchx_Body::Token,
        body_min: 20,
    }, //
];

// ── README anchor check ─────────────────────────────────────

/// Repo-relative source of the linked-term anchors the handbook yelps point at.
pub(crate) const ZRBTCHX_ANCHOR_SOURCE: &str = "Tools/rbk/rby0/rbyc_common.sh";

/// Repo-relative document that must define every anchor pointed at. It is also
/// the second consumer: its own internal cross-references must land on its own
/// anchors.
pub(crate) const ZRBTCHX_ANCHOR_TARGET: &str = "README.md";

/// The call whose second argument names an anchor in the target document.
pub(crate) const ZRBTCHX_ANCHOR_CALL: &str = "buym_link_yawp";

/// How an anchor is declared in the target document. The consumer-facing README
/// carries explicit `<a id="…">` anchors rather than relying on a renderer's
/// heading-slug derivation, so the anchor a handbook link resolves is a literal
/// present in the source and checkable without a Markdown parser.
pub(crate) const ZRBTCHX_ANCHOR_DECL: &str = "<a id=\"";

/// How the target document references its own anchors: the tail of a Markdown
/// inline link whose destination is a same-page fragment.
pub(crate) const ZRBTCHX_ANCHOR_REF_OPEN: &str = "](#";

/// Names the consumed set a dangling anchor was reached from, so a finding says
/// where to go and fix it.
pub(crate) const ZRBTCHX_CONSUMER_YELP: &str = "handbook linked term";
pub(crate) const ZRBTCHX_CONSUMER_README: &str = "README internal reference";

// ── Findings ────────────────────────────────────────────────

/// One hygiene violation: where it is and what it is. `line` is 0 for a
/// whole-file finding that names no line.
#[derive(Clone, Debug)]
pub(crate) struct zrbtchx_Finding {
    pub(crate) file: String,
    pub(crate) line: usize,
    pub(crate) detail: String,
}

/// Filename affixes for the traces written into the case dir.
pub(crate) const ZRBTCHX_TRACE_PREFIX: &str = "pyx-";
pub(crate) const ZRBTCHX_FINDINGS_SUFFIX: &str = "-findings.txt";
pub(crate) const ZRBTCHX_INVENTORY_SUFFIX: &str = "-inventory.txt";

/// Render findings as a stable one-per-line report. A zero line number names a
/// whole file rather than a position within it.
fn zrbtchx_render(findings: &[zrbtchx_Finding]) -> String {
    let mut report = String::new();
    for f in findings {
        if f.line == 0 {
            report.push_str(&format!(
                "{}: {}\n",
                f.file,
                f.detail, //
            ));
        } else {
            report.push_str(&format!(
                "{}:{}: {}\n",
                f.file,
                f.line,
                f.detail, //
            ));
        }
    }
    report
}

/// Persist a case's findings and inventory traces into the case dir and turn the
/// findings into a verdict. `what` names the violation class in the fail message.
pub(crate) fn zrbtchx_report(
    dir: &Path,
    label: &str,
    findings: &[zrbtchx_Finding],
    inventory: &BTreeSet<String>,
    what: &str,
) -> rbtcee_Verdict {
    let report = zrbtchx_render(findings);
    let findings_name = format!(
        "{}{}{}",
        ZRBTCHX_TRACE_PREFIX,
        label,
        ZRBTCHX_FINDINGS_SUFFIX, //
    );
    let _ = std::fs::write(dir.join(findings_name), &report);

    let mut inventory_report = String::new();
    for entry in inventory {
        inventory_report.push_str(entry);
        inventory_report.push('\n');
    }
    let inventory_name = format!(
        "{}{}{}",
        ZRBTCHX_TRACE_PREFIX,
        label,
        ZRBTCHX_INVENTORY_SUFFIX, //
    );
    let _ = std::fs::write(dir.join(inventory_name), &inventory_report);

    if findings.is_empty() {
        rbtcee_Verdict::Pass
    } else {
        rbtcee_Verdict::Fail(format!(
            "{} {}:\n{}",
            findings.len(),
            what,
            report, //
        ))
    }
}

/// The tree the fixture assays — the working directory, which every theurge run
/// anchors at the repo root.
pub(crate) fn zrbtchx_root() -> Result<PathBuf, String> {
    std::env::current_dir().map_err(|e| {
        format!(
            "cannot get cwd: {}",
            e, //
        )
    })
}

// ── Case: crate licenses ────────────────────────────────────

/// Extract the names of the packages a Cargo.lock body draws from a source.
/// Each `[[package]]` table opens with its `name = "…"` key, and the lock marks a
/// package fetched from a registry (or any remote) with a `source = "…"` key and
/// a path dependency with none, so both are read positionally without a TOML
/// parser and a package with no source line is left out.
pub(crate) fn zrbtchx_lock_crates(lock: &str) -> BTreeSet<String> {
    let mut crates = BTreeSet::new();
    let mut current: Option<String> = None;
    let mut sourced = false;
    for line in lock.lines() {
        let trimmed = line.trim();
        if trimmed == "[[package]]" {
            if let (Some(name), true) = (current.take(), sourced) {
                crates.insert(name);
            }
            sourced = false;
            continue;
        }
        if current.is_none() {
            if let Some(rest) = trimmed.strip_prefix("name = \"") {
                if let Some(name) = rest.strip_suffix('"') {
                    current = Some(name.to_string());
                }
            }
            continue;
        }
        if trimmed.starts_with("source = \"") {
            sourced = true;
        }
    }
    if let (Some(name), true) = (current, sourced) {
        crates.insert(name);
    }
    crates
}

/// The lockfile's sourced crate set must be covered by the vetted allowlist, and
/// every vetted expression must be drawn from the approved set. The first assertion
/// gates what enters the release; the second proves the table itself was not
/// widened by a typo.
fn rbtchx_crate_licenses(dir: &Path) -> rbtcee_Verdict {
    let root = match zrbtchx_root() {
        Ok(r) => r,
        Err(e) => return rbtcee_Verdict::Fail(e),
    };
    let lock_path = root.join(ZRBTCHX_LOCKFILE);
    let lock = match std::fs::read_to_string(&lock_path) {
        Ok(s) => s,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot read {}: {}",
                ZRBTCHX_LOCKFILE,
                e, //
            ));
        }
    };

    let mut findings = Vec::new();
    let mut inventory = BTreeSet::new();

    for (name, license) in ZRBTCHX_CRATE_LICENSES {
        inventory.insert(format!(
            "{}\t{}",
            name,
            license, //
        ));
        if !ZRBTCHX_ALLOWED_LICENSES.contains(license) {
            findings.push(zrbtchx_Finding {
                file: ZRBTCHX_SELF_EXEMPT.to_string(),
                line: 0,
                detail: format!(
                    "vetted crate {} carries license {:?}, which is not in the approved set",
                    name,
                    license, //
                ),
            });
        }
    }

    for name in zrbtchx_lock_crates(&lock) {
        if !ZRBTCHX_CRATE_LICENSES
            .iter()
            .any(|(vetted, _)| *vetted == name)
        {
            findings.push(zrbtchx_Finding {
                file: ZRBTCHX_LOCKFILE.to_string(),
                line: 0,
                detail: format!(
                    "crate {} is not license-vetted — vet it and add its row to ZRBTCHX_CRATE_LICENSES",
                    name, //
                ),
            });
        }
    }

    zrbtchx_report(
        dir,
        "license",
        &findings,
        &inventory,
        "crate-license violation(s)",
    )
}

// ── Case: root LICENSE ──────────────────────────────────────

/// The distribution must carry its own terms at the root, and those terms must
/// be the ones the source headers claim.
fn rbtchx_license_file(dir: &Path) -> rbtcee_Verdict {
    let root = match zrbtchx_root() {
        Ok(r) => r,
        Err(e) => return rbtcee_Verdict::Fail(e),
    };
    let path = root.join(ZRBTCHX_LICENSE_FILE);

    let mut findings = Vec::new();
    match std::fs::read_to_string(&path) {
        Err(e) => findings.push(zrbtchx_Finding {
            file: ZRBTCHX_LICENSE_FILE.to_string(),
            line: 0,
            detail: format!(
                "absent or unreadable: {}",
                e, //
            ),
        }),
        Ok(body) => {
            for phrase in ZRBTCHX_LICENSE_PHRASES {
                if !body.contains(phrase) {
                    findings.push(zrbtchx_Finding {
                        file: ZRBTCHX_LICENSE_FILE.to_string(),
                        line: 0,
                        detail: format!(
                            "does not carry the phrase {:?}",
                            phrase, //
                        ),
                    });
                }
            }
        }
    }

    let inventory = BTreeSet::new();
    zrbtchx_report(
        dir,
        "licensefile",
        &findings,
        &inventory,
        "root-LICENSE violation(s)",
    )
}

// ── Case: secret shapes ─────────────────────────────────────

/// True when `byte` belongs to the body class.
fn zrbtchx_in_body(body: zrbtchx_Body, byte: u8) -> bool {
    match body {
        zrbtchx_Body::Literal => false,
        zrbtchx_Body::Token => {
            byte.is_ascii_alphanumeric() || byte == b'-' || byte == b'_' || byte == b'.'
        }
        zrbtchx_Body::Shout => byte.is_ascii_uppercase() || byte.is_ascii_digit(),
    }
}

/// True when `line` carries a match for `shape`: the prefix appears, and the run
/// of body-class characters immediately after it is at least `body_min` long.
pub(crate) fn zrbtchx_shape_hit(line: &str, shape: &zrbtchx_Shape) -> bool {
    let bytes = line.as_bytes();
    let prefix = shape.prefix.as_bytes();
    if prefix.is_empty() || bytes.len() < prefix.len() {
        return false;
    }
    for start in 0..=(bytes.len() - prefix.len()) {
        if &bytes[start..start + prefix.len()] != prefix {
            continue;
        }
        if shape.body_min == 0 {
            return true;
        }
        let mut run = 0;
        let mut cursor = start + prefix.len();
        while cursor < bytes.len() && zrbtchx_in_body(shape.body, bytes[cursor]) {
            run += 1;
            cursor += 1;
        }
        if run >= shape.body_min {
            return true;
        }
    }
    false
}

/// Scan one file's text for every shape, appending findings.
pub(crate) fn zrbtchx_scan_text(rel: &str, text: &str, findings: &mut Vec<zrbtchx_Finding>) {
    for (index, line) in text.lines().enumerate() {
        for shape in ZRBTCHX_SHAPES {
            if zrbtchx_shape_hit(line, shape) {
                findings.push(zrbtchx_Finding {
                    file: rel.to_string(),
                    line: index + 1,
                    detail: format!(
                        "{} shape present",
                        shape.label, //
                    ),
                });
            }
        }
    }
}

/// Recursively collect scannable files under `dir` into `out`, skipping the
/// extensions and oversize payloads that cannot hold a hand-authored token.
/// `skip_dirs` is per-scan: the secret scan reads every tree (a credential
/// committed anywhere is still a maintainer's problem), so it skips only build
/// output.
pub(crate) fn zrbtchx_walk(dir: &Path, skip_dirs: &[&str], out: &mut Vec<PathBuf>) {
    let entries = match std::fs::read_dir(dir) {
        Ok(e) => e,
        Err(_) => return,
    };
    for entry in entries.flatten() {
        let path = entry.path();
        if path.is_dir() {
            let skipped = path
                .file_name()
                .and_then(|s| s.to_str())
                .map(|name| skip_dirs.contains(&name))
                .unwrap_or(false);
            if !skipped {
                zrbtchx_walk(&path, skip_dirs, out);
            }
            continue;
        }
        let skipped = path
            .extension()
            .and_then(|e| e.to_str())
            .map(|ext| ZRBTCHX_SKIP_EXTS.contains(&ext))
            .unwrap_or(false);
        if skipped {
            continue;
        }
        if let Ok(meta) = std::fs::metadata(&path) {
            if meta.len() > ZRBTCHX_SIZE_CAP {
                continue;
            }
        }
        out.push(path);
    }
}

/// The matcher's self-proof, run before its live-tree verdict is trusted. Each
/// positive is assembled at runtime from fragments so the whole token never
/// appears as a literal in this source, and each negative is a form that a
/// coarser scanner would flag — the prose mention of a prefix, and the public
/// half of a PEM armor line.
fn zrbtchx_matcher_self_proof() -> Vec<zrbtchx_Finding> {
    let mut findings = Vec::new();

    let google_key = format!(
        "{}{}",
        "AIza",
        "a".repeat(35), //
    );
    let pem = format!(
        "-----BEGIN RSA {}",
        "PRIVATE KEY-----", //
    );
    let positives: &[&str] = &[&google_key, &pem];
    for probe in positives {
        let mut hits = Vec::new();
        zrbtchx_scan_text("self-proof", probe, &mut hits);
        if hits.is_empty() {
            findings.push(zrbtchx_Finding {
                file: ZRBTCHX_SELF_EXEMPT.to_string(),
                line: 0,
                detail: "matcher missed a known secret shape".to_string(),
            });
        }
    }

    let short_key = format!(
        "{}{}",
        "AIza",
        "a".repeat(4), //
    );
    let negatives: &[&str] = &[
        "a Google API key begins AIza — see the vendor docs",
        &short_key,
        "-----BEGIN PUBLIC KEY-----",
    ];
    for probe in negatives {
        let mut hits = Vec::new();
        zrbtchx_scan_text("self-proof", probe, &mut hits);
        if !hits.is_empty() {
            findings.push(zrbtchx_Finding {
                file: ZRBTCHX_SELF_EXEMPT.to_string(),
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

/// No shipping file may carry a credential shape. The matcher proves itself
/// first; a matcher failure and a tree failure are both findings, so a broken
/// checker can never report a clean tree.
fn rbtchx_secret_shapes(dir: &Path) -> rbtcee_Verdict {
    let root = match zrbtchx_root() {
        Ok(r) => r,
        Err(e) => return rbtcee_Verdict::Fail(e),
    };

    let mut findings = zrbtchx_matcher_self_proof();
    let mut inventory = BTreeSet::new();

    // The exemptions ride the inventory trace: a reader of the scan's record
    // sees what was NOT scanned and why, without reading this source.
    for (path, reason) in ZRBTCHX_EXEMPT {
        inventory.insert(format!(
            "{}\texempt: {}",
            path,
            reason, //
        ));
    }

    let mut files = Vec::new();
    for sub in ZRBTCHX_SECRET_ROOTS {
        let path = root.join(sub);
        if path.is_dir() {
            zrbtchx_walk(&path, ZRBTCHX_SKIP_DIRS, &mut files);
        }
    }
    for sub in ZRBTCHX_SECRET_FILES {
        let path = root.join(sub);
        if path.is_file() {
            files.push(path);
        }
    }

    for path in files {
        let rel = crate::rbtcep_platform::rbtcep_repo_rel(&root, &path);
        if ZRBTCHX_EXEMPT.iter().any(|(path, _)| *path == rel) {
            continue;
        }
        inventory.insert(rel.clone());
        let bytes = match std::fs::read(&path) {
            Ok(b) => b,
            Err(_) => continue,
        };
        let text = String::from_utf8_lossy(&bytes);
        zrbtchx_scan_text(&rel, &text, &mut findings);
    }

    zrbtchx_report(
        dir,
        "secret",
        &findings,
        &inventory,
        "secret-shape violation(s)",
    )
}

// ── Case: README anchors ────────────────────────────────────

/// Extract the anchor named by each linked-term declaration in the yelp source:
/// the second whitespace-separated argument of a `buym_link_yawp` call, stripped
/// of the statement-ending semicolon and its surrounding quotes.
pub(crate) fn zrbtchx_declared_anchors(source: &str) -> BTreeSet<String> {
    let mut anchors = BTreeSet::new();
    for line in source.lines() {
        let trimmed = line.trim();
        if trimmed.starts_with('#') || !trimmed.starts_with(ZRBTCHX_ANCHOR_CALL) {
            continue;
        }
        let fields: Vec<&str> = trimmed.split_whitespace().collect();
        if fields.len() < 3 {
            continue;
        }
        let anchor = fields[2].trim_end_matches(';').trim_matches('"');
        if !anchor.is_empty() {
            anchors.insert(anchor.to_string());
        }
    }
    anchors
}

/// Extract every anchor the target document defines.
pub(crate) fn zrbtchx_defined_anchors(target: &str) -> BTreeSet<String> {
    let mut anchors = BTreeSet::new();
    for line in target.lines() {
        let mut rest = line;
        while let Some(at) = rest.find(ZRBTCHX_ANCHOR_DECL) {
            rest = &rest[at + ZRBTCHX_ANCHOR_DECL.len()..];
            if let Some(end) = rest.find('"') {
                anchors.insert(rest[..end].to_string());
                rest = &rest[end..];
            } else {
                break;
            }
        }
    }
    anchors
}

/// Extract every same-page fragment the target document links to — the anchor
/// between `](#` and the closing paren. A destination carrying anything but a
/// bare fragment (a path, a URL) is not a same-page reference and is skipped.
pub(crate) fn zrbtchx_referenced_anchors(target: &str) -> BTreeSet<String> {
    let mut anchors = BTreeSet::new();
    for line in target.lines() {
        let mut rest = line;
        while let Some(at) = rest.find(ZRBTCHX_ANCHOR_REF_OPEN) {
            rest = &rest[at + ZRBTCHX_ANCHOR_REF_OPEN.len()..];
            if let Some(end) = rest.find(')') {
                let anchor = &rest[..end];
                if !anchor.is_empty() {
                    anchors.insert(anchor.to_string());
                }
                rest = &rest[end..];
            } else {
                break;
            }
        }
    }
    anchors
}

/// Every anchor consumed must be defined in the consumer-facing README: both the
/// anchors a handbook linked term points at, and the README's own internal
/// cross-references. A handbook line renders as a link into the public
/// documentation page built from this same README, so resolution here proves the
/// published links cannot dangle — a defect no consumer can route around, and
/// one invisible until someone clicks it.
///
/// An empty consumed or defined set is a FINDING, not a pass. Both sets are
/// extracted by matching literals in the source files, and the failure mode of
/// an extractor is to match nothing — which without this guard reports a clean
/// tree with a checker that has quietly stopped checking.
fn rbtchx_readme_anchors(dir: &Path) -> rbtcee_Verdict {
    let root = match zrbtchx_root() {
        Ok(r) => r,
        Err(e) => return rbtcee_Verdict::Fail(e),
    };

    let source = match std::fs::read_to_string(root.join(ZRBTCHX_ANCHOR_SOURCE)) {
        Ok(s) => s,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot read {}: {}",
                ZRBTCHX_ANCHOR_SOURCE,
                e, //
            ));
        }
    };
    let target = match std::fs::read_to_string(root.join(ZRBTCHX_ANCHOR_TARGET)) {
        Ok(s) => s,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot read {}: {}",
                ZRBTCHX_ANCHOR_TARGET,
                e, //
            ));
        }
    };

    let defined = zrbtchx_defined_anchors(&target);
    let consumed = [
        (
            ZRBTCHX_CONSUMER_YELP,
            ZRBTCHX_ANCHOR_SOURCE,
            zrbtchx_declared_anchors(&source),
        ),
        (
            ZRBTCHX_CONSUMER_README,
            ZRBTCHX_ANCHOR_TARGET,
            zrbtchx_referenced_anchors(&target),
        ),
    ];

    let mut findings = Vec::new();
    let mut inventory = BTreeSet::new();

    if defined.is_empty() {
        findings.push(zrbtchx_Finding {
            file: ZRBTCHX_ANCHOR_TARGET.to_string(),
            line: 0,
            detail: "defines no anchors at all — the extractor matched nothing".to_string(),
        });
    }

    for (consumer, file, anchors) in &consumed {
        if anchors.is_empty() {
            findings.push(zrbtchx_Finding {
                file: file.to_string(),
                line: 0,
                detail: format!(
                    "no {} anchors found — the extractor matched nothing",
                    consumer, //
                ),
            });
        }
        for anchor in anchors {
            inventory.insert(format!(
                "{}\t{}",
                anchor,
                consumer, //
            ));
            if !defined.contains(anchor) {
                findings.push(zrbtchx_Finding {
                    file: file.to_string(),
                    line: 0,
                    detail: format!(
                        "{} points at anchor {:?}, undefined in {}",
                        consumer,
                        anchor,
                        ZRBTCHX_ANCHOR_TARGET, //
                    ),
                });
            }
        }
    }

    zrbtchx_report(
        dir,
        "anchor",
        &findings,
        &inventory,
        "dangling-anchor violation(s)",
    )
}

// ── Case: no shipped .adoc ──────────────────────────────────

/// The one extension the no-.adoc case forbids in the shipping corpus.
pub(crate) const ZRBTCHX_ADOC_EXT: &str = ".adoc";

/// Repo-relative roots walked by the no-.adoc case — the shipping tree.
/// `diagrams/` rides here for the reason it rides the secret roots: a rendered
/// diagram displays its source text to a reader.
pub(crate) const ZRBTCHX_ADOC_ROOTS: &[&str] = &[
    "Tools/buk",
    "Tools/rbk",
    "tt",
    "rbmm_moorings",
    "diagrams", //
];

/// Directories the no-.adoc walk never descends: build output, and `vov_veiled`
/// — a maintainer-only tree that never reaches a consumer, so skipping it changes
/// nothing on the delivered tree and only spares the maintainer's own run from
/// its `.adoc` corpus.
pub(crate) const ZRBTCHX_ADOC_SKIP_DIRS: &[&str] = &[
    "target",
    "vov_veiled", //
];

/// Repo-relative paths exempt from the no-.adoc case, each with the reason. Same
/// doctrine as the other exemption tables: exact path, never a prefix, and every
/// row is an OPERATOR ACT — an `.adoc` that should ship is a ruling, never a
/// default. Empty today: every tracked `.adoc` sits under a withheld prefix, and
/// none has ever been ruled fit to ship.
pub(crate) const ZRBTCHX_ADOC_EXEMPT: &[(&str, &str)] = &[];

/// True when `rel` is a shipped `.adoc`: the extension matches and the path is
/// not in the exemption table. Factored out of the case so the predicate can be
/// proven in memory before its live-tree verdict is trusted.
pub(crate) fn zrbtchx_is_shipped_adoc(rel: &str) -> bool {
    rel.ends_with(ZRBTCHX_ADOC_EXT) && !ZRBTCHX_ADOC_EXEMPT.iter().any(|(exempt, _)| *exempt == rel)
}

/// Recursively collect every file path beneath `dir`, skipping `skip_dirs`
/// directories only — no extension or size filter. The no-.adoc case reads only
/// file NAMES, never contents, so zrbtchx_walk's read-oriented filtering (which
/// caps file size and skips binary extensions for the checks that read bytes)
/// would silently exempt an oversize or extension-skip-listed misfile from the
/// very sweep meant to catch it.
pub(crate) fn zrbtchx_walk_paths(dir: &Path, skip_dirs: &[&str], out: &mut Vec<PathBuf>) {
    let entries = match std::fs::read_dir(dir) {
        Ok(e) => e,
        Err(_) => return,
    };
    for entry in entries.flatten() {
        let path = entry.path();
        if path.is_dir() {
            let skipped = path
                .file_name()
                .and_then(|s| s.to_str())
                .map(|name| skip_dirs.contains(&name))
                .unwrap_or(false);
            if !skipped {
                zrbtchx_walk_paths(&path, skip_dirs, out);
            }
            continue;
        }
        out.push(path);
    }
}

/// The shipped-`.adoc` predicate's self-proof, run before its live-tree verdict
/// is trusted. Both probes are synthetic paths that never exist on disk — no real
/// violation is planted in the repo.
fn zrbtchx_adoc_self_proof() -> Vec<zrbtchx_Finding> {
    let mut findings = Vec::new();

    if !zrbtchx_is_shipped_adoc("Tools/rbk/ZZQ-Example.adoc") {
        findings.push(zrbtchx_Finding {
            file: ZRBTCHX_SELF_EXEMPT.to_string(),
            line: 0,
            detail: "adoc matcher missed a known shipping .adoc path".to_string(),
        });
    }
    if zrbtchx_is_shipped_adoc("Tools/rbk/ZZQ-Example.md") {
        findings.push(zrbtchx_Finding {
            file: ZRBTCHX_SELF_EXEMPT.to_string(),
            line: 0,
            detail: "adoc matcher fired on a non-.adoc path".to_string(),
        });
    }

    findings
}

/// No `.adoc` file may ship. Every tracked spec sits under a prefix that never
/// reaches a consumer today, but nothing mechanical enforces that placement — a
/// spec landing under a ship-judged tree (`Tools/rbk/` ships whole) would ride
/// silently into the candidate. The exemption table is the only door, and it
/// starts empty: an `.adoc` that should ship is an operator ruling, never a
/// default. Existence-tolerant roots and the skip list are what let one case hold
/// on both the maintainer tree and the delivered tree — the maintainer's own
/// `.adoc` corpus lives under a skipped directory this walk never enters.
fn rbtchx_no_adoc(dir: &Path) -> rbtcee_Verdict {
    let root = match zrbtchx_root() {
        Ok(r) => r,
        Err(e) => return rbtcee_Verdict::Fail(e),
    };

    let mut findings = zrbtchx_adoc_self_proof();
    let mut inventory = BTreeSet::new();

    for (path, reason) in ZRBTCHX_ADOC_EXEMPT {
        inventory.insert(format!(
            "{}\texempt: {}",
            path,
            reason, //
        ));
    }

    let mut files = Vec::new();
    for sub in ZRBTCHX_ADOC_ROOTS {
        let path = root.join(sub);
        if path.is_dir() {
            zrbtchx_walk_paths(&path, ZRBTCHX_ADOC_SKIP_DIRS, &mut files);
        }
    }

    for path in files {
        let rel = crate::rbtcep_platform::rbtcep_repo_rel(&root, &path);
        if !zrbtchx_is_shipped_adoc(&rel) {
            continue;
        }
        inventory.insert(rel.clone());
        findings.push(zrbtchx_Finding {
            file: rel,
            line: 0,
            detail: "ships as .adoc, not in ZRBTCHX_ADOC_EXEMPT".to_string(),
        });
    }

    zrbtchx_report(dir, "adoc", &findings, &inventory, "shipped .adoc file(s)")
}

// ── Case: no em-dash in the rendered documents ──────────────

/// The character the no-em-dash case forbids, U+2014, spelled as an escape so
/// this source carries none of its own.
pub(crate) const ZRBTCHX_EM_DASH: char = '\u{2014}';

/// Repo-relative rendered documents the no-em-dash case reads. Both ship, so
/// both stand in the stripped candidate as well as the maintainer tree.
pub(crate) const ZRBTCHX_EM_DASH_FILES: &[&str] = &[
    "README.md",
    "CLAUDE.md", //
];

/// Push one finding per line of `text` carrying the forbidden character, naming
/// the line and how many it carries. Factored out of the case so the scanner can
/// be proven in memory before its live-tree verdict is trusted.
pub(crate) fn zrbtchx_em_dash_scan(rel: &str, text: &str, findings: &mut Vec<zrbtchx_Finding>) {
    for (index, line) in text.lines().enumerate() {
        let count = line.chars().filter(|c| *c == ZRBTCHX_EM_DASH).count();
        if count > 0 {
            findings.push(zrbtchx_Finding {
                file: rel.to_string(),
                line: index + 1,
                detail: format!(
                    "{} em-dash(es), U+2014",
                    count, //
                ),
            });
        }
    }
}

/// The em-dash scanner's self-proof, run before its live-tree verdict is
/// trusted: a known positive must be found on its own line and nowhere else, and
/// a negative carrying the hyphen and the en-dash (U+2013) beside it must pass.
/// Both probes are in memory; no violation is planted in the repo.
fn zrbtchx_em_dash_self_proof() -> Vec<zrbtchx_Finding> {
    let mut findings = Vec::new();

    let positive = format!(
        "a clean line\nwords {} more words\nanother clean line\n",
        ZRBTCHX_EM_DASH, //
    );
    let mut probe = Vec::new();
    zrbtchx_em_dash_scan(ZRBTCHX_SELF_EXEMPT, &positive, &mut probe);
    if probe.len() != 1 || probe[0].line != 2 {
        findings.push(zrbtchx_Finding {
            file: ZRBTCHX_SELF_EXEMPT.to_string(),
            line: 0,
            detail: "em-dash scanner missed line 2's em-dash, or fired elsewhere".to_string(),
        });
    }

    let negative = "a hyphen - and an en-dash \u{2013} and a colon: none forbidden\n";
    let mut probe = Vec::new();
    zrbtchx_em_dash_scan(ZRBTCHX_SELF_EXEMPT, negative, &mut probe);
    if !probe.is_empty() {
        findings.push(zrbtchx_Finding {
            file: ZRBTCHX_SELF_EXEMPT.to_string(),
            line: 0,
            detail: "em-dash scanner fired on a line carrying none".to_string(),
        });
    }

    findings
}

/// No em-dash in the rendered documents that ship. Their prose is rendered from
/// sources outside this tree, so a dash reappears there only by a render, and
/// this case is what notices. Both files ship, so an unreadable one is a
/// finding, never a skip: the stripped candidate carries them too.
fn rbtchx_no_em_dash(dir: &Path) -> rbtcee_Verdict {
    let root = match zrbtchx_root() {
        Ok(r) => r,
        Err(e) => return rbtcee_Verdict::Fail(e),
    };

    let mut findings = zrbtchx_em_dash_self_proof();
    let mut inventory = BTreeSet::new();

    for rel in ZRBTCHX_EM_DASH_FILES {
        match std::fs::read_to_string(root.join(rel)) {
            Ok(text) => {
                inventory.insert(format!(
                    "{}\t{} line(s) read",
                    rel,
                    text.lines().count(), //
                ));
                zrbtchx_em_dash_scan(rel, &text, &mut findings);
            }
            Err(e) => {
                findings.push(zrbtchx_Finding {
                    file: rel.to_string(),
                    line: 0,
                    detail: format!(
                        "cannot read: {}",
                        e, //
                    ),
                });
            }
        }
    }

    zrbtchx_report(dir, "emdash", &findings, &inventory, "em-dash violation(s)")
}

// ── Cases and fixture ───────────────────────────────────────

pub static RBTCHX_CASES_PYX: &[rbtcee_Case] = &[
    rbtcee_case!(rbtchx_crate_licenses),
    rbtcee_case!(rbtchx_license_file),
    rbtcee_case!(rbtchx_secret_shapes),
    rbtcee_case!(rbtchx_readme_anchors),
    rbtcee_case!(rbtchx_no_adoc),
    rbtcee_case!(rbtchx_no_em_dash), //
];

pub static RBTCHX_FIXTURE_PYX: rbtcee_Fixture = rbtcee_Fixture {
    name: RBTCEM_FIXTURE_PYX,
    disposition: rbtcee_Disposition::Independent,
    setup: None,
    teardown: None,
    cases: RBTCHX_CASES_PYX,
    credless: true,
    tariff: rbtcee_Tariff {
        min_secs: None,
        max_secs: None,
        invocations: Some(0),
    },
};
