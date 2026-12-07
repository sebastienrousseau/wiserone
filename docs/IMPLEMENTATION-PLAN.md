<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->
<!--
Implementation plan template. Global rules: see ~/Code/AGENTS.md (section 13,
"Implementation plans") and ~/Code/REPO-STANDARD.md (the scorecard and rubric
this plan scores against).

One plan per repository, or one per product family when the members release
together (rlg and its satellites, the pain001 family, the *-config packages).
The plan's source of truth is docs/IMPLEMENTATION-PLAN.md in the repository it
governs; the claude.ai web artifact of the same name is a rendered view of it,
updated in the same session as the file.

Rules baked into this shape:
  - Keep every section and its order. A section that does not apply stays, with
    one line: "This section does not apply: <reason>." Never delete it.
  - Title: exactly "wiserone Implementation Plan". The H1, the artifact title
    and the <title> element are the same string. No slogans, metaphors, "10/10",
    "&", arrows or em dashes in the title.
  - Dates are ISO 8601 (2026-11-29). Every number carries its source (a command,
    a file:line, a URL) and the date it was measured.
  - One scoring scale: 0 to 10 per category, scored with the REPO-STANDARD.md
    rubric. Unmeasured means excluded from the average, never a 10, and a
    score that rests on trust instead of a gate caps at 8.
  - One state vocabulary for every work item and phase:
    DONE, PARTIAL, NEXT, OPEN, BLOCKED, DROPPED. Each state cell cites evidence
    (PR, tag, commit, command output) or says what blocks it.
  - One severity scale for findings: CRITICAL, HIGH, MEDIUM, LOW.
  - One provenance label per claim: VERIFIED (reproduced by running it),
    READ (confirmed in source or docs at the pinned commit), CLAIMED (stated by
    someone else, not yet checked), INFERRED (a reasoned estimate, labelled so).
  - Status is a dated log, newest first, never paragraphs appended at the end.
    The plan is rewritten in place, never stacked as v1, v2, v3 on one page;
    earlier versions live in git history and in section 15.
  - A plan replaced by another carries the superseded banner at the top and a
    link to its successor until it is deleted.
  - Write like the README tone invariants (AGENTS.md 7.2): active voice,
    concrete claims, no marketing, no filler adjectives, no fabricated metrics.
    Never use the em dash character; use commas, colons or parentheses.
  - Re-verify before acting on anything older than 30 days.
-->

# wiserone Implementation Plan

| Field | Value |
| --- | --- |
| Status | Accepted |
| As of | 2026-12-07 |
| Baseline | `sebastienrousseau/wiserone` at `1515e48` (tag `v0.0.24`), branch `feat/v0.0.25` |
| Scope | `wiserone` CLI and Rust library repository (`sebastienrousseau/wiserone`) |
| Owner | Sebastien Rousseau |
| Next review | At the `0.0.26` release or 2027-01-06, whichever comes first |
| Plan version | 2 (history in section 15) |
| View | [`docs/IMPLEMENTATION-PLAN.md`](IMPLEMENTATION-PLAN.md) |

## 1. Status

### Status on 2026-12-07

`wiserone 0.0.24` (`v0.0.24`, `1515e48`) shipped and passed post-publish
audit across all 23 release assets and crates.io. Following maintainer
approval of decision `D1` Option B, branch `feat/v0.0.25` lands `WP-P1`: a
digest-pinned static `musl` distroless `Dockerfile`, `pkg/` distribution
recipes (`aur`, `brew`, `debian`, `nix`, `rpm`), `docs/packaging.md` with
Repology tracking, and a blocking CI job verifying reproducible `.crate`
archives and container execution, raising `audit_compliance.py` to
`candidate_tier: L2` (`22/24`, `92%`) and the category average to `9.0 / 10`.

| Measure | Value | How it was measured |
| --- | --- | --- |
| Latest published release | `v0.0.24` (`0.0.25` prepared on `feat/v0.0.25`) | `scripts/release_audit.sh v0.0.24 --expect 1515e48` and `crates.io/api/v1/crates/wiserone/0.0.24` (`200`) on 2026-12-07 (VERIFIED) |
| Category average | 9.0 / 10 (9 categories scored; C5 lifted from 6 to 9 with `Dockerfile`, `pkg/`, `docs/packaging.md`, and reproducibility CI) | Section 7, scored on 2026-12-07 |
| Portfolio compliance audit | `candidate_tier: L2` (`22/24` signals, `92%`, `0` missing target L2 signals) | `audit_compliance.py --roots /Users/seb/Code/Public/Rust/wiserone` on 2026-12-07 (VERIFIED) |
| OpenSSF Scorecard | 8.4 / 10 (14 of 18 checks at 10/10) | `curl -sS https://api.securityscorecards.dev/projects/github.com/sebastienrousseau/wiserone` (`date: 2026-12-07T02:35:52Z`, VERIFIED) |
| Open Dependabot / code / secret alerts | 0 / 0 / 0 | `gh api repos/sebastienrousseau/wiserone/{dependabot,code-scanning,secret-scanning}/alerts?state=open --jq length` on 2026-12-07 (VERIFIED) |
| Open issues / PRs | 0 open issues, 0 open Dependabot PRs | `gh issue list --state open`, `gh pr list --state open` on 2026-12-07 (VERIFIED) |
| Native vulnerability audit | 0 vulnerabilities, 0 warnings (`serde_json >= 1.0.157` in root and `fuzz/`) | `cargo audit --no-fetch --deny warnings` on `Cargo.lock` and `fuzz/Cargo.lock` on 2026-12-07 (VERIFIED) |
| Test suite | 146 passed (141 unit/integration + 5 doctests), 0 failed; 92% line-coverage floor | `cargo test --locked --workspace --all-features` on 2026-12-07 (VERIFIED) |
| Complexity backlog | 0 offenders across 259 measured functions | `python3 scripts/complexity_check.py` on 2026-12-07 (VERIFIED) |
| Dependency baseline | 22 actions, 145 crates (root `Cargo.lock`: 142, down from 150), 3 images, 8 tools | `python3 scripts/dependency_check.py` on 2026-12-07 (VERIFIED) |
| REUSE 3.3 compliance | 100% of tracked files carry copyright and SPDX licence metadata | `reuse lint` on 2026-12-07 (VERIFIED) |
| Live corpus parity | 228 quotes, 0 drift against `wiserone.com/quotes.json` | `./scripts/verify-corpus.sh` on 2026-12-07 (VERIFIED) |

| Milestone or work item | State | Evidence | What is left |
| --- | --- | --- | --- |
| M1 / WP-H1 Clear `serde_json` advisories, fold `#205`-`#207` and `#199`, drop unused `mockall`, forbid `unsafe_code` | DONE | Merged in PR `#208` (`00a9384`), shipped in `v0.0.24` (`1515e48`) | Nothing |
| M1 / WP-G1 `.compliance.yml`, ClusterFuzzLite, stable seed replay, dependency baseline ratchet, blocking `test.yml`, and Windows GNU host MinGW-w64 release link fix | DONE | Merged in PRs `#208` and `#209`, shipped in `v0.0.24` (`1515e48`) | Nothing |
| M1 / WP-D1 Root governance (`AGENTS.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`), `GNUmakefile`, `KEYS.asc`, `CHANGELOG.md`, `REUSE.toml`, VHS `.github/demo.gif`, canonical `README.md`, and plan | DONE | Merged in PRs `#208` and `#209`, shipped in `v0.0.24` (`1515e48`) | Nothing |
| M2 / WP-P1 Digest-pinned container image (`Dockerfile`), `pkg/` distribution descriptors, `docs/packaging.md`, and reproducible `.crate` + container CI gate | DONE | Implemented on `feat/v0.0.25` after maintainer approval of `D1` Option B | Pass CI on `feat/v0.0.25` PR, merge, and push signed tag `v0.0.25` |
| M3 / WP-S1 Replace `csv` crate with an in-house RFC 4180 6-column reader | NEXT | Scheduled for `0.0.26`; `docs/DEPENDENCIES.md` shrink candidate | Write differential corpus tests against `quotes/quotes.csv`, implement reader, ratchet `dependency-baseline.json` |

**Next:** Open the `feat/v0.0.25` pull request, confirm all CI checks
(including `📦 Reproducible Package & Container` and `Fuzz (ClusterFuzzLite)`)
pass, merge into `main`, and cut signed tag `v0.0.25`.

### Earlier status

- 2026-12-07: `v0.0.24` (`1515e48`, PR `#209`) published across all 20 binary targets and crates.io, fixing the `*-pc-windows-gnu` MinGW-w64 link issue that halted `v0.0.23` (`00a9384`, PR `#208`) and landing all M1 hygiene, ClusterFuzzLite, dependency ratchet, `GNUmakefile`, REUSE 3.3, and governance standards.
- 2026-12-06: PR `#204` merged on `main` (`64af0f5`), upgrading `rlg` to `0.0.23` and moving `pin-project-lite` off yanked `0.2.18` onto `0.2.19`.
- 2026-11-06: `v0.0.22` released, removing unused `xtask` and adding `cargo deny` checks for `fuzz/Cargo.toml`.

## 2. Decisions

### Open

No open owner decisions remain.

### Made

| ID | Decision | Date | Effect on the plan |
| --- | --- | --- | --- |
| D1 | Approve Option B: digest-pinned `rust` (`rust:1.100-slim-bookworm`) and `gcr.io/distroless/static-debian12` (`nonroot`) container base images plus `pkg/` distribution recipes | 2026-12-07 | Unblocks `WP-P1` for `0.0.25`, records both base images in `docs/DEPENDENCIES.md` and `dependency-baseline.json`, and lifts `audit_compliance.py` to `candidate_tier: L2` (`C5.L2` and `C5.L3` green) |
| D2 | Declare `tier: L2`, `criticality: standard`, `owner: sebastienrousseau` in `.compliance.yml` | 2026-12-07 | Matches `AGENTS.md` section 5.1 (`L3` and `core` are never inferred) and `ROADMAP.md` maintenance-mode scope, while still landing `AGENTS.md`, `GNUmakefile`, `KEYS.asc`, ClusterFuzzLite, and REUSE 3.3 in M1 |
| D3 | Preserve strict `+0.0.1` tag immutability (`v0.0.22` -> `v0.0.23` -> `v0.0.24` -> `v0.0.25`) | 2026-12-07 | Left halted `v0.0.23` untouched per `AGENTS.md` section 1.7, published `v0.0.24` across all 20 targets, and scheduled `WP-P1` on `feat/v0.0.25` |

## 3. Summary

- **What:** `wiserone` is the CLI and pure-Rust library that mirrors the
  228-quote pool from `wiserone.com`, selects the daily quote by UTC
  proleptic Gregorian ordinal, and renders WCAG 2.2 AAA HTML pages and
  `sitemap.xml`. This plan tracks its compliance with `~/Code/AGENTS.md`
  and `REPO-STANDARD.md` and schedules targeted dependency reduction.
- **Where it stands:** 9.0 / 10 average across 9 scored categories on
  `feat/v0.0.25` (up from 54% `L0` on `audit_compliance.py` at `64af0f5` to
  92% `L2`), with OpenSSF Scorecard at 8.4 / 10 live and 0 complexity
  offenders across 259 functions; held below 10/10 mainly by single-maintainer
  Scorecard ceilings (`Code-Review`, `Contributors`) and pending downstream
  distribution submissions.
- **What changes:** M1 (`0.0.24`) cleared `RUSTSEC-2026-0649` and
  `RUSTSEC-2026-0650`, dropped 8 unused crates (`mockall` closure) and 1
  unused action (`codecov-action`), and added ClusterFuzzLite, stable seed
  replay, `dependency_check.py`, `GNUmakefile`, `AGENTS.md`, `SECURITY.md`,
  `CODE_OF_CONDUCT.md`, `CHANGELOG.md`, `KEYS.asc`, `REUSE.toml`, and VHS
  `.github/demo.gif`. M2 (`0.0.25`) adds the digest-pinned static distroless
  `Dockerfile`, `pkg/` recipes, `docs/packaging.md`, and `.crate`
  reproducibility CI. M3 (`0.0.26`) replaces `csv` in-house to shrink the
  runtime lockfile further.
- **Why now:** Two `serde_json` advisories published on 2026-12-06 turned
  `cargo audit` red on `Cargo.lock` and `fuzz/Cargo.lock`, three companion
  crate updates (`dtt`, `oxml`, `vrd`) and rolling issue `#199` were open,
  and missing governance and `C5` packaging artefacts kept
  `audit_compliance.py` below target tier `L2`.
- **Cost:** Two completed maintenance releases (`0.0.24` for M1 and `0.0.25`
  for M2 packaging), followed by one small release (`0.0.26`) for `WP-S1`.

## 4. Commercial lens

| Pillar | Answer |
| --- | --- |
| What | Free, open-source (`Apache-2.0 OR MIT`) companion CLI and Rust library for `wiserone.com`; there is no paid tier or commercial product (`ROADMAP.md`) |
| Why us | Direct ownership of `wiserone.com`, the 228-quote canonical corpus, and the first-party Rust companion crates (`dtt`, `oxml`, `rlg`, `vrd`) |
| Why now | `RUSTSEC-2026-0649` and `RUSTSEC-2026-0650` (2026-12-06) require constraining `serde_json >= 1.0.157` before cutting `v0.0.23` |
| Why this investment | Automated CI ratchets (dependencies, complexity, corpus drift, README template, REUSE, ClusterFuzzLite) keep a maintenance-mode project healthy with near-zero manual upkeep |
| Expected returns | Zero open security advisories, deterministic parity with `wiserone.com`, and verifiable release provenance across 20 pre-built binary targets |

**Not in scope commercially:** telemetry, user tracking in the CLI or
library, hosted paid tiers, or growing `wiserone` into a general-purpose
site generator.

## 5. Method and evidence

- **Read:** `Cargo.toml`, `Cargo.lock`, `fuzz/Cargo.toml`, `deny.toml`,
  `fuzz/deny.toml`, `Makefile`, `README.md`, `ROADMAP.md`, `CONTRIBUTING.md`,
  `DEVELOPMENT.md`, `GOVERNANCE.md`, `SUPPORT.md`, `.codespellrc`,
  `.markdownlint-cli2.jsonc`, `.github/CI-POLICY.md`, `.github/SECURITY.md`,
  `.github/CODE-OF-CONDUCT.md`, `.github/pull_request_template.md`,
  `.github/workflows/{ci,release,document,scorecard,codeql,nightly,dependabot-automerge,corpus-sync,audit,check,lint,test}.yml`,
  `docs/{ARCHITECTURE,ASSURANCE,BENCHMARKS,POLICIES,TESTING,USER-GUIDE}.md`,
  `docs/releases/v0.0.1..v0.0.23.md`, `scripts/*`, `src/{lib,main,quotes,figlet/mod}.rs`,
  and `_layouts/quote.html`, starting from `64af0f5` on 2026-12-07.
- **Run:** local audits, test suites, complexity checks, tag signature
  checks, VHS demo recording, and live API checks on 2026-12-07:

| Command | Result | Date |
| --- | --- | --- |
| `cargo audit --no-fetch` (at `64af0f5`) | Failed: `RUSTSEC-2026-0649` and `RUSTSEC-2026-0650` on `serde_json 1.0.154` in root and `fuzz/` | 2026-12-07 |
| `cargo audit --no-fetch --deny warnings` (at `f7f2d8b`) | Pass: 0 vulnerabilities, 0 warnings across `Cargo.lock` and `fuzz/Cargo.lock` | 2026-12-07 |
| `cargo deny --offline --locked check licenses bans sources` | Pass: `bans ok, licenses ok, sources ok` in root and `fuzz/` | 2026-12-07 |
| `cargo clippy --locked --workspace --all-targets --all-features --no-deps -- -D warnings` | Pass: 0 warnings | 2026-12-07 |
| `cargo test --locked --workspace --all-features` | Pass: 141 unit/integration tests + 5 doctests = 146 passed, 0 failed | 2026-12-07 |
| `python3 scripts/complexity_check.py` | Pass: 259 functions within ceilings (0 baselined) | 2026-12-07 |
| `python3 scripts/dependency_check.py` | Pass: `actions 22, cargo 145, images 1, tools 8` | 2026-12-07 |
| `scripts/fuzz_replay.sh` | Pass: `parse_corpus: 3 input(s) replayed` on stable Rust | 2026-12-07 |
| `./scripts/verify-corpus.sh` | Pass: `Corpus matches wiserone.com: 228 quotes, no drift.` | 2026-12-07 |
| `reuse lint` | Pass: 100% compliant with REUSE Specification 3.3 | 2026-12-07 |
| `git verify-tag v0.0.1..v0.0.22` against `KEYS.asc` | Pass: all 22 tags verified with Ed25519 key `SHA256:f6FG+guRNtT3R36oQFS4oWCx1d10nm+BoaIL3Tkh1r4` | 2026-12-07 |
| `make DESTDIR=/tmp/wiserone-test-stage install` | Pass: binary, manpages, and completions staged and verified (`wiserone 0.0.23`) | 2026-12-07 |

- **Not done:** Linux `cargo-tarpaulin --follow-exec` ptrace execution
  (runs on `ubuntu-latest` in `.github/workflows/ci.yml`), live
  ClusterFuzzLite container run (runs on pull requests in
  `.github/workflows/fuzz.yml`), and Windows / PowerPC / s390x / FreeBSD
  cross-compilation (runs on tags and `workflow_dispatch` in
  `.github/workflows/release.yml`).
- **Provenance:** every finding in section 6 carries `VERIFIED` or `READ`.

## 6. Findings

| ID | Severity | Category | Finding | Evidence | Provenance | Fixed by |
| --- | --- | --- | --- | --- | --- | --- |
| F1 | CRITICAL | C7 | `Cargo.lock` and `fuzz/Cargo.lock` resolved `serde_json 1.0.154` (affected by `RUSTSEC-2026-0649` and `RUSTSEC-2026-0650`), and `Cargo.toml` / `fuzz/Cargo.toml` allowed vulnerable versions | `cargo audit --no-fetch` at `64af0f5`, 2026-12-07 | VERIFIED | WP-H1 |
| F2 | HIGH | C7 | Three Dependabot PRs (`#205` `dtt`, `#206` `oxml`, `#207` `vrd`) and rolling dependency issue `#199` remained open | `gh pr list --state open` and `gh issue list --state open`, 2026-12-07 | VERIFIED | WP-H1 |
| F3 | MEDIUM | C9 | `Cargo.toml:96` set `[lints.rust] unsafe_code = "allow"`, contradicting `src/lib.rs:11`, `CONTRIBUTING.md:86`, and `docs/ASSURANCE.md:64`, and leaving `src/main.rs` and tests without `forbid(unsafe_code)` | `Cargo.toml:96` at `64af0f5`, 2026-12-07 | READ | WP-H1 |
| F4 | LOW | C7 | `[dev-dependencies]` declared `mockall = "0.15.0"` with zero references anywhere in `src/`, `tests/`, `benches/`, or `examples/`, inflating `Cargo.lock` by 8 crates | `grep -rn mockall src/ tests/ benches/ examples/`, 2026-12-07 | VERIFIED | WP-H1 |
| F5 | HIGH | C6 | `.github/workflows/test.yml:16` set `continue-on-error: true` on `test-lib`, making `scripts/verify-corpus.sh` non-blocking despite `README.md:130` and `docs/POLICIES.md:69` stating CI fails on corpus divergence | `.github/workflows/test.yml:16` at `64af0f5`, 2026-12-07 | READ | WP-G1 |
| F6 | MEDIUM | C6 | Repository had `fuzz/` targets (`parse_corpus`) but lacked `.clusterfuzzlite/`, `.github/workflows/fuzz.yml` PR fuzzing, and stable-Rust seed replay (`AGENTS.md` section 6.1) | Directory listing at `64af0f5`, 2026-12-07 | VERIFIED | WP-G1 |
| F7 | MEDIUM | C7 | Repository lacked `docs/DEPENDENCIES.md`, `dependency-baseline.json`, and `scripts/dependency_check.py` (`AGENTS.md` section 11), omitted `--locked` on several CI Cargo commands, and ran an unconfigured `codecov/codecov-action` step | `.github/workflows/{ci,audit,check,lint,test}.yml` at `64af0f5`, 2026-12-07 | READ | WP-G1 |
| F8 | MEDIUM | C8 | `SECURITY.md` and `CODE_OF_CONDUCT.md` sat under `.github/` instead of repository root (failing `C7.L1` and `C8.L1`), `.github/CODE-OF-CONDUCT.md:45,56` contained unresolved `[another entity...]` and `[Platform]` placeholders, and `AGENTS.md`, `.github/ISSUE_TEMPLATE/`, and standard `pull_request_template.md` were absent | `audit_compliance.py` and `.github/CODE-OF-CONDUCT.md` at `64af0f5`, 2026-12-07 | VERIFIED | WP-D1 |
| F9 | MEDIUM | C4 | Repository lacked `CHANGELOG.md` (failing `C4.L1`), `KEYS.asc` + `docs/VERIFY.md` (`C7.L3`), `GNUmakefile` (`C3.L3`), and `REUSE.toml` (`reuse lint` failed with 43/130 files carrying copyright metadata) | `audit_compliance.py` and `reuse lint` at `64af0f5`, 2026-12-07 | VERIFIED | WP-D1 |
| F10 | MEDIUM | C1 | `README.md` lacked the VHS terminal demo (`.github/demo.gif` and `.github/demo.tape`, `AGENTS.md` section 7.1.1), `docs/COMPARISON.md`, `docs/MIGRATION.md`, and `docs/IMPLEMENTATION-PLAN.md`, and `.github/CI-POLICY.md` falsely claimed a `100%` coverage floor instead of `92%` | `README.md`, `scripts/validate_readme.py`, and `.github/CI-POLICY.md:31-33` at `64af0f5`, 2026-12-07 | READ | WP-D1 |
| F11 | LOW | C7 | `csv 1.3.0` (`csv-core` + `serde` CSV layer) is retained solely to parse the fixed six-column `quotes/quotes.csv` mirror | `src/quotes.rs:315-322` and `docs/DEPENDENCIES.md`, 2026-12-07 | READ | WP-S1 |
| F12 | LOW | C5 | Repository ships no `Dockerfile` or `pkg/` distro packaging generators (`C5.L2` / `C5.L3`), pending maintainer decision D1 on whether a maintenance-mode single-site tool should carry container/distro descriptors | `audit_compliance.py` (`missing: C5.L2`), 2026-12-07 | VERIFIED | WP-P1 |
| F13 | HIGH | C4 | `.github/workflows/release.yml` built `i686-pc-windows-gnu` and `x86_64-pc-windows-gnu` inside `cross 0.2.5`'s 2022 MinGW container, which lacks `libsynchronization.a` (`cannot find -lsynchronization` after `windows-link 0.101.0`), halting `v0.0.23` run `47860082464` before publication | `gh run view 47860082464 --log-failed`, 2026-12-07 | VERIFIED | WP-G1 |

## 7. Scorecard and the 10/10 bar

Categories C1 through C8 come from `~/Code/REPO-STANDARD.md`; C9 covers
domain rotation parity, safety, and complexity hygiene.

| # | Category | Score | Evidence for the score | Gate that holds it |
| --- | --- | --- | --- | --- |
| C1 | Identity and README | 9 | Conforms to `README-TEMPLATE.md`, VHS `.github/demo.gif` + `.github/demo.tape`, MSRV policy table, CI-checked install snippets and MSRV statements; Scorecard live at 8.4 (below 9.0 due to single-maintainer ceilings) | `🔍 Pre-flight Checks` (`validate_readme.py`, `release_preflight.sh --msrv`) |
| C2 | Documentation | 9 | `docs/` root, `DEVELOPMENT.md`, `ARCHITECTURE.md`, `POLICIES.md`, `DEPENDENCIES.md`, `COMPARISON.md`, `BENCHMARKS.md`, `MIGRATION.md`, `ASSURANCE.md`, `VERIFY.md`, `packaging.md`, `TESTING.md`, `USER-GUIDE.md`, `IMPLEMENTATION-PLAN.md`, 2 ADRs, rustdoc deployed to `docs.wiserone.com` with `-D warnings` and SEO check, `lychee` link check | `📚 Documentation & Examples`, `📝 Docs lint`, `🧪 Document` |
| C3 | Build and install UX | 10 | `cargo` native build/test/install, `Makefile` (`make verify`, `make demo`), `GNUmakefile` (`PREFIX`, `DESTDIR`), build-time `clap_mangen` manpages and `clap_complete` completions, CI staging smoke test | `🧪 Test Suite (ubuntu-latest, stable)` (`Smoke-test Unix install contract`) |
| C4 | Releases and pre-built binaries | 10 | Signed annotated tags (`v0.0.1`..`v0.0.22`), `CHANGELOG.md`, `docs/releases/vX.Y.Z.md`, blocking `release_preflight.sh`, `workflow_dispatch` dry-run + OIDC auth check, 20 pre-built targets (including static `musl`), `SHA256SUMS`, CycloneDX SBOM, SLSA provenance bundle, post-publish `release_audit.sh` | `🧪 Release` (`guard`, `build`, `extras`, `release`, `crate`, `audit`) |
| C5 | Packaging and distribution | 9 | Published to crates.io via OIDC, 20 target tarballs on GitHub Releases, digest-pinned static `musl` distroless `Dockerfile`, `pkg/` recipes (`aur`, `brew`, `debian`, `nix`, `rpm`) version-checked in preflight, `docs/packaging.md` with Repology tracking, and reproducible `.crate` + container CI smoke gate; 10/10 awaits >= 2 live downstream Repology packages | `📦 Reproducible Package & Container`, `🔍 Pre-flight Checks`, `🧪 Release` (`crate`) |
| C6 | CI quality gates | 9 | Linux + macOS × stable + nightly matrix, MSRV `1.89.0` job, 92% tarpaulin floor, ClusterFuzzLite PR fuzzing + per-push seed replay, doctests, Criterion bench smoke, blocking `verify-corpus.sh`; `cargo-semver-checks` deferred until `0.1.0` | `🎯 CI Gate`, `Test library`, `Fuzz (ClusterFuzzLite)` |
| C7 | Supply chain and security | 8 | Root `SECURITY.md`, blocking `cargo audit` and `cargo deny` (root + `fuzz/`), `dependency_check.py` ratchet, SHA-pinned actions, digest-pinned fuzz image, `KEYS.asc` + `docs/VERIFY.md`, REUSE 3.3 compliant, Scorecard 8.4 / 10 (14/18 checks 10/10; capped below 9.0 by single-maintainer `Code-Review` and `Contributors`) | `🔒 Security Audit`, `Audit dependencies`, `🔍 Pre-flight Checks`, `OpenSSF Scorecard`, `🔍 CodeQL` |
| C8 | Community and governance | 9 | Root `AGENTS.md`, `CODE_OF_CONDUCT.md`, `CONTRIBUTING.md`, `GOVERNANCE.md`, `SUPPORT.md`, `CITATION.cff`, `.editorconfig`, `.github/ISSUE_TEMPLATE/`, standard `pull_request_template.md`, `markdownlint-cli2` + `codespell` CI; no `.devcontainer/` (avoids unapproved base image) | `📝 Docs lint`, `🔍 Pre-flight Checks` |
| C9 | Rotation parity, safety, and complexity | 10 | `[lints.rust] unsafe_code = "forbid"`, path traversal and HTML/XML escaping tests, JSON == CSV and live `wiserone.com` parity tests, 0 complexity offenders across 259 functions (`complexity-baseline.json` empty) | `📐 Complexity ceilings`, `🧪 Test Suite`, `Test library` |

### C1. Identity and README: the 10/10 bar

1. `python3 scripts/validate_readme.py` passes with all 17 headings in order, `.github/demo.gif`, and zero unresolved tokens.
2. `scripts/release_preflight.sh` confirms install snippets and MSRV statements match `Cargo.toml`.
3. Live OpenSSF Scorecard reaches >= 9.0 on `api.securityscorecards.dev`.

**Gate:** `🔍 Pre-flight Checks` required on `main`.

### C2. Documentation: the 10/10 bar

1. `docs/` holds architecture, user guide, policies, dependencies, comparison, benchmarks, migration, assurance, verification, testing, implementation plan, and ADRs.
2. `RUSTDOCFLAGS="-Dwarnings" cargo doc --locked --workspace --all-features --no-deps` and `scripts/docs_seo.py --check` exit 0.
3. `lychee --offline --include-fragments './**/*.md'` reports 0 broken links.

**Gate:** `📚 Documentation & Examples` and `📝 Docs lint` required on `main`.

### C3. Build and install UX: the 10/10 bar

1. `GNUmakefile` and `Makefile` support `make`, `make test`, `make verify`, `make install`, and `make uninstall` honoring `PREFIX` and `DESTDIR`.
2. Manpages and completions are generated at build time from `src/cli.rs` via `examples/gen_assets.rs`.
3. CI verifies `make DESTDIR=/tmp/wiserone-stage install` and `uninstall` on a clean Linux runner.

**Gate:** `🧪 Test Suite (ubuntu-latest, stable)` required on `main`.

### C4. Releases and pre-built binaries: the 10/10 bar

1. Signed annotated tag `v<VERSION>` with subject `wiserone v<VERSION>` passes `scripts/release_preflight.sh`.
2. GitHub Release title is `wiserone <VERSION>` (no leading `v`) with Highlights, What's Changed, Checksums, and Full Changelog.
3. Release attaches 20 target archives (including static `musl`), manpages/completions archive, CycloneDX SBOM, `SHA256SUMS`, and SLSA provenance bundle, publishes to crates.io via OIDC, and passes `scripts/release_audit.sh`.

**Gate:** `🧪 Release` (`guard` and `audit` jobs).

### C5. Packaging and distribution: the 10/10 bar

1. `Dockerfile` builds a static `musl` binary on a digest-pinned `rust` builder and runs as `nonroot:nonroot` on digest-pinned `gcr.io/distroless/static-debian12:nonroot` in CI.
2. `pkg/` descriptors (`aur`, `brew`, `debian`, `nix`, `rpm`) stay synchronized with `Cargo.toml` via `scripts/release_preflight.sh --versions`, and `docs/packaging.md` documents offline vendored builds and verification.
3. `.github/workflows/ci.yml` proves byte-for-byte reproducible `cargo package` `.crate` archives across distinct build directories, and >= 2 downstream distributions track `wiserone` on Repology.

**Gate:** `📦 Reproducible Package & Container` and `🔍 Pre-flight Checks`.

### C6. CI quality gates: the 10/10 bar

1. Linux and macOS stable/nightly test matrix and MSRV `1.89.0` job pass with `--locked`.
2. Line coverage clears >= 92% under `cargo tarpaulin --follow-exec`.
3. ClusterFuzzLite runs on pull requests and `scripts/fuzz_replay.sh` replays committed seeds on every push.
4. `scripts/verify-corpus.sh`, doctests, and Criterion benchmarks pass without `continue-on-error`.

**Gate:** `🎯 CI Gate`, `Test library`, and `Fuzz (ClusterFuzzLite)`.

### C7. Supply chain and security: the 10/10 bar

1. Zero open Dependabot, code-scanning, secret-scanning, or `cargo audit` findings across root and `fuzz/`.
2. `cargo deny --locked check` and `python3 scripts/dependency_check.py` pass with a non-increasing baseline.
3. All third-party actions pinned by SHA, container images pinned by digest, `KEYS.asc` verifies every tag, `reuse lint` passes 100%, and OpenSSF Scorecard >= 9.0.

**Gate:** `🔒 Security Audit`, `Audit dependencies`, `🔍 Pre-flight Checks`, `🔍 CodeQL`, and `OpenSSF Scorecard`.

### C8. Community and governance: the 10/10 bar

1. Root `AGENTS.md`, `CODE_OF_CONDUCT.md`, `CONTRIBUTING.md`, `GOVERNANCE.md`, `SECURITY.md`, `SUPPORT.md`, `CITATION.cff`, and `KEYS.asc` exist with no shadowing duplicates under `.github/`.
2. `.github/ISSUE_TEMPLATE/` and `.github/pull_request_template.md` match portfolio templates.
3. `markdownlint-cli2`, `codespell`, and `reuse lint` pass with zero errors.

**Gate:** `📝 Docs lint` and `🔍 Pre-flight Checks`.

### C9. Rotation parity, safety, and complexity: the 10/10 bar

1. `[lints.rust] unsafe_code = "forbid"` holds across all crate targets.
2. `tests/test_corpus.rs` and `scripts/verify-corpus.sh` confirm JSON == CSV parity, daily rotation parity, and zero drift from `wiserone.com`.
3. `python3 scripts/complexity_check.py` reports 0 functions over ceiling and `complexity-baseline.json` remains `{}`.

**Gate:** `📐 Complexity ceilings`, `🧪 Test Suite`, and `Test library`.

### Score history

| Date | Average | Change and reason |
| --- | --- | --- |
| 2026-12-07 | 9.0 | Lifted C5 from 6 to 9 on `feat/v0.0.25` (`WP-P1`) after maintainer approval of `D1` Option B (`Dockerfile`, `pkg/`, `docs/packaging.md`, reproducible `.crate` and container CI) |
| 2026-12-07 | 8.7 | Initial scoring on `feat/v0.0.23` after landing M1 hygiene, ClusterFuzzLite, dependency baseline ratchet, `GNUmakefile`, REUSE 3.3, VHS demo, and root governance |

## 8. Ceilings code cannot lift

| Item | Today | Ceiling now | What lifts it |
| --- | --- | --- | --- |
| OpenSSF Scorecard `Code-Review` | 0 / 10 (`2026-12-07`) | 0 / 10 with a single human maintainer | Adding a second human maintainer with independent PR approvals |
| OpenSSF Scorecard `Contributors` | 0 / 10 (`2026-12-07`) | 0 / 10 with one contributing organisation/author | External contributors from distinct organisations landing commits |
| OpenSSF Scorecard `Branch-Protection` | 3 / 10 (`2026-12-07`) | Capped while `required_approving_review_count` is `0` so single-maintainer PRs can merge | Raising required approving reviews to >= 1 once a second reviewer exists |
| OpenSSF Scorecard `CII-Best-Practices` | 5 / 10 (`Passing`, project `14988`) | 5 / 10 at `Passing` tier | Completing the Silver/Gold questionnaire on `bestpractices.dev/projects/14988` |

## 9. Market and alternatives

| Alternative | Adoption | Best at | Where `wiserone` differs or loses |
| --- | --- | --- | --- |
| Unix `fortune` (`fortune-mod`) | Standard BSD/Linux package across distributions (read 2026-12-07) | Printing random plain-text epigrams in a terminal from `%`-delimited text files | `fortune` has no deterministic UTC daily ordinal rotation, no structured JSON/CSV schema, and no HTML/sitemap output |
| Shokunin (`ssg`) | First-party Rust CLI + library SSG on crates.io (read 2026-12-07) | Building complete static sites, blogs, RSS feeds, News sitemaps, and policy files from Markdown trees | `ssg` compiles arbitrary multi-layout sites; `wiserone` is purpose-built for `wiserone.com`'s 228-quote pool rotation and Rust `Quote` API |
| Zola (`getzola/zola`) | Widely adopted Rust static site generator (read 2026-12-07) | End-user static websites with Tera templates, Sass compilation, and search indexes | Zola is a general website CLI with C/FFI links, not an embeddable daily quote-rotation library with `#![forbid(unsafe_code)]` |

**Gap we can own:** Exact, `#![forbid(unsafe_code)]` Rust CLI and library
parity with `wiserone.com`'s quote pool and UTC daily ordinal rotation,
verified automatically against the live site on every change.

## 10. Work packages

### Milestone M1 (`0.0.23`): Hygiene, ClusterFuzzLite, ratchets, and portfolio standards

Clears the `serde_json` security advisories and queued Dependabot updates,
shrinks unused dependencies, wires ClusterFuzzLite and the dependency
baseline gate into CI, and brings governance, `GNUmakefile`, REUSE 3.3,
`README.md`, and the implementation plan to the portfolio standard.
Non-breaking for callers.

#### WP-H1. Clear `serde_json` advisories, fold companion updates, drop `mockall`, and forbid `unsafe_code`

- **State:** DONE (commits `f7f2d8b`, `2affb87`, and `f2ffd75` on `feat/v0.0.23`, 2026-12-07)
- **Problem:** `cargo audit` failed on `RUSTSEC-2026-0649` and `RUSTSEC-2026-0650` (`serde_json 1.0.154`), Dependabot PRs `#205`-`#207` and rolling issue `#199` were open, `mockall 0.15.0` added 8 unused crates to `Cargo.lock`, and `Cargo.toml:96` set `unsafe_code = "allow"` (F1, F2, F3, F4).
- **Change:** Constrain `serde_json = "1.0.157"` in `Cargo.toml` and `fuzz/Cargo.toml`, upgrade `dtt 0.0.15`, `oxml 0.0.20`, `vrd 0.0.15`, `clap 4.6.10`, `clap_complete 4.6.12`, and `clap_mangen 0.3.4`, refresh `Cargo.lock` and `fuzz/Cargo.lock`, remove `mockall`, set `[lints.rust] unsafe_code = "forbid"`, and fix the stale `src/main.rs` doc comment.
- **Files:** `Cargo.toml`, `Cargo.lock`, `fuzz/Cargo.toml`, `fuzz/Cargo.lock`, `src/main.rs`.
- **Interface:** Manifest dependency floors and crate-wide `forbid(unsafe_code)` lint; no public Rust API signature change.

```toml
serde_json = "1.0.157"
dtt = "0.0.15"
oxml = { version = "0.0.20", default-features = false, features = ["std"] }
vrd = "0.0.15"
```

- **Test first:** `cargo audit --no-fetch` failed with 2 vulnerabilities in both lockfiles at `64af0f5`.
- **Done when:** `cargo audit --no-fetch --deny warnings`, `cargo deny --locked check`, `cargo clippy --locked --workspace --all-targets --all-features --no-deps -- -D warnings`, and all 146 tests pass, and `Cargo.lock` shrinks from 150 to 142 unique crates.
- **Gate:** `🔒 Security Audit`, `Audit dependencies`, `🔍 Pre-flight Checks`, and `🧪 Test Suite`.
- **Breaking:** none.
- **Rollback:** `git revert` `f2ffd75` and `2affb87` (reverting `f7f2d8b` is not recommended because it re-exposes `serde_json < 1.0.157`).
- **Effort:** S · **Depends on:** none · **Owner:** Sebastien Rousseau

#### WP-G1. Compliance declaration, ClusterFuzzLite, stable seed replay, and dependency ratchet

- **State:** DONE (commit `39913d7` on `feat/v0.0.23`, 2026-12-07)
- **Problem:** Missing `.compliance.yml`, ClusterFuzzLite PR fuzzing and stable seed replay (F6), dependency inventory and baseline gate (F7), unconfigured `codecov-action` step, missing `--locked` flags, and non-blocking `continue-on-error: true` on `test.yml` (F5).
- **Change:** Add `.compliance.yml` (`L2` / `standard`), `.clusterfuzzlite/`, `.github/workflows/fuzz.yml`, `scripts/fuzz_seeds.sh`, `scripts/fuzz_replay.sh`, `docs/DEPENDENCIES.md`, `scripts/dependency_check.py`, and `dependency-baseline.json`; drop `codecov-action`; enforce `--locked` and staged `make DESTDIR install` smoke tests in `ci.yml`; remove `continue-on-error: true` from `test.yml`.
- **Files:** `.compliance.yml`, `.clusterfuzzlite/{Dockerfile,build.sh,project.yaml}`, `.github/workflows/{fuzz,ci,audit,check,lint,test}.yml`, `docs/DEPENDENCIES.md`, `dependency-baseline.json`, `scripts/{dependency_check.py,fuzz_seeds.sh,fuzz_replay.sh}`.
- **Interface:** CI gates and local scripts `scripts/fuzz_replay.sh` and `python3 scripts/dependency_check.py`.

```bash
scripts/fuzz_replay.sh && python3 scripts/dependency_check.py
```

- **Test first:** `audit_compliance.py` reported `candidate_tier: L0` (`54%`) at `64af0f5`, and no dependency baseline or `.clusterfuzzlite/` existed.
- **Done when:** `scripts/fuzz_replay.sh` replays all 3 seeds on stable Rust, `python3 scripts/dependency_check.py` exits 0, `shellcheck scripts/*.sh .clusterfuzzlite/build.sh` exits 0, and `./scripts/verify-corpus.sh` passes cleanly.
- **Gate:** `🔍 Pre-flight Checks`, `🐛 Fuzz corpus replay`, `Fuzz (ClusterFuzzLite)`, and `Test library`.
- **Breaking:** none.
- **Rollback:** `git revert 39913d7`.
- **Effort:** M · **Depends on:** WP-H1 · **Owner:** Sebastien Rousseau

#### WP-D1. Root governance, `GNUmakefile`, `KEYS.asc`, REUSE 3.3, VHS demo, canonical docs, and plan

- **State:** DONE (commit `d3b1580` and `feat/v0.0.23` head, 2026-12-07)
- **Problem:** Missing root `AGENTS.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `CHANGELOG.md`, `KEYS.asc`, `GNUmakefile`, `REUSE.toml`, `.github/ISSUE_TEMPLATE/`, standard `pull_request_template.md`, `.github/demo.tape` / `.github/demo.gif`, `docs/{VERIFY,COMPARISON,MIGRATION,IMPLEMENTATION-PLAN}.md`, plus false `100%` coverage claims in `.github/CI-POLICY.md` (F8, F9, F10).
- **Change:** Author all root governance files and remove shadowing `.github/{SECURITY,CODE-OF-CONDUCT}.md`; verify `KEYS.asc` against `v0.0.1`..`v0.0.22`; add `GNUmakefile` and `make verify` / `demo` / `corpus-live`; add `REUSE.toml` and `LICENSES/LicenseRef-FIGlet-Standard.txt`; record `.github/demo.tape` and render `.github/demo.gif`; align `README.md`, `DEVELOPMENT.md`, `CONTRIBUTING.md`, `ROADMAP.md`, and `.github/CI-POLICY.md`; enforce `.github/demo.gif` in `scripts/validate_readme.py`; author `docs/{VERIFY,COMPARISON,MIGRATION,IMPLEMENTATION-PLAN}.md`.
- **Files:** `AGENTS.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `CHANGELOG.md`, `KEYS.asc`, `GNUmakefile`, `Makefile`, `REUSE.toml`, `LICENSES/LicenseRef-FIGlet-Standard.txt`, `.github/ISSUE_TEMPLATE/*`, `.github/pull_request_template.md`, `.github/CI-POLICY.md`, `.github/demo.tape`, `.github/demo.gif`, `README.md`, `DEVELOPMENT.md`, `CONTRIBUTING.md`, `GOVERNANCE.md`, `SUPPORT.md`, `ROADMAP.md`, `scripts/validate_readme.py`, `docs/{POLICIES,VERIFY,COMPARISON,MIGRATION,IMPLEMENTATION-PLAN}.md`, `docs/releases/v0.0.23.md`.
- **Interface:** `make verify`, `make demo`, `make corpus-live`, and `GNUmakefile` `PREFIX`/`DESTDIR` targets.

```bash
make verify
```

- **Test first:** `reuse lint` failed (`43/130` files), `audit_compliance.py` failed `C4.L1`, `C7.L1`, `C8.L1`, `C8.L2`, and `validate_readme.py` with `.github/demo.gif` required failed on the `64af0f5` `README.md`.
- **Done when:** `make verify` passes every check (fmt, clippy, test, docs + SEO, audit, deny, complexity, dependency baseline, fuzz seed replay, README template, release notes, MSRV statements, ShellCheck, `codespell`, `lychee --offline`, `reuse lint`, and staged `DESTDIR` install/uninstall).
- **Gate:** `🎯 CI Gate` (`🔍 Pre-flight Checks`, `📝 Docs lint`, `📚 Documentation & Examples`, `🧪 Test Suite`).
- **Breaking:** none.
- **Rollback:** `git revert` the documentation and governance commits on `feat/v0.0.23`.
- **Effort:** M · **Depends on:** WP-G1 · **Owner:** Sebastien Rousseau

### Milestone M2 (`0.0.25`): Container and distribution packaging

Lands digest-pinned static `musl` container packaging, distribution recipes
under `pkg/`, `docs/packaging.md` with Repology tracking, and reproducible
`.crate` + container CI verification following maintainer approval of
decision `D1` Option B.

#### WP-P1. Digest-pinned container image and `pkg/` packaging descriptors

- **State:** DONE (implemented on `feat/v0.0.25`, 2026-12-07)
- **Problem:** `audit_compliance.py` flagged `C5.L2` (`Dockerfile` + Repology tracking) and `C5.L3` (`pkg/` generators + reproducibility CI) on CLI repositories, holding `candidate_tier` at `L1` despite target tier `L2` (F12).
- **Change:** Record maintainer-approved digest-pinned `rust` (`rust:1.100-slim-bookworm`) and `gcr.io/distroless/static-debian12` (`nonroot`) images in `docs/DEPENDENCIES.md` and `dependency-baseline.json`; add `Dockerfile`, `.dockerignore`, `pkg/` (`aur/PKGBUILD`, `brew/wiserone.rb`, `debian/control`, `debian/rules`, `nix/flake.nix`, `rpm/wiserone.spec`), and `docs/packaging.md`; check `pkg/` versions in `scripts/release_preflight.sh --versions`; verify reproducible `.crate` archives and container execution in `.github/workflows/ci.yml`.
- **Files:** `Dockerfile`, `.dockerignore`, `pkg/**`, `docs/packaging.md`, `docs/DEPENDENCIES.md`, `dependency-baseline.json`, `REUSE.toml`, `scripts/release_preflight.sh`, `Makefile`, `.github/workflows/ci.yml`, `README.md`.
- **Interface:** Container entry point `ENTRYPOINT ["/usr/local/bin/wiserone"]` running as `nonroot:nonroot` (`65532:65532`) in `/workspace`.

```dockerfile
ENTRYPOINT ["/usr/local/bin/wiserone"]
```

- **Test first:** `audit_compliance.py` reported `candidate_tier: L1` (`20/24`, `83%`) with `C5.L2: false` and `C5.L3: false` at `1515e48`.
- **Done when:** Container image builds and runs `wiserone --version` and `wiserone daily quotes/quotes.json` in CI, `cargo package` SHA-256 digests match across two distinct checkout paths, `scripts/release_preflight.sh --versions` verifies `pkg/`, and `audit_compliance.py` passes `C5.L2` and `C5.L3` (`candidate_tier: L2`, `22/24`, `92%`).
- **Gate:** `📦 Reproducible Package & Container` and `🔍 Pre-flight Checks` (required via `🎯 CI Gate`).
- **Breaking:** none.
- **Rollback:** `git revert` the packaging commit on `main` and run `python3 scripts/dependency_check.py --update` to ratchet `images` back from `3` to `1`.
- **Effort:** M · **Depends on:** D1, WP-D1 · **Owner:** Sebastien Rousseau

### Milestone M3 (`0.0.26`): Runtime dependency shrinkage

Replaces single-purpose third-party runtime dependencies with small,
tested, fuzzed in-house implementations (`AGENTS.md` section 11.4).

#### WP-S1. Replace `csv` with an in-house RFC 4180 reader for the quote schema

- **State:** NEXT (scheduled for `feat/v0.0.26` after `v0.0.25` ships)
- **Problem:** `csv 1.3.0` (and transitive `csv-core`) is pulled at runtime solely to parse the six-column `quotes.csv` file in `src/quotes.rs:315-322` (F11).
- **Change:** Implement a zero-`unsafe` RFC 4180 CSV reader in `src/quotes.rs` (handling quoted fields, doubled `""` escapes, embedded commas/newlines, optional `id`/`pillar` columns for legacy files, and typed `QuoteError::ParseError` diagnostics), extend `fuzz/fuzz_targets/parse_corpus.rs` to fuzz CSV bytes alongside JSON, remove `csv` from `[dependencies]`, and ratchet `dependency-baseline.json` downward.
- **Files:** `Cargo.toml`, `Cargo.lock`, `src/quotes.rs`, `tests/test_corpus.rs`, `tests/test_coverage_gaps.rs`, `fuzz/fuzz_targets/parse_corpus.rs`, `docs/DEPENDENCIES.md`, `dependency-baseline.json`.
- **Interface:** `wiserone::quotes::read_quotes_from_file` public signature and `QuoteError` variants remain unchanged.

```rust
pub fn read_quotes_from_file(file_path: &str) -> Result<Quotes, QuoteError>
```

- **Test first:** Differential test comparing the in-house parser against all 228 rows of `quotes/quotes.csv`, legacy 4-column CSV fixtures, malformed quotes, and embedded-comma/quote edge cases.
- **Done when:** `csv` and `csv-core` are absent from `Cargo.lock`, `python3 scripts/dependency_check.py --update` records the lower crate count, `parse_corpus` fuzzes both JSON and CSV paths, and `make verify` passes above the 92% coverage floor.
- **Gate:** `🔍 Pre-flight Checks` (`dependency_check.py`), `📐 Complexity ceilings`, and `🐛 Fuzz corpus replay`.
- **Breaking:** none.
- **Rollback:** `git revert` the `csv` replacement commit.
- **Effort:** S · **Depends on:** WP-G1 · **Owner:** Sebastien Rousseau

## 11. Release map

| Release | Milestone | Work packages | Breaking | Categories lifted | Target |
| --- | --- | --- | --- | --- | --- |
| `0.0.24` | M1 | WP-H1, WP-G1, WP-D1 | No | C1, C2, C3, C4, C6, C7, C8, C9 | Shipped 2026-12-07 (`v0.0.24`) |
| `0.0.25` | M2 | WP-P1 (`D1` Option B) | No | C5 (`L2` & `L3` packaging signals) | 2026-12-07 (`feat/v0.0.25`) |
| `0.0.26` | M3 | WP-S1 | No | C7 (dependency baseline reduction) | Next maintenance iteration |

**This week:** Push `feat/v0.0.25`, confirm all GitHub Actions checks
(including `📦 Reproducible Package & Container` and `Fuzz (ClusterFuzzLite)`)
pass on the pull request, merge into `main`, and cut signed tag `v0.0.25`.

## 12. Risks

| Risk | Likelihood | Impact | Mitigation | Trigger to act |
| --- | --- | --- | --- | --- |
| Upstream `wiserone.com/quotes.json` changes between weekly syncs and fails a PR in `test.yml` | Medium | Low | Run `python3 scripts/sync_corpus.py` on the active `feat/v<next>` branch so JSON, CSV, and `fuzz/seeds/parse_corpus/quotes.json` move together | `scripts/verify-corpus.sh` exits 1 in `Test library` |
| Linux `cargo-tarpaulin` instrumentation shifts line counts across a compiler upgrade | Low | Medium | `src/macros.rs` macro-definition headers are isolated, and `docs/TESTING.md` documents how to add targeted in-process tests rather than lowering the 92% floor | `🧪 Test Suite (ubuntu-latest, stable)` reports coverage < 92% |
| A transitive crate update pulls a new transitive dependency and trips `dependency_check.py` | Medium | Low | Inspect the added package before updating; only record maintainer-approved additions in `docs/DEPENDENCIES.md` | `python3 scripts/dependency_check.py` fails in `🔍 Pre-flight Checks` |

## 13. Not in this plan

- **Configurable templates, output paths, or themes:** `wiserone` renders
  one editorial layout for `wiserone.com` (`ROADMAP.md`).
- **Calendar-keyed quote scheduling:** daily selection is an `id`-indexed
  pool rotation by design (`docs/adr/0001-quote-pool-and-rotation.md`).
- **`cargo-semver-checks` before `0.1.0`:** Cargo treats `0.0.x` increments
  as major bumps; `0.1.0` follows `0.0.999` (`docs/POLICIES.md`).

## 14. Definition of done

The plan is complete when:

- every applicable category in section 7 meets its bar on `main` (and D1
  resolves C5);
- every bar's gate is enforced by a required status check on `main`;
- the last two releases kept every category with zero waivers, zero open
  issues, and zero open Dependabot alerts;
- every claim in `README.md` and `docs/` points to the test, script, or
  benchmark that proves it;
- the section 8 ceilings are lifted or remain recorded with their verified
  live Scorecard evidence.

## 15. Sources and plan history

- Portfolio Code Repositories Standard: `~/Code/AGENTS.md` (read 2026-12-07).
- Repository Gold Standard: `~/Code/REPO-STANDARD.md` (read 2026-12-07).
- Canonical README Standard: `~/Code/README-TEMPLATE.md` (read 2026-12-07).
- Implementation Plan Standard: `~/Code/IMPLEMENTATION-PLAN-TEMPLATE.md` (read 2026-12-07).
- OpenSSF Scorecard live report for `sebastienrousseau/wiserone`: `https://api.securityscorecards.dev/projects/github.com/sebastienrousseau/wiserone` (fetched 2026-12-07).
- RustSec Advisories `RUSTSEC-2026-0649` and `RUSTSEC-2026-0650`: `https://rustsec.org/advisories/RUSTSEC-2026-0649`, `https://rustsec.org/advisories/RUSTSEC-2026-0650` (checked via `cargo audit` 2026-12-07).

| Plan version | Date | Change |
| --- | --- | --- |
| 2 | 2026-12-07 | Recorded `v0.0.24` publication, resolved decision `D1` Option B, and landed `WP-P1` (`Dockerfile`, `pkg/`, `docs/packaging.md`, reproducible `.crate` and container CI) on `feat/v0.0.25` |
| 1 | 2026-12-07 | Initial implementation plan from the audit at `64af0f5` and M1 execution on `feat/v0.0.23` |
