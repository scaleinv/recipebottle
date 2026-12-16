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
// RBTDRT — the publish path's standing proof: a credless reveille member that
// drives the path a release takes, every case over scratch of its own and never
// over the tree it runs in.
//
// Lustration. The moorings homes and the hardpoint the proscription names are
// copied into a scratch root beneath the case, lustration runs there through
// the proscription module, and damnatio's own value case reads the result back,
// its value reader proving itself first. No second reader stands in Rust: the
// comparison is damnatio's, over the scratch root. A second case plants a live
// value on an export line after lustration and passes only when the reader
// names the planted field, so the reader is proven whatever the scrub learns.
//
// The pool build poll. The await is driven in a direct-kindle child that kindles
// no credential module: the token is a dummy argument, `curl` and `sleep` are
// shadowed by harness functions, and the HTTP fault seam rides the child's own
// script. The forced-503 arm serves its first poll a 200 carrying no status, so
// only a code-first await polls on to the SUCCESS that follows; a body-first
// await, or a seam that rode inert, dies. The FAILURE arm is the served body's.
//
// The workforce pool guard. The manor's setup verb is driven whole in the same
// kind of child, its token, its grants, its API enables and its bucket shadowed
// by harness functions and `curl` by one that answers each road by its method
// and URL and logs both. Each case plants what the organization's listing
// returns, and what the verb asked of the cloud is read back from the log: an
// empty listing is founded, a pool carrying the founding marker is taken up,
// and one standing there without it is refused before any write reaches it. The
// manor's teardown verb rides the same child over the same planted pool, served
// by its id: one without the marker is refused before any delete, and one
// carrying it is deleted. Three cases plant a refusal on the setup verb's first
// read after its API enables, the stub's clock standing in for the wall clock:
// Google's words for an API not yet enabled, lifting, are waited out; other
// words die on one request; Google's words never lifting die at the deadline.
//
// The payor install's account check. The install verb is driven whole in the
// same kind of child, the handbook kindled beside it, a synthetic client JSON its
// folio, its credential file under the case's own directory and the pasted
// address on its standard input. `curl` answers both of its roads: the token
// endpoint on its standard output and a bearer read to its output file, the
// userinfo read answering the account the case says authorized. An account other
// than the configured one is refused with nothing stored and no project read
// asked, beside a standing credential as where none stands; a blank configured
// account is refused before anything is asked; the configured account stores.
//
// The marshal refusals. Each case drives its door in a scratch clone of the
// committed tree, beside a station of its own, the door stood from a shipped
// donor where the tree withholds it, under the skip confirmation so a refusal
// proves it stands ahead of the confirmation. Each asserts the marshal gate's
// band code and its rule's message, since one gate holds three rules.

use std::path::{
    Path,
    PathBuf, //
};
use std::process::Command;

use brp::brprs_scrivener::brprs_program_copy;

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
    rbtdri_rooted_tabtarget_command,
    RBTCEI_BURE_CONFIRM_KEY,
    RBTCEI_BURE_CONFIRM_SKIP, //
};
use crate::rbtcep_platform::rbtcep_native_to_posix;
use crate::rbtchd_damnatio::{
    zrbtdrq_proscribed_findings,
    RBTCHD_DAMNATIO_SELF,
    ZRBTCHD_DISPOSITION_SITE,
    ZRBTDRQ_DETAIL_UNSANCTIONED, //
};
use crate::rbtchf_fast::{
    rbtchf_run_bash,
    RBTCHF_BUV_VALIDATION,
    RBTCHF_RBK_ROOT, //
};
use crate::rbtchx_pyx::{
    zrbtchx_report,
    zrbtchx_root, //
};
use crate::rbtgeb_breviary::RBTGEB_MARSHAL_DENTIL;
use crate::rbtgec_consts::{
    RBTGEC_MARSHAL_FEIGN,
    RBTGEC_MARSHAL_ZERO,
    RBTGEC_MOORINGS_DIR,
    RBTGEC_PROPAGATION_DEADLINE_SEC,
    RBTGEC_QUALIFY_FAST, //
};

pub const RBTDRT_NAME_PUBLISH_PATH: &str = "publish-path";

// Repo-root-relative kit modules the direct-kindle children source, beside the
// two the fast fixtures already name.
const ZRBTDRT_BUC_COMMAND: &str = "Tools/buk/buc_command.sh";
const ZRBTDRT_BUYM_YELP: &str = "Tools/buk/buym_yelp.sh";
const ZRBTDRT_BUH_HANDBOOK: &str = "Tools/buk/buh_handbook.sh";
const ZRBTDRT_BUBC_CONSTANTS: &str = "Tools/buk/bubc_constants.sh";
const ZRBTDRT_BURD_REGIME: &str = "Tools/buk/burd_regime.sh";

fn zrbtdrt_verdict(outcome: Result<(), String>) -> rbtcee_Verdict {
    match outcome {
        Ok(()) => rbtcee_Verdict::Pass,
        Err(e) => rbtcee_Verdict::Fail(e),
    }
}

fn zrbtdrt_mkdir(path: &Path) -> Result<(), String> {
    std::fs::create_dir_all(path).map_err(|e| {
        format!(
            "cannot create {}: {}",
            path.display(),
            e, //
        )
    })
}

fn zrbtdrt_write(path: &Path, body: &str) -> Result<(), String> {
    std::fs::write(path, body).map_err(|e| {
        format!(
            "cannot write {}: {}",
            path.display(),
            e, //
        )
    })
}

/// A kit module's absolute POSIX path under the tree the theurge runs in.
fn zrbtdrt_module(root: &Path, rel: &str) -> String {
    rbtcep_native_to_posix(&root.join(rel))
}

// ── Lustration over a scratch copy ───────────────────────────

/// The scratch root beneath a case, where the copied homes stand at their
/// tree-relative paths.
const ZRBTDRT_SCRATCH_ROOT: &str = "zqlustral";

/// Section markers in the listing child's output.
const ZRBTDRT_MARK_PROSCRIPTION: &str = "##PROSCRIPTION";
const ZRBTDRT_MARK_HOMES: &str = "##HOMES";
const ZRBTDRT_MARK_HARDPOINTS: &str = "##HARDPOINTS";

/// The synthetic value the export plant assigns.
const ZRBTDRT_PLANT_VALUE: &str = "zqplantedlive";

/// What the proscription judges, relative to the tree: every path to copy (each
/// home, the repo regime file among them, and each hardpoint), and the plant's
/// target — the first home and the first site field its scope judges.
struct zrbtdrt_Judged {
    paths: Vec<String>,
    plant_home: String,
    plant_field: String,
}

/// Read what the proscription judges from the proscription module itself, in a
/// child started at the tree, so no list and no field is copied here.
fn zrbtdrt_judged_paths(root: &Path, dir: &Path) -> Result<zrbtdrt_Judged, String> {
    let script = format!(
        "set -euo pipefail\n\
         source '{buv}'\n\
         source '{rbk}/rbc0/rbcc_constants.sh'\n\
         source '{rbk}/rbl0/rblm_proscription.sh'\n\
         zbuv_kindle\n\
         zrblm_kindle\n\
         echo '{mark_proscription}'\n\
         rblm_emit_proscription\n\
         echo '{mark_homes}'\n\
         rblm_emit_homes\n\
         echo '{mark_hardpoints}'\n\
         rblm_emit_hardpoints\n",
        buv = zrbtdrt_module(root, RBTCHF_BUV_VALIDATION),
        rbk = zrbtdrt_module(root, RBTCHF_RBK_ROOT),
        mark_proscription = ZRBTDRT_MARK_PROSCRIPTION,
        mark_homes = ZRBTDRT_MARK_HOMES,
        mark_hardpoints = ZRBTDRT_MARK_HARDPOINTS, //
    );
    let stdout = match rbtchf_run_bash(root, &script, dir, "judged-paths")? {
        (0, stdout, _) => stdout,
        (code, _, stderr) => {
            return Err(format!(
                "the proscription's listing exited {}: {}",
                code,
                stderr.trim(), //
            ));
        }
    };
    let mut paths = Vec::new();
    let mut homes: Vec<(String, String)> = Vec::new();
    let mut site: Vec<(String, String)> = Vec::new();
    let mut section = "";
    for line in stdout.lines() {
        if line == ZRBTDRT_MARK_PROSCRIPTION
            || line == ZRBTDRT_MARK_HOMES
            || line == ZRBTDRT_MARK_HARDPOINTS
        {
            section = line;
            continue;
        }
        let fields: Vec<&str> = line.split('\t').collect();
        match section {
            ZRBTDRT_MARK_PROSCRIPTION
                if fields.len() >= 3 && fields[2] == ZRBTCHD_DISPOSITION_SITE =>
            {
                site.push((fields[0].to_string(), fields[1].to_string()));
            }
            ZRBTDRT_MARK_HOMES if fields.len() == 2 => {
                paths.push(fields[1].to_string());
                homes.push((fields[0].to_string(), fields[1].to_string()));
            }
            ZRBTDRT_MARK_HARDPOINTS if fields.len() == 3 => paths.push(fields[0].to_string()),
            _ => {}
        }
    }
    let (scope, plant_home) = homes
        .into_iter()
        .next()
        .ok_or_else(|| "the proscription listed no home".to_string())?;
    let plant_field = site
        .into_iter()
        .find(|(s, _)| *s == scope)
        .map(|(_, var)| var)
        .ok_or_else(|| {
            format!(
                "the proscription judges no site field of {}, the first home's scope",
                scope, //
            )
        })?;
    Ok(zrbtdrt_Judged {
        paths,
        plant_home,
        plant_field,
    })
}

/// Copy every judged path into a fresh scratch root beneath the case, then
/// lustrate there. The child starts in the scratch root, where every home and
/// the hardpoint resolve, and sources the kit by absolute path from the tree;
/// it must not start anywhere else, since lustration rewrites the homes it
/// finds in place.
fn zrbtdrt_lustrated_root(root: &Path, dir: &Path) -> Result<(PathBuf, zrbtdrt_Judged), String> {
    let scratch = dir.join(ZRBTDRT_SCRATCH_ROOT);
    zrbtdrt_mkdir(&scratch)?;
    let judged = zrbtdrt_judged_paths(root, dir)?;
    for rel in &judged.paths {
        let from = root.join(rel);
        let body = std::fs::read(&from).map_err(|e| {
            format!(
                "cannot read {}: {}",
                from.display(),
                e, //
            )
        })?;
        let to = scratch.join(rel);
        if let Some(parent) = to.parent() {
            zrbtdrt_mkdir(parent)?;
        }
        std::fs::write(&to, body).map_err(|e| {
            format!(
                "cannot write {}: {}",
                to.display(),
                e, //
            )
        })?;
    }

    let script = format!(
        "set -euo pipefail\n\
         export BURD_TEMP_DIR='{temp}'\n\
         source '{buc}'\n\
         source '{buym}'\n\
         source '{buh}'\n\
         source '{bubc}'\n\
         source '{buv}'\n\
         source '{rbk}/rbc0/rbcc_constants.sh'\n\
         source '{rbk}/rbl0/rblm_proscription.sh'\n\
         zbuh_kindle\n\
         zbuv_kindle\n\
         zrblm_kindle\n\
         rblm_lustrate_apply\n",
        temp = rbtcep_native_to_posix(dir),
        buc = zrbtdrt_module(root, ZRBTDRT_BUC_COMMAND),
        buym = zrbtdrt_module(root, ZRBTDRT_BUYM_YELP),
        buh = zrbtdrt_module(root, ZRBTDRT_BUH_HANDBOOK),
        bubc = zrbtdrt_module(root, ZRBTDRT_BUBC_CONSTANTS),
        buv = zrbtdrt_module(root, RBTCHF_BUV_VALIDATION),
        rbk = zrbtdrt_module(root, RBTCHF_RBK_ROOT), //
    );
    match rbtchf_run_bash(&scratch, &script, dir, "lustrate")? {
        (0, _, _) => Ok((scratch, judged)),
        (code, _, stderr) => Err(format!(
            "lustration over the scratch root exited {}: {}",
            code,
            stderr.trim(), //
        )),
    }
}

/// A LUSTRATED COPY IS STERILE: every site field of every home, and every
/// hardpoint, holds its sterile value once lustration has run, as damnatio's
/// value case reads it.
fn rbtdrt_lustration_sterile(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let root = zrbtchx_root()?;
        let (scratch, _) = zrbtdrt_lustrated_root(&root, dir)?;
        match crate::rbtchd_damnatio::zrbtdrq_proscribed_verdict(&root, &scratch, dir) {
            rbtcee_Verdict::Pass => Ok(()),
            rbtcee_Verdict::Fail(e) => Err(e),
            rbtcee_Verdict::Skip(e) => Err(e),
        }
    })())
}

/// A LIVE VALUE PLANTED ON AN EXPORT LINE REDS: after lustration a site field
/// is assigned on an export line in the first scratch home, and the case
/// passes only when the value case names that field, the reader's self-proof
/// clean beside it.
fn rbtdrt_lustration_export_plant(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let root = zrbtchx_root()?;
        let (scratch, judged) = zrbtdrt_lustrated_root(&root, dir)?;
        let home = judged.plant_home;
        let field = judged.plant_field;
        let path = scratch.join(&home);
        let mut body = std::fs::read_to_string(&path).map_err(|e| {
            format!(
                "cannot read {}: {}",
                path.display(),
                e, //
            )
        })?;
        body.push_str(&format!(
            "export {}={}\n",
            field,
            ZRBTDRT_PLANT_VALUE, //
        ));
        zrbtdrt_write(&path, &body)?;

        let (findings, inventory) = zrbtdrq_proscribed_findings(&root, &scratch, dir)?;
        let _ = zrbtchx_report(
            dir,
            "proscribed",
            &findings,
            &inventory,
            "unsterilized site value(s)",
        );
        if let Some(blind) = findings.iter().find(|f| f.file == RBTCHD_DAMNATIO_SELF) {
            return Err(format!(
                "the value reader failed its self-proof: {}",
                blind.detail, //
            ));
        }
        let named = format!(
            "{} {}",
            field,
            ZRBTDRQ_DETAIL_UNSANCTIONED, //
        );
        if findings.iter().any(|f| f.file == home && f.detail == named) {
            Ok(())
        } else {
            Err(format!(
                "the export plant of {} in {} went unnamed: {} finding(s), none naming it",
                field,
                home,
                findings.len(), //
            ))
        }
    })())
}

// ── The pool build poll ──────────────────────────────────────

/// The await's identities in the harness, all synthetic. A poll's infix is the
/// prefix, the variant and the poll's ordinal joined as the await joins them.
/// Mirror: rbgp_payor.sh `zrbgp_pool_build_submit_await`, its poll infix line.
const ZRBTDRT_POLL_PREFIX: &str = "zqpoll";
const ZRBTDRT_POLL_VARIANT: &str = "zqvariant";
const ZRBTDRT_POLL_INFIX_JOIN: &str = "_poll_";
const ZRBTDRT_POLL_LABEL: &str = "PollProof";

/// The HTTP code the seam forces over the first poll.
const ZRBTDRT_POLL_FORCED: &str = "503";

/// The served bodies: the submit naming the build, a 200 carrying no status, and
/// the two terminal statuses. Synthetic throughout.
const ZRBTDRT_SERVED_SUBMIT: &str = "200\t{\"metadata\":{\"build\":{\"id\":\"zqbuild\"}}}";
const ZRBTDRT_SERVED_STATUSLESS: &str = "200\t{\"id\":\"zqbuild\"}";
const ZRBTDRT_SERVED_SUCCESS: &str = "200\t{\"status\":\"SUCCESS\"}";
const ZRBTDRT_SERVED_FAILURE: &str = "200\t{\"status\":\"FAILURE\"}";

/// The code a served row opens with where the await read a 200.
const ZRBTDRT_SERVED_OK_HEAD: &str = "200\t";

/// The await's lines the arms assert. Mirror: rbgp_payor.sh
/// `zrbgp_pool_build_submit_await` — same literals.
const ZRBTDRT_POLL_ON_FRAGMENT: &str = "HTTP 503, polling on";
const ZRBTDRT_TERMINAL_SUCCESS_FRAGMENT: &str = "terminal = SUCCESS";
const ZRBTDRT_ENDED_FAILURE_FRAGMENT: &str = "ended FAILURE, not SUCCESS";

/// The harness's stand-ins for the transport and the wait. `curl` reads the
/// response file from its options, drains the header list from its standard
/// input, serves the next row of the sequence file — the body to the response
/// file and the code on its standard output — and logs each row it served;
/// a sequence run dry serves a 404. `sleep` returns at once. A child the
/// await's substitutions spawn inherits both, so the count rides a file.
const ZRBTDRT_POLL_STUBS: &str = r#"sleep() { :; }
curl() {
  local z_out=""
  while test "$#" -gt 0; do
    case "$1" in
      -o) z_out="${2:-}"; shift ;;
    esac
    shift
  done
  test -n "${z_out}" || return 2
  cat > /dev/null
  local z_n=""
  z_n=$(<"${z_count}")
  z_n=$((z_n + 1))
  printf '%s' "${z_n}" > "${z_count}"
  local z_line=""
  z_line=$(sed -n "${z_n}p" "${z_sequence}")
  test -n "${z_line}" || z_line="${z_exhausted}"
  printf '%s\n' "${z_line}" >> "${z_served}"
  printf '%s' "${z_line#*$'\t'}" > "${z_out}"
  printf '%s' "${z_line%%$'\t'*}"
}
"#;

/// What one harness run left behind: its exit, both streams together, and the
/// rows the stub served.
struct zrbtdrt_Polled {
    code: i32,
    said: String,
    served: Vec<String>,
}

/// The opening every payor child runs: the HTTP road and the payor module
/// sourced and kindled, the regime values they read set synthetic, and no
/// regime and no credential module kindled.
fn zrbtdrt_payor_kindled(root: &Path, temp: &Path) -> String {
    format!(
        "set -euo pipefail\n\
         BURD_TEMP_DIR='{temp}'\n\
         BURD_MOORINGS_DIR='{moorings}'\n\
         source '{buc}'\n\
         source '{buym}'\n\
         source '{bubc}'\n\
         source '{buv}'\n\
         source '{burd}'\n\
         source '{rbk}/rbc0/rbcc_constants.sh'\n\
         source '{rbk}/rbg0/rbgc_constants.sh'\n\
         source '{rbk}/rbg0/rbgo_oauth.sh'\n\
         source '{rbk}/rbu0/rbuh_http.sh'\n\
         source '{rbk}/rbg0/rbge_rest.sh'\n\
         source '{rbk}/rbg0/rbgi_iam.sh'\n\
         source '{rbk}/rbg0/rbgp_payor.sh'\n\
         zbuv_kindle\n\
         zburd_kindle\n\
         RBRD_GCP_REGION='zqregion'\n\
         RBDC_DEPOT_PROJECT_ID='zqdepot'\n\
         RBRP_PAYOR_PROJECT_ID='zqpayor'\n\
         zrbcc_kindle\n\
         zrbgc_kindle\n\
         zrbgo_kindle\n\
         zrbuh_kindle\n\
         zrbge_kindle\n\
         zrbgi_kindle\n\
         zrbgp_kindle\n",
        temp = rbtcep_native_to_posix(temp),
        moorings = RBTGEC_MOORINGS_DIR,
        buc = zrbtdrt_module(root, ZRBTDRT_BUC_COMMAND),
        buym = zrbtdrt_module(root, ZRBTDRT_BUYM_YELP),
        bubc = zrbtdrt_module(root, ZRBTDRT_BUBC_CONSTANTS),
        buv = zrbtdrt_module(root, RBTCHF_BUV_VALIDATION),
        burd = zrbtdrt_module(root, ZRBTDRT_BURD_REGIME),
        rbk = zrbtdrt_module(root, RBTCHF_RBK_ROOT), //
    )
}

/// Drive the pool build await once over a served sequence, the fault seam aimed
/// at `fault` where one is given and the slot left empty otherwise. The child
/// kindles the HTTP road and the payor module and nothing that mints: the
/// regime values the await reads are set synthetic, and no regime kindles.
fn zrbtdrt_poll(
    dir: &Path,
    label: &str,
    sequence: &[&str],
    fault: Option<&str>,
) -> Result<zrbtdrt_Polled, String> {
    let root = zrbtchx_root()?;
    let temp = dir.join(format!(
        "{}-temp",
        label, //
    ));
    zrbtdrt_mkdir(&temp)?;
    let sequence_path = dir.join(format!(
        "{}-sequence.txt",
        label, //
    ));
    let served_path = dir.join(format!(
        "{}-served.txt",
        label, //
    ));
    let count_path = dir.join(format!(
        "{}-count.txt",
        label, //
    ));
    let build_path = dir.join(format!(
        "{}-build.json",
        label, //
    ));
    let mut rows = sequence.join("\n");
    rows.push('\n');
    zrbtdrt_write(&sequence_path, &rows)?;
    zrbtdrt_write(&served_path, "")?;
    zrbtdrt_write(&count_path, "0")?;
    zrbtdrt_write(&build_path, "{}")?;

    let tweak = match fault {
        Some(spec) => format!(
            "BURE_TWEAK_NAME=\"${{RBCC_tweak_http_fault}}\"\n\
             BURE_TWEAK_VALUE='{}'\n",
            spec, //
        ),
        None => "unset BURE_TWEAK_NAME BURE_TWEAK_VALUE\n".to_string(),
    };
    let script = format!(
        "{kindled}\
         z_sequence='{sequence}'\n\
         z_served='{served}'\n\
         z_count='{count}'\n\
         z_exhausted=$'404\\t{{}}'\n\
         {stubs}\
         {tweak}\
         zrbgp_pool_build_submit_await 'zqtoken' '{variant}' 'zqpool' '{build}' '{prefix}' '{op}' ''\n",
        kindled = zrbtdrt_payor_kindled(&root, &temp),
        sequence = rbtcep_native_to_posix(&sequence_path),
        served = rbtcep_native_to_posix(&served_path),
        count = rbtcep_native_to_posix(&count_path),
        stubs = ZRBTDRT_POLL_STUBS,
        tweak = tweak,
        variant = ZRBTDRT_POLL_VARIANT,
        build = rbtcep_native_to_posix(&build_path),
        prefix = ZRBTDRT_POLL_PREFIX,
        op = ZRBTDRT_POLL_LABEL, //
    );
    let (code, stdout, stderr) = rbtchf_run_bash(&root, &script, dir, label)?;
    let served = std::fs::read_to_string(&served_path)
        .map_err(|e| {
            format!(
                "cannot read {}: {}",
                served_path.display(),
                e, //
            )
        })?
        .lines()
        .map(str::to_string)
        .collect();
    Ok(zrbtdrt_Polled {
        code,
        said: format!(
            "--- stdout ---\n{}\n--- stderr ---\n{}",
            stdout,
            stderr, //
        ),
        served,
    })
}

/// A 5XX ON A POLL POLLS ON: the seam forces the first poll's code to 503 over a
/// 200 carrying no status, and the await polls on to the SUCCESS served next.
/// Exactly three rows are served — the submit and two polls — so no cancel ran.
fn rbtdrt_poll_forced_503(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let fault = format!(
            "{}_{}{}{}={}",
            ZRBTDRT_POLL_PREFIX,
            ZRBTDRT_POLL_VARIANT,
            ZRBTDRT_POLL_INFIX_JOIN,
            1,
            ZRBTDRT_POLL_FORCED, //
        );
        let polled = zrbtdrt_poll(
            dir,
            "poll-503",
            &[
                ZRBTDRT_SERVED_SUBMIT,
                ZRBTDRT_SERVED_STATUSLESS,
                ZRBTDRT_SERVED_SUCCESS, //
            ],
            Some(&fault),
        )?;
        if polled.code != 0 {
            return Err(format!(
                "the await exited {} where the forced 503 should have polled on\n{}",
                polled.code,
                polled.said, //
            ));
        }
        for needle in [ZRBTDRT_POLL_ON_FRAGMENT, ZRBTDRT_TERMINAL_SUCCESS_FRAGMENT] {
            if !polled.said.contains(needle) {
                return Err(format!(
                    "the await did not say '{}'\n{}",
                    needle,
                    polled.said, //
                ));
            }
        }
        if polled.served.len() != 3 {
            return Err(format!(
                "the stub served {} row(s), not the submit and two polls: {:?}",
                polled.served.len(),
                polled.served, //
            ));
        }
        if !polled.served[1].starts_with(ZRBTDRT_SERVED_OK_HEAD) {
            return Err(format!(
                "the first poll was served '{}', not a 200 for the seam to force",
                polled.served[1], //
            ));
        }
        Ok(())
    })())
}

/// A BUILD ENDING FAILURE DIES: the first poll is served FAILURE and the await
/// dies naming the build's end.
fn rbtdrt_poll_ended_failure(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let polled = zrbtdrt_poll(
            dir,
            "poll-failure",
            &[
                ZRBTDRT_SERVED_SUBMIT,
                ZRBTDRT_SERVED_FAILURE, //
            ],
            None,
        )?;
        if polled.code == 0 {
            return Err(format!(
                "the await exited 0 over a build that ended FAILURE\n{}",
                polled.said, //
            ));
        }
        if !polled.said.contains(ZRBTDRT_ENDED_FAILURE_FRAGMENT) {
            return Err(format!(
                "the await exited {} without saying '{}'\n{}",
                polled.code,
                ZRBTDRT_ENDED_FAILURE_FRAGMENT,
                polled.said, //
            ));
        }
        Ok(())
    })())
}

// ── The workforce pool guard ─────────────────────────────────

/// The organization, the pool and the session length the guard runs under, all
/// synthetic, and the session length a planted pool stands drifted to.
const ZRBTDRT_GUARD_ORG: &str = "zqorg";
const ZRBTDRT_GUARD_POOL: &str = "zqguarded";
const ZRBTDRT_GUARD_SESSION: &str = "43200s";
const ZRBTDRT_GUARD_DRIFTED: &str = "3600s";

/// The description a pool no founding marked stands with.
const ZRBTDRT_GUARD_UNMARKED: &str = "zq some other use";

/// The founding marker, read by the child from its one home. Mirror:
/// rbgc_constants.sh `RBGC_WORKFORCE_POOL_MARKER` — same name.
const ZRBTDRT_GUARD_MARKER: &str = "${RBGC_WORKFORCE_POOL_MARKER}";

/// The verb's lines the cases assert, each naming the planted pool. Mirror:
/// rbgp_payor.sh `rbgp_manor_instaurate`, its closing banner and its refusal of
/// an unmarked pool — same literals.
const ZRBTDRT_GUARD_FOUNDED_FRAGMENT: &str = "founded workforce pool zqguarded";
const ZRBTDRT_GUARD_TAKEN_FRAGMENT: &str = "took up standing workforce pool zqguarded";
const ZRBTDRT_GUARD_REFUSED_FRAGMENT: &str = "Workforce pool zqguarded was not founded by";

/// The requests the cases look for, as the stub logs them: the method, a space
/// and the URL's own fragment. Mirror: rbgp_payor.sh `rbgp_manor_instaurate`,
/// its pool create and its pool patch.
const ZRBTDRT_GUARD_CREATE: &str = "POST ";
const ZRBTDRT_GUARD_CREATE_URL: &str = "/workforcePools?workforcePoolId=zqguarded";
const ZRBTDRT_GUARD_PATCH: &str = "PATCH ";
const ZRBTDRT_GUARD_PATCH_URL: &str = "/workforcePools/zqguarded?updateMask=sessionDuration";

/// The teardown verb's lines the cases assert, each naming the planted pool.
/// Mirror: rbgp_payor.sh `rbgp_manor_raze`, its refusal of an unmarked pool and
/// its closing banner — same literals.
const ZRBTDRT_GUARD_SPARED_FRAGMENT: &str = "Workforce pool zqguarded unmarked";
const ZRBTDRT_GUARD_DELETED_FRAGMENT: &str = "workforce pool zqguarded force-deleted";

/// The teardown verb's delete, as the stub logs it. Mirror: rbgp_payor.sh
/// `rbgp_manor_raze`, its pool delete.
const ZRBTDRT_GUARD_DELETE: &str = "DELETE ";
const ZRBTDRT_GUARD_DELETE_URL: &str = "/workforcePools/zqguarded";

/// Google's words refusing a read of an API its project has not yet enabled, as
/// the founding run of 261130 logged them for the brands read, the project made
/// synthetic. Mirror: rbgc_constants.sh `RBGC_API_DISABLED_SIGNATURE` — the
/// text it matches.
const ZRBTDRT_GUARD_UNENABLED_WORDS: &str = "Cloud Identity-Aware Proxy API has not been used in project zqpayor before or it is disabled. Enable it by visiting https://console.developers.google.com/apis/api/iap.googleapis.com/overview?project=zqpayor then retry. If you enabled this API recently, wait a few minutes for the action to propagate to our systems and retry.";

/// A refusal in any other words.
const ZRBTDRT_GUARD_OTHER_WORDS: &str = "The caller does not have permission";

/// How many brands requests are refused before the answer, where the refusal
/// lifts, and a count no budget outlasts, where it never does.
const ZRBTDRT_GUARD_REFUSALS_LIFTED: usize = 2;
const ZRBTDRT_GUARD_REFUSALS_ENDLESS: usize = 1000;

/// The brands read, as the stub logs it, and the verb's die line for a refusal
/// it does not wait on, the refusal's words following it. Mirror: rbgp_payor.sh
/// `rbgp_manor_instaurate`, its audience gate — same literals.
const ZRBTDRT_GUARD_READ: &str = "GET ";
const ZRBTDRT_GUARD_BRANDS_URL: &str = "/brands";
const ZRBTDRT_GUARD_BRANDS_REFUSED_FRAGMENT: &str = "List payor OAuth brands (HTTP 403): ";

/// The console line the watch says once it waits. Mirror: rbge_rest.sh
/// `rbge_api_first_read` — same literal.
const ZRBTDRT_GUARD_WATCH_WAIT_FRAGMENT: &str = "Google answers that the API is not yet enabled";

/// The epoch the stub's clock starts from.
const ZRBTDRT_GUARD_CLOCK_START: i64 = 1_000_000_000;

/// The harness's stand-ins for the verb's other calls, the transport and the
/// wait. `sleep` returns at once, advancing the clock file by the seconds it was
/// asked for, and `date +%s` reads that clock, so a wait read off the wall clock
/// spends its whole budget in no real time. `curl` takes its method, response
/// file and URL from its options, drains the header list from its standard
/// input, logs the method and the URL, and answers by them; a road it does not
/// know is served a 404. The brands road serves the planted refusal for as many
/// of its requests as are planted, counted in a file, and the brands after
/// them. The pool asked for by its id stands as planted until a delete is
/// logged and deleted after it, and is served a 404 where none is planted.
const ZRBTDRT_GUARD_STUBS: &str = r#"sleep() {
  local z_stub_now=""
  z_stub_now=$(<"${z_clock}")
  printf '%s' "$((z_stub_now + ${1:-0}))" > "${z_clock}"
}
date() {
  if test "${1:-}" = "+%s"; then
    printf '%s\n' "$(<"${z_clock}")"
  else
    command date "$@"
  fi
}
rbgp_authenticate_capture() { printf '%s' 'zqtoken'; }
rbge_api_enable() { :; }
rbgi_add_project_iam_role() { :; }
rbgb_bucket_ensure() { :; }
curl() {
  local z_stub_out=""
  local z_stub_method=""
  local z_stub_url=""
  while test "$#" -gt 0; do
    case "$1" in
      -o) z_stub_out="${2:-}"; shift ;;
      -X) z_stub_method="${2:-}"; shift ;;
    esac
    z_stub_url="$1"
    shift
  done
  test -n "${z_stub_out}" || return 2
  cat > /dev/null
  printf '%s %s\n' "${z_stub_method}" "${z_stub_url}" >> "${z_asked}"
  local z_stub_code="200"
  case "${z_stub_method} ${z_stub_url}" in
    "GET "*/brands)
      local z_stub_n=""
      z_stub_n=$(<"${z_brands_count}")
      z_stub_n=$((z_stub_n + 1))
      printf '%s' "${z_stub_n}" > "${z_brands_count}"
      if test "${z_stub_n}" -le "${z_refusals}"; then
        printf '%s' "${z_refusal}" > "${z_stub_out}"; z_stub_code="403"
      else
        printf '%s' '{"brands":[{"orgInternalOnly":true}]}' > "${z_stub_out}"
      fi
      ;;
    "GET "*/billingInfo)                       printf '%s' '{"billingAccountName":"billingAccounts/zqbilling"}' > "${z_stub_out}" ;;
    "GET "*"/workforcePools?parent="*)         printf '%s' "${z_listing}" > "${z_stub_out}" ;;
    "POST "*"/workforcePools?workforcePoolId="*) printf '%s' '{"done":true}' > "${z_stub_out}" ;;
    "PATCH "*"/workforcePools/"*)              printf '%s' '{}' > "${z_stub_out}" ;;
    "DELETE "*"/workforcePools/"*)             printf '%s' '{}' > "${z_stub_out}" ;;
    "GET "*"/workforcePools/"*)
      if test -z "${z_planted}"; then
        printf '%s' '{}' > "${z_stub_out}"; z_stub_code="404"
      elif grep -q '^DELETE ' "${z_asked}"; then
        printf '%s' '{"state":"DELETED"}' > "${z_stub_out}"
      else
        printf '%s' "${z_planted}" > "${z_stub_out}"
      fi
      ;;
    *)                                         printf '%s' '{}' > "${z_stub_out}"; z_stub_code="404" ;;
  esac
  printf '%s' "${z_stub_code}"
}
"#;

/// What one guard run left behind: its exit, both streams together, the
/// requests the stub logged, each the method, a space and the URL, and the
/// seconds its clock stood at when the verb ended.
struct zrbtdrt_Guarded {
    code: i32,
    said: String,
    asked: Vec<String>,
    clock: i64,
}

/// A refusal the brands road serves: how many of its requests are refused, and
/// the error message each refusal carries.
struct zrbtdrt_Refusal<'a> {
    count: usize,
    message: &'a str,
}

impl zrbtdrt_Guarded {
    /// The positions in the log of every brands read.
    fn zrbtdrt_brands_asked(&self) -> Vec<usize> {
        self.asked
            .iter()
            .enumerate()
            .filter(|(_, row)| {
                row.starts_with(ZRBTDRT_GUARD_READ) && row.ends_with(ZRBTDRT_GUARD_BRANDS_URL)
            })
            .map(|(index, _)| index)
            .collect()
    }

    /// The seconds the verb's waits spent on the stub's clock.
    fn zrbtdrt_waited(&self) -> i64 {
        self.clock - ZRBTDRT_GUARD_CLOCK_START
    }

    fn zrbtdrt_asked(&self, method: &str, url: &str) -> bool {
        self.asked
            .iter()
            .any(|row| row.starts_with(method) && row.ends_with(url))
    }

    fn zrbtdrt_asked_method(&self, method: &str) -> bool {
        self.asked.iter().any(|row| row.starts_with(method))
    }

    fn zrbtdrt_says(&self, fragment: &str) -> Result<(), String> {
        if self.said.contains(fragment) {
            Ok(())
        } else {
            Err(format!(
                "the verb exited {} without saying '{}'\nasked: {:?}\n{}",
                self.code,
                fragment,
                self.asked,
                self.said, //
            ))
        }
    }

    fn zrbtdrt_exits(&self, sound: bool) -> Result<(), String> {
        if (self.code == 0) == sound {
            Ok(())
        } else {
            Err(format!(
                "the verb exited {} where it should have {}\nasked: {:?}\n{}",
                self.code,
                if sound { "succeeded" } else { "refused" },
                self.asked,
                self.said, //
            ))
        }
    }
}

/// Drive one of the manor's two pool verbs once, one live pool standing at the
/// configured id under `description` where one is given, in the organization's
/// listing and by its id alike, and no pool otherwise. A planted pool's session
/// length is drifted, so a verb that takes it up has a reconcile to ask for. The
/// brands road serves `refusal` where one is given and answers at once
/// otherwise. The confirmation is skipped, so a verb that confirms reads no
/// terminal.
fn zrbtdrt_guard_drive(
    dir: &Path,
    label: &str,
    verb: &str,
    description: Option<&str>,
    refusal: Option<&zrbtdrt_Refusal>,
) -> Result<zrbtdrt_Guarded, String> {
    let root = zrbtchx_root()?;
    let temp = dir.join(format!(
        "{}-temp",
        label, //
    ));
    zrbtdrt_mkdir(&temp)?;
    let asked_path = dir.join(format!(
        "{}-asked.txt",
        label, //
    ));
    zrbtdrt_write(&asked_path, "")?;
    let clock_path = dir.join(format!(
        "{}-clock.txt",
        label, //
    ));
    zrbtdrt_write(&clock_path, &ZRBTDRT_GUARD_CLOCK_START.to_string())?;
    let brands_count_path = dir.join(format!(
        "{}-brands-count.txt",
        label, //
    ));
    zrbtdrt_write(&brands_count_path, "0")?;

    let refused = match refusal {
        Some(planted) => format!(
            "z_refusals='{count}'\n\
             z_refusal=$(jq -n --arg message '{message}' \
             '{{error: {{code: 403, message: $message, status: \"PERMISSION_DENIED\"}}}}')\n",
            count = planted.count,
            message = planted.message, //
        ),
        None => "z_refusals='0'\nz_refusal=''\n".to_string(),
    };

    let listing = match description {
        Some(text) => format!(
            "z_planted=$(jq -n --arg description \"{text}\" \
             '{{name: \"locations/global/workforcePools/{pool}\", \
             state: \"ACTIVE\", sessionDuration: \"{drifted}\", description: $description}}')\n\
             z_listing=$(jq -n --argjson pool \"${{z_planted}}\" '{{workforcePools: [$pool]}}')\n",
            text = text,
            pool = ZRBTDRT_GUARD_POOL,
            drifted = ZRBTDRT_GUARD_DRIFTED, //
        ),
        None => "z_planted=''\nz_listing='{}'\n".to_string(),
    };
    let script = format!(
        "{kindled}\
         RBRP_OPERATOR_EMAIL='zqpayor@invalid'\n\
         RBRP_BILLING_ACCOUNT_ID='zqbilling'\n\
         RBRW_ORG_ID='{org}'\n\
         RBRW_WORKFORCE_POOL_ID='{pool}'\n\
         RBRW_SESSION_DURATION='{session}'\n\
         BURE_CONFIRM='skip'\n\
         unset BURE_TWEAK_NAME BURE_TWEAK_VALUE\n\
         z_asked='{asked}'\n\
         z_clock='{clock}'\n\
         z_brands_count='{brands_count}'\n\
         {listing}\
         {refused}\
         {stubs}\
         {verb}\n",
        kindled = zrbtdrt_payor_kindled(&root, &temp),
        org = ZRBTDRT_GUARD_ORG,
        pool = ZRBTDRT_GUARD_POOL,
        session = ZRBTDRT_GUARD_SESSION,
        asked = rbtcep_native_to_posix(&asked_path),
        clock = rbtcep_native_to_posix(&clock_path),
        brands_count = rbtcep_native_to_posix(&brands_count_path),
        listing = listing,
        refused = refused,
        stubs = ZRBTDRT_GUARD_STUBS,
        verb = verb, //
    );
    let (code, stdout, stderr) = rbtchf_run_bash(&root, &script, dir, label)?;
    let asked = std::fs::read_to_string(&asked_path)
        .map_err(|e| {
            format!(
                "cannot read {}: {}",
                asked_path.display(),
                e, //
            )
        })?
        .lines()
        .map(str::to_string)
        .collect();
    let clock_read = std::fs::read_to_string(&clock_path).map_err(|e| {
        format!(
            "cannot read {}: {}",
            clock_path.display(),
            e, //
        )
    })?;
    let clock = clock_read.trim().parse::<i64>().map_err(|e| {
        format!(
            "the clock in {} reads '{}', not seconds: {}",
            clock_path.display(),
            clock_read,
            e, //
        )
    })?;
    Ok(zrbtdrt_Guarded {
        code,
        said: format!(
            "--- stdout ---\n{}\n--- stderr ---\n{}",
            stdout,
            stderr, //
        ),
        asked,
        clock,
    })
}

/// Drive the manor's setup verb. Mirror: rbgp_payor.sh `rbgp_manor_instaurate`
/// — same name.
fn zrbtdrt_guard(
    dir: &Path,
    label: &str,
    description: Option<&str>,
) -> Result<zrbtdrt_Guarded, String> {
    zrbtdrt_guard_drive(dir, label, "rbgp_manor_instaurate", description, None)
}

/// Drive the manor's setup verb over an empty listing, its brands read served
/// `refusal`. Mirror: rbgp_payor.sh `rbgp_manor_instaurate` — same name.
fn zrbtdrt_guard_refused(
    dir: &Path,
    label: &str,
    refusal: &zrbtdrt_Refusal,
) -> Result<zrbtdrt_Guarded, String> {
    zrbtdrt_guard_drive(dir, label, "rbgp_manor_instaurate", None, Some(refusal))
}

/// Drive the manor's teardown verb. Mirror: rbgp_payor.sh `rbgp_manor_raze` —
/// same name.
fn zrbtdrt_guard_teardown(
    dir: &Path,
    label: &str,
    description: Option<&str>,
) -> Result<zrbtdrt_Guarded, String> {
    zrbtdrt_guard_drive(dir, label, "rbgp_manor_raze", description, None)
}

/// NO POOL AT THE CONFIGURED ID IS FOUNDED: the verb asks for the create and
/// closes saying it founded the pool.
fn rbtdrt_guard_founds(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let guarded = zrbtdrt_guard(dir, "guard-founds", None)?;
        guarded.zrbtdrt_exits(true)?;
        if !guarded.zrbtdrt_asked(ZRBTDRT_GUARD_CREATE, ZRBTDRT_GUARD_CREATE_URL) {
            return Err(format!(
                "no pool stood and no create was asked for: {:?}",
                guarded.asked, //
            ));
        }
        guarded.zrbtdrt_says(ZRBTDRT_GUARD_FOUNDED_FRAGMENT)
    })())
}

/// A LIVE MARKED POOL IS TAKEN UP: the verb reconciles its session length and
/// nothing else, asks for no create, and closes saying it took the pool up.
fn rbtdrt_guard_takes_up(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let guarded = zrbtdrt_guard(dir, "guard-takes-up", Some(ZRBTDRT_GUARD_MARKER))?;
        guarded.zrbtdrt_exits(true)?;
        if guarded.zrbtdrt_asked_method(ZRBTDRT_GUARD_CREATE) {
            return Err(format!(
                "a marked pool stood and a create was asked for: {:?}",
                guarded.asked, //
            ));
        }
        if !guarded.zrbtdrt_asked(ZRBTDRT_GUARD_PATCH, ZRBTDRT_GUARD_PATCH_URL) {
            return Err(format!(
                "a marked pool stood drifted and its session length alone was not reconciled: {:?}",
                guarded.asked, //
            ));
        }
        guarded.zrbtdrt_says(ZRBTDRT_GUARD_TAKEN_FRAGMENT)
    })())
}

/// A LIVE UNMARKED POOL IS REFUSED: the verb dies naming the pool, and neither a
/// patch nor a create was asked for.
fn rbtdrt_guard_refuses_unmarked(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let guarded = zrbtdrt_guard(dir, "guard-refuses-unmarked", Some(ZRBTDRT_GUARD_UNMARKED))?;
        guarded.zrbtdrt_exits(false)?;
        guarded.zrbtdrt_says(ZRBTDRT_GUARD_REFUSED_FRAGMENT)?;
        for method in [ZRBTDRT_GUARD_PATCH, ZRBTDRT_GUARD_CREATE] {
            if guarded.zrbtdrt_asked_method(method) {
                return Err(format!(
                    "an unmarked pool stood and a {}was asked for: {:?}",
                    method,
                    guarded.asked, //
                ));
            }
        }
        Ok(())
    })())
}

/// THE TEARDOWN REFUSES A LIVE UNMARKED POOL: the verb dies naming the pool, and
/// no delete was asked for.
fn rbtdrt_guard_spares_unmarked(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let guarded =
            zrbtdrt_guard_teardown(dir, "guard-spares-unmarked", Some(ZRBTDRT_GUARD_UNMARKED))?;
        guarded.zrbtdrt_exits(false)?;
        guarded.zrbtdrt_says(ZRBTDRT_GUARD_SPARED_FRAGMENT)?;
        if guarded.zrbtdrt_asked_method(ZRBTDRT_GUARD_DELETE) {
            return Err(format!(
                "an unmarked pool stood and a delete was asked for: {:?}",
                guarded.asked, //
            ));
        }
        Ok(())
    })())
}

/// THE TEARDOWN DELETES A LIVE MARKED POOL: the verb asks for the pool's delete
/// and closes saying it deleted the pool.
fn rbtdrt_guard_deletes_marked(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let guarded =
            zrbtdrt_guard_teardown(dir, "guard-deletes-marked", Some(ZRBTDRT_GUARD_MARKER))?;
        guarded.zrbtdrt_exits(true)?;
        if !guarded.zrbtdrt_asked(ZRBTDRT_GUARD_DELETE, ZRBTDRT_GUARD_DELETE_URL) {
            return Err(format!(
                "a marked pool stood and its delete was not asked for: {:?}",
                guarded.asked, //
            ));
        }
        guarded.zrbtdrt_says(ZRBTDRT_GUARD_DELETED_FRAGMENT)
    })())
}

/// A REFUSAL AS NOT YET ENABLED IS WAITED OUT: the brands read is refused twice
/// in Google's words for an API its project has not yet enabled, then answered;
/// the verb founds the pool on three brands requests, pausing between them, and
/// nothing is written before the third.
fn rbtdrt_guard_watch_lifts(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let guarded = zrbtdrt_guard_refused(
            dir,
            "guard-watch-lifts",
            &zrbtdrt_Refusal {
                count: ZRBTDRT_GUARD_REFUSALS_LIFTED,
                message: ZRBTDRT_GUARD_UNENABLED_WORDS,
            },
        )?;
        guarded.zrbtdrt_exits(true)?;
        let brands = guarded.zrbtdrt_brands_asked();
        if brands.len() != ZRBTDRT_GUARD_REFUSALS_LIFTED + 1 {
            return Err(format!(
                "the brands read was refused {} times and asked {} times, not {}: {:?}",
                ZRBTDRT_GUARD_REFUSALS_LIFTED,
                brands.len(),
                ZRBTDRT_GUARD_REFUSALS_LIFTED + 1,
                guarded.asked, //
            ));
        }
        let answered = brands[ZRBTDRT_GUARD_REFUSALS_LIFTED];
        if let Some(write) = guarded.asked[..answered]
            .iter()
            .find(|row| !row.starts_with(ZRBTDRT_GUARD_READ))
        {
            return Err(format!(
                "'{}' was asked before the brands read was answered: {:?}",
                write,
                guarded.asked, //
            ));
        }
        if guarded.zrbtdrt_waited() <= 0 {
            return Err(format!(
                "the brands read was asked again with no pause between: {:?}",
                guarded.asked, //
            ));
        }
        guarded.zrbtdrt_says(ZRBTDRT_GUARD_WATCH_WAIT_FRAGMENT)?;
        guarded.zrbtdrt_says(ZRBTDRT_GUARD_FOUNDED_FRAGMENT)
    })())
}

/// A REFUSAL IN OTHER WORDS IS NOT WAITED ON: the brands read is refused 403 in
/// words that are not an API's not yet enabled, and the verb dies on that one
/// request, printing them.
fn rbtdrt_guard_watch_other_words(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let guarded = zrbtdrt_guard_refused(
            dir,
            "guard-watch-other-words",
            &zrbtdrt_Refusal {
                count: ZRBTDRT_GUARD_REFUSALS_ENDLESS,
                message: ZRBTDRT_GUARD_OTHER_WORDS,
            },
        )?;
        guarded.zrbtdrt_exits(false)?;
        let brands = guarded.zrbtdrt_brands_asked();
        if brands.len() != 1 {
            return Err(format!(
                "a refusal in other words was asked {} times, not once: {:?}",
                brands.len(),
                guarded.asked, //
            ));
        }
        guarded.zrbtdrt_says(&format!(
            "{}{}",
            ZRBTDRT_GUARD_BRANDS_REFUSED_FRAGMENT,
            ZRBTDRT_GUARD_OTHER_WORDS, //
        ))
    })())
}

/// A REFUSAL THAT NEVER LIFTS DIES AT THE BUDGET: the brands read is refused in
/// Google's words for an API not yet enabled on every request, and the verb
/// waits the propagation deadline on the stub's clock, says it waits, writes
/// nothing, and dies printing Google's words.
fn rbtdrt_guard_watch_exhausts(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let guarded = zrbtdrt_guard_refused(
            dir,
            "guard-watch-exhausts",
            &zrbtdrt_Refusal {
                count: ZRBTDRT_GUARD_REFUSALS_ENDLESS,
                message: ZRBTDRT_GUARD_UNENABLED_WORDS,
            },
        )?;
        guarded.zrbtdrt_exits(false)?;
        let deadline = i64::from(RBTGEC_PROPAGATION_DEADLINE_SEC);
        if guarded.zrbtdrt_waited() < deadline {
            return Err(format!(
                "the verb died after waiting {}s, short of the {}s deadline: {:?}",
                guarded.zrbtdrt_waited(),
                deadline,
                guarded.asked, //
            ));
        }
        if let Some(other) = guarded.asked.iter().find(|row| {
            !(row.starts_with(ZRBTDRT_GUARD_READ) && row.ends_with(ZRBTDRT_GUARD_BRANDS_URL))
        }) {
            return Err(format!(
                "'{}' was asked though the brands read was never answered: {:?}",
                other,
                guarded.asked, //
            ));
        }
        guarded.zrbtdrt_says(ZRBTDRT_GUARD_WATCH_WAIT_FRAGMENT)?;
        guarded.zrbtdrt_says(ZRBTDRT_GUARD_UNENABLED_WORDS)
    })())
}

// ── The payor install's account check ────────────────────────

/// The accounts the install meets, all synthetic: the one the settings name and
/// another that authorizes in its place.
const ZRBTDRT_INSTALL_CONFIGURED: &str = "zqoperator@invalid";
const ZRBTDRT_INSTALL_OTHER: &str = "zqother@invalid";

/// The client the synthetic client JSON names, its secret, and the address the
/// case pastes. The JSON's project is the payor project the opening sets.
const ZRBTDRT_INSTALL_CLIENT: &str = "zqclient.apps.googleusercontent.com";
const ZRBTDRT_INSTALL_CLIENT_SECRET: &str = "zqclientsecret";
const ZRBTDRT_INSTALL_PASTE: &str = "http://localhost:8085/?code=zqcode&scope=email\n";

/// The bytes a standing credential holds before the install runs.
const ZRBTDRT_INSTALL_STANDING: &str =
    "RBRO_zSECRET_CLIENT_SECRET=zqstanding\nRBRO_zSECRET_REFRESH_TOKEN=zqstanding\n";

/// The line a stored credential carries, from the refresh token the stub's
/// token endpoint returns.
const ZRBTDRT_INSTALL_STORED_LINE: &str = "RBRO_zSECRET_REFRESH_TOKEN=zqrefresh";

/// The verb's refusals the cases assert. Mirror: rbgp_payor.sh `rbgp_install`,
/// its refusal of another account and of a blank setting — same literals.
const ZRBTDRT_INSTALL_OTHER_FRAGMENT: &str =
    "authorized as zqother@invalid, not as RBRP_OPERATOR_EMAIL zqoperator@invalid";
const ZRBTDRT_INSTALL_BLANK_FRAGMENT: &str = "RBRP_OPERATOR_EMAIL is blank";

/// The project read, as the stub logs its URL. Mirror: rbgp_payor.sh
/// `rbgp_install`, its payor project read.
const ZRBTDRT_INSTALL_PROJECT_READ: &str = "/projects/zqpayor/services/serviceusage.googleapis.com";

/// The harness's stand-ins for the transport and the wait. `curl` reads its
/// output file, method and URL from its options, drains its standard input and
/// logs the method and the URL. Asked with no output file, it is the token
/// endpoint and answers on its standard output; asked with one, it is a bearer
/// read, answering the userinfo read with the authorizing account and every
/// other read with an empty document, and printing the code.
const ZRBTDRT_INSTALL_STUBS: &str = r#"sleep() { :; }
curl() {
  local z_stub_out=""
  local z_stub_method="GET"
  local z_stub_url=""
  while test "$#" -gt 0; do
    case "$1" in
      -o) z_stub_out="${2:-}"; shift ;;
      -X) z_stub_method="${2:-}"; shift ;;
    esac
    z_stub_url="$1"
    shift
  done
  cat > /dev/null
  printf '%s %s\n' "${z_stub_method}" "${z_stub_url}" >> "${z_asked}"
  if test -z "${z_stub_out}"; then
    printf '%s' '{"access_token":"zqaccess","refresh_token":"zqrefresh","token_type":"Bearer"}'
    return 0
  fi
  case "${z_stub_url}" in
    */userinfo) jq -n --arg email "${z_authorized}" '{email: $email}' > "${z_stub_out}" ;;
    *)          printf '%s' '{}' > "${z_stub_out}" ;;
  esac
  printf '%s' '200'
}
buc_tabtarget() { printf '%s\n' "$*" >&2; }
RBZ_INSTAURATE_MANOR='zqinstaurate'
RBZ_LEVY_DEPOT='zqlevy'
"#;

/// What one install run left behind: its exit, both streams together, the
/// requests the stub logged, and the credential directory and file it was given.
struct zrbtdrt_Installed {
    code: i32,
    said: String,
    asked: Vec<String>,
    secrets: PathBuf,
    rbro: PathBuf,
}

impl zrbtdrt_Installed {
    fn zrbtdrt_says(&self, fragment: &str) -> Result<(), String> {
        if self.said.contains(fragment) {
            Ok(())
        } else {
            Err(format!(
                "the install exited {} without saying '{}'\nasked: {:?}\n{}",
                self.code,
                fragment,
                self.asked,
                self.said, //
            ))
        }
    }

    fn zrbtdrt_exits(&self, sound: bool) -> Result<(), String> {
        if (self.code == 0) == sound {
            Ok(())
        } else {
            Err(format!(
                "the install exited {} where it should have {}\nasked: {:?}\n{}",
                self.code,
                if sound { "stored" } else { "refused" },
                self.asked,
                self.said, //
            ))
        }
    }

    fn zrbtdrt_read_project(&self) -> bool {
        self.asked
            .iter()
            .any(|row| row.ends_with(ZRBTDRT_INSTALL_PROJECT_READ))
    }

    fn zrbtdrt_no_temp(&self) -> Result<(), String> {
        let temp = PathBuf::from(format!(
            "{}.tmp",
            self.rbro.display(), //
        ));
        if temp.exists() {
            Err(format!(
                "the install left {} standing",
                temp.display(), //
            ))
        } else {
            Ok(())
        }
    }

    /// A refusal asked no project read.
    fn zrbtdrt_no_project_read(&self) -> Result<(), String> {
        if self.zrbtdrt_read_project() {
            Err(format!(
                "the install refused and still asked the project read: {:?}",
                self.asked, //
            ))
        } else {
            Ok(())
        }
    }
}

/// Drive the install once, `authorized` the account the userinfo read answers
/// and `configured` the operator's setting, a standing credential planted where
/// `standing` is given and no credential directory otherwise.
fn zrbtdrt_install(
    dir: &Path,
    label: &str,
    configured: &str,
    authorized: &str,
    standing: Option<&str>,
) -> Result<zrbtdrt_Installed, String> {
    let root = zrbtchx_root()?;
    let temp = dir.join(format!(
        "{}-temp",
        label, //
    ));
    zrbtdrt_mkdir(&temp)?;
    let asked_path = dir.join(format!(
        "{}-asked.txt",
        label, //
    ));
    zrbtdrt_write(&asked_path, "")?;
    let json_path = dir.join(format!(
        "{}-client.json",
        label, //
    ));
    let json = format!(
        "{{\"installed\":{{\"client_id\":\"{}\",\"client_secret\":\"{}\",\"project_id\":\"zqpayor\"}}}}",
        ZRBTDRT_INSTALL_CLIENT,
        ZRBTDRT_INSTALL_CLIENT_SECRET, //
    );
    zrbtdrt_write(&json_path, &json)?;
    let paste_path = dir.join(format!(
        "{}-paste.txt",
        label, //
    ));
    zrbtdrt_write(&paste_path, ZRBTDRT_INSTALL_PASTE)?;
    let secrets = dir.join(format!(
        "{}-secrets",
        label, //
    ));
    let rbro = secrets.join("rbro.env");
    if let Some(bytes) = standing {
        zrbtdrt_mkdir(&secrets)?;
        zrbtdrt_write(&rbro, bytes)?;
    }

    let script = format!(
        "{kindled}\
         source '{buh}'\n\
         zbuh_kindle\n\
         RBDC_PAYOR_RBRO_FILE='{rbro}'\n\
         RBRP_OAUTH_CLIENT_ID='{client}'\n\
         RBRP_BILLING_ACCOUNT_ID='zqbilling'\n\
         RBRP_OPERATOR_EMAIL='{configured}'\n\
         BUZ_FOLIO='{json}'\n\
         unset BURE_TWEAK_NAME BURE_TWEAK_VALUE\n\
         z_asked='{asked}'\n\
         z_authorized='{authorized}'\n\
         {stubs}\
         rbgp_install < '{paste}'\n",
        kindled = zrbtdrt_payor_kindled(&root, &temp),
        buh = zrbtdrt_module(&root, ZRBTDRT_BUH_HANDBOOK),
        rbro = rbtcep_native_to_posix(&rbro),
        client = ZRBTDRT_INSTALL_CLIENT,
        configured = configured,
        json = rbtcep_native_to_posix(&json_path),
        asked = rbtcep_native_to_posix(&asked_path),
        authorized = authorized,
        stubs = ZRBTDRT_INSTALL_STUBS,
        paste = rbtcep_native_to_posix(&paste_path), //
    );
    let (code, stdout, stderr) = rbtchf_run_bash(&root, &script, dir, label)?;
    let asked = std::fs::read_to_string(&asked_path)
        .map_err(|e| {
            format!(
                "cannot read {}: {}",
                asked_path.display(),
                e, //
            )
        })?
        .lines()
        .map(str::to_string)
        .collect();
    Ok(zrbtdrt_Installed {
        code,
        said: format!(
            "--- stdout ---\n{}\n--- stderr ---\n{}",
            stdout,
            stderr, //
        ),
        asked,
        secrets,
        rbro,
    })
}

/// ANOTHER ACCOUNT IS REFUSED WITH NOTHING STORED: the install dies naming both
/// addresses, and no credential directory, file or temporary file was made and
/// no project read asked.
fn rbtdrt_install_refuses_other_account(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let installed = zrbtdrt_install(
            dir,
            "install-refuses-other",
            ZRBTDRT_INSTALL_CONFIGURED,
            ZRBTDRT_INSTALL_OTHER,
            None,
        )?;
        installed.zrbtdrt_exits(false)?;
        installed.zrbtdrt_says(ZRBTDRT_INSTALL_OTHER_FRAGMENT)?;
        if installed.secrets.exists() {
            return Err(format!(
                "another account authorized and the credential directory {} was made",
                installed.secrets.display(), //
            ));
        }
        installed.zrbtdrt_no_temp()?;
        installed.zrbtdrt_no_project_read()
    })())
}

/// ANOTHER ACCOUNT LEAVES A STANDING CREDENTIAL UNTOUCHED: the install dies, the
/// standing file's bytes are unchanged, no temporary file stands beside it and
/// no project read was asked.
fn rbtdrt_install_spares_standing(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let installed = zrbtdrt_install(
            dir,
            "install-spares-standing",
            ZRBTDRT_INSTALL_CONFIGURED,
            ZRBTDRT_INSTALL_OTHER,
            Some(ZRBTDRT_INSTALL_STANDING),
        )?;
        installed.zrbtdrt_exits(false)?;
        installed.zrbtdrt_says(ZRBTDRT_INSTALL_OTHER_FRAGMENT)?;
        let held = std::fs::read_to_string(&installed.rbro).map_err(|e| {
            format!(
                "cannot read the standing credential {}: {}",
                installed.rbro.display(),
                e, //
            )
        })?;
        if held != ZRBTDRT_INSTALL_STANDING {
            return Err(format!(
                "another account authorized and the standing credential changed: {:?}",
                held, //
            ));
        }
        installed.zrbtdrt_no_temp()?;
        installed.zrbtdrt_no_project_read()
    })())
}

/// A BLANK SETTING IS REFUSED BEFORE ANYTHING IS ASKED: the install dies naming
/// the setting, the stub logged no request, and no credential directory was made.
fn rbtdrt_install_refuses_blank_setting(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let installed = zrbtdrt_install(
            dir,
            "install-refuses-blank",
            "",
            ZRBTDRT_INSTALL_CONFIGURED,
            None,
        )?;
        installed.zrbtdrt_exits(false)?;
        installed.zrbtdrt_says(ZRBTDRT_INSTALL_BLANK_FRAGMENT)?;
        if !installed.asked.is_empty() {
            return Err(format!(
                "the setting stood blank and the install asked: {:?}",
                installed.asked, //
            ));
        }
        if installed.secrets.exists() {
            return Err(format!(
                "the setting stood blank and the credential directory {} was made",
                installed.secrets.display(), //
            ));
        }
        Ok(())
    })())
}

/// THE CONFIGURED ACCOUNT STORES: the install succeeds, the credential carries
/// the refresh token the exchange returned, no temporary file stands, and the
/// project read was asked.
fn rbtdrt_install_stores_configured(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let installed = zrbtdrt_install(
            dir,
            "install-stores-configured",
            ZRBTDRT_INSTALL_CONFIGURED,
            ZRBTDRT_INSTALL_CONFIGURED,
            None,
        )?;
        installed.zrbtdrt_exits(true)?;
        let held = std::fs::read_to_string(&installed.rbro).map_err(|e| {
            format!(
                "the configured account authorized and no credential reads at {}: {}",
                installed.rbro.display(),
                e, //
            )
        })?;
        if !held.lines().any(|line| line == ZRBTDRT_INSTALL_STORED_LINE) {
            return Err(format!(
                "the stored credential does not carry '{}'",
                ZRBTDRT_INSTALL_STORED_LINE, //
            ));
        }
        installed.zrbtdrt_no_temp()?;
        if !installed.zrbtdrt_read_project() {
            return Err(format!(
                "the configured account stored and no project read was asked: {:?}",
                installed.asked, //
            ));
        }
        Ok(())
    })())
}

// ── The marshal refusals ─────────────────────────────────────

/// The scratch clone's basename, and the folio zero is handed, which is not it.
const ZRBTDRT_CLONE: &str = "zqtree";
const ZRBTDRT_ZERO_FOLIO: &str = "zqothertree";

/// The branch the regulus-shaped clone stands on: any branch but the probe.
const ZRBTDRT_OFF_PROBE_BRANCH: &str = "zqregulus";

/// The clone's remote, as git names the origin a clone keeps.
const ZRBTDRT_ORIGIN: &str = "origin";

/// The station a clone's dispatch reads: the key its config regime names the
/// station file under, the synthetic station's values, and the stores it names
/// one level up from the clone.
const ZRBTDRT_STATION_KEY: &str = "BURC_STATION_FILE=";
const ZRBTDRT_STATION_USER: &str = "zqmarshal";
const ZRBTDRT_STATION_TINCTURE: &str = "zqm";
const ZRBTDRT_STATION_LOGS: &str = "logs-buk";
const ZRBTDRT_STATION_TACKROOM: &str = "tackroom-buk";
const ZRBTDRT_CONFIG_REGIME: &str = "burc.env";

/// The tabtarget directory, and the frontispieces a door stood from a donor is
/// given (dispatch reads only the colophon, the first dot-token).
const ZRBTDRT_TT_DIR: &str = "tt";
const ZRBTDRT_FRONT_ZERO: &str = "MarshalZeroes";
const ZRBTDRT_FRONT_FEIGN: &str = "MarshalFeigns";

/// The clone's own constants module, the one declaration of the probe branch,
/// and the bash child that prints it.
const ZRBTDRT_CONSTANTS_MODULE: &str = "Tools/rbk/rbc0/rbcc_constants.sh";
const ZRBTDRT_PROBE_READ: &str = r#"source "$1" && printf '%s\n' "${RBCC_probe_branch}""#;

/// Each rule's message, asserted beside the gate's code. Mirror: rblm_cli.sh,
/// `rblm_zero` and `rblm_feign` refusals — same literals.
const ZRBTDRT_ZERO_FRAGMENT: &str = "Marshal zero refuses: caller named tree";
const ZRBTDRT_BRANCH_FRAGMENT: &str = "Refusing to feign on branch";
const ZRBTDRT_REMOTE_FRAGMENT: &str = "Refusing to feign in a clone naming remote(s)";

/// git -C <tree> <args>, its failure an error naming the act.
fn zrbtdrt_git(tree: &Path, args: &[&str], act: &str) -> Result<String, String> {
    let output = Command::new("git")
        .arg("-C")
        .arg(tree)
        .args(args)
        .output()
        .map_err(|e| {
            format!(
                "cannot run git to {}: {}",
                act,
                e, //
            )
        })?;
    if !output.status.success() {
        return Err(format!(
            "git failed to {} (exit {:?}): {}",
            act,
            output.status.code(),
            String::from_utf8_lossy(&output.stderr).trim(), //
        ));
    }
    Ok(String::from_utf8_lossy(&output.stdout).into_owned())
}

/// The tabtarget in `tt` whose colophon is `colophon`, if one stands.
fn zrbtdrt_door(tt: &Path, colophon: &str) -> Result<Option<PathBuf>, String> {
    let head = format!(
        "{}.",
        colophon, //
    );
    let entries = std::fs::read_dir(tt).map_err(|e| {
        format!(
            "cannot list {}: {}",
            tt.display(),
            e, //
        )
    })?;
    for entry in entries.flatten() {
        let name = entry.file_name().to_string_lossy().into_owned();
        if name.starts_with(&head) && name.ends_with(".sh") {
            return Ok(Some(entry.path()));
        }
    }
    Ok(None)
}

/// A scratch clone of the committed tree inside the case, its station beside
/// it, and its door for `colophon` — the tree's own, or one stood from the
/// shipped donor where the tree withholds it.
fn zrbtdrt_marshal_clone(
    dir: &Path,
    colophon: &str,
    frontispiece: &str,
) -> Result<(PathBuf, PathBuf), String> {
    let root = zrbtchx_root()?;
    let clone = dir.join(ZRBTDRT_CLONE);
    let output = Command::new("git")
        .arg("clone")
        .arg("-q")
        .arg(&root)
        .arg(&clone)
        .output()
        .map_err(|e| {
            format!(
                "cannot run git clone: {}",
                e, //
            )
        })?;
    if !output.status.success() {
        return Err(format!(
            "git clone of {} failed: {}",
            root.display(),
            String::from_utf8_lossy(&output.stderr).trim(), //
        ));
    }

    let regime_path = clone.join(RBTGEC_MOORINGS_DIR).join(ZRBTDRT_CONFIG_REGIME);
    let regime = std::fs::read_to_string(&regime_path).map_err(|e| {
        format!(
            "cannot read {}: {}",
            regime_path.display(),
            e, //
        )
    })?;
    let station_rel = regime
        .lines()
        .find_map(|line| line.strip_prefix(ZRBTDRT_STATION_KEY))
        .ok_or_else(|| {
            format!(
                "{} carries no {} line",
                regime_path.display(),
                ZRBTDRT_STATION_KEY, //
            )
        })?;
    let station = clone.join(station_rel.trim());
    if let Some(parent) = station.parent() {
        zrbtdrt_mkdir(parent)?;
    }
    zrbtdrt_mkdir(&dir.join(ZRBTDRT_STATION_LOGS))?;
    zrbtdrt_mkdir(&dir.join(ZRBTDRT_STATION_TACKROOM))?;
    zrbtdrt_write(
        &station,
        &format!(
            "BURS_USER={}\nBURS_TINCTURE={}\nBURS_LOG_DIR=../{}\nBURS_TACKROOM=../{}\n",
            ZRBTDRT_STATION_USER,
            ZRBTDRT_STATION_TINCTURE,
            ZRBTDRT_STATION_LOGS,
            ZRBTDRT_STATION_TACKROOM, //
        ),
    )?;

    let tt = clone.join(ZRBTDRT_TT_DIR);
    let door = match zrbtdrt_door(&tt, colophon)? {
        Some(door) => door,
        None => {
            let donor = zrbtdrt_door(&tt, RBTGEC_QUALIFY_FAST)?.ok_or_else(|| {
                format!(
                    "{} carries neither {} nor its donor {}",
                    tt.display(),
                    colophon,
                    RBTGEC_QUALIFY_FAST, //
                )
            })?;
            let door = tt.join(format!(
                "{}.{}.sh",
                colophon,
                frontispiece, //
            ));
            brprs_program_copy(&donor, &door)?;
            door
        }
    };
    Ok((clone, door))
}

/// The probe branch's one name, read from the clone's own constants module by a
/// bash child.
fn zrbtdrt_probe_branch(clone: &Path) -> Result<String, String> {
    let module = rbtcep_native_to_posix(&clone.join(ZRBTDRT_CONSTANTS_MODULE));
    let output = Command::new(rbtcei_bash_program())
        .arg("-c")
        .arg(ZRBTDRT_PROBE_READ)
        .arg("bash")
        .arg(&module)
        .output()
        .map_err(|e| {
            format!(
                "cannot run the probe-branch read: {}",
                e, //
            )
        })?;
    let branch = String::from_utf8_lossy(&output.stdout).trim().to_string();
    if !output.status.success() || branch.is_empty() {
        return Err(format!(
            "the probe branch could not be read from {} (exit {:?}): {}",
            module,
            output.status.code(),
            String::from_utf8_lossy(&output.stderr).trim(), //
        ));
    }
    Ok(branch)
}

/// Drive a marshal door in its clone under the skip confirmation, and assert the
/// marshal gate's code and the rule's message.
fn zrbtdrt_marshal_refuses(
    dir: &Path,
    clone: &Path,
    door: &Path,
    args: &[&str],
    label: &str,
    fragment: &str,
) -> Result<(), String> {
    let mut cmd = rbtdri_rooted_tabtarget_command(door, dir)?;
    let output = cmd
        .args(args)
        .env(RBTCEI_BURE_CONFIRM_KEY, RBTCEI_BURE_CONFIRM_SKIP)
        .current_dir(clone)
        .output()
        .map_err(|e| {
            format!(
                "{}: cannot run {}: {}",
                label,
                door.display(),
                e, //
            )
        })?;
    let stdout = String::from_utf8_lossy(&output.stdout).into_owned();
    let stderr = String::from_utf8_lossy(&output.stderr).into_owned();
    let code = output.status.code().unwrap_or(-1);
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
    if code != RBTGEB_MARSHAL_DENTIL {
        return Err(format!(
            "{}: exited {} — expected the marshal gate's {}\nstdout:\n{}\n\nstderr:\n{}",
            label,
            code,
            RBTGEB_MARSHAL_DENTIL,
            stdout,
            stderr, //
        ));
    }
    if !stdout.contains(fragment) && !stderr.contains(fragment) {
        return Err(format!(
            "{}: the gate's code without the rule's message '{}'\nstdout:\n{}\n\nstderr:\n{}",
            label,
            fragment,
            stdout,
            stderr, //
        ));
    }
    Ok(())
}

/// ZERO REFUSES A TREE THAT IS NOT ITS OWN: handed a basename that is not the
/// clone's, zero refuses under the marshal gate before any write.
fn rbtdrt_marshal_zero_wrong_tree(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let (clone, door) = zrbtdrt_marshal_clone(dir, RBTGEC_MARSHAL_ZERO, ZRBTDRT_FRONT_ZERO)?;
        zrbtdrt_marshal_refuses(
            dir,
            &clone,
            &door,
            &[ZRBTDRT_ZERO_FOLIO],
            "zero-wrong-tree",
            ZRBTDRT_ZERO_FRAGMENT,
        )
    })())
}

/// FEIGN REFUSES OFF THE PROBE BRANCH: in a clone naming no remote, on a branch
/// of the case's own naming, feign refuses under the marshal gate.
fn rbtdrt_marshal_feign_off_probe(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let (clone, door) = zrbtdrt_marshal_clone(dir, RBTGEC_MARSHAL_FEIGN, ZRBTDRT_FRONT_FEIGN)?;
        zrbtdrt_git(
            &clone,
            &["remote", "remove", ZRBTDRT_ORIGIN],
            "remove the clone's remote",
        )?;
        zrbtdrt_git(
            &clone,
            &["checkout", "-q", "-b", ZRBTDRT_OFF_PROBE_BRANCH],
            "cut the off-probe branch",
        )?;
        zrbtdrt_marshal_refuses(
            dir,
            &clone,
            &door,
            &[],
            "feign-off-probe",
            ZRBTDRT_BRANCH_FRAGMENT,
        )
    })())
}

/// FEIGN REFUSES A CLONE NAMING A REMOTE: on the probe branch, in a clone that
/// keeps its remote, feign refuses under the marshal gate.
fn rbtdrt_marshal_feign_remote(dir: &Path) -> rbtcee_Verdict {
    zrbtdrt_verdict((|| {
        let (clone, door) = zrbtdrt_marshal_clone(dir, RBTGEC_MARSHAL_FEIGN, ZRBTDRT_FRONT_FEIGN)?;
        let probe = zrbtdrt_probe_branch(&clone)?;
        zrbtdrt_git(
            &clone,
            &["checkout", "-q", "-B", &probe],
            "cut the probe branch",
        )?;
        zrbtdrt_marshal_refuses(
            dir,
            &clone,
            &door,
            &[],
            "feign-remote",
            ZRBTDRT_REMOTE_FRAGMENT,
        )
    })())
}

// ── Cases and fixture ────────────────────────────────────────

pub static RBTDRT_CASES_PUBLISH_PATH: &[rbtcee_Case] = &[
    rbtcee_case!(rbtdrt_lustration_sterile),
    rbtcee_case!(rbtdrt_lustration_export_plant),
    rbtcee_case!(rbtdrt_poll_forced_503),
    rbtcee_case!(rbtdrt_poll_ended_failure),
    rbtcee_case!(rbtdrt_guard_refuses_unmarked),
    rbtcee_case!(rbtdrt_guard_founds),
    rbtcee_case!(rbtdrt_guard_takes_up),
    rbtcee_case!(rbtdrt_guard_spares_unmarked),
    rbtcee_case!(rbtdrt_guard_deletes_marked),
    rbtcee_case!(rbtdrt_guard_watch_lifts),
    rbtcee_case!(rbtdrt_guard_watch_other_words),
    rbtcee_case!(rbtdrt_guard_watch_exhausts),
    rbtcee_case!(rbtdrt_install_refuses_other_account),
    rbtcee_case!(rbtdrt_install_spares_standing),
    rbtcee_case!(rbtdrt_install_refuses_blank_setting),
    rbtcee_case!(rbtdrt_install_stores_configured),
    rbtcee_case!(rbtdrt_marshal_zero_wrong_tree),
    rbtcee_case!(rbtdrt_marshal_feign_off_probe),
    rbtcee_case!(rbtdrt_marshal_feign_remote), //
];

/// credless: a reveille member. Its three tabtarget launches are the marshal
/// doors, each guarded; the poll's seam, the pool guard's verbs and the payor
/// install ride direct-kindle children, never a launch.
pub static RBTDRT_FIXTURE_PUBLISH_PATH: rbtcee_Fixture = rbtcee_Fixture {
    name: RBTDRT_NAME_PUBLISH_PATH,
    disposition: rbtcee_Disposition::Independent,
    setup: None,
    teardown: None,
    cases: RBTDRT_CASES_PUBLISH_PATH,
    credless: true,
    tariff: rbtcee_Tariff {
        min_secs: None,
        max_secs: Some(20),
        invocations: Some(3),
    },
};
