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
// RBTDRF — reveille-tier test cases for theurge
//
// Ports enrollment-validation (47), regime-validation (21), and regime-smoke (7)
// from bash test framework to theurge. Cases shell out to bash — theurge invokes
// the actual bash utilities and asserts on exit codes. No reimplementation.

use std::path::Path;
use std::process::Command;

use crate::rbtcee_case;
use crate::rbtcee_engine::{
    rbtcee_Case,
    rbtcee_Disposition,
    rbtcee_Fixture,
    rbtcee_Tariff,
    rbtcee_Verdict, //
};
use crate::rbtcei_invocation::{
    rbtcei_bash_program,
    rbtcei_find_tabtarget_global,
    rbtdri_rooted_tabtarget_command, //
};
use crate::rbtcem_manifest::{
    RBTCEM_FIXTURE_CLIPBOARD,
    RBTCEM_FIXTURE_DOCKERFILE_HYGIENE,
    RBTCEM_FIXTURE_ENROLLMENT_VALIDATION,
    RBTCEM_FIXTURE_FOUNDRY_PATH,
    RBTCEM_FIXTURE_PODVM_RESOLVE,
    RBTCEM_FIXTURE_RECIPE_VALIDATION,
    RBTCEM_FIXTURE_REGIME_SMOKE,
    RBTCEM_FIXTURE_REGIME_VALIDATION, //
};
use crate::rbtcep_platform::rbtcep_native_to_posix;
use crate::rbtgeb_breviary::{
    RBTGEB_ADMISSION_DENTIL,
    RBTGEB_BUSX_ENROLL_DENTIL,
    RBTGEB_CREDLESS_DENTIL,
    RBTGEB_DOCKERFILE_HYGIENE_DENTIL,
    RBTGEB_RECIPE_DENTIL,
    RBTGEB_RUNWAY_DENTIL, //
};
use crate::rbtgec_consts::{
    BUWGC_RC_RENDER,
    BUWGC_RC_VALIDATE,
    BUWGC_RS_RENDER,
    BUWGC_RS_VALIDATE,
    RBTGEC_CONCLAVE_RELIQUARY,
    RBTGEC_HYGIENE_CHECK_DOCKERFILE,
    RBTGEC_HYGIENE_CHECK_VESSEL,
    RBTGEC_JETTISON_IMAGE,
    RBTGEC_LIST_DEPOT,
    RBTGEC_PRESAGE_IMMURE,
    RBTGEC_RBRV_FILE,
    RBTGEC_RENDER_NAMEPLATE,
    RBTGEC_RENDER_PAYOR,
    RBTGEC_RENDER_REPO,
    RBTGEC_RENDER_VESSEL,
    RBTGEC_UNMAKE_DEPOT,
    RBTGEC_VALIDATE_NAMEPLATE,
    RBTGEC_VALIDATE_PAYOR,
    RBTGEC_VALIDATE_REPO,
    RBTGEC_VALIDATE_VESSEL,
    RBTGEC_YOKE_RELIQUARY, //
};

// Repo-root-relative kit paths. Test harnesses run with cwd = repo root, so
// these are repo-root-relative. Hoisted so running-code
// joins reference a named const rather than an inline magic string.
pub(crate) const RBTCHF_RBK_ROOT: &str = "Tools/rbk";
pub(crate) const RBTCHF_BUV_VALIDATION: &str = "Tools/buk/buv_validation.sh";
const RBTCHF_BUC_COMMAND: &str = "Tools/buk/buc_command.sh";
const RBTCHF_BUYM_YELP: &str = "Tools/buk/buym_yelp.sh";
const RBTCHF_BUBC_CONSTANTS: &str = "Tools/buk/bubc_constants.sh";
const RBTCHF_BURD_REGIME: &str = "Tools/buk/burd_regime.sh";
const RBTDRF_BURD_FILE_KEY: &str = "BURD_BURD_FILE";
const RBTCHF_RBLDS_SPINE: &str = "Tools/rbk/rbl0/rblds_spine.sh";

// ── Helpers ──────────────────────────────────────────────────

/// Source lines for the bash kit modules a snippet needs ahead of buv, in the
/// order every CLI sources them: buc first (the other guards die through
/// buc_die_now), buym before buc's emitters run, bubc before buv (whose vet
/// expands BUBG_ENROLL_DENTIL unguarded). No module chains another, so each
/// snippet states the chain itself. Ends with a newline.
fn rbtchf_tinder_sources(root: &Path) -> String {
    [
        RBTCHF_BUC_COMMAND,
        RBTCHF_BUYM_YELP,
        RBTCHF_BUBC_CONSTANTS,
        RBTCHF_BUV_VALIDATION,
    ]
    .iter()
    .map(|p| {
        format!(
            "source '{}'\n",
            rbtcep_native_to_posix(&root.join(p)), //
        )
    })
    .collect()
}

// buv_report is a report path, not a buc_reject gate: its documented contract
// is "returns non-zero if any failed", a bare 1 — so the one report-mixed
// negative asserts this, not a band. Still precise enough to catch an off-band
// harness breakage (a buc_die_now elsewhere also exits 1, but the report's own
// failure is the last command and deterministic under set -e).
const RBTCHF_REPORT_NONZERO: i32 = 1;

/// Sub-assertion within a case: run bash snippet, assert the exact exit code.
/// `expect_code` is 0 for a positive; for a negative it is the rejection gate's
/// band code (buv_vet rejects with RBTGEB_BUSX_ENROLL_DENTIL). Asserting the precise
/// code, not bare nonzero, closes the wrong-reason hole: a harness breakage
/// exits off-band and fails the case loud rather than passing as a "rejection".
struct zrbtchf_Sub {
    label: &'static str,
    setup: &'static str,
    command: &'static str,
    expect_code: i32,
}

impl zrbtchf_Sub {
    const fn zrbtdrf_ok(label: &'static str, setup: &'static str) -> Self {
        Self {
            label,
            setup,
            command: "buv_vet \"TEST\"",
            expect_code: 0,
        }
    }
    const fn zrbtdrf_fatal(label: &'static str, setup: &'static str) -> Self {
        Self {
            label,
            setup,
            command: "buv_vet \"TEST\"",
            expect_code: RBTGEB_BUSX_ENROLL_DENTIL,
        }
    }
    const fn zrbtdrf_ok_cmd(
        label: &'static str,
        setup: &'static str,
        command: &'static str,
    ) -> Self {
        Self {
            label,
            setup,
            command,
            expect_code: 0,
        }
    }
    const fn zrbtdrf_fatal_cmd(
        label: &'static str,
        setup: &'static str,
        command: &'static str,
        expect_code: i32,
    ) -> Self {
        Self {
            label,
            setup,
            command,
            expect_code,
        }
    }
}

/// Run a bash script, return (exit_code, stdout, stderr). Saves traces to case dir.
pub(crate) fn rbtchf_run_bash(
    project_root: &Path,
    script: &str,
    dir: &Path,
    trace_prefix: &str,
) -> Result<(i32, String, String), String> {
    // A composed harness is a direct-kindle harness: it sources the kit modules
    // and kindles them itself. The theurge's own dispatch pointer is withheld, so
    // the command module the harness sources kindles nothing from it and the
    // harness's own kindles are the only ones.
    let output = Command::new(rbtcei_bash_program())
        .arg("-c")
        .arg(script)
        .current_dir(project_root)
        .env_remove(RBTDRF_BURD_FILE_KEY)
        .output()
        .map_err(|e| {
            format!(
                "bash execution failed: {}",
                e, //
            )
        })?;

    let stdout = String::from_utf8_lossy(&output.stdout).into_owned();
    let stderr = String::from_utf8_lossy(&output.stderr).into_owned();
    let code = output.status.code().unwrap_or(-1);

    let _ = std::fs::write(
        dir.join(format!(
            "{}-script.sh",
            trace_prefix, //
        )),
        script,
    );
    let _ = std::fs::write(
        dir.join(format!(
            "{}-stdout.txt",
            trace_prefix, //
        )),
        &stdout,
    );
    let _ = std::fs::write(
        dir.join(format!(
            "{}-stderr.txt",
            trace_prefix, //
        )),
        &stderr,
    );

    Ok((code, stdout, stderr))
}

/// Run enrollment-validation sub-assertions against BUV.
fn rbtchf_run_ev(dir: &Path, enrollment: &str, subs: &[zrbtchf_Sub]) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    let tinder = rbtchf_tinder_sources(&root);

    for (i, sub) in subs.iter().enumerate() {
        let script = format!(
            "set -euo pipefail\n{}zbuv_kindle\nzbuv_reset_enrollment\n{}\n{}\n{}",
            tinder,
            enrollment,
            sub.setup,
            sub.command, //
        );

        match rbtchf_run_bash(
            &root,
            &script,
            dir,
            &format!(
                "sub-{}",
                i, //
            ),
        ) {
            Ok((code, _, stderr)) => {
                if code != sub.expect_code {
                    return rbtcee_Verdict::Fail(format!(
                        "{}: expected exit {}, got {}\nstderr:\n{}",
                        sub.label,
                        sub.expect_code,
                        code,
                        stderr, //
                    ));
                }
            }
            Err(e) => {
                return rbtcee_Verdict::Fail(format!(
                    "{}: {}",
                    sub.label,
                    e, //
                ));
            }
        }
    }
    rbtcee_Verdict::Pass
}

/// Run a tabtarget and check exit 0.
fn rbtchf_run_tt(
    project_root: &Path,
    colophon: &str,
    args: &[&str],
    dir: &Path,
    label: &str,
) -> Result<(), String> {
    let tt = rbtcei_find_tabtarget_global(project_root, colophon)?;
    let output = rbtdri_rooted_tabtarget_command(&tt, dir)?
        .args(args)
        .current_dir(project_root)
        .output()
        .map_err(|e| {
            format!(
                "{}: failed to run {}: {}",
                label,
                tt.display(),
                e, //
            )
        })?;

    let code = output.status.code().unwrap_or(-1);
    let _ = std::fs::write(
        dir.join(format!(
            "{}-stdout.txt",
            label, //
        )),
        &output.stdout,
    );
    let _ = std::fs::write(
        dir.join(format!(
            "{}-stderr.txt",
            label, //
        )),
        &output.stderr,
    );

    if code != 0 {
        return Err(format!(
            "{}: {} exited {} — {}",
            label,
            colophon,
            code,
            String::from_utf8_lossy(&output.stderr), //
        ));
    }
    Ok(())
}

/// Run a tabtarget expected to exit with a specific non-zero code. Asserts the
/// exact exit code rather than bare non-zero, closing the wrong-reason hole:
/// a harness breakage exits off-band and fails the case loud. Invocation errors
/// (tabtarget not found, launcher failure) still propagate as Err.
fn rbtchf_run_tt_neg(
    project_root: &Path,
    colophon: &str,
    args: &[&str],
    dir: &Path,
    label: &str,
    expect_code: i32,
) -> Result<(), String> {
    let tt = rbtcei_find_tabtarget_global(project_root, colophon)?;
    let output = rbtdri_rooted_tabtarget_command(&tt, dir)?
        .args(args)
        .current_dir(project_root)
        .output()
        .map_err(|e| {
            format!(
                "{}: failed to run {}: {}",
                label,
                tt.display(),
                e, //
            )
        })?;

    let code = output.status.code().unwrap_or(-1);
    let _ = std::fs::write(
        dir.join(format!(
            "{}-stdout.txt",
            label, //
        )),
        &output.stdout,
    );
    let _ = std::fs::write(
        dir.join(format!(
            "{}-stderr.txt",
            label, //
        )),
        &output.stderr,
    );

    if code != expect_code {
        return Err(format!(
            "{}: {} expected exit {}, got {}\nstderr:\n{}",
            label,
            colophon,
            expect_code,
            code,
            String::from_utf8_lossy(&output.stderr), //
        ));
    }
    Ok(())
}

// ── Enrollment-validation cases ─────────────────────────────

// --- Length types ---

fn rbtchf_ev_string_valid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Strings\"\n\
         buv_string_enroll TEST_NAME 1 20 \"Test name\"\n\
         buv_string_enroll TEST_DESC 3 50 \"Test description\"",
        &[zrbtchf_Sub::zrbtdrf_ok(
            "valid strings",
            "export TEST_NAME=\"hello\"\nexport TEST_DESC=\"a valid description\"",
        )],
    )
}

fn rbtchf_ev_string_empty_optional(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Strings\"\n\
         buv_string_enroll TEST_OPT 0 20 \"Optional field\"",
        &[zrbtchf_Sub::zrbtdrf_ok(
            "empty optional",
            "export TEST_OPT=\"\"",
        )],
    )
}

fn rbtchf_ev_string_too_short(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Strings\"\n\
         buv_string_enroll TEST_NAME 5 20 \"Test name\"",
        &[zrbtchf_Sub::zrbtdrf_fatal(
            "too short",
            "export TEST_NAME=\"ab\"",
        )],
    )
}

fn rbtchf_ev_string_too_long(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Strings\"\n\
         buv_string_enroll TEST_NAME 1 5 \"Test name\"",
        &[zrbtchf_Sub::zrbtdrf_fatal(
            "too long",
            "export TEST_NAME=\"toolongvalue\"",
        )],
    )
}

fn rbtchf_ev_string_empty_required(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Strings\"\n\
         buv_string_enroll TEST_NAME 1 20 \"Test name\"",
        &[zrbtchf_Sub::zrbtdrf_fatal(
            "empty required",
            "export TEST_NAME=\"\"",
        )],
    )
}

fn rbtchf_ev_xname_valid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Xnames\"\n\
         buv_xname_enroll TEST_IDENT 2 12 \"Identifier\"",
        &[
            zrbtchf_Sub::zrbtdrf_ok("standard xname", "export TEST_IDENT=\"myName\""),
            zrbtchf_Sub::zrbtdrf_ok("underscore and hyphen", "export TEST_IDENT=\"my_var-1\""),
        ],
    )
}

fn rbtchf_ev_xname_invalid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Xnames\"\n\
         buv_xname_enroll TEST_IDENT 2 12 \"Identifier\"",
        &[
            zrbtchf_Sub::zrbtdrf_fatal("starts with digit", "export TEST_IDENT=\"1bad\""),
            zrbtchf_Sub::zrbtdrf_fatal("contains dot", "export TEST_IDENT=\"my.name\""),
            zrbtchf_Sub::zrbtdrf_fatal("too short", "export TEST_IDENT=\"x\""),
            zrbtchf_Sub::zrbtdrf_fatal("too long", "export TEST_IDENT=\"abcdefghijklm\""),
        ],
    )
}

fn rbtchf_ev_gname_valid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Gnames\"\n\
         buv_gname_enroll TEST_PROJECT 3 20 \"Project ID\"",
        &[zrbtchf_Sub::zrbtdrf_ok(
            "valid gname",
            "export TEST_PROJECT=\"my-project-01\"",
        )],
    )
}

fn rbtchf_ev_gname_invalid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Gnames\"\n\
         buv_gname_enroll TEST_PROJECT 3 20 \"Project ID\"",
        &[
            zrbtchf_Sub::zrbtdrf_fatal("uppercase", "export TEST_PROJECT=\"MyProject\""),
            zrbtchf_Sub::zrbtdrf_fatal("ends with hyphen", "export TEST_PROJECT=\"my-project-\""),
            zrbtchf_Sub::zrbtdrf_fatal("starts with digit", "export TEST_PROJECT=\"1project\""),
        ],
    )
}

fn rbtchf_ev_fqin_valid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"FQINs\"\n\
         buv_fqin_enroll TEST_IMAGE 5 100 \"Image reference\"",
        &[zrbtchf_Sub::zrbtdrf_ok(
            "valid fqin",
            "export TEST_IMAGE=\"us-central1-docker.pkg.dev/my-proj/repo/image:latest\"",
        )],
    )
}

fn rbtchf_ev_fqin_invalid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"FQINs\"\n\
         buv_fqin_enroll TEST_IMAGE 5 100 \"Image reference\"",
        &[
            zrbtchf_Sub::zrbtdrf_fatal("special char", "export TEST_IMAGE=\".invalid/path\""),
            zrbtchf_Sub::zrbtdrf_fatal("empty", "export TEST_IMAGE=\"\""),
        ],
    )
}

// --- Choice types ---

fn rbtchf_ev_bool_valid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Booleans\"\n\
         buv_bool_enroll TEST_ENABLED \"Feature enabled\"",
        &[
            zrbtchf_Sub::zrbtdrf_ok("value 1", "export TEST_ENABLED=\"1\""),
            zrbtchf_Sub::zrbtdrf_ok("value 0", "export TEST_ENABLED=\"0\""),
        ],
    )
}

fn rbtchf_ev_bool_invalid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Booleans\"\n\
         buv_bool_enroll TEST_ENABLED \"Feature enabled\"",
        &[
            zrbtchf_Sub::zrbtdrf_fatal("string true", "export TEST_ENABLED=\"true\""),
            zrbtchf_Sub::zrbtdrf_fatal("string yes", "export TEST_ENABLED=\"yes\""),
            zrbtchf_Sub::zrbtdrf_fatal("number 2", "export TEST_ENABLED=\"2\""),
        ],
    )
}

fn rbtchf_ev_bool_empty(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Booleans\"\n\
         buv_bool_enroll TEST_ENABLED \"Feature enabled\"",
        &[zrbtchf_Sub::zrbtdrf_fatal(
            "empty",
            "export TEST_ENABLED=\"\"",
        )],
    )
}

fn rbtchf_ev_enum_valid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Enums\"\n\
         buv_enum_enroll TEST_MODE \"Operating mode\" debug release test",
        &[
            zrbtchf_Sub::zrbtdrf_ok("first choice", "export TEST_MODE=\"debug\""),
            zrbtchf_Sub::zrbtdrf_ok("last choice", "export TEST_MODE=\"test\""),
        ],
    )
}

fn rbtchf_ev_enum_invalid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Enums\"\n\
         buv_enum_enroll TEST_MODE \"Operating mode\" debug release test",
        &[
            zrbtchf_Sub::zrbtdrf_fatal("not a choice", "export TEST_MODE=\"production\""),
            zrbtchf_Sub::zrbtdrf_fatal("case mismatch", "export TEST_MODE=\"Debug\""),
        ],
    )
}

fn rbtchf_ev_enum_empty(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Enums\"\n\
         buv_enum_enroll TEST_MODE \"Operating mode\" debug release test",
        &[zrbtchf_Sub::zrbtdrf_fatal("empty", "export TEST_MODE=\"\"")],
    )
}

// --- Numeric types ---

fn rbtchf_ev_decimal_valid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Numerics\"\n\
         buv_decimal_enroll TEST_COUNT 1 100 \"Item count\"",
        &[
            zrbtchf_Sub::zrbtdrf_ok("at minimum", "export TEST_COUNT=\"1\""),
            zrbtchf_Sub::zrbtdrf_ok("at maximum", "export TEST_COUNT=\"100\""),
            zrbtchf_Sub::zrbtdrf_ok("mid-range", "export TEST_COUNT=\"50\""),
        ],
    )
}

fn rbtchf_ev_decimal_below(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Numerics\"\n\
         buv_decimal_enroll TEST_COUNT 1 100 \"Item count\"",
        &[zrbtchf_Sub::zrbtdrf_fatal(
            "below minimum",
            "export TEST_COUNT=\"0\"",
        )],
    )
}

fn rbtchf_ev_decimal_above(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Numerics\"\n\
         buv_decimal_enroll TEST_COUNT 1 100 \"Item count\"",
        &[zrbtchf_Sub::zrbtdrf_fatal(
            "above maximum",
            "export TEST_COUNT=\"101\"",
        )],
    )
}

fn rbtchf_ev_decimal_empty(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Numerics\"\n\
         buv_decimal_enroll TEST_COUNT 1 100 \"Item count\"",
        &[zrbtchf_Sub::zrbtdrf_fatal(
            "empty",
            "export TEST_COUNT=\"\"",
        )],
    )
}

fn rbtchf_ev_ipv4_valid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Network\"\n\
         buv_ipv4_enroll TEST_ADDR \"Server address\"",
        &[zrbtchf_Sub::zrbtdrf_ok(
            "valid address",
            "export TEST_ADDR=\"192.168.1.1\"",
        )],
    )
}

fn rbtchf_ev_ipv4_invalid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Network\"\n\
         buv_ipv4_enroll TEST_ADDR \"Server address\"",
        &[
            zrbtchf_Sub::zrbtdrf_fatal("not dotted-quad", "export TEST_ADDR=\"not-an-ip\""),
            zrbtchf_Sub::zrbtdrf_fatal("empty", "export TEST_ADDR=\"\""),
        ],
    )
}

fn rbtchf_ev_port_valid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Network\"\n\
         buv_port_enroll TEST_PORT \"Service port\"",
        &[
            zrbtchf_Sub::zrbtdrf_ok("common port", "export TEST_PORT=\"8080\""),
            zrbtchf_Sub::zrbtdrf_ok("minimum port", "export TEST_PORT=\"1\""),
            zrbtchf_Sub::zrbtdrf_ok("maximum port", "export TEST_PORT=\"65535\""),
        ],
    )
}

fn rbtchf_ev_port_invalid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Network\"\n\
         buv_port_enroll TEST_PORT \"Service port\"",
        &[
            zrbtchf_Sub::zrbtdrf_fatal("zero", "export TEST_PORT=\"0\""),
            zrbtchf_Sub::zrbtdrf_fatal("above max", "export TEST_PORT=\"65536\""),
            zrbtchf_Sub::zrbtdrf_fatal("empty", "export TEST_PORT=\"\""),
        ],
    )
}

// --- Reference types ---

const RBTCHF_VALID_DIGEST: &str =
    "sha256:abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789";

fn rbtchf_ev_odref_valid(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    let enrollment = format!(
        "set -euo pipefail\n{}zbuv_kindle\nzbuv_reset_enrollment\n\
         buv_regime_enroll \"TEST\"\nbuv_group_enroll \"References\"\n\
         buv_odref_enroll TEST_IMAGE \"Container image\"",
        rbtchf_tinder_sources(&root), //
    );
    let d = RBTCHF_VALID_DIGEST;

    let subs: &[(&str, &str)] = &[
        (
            "standard registry",
            &format!(
                "docker.io/library/alpine@{}",
                d, //
            ),
        ),
        (
            "multi-level repo",
            &format!(
                "us-central1-docker.pkg.dev/my-proj/my-repo/tool@{}",
                d, //
            ),
        ),
        (
            "registry with port",
            &format!(
                "registry.local:5000/myimage@{}",
                d, //
            ),
        ),
    ];

    for (i, (label, image)) in subs.iter().enumerate() {
        let script = format!(
            "{}\nexport TEST_IMAGE=\"{}\"\nbuv_vet \"TEST\"",
            enrollment,
            image, //
        );
        match rbtchf_run_bash(
            &root,
            &script,
            dir,
            &format!(
                "sub-{}",
                i, //
            ),
        ) {
            Ok((0, _, _)) => {}
            Ok((code, _, _)) => {
                return rbtcee_Verdict::Fail(format!(
                    "{}: expected ok, got exit {}",
                    label,
                    code, //
                ));
            }
            Err(e) => {
                return rbtcee_Verdict::Fail(format!(
                    "{}: {}",
                    label,
                    e, //
                ));
            }
        }
    }
    rbtcee_Verdict::Pass
}

fn rbtchf_ev_odref_no_digest(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"References\"\n\
         buv_odref_enroll TEST_IMAGE \"Container image\"",
        &[zrbtchf_Sub::zrbtdrf_fatal(
            "tag only",
            "export TEST_IMAGE=\"docker.io/library/alpine:latest\"",
        )],
    )
}

fn rbtchf_ev_odref_malformed(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"References\"\n\
         buv_odref_enroll TEST_IMAGE \"Container image\"",
        &[
            zrbtchf_Sub::zrbtdrf_fatal("wrong algorithm",
                "export TEST_IMAGE=\"docker.io/library/alpine@md5:abcdef0123456789\""),
            zrbtchf_Sub::zrbtdrf_fatal("short hex",
                "export TEST_IMAGE=\"docker.io/library/alpine@sha256:abcdef\""),
            zrbtchf_Sub::zrbtdrf_fatal("uppercase hex",
                "export TEST_IMAGE=\"docker.io/library/alpine@sha256:ABCDEF0123456789abcdef0123456789abcdef0123456789abcdef0123456789\""),
        ],
    )
}

fn rbtchf_ev_odref_empty(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"References\"\n\
         buv_odref_enroll TEST_IMAGE \"Container image\"",
        &[zrbtchf_Sub::zrbtdrf_fatal(
            "empty",
            "export TEST_IMAGE=\"\"",
        )],
    )
}

// --- List types ---

fn rbtchf_ev_list_string_valid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Lists\"\n\
         buv_list_string_enroll TEST_TAGS 2 10 \"Tags\"",
        &[zrbtchf_Sub::zrbtdrf_ok(
            "valid items",
            "export TEST_TAGS=\"foo bar baz\"",
        )],
    )
}

fn rbtchf_ev_list_string_empty(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Lists\"\n\
         buv_list_string_enroll TEST_TAGS 2 10 \"Tags\"",
        &[zrbtchf_Sub::zrbtdrf_ok(
            "empty list",
            "export TEST_TAGS=\"\"",
        )],
    )
}

fn rbtchf_ev_list_string_bad_item(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Lists\"\n\
         buv_list_string_enroll TEST_TAGS 3 10 \"Tags\"",
        &[
            zrbtchf_Sub::zrbtdrf_fatal("item too short", "export TEST_TAGS=\"good ab okay\""),
            zrbtchf_Sub::zrbtdrf_fatal(
                "item too long",
                "export TEST_TAGS=\"good toolongvalue okay\"",
            ),
        ],
    )
}

fn rbtchf_ev_list_ipv4_valid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Lists\"\n\
         buv_list_ipv4_enroll TEST_SERVERS \"Server addresses\"",
        &[zrbtchf_Sub::zrbtdrf_ok(
            "valid addresses",
            "export TEST_SERVERS=\"192.168.1.1 10.0.0.1 172.16.0.1\"",
        )],
    )
}

fn rbtchf_ev_list_ipv4_invalid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Lists\"\n\
         buv_list_ipv4_enroll TEST_SERVERS \"Server addresses\"",
        &[zrbtchf_Sub::zrbtdrf_fatal(
            "bad address",
            "export TEST_SERVERS=\"192.168.1.1 not-an-ip 10.0.0.1\"",
        )],
    )
}

fn rbtchf_ev_list_ipv4_empty(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Lists\"\n\
         buv_list_ipv4_enroll TEST_SERVERS \"Server addresses\"",
        &[zrbtchf_Sub::zrbtdrf_ok(
            "empty list",
            "export TEST_SERVERS=\"\"",
        )],
    )
}

fn rbtchf_ev_list_gname_valid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Lists\"\n\
         buv_list_gname_enroll TEST_PROJECTS 3 20 \"Project IDs\"",
        &[zrbtchf_Sub::zrbtdrf_ok(
            "valid names",
            "export TEST_PROJECTS=\"my-project other-proj test-01\"",
        )],
    )
}

fn rbtchf_ev_list_gname_invalid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Lists\"\n\
         buv_list_gname_enroll TEST_PROJECTS 3 20 \"Project IDs\"",
        &[zrbtchf_Sub::zrbtdrf_fatal(
            "uppercase in item",
            "export TEST_PROJECTS=\"my-project BadName test-01\"",
        )],
    )
}

// --- Gating ---

fn rbtchf_ev_gate_active_valid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Gated Features\"\n\
         buv_enum_enroll TEST_MODE \"Feature mode\" enabled disabled\n\
         buv_gate_enroll TEST_MODE enabled\n\
         buv_port_enroll TEST_PORT \"Feature port\"",
        &[zrbtchf_Sub::zrbtdrf_ok(
            "gate active valid",
            "export TEST_MODE=\"enabled\"\nexport TEST_PORT=\"8080\"",
        )],
    )
}

fn rbtchf_ev_gate_active_invalid(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Gated Features\"\n\
         buv_enum_enroll TEST_MODE \"Feature mode\" enabled disabled\n\
         buv_gate_enroll TEST_MODE enabled\n\
         buv_port_enroll TEST_PORT \"Feature port\"",
        &[zrbtchf_Sub::zrbtdrf_fatal(
            "gate active invalid",
            "export TEST_MODE=\"enabled\"\nexport TEST_PORT=\"0\"",
        )],
    )
}

fn rbtchf_ev_gate_inactive(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Gated Features\"\n\
         buv_enum_enroll TEST_MODE \"Feature mode\" enabled disabled\n\
         buv_gate_enroll TEST_MODE enabled\n\
         buv_port_enroll TEST_PORT \"Feature port\"",
        &[zrbtchf_Sub::zrbtdrf_ok(
            "gate inactive skips",
            "export TEST_MODE=\"disabled\"\nexport TEST_PORT=\"invalid-not-checked\"",
        )],
    )
}

fn rbtchf_ev_gate_multi(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\n\
         buv_group_enroll \"Core\"\n\
         buv_xname_enroll TEST_NAME 2 12 \"Service name\"\n\
         buv_group_enroll \"Feature A\"\n\
         buv_enum_enroll TEST_FEAT_A \"Feature A mode\" on off\n\
         buv_gate_enroll TEST_FEAT_A on\n\
         buv_port_enroll TEST_FEAT_A_PORT \"Feature A port\"\n\
         buv_group_enroll \"Feature B\"\n\
         buv_enum_enroll TEST_FEAT_B \"Feature B mode\" on off\n\
         buv_gate_enroll TEST_FEAT_B on\n\
         buv_string_enroll TEST_FEAT_B_LABEL 1 20 \"Feature B label\"",
        &[
            zrbtchf_Sub::zrbtdrf_ok(
                "A on, B off",
                "export TEST_NAME=\"myservice\"\n\
                 export TEST_FEAT_A=\"on\"\nexport TEST_FEAT_A_PORT=\"9090\"\n\
                 export TEST_FEAT_B=\"off\"\nexport TEST_FEAT_B_LABEL=\"\"",
            ),
            zrbtchf_Sub::zrbtdrf_ok(
                "both on",
                "export TEST_NAME=\"myservice\"\n\
                 export TEST_FEAT_A=\"on\"\nexport TEST_FEAT_A_PORT=\"9090\"\n\
                 export TEST_FEAT_B=\"on\"\nexport TEST_FEAT_B_LABEL=\"hello\"",
            ),
        ],
    )
}

// --- Enforce/Report ---

fn rbtchf_ev_enforce_all_pass(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Core\"\n\
         buv_xname_enroll TEST_NAME 2 12 \"Name\"\n\
         buv_bool_enroll TEST_FLAG \"Flag\"\n\
         buv_decimal_enroll TEST_COUNT 1 10 \"Count\"",
        &[zrbtchf_Sub::zrbtdrf_ok(
            "all pass",
            "export TEST_NAME=\"myname\"\nexport TEST_FLAG=\"1\"\nexport TEST_COUNT=\"5\"",
        )],
    )
}

fn rbtchf_ev_enforce_first_bad(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Core\"\n\
         buv_xname_enroll TEST_NAME 2 12 \"Name\"\n\
         buv_bool_enroll TEST_FLAG \"Flag\"\n\
         buv_decimal_enroll TEST_COUNT 1 10 \"Count\"",
        &[
            zrbtchf_Sub::zrbtdrf_fatal(
                "first var invalid",
                "export TEST_NAME=\"1\"\nexport TEST_FLAG=\"1\"\nexport TEST_COUNT=\"5\"",
            ),
            zrbtchf_Sub::zrbtdrf_fatal(
                "middle var invalid",
                "export TEST_NAME=\"myname\"\nexport TEST_FLAG=\"maybe\"\nexport TEST_COUNT=\"5\"",
            ),
            zrbtchf_Sub::zrbtdrf_fatal(
                "last var invalid",
                "export TEST_NAME=\"myname\"\nexport TEST_FLAG=\"1\"\nexport TEST_COUNT=\"99\"",
            ),
        ],
    )
}

fn rbtchf_ev_report_all_pass(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Core\"\n\
         buv_xname_enroll TEST_NAME 2 12 \"Name\"\n\
         buv_bool_enroll TEST_FLAG \"Flag\"",
        &[zrbtchf_Sub::zrbtdrf_ok_cmd(
            "all pass report",
            "export TEST_NAME=\"myname\"\nexport TEST_FLAG=\"0\"",
            "buv_report \"TEST\" \"All-pass report\"",
        )],
    )
}

fn rbtchf_ev_report_mixed(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Core\"\n\
         buv_xname_enroll TEST_NAME 2 12 \"Name\"\n\
         buv_bool_enroll TEST_FLAG \"Flag\"",
        &[zrbtchf_Sub::zrbtdrf_fatal_cmd(
            "mixed report",
            "export TEST_NAME=\"myname\"\nexport TEST_FLAG=\"bad\"",
            "buv_report \"TEST\" \"Mixed report\"",
            RBTCHF_REPORT_NONZERO,
        )],
    )
}

fn rbtchf_ev_report_gated(dir: &Path) -> rbtcee_Verdict {
    rbtchf_run_ev(
        dir,
        "buv_regime_enroll \"TEST\"\nbuv_group_enroll \"Gated\"\n\
         buv_enum_enroll TEST_MODE \"Mode\" on off\n\
         buv_gate_enroll TEST_MODE on\n\
         buv_port_enroll TEST_PORT \"Port\"",
        &[zrbtchf_Sub::zrbtdrf_ok_cmd(
            "gated report passes",
            "export TEST_MODE=\"off\"\nexport TEST_PORT=\"\"",
            "buv_report \"TEST\" \"Gated report\"",
        )],
    )
}

fn rbtchf_ev_multiscope(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    // Two-scope enrollment: ALPHA and BETA
    let enrollment = format!(
        "set -euo pipefail\n{}zbuv_kindle\nzbuv_reset_enrollment\n\
         buv_regime_enroll \"ALPHA\"\nbuv_group_enroll \"Alpha Vars\"\n\
         buv_bool_enroll TEST_ALPHA_FLAG \"Alpha flag\"\n\
         buv_regime_enroll \"BETA\"\nbuv_group_enroll \"Beta Vars\"\n\
         buv_bool_enroll TEST_BETA_FLAG \"Beta flag\"\n\
         export TEST_ALPHA_FLAG=\"1\"\nexport TEST_BETA_FLAG=\"bad\"\n",
        rbtchf_tinder_sources(&root), //
    );

    // Sub 1: vet ALPHA passes (BETA is bad but not in scope)
    let script1 = format!(
        "{}buv_vet \"ALPHA\"",
        enrollment, //
    );
    match rbtchf_run_bash(&root, &script1, dir, "sub-0") {
        Ok((code, _, _)) if code == 0 => {}
        Ok((code, _, _)) => {
            return rbtcee_Verdict::Fail(format!(
                "alpha scope: expected ok, got exit {}",
                code, //
            ));
        }
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "alpha scope: {}",
                e, //
            ));
        }
    }

    // Sub 2: vet BETA fails at the buv enrollment gate (band_enroll)
    let script2 = format!(
        "{}buv_vet \"BETA\"",
        enrollment, //
    );
    match rbtchf_run_bash(&root, &script2, dir, "sub-1") {
        Ok((code, _, _)) if code == RBTGEB_BUSX_ENROLL_DENTIL => {}
        Ok((code, _, stderr)) => {
            return rbtcee_Verdict::Fail(format!(
                "beta scope: expected exit {}, got {}\nstderr:\n{}",
                RBTGEB_BUSX_ENROLL_DENTIL,
                code,
                stderr, //
            ));
        }
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "beta scope: {}",
                e, //
            ));
        }
    }

    rbtcee_Verdict::Pass
}

// ── Regime-validation cases ─────────────────────────────────

// Env-var name consts — single source of truth for prefix-related env vars
// referenced across rv_rbrr negatives and rs_rbrr_nonempty_prefix smoke.
const RBTCHF_VAR_RBRD_CLOUD_PREFIX: &str = "RBRD_CLOUD_PREFIX";
const RBTCHF_VAR_RBRR_RUNTIME_PREFIX: &str = "RBRR_RUNTIME_PREFIX";

// Expected RBGL_HALLMARKS_ROOT value — must match RBGC_GAR_CATEGORY_HALLMARKS.
const RBTCHF_VAL_HALLMARKS_ROOT: &str = "rbi_hm";

// --- Positive tests ---

fn rbtchf_rv_rbrr_repo(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    match rbtchf_run_tt(&root, RBTGEC_VALIDATE_REPO, &[], dir, "rbrr-repo-validate") {
        Ok(()) => rbtcee_Verdict::Pass,
        Err(e) => rbtcee_Verdict::Fail(e),
    }
}

fn rbtchf_rv_rbrv_all_vessels(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };

    // Discover vessels: source rbrr.env to get RBRR_VESSEL_DIR, scan it
    let rbk = root.join(RBTCHF_RBK_ROOT);
    let tinder = rbtchf_tinder_sources(&root);
    let rbk_p = rbtcep_native_to_posix(&rbk);
    let script = format!(
        "set -euo pipefail\n\
         {}\
         source '{}/rbc0/rbcc_constants.sh'\n\
         source '{}/rbg0/rbgc_constants.sh'\n\
         source '{}/rbr0/rbrr_regime.sh'\n\
         source '{}/rbr0/rbrd_regime.sh'\n\
         source '{}/rbd0/rbdc_derived.sh'\n\
         zbuv_kindle\nzrbcc_kindle\n\
         source \"${{PWD}}/{moorings}/rbrr.env\"\n\
         source \"${{PWD}}/{moorings}/rbrd.env\"\n\
         zrbrr_kindle\nzrbrd_kindle\nzrbrr_enforce\nzrbrd_enforce\nzrbdc_kindle\n\
         echo \"${{RBRR_VESSEL_DIR}}\"",
        tinder,
        rbk_p,
        rbk_p,
        rbk_p,
        rbk_p,
        rbk_p,
        moorings = crate::rbtgec_consts::RBTGEC_MOORINGS_DIR, //
    );

    let vessel_dir = match rbtchf_run_bash(&root, &script, dir, "rbrv-discover") {
        Ok((0, stdout, _)) => stdout.trim().to_string(),
        Ok((code, _, _)) => {
            return rbtcee_Verdict::Fail(format!(
                "vessel discovery failed (exit {})",
                code, //
            ));
        }
        Err(e) => return rbtcee_Verdict::Fail(e),
    };

    let entries = match std::fs::read_dir(&vessel_dir) {
        Ok(e) => e,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot read {}: {}",
                vessel_dir,
                e, //
            ));
        }
    };

    let mut found = false;
    for entry in entries.filter_map(|e| e.ok()) {
        let path = entry.path();
        if path.is_dir() && path.join(RBTGEC_RBRV_FILE).exists() {
            found = true;
            let sigil = entry.file_name().to_string_lossy().to_string();
            if let Err(e) = rbtchf_run_tt(
                &root,
                RBTGEC_VALIDATE_VESSEL,
                &[&sigil],
                dir,
                &format!(
                    "rbrv-{}-validate",
                    sigil, //
                ),
            ) {
                return rbtcee_Verdict::Fail(e);
            }
        }
    }

    if !found {
        return rbtcee_Verdict::Fail(format!(
            "no vessels found in {}",
            vessel_dir, //
        ));
    }
    rbtcee_Verdict::Pass
}

fn rbtchf_rv_rbrn_all_nameplates(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };

    // Discover nameplates by listing rbmm_moorings/*/rbrn.env
    let rbk_dir = root.join(crate::rbtgec_consts::RBTGEC_MOORINGS_DIR);
    let entries = match std::fs::read_dir(&rbk_dir) {
        Ok(e) => e,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot read {}: {}",
                crate::rbtgec_consts::RBTGEC_MOORINGS_DIR,
                e, //
            ));
        }
    };

    let mut found = false;
    for entry in entries.filter_map(|e| e.ok()) {
        let path = entry.path();
        if path.is_dir() && path.join("rbrn.env").exists() {
            found = true;
            let inscription = entry.file_name().to_string_lossy().to_string();
            let moniker = inscription
                .strip_prefix(crate::rbtgec_consts::RBTGEC_NAMEPLATE_SPRUE)
                .unwrap_or(&inscription)
                .to_string();
            if let Err(e) = rbtchf_run_tt(
                &root,
                RBTGEC_VALIDATE_NAMEPLATE,
                &[&moniker],
                dir,
                &format!(
                    "rbrn-{}-validate",
                    moniker, //
                ),
            ) {
                return rbtcee_Verdict::Fail(e);
            }
        }
    }

    if !found {
        return rbtcee_Verdict::Fail(format!(
            "no nameplates found in {}/",
            crate::rbtgec_consts::RBTGEC_MOORINGS_DIR, //
        ));
    }
    rbtcee_Verdict::Pass
}

// ── Regime-smoke cases ──────────────────────────────────────

fn rbtchf_rs_render_validate(
    dir: &Path,
    render: &str,
    validate: &str,
    label: &str,
) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    if let Err(e) = rbtchf_run_tt(
        &root,
        render,
        &[],
        dir,
        &format!(
            "{}-render",
            label, //
        ),
    ) {
        return rbtcee_Verdict::Fail(e);
    }
    if let Err(e) = rbtchf_run_tt(
        &root,
        validate,
        &[],
        dir,
        &format!(
            "{}-validate",
            label, //
        ),
    ) {
        return rbtcee_Verdict::Fail(e);
    }
    rbtcee_Verdict::Pass
}

fn rbtchf_rs_burc(dir: &Path) -> rbtcee_Verdict {
    rbtchf_rs_render_validate(dir, BUWGC_RC_RENDER, BUWGC_RC_VALIDATE, "burc")
}

fn rbtchf_rs_burs(dir: &Path) -> rbtcee_Verdict {
    rbtchf_rs_render_validate(dir, BUWGC_RS_RENDER, BUWGC_RS_VALIDATE, "burs")
}

fn rbtchf_rs_rbrn(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };

    // Discover nameplates by listing rbmm_moorings/*/rbrn.env
    let rbk_dir = root.join(crate::rbtgec_consts::RBTGEC_MOORINGS_DIR);
    let entries = match std::fs::read_dir(&rbk_dir) {
        Ok(e) => e,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot read {}: {}",
                crate::rbtgec_consts::RBTGEC_MOORINGS_DIR,
                e, //
            ));
        }
    };

    let mut found = false;
    for entry in entries.filter_map(|e| e.ok()) {
        let path = entry.path();
        if path.is_dir() && path.join("rbrn.env").exists() {
            found = true;
            let inscription = entry.file_name().to_string_lossy().to_string();
            let moniker = inscription
                .strip_prefix(crate::rbtgec_consts::RBTGEC_NAMEPLATE_SPRUE)
                .unwrap_or(&inscription)
                .to_string();
            if let Err(e) = rbtchf_run_tt(
                &root,
                RBTGEC_RENDER_NAMEPLATE,
                &[&moniker],
                dir,
                &format!(
                    "rbrn-{}-render",
                    moniker, //
                ),
            ) {
                return rbtcee_Verdict::Fail(e);
            }
            if let Err(e) = rbtchf_run_tt(
                &root,
                RBTGEC_VALIDATE_NAMEPLATE,
                &[&moniker],
                dir,
                &format!(
                    "rbrn-{}-validate",
                    moniker, //
                ),
            ) {
                return rbtcee_Verdict::Fail(e);
            }
        }
    }

    if !found {
        return rbtcee_Verdict::Fail(format!(
            "no nameplates found in {}/",
            crate::rbtgec_consts::RBTGEC_MOORINGS_DIR, //
        ));
    }
    rbtcee_Verdict::Pass
}

fn rbtchf_rs_rbrr(dir: &Path) -> rbtcee_Verdict {
    rbtchf_rs_render_validate(dir, RBTGEC_RENDER_REPO, RBTGEC_VALIDATE_REPO, "rbrr")
}

fn rbtchf_rs_rbrr_nonempty_prefix(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    let rbk = root.join(RBTCHF_RBK_ROOT);

    let tinder = rbtchf_tinder_sources(&root);
    let rbk_p = rbtcep_native_to_posix(&rbk);
    let script = format!(
        "set -euo pipefail\n\
         {}\
         source '{}/rbc0/rbcc_constants.sh'\n\
         source '{}/rbg0/rbgc_constants.sh'\n\
         source '{}/rbr0/rbrr_regime.sh'\n\
         source '{}/rbr0/rbrd_regime.sh'\n\
         source '{}/rbg0/rbgl_layout.sh'\n\
         zbuv_kindle\nzrbcc_kindle\nzrbgc_kindle\n\
         source \"${{PWD}}/{moorings}/rbrr.env\"\n\
         source \"${{PWD}}/{moorings}/rbrd.env\"\n\
         {cloud_var}=\"acme-\"\n\
         {runtime_var}=\"acme-\"\n\
         zrbrr_kindle\nzrbrd_kindle\nzrbrr_enforce\nzrbrd_enforce\nzrbgl_kindle\n\
         echo \"hallmarks_root=${{RBGL_HALLMARKS_ROOT}}\"\n\
         echo \"runtime_prefix=${{{runtime_var}}}\"",
        tinder,
        rbk_p,
        rbk_p,
        rbk_p,
        rbk_p,
        rbk_p,
        cloud_var = RBTCHF_VAR_RBRD_CLOUD_PREFIX,
        runtime_var = RBTCHF_VAR_RBRR_RUNTIME_PREFIX,
        moorings = crate::rbtgec_consts::RBTGEC_MOORINGS_DIR, //
    );

    match rbtchf_run_bash(&root, &script, dir, "rbrr-nonempty-prefix") {
        Ok((0, stdout, _)) => {
            let expected_line = format!(
                "hallmarks_root={}",
                RBTCHF_VAL_HALLMARKS_ROOT, //
            );
            let hallmarks_ok = stdout.lines().any(|l| l.trim() == expected_line);
            let runtime_ok = stdout.lines().any(|l| l.trim() == "runtime_prefix=acme-");
            if !hallmarks_ok {
                return rbtcee_Verdict::Fail(format!(
                    "RBGL_HALLMARKS_ROOT did not match category constant; stdout:\n{}",
                    stdout, //
                ));
            }
            if !runtime_ok {
                return rbtcee_Verdict::Fail(format!(
                    "RBRR_RUNTIME_PREFIX did not propagate; stdout:\n{}",
                    stdout, //
                ));
            }
            rbtcee_Verdict::Pass
        }
        Ok((code, _, stderr)) => {
            rbtcee_Verdict::Fail(format!(
                "kindle failed (exit {}); stderr:\n{}",
                code,
                stderr, //
            ))
        }
        Err(e) => rbtcee_Verdict::Fail(e),
    }
}

fn rbtchf_rs_rbrv(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };

    // Discover vessels: source rbrr.env to get RBRR_VESSEL_DIR, scan it
    let rbk = root.join(RBTCHF_RBK_ROOT);

    let tinder = rbtchf_tinder_sources(&root);
    let rbk_p = rbtcep_native_to_posix(&rbk);
    let script = format!(
        "set -euo pipefail\n\
         {}\
         source '{}/rbc0/rbcc_constants.sh'\n\
         source '{}/rbg0/rbgc_constants.sh'\n\
         source '{}/rbr0/rbrr_regime.sh'\n\
         source '{}/rbr0/rbrd_regime.sh'\n\
         source '{}/rbd0/rbdc_derived.sh'\n\
         zbuv_kindle\nzrbcc_kindle\n\
         source \"${{PWD}}/{moorings}/rbrr.env\"\n\
         source \"${{PWD}}/{moorings}/rbrd.env\"\n\
         zrbrr_kindle\nzrbrd_kindle\nzrbrr_enforce\nzrbrd_enforce\nzrbdc_kindle\n\
         echo \"${{RBRR_VESSEL_DIR}}\"",
        tinder,
        rbk_p,
        rbk_p,
        rbk_p,
        rbk_p,
        rbk_p,
        moorings = crate::rbtgec_consts::RBTGEC_MOORINGS_DIR, //
    );

    let vessel_dir = match rbtchf_run_bash(&root, &script, dir, "rbrv-discover") {
        Ok((0, stdout, _)) => stdout.trim().to_string(),
        Ok((code, _, _)) => {
            return rbtcee_Verdict::Fail(format!(
                "vessel discovery failed (exit {})",
                code, //
            ));
        }
        Err(e) => return rbtcee_Verdict::Fail(e),
    };

    let entries = match std::fs::read_dir(&vessel_dir) {
        Ok(e) => e,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot read {}: {}",
                vessel_dir,
                e, //
            ));
        }
    };

    let mut found = false;
    for entry in entries.filter_map(|e| e.ok()) {
        let path = entry.path();
        if path.is_dir() && path.join(RBTGEC_RBRV_FILE).exists() {
            found = true;
            let sigil = entry.file_name().to_string_lossy().to_string();
            if let Err(e) = rbtchf_run_tt(
                &root,
                RBTGEC_RENDER_VESSEL,
                &[&sigil],
                dir,
                &format!(
                    "rbrv-{}-render",
                    sigil, //
                ),
            ) {
                return rbtcee_Verdict::Fail(e);
            }
            if let Err(e) = rbtchf_run_tt(
                &root,
                RBTGEC_VALIDATE_VESSEL,
                &[&sigil],
                dir,
                &format!(
                    "rbrv-{}-validate",
                    sigil, //
                ),
            ) {
                return rbtcee_Verdict::Fail(e);
            }
        }
    }

    if !found {
        return rbtcee_Verdict::Fail(format!(
            "no vessels found in {}",
            vessel_dir, //
        ));
    }
    rbtcee_Verdict::Pass
}

fn rbtchf_rs_rbrp(dir: &Path) -> rbtcee_Verdict {
    rbtchf_rs_render_validate(dir, RBTGEC_RENDER_PAYOR, RBTGEC_VALIDATE_PAYOR, "rbrp")
}

fn rbtchf_rs_burd(dir: &Path) -> rbtcee_Verdict {
    // BURD dispatch environment verification — invoke a minimal tabtarget
    // (buw-rcv is fast, side-effect-free) and confirm the dispatch machinery
    // ran successfully. The original bash test verified BURD sentinel+enforce
    // inside a live dispatch context; here we verify dispatch works by observing
    // a tabtarget that goes through the full BUK dispatch path.
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    if let Err(e) = rbtchf_run_tt(&root, BUWGC_RC_VALIDATE, &[], dir, "burd-dispatch") {
        return rbtcee_Verdict::Fail(e);
    }
    rbtcee_Verdict::Pass
}

// ── Tabtarget-refusal cases ─────────────────────────────────

/// rbw-dU empty-arg refusal. Invoking rbw-dU with no argument must die
/// non-zero and emit the rbw-dl pointer (operator discovery for candidate
/// depot project IDs) rather than fail silent or opaque. BUW dispatch merges
/// stderr→stdout via `2>&1` (bud_dispatch.sh:372), so the captured
/// stdout carries the buc_warn/buc_info/buc_tabtarget/buc_die_now output
/// from rbgp_depot_unmake's no-arg branch in rbgp_payor.sh.
///
/// Pure shell, no GCP traffic — refusal lands before authenticate.
fn rbtchf_rs_unmake_empty_arg_refusal(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };

    let tt = match rbtcei_find_tabtarget_global(&root, RBTGEC_UNMAKE_DEPOT) {
        Ok(p) => p,
        Err(e) => return rbtcee_Verdict::Fail(e),
    };

    let mut cmd = match rbtdri_rooted_tabtarget_command(&tt, dir) {
        Ok(c) => c,
        Err(e) => return rbtcee_Verdict::Fail(e),
    };
    let output = match cmd.current_dir(&root).output() {
        Ok(o) => o,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "failed to run {}: {}",
                tt.display(),
                e, //
            ));
        }
    };

    let stdout = String::from_utf8_lossy(&output.stdout).into_owned();
    let stderr = String::from_utf8_lossy(&output.stderr).into_owned();
    let code = output.status.code().unwrap_or(-1);
    let _ = std::fs::write(dir.join("empty-arg-stdout.txt"), &stdout);
    let _ = std::fs::write(dir.join("empty-arg-stderr.txt"), &stderr);

    if code == 0 {
        return rbtcee_Verdict::Fail(format!(
            "{} exited 0 with no argument — empty-arg refusal contract violated",
            RBTGEC_UNMAKE_DEPOT, //
        ));
    }

    let combined = format!(
        "{}{}",
        stdout,
        stderr, //
    );
    if !combined.contains(RBTGEC_LIST_DEPOT) {
        return rbtcee_Verdict::Fail(format!(
            "{} empty-arg refusal did not point at {} for operator discovery\n\
             stdout:\n{}\n\nstderr:\n{}",
            RBTGEC_UNMAKE_DEPOT,
            RBTGEC_LIST_DEPOT,
            stdout,
            stderr, //
        ));
    }

    rbtcee_Verdict::Pass
}

/// Credless-guard proof — the suite-invariant case. A deliberate cloud
/// verb (rbw-iJ, registry delete) invoked from a reveille-tier fixture must die
/// at the token-mint chokepoint with the credless band code: the guard env
/// arrives via `rbtcei_tabtarget_command` because this fixture is
/// `credless: true`, and `rbau_avow` rejects before touching the IdP or
/// any credential — so the verdict is identical on credentialed and bare
/// machines. The junk ref names a nonexistent namespace and the verb's
/// interactive confirm sits after the mint, so even a broken guard cannot
/// delete anything — the case just fails loud on the wrong exit code.
fn rbtchf_rs_credless_guard_mint_refusal(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };

    let tt = match rbtcei_find_tabtarget_global(&root, RBTGEC_JETTISON_IMAGE) {
        Ok(p) => p,
        Err(e) => return rbtcee_Verdict::Fail(e),
    };

    let mut cmd = match rbtdri_rooted_tabtarget_command(&tt, dir) {
        Ok(c) => c,
        Err(e) => return rbtcee_Verdict::Fail(e),
    };
    let output = match cmd
        .arg("rbi_xx/credless-guard-proof:none")
        .current_dir(&root)
        .output()
    {
        Ok(o) => o,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "failed to run {}: {}",
                tt.display(),
                e, //
            ));
        }
    };

    let stdout = String::from_utf8_lossy(&output.stdout).into_owned();
    let stderr = String::from_utf8_lossy(&output.stderr).into_owned();
    let code = output.status.code().unwrap_or(-1);
    let _ = std::fs::write(dir.join("credless-guard-stdout.txt"), &stdout);
    let _ = std::fs::write(dir.join("credless-guard-stderr.txt"), &stderr);

    if code != RBTGEB_CREDLESS_DENTIL {
        return rbtcee_Verdict::Fail(format!(
            "{} under the credless guard exited {} — expected the credless band \
             code {} from the token-mint gate\nstdout:\n{}\n\nstderr:\n{}",
            RBTGEC_JETTISON_IMAGE,
            code,
            RBTGEB_CREDLESS_DENTIL,
            stdout,
            stderr, //
        ));
    }

    rbtcee_Verdict::Pass
}

// ── Dockerfile-hygiene cases ────────────────────────────────
//
// Drives the Dockerfile FROM-line hygiene contract through the rbw-fhc and
// rbw-fhv tabtargets — exercising the contract surface, not module internals.
// Eight synthetic cases (5 positive, 3 negative) feed inline Dockerfile bodies
// to rbw-fhc; one all-vessels case iterates real conjure vessels through
// rbw-fhv with a Rust-side counter that fails verdict on zero iterations.

const RBTCHF_DH_BODY_PARAMETERIZED: &str = "FROM ${RBF_IMAGE_1}\n";
const RBTCHF_DH_BODY_SCRATCH: &str = "FROM scratch\n";
const RBTCHF_DH_BODY_MULTISTAGE_AS: &str = "FROM ${RBF_IMAGE_1} AS builder\n";
const RBTCHF_DH_BODY_EMPTY: &str = "";
const RBTCHF_DH_BODY_COMMENTS_ONLY: &str = "# top-level comment\n# another comment\n";
const RBTCHF_DH_BODY_HARDCODED_LITERAL: &str = "FROM python:3.12-slim\n";
const RBTCHF_DH_BODY_TAB_IN_FROM: &str = "FROM\t${RBF_IMAGE_1}\n";
const RBTCHF_DH_BODY_TRAILING_BACKSLASH: &str = "FROM ${RBF_IMAGE_1} \\\n";

fn rbtchf_dh_run_synthetic(
    dir: &Path,
    label: &str,
    body: &str,
    expect_code: i32,
) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    let dockerfile = dir.join(format!(
        "{}-Dockerfile",
        label, //
    ));
    if let Err(e) = std::fs::write(&dockerfile, body) {
        return rbtcee_Verdict::Fail(format!(
            "{}: write Dockerfile failed: {}",
            label,
            e, //
        ));
    }
    let path_str = dockerfile.to_string_lossy().into_owned();
    let result = if expect_code == 0 {
        rbtchf_run_tt(
            &root,
            RBTGEC_HYGIENE_CHECK_DOCKERFILE,
            &[&path_str],
            dir,
            label,
        )
    } else {
        rbtchf_run_tt_neg(
            &root,
            RBTGEC_HYGIENE_CHECK_DOCKERFILE,
            &[&path_str],
            dir,
            label,
            expect_code,
        )
    };
    match result {
        Ok(()) => rbtcee_Verdict::Pass,
        Err(e) => rbtcee_Verdict::Fail(e),
    }
}

fn rbtchf_dh_accept_parameterized(dir: &Path) -> rbtcee_Verdict {
    rbtchf_dh_run_synthetic(
        dir,
        "dh-accept-parameterized",
        RBTCHF_DH_BODY_PARAMETERIZED,
        0,
    )
}

fn rbtchf_dh_accept_scratch(dir: &Path) -> rbtcee_Verdict {
    rbtchf_dh_run_synthetic(dir, "dh-accept-scratch", RBTCHF_DH_BODY_SCRATCH, 0)
}

fn rbtchf_dh_accept_multistage_as(dir: &Path) -> rbtcee_Verdict {
    rbtchf_dh_run_synthetic(
        dir,
        "dh-accept-multistage-as",
        RBTCHF_DH_BODY_MULTISTAGE_AS,
        0,
    )
}

fn rbtchf_dh_accept_empty(dir: &Path) -> rbtcee_Verdict {
    rbtchf_dh_run_synthetic(dir, "dh-accept-empty", RBTCHF_DH_BODY_EMPTY, 0)
}

fn rbtchf_dh_accept_comments_only(dir: &Path) -> rbtcee_Verdict {
    rbtchf_dh_run_synthetic(
        dir,
        "dh-accept-comments-only",
        RBTCHF_DH_BODY_COMMENTS_ONLY,
        0,
    )
}

fn rbtchf_dh_reject_hardcoded_literal(dir: &Path) -> rbtcee_Verdict {
    rbtchf_dh_run_synthetic(
        dir,
        "dh-reject-hardcoded-literal",
        RBTCHF_DH_BODY_HARDCODED_LITERAL,
        RBTGEB_DOCKERFILE_HYGIENE_DENTIL,
    )
}

fn rbtchf_dh_reject_tab_in_from(dir: &Path) -> rbtcee_Verdict {
    rbtchf_dh_run_synthetic(
        dir,
        "dh-reject-tab-in-from",
        RBTCHF_DH_BODY_TAB_IN_FROM,
        RBTGEB_DOCKERFILE_HYGIENE_DENTIL,
    )
}

fn rbtchf_dh_reject_trailing_backslash(dir: &Path) -> rbtcee_Verdict {
    rbtchf_dh_run_synthetic(
        dir,
        "dh-reject-trailing-backslash",
        RBTCHF_DH_BODY_TRAILING_BACKSLASH,
        RBTGEB_DOCKERFILE_HYGIENE_DENTIL,
    )
}

fn rbtchf_dh_all_vessels_pass(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };

    // Resolve RBRR_VESSEL_DIR via one-shot bash (kindle ceremony unavoidable
    // for derived-path resolution).
    let rbk = root.join(RBTCHF_RBK_ROOT);
    let tinder = rbtchf_tinder_sources(&root);
    let rbk_p = rbtcep_native_to_posix(&rbk);
    let resolve_script = format!(
        "set -euo pipefail\n\
         {}\
         source '{}/rbc0/rbcc_constants.sh'\n\
         source '{}/rbg0/rbgc_constants.sh'\n\
         source '{}/rbr0/rbrr_regime.sh'\n\
         source '{}/rbr0/rbrd_regime.sh'\n\
         source '{}/rbd0/rbdc_derived.sh'\n\
         zbuv_kindle\nzrbcc_kindle\n\
         source \"${{PWD}}/{moorings}/rbrr.env\"\n\
         source \"${{PWD}}/{moorings}/rbrd.env\"\n\
         zrbrr_kindle\nzrbrd_kindle\nzrbrr_enforce\nzrbrd_enforce\nzrbdc_kindle\n\
         printf '%s' \"${{RBRR_VESSEL_DIR}}\"",
        tinder,
        rbk_p,
        rbk_p,
        rbk_p,
        rbk_p,
        rbk_p,
        moorings = crate::rbtgec_consts::RBTGEC_MOORINGS_DIR, //
    );
    let vessel_dir = match rbtchf_run_bash(&root, &resolve_script, dir, "resolve-vessel-dir") {
        Ok((0, stdout, _)) => stdout,
        Ok((code, _, stderr)) => {
            return rbtcee_Verdict::Fail(format!(
                "resolve RBRR_VESSEL_DIR failed (exit {}): {}",
                code,
                stderr, //
            ));
        }
        Err(e) => return rbtcee_Verdict::Fail(e),
    };
    let vessel_dir = vessel_dir.trim();
    if vessel_dir.is_empty() {
        return rbtcee_Verdict::Fail("RBRR_VESSEL_DIR resolved to empty string".to_string());
    }

    let entries = match std::fs::read_dir(vessel_dir) {
        Ok(e) => e,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "read_dir({}) failed: {}",
                vessel_dir,
                e, //
            ));
        }
    };

    // rbw-fhv silently succeeds on non-conjure vessels (hygiene contract is
    // vacuously satisfied where there's no local Dockerfile), so theurge
    // iterates without pre-filtering — surface integrity stays intact and
    // no rbrv.env internals are touched here.
    let mut count: usize = 0;
    for entry in entries {
        let entry = match entry {
            Ok(e) => e,
            Err(e) => {
                return rbtcee_Verdict::Fail(format!(
                    "dir entry error: {}",
                    e, //
                ));
            }
        };
        let path = entry.path();
        if !path.is_dir() {
            continue;
        }
        if !path.join(RBTGEC_RBRV_FILE).is_file() {
            continue;
        }
        let sigil = match path.file_name().and_then(|s| s.to_str()) {
            Some(s) => s.to_string(),
            None => continue,
        };

        if let Err(e) = rbtchf_run_tt(
            &root,
            RBTGEC_HYGIENE_CHECK_VESSEL,
            &[&sigil],
            dir,
            &format!(
                "vessel-{}",
                sigil, //
            ),
        ) {
            return rbtcee_Verdict::Fail(e);
        }
        count += 1;
    }

    if count == 0 {
        return rbtcee_Verdict::Fail(format!(
            "zero vessels iterated under {} — busted RBRR_VESSEL_DIR resolution",
            vessel_dir, //
        ));
    }

    rbtcee_Verdict::Pass
}

// ── Foundry-path cases ──────────────────────────────────────
//
// Drives buc_native_path_capture directly: source buc_command.sh, force
// BURD_OSTYPE, assert the normalized stdout (or, for the bare-absolute
// unsurveyed shape, that the capture returns non-zero). The normalizer is
// sentinel-free and reads only its argument plus BURD_OSTYPE, so this stays a
// dependency-free unit test — no foundry kindle, no regime, no credentials —
// and exercises the Cygwin transform on any host by forcing the platform fact.

fn rbtchf_np_run(
    dir: &Path,
    label: &str,
    ostype: &str,
    input: &str,
    expect: Option<&str>,
) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    let buc = root.join(RBTCHF_BUC_COMMAND);

    let assertion = match expect {
        Some(out) => format!(
            "test \"$(buc_native_path_capture '{}')\" = '{}'",
            input,
            out, //
        ),
        None => format!(
            "buc_native_path_capture '{}'",
            input, //
        ),
    };
    let script = format!(
        "set -euo pipefail\nsource '{}'\nexport BURD_OSTYPE='{}'\n{}",
        rbtcep_native_to_posix(&buc),
        ostype,
        assertion, //
    );

    let expect_ok = expect.is_some();
    match rbtchf_run_bash(&root, &script, dir, label) {
        Ok((code, _, _)) => {
            let ok = code == 0;
            if ok == expect_ok {
                rbtcee_Verdict::Pass
            } else if expect_ok {
                rbtcee_Verdict::Fail(format!(
                    "{}: expected ok, got exit {}",
                    label,
                    code, //
                ))
            } else {
                rbtcee_Verdict::Fail(format!(
                    "{}: expected non-zero (unsurveyed), got exit 0",
                    label, //
                ))
            }
        }
        Err(e) => rbtcee_Verdict::Fail(format!(
            "{}: {}",
            label,
            e, //
        )),
    }
}

fn rbtchf_np_cygdrive_transform(dir: &Path) -> rbtcee_Verdict {
    rbtchf_np_run(
        dir,
        "np-cygdrive-transform",
        "cygwin",
        "/cygdrive/c/Users/foo",
        Some("c:/Users/foo"),
    )
}

fn rbtchf_np_relative_passthrough(dir: &Path) -> rbtcee_Verdict {
    rbtchf_np_run(
        dir,
        "np-relative-passthrough",
        "cygwin",
        "rbmv_vessels/rbev_busybox",
        Some("rbmv_vessels/rbev_busybox"),
    )
}

fn rbtchf_np_native_passthrough(dir: &Path) -> rbtcee_Verdict {
    rbtchf_np_run(
        dir,
        "np-native-passthrough",
        "cygwin",
        "c:/Users/foo",
        Some("c:/Users/foo"),
    )
}

fn rbtchf_np_offcygwin_identity(dir: &Path) -> rbtcee_Verdict {
    rbtchf_np_run(
        dir,
        "np-offcygwin-identity",
        "linux-gnu",
        "/cygdrive/c/Users/foo",
        Some("/cygdrive/c/Users/foo"),
    )
}

fn rbtchf_np_bare_absolute_unsurveyed(dir: &Path) -> rbtcee_Verdict {
    rbtchf_np_run(
        dir,
        "np-bare-absolute-unsurveyed",
        "cygwin",
        "/etc/hosts",
        None,
    )
}

// ── Redon-tick cases ────────────────────────────────────────
//
// Drives the build poll's mid-flight re-don — the don, then zrbfcb_redon_tick
// (rbfcb_host.sh) judging its status — at the lapsed-sederunt branch,
// deterministically and credless: RBRR_SECRETS_DIR is pointed at an empty
// scratch dir between the regime's source and its kindle, so the sederunt cache resolves to
// nothing under it, the don's sederunt
// read misses before any network touch, and the tick must die with the
// novate advisory. The furnish
// ceremony mirrors rbau_cli's zrbau_furnish —
// committed regime files only; BURD_TEMP_DIR is supplied directly since no
// dispatch runs here. (The positive — the tick firing on cadence in a real
// short build — rides the hallmark-lifecycle ordain under the
// RBCC_tweak_redon_cadence seam, picket tier.)

/// Lapse-advisory fragment asserted on the tick's death. Mirror:
/// rbfcb_host.sh `zrbfcb_redon_tick` buc_die_now line — same literal.
const RBTCHF_RT_LAPSE_FRAGMENT: &str = "sederunt lapsed mid-build";

fn rbtchf_rt_lapse_advisory(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    let dir_p = rbtcep_native_to_posix(dir);
    let buc_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUC_COMMAND));
    let buym_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUYM_YELP));
    let bubc_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUBC_CONSTANTS));
    let buv_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUV_VALIDATION));
    let burd_p = rbtcep_native_to_posix(&root.join(RBTCHF_BURD_REGIME));
    let rbk_p = rbtcep_native_to_posix(&root.join(RBTCHF_RBK_ROOT));

    let script = format!(
        "set -euo pipefail\n\
         BURD_TEMP_DIR='{dir_p}'\n\
         BURD_MOORINGS_DIR='{moorings}'\n\
         source '{buc_p}'\n\
         source '{buym_p}'\n\
         source '{bubc_p}'\n\
         source '{buv_p}'\n\
         source '{burd_p}'\n\
         source '{rbk_p}/rbr0/rbrr_regime.sh'\n\
         source '{rbk_p}/rbr0/rbrd_regime.sh'\n\
         source '{rbk_p}/rbr0/rbrf_regime.sh'\n\
         source '{rbk_p}/rbr0/rbrw_regime.sh'\n\
         source '{rbk_p}/rbc0/rbcc_constants.sh'\n\
         source '{rbk_p}/rbg0/rbgc_constants.sh'\n\
         source '{rbk_p}/rbd0/rbdc_derived.sh'\n\
         source '{rbk_p}/rbg0/rbgo_oauth.sh'\n\
         source '{rbk_p}/rbu0/rbuh_http.sh'\n\
         source '{rbk_p}/rba0/rbau_auth.sh'\n\
         source '{rbk_p}/rbf0/rbfcb_host.sh'\n\
         zbuv_kindle\n\
         zburd_kindle\n\
         source \"${{PWD}}/{moorings}/rbrr.env\"\n\
         RBRR_SECRETS_DIR='{dir_p}/secrets-no-sederunt'\n\
         mkdir -p \"${{RBRR_SECRETS_DIR}}\"\n\
         source \"${{PWD}}/{moorings}/rbrd.env\"\n\
         zrbrr_kindle\n\
         zrbrd_kindle\n\
         zrbrr_enforce\n\
         zrbrd_enforce\n\
         zrbcc_kindle\n\
         zrbgc_kindle\n\
         zrbdc_kindle\n\
         zrbgo_kindle\n\
         zrbuh_kindle\n\
         zrbau_kindle\n\
         rbcc_source_active_rbrf_flint \"${{RBRR_ACTIVE_FOEDUS:-}}\"\n\
         source \"${{RBCC_rbrw_file}}\"\n\
         zrbrf_kindle\n\
         zrbrw_kindle\n\
         z_don_rc=0\n\
         zSECRET_probe=$(rbau_don_capture \"${{RBCC_mantle_director}}\") || z_don_rc=$?\n\
         zrbfcb_redon_tick 'LapseProbe' 'poll 1' \"${{z_don_rc}}\"\n",
        moorings = crate::rbtgec_consts::RBTGEC_MOORINGS_DIR, //
    );

    match rbtchf_run_bash(&root, &script, dir, "rt-lapse-advisory") {
        Ok((code, stdout, stderr)) => {
            if code == 0 {
                return rbtcee_Verdict::Fail(
                    "rt-lapse-advisory: expected the tick to die on a lapsed sederunt, got exit 0"
                        .to_string(),
                );
            }
            if !stdout.contains(RBTCHF_RT_LAPSE_FRAGMENT)
                && !stderr.contains(RBTCHF_RT_LAPSE_FRAGMENT)
            {
                return rbtcee_Verdict::Fail(format!(
                    "rt-lapse-advisory: exit {} without the lapse advisory '{}':\nstderr:\n{}",
                    code,
                    RBTCHF_RT_LAPSE_FRAGMENT,
                    stderr, //
                ));
            }
            rbtcee_Verdict::Pass
        }
        Err(e) => rbtcee_Verdict::Fail(format!(
            "rt-lapse-advisory: {}",
            e, //
        )),
    }
}

// RBr_3f4.
fn rbtdrf_rt_don_recovery(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => return rbtcee_Verdict::Fail(e.to_string()),
    };
    let dir_p = rbtcep_native_to_posix(dir);
    let rbk_p = rbtcep_native_to_posix(&root.join(RBTCHF_RBK_ROOT));
    let script = format!("set -euo pipefail\nmock_root='{dir_p}'\nmock_rbk='{rbk_p}'\n",)
        + r#"
source "${mock_rbk}/rba0/rbau_auth.sh"
source "${mock_rbk}/rbg0/rbgc_constants.sh"
zrbgc_kindle
zrbau_sentinel() { :; }
zrbrf_sentinel() { :; }
zrbcc_sentinel() { :; }
zrbdc_sentinel() { :; }
zrbuh_sentinel() { :; }
buc_log_args() { printf '%s\n' "${*}" >> "${mock_dir}/diagnostics"; }
buc_warn() { printf '%s\n' "${*}" >&2; }
RBCC_mantle_governor=rbpa_governor
RBCC_mantle_director=rbpa_director
RBCC_mantle_retriever=rbpa_retriever
RBCC_account_mantle_governor=rbma-governor
RBCC_account_mantle_director=rbma-director
RBCC_account_mantle_retriever=rbma-retriever
RBCC_noun_sederunt_lettrine=Session
RBDC_DEPOT_PROJECT_ID=mock-depot

zrbau_sederunt_read_capture() {
  local z_n
  z_n=$(<"${mock_dir}/reads")
  z_n=$((z_n + 1))
  printf '%s\n' "${z_n}" > "${mock_dir}/reads"
  test "${z_n}" -le "${mock_live_reads}" || return 1
  printf '%s\n' 'mock-federated-secret'
}
rbuh_request_capture() {
  local z_n
  z_n=$(<"${mock_dir}/requests")
  z_n=$((z_n + 1))
  printf '%s\n' "${z_n}" > "${mock_dir}/requests"
  test "${1}" = POST || return 99
  test "${3}" = mock-federated-secret || return 99
  test "${4}" = $'x-goog-user-project: mock-depot\nContent-Type: application/json' || return 99
  jq -e --arg scope "${RBGC_SCOPE_CLOUD_PLATFORM}" '.scope == [$scope]' "${6}" > "${mock_dir}/scope-check" || return 99
  if test "${mock_mode}" = request_time && test "${z_n}" -eq 1; then command sleep 3; fi
  if test "${mock_mode}" = transport; then return 28; fi
  local z_code="${mock_codes[z_n-1]:-403}"
  case "${z_code}" in
    200)
      if test "${mock_mode}" = empty_token; then
        printf '%s\n%s' '{}' 200
      else
        printf '%s\n%s' '{"accessToken":"mock-mantle-secret"}' 200
      fi ;;
    *) printf '{"error":{"message":"mock denial"}}\n%s' "${z_code}" ;;
  esac
}
sleep() {
  printf '%s\n' "${1}" >> "${mock_dir}/sleeps"
  test "${mock_mode}" != sleep_failure || return 1
  if test "${mock_mode}" = oversleep; then
    SECONDS=$((SECONDS + RBGC_PROPAGATION_DEADLINE_SEC))
  else
    SECONDS=$((SECONDS + ${1}))
  fi
}

for mock_case in success recover returning permanent unauthorized throttled server transport empty_token absent expired oversleep sleep_failure request_time unknown; do
  (
    mock_dir="${mock_root}/${mock_case}"
    mkdir -p "${mock_dir}"
    printf '0\n' > "${mock_dir}/requests"
    printf '0\n' > "${mock_dir}/reads"
    : > "${mock_dir}/sleeps"
    ZRBAU_FED_DON_BODY_FILE="${mock_dir}/body.json"
    ZRBAU_FED_CURL_STDERR_FILE="${mock_dir}/curl.stderr"
    ZRBAU_FED_JQ_STDERR_FILE="${mock_dir}/jq.stderr"
    mock_mode="${mock_case}"
    mock_live_reads=100
    mock_codes=(200)
    mock_expected=0
    mock_requests=1
    mock_identity="${RBCC_mantle_director}"
    case "${mock_case}" in
      recover) mock_codes=(403 200); mock_requests=2 ;;
      returning) mock_codes=(200 403 200); mock_requests=3 ;;
      permanent) mock_codes=(403); mock_expected="${RBCG_ADMISSION_DENTIL}"; mock_requests=23 ;;
      unauthorized) mock_codes=(401); mock_expected=1 ;;
      throttled) mock_codes=(429); mock_expected=1 ;;
      server) mock_codes=(500); mock_expected=1 ;;
      transport|empty_token) mock_expected=1 ;;
      absent) mock_live_reads=0; mock_expected=1; mock_requests=0 ;;
      expired) mock_codes=(403 200); mock_live_reads=1; mock_expected=1 ;;
      oversleep) mock_codes=(403 200); mock_expected="${RBCG_ADMISSION_DENTIL}" ;;
      sleep_failure) mock_codes=(403 200); mock_expected=1 ;;
      request_time) mock_codes=(403 200); mock_requests=2 ;;
      unknown) mock_identity=unknown; mock_expected=1; mock_requests=0 ;;
    esac
    if test "${mock_case}" = returning; then
      mock_first=$(rbau_don_capture "${mock_identity}")
      test "${mock_first}" = mock-mantle-secret || exit 90
    fi
    mock_status=0
    mock_result=$(rbau_don_capture "${mock_identity}") || mock_status=$?
    test "${mock_status}" -eq "${mock_expected}" || {
      printf 'case %s: status %s expected %s\n' "${mock_case}" "${mock_status}" "${mock_expected}" >&2
      exit 90
    }
    test "$(<"${mock_dir}/requests")" -eq "${mock_requests}" || {
      printf 'case %s: requests %s expected %s\n' "${mock_case}" "$(<"${mock_dir}/requests")" "${mock_requests}" >&2
      exit 91
    }
    if test "${mock_status}" -eq 0; then
      test "${mock_result}" = mock-mantle-secret || exit 92
    else
      test -z "${mock_result}" || exit 93
    fi
    case "${mock_case}" in
      recover|returning|expired|oversleep|sleep_failure|request_time) test "$(<"${mock_dir}/sleeps")" = 3 || exit 94 ;;
      permanent)
        mock_expected_sleeps=$'3\n6\n12'
        for ((mock_i=0; mock_i<19; mock_i++)); do mock_expected_sleeps="${mock_expected_sleeps}"$'\n20'; done
        test "$(<"${mock_dir}/sleeps")" = "${mock_expected_sleeps}" || exit 94
        test "$(<"${mock_dir}/reads")" -eq "${mock_requests}" || exit 95 ;;
      *) test ! -s "${mock_dir}/sleeps" || exit 94 ;;
    esac
    if test "${mock_case}" = request_time; then
      grep -E 'attempt 1 at [3-9]s' "${mock_dir}/diagnostics" || exit 97
    fi
    if test "${mock_case}" = expired; then
      test "$(<"${mock_dir}/reads")" -eq 2 || exit 98
    fi
    if grep -r -E 'mock-(federated|mantle)-secret' "${mock_dir}"; then exit 96; fi
    printf 'pass %s\n' "${mock_case}"
  ) || exit "${?}"
done
"#;
    match rbtchf_run_bash(&root, &script, dir, "rt-mint-recovery") {
        Ok((0, _, _)) => rbtcee_Verdict::Pass,
        Ok((code, stdout, stderr)) => rbtcee_Verdict::Fail(format!(
            "mint recovery exited {}:\n{}\n{}",
            code,
            stdout,
            stderr, //
        )),
        Err(e) => rbtcee_Verdict::Fail(e),
    }
}

// Don refusal words. The guard every dying caller of the two mantle token
// captures takes, rbau_don_die (rbau_auth.sh), is handed each status a capture
// returns and must keep its exit while saying on the terminal what the don's
// transcript says. Credless and deterministic: each status is set by a bare
// `(exit N)` ahead of the guard, so no capture runs and nothing is reached. The
// furnish mirrors the lapse-advisory case above, kindling rbau and its
// dependencies over the committed regime files; no door is launched.

/// Transcript path the plain failure must name. Fabricated: nothing writes it.
const RBTDRF_RT_DON_TRANSCRIPT: &str = "rbtdrf-don-transcript.txt";
/// Admission fragments. Mirror: rbau_auth.sh `rbau_don_die` admission
/// buc_reject — same literals.
const RBTDRF_RT_DON_SETTLING: &str = "after its bounded mint retries";
const RBTDRF_RT_DON_BREVET: &str = concat!(
    "a governor must ",
    crate::rbtgeb_breviary::rbtgeb_citizen_brevet_base!(),
    " you (rbw-pB)", //
);
/// Runway fragment. Mirror: rbau_auth.sh `rbau_don_die` runway buc_reject.
const RBTDRF_RT_DON_NOVATE: &str = concat!(
    crate::rbtgeb_breviary::rbtgeb_sederunt_novate_base!(),
    " a fresh one with rbw-aN", //
);
/// Plain-failure fragment. Mirror: rbau_auth.sh `rbau_don_die` buc_die_now.
const RBTDRF_RT_DON_CAUSE: &str = "its cause stands in the transcript: ";

fn rbtdrf_rt_don_refusal_words(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    let dir_p = rbtcep_native_to_posix(dir);
    let buc_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUC_COMMAND));
    let buym_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUYM_YELP));
    let bubc_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUBC_CONSTANTS));
    let buv_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUV_VALIDATION));
    let burd_p = rbtcep_native_to_posix(&root.join(RBTCHF_BURD_REGIME));
    let rbk_p = rbtcep_native_to_posix(&root.join(RBTCHF_RBK_ROOT));
    let transcript = format!(
        "{}/{}",
        dir_p,
        RBTDRF_RT_DON_TRANSCRIPT, //
    );

    // (label, status handed, exit expected, fragments the words must carry)
    let transcript_fragment = format!(
        "{}{}",
        RBTDRF_RT_DON_CAUSE,
        transcript, //
    );
    let statuses: [(&str, i32, i32, Vec<&str>); 3] = [
        (
            "admission",
            RBTGEB_ADMISSION_DENTIL,
            RBTGEB_ADMISSION_DENTIL,
            vec![RBTDRF_RT_DON_SETTLING, RBTDRF_RT_DON_BREVET],
        ),
        (
            "runway",
            RBTGEB_RUNWAY_DENTIL,
            RBTGEB_RUNWAY_DENTIL,
            vec![RBTDRF_RT_DON_NOVATE],
        ),
        ("plain", 1, 1, vec![transcript_fragment.as_str()]),
    ];

    for (label, status, expected, fragments) in statuses.iter() {
        let script = format!(
            "set -euo pipefail\n\
             BURD_TEMP_DIR='{dir_p}'\n\
             BURD_MOORINGS_DIR='{moorings}'\n\
             BURD_TRANSCRIPT='{transcript}'\n\
             source '{buc_p}'\n\
             source '{buym_p}'\n\
             source '{bubc_p}'\n\
             source '{buv_p}'\n\
             source '{burd_p}'\n\
             source '{rbk_p}/rbr0/rbrr_regime.sh'\n\
             source '{rbk_p}/rbr0/rbrd_regime.sh'\n\
             source '{rbk_p}/rbr0/rbrf_regime.sh'\n\
             source '{rbk_p}/rbr0/rbrw_regime.sh'\n\
             source '{rbk_p}/rbc0/rbcc_constants.sh'\n\
             source '{rbk_p}/rbg0/rbgc_constants.sh'\n\
             source '{rbk_p}/rbd0/rbdc_derived.sh'\n\
             source '{rbk_p}/rbg0/rbgo_oauth.sh'\n\
             source '{rbk_p}/rbu0/rbuh_http.sh'\n\
             source '{rbk_p}/rba0/rbau_auth.sh'\n\
             zbuv_kindle\n\
             zburd_kindle\n\
             source \"${{PWD}}/{moorings}/rbrr.env\"\n\
             source \"${{PWD}}/{moorings}/rbrd.env\"\n\
             zrbrr_kindle\n\
             zrbrd_kindle\n\
             zrbrr_enforce\n\
             zrbrd_enforce\n\
             zrbcc_kindle\n\
             zrbgc_kindle\n\
             zrbdc_kindle\n\
             zrbgo_kindle\n\
             zrbuh_kindle\n\
             zrbau_kindle\n\
             rbcc_source_active_rbrf_flint \"${{RBRR_ACTIVE_FOEDUS:-}}\"\n\
             source \"${{RBCC_rbrw_file}}\"\n\
             zrbrf_kindle\n\
             zrbrw_kindle\n\
             (exit {status}) || rbau_don_die \"${{RBCC_mantle_director}}\"\n",
            moorings = crate::rbtgec_consts::RBTGEC_MOORINGS_DIR, //
        );
        let trace = format!(
            "rt-mantle-refusal-{}",
            label, //
        );
        match rbtchf_run_bash(&root, &script, dir, &trace) {
            Ok((code, stdout, stderr)) => {
                let said = format!(
                    "{}{}",
                    stderr,
                    stdout, //
                );
                if code != *expected {
                    return rbtcee_Verdict::Fail(format!(
                        "rt-mantle-refusal: status {} ({}) left exit {}, expected {}:\n{}",
                        status,
                        label,
                        code,
                        expected,
                        said, //
                    ));
                }
                for fragment in fragments.iter() {
                    if !said.contains(fragment) {
                        return rbtcee_Verdict::Fail(format!(
                            "rt-mantle-refusal: status {} ({}) printed no '{}':\n{}",
                            status,
                            label,
                            fragment,
                            said, //
                        ));
                    }
                }
            }
            Err(e) => {
                return rbtcee_Verdict::Fail(format!(
                    "rt-mantle-refusal: {}: {}",
                    label,
                    e, //
                ));
            }
        }
    }
    rbtcee_Verdict::Pass
}

// Reliquary refusal at use. A vessel's reliquary stands vacant until the yoke
// writes it, so the tool-image resolve every ordain and ensconce passes through
// must refuse a vacant one, naming the acts that fill it in their order: the
// conclave that captures a reliquary, then the yoke that writes its touchmark
// into every vessel. The furnish ceremony mirrors rbfd0_cli's zrbfd0_furnish in
// the order it keeps, kindling only what zrbfc0_kindle and the zipper need over
// the committed regime files; BURD_* are supplied directly since no dispatch
// runs here, and no door is launched.

/// The tabtarget directory the zipper resolves a colophon's door in. Mirror:
/// burc.env BURC_TABTARGET_DIR — same literal.
const RBTDRF_RT_TABTARGET_DIR: &str = "tt";

fn rbtdrf_rt_vacant_reliquary_refusal(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    let dir_p = rbtcep_native_to_posix(dir);
    let buc_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUC_COMMAND));
    let buym_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUYM_YELP));
    let bubc_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUBC_CONSTANTS));
    let buv_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUV_VALIDATION));
    let burd_p = rbtcep_native_to_posix(&root.join(RBTCHF_BURD_REGIME));
    let buz_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUZ_ZIPPER));
    let rbk_p = rbtcep_native_to_posix(&root.join(RBTCHF_RBK_ROOT));

    let script = format!(
        "set -euo pipefail\n\
         BURD_TEMP_DIR='{dir_p}'\n\
         BURD_OUTPUT_DIR='{dir_p}'\n\
         BURD_MOORINGS_DIR='{moorings}'\n\
         BURD_TABTARGET_DIR='{tt}'\n\
         source '{buc_p}'\n\
         source '{buym_p}'\n\
         source '{bubc_p}'\n\
         source '{buv_p}'\n\
         source '{burd_p}'\n\
         source '{rbk_p}/rbc0/rbcc_constants.sh'\n\
         source '{rbk_p}/rbg0/rbgc_constants.sh'\n\
         source '{rbk_p}/rbg0/rbgd_depot.sh'\n\
         source '{rbk_p}/rbr0/rbrr_regime.sh'\n\
         source '{rbk_p}/rbr0/rbrd_regime.sh'\n\
         source '{rbk_p}/rbd0/rbdc_derived.sh'\n\
         source '{rbk_p}/rbf0/rbfc0_core.sh'\n\
         source '{buz_p}'\n\
         source '{rbk_p}/rbz0/rbz_zipper.sh'\n\
         zbuv_kindle\n\
         zburd_kindle\n\
         source \"${{PWD}}/{moorings}/rbrr.env\"\n\
         source \"${{PWD}}/{moorings}/rbrd.env\"\n\
         zrbcc_kindle\n\
         zrbrr_kindle\n\
         zrbrd_kindle\n\
         zrbdc_kindle\n\
         zrbgc_kindle\n\
         zrbgd_kindle\n\
         zrbfc0_kindle\n\
         zbuz_kindle\n\
         zrbz_kindle\n\
         RBRV_RELIQUARY=''\n\
         zrbfca_resolve_tool_images\n",
        moorings = crate::rbtgec_consts::RBTGEC_MOORINGS_DIR,
        tt = RBTDRF_RT_TABTARGET_DIR, //
    );

    match rbtchf_run_bash(&root, &script, dir, "rt-vacant-reliquary") {
        Ok((code, stdout, stderr)) => {
            let said = format!(
                "{}{}",
                stderr,
                stdout, //
            );
            if code == 0 {
                return rbtcee_Verdict::Fail(format!(
                    "rt-vacant-reliquary: expected the resolve to refuse a vacant reliquary, got exit 0:\n{}",
                    said, //
                ));
            }
            let conclave = format!(
                "{}.",
                RBTGEC_CONCLAVE_RELIQUARY, //
            );
            let yoke = format!(
                "{}.",
                RBTGEC_YOKE_RELIQUARY, //
            );
            match (said.find(&conclave), said.find(&yoke)) {
                (Some(c), Some(y)) if c < y => rbtcee_Verdict::Pass,
                (c, y) => rbtcee_Verdict::Fail(format!(
                    "rt-vacant-reliquary: exit {} without {} (at {:?}) ahead of {} (at {:?}):\n{}",
                    code,
                    conclave,
                    c,
                    yoke,
                    y,
                    said, //
                )),
            }
        }
        Err(e) => rbtcee_Verdict::Fail(format!(
            "rt-vacant-reliquary: {}",
            e, //
        )),
    }
}

// Builder named from the reliquary. A container builder created with no image
// named makes its driver pull the default builder image by its upstream name,
// which a pool with no public egress cannot always reach, so every step that
// creates one must name the cohort's builder member through the driver's image
// option. The case resolves the tools from a fixed touchmark, stitches a
// conjure (its about steps ride inside it) and assembles the vouch steps, then
// reads every builder-creating line of their scripts. A shell variable standing
// as the image is read through its assignment in the same script, the channel a
// spliced snippet takes. It kindles as the vacant-reliquary case does, adding
// the director module the stitcher belongs to, over a vessel state written
// directly in place of a vessel load; no door is launched and nothing is
// submitted.

/// The builder member's tool name. Mirror: rbgc_constants.sh
/// RBGC_RELIQUARY_TOOL_BUILDKIT — same literal.
const RBTDRF_BX_MEMBER_TOOL: &str = "buildkit";
/// A fixed reliquary touchmark; the resolve composes refs from it and checks
/// nothing in the registry.
const RBTDRF_BX_TOUCHMARK: &str = "r260101000000";
/// The text of a builder-creating command.
const RBTDRF_BX_CREATE: &str = "buildx create";
/// The driver option that names the builder image.
const RBTDRF_BX_IMAGE_OPT: &str = "image=";
/// Files the harness writes into the case dir.
const RBTDRF_BX_STITCH_SCRIPTS: &str = "bx-scripts-b.txt";
const RBTDRF_BX_STEPS_SCRIPTS: &str = "bx-scripts-v.txt";
const RBTDRF_BX_MEMBER_STEM: &str = "bx-member-stem.txt";

/// The image a builder-creating line names, read through one shell-variable
/// assignment in the same script where the line names a variable. None where
/// the line names no image.
fn rbtdrf_bx_named_image(line: &str, script: &str) -> Option<String> {
    let at = line.find(RBTDRF_BX_IMAGE_OPT)?;
    let value: String = line[at + RBTDRF_BX_IMAGE_OPT.len()..]
        .chars()
        .take_while(|c| !c.is_whitespace() && *c != '"' && *c != '\'')
        .collect();
    if value.is_empty() {
        return None;
    }
    let name = match value.strip_prefix("${").and_then(|v| v.strip_suffix('}')) {
        Some(n) => n,
        None => return Some(value),
    };
    let assign = format!(
        "{}=",
        name, //
    );
    script
        .lines()
        .map(str::trim)
        .find_map(|l| l.strip_prefix(assign.as_str()))
        .map(|v| v.trim_matches(|c| c == '"' || c == '\'').to_string())
}

/// Every builder-creating line of one stitch's scripts must name the member;
/// a stitch creating no builder fails, the reading being vacuous.
fn rbtdrf_bx_judge(label: &str, scripts: &str, member: &str) -> Result<usize, String> {
    let mut creates = 0;
    for line in scripts.lines().filter(|l| l.contains(RBTDRF_BX_CREATE)) {
        creates += 1;
        match rbtdrf_bx_named_image(line, scripts) {
            None => {
                return Err(format!(
                    "{}: a builder is created naming no image: {}",
                    label,
                    line.trim(), //
                ));
            }
            Some(named) if named != member => {
                return Err(format!(
                    "{}: a builder is created naming {} and not the member {}: {}",
                    label,
                    named,
                    member,
                    line.trim(), //
                ));
            }
            Some(_) => {}
        }
    }
    if creates == 0 {
        return Err(format!(
            "{}: the stitch creates no builder",
            label, //
        ));
    }
    Ok(creates)
}

fn rbtdrf_bx_builder_named(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    let dir_p = rbtcep_native_to_posix(dir);
    let buc_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUC_COMMAND));
    let buym_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUYM_YELP));
    let bubc_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUBC_CONSTANTS));
    let buv_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUV_VALIDATION));
    let burd_p = rbtcep_native_to_posix(&root.join(RBTCHF_BURD_REGIME));
    let rbk_p = rbtcep_native_to_posix(&root.join(RBTCHF_RBK_ROOT));

    let script = format!(
        "set -euo pipefail\n\
         BURD_TEMP_DIR='{dir_p}'\n\
         BURD_OUTPUT_DIR='{dir_p}'\n\
         BURD_MOORINGS_DIR='{moorings}'\n\
         BURD_TABTARGET_DIR='{tt}'\n\
         source '{buc_p}'\n\
         source '{buym_p}'\n\
         source '{bubc_p}'\n\
         source '{buv_p}'\n\
         source '{burd_p}'\n\
         source '{rbk_p}/rbc0/rbcc_constants.sh'\n\
         source '{rbk_p}/rbg0/rbgc_constants.sh'\n\
         source '{rbk_p}/rbg0/rbgl_layout.sh'\n\
         source '{rbk_p}/rbg0/rbgd_depot.sh'\n\
         source '{rbk_p}/rbr0/rbrr_regime.sh'\n\
         source '{rbk_p}/rbr0/rbrd_regime.sh'\n\
         source '{rbk_p}/rbd0/rbdc_derived.sh'\n\
         source '{rbk_p}/rbf0/rbfd0_director.sh'\n\
         zbuv_kindle\n\
         zburd_kindle\n\
         source \"${{PWD}}/{moorings}/rbrr.env\"\n\
         source \"${{PWD}}/{moorings}/rbrd.env\"\n\
         zrbcc_kindle\n\
         zrbrr_kindle\n\
         zrbrd_kindle\n\
         zrbdc_kindle\n\
         zrbgc_kindle\n\
         zrbgl_kindle\n\
         zrbgd_kindle\n\
         zrbfd0_kindle\n\
         RBRV_RELIQUARY='{touchmark}'\n\
         RBRV_CONJURE_DOCKERFILE='Dockerfile'\n\
         RBRV_CONJURE_PLATFORMS='linux/amd64 linux/arm64'\n\
         RBRV_EGRESS_MODE='rbnve_airgap'\n\
         zrbfca_resolve_tool_images_from \"${{RBRV_RELIQUARY}}\"\n\
         printf '%s' 'bx-vessel' > \"${{ZRBFC0_VESSEL_SIGIL_FILE}}\"\n\
         printf '%s' '{{\"commit\":\"0\",\"branch\":\"b\",\"repo\":\"r\"}}' > \"${{ZRBFC0_GIT_INFO_FILE}}\"\n\
         zrbfdb_stitch_build_json \"${{BURD_TEMP_DIR}}/bx-stitch-b.json\" 'h260101000000-r0' 'bx-context:tag'\n\
         zrbfca_assemble_vouch_steps \"${{BURD_TEMP_DIR}}/bx-steps-v.json\" \"${{BURD_TEMP_DIR}}/bx-v-\"\n\
         jq -r '.steps[].script // empty' \"${{BURD_TEMP_DIR}}/bx-stitch-b.json\" > \"${{BURD_TEMP_DIR}}/{stitch}\"\n\
         jq -r '.[].script // empty' \"${{BURD_TEMP_DIR}}/bx-steps-v.json\" > \"${{BURD_TEMP_DIR}}/{steps}\"\n\
         printf '%s' \"${{ZRBFC0_REGISTRY_HOST}}/${{ZRBFC0_REGISTRY_PATH}}/${{RBGL_LODES_ROOT}}/${{RBRV_RELIQUARY}}:${{RBGC_LODE_TAG_SPRUE}}\" > \"${{BURD_TEMP_DIR}}/{stem}\"\n",
        moorings = crate::rbtgec_consts::RBTGEC_MOORINGS_DIR,
        tt = RBTDRF_RT_TABTARGET_DIR,
        touchmark = RBTDRF_BX_TOUCHMARK,
        stitch = RBTDRF_BX_STITCH_SCRIPTS,
        steps = RBTDRF_BX_STEPS_SCRIPTS,
        stem = RBTDRF_BX_MEMBER_STEM, //
    );

    match rbtchf_run_bash(&root, &script, dir, "bx-builder-named") {
        Ok((0, _, _)) => {}
        Ok((code, stdout, stderr)) => {
            return rbtcee_Verdict::Fail(format!(
                "bx-builder-named: the stitch exited {}:\n{}{}",
                code,
                stderr,
                stdout, //
            ));
        }
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "bx-builder-named: {}",
                e, //
            ));
        }
    }

    let read = |name: &str| {
        std::fs::read_to_string(dir.join(name)).map_err(|e| {
            format!(
                "bx-builder-named: cannot read {}: {}",
                name,
                e, //
            )
        })
    };
    let readings = read(RBTDRF_BX_MEMBER_STEM).and_then(|stem| {
        let member = format!(
            "{}{}",
            stem,
            RBTDRF_BX_MEMBER_TOOL, //
        );
        rbtdrf_bx_judge(
            "rbgjb and rbgja stitch",
            &read(RBTDRF_BX_STITCH_SCRIPTS)?,
            &member,
        )?;
        rbtdrf_bx_judge("rbgjv steps", &read(RBTDRF_BX_STEPS_SCRIPTS)?, &member)?;
        Ok(())
    });
    match readings {
        Ok(()) => rbtcee_Verdict::Pass,
        Err(e) => rbtcee_Verdict::Fail(e),
    }
}

// Git metadata capture. Every caller that records where a build was struck from
// enters by zrbfcb_ensure_git_metadata, which writes the commit, the branch and
// a source label derived from the first remote's address. A clone holding no
// remote must still reach the captures: the label then reads as a recorded
// absence and the commit and branch are gathered as ever. Each case stages a
// throwaway repository, kindles the foundry core the way the vacant-reliquary
// case does without the zipper, and enters the repository for the call alone.

/// Label recorded where the clone holds no remote. Mirror: rbfcb_host.sh
/// `zrbfcb_ensure_git_metadata` — same literal.
const RBTDRF_GM_NO_REMOTE_LABEL: &str = "(no remote configured)";

/// An https address of an owner and a repository, and the label it derives to.
const RBTDRF_GM_HTTPS_URL: &str = "https://example.invalid/owner/repo.git";
const RBTDRF_GM_HTTPS_LABEL: &str = "owner/repo";

/// Stage a throwaway repository holding one commit, with `remote_url` as its
/// origin where one is given.
fn rbtdrf_gm_stage(scratch: &Path, remote_url: Option<&str>) -> Result<(), String> {
    std::fs::create_dir_all(scratch).map_err(|e| {
        format!(
            "mkdir {}: {}",
            scratch.display(),
            e, //
        )
    })?;
    zrbtchf_kc_git(scratch, &["init", "--quiet"])?;
    zrbtchf_kc_git(
        scratch,
        &["config", "--local", "user.name", "git-metadata-case"],
    )?;
    zrbtchf_kc_git(
        scratch,
        &[
            "config",
            "--local",
            "user.email",
            "git-metadata-case@example.invalid",
        ],
    )?;
    zrbtchf_kc_git(scratch, &["config", "--local", "commit.gpgsign", "false"])?;
    zrbtchf_kc_git(
        scratch,
        &[
            "commit",
            "--quiet",
            "--allow-empty",
            "--message",
            "baseline",
        ],
    )?;
    if let Some(url) = remote_url {
        zrbtchf_kc_git(scratch, &["remote", "add", "origin", url])?;
    }
    Ok(())
}

/// One case: stage a repository, call the capture inside it, and assert the
/// commit, the branch and the label the three files hold.
fn rbtdrf_gm_run(
    dir: &Path,
    label: &str,
    remote_url: Option<&str>,
    expect_label: &str,
) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    let scratch = dir.join(format!("{}-repo", label));
    let temp = dir.join(format!("{}-temp", label));
    if let Err(e) = std::fs::create_dir_all(&temp) {
        return rbtcee_Verdict::Fail(format!(
            "{}: mkdir {}: {}",
            label,
            temp.display(),
            e, //
        ));
    }
    if let Err(e) = rbtdrf_gm_stage(&scratch, remote_url) {
        return rbtcee_Verdict::Fail(format!(
            "{}: staging: {}",
            label,
            e, //
        ));
    }
    let want_commit = match zrbtchf_kc_git(&scratch, &["rev-parse", "HEAD"]) {
        Ok(s) => s,
        Err(e) => return rbtcee_Verdict::Fail(format!("{}: {}", label, e)),
    };
    let want_branch = match zrbtchf_kc_git(&scratch, &["rev-parse", "--abbrev-ref", "HEAD"]) {
        Ok(s) => s,
        Err(e) => return rbtcee_Verdict::Fail(format!("{}: {}", label, e)),
    };

    let temp_p = rbtcep_native_to_posix(&temp);
    let scratch_p = rbtcep_native_to_posix(&scratch);
    let buc_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUC_COMMAND));
    let buym_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUYM_YELP));
    let bubc_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUBC_CONSTANTS));
    let buv_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUV_VALIDATION));
    let burd_p = rbtcep_native_to_posix(&root.join(RBTCHF_BURD_REGIME));
    let rbk_p = rbtcep_native_to_posix(&root.join(RBTCHF_RBK_ROOT));

    let script = format!(
        "set -euo pipefail\n\
         BURD_TEMP_DIR='{temp_p}'\n\
         BURD_OUTPUT_DIR='{temp_p}'\n\
         BURD_MOORINGS_DIR='{moorings}'\n\
         source '{buc_p}'\n\
         source '{buym_p}'\n\
         source '{bubc_p}'\n\
         source '{buv_p}'\n\
         source '{burd_p}'\n\
         source '{rbk_p}/rbc0/rbcc_constants.sh'\n\
         source '{rbk_p}/rbg0/rbgc_constants.sh'\n\
         source '{rbk_p}/rbg0/rbgd_depot.sh'\n\
         source '{rbk_p}/rbr0/rbrr_regime.sh'\n\
         source '{rbk_p}/rbr0/rbrd_regime.sh'\n\
         source '{rbk_p}/rbd0/rbdc_derived.sh'\n\
         source '{rbk_p}/rbf0/rbfc0_core.sh'\n\
         zbuv_kindle\n\
         zburd_kindle\n\
         source \"${{PWD}}/{moorings}/rbrr.env\"\n\
         source \"${{PWD}}/{moorings}/rbrd.env\"\n\
         zrbcc_kindle\n\
         zrbrr_kindle\n\
         zrbrd_kindle\n\
         zrbdc_kindle\n\
         zrbgc_kindle\n\
         zrbgd_kindle\n\
         zrbfc0_kindle\n\
         ( cd '{scratch_p}' && zrbfcb_ensure_git_metadata )\n\
         echo \"commit=$(<\"${{ZRBFC0_GIT_COMMIT_FILE}}\")\"\n\
         echo \"branch=$(<\"${{ZRBFC0_GIT_BRANCH_FILE}}\")\"\n\
         echo \"label=$(<\"${{ZRBFC0_GIT_REPO_FILE}}\")\"\n",
        moorings = crate::rbtgec_consts::RBTGEC_MOORINGS_DIR, //
    );

    match rbtchf_run_bash(&root, &script, dir, label) {
        Ok((code, stdout, stderr)) => {
            if code != 0 {
                return rbtcee_Verdict::Fail(format!(
                    "{}: the capture refused, exit {}:\nstderr:\n{}",
                    label,
                    code,
                    stderr, //
                ));
            }
            let want = [
                format!("commit={}", want_commit),
                format!("branch={}", want_branch),
                format!("label={}", expect_label),
            ];
            for line in &want {
                if !stdout.lines().any(|l| l == line) {
                    return rbtcee_Verdict::Fail(format!(
                        "{}: expected the line '{}':\nstdout:\n{}",
                        label,
                        line,
                        stdout, //
                    ));
                }
            }
            rbtcee_Verdict::Pass
        }
        Err(e) => rbtcee_Verdict::Fail(format!(
            "{}: {}",
            label,
            e, //
        )),
    }
}

fn rbtdrf_gm_no_remote(dir: &Path) -> rbtcee_Verdict {
    rbtdrf_gm_run(dir, "gm-no-remote", None, RBTDRF_GM_NO_REMOTE_LABEL)
}

fn rbtdrf_gm_https_remote(dir: &Path) -> rbtcee_Verdict {
    rbtdrf_gm_run(
        dir,
        "gm-https-remote",
        Some(RBTDRF_GM_HTTPS_URL),
        RBTDRF_GM_HTTPS_LABEL,
    )
}

// ── Currency-gate cases ─────────────────────────────────────
//
// Drives the pin-currency gate (rbob_bottle.sh `zrbob_kludge_currency_gate`)
// against a scratch repository that models the sentry's shape: the pinned
// vessel's directory holds only its rbrv.env, whose declared Dockerfile and
// build context live in a shared sibling under the vessels root; a second
// vessel is its own context; a README stands at the vessels root. The
// baseline commit mints the pin's hallmark, then one edit per case is
// committed and the gate called. The furnish ceremony mirrors rbob_cli's
// zrbob_furnish — kindled for real at the repository root — and only the gate
// call moves into the scratch repository. The compared set is the vessel's
// rbrv.env plus the Dockerfile and context it declares, so an edit elsewhere
// under the root leaves the pin current and an edit in the set stales it.

const RBTCHF_BUZ_ZIPPER: &str = "Tools/buk/buz_zipper.sh";
const RBTCHF_KC_NAMEPLATE: &str = "tadmor";
const RBTCHF_KC_PIN_VESSEL: &str = "zqpin";
const RBTCHF_KC_OTHER_VESSEL: &str = "zqoth";
const RBTCHF_KC_SHARED_CONTEXT: &str = "common-zqshared-context";
const RBTCHF_KC_README: &str = "README.md";
const RBTCHF_KC_DOCKERFILE: &str = "Dockerfile";
const RBTCHF_KC_PAYLOAD: &str = "payload.txt";
const RBTCHF_KC_STAMP: &str = "000000000000";
const RBTCHF_KC_SCRATCH_DIR: &str = "scratch";
const RBTCHF_KC_EDIT_LINE: &str = "\n# edited\n";

/// Marker echoed after the gate returns, so an early exit cannot read as current.
const RBTCHF_KC_RETURNED_MARKER: &str = "zqmarker-returned-intact";

/// Stale-pin fragment asserted on the gate's refusal. Mirror:
/// rbob_bottle.sh `zrbob_kludge_currency_gate` refusal text — same literal.
const RBTCHF_KC_STALE_FRAGMENT: &str = "rather than rebuilding";

const RBTCHF_KC_PIN_RBRV: &str = concat!(
    "RBRV_SIGIL=zqpin\n",
    "RBRV_CONJURE_DOCKERFILE=\"${RBRR_VESSEL_DIR}/common-zqshared-context/Dockerfile\"\n",
    "RBRV_CONJURE_BLDCONTEXT=\"${RBRR_VESSEL_DIR}/common-zqshared-context\"\n", //
);
const RBTCHF_KC_OTHER_RBRV: &str = concat!(
    "RBRV_SIGIL=zqoth\n",
    "RBRV_CONJURE_DOCKERFILE=\"${RBRR_VESSEL_DIR}/${RBRV_SIGIL}/Dockerfile\"\n",
    "RBRV_CONJURE_BLDCONTEXT=\"${RBRR_VESSEL_DIR}/${RBRV_SIGIL}\"\n", //
);

/// Run git in the scratch repository, returning trimmed stdout.
fn zrbtchf_kc_git(scratch: &Path, args: &[&str]) -> Result<String, String> {
    let output = Command::new("git")
        .arg("-C")
        .arg(scratch)
        .args(args)
        .output()
        .map_err(|e| {
            format!(
                "git {:?} failed to start: {}",
                args,
                e, //
            )
        })?;
    if !output.status.success() {
        return Err(format!(
            "git {:?} exited {:?}: {}",
            args,
            output.status.code(),
            String::from_utf8_lossy(&output.stderr), //
        ));
    }
    Ok(String::from_utf8_lossy(&output.stdout).trim().to_string())
}

fn zrbtchf_kc_write(vessels: &Path, rel: &str, body: &str) -> Result<(), String> {
    let path = vessels.join(rel);
    if let Some(parent) = path.parent() {
        std::fs::create_dir_all(parent).map_err(|e| {
            format!(
                "mkdir {}: {}",
                parent.display(),
                e, //
            )
        })?;
    }
    std::fs::write(&path, body).map_err(|e| {
        format!(
            "write {}: {}",
            path.display(),
            e, //
        )
    })
}

/// Stage the scratch repository, commit the baseline, return the baseline's
/// short sha. The vessels root sits at the relative path the regime resolves.
fn zrbtchf_kc_stage(scratch: &Path) -> Result<String, String> {
    let vessels = scratch
        .join(crate::rbtgec_consts::RBTGEC_MOORINGS_DIR)
        .join(crate::rbtgec_consts::RBTGEC_VESSELS_SUBDIR);
    let shared = RBTCHF_KC_SHARED_CONTEXT;
    zrbtchf_kc_write(&vessels, RBTCHF_KC_README, "scratch vessels readme\n")?;
    zrbtchf_kc_write(
        &vessels,
        &format!(
            "{}/{}",
            RBTCHF_KC_PIN_VESSEL,
            RBTGEC_RBRV_FILE, //
        ),
        RBTCHF_KC_PIN_RBRV,
    )?;
    zrbtchf_kc_write(
        &vessels,
        &format!(
            "{}/{}",
            shared,
            RBTCHF_KC_DOCKERFILE, //
        ),
        "FROM scratch\n",
    )?;
    zrbtchf_kc_write(
        &vessels,
        &format!(
            "{}/{}",
            shared,
            RBTCHF_KC_PAYLOAD, //
        ),
        "payload\n",
    )?;
    zrbtchf_kc_write(
        &vessels,
        &format!(
            "{}/{}",
            RBTCHF_KC_OTHER_VESSEL,
            RBTGEC_RBRV_FILE, //
        ),
        RBTCHF_KC_OTHER_RBRV,
    )?;
    zrbtchf_kc_write(
        &vessels,
        &format!(
            "{}/{}",
            RBTCHF_KC_OTHER_VESSEL,
            RBTCHF_KC_DOCKERFILE, //
        ),
        "FROM scratch\n",
    )?;
    zrbtchf_kc_git(scratch, &["init", "--quiet"])?;
    zrbtchf_kc_git(
        scratch,
        &["config", "--local", "user.name", "currency-gate-case"],
    )?;
    zrbtchf_kc_git(
        scratch,
        &[
            "config",
            "--local",
            "user.email",
            "currency-gate-case@example.invalid",
        ],
    )?;
    zrbtchf_kc_git(scratch, &["config", "--local", "commit.gpgsign", "false"])?;
    zrbtchf_kc_git(scratch, &["add", "--all"])?;
    zrbtchf_kc_git(scratch, &["commit", "--quiet", "--message", "baseline"])?;
    zrbtchf_kc_git(scratch, &["rev-parse", "--short", "HEAD"])
}

/// One case: stage, edit `edit_rel` (relative to the vessels root) in a second
/// commit, run the gate for the pinned vessel, assert current or stale.
fn zrbtchf_kc_run(dir: &Path, label: &str, edit_rel: &str, expect_stale: bool) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    let scratch = dir.join(RBTCHF_KC_SCRATCH_DIR);
    let sha = match zrbtchf_kc_stage(&scratch) {
        Ok(s) => s,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "{}: staging: {}",
                label,
                e, //
            ));
        }
    };
    let edit_path = scratch
        .join(crate::rbtgec_consts::RBTGEC_MOORINGS_DIR)
        .join(crate::rbtgec_consts::RBTGEC_VESSELS_SUBDIR)
        .join(edit_rel);
    let appended = std::fs::read_to_string(&edit_path)
        .map_err(|e| {
            format!(
                "read {}: {}",
                edit_path.display(),
                e, //
            )
        })
        .and_then(|body| {
            std::fs::write(
                &edit_path,
                format!(
                    "{}{}",
                    body,
                    RBTCHF_KC_EDIT_LINE, //
                ),
            )
            .map_err(|e| {
                format!(
                    "write {}: {}",
                    edit_path.display(),
                    e, //
                )
            })
        });
    if let Err(e) = appended {
        return rbtcee_Verdict::Fail(format!(
            "{}: edit: {}",
            label,
            e, //
        ));
    }
    let committed = zrbtchf_kc_git(
        &scratch,
        &["commit", "--quiet", "--all", "--message", "edit"],
    );
    if let Err(e) = committed {
        return rbtcee_Verdict::Fail(format!(
            "{}: edit commit: {}",
            label,
            e, //
        ));
    }

    let dir_p = rbtcep_native_to_posix(dir);
    let tt_p = rbtcep_native_to_posix(&root.join("tt"));
    let scratch_p = rbtcep_native_to_posix(&scratch);
    let buc_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUC_COMMAND));
    let buym_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUYM_YELP));
    let bubc_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUBC_CONSTANTS));
    let buv_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUV_VALIDATION));
    let burd_p = rbtcep_native_to_posix(&root.join(RBTCHF_BURD_REGIME));
    let buz_p = rbtcep_native_to_posix(&root.join(RBTCHF_BUZ_ZIPPER));
    let rbk_p = rbtcep_native_to_posix(&root.join(RBTCHF_RBK_ROOT));

    let script = format!(
        "set -euo pipefail\n\
         BURD_TEMP_DIR='{dir_p}'\n\
         BURD_TABTARGET_DIR='{tt_p}'\n\
         BURD_MOORINGS_DIR='{moorings}'\n\
         source '{buc_p}'\n\
         source '{buym_p}'\n\
         source '{bubc_p}'\n\
         source '{buv_p}'\n\
         source '{burd_p}'\n\
         source '{buz_p}'\n\
         source '{rbk_p}/rbr0/rbrn_regime.sh'\n\
         source '{rbk_p}/rbc0/rbcc_constants.sh'\n\
         source '{rbk_p}/rbr0/rbrr_regime.sh'\n\
         source '{rbk_p}/rbr0/rbrd_regime.sh'\n\
         source '{rbk_p}/rbr0/rbrf_regime.sh'\n\
         source '{rbk_p}/rbr0/rbrw_regime.sh'\n\
         source '{rbk_p}/rbd0/rbdc_derived.sh'\n\
         source '{rbk_p}/rbg0/rbgc_constants.sh'\n\
         source '{rbk_p}/rbg0/rbgl_layout.sh'\n\
         source '{rbk_p}/rbg0/rbgd_depot.sh'\n\
         source '{rbk_p}/rbg0/rbgo_oauth.sh'\n\
         source '{rbk_p}/rbu0/rbuh_http.sh'\n\
         source '{rbk_p}/rba0/rbau_auth.sh'\n\
         source '{rbk_p}/rbo0/rbob_bottle.sh'\n\
         source '{rbk_p}/rbz0/rbz_zipper.sh'\n\
         zbuv_kindle\n\
         zburd_kindle\n\
         zrbcc_kindle\n\
         source \"${{RBCC_moorings_dir}}/${{RBCC_nameplate_sprue}}{nameplate}/${{RBCC_rbrn_file}}\"\n\
         zrbrn_kindle\n\
         source \"${{RBCC_rbrr_file}}\"\n\
         source \"${{RBCC_rbrd_file}}\"\n\
         rbcc_source_active_rbrf_flint \"${{RBRR_ACTIVE_FOEDUS:-}}\"\n\
         source \"${{RBCC_rbrw_file}}\"\n\
         zrbrr_kindle\n\
         zrbrd_kindle\n\
         zrbrf_kindle\n\
         zrbrw_kindle\n\
         zrbgc_kindle\n\
         zrbdc_kindle\n\
         zrbgl_kindle\n\
         zrbgd_kindle\n\
         zrbgo_kindle\n\
         zrbuh_kindle\n\
         zrbau_kindle\n\
         zrbob_kindle\n\
         zbuz_kindle\n\
         zrbz_kindle\n\
         cd '{scratch_p}'\n\
         zrbob_kludge_currency_gate '{vessel}' \"${{RBGC_HALLMARK_PREFIX_KLUDGE}}{stamp}-{sha}\" \"${{RBZ_CRUCIBLE_KLUDGE_SENTRY}}\"\n\
         echo '{marker}'\n",
        nameplate = RBTCHF_KC_NAMEPLATE,
        moorings = crate::rbtgec_consts::RBTGEC_MOORINGS_DIR,
        vessel = RBTCHF_KC_PIN_VESSEL,
        stamp = RBTCHF_KC_STAMP,
        marker = RBTCHF_KC_RETURNED_MARKER, //
    );

    match rbtchf_run_bash(&root, &script, dir, label) {
        Ok((code, stdout, stderr)) => {
            let returned = stdout.contains(RBTCHF_KC_RETURNED_MARKER);
            if expect_stale {
                if code == 0 || returned {
                    return rbtcee_Verdict::Fail(format!(
                        "{}: expected the gate to refuse a moved pin, got exit {} (returned marker: {})",
                        label, code, returned, //
                    ));
                }
                if !stdout.contains(RBTCHF_KC_STALE_FRAGMENT)
                    && !stderr.contains(RBTCHF_KC_STALE_FRAGMENT)
                {
                    return rbtcee_Verdict::Fail(format!(
                        "{}: exit {} without the stale-pin fragment '{}':\nstderr:\n{}",
                        label,
                        code,
                        RBTCHF_KC_STALE_FRAGMENT,
                        stderr, //
                    ));
                }
                return rbtcee_Verdict::Pass;
            }
            if code != 0 || !returned {
                return rbtcee_Verdict::Fail(format!(
                    "{}: expected the pin to read current, got exit {} (returned marker: {}):\nstderr:\n{}",
                    label, code, returned, stderr, //
                ));
            }
            rbtcee_Verdict::Pass
        }
        Err(e) => rbtcee_Verdict::Fail(format!(
            "{}: {}",
            label,
            e, //
        )),
    }
}

fn rbtchf_kc_readme_leaves_current(dir: &Path) -> rbtcee_Verdict {
    zrbtchf_kc_run(dir, "kc-readme-leaves-current", RBTCHF_KC_README, false)
}

fn rbtchf_kc_other_vessel_leaves_current(dir: &Path) -> rbtcee_Verdict {
    let edit = format!(
        "{}/{}",
        RBTCHF_KC_OTHER_VESSEL,
        RBTCHF_KC_DOCKERFILE, //
    );
    zrbtchf_kc_run(dir, "kc-other-vessel-leaves-current", &edit, false)
}

fn rbtchf_kc_shared_context_stales(dir: &Path) -> rbtcee_Verdict {
    let edit = format!(
        "{}/{}",
        RBTCHF_KC_SHARED_CONTEXT,
        RBTCHF_KC_PAYLOAD, //
    );
    zrbtchf_kc_run(dir, "kc-shared-context-stales", &edit, true)
}

fn rbtchf_kc_own_rbrv_stales(dir: &Path) -> rbtcee_Verdict {
    let edit = format!(
        "{}/{}",
        RBTCHF_KC_PIN_VESSEL,
        RBTGEC_RBRV_FILE, //
    );
    zrbtchf_kc_run(dir, "kc-own-rbrv-stales", &edit, true)
}

// ── Clipboard cases ─────────────────────────────────────────
//
// Drives buc_clipboard_copy_predicate — BUK's platform-normalized clipboard
// copy (probe chain: pbcopy / clip.exe / wl-copy / xclip), the foundry-path
// sibling on the BUK-footing axis. The decline case proves the fail-soft
// contract deterministically by emptying PATH: the predicate must return
// non-zero without dying, leaving the z_buc_clipboard_tool result-global
// empty. The round-trip case proves a real copy lands by reading the
// clipboard back via arboard — read capability deliberately confined to this
// test binary, never on the shipped bash surface — saving and restoring the
// operator's clipboard text around the assert (non-text prior content cannot
// be restored; the clipboard is cleared instead). Roster-only fixture: the
// round-trip mutates the live desktop clipboard, so it runs on demand via
// FixtureRun, never as a suite passenger.

fn rbtchf_cb_no_tool_decline(dir: &Path) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    let buc = root.join(RBTCHF_BUC_COMMAND);

    // Source first (needs PATH), then empty PATH so command -v finds no
    // external tool; the predicate must decline (non-zero) with the tool
    // result-global empty, and must not die on the way.
    let script = format!(
        "set -euo pipefail\nsource '{}'\nPATH=''\n\
         buc_clipboard_copy_predicate 'clip-sample' && exit 1\n\
         test -z \"${{z_buc_clipboard_tool:-}}\" || exit 2\nexit 0",
        rbtcep_native_to_posix(&buc), //
    );

    match rbtchf_run_bash(&root, &script, dir, "cb-no-tool-decline") {
        Ok((0, _, _)) => rbtcee_Verdict::Pass,
        Ok((1, _, _)) => rbtcee_Verdict::Fail(
            "cb-no-tool-decline: predicate claimed success with PATH emptied".to_string(),
        ),
        Ok((2, _, _)) => rbtcee_Verdict::Fail(
            "cb-no-tool-decline: z_buc_clipboard_tool non-empty with no tool present".to_string(),
        ),
        Ok((code, _, stderr)) => rbtcee_Verdict::Fail(format!(
            "cb-no-tool-decline: unexpected exit {} (predicate died?): {}",
            code,
            stderr, //
        )),
        Err(e) => rbtcee_Verdict::Fail(format!(
            "cb-no-tool-decline: {}",
            e, //
        )),
    }
}

fn rbtchf_cb_round_trip(dir: &Path) -> rbtcee_Verdict {
    // WSL split surface: the bash-side probe picks clip.exe (the Windows
    // clipboard) while this Linux-built binary reads the Wayland/X side.
    // WSLg bridges the two in some configurations — unsurveyed; skip until
    // proven, rather than fail on a mismatch our code did not cause.
    if std::env::var_os("WSL_DISTRO_NAME").is_some() || std::env::var_os("WSL_INTEROP").is_some() {
        return rbtcee_Verdict::Skip(
            "WSL: bash copies via clip.exe but a Linux test binary reads the Wayland/X clipboard — split unsurveyed".to_string());
    }

    let mut clipboard = match arboard::Clipboard::new() {
        Ok(c) => c,
        Err(e) => {
            return rbtcee_Verdict::Skip(format!(
                "no clipboard context: {}",
                e, //
            ));
        }
    };
    // Save the operator's clipboard text for restore; Err means empty or
    // non-text (an image cannot be saved through the text API).
    let prior = clipboard.get_text().ok();

    let sentinel = format!(
        "clip-{}",
        std::process::id(), //
    );

    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    let buc = root.join(RBTCHF_BUC_COMMAND);
    let script = format!(
        "set -euo pipefail\nsource '{}'\nbuc_clipboard_copy_predicate '{}'",
        rbtcep_native_to_posix(&buc),
        sentinel, //
    );

    match rbtchf_run_bash(&root, &script, dir, "cb-round-trip") {
        Ok((0, _, _)) => {}
        Ok((_, _, _)) => {
            // No bash-side tool (or the tool declined) — the display-only
            // degradation environment, not a failure of the predicate.
            return rbtcee_Verdict::Skip(
                "no bash-side clipboard tool present (or copy declined) — display-only environment"
                    .to_string(),
            );
        }
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cb-round-trip: {}",
                e, //
            ));
        }
    }

    // Brief poll: some tools (wl-copy) serve the selection asynchronously.
    let mut seen = String::new();
    for _ in 0..10 {
        if let Ok(text) = clipboard.get_text() {
            seen = text;
            if seen == sentinel {
                break;
            }
        }
        std::thread::sleep(std::time::Duration::from_millis(200));
    }

    // Restore before verdicting, best-effort: prior text goes back; a prior
    // we could not read as text was already clobbered by the copy — clear
    // rather than leave test residue on the operator's clipboard.
    match prior {
        Some(text) => {
            let _ = clipboard.set_text(text);
        }
        None => {
            let _ = clipboard.clear();
        }
    }

    if seen == sentinel {
        rbtcee_Verdict::Pass
    } else {
        rbtcee_Verdict::Fail(format!(
            "cb-round-trip: clipboard read back '{}' != sentinel '{}'",
            seen,
            sentinel, //
        ))
    }
}

// ── Recipe-validation cases ─────────────────────────────────
//
// Drives zrblds_spine_validate — the Lode capture-assembly spine's dispatch-time
// substitution-coverage check — directly: write a substitution-keys file and an
// already-include-expanded step body, source the kit tinder (buc, buym, bubc,
// buv) then rblds_spine and kindle buv, then assert the check accepts a fully
// covered body and returns non-zero at the first _RBGL_* reference absent from
// the keys. The check is sentinel-free and reads only its two file arguments, so
// this stays a dependency-free unit test — no rbld kindle, no regime, no creds.

fn rbtchf_rc_run(
    dir: &Path,
    label: &str,
    keys: &str,
    body: &str,
    expect_code: i32,
) -> rbtcee_Verdict {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            ));
        }
    };
    let keys_file = dir.join(format!(
        "{}-keys.txt",
        label, //
    ));
    let body_file = dir.join(format!(
        "{}-body.sh",
        label, //
    ));
    if let Err(e) = std::fs::write(&keys_file, keys) {
        return rbtcee_Verdict::Fail(format!(
            "{}: write keys failed: {}",
            label,
            e, //
        ));
    }
    if let Err(e) = std::fs::write(&body_file, body) {
        return rbtcee_Verdict::Fail(format!(
            "{}: write body failed: {}",
            label,
            e, //
        ));
    }
    let tinder = rbtchf_tinder_sources(&root);
    let spine = root.join(RBTCHF_RBLDS_SPINE);
    let script = format!(
        "set -euo pipefail\n\
         {}\
         source '{}'\n\
         zbuv_kindle\n\
         zrblds_spine_validate '{}' '{}'",
        tinder,
        rbtcep_native_to_posix(&spine),
        rbtcep_native_to_posix(&keys_file),
        rbtcep_native_to_posix(&body_file), //
    );

    match rbtchf_run_bash(&root, &script, dir, label) {
        Ok((code, _, stderr)) => {
            if code == expect_code {
                rbtcee_Verdict::Pass
            } else {
                rbtcee_Verdict::Fail(format!(
                    "{}: expected exit {}, got {}\nstderr:\n{}",
                    label,
                    expect_code,
                    code,
                    stderr, //
                ))
            }
        }
        Err(e) => rbtcee_Verdict::Fail(format!(
            "{}: {}",
            label,
            e, //
        )),
    }
}

fn rbtchf_rc_accept_all_covered(dir: &Path) -> rbtcee_Verdict {
    rbtchf_rc_run(
        dir,
        "rc-accept-all-covered",
        "_RBGL_A\n_RBGL_B\n",
        "echo \"${_RBGL_A}\" \"${_RBGL_B}\"\n",
        0,
    )
}

fn rbtchf_rc_reject_missing_key(dir: &Path) -> rbtcee_Verdict {
    rbtchf_rc_run(
        dir,
        "rc-reject-missing-key",
        "_RBGL_A\n",
        "echo \"${_RBGL_B}\"\n",
        RBTGEB_RECIPE_DENTIL,
    )
}

fn rbtchf_rc_accept_comment_only(dir: &Path) -> rbtcee_Verdict {
    rbtchf_rc_run(
        dir,
        "rc-accept-comment-only",
        "_RBGL_A\n",
        "# uses _RBGL_ABSENT\necho \"${_RBGL_A}\"\n",
        0,
    )
}

fn rbtchf_rc_reject_substring(dir: &Path) -> rbtcee_Verdict {
    rbtchf_rc_run(
        dir,
        "rc-reject-substring",
        "_RBGL_TAG_BOLE\n",
        "echo \"${_RBGL_TAG}\"\n",
        RBTGEB_RECIPE_DENTIL,
    )
}

fn rbtchf_rc_accept_substring_real(dir: &Path) -> rbtcee_Verdict {
    rbtchf_rc_run(
        dir,
        "rc-accept-substring-real",
        "_RBGL_TAG_BOLE\n",
        "echo \"${_RBGL_TAG_BOLE}\"\n",
        0,
    )
}

fn rbtchf_rc_accept_no_refs(dir: &Path) -> rbtcee_Verdict {
    rbtchf_rc_run(
        dir,
        "rc-accept-no-refs",
        "_RBGL_A\n",
        "echo hello world\n",
        0,
    )
}

fn rbtchf_rc_accept_multi_token(dir: &Path) -> rbtcee_Verdict {
    rbtchf_rc_run(
        dir,
        "rc-accept-multi-token",
        "_RBGL_A\n_RBGL_B\n",
        "X=\"${_RBGL_A}/${_RBGL_B}\"\n",
        0,
    )
}

fn rbtchf_rc_reject_multi_second(dir: &Path) -> rbtcee_Verdict {
    rbtchf_rc_run(
        dir,
        "rc-reject-multi-second",
        "_RBGL_A\n",
        "X=\"${_RBGL_A}/${_RBGL_B}\"\n",
        RBTGEB_RECIPE_DENTIL,
    )
}

fn rbtchf_rc_accept_empty_keys(dir: &Path) -> rbtcee_Verdict {
    rbtchf_rc_run(dir, "rc-accept-empty-keys", "", "echo hello\n", 0)
}

fn rbtchf_rc_reject_empty_keys_ref(dir: &Path) -> rbtcee_Verdict {
    rbtchf_rc_run(
        dir,
        "rc-reject-empty-keys-ref",
        "",
        "echo \"${_RBGL_A}\"\n",
        RBTGEB_RECIPE_DENTIL,
    )
}

// ── Case arrays ─────────────────────────────────────────────

pub static RBTCHF_CASES_ENROLLMENT_VALIDATION: &[rbtcee_Case] = &[
    rbtcee_case!(rbtchf_ev_string_valid),
    rbtcee_case!(rbtchf_ev_string_empty_optional),
    rbtcee_case!(rbtchf_ev_string_too_short),
    rbtcee_case!(rbtchf_ev_string_too_long),
    rbtcee_case!(rbtchf_ev_string_empty_required),
    rbtcee_case!(rbtchf_ev_xname_valid),
    rbtcee_case!(rbtchf_ev_xname_invalid),
    rbtcee_case!(rbtchf_ev_gname_valid),
    rbtcee_case!(rbtchf_ev_gname_invalid),
    rbtcee_case!(rbtchf_ev_fqin_valid),
    rbtcee_case!(rbtchf_ev_fqin_invalid),
    rbtcee_case!(rbtchf_ev_bool_valid),
    rbtcee_case!(rbtchf_ev_bool_invalid),
    rbtcee_case!(rbtchf_ev_bool_empty),
    rbtcee_case!(rbtchf_ev_enum_valid),
    rbtcee_case!(rbtchf_ev_enum_invalid),
    rbtcee_case!(rbtchf_ev_enum_empty),
    rbtcee_case!(rbtchf_ev_decimal_valid),
    rbtcee_case!(rbtchf_ev_decimal_below),
    rbtcee_case!(rbtchf_ev_decimal_above),
    rbtcee_case!(rbtchf_ev_decimal_empty),
    rbtcee_case!(rbtchf_ev_ipv4_valid),
    rbtcee_case!(rbtchf_ev_ipv4_invalid),
    rbtcee_case!(rbtchf_ev_port_valid),
    rbtcee_case!(rbtchf_ev_port_invalid),
    rbtcee_case!(rbtchf_ev_odref_valid),
    rbtcee_case!(rbtchf_ev_odref_no_digest),
    rbtcee_case!(rbtchf_ev_odref_malformed),
    rbtcee_case!(rbtchf_ev_odref_empty),
    rbtcee_case!(rbtchf_ev_list_string_valid),
    rbtcee_case!(rbtchf_ev_list_string_empty),
    rbtcee_case!(rbtchf_ev_list_string_bad_item),
    rbtcee_case!(rbtchf_ev_list_ipv4_valid),
    rbtcee_case!(rbtchf_ev_list_ipv4_invalid),
    rbtcee_case!(rbtchf_ev_list_ipv4_empty),
    rbtcee_case!(rbtchf_ev_list_gname_valid),
    rbtcee_case!(rbtchf_ev_list_gname_invalid),
    rbtcee_case!(rbtchf_ev_gate_active_valid),
    rbtcee_case!(rbtchf_ev_gate_active_invalid),
    rbtcee_case!(rbtchf_ev_gate_inactive),
    rbtcee_case!(rbtchf_ev_gate_multi),
    rbtcee_case!(rbtchf_ev_enforce_all_pass),
    rbtcee_case!(rbtchf_ev_enforce_first_bad),
    rbtcee_case!(rbtchf_ev_report_all_pass),
    rbtcee_case!(rbtchf_ev_report_mixed),
    rbtcee_case!(rbtchf_ev_report_gated),
    rbtcee_case!(rbtchf_ev_multiscope), //
];

pub static RBTCHF_CASES_REGIME_VALIDATION: &[rbtcee_Case] = &[
    rbtcee_case!(rbtchf_rv_rbrr_repo),
    rbtcee_case!(rbtchf_rv_rbrv_all_vessels),
    rbtcee_case!(rbtchf_rv_rbrn_all_nameplates), //
];

pub static RBTCHF_CASES_REGIME_SMOKE: &[rbtcee_Case] = &[
    rbtcee_case!(rbtchf_rs_burc),
    rbtcee_case!(rbtchf_rs_burs),
    rbtcee_case!(rbtchf_rs_rbrn),
    rbtcee_case!(rbtchf_rs_rbrr),
    rbtcee_case!(rbtchf_rs_rbrr_nonempty_prefix),
    rbtcee_case!(rbtchf_rs_rbrv),
    rbtcee_case!(rbtchf_rs_rbrp),
    rbtcee_case!(rbtchf_rs_burd),
    rbtcee_case!(rbtchf_rs_unmake_empty_arg_refusal),
    rbtcee_case!(rbtchf_rs_credless_guard_mint_refusal), //
];

// ── Fixture statics ──────────────────────────────────────────

pub static RBTCHF_FIXTURE_ENROLLMENT_VALIDATION: rbtcee_Fixture = rbtcee_Fixture {
    name: RBTCEM_FIXTURE_ENROLLMENT_VALIDATION,
    disposition: rbtcee_Disposition::Independent,
    setup: None,
    teardown: None,
    cases: RBTCHF_CASES_ENROLLMENT_VALIDATION,
    credless: true,
    tariff: rbtcee_Tariff {
        min_secs: None,
        max_secs: None,
        invocations: Some(0),
    },
};

pub static RBTCHF_FIXTURE_REGIME_VALIDATION: rbtcee_Fixture = rbtcee_Fixture {
    name: RBTCEM_FIXTURE_REGIME_VALIDATION,
    disposition: rbtcee_Disposition::Independent,
    setup: None,
    teardown: None,
    cases: RBTCHF_CASES_REGIME_VALIDATION,
    credless: true,
    tariff: rbtcee_Tariff {
        min_secs: None,
        max_secs: Some(30),
        invocations: Some(19),
    },
};

pub static RBTCHF_FIXTURE_REGIME_SMOKE: rbtcee_Fixture = rbtcee_Fixture {
    name: RBTCEM_FIXTURE_REGIME_SMOKE,
    disposition: rbtcee_Disposition::Independent,
    setup: None,
    teardown: None,
    cases: RBTCHF_CASES_REGIME_SMOKE,
    credless: true,
    tariff: rbtcee_Tariff {
        min_secs: Some(2),
        max_secs: Some(60),
        invocations: Some(47),
    },
};

pub static RBTCHF_CASES_DOCKERFILE_HYGIENE: &[rbtcee_Case] = &[
    rbtcee_case!(rbtchf_dh_accept_parameterized),
    rbtcee_case!(rbtchf_dh_accept_scratch),
    rbtcee_case!(rbtchf_dh_accept_multistage_as),
    rbtcee_case!(rbtchf_dh_accept_empty),
    rbtcee_case!(rbtchf_dh_accept_comments_only),
    rbtcee_case!(rbtchf_dh_reject_hardcoded_literal),
    rbtcee_case!(rbtchf_dh_reject_tab_in_from),
    rbtcee_case!(rbtchf_dh_reject_trailing_backslash),
    rbtcee_case!(rbtchf_dh_all_vessels_pass), //
];

pub static RBTCHF_FIXTURE_DOCKERFILE_HYGIENE: rbtcee_Fixture = rbtcee_Fixture {
    name: RBTCEM_FIXTURE_DOCKERFILE_HYGIENE,
    disposition: rbtcee_Disposition::Independent,
    setup: None,
    teardown: None,
    cases: RBTCHF_CASES_DOCKERFILE_HYGIENE,
    credless: true,
    tariff: rbtcee_Tariff {
        min_secs: None,
        max_secs: Some(20),
        invocations: Some(19),
    },
};

pub static RBTCHF_CASES_FOUNDRY_PATH: &[rbtcee_Case] = &[
    rbtcee_case!(rbtchf_np_cygdrive_transform),
    rbtcee_case!(rbtchf_np_relative_passthrough),
    rbtcee_case!(rbtchf_np_native_passthrough),
    rbtcee_case!(rbtchf_np_offcygwin_identity),
    rbtcee_case!(rbtchf_np_bare_absolute_unsurveyed),
    rbtcee_case!(rbtchf_rt_lapse_advisory),
    rbtcee_case!(rbtdrf_rt_don_recovery),
    rbtcee_case!(rbtdrf_rt_don_refusal_words),
    rbtcee_case!(rbtdrf_rt_vacant_reliquary_refusal),
    rbtcee_case!(rbtdrf_bx_builder_named),
    rbtcee_case!(rbtdrf_gm_no_remote),
    rbtcee_case!(rbtdrf_gm_https_remote),
    rbtcee_case!(rbtchf_kc_readme_leaves_current),
    rbtcee_case!(rbtchf_kc_other_vessel_leaves_current),
    rbtcee_case!(rbtchf_kc_shared_context_stales),
    rbtcee_case!(rbtchf_kc_own_rbrv_stales), //
];

pub static RBTCHF_FIXTURE_FOUNDRY_PATH: rbtcee_Fixture = rbtcee_Fixture {
    name: RBTCEM_FIXTURE_FOUNDRY_PATH,
    disposition: rbtcee_Disposition::Independent,
    setup: None,
    teardown: None,
    cases: RBTCHF_CASES_FOUNDRY_PATH,
    credless: true,
    tariff: rbtcee_Tariff {
        min_secs: None,
        max_secs: None,
        invocations: Some(0),
    },
};

pub static RBTCHF_CASES_CLIPBOARD: &[rbtcee_Case] = &[
    rbtcee_case!(rbtchf_cb_no_tool_decline),
    rbtcee_case!(rbtchf_cb_round_trip), //
];

pub static RBTCHF_FIXTURE_CLIPBOARD: rbtcee_Fixture = rbtcee_Fixture {
    name: RBTCEM_FIXTURE_CLIPBOARD,
    disposition: rbtcee_Disposition::Independent,
    setup: None,
    teardown: None,
    cases: RBTCHF_CASES_CLIPBOARD,
    credless: true,
    tariff: rbtcee_Tariff::RBTCEE_UNCHECKED,
};

pub static RBTCHF_CASES_RECIPE_VALIDATION: &[rbtcee_Case] = &[
    rbtcee_case!(rbtchf_rc_accept_all_covered),
    rbtcee_case!(rbtchf_rc_reject_missing_key),
    rbtcee_case!(rbtchf_rc_accept_comment_only),
    rbtcee_case!(rbtchf_rc_reject_substring),
    rbtcee_case!(rbtchf_rc_accept_substring_real),
    rbtcee_case!(rbtchf_rc_accept_no_refs),
    rbtcee_case!(rbtchf_rc_accept_multi_token),
    rbtcee_case!(rbtchf_rc_reject_multi_second),
    rbtcee_case!(rbtchf_rc_accept_empty_keys),
    rbtcee_case!(rbtchf_rc_reject_empty_keys_ref), //
];

pub static RBTCHF_FIXTURE_RECIPE_VALIDATION: rbtcee_Fixture = rbtcee_Fixture {
    name: RBTCEM_FIXTURE_RECIPE_VALIDATION,
    disposition: rbtcee_Disposition::Independent,
    setup: None,
    teardown: None,
    cases: RBTCHF_CASES_RECIPE_VALIDATION,
    credless: true,
    tariff: rbtcee_Tariff {
        min_secs: None,
        max_secs: None,
        invocations: Some(0),
    },
};

// ── Podvm-resolve cases ─────────────────────────────────────
//
// Asserts that zrbldv_immure_resolve_family maps both podvm brands correctly.
// Invokes the presage colophon (RBTGEC_PRESAGE_IMMURE) — the read-only dry-run
// verb that resolves a family and reports what immure would capture. Presage
// never loads credentials nor fires a build, so the reveille tier drives it
// directly with no test seam.

fn rbtchf_pr_invoke(dir: &Path, label: &str, args: &[&str]) -> Result<String, rbtcee_Verdict> {
    let root = match std::env::current_dir() {
        Ok(r) => r,
        Err(e) => {
            return Err(rbtcee_Verdict::Fail(format!(
                "cannot get cwd: {}",
                e, //
            )));
        }
    };
    let tt = match rbtcei_find_tabtarget_global(&root, RBTGEC_PRESAGE_IMMURE) {
        Ok(p) => p,
        Err(e) => return Err(rbtcee_Verdict::Fail(e)),
    };
    let mut cmd = rbtdri_rooted_tabtarget_command(&tt, dir).map_err(rbtcee_Verdict::Fail)?;
    let output = match cmd.args(args).current_dir(&root).output() {
        Ok(o) => o,
        Err(e) => {
            return Err(rbtcee_Verdict::Fail(format!(
                "{}: failed to run {}: {}",
                label,
                tt.display(),
                e, //
            )));
        }
    };
    let stdout = String::from_utf8_lossy(&output.stdout).into_owned();
    let stderr = String::from_utf8_lossy(&output.stderr).into_owned();
    let _ = std::fs::write(
        dir.join(format!(
            "{}-stdout.txt",
            label, //
        )),
        &stdout,
    );
    let _ = std::fs::write(
        dir.join(format!(
            "{}-stderr.txt",
            label, //
        )),
        &stderr,
    );
    if !output.status.success() {
        return Err(rbtcee_Verdict::Fail(format!(
            "{}: presage exited nonzero ({:?})\ncombined output:\n{}{}",
            label,
            output.status.code(),
            stdout,
            stderr, //
        )));
    }
    Ok(format!(
        "{}{}",
        stdout,
        stderr, //
    ))
}

fn rbtchf_podvm_resolve(dir: &Path) -> rbtcee_Verdict {
    // native brand
    let combined_native = match rbtchf_pr_invoke(dir, "pr-native", &["podvm-native", "5.6"]) {
        Ok(s) => s,
        Err(v) => return v,
    };
    let needle_native = "podvm-native -> quay.io/podman/machine-os (kind vn)";
    if !combined_native.contains(needle_native) {
        return rbtcee_Verdict::Fail(format!(
            "podvm-native mapping not found in output\nexpected substring: {}\ncombined output:\n{}",
            needle_native, combined_native, //
        ));
    }

    // wsl brand
    let combined_wsl = match rbtchf_pr_invoke(dir, "pr-wsl", &["podvm-wsl", "5.6"]) {
        Ok(s) => s,
        Err(v) => return v,
    };
    let needle_wsl = "podvm-wsl -> quay.io/podman/machine-os-wsl (kind vw)";
    if !combined_wsl.contains(needle_wsl) {
        return rbtcee_Verdict::Fail(format!(
            "podvm-wsl mapping not found in output\nexpected substring: {}\ncombined output:\n{}",
            needle_wsl,
            combined_wsl, //
        ));
    }

    rbtcee_Verdict::Pass
}

pub static RBTCHF_CASES_PODVM_RESOLVE: &[rbtcee_Case] = &[rbtcee_case!(rbtchf_podvm_resolve)];

pub static RBTCHF_FIXTURE_PODVM_RESOLVE: rbtcee_Fixture = rbtcee_Fixture {
    name: RBTCEM_FIXTURE_PODVM_RESOLVE,
    disposition: rbtcee_Disposition::Independent,
    setup: None,
    teardown: None,
    cases: RBTCHF_CASES_PODVM_RESOLVE,
    credless: true,
    tariff: rbtcee_Tariff {
        min_secs: None,
        max_secs: None,
        invocations: Some(2),
    },
};
