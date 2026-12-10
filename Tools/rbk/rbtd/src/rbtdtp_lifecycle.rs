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
// Tests for rbtcgl_lifecycle — the depot-lifecycle fixture's own residue in
// rbrd.env: the probe line its stand-up appends and its tear-down strips.

use crate::rbtcgl_lifecycle::{
    zrbtcgl_append_tripwire_probe,
    zrbtdrp_strip_tripwire_probe, //
};
use crate::rbtteh_helpers::rbtteh_make_scratch;

/// A depot regime file in the shape the tree commits: every line closed by a
/// newline, the last a comment.
const RBTDTP_RBRD_AS_FOUND: &str = "RBRD_CLOUD_PREFIX=\nRBRD_DEPOT_MONIKER=\n# eof\n";

/// Append then strip leaves rbrd.env byte-for-byte as found, and a second
/// strip changes nothing — so a tree carrying every commit the fixture makes
/// ends with the same rbrd.env as the tree beneath them.
#[test]
fn rbtdtp_probe_strip_restores_as_found() {
    let dir = rbtteh_make_scratch("rbtdtp-probe-strip");
    let rbrd = dir.join("rbrd.env");
    std::fs::write(&rbrd, RBTDTP_RBRD_AS_FOUND).expect("write rbrd");

    zrbtcgl_append_tripwire_probe(&rbrd).expect("append probe");
    let appended = std::fs::read_to_string(&rbrd).expect("read after append");
    assert_ne!(appended, RBTDTP_RBRD_AS_FOUND, "append changed nothing");

    zrbtdrp_strip_tripwire_probe(&rbrd).expect("strip probe");
    let stripped = std::fs::read_to_string(&rbrd).expect("read after strip");

    zrbtdrp_strip_tripwire_probe(&rbrd).expect("strip probe again");
    let again = std::fs::read_to_string(&rbrd).expect("read after second strip");
    let _ = std::fs::remove_dir_all(&dir);

    assert_eq!(
        stripped, RBTDTP_RBRD_AS_FOUND,
        "the probe line still stands after the strip"
    );
    assert_eq!(
        again, RBTDTP_RBRD_AS_FOUND,
        "a second strip changed the file"
    );
}

/// A file carrying the probe line twice, as a halted run's commit beneath a
/// fresh run leaves it, loses both and keeps every other line.
#[test]
fn rbtdtp_probe_strip_takes_every_probe_line() {
    let dir = rbtteh_make_scratch("rbtdtp-probe-strip-twice");
    let rbrd = dir.join("rbrd.env");
    std::fs::write(&rbrd, RBTDTP_RBRD_AS_FOUND).expect("write rbrd");

    zrbtcgl_append_tripwire_probe(&rbrd).expect("append probe");
    zrbtcgl_append_tripwire_probe(&rbrd).expect("append probe again");
    zrbtdrp_strip_tripwire_probe(&rbrd).expect("strip probe");
    let stripped = std::fs::read_to_string(&rbrd).expect("read after strip");
    let _ = std::fs::remove_dir_all(&dir);

    assert_eq!(
        stripped, RBTDTP_RBRD_AS_FOUND,
        "a probe line still stands after the strip"
    );
}
