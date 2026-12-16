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
// RBTD Theurge — crucible test orchestrator for Recipe Bottle

#![deny(warnings)]
#![allow(non_camel_case_types)]
#![allow(private_interfaces)]

#[cfg_attr(rustfmt, rustfmt::skip)]
pub mod rbtgeb_breviary;
#[cfg_attr(rustfmt, rustfmt::skip)]
pub mod rbtgec_consts;
pub mod rbtcea_almanac;
pub mod rbtccp_probe;
pub mod rbtccc_crucible;
pub mod rbtcgd_dogfight;
pub mod rbtcee_engine;
pub mod rbtchf_fast;
pub mod rbtchh_handbook;
pub mod rbtcel_log;
pub mod rbtcgh_chain;
pub mod rbtcei_invocation;
pub mod rbtcct_touchstone;
pub mod rbtcgk_depot;
pub mod rbtcgf_freehold;
pub mod rbtchl_calibrant;
pub mod rbtcem_manifest;
pub mod rbtchn_conformance;
pub mod rbtcgo_onboarding;
pub mod rbtcga_attest;
pub mod rbtcgl_lifecycle;
pub mod rbtchd_damnatio;
pub mod rbtchx_pyx;
pub mod rbtchs_poison;
pub mod rbtchb_bash;
pub mod rbtchc_cupel;
pub mod rbtchy_python;
pub mod rbtcgp_patrol;
pub mod rbtccd_dowse;
pub mod rbtcep_platform;
pub mod rbtdrt_publish;
pub mod rbtdry_quiet;
pub mod rbtdrz_voorloper;

#[cfg(test)]
mod rbtteh_helpers;
#[cfg(test)]
mod rbttcp_probe;
#[cfg(test)]
mod rbttcc_crucible;
#[cfg(test)]
mod rbttee_engine;
#[cfg(test)]
mod rbttei_invocation;
#[cfg(test)]
mod rbttgf_freehold;
#[cfg(test)]
mod rbtthl_calibrant;
#[cfg(test)]
mod rbttem_manifest;
#[cfg(test)]
mod rbttgo_onboarding;
#[cfg(test)]
mod rbtdtp_lifecycle;
#[cfg(test)]
mod rbtthc_cupel;
#[cfg(test)]
mod rbttcd_dowse;
#[cfg(test)]
mod rbttep_platform;
