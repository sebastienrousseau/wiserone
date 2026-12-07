<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Changelog

All notable changes to `wiserone` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to the portfolio Semantic Versioning policy
(`0.0.1` increments; see [`docs/POLICIES.md`](docs/POLICIES.md)). Per-release
Highlights live in [`docs/releases/`](docs/releases/).

## [0.0.25] - 2026-12-07

### Added

- Digest-pinned multi-stage static `musl` container build (`Dockerfile` and
  `.dockerignore`) targeting `gcr.io/distroless/static-debian12:nonroot`,
  approved under implementation-plan decision `D1` Option B and recorded in
  `docs/DEPENDENCIES.md` and `dependency-baseline.json`.
- Distribution packaging recipes under `pkg/` (`aur/PKGBUILD`,
  `brew/wiserone.rb`, `debian/control`, `debian/rules`, `nix/flake.nix`, and
  `rpm/wiserone.spec`) plus the distribution maintainer guide in
  `docs/packaging.md` with Repology tracking.
- Reproducible `.crate` source archive check and production distroless
  container build/smoke-execution gate (`📦 Reproducible Package & Container`)
  in `.github/workflows/ci.yml`, plus `pkg/` version synchronization checks
  in `scripts/release_preflight.sh --versions` and `make verify`.

## [0.0.24] - 2026-12-07

### Fixed

- Built `i686-pc-windows-gnu` and `x86_64-pc-windows-gnu` in
  `.github/workflows/release.yml` with Ubuntu 24.04's host
  `gcc-mingw-w64-*-posix` toolchain instead of `cross 0.2.5`'s 2022
  container (which lacked `libsynchronization.a`, blocking `v0.0.23`
  publication).

### Notes

- Ships every addition, security constraint, dependency reduction, and
  governance update listed under `0.0.23` below.

## [0.0.23] - 2026-12-07

### Notes

- Tag `v0.0.23` (`00a9384`) built 18 of 20 targets in `release.yml` and
  halted before publishing because `cross 0.2.5`'s MinGW container lacked
  `libsynchronization.a`; superseded by `0.0.24`.

### Added

- `.compliance.yml` declaring target tier `L2` and criticality `standard`.
- `.clusterfuzzlite/` and `.github/workflows/fuzz.yml` for continuous
  pull-request coverage-guided fuzzing, plus `scripts/fuzz_seeds.sh` and
  `scripts/fuzz_replay.sh` for deterministic seed replay on stable Rust.
- `docs/DEPENDENCIES.md`, `scripts/dependency_check.py`, and
  `dependency-baseline.json` holding crates, GitHub Actions, container
  images, and tools to a non-increasing baseline.
- `GNUmakefile` implementing the Unix `PREFIX`/`DESTDIR` install contract
  with a CI staging smoke test, and `make verify`, `make demo`, and
  `make corpus-live` targets.
- Root `AGENTS.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `CHANGELOG.md`,
  `KEYS.asc`, `REUSE.toml`, `.github/ISSUE_TEMPLATE/`, standard
  `.github/pull_request_template.md`, `.github/demo.tape`,
  `.github/demo.gif`, `docs/VERIFY.md`, `docs/COMPARISON.md`,
  `docs/MIGRATION.md`, and `docs/IMPLEMENTATION-PLAN.md`.

### Changed

- Constrained `serde_json >= 1.0.157` in `Cargo.toml` and `fuzz/Cargo.toml`
  (clearing `RUSTSEC-2026-0649` and `RUSTSEC-2026-0650`) and upgraded
  `dtt 0.0.15`, `oxml 0.0.20`, `vrd 0.0.15`, `rlg 0.0.23`, `clap 4.6.10`,
  `clap_complete 4.6.12`, and `clap_mangen 0.3.4`.
- Set `[lints.rust] unsafe_code = "forbid"` in `Cargo.toml` across all
  crate targets, enforced `--locked` across CI Cargo invocations, and made
  `test.yml` (`scripts/verify-corpus.sh`) blocking.

### Removed

- Unused `mockall 0.15.0` dev-dependency (dropping eight third-party crates
  from `Cargo.lock`) and unconfigured `codecov/codecov-action` step from
  `.github/workflows/ci.yml`.
- Shadowing duplicate `.github/SECURITY.md` and `.github/CODE-OF-CONDUCT.md`.

## [0.0.22] - 2026-11-06

### Changed

- Upgraded `rlg` to `0.0.17` (`euxis-commons 0.0.7` on `toml 1.0`), removing
  duplicate `toml` crates and unused licence allowances in `deny.toml`.
- Added `cargo deny` enforcement for `fuzz/Cargo.toml` (`scripts/check_fuzz_deny.sh`)
  and pinned Windows GNU cross-compilation runners in `release.yml`.

### Removed

- Unused `xtask` crate and its transitive `atty` advisories.

## [0.0.21] - 2026-11-05

### Changed

- Standardized release-note checksum blocks with the `SHA-256 of every asset`
  lead-in and fenced `text` block, verified by `scripts/release_audit.sh`.
- Documented why `v0.0.13` was never published on its release page.

## [0.0.20] - 2026-11-05

### Fixed

- Case-insensitive lookup for the nightly rolling dependency issue so
  duplicate issues are no longer opened.
- Blocking zero-open-issues and zero-open-alerts check in
  `scripts/release_preflight.sh`.

## [0.0.19] - 2026-11-02

### Added

- `scripts/docs_seo.py` adding canonical URLs, `robots.txt`, and `sitemap.xml`
  to rustdoc output on `docs.wiserone.com`.

### Fixed

- Zero-padded `YYYY_MM_DD` filename stem on days 1 to 9 of the month when
  mirroring `index.html`.

## [0.0.18] - 2026-10-31

### Changed

- Replaced manual `format!` XML concatenation in `src/sitemap.rs` with
  `oxml 0.0.13` `Document` construction and XML 1.0 escaping.

## [0.0.17] - 2026-10-30

### Changed

- Migrated GitHub Pages rustdoc deployment in `.github/workflows/document.yml`
  to official GitHub Actions (`configure-pages`, `upload-pages-artifact`,
  `deploy-pages`), removing legacy `gh-pages` branch pushes.

## [0.0.16] - 2026-10-30

### Added

- Expanded the mirrored quote pool from 136 to 228 quotes across 15 new
  thematic pillars in `quotes/quotes.json` and `quotes/quotes.csv`.

## [0.0.15] - 2026-10-30

### Fixed

- Regenerated `fuzz/Cargo.lock` against the in-crate FIGlet renderer,
  purging stale `figlet-rs` and `zip 0.6.6` entries.

## [0.0.14] - 2026-10-30

### Changed

- **Breaking:** Raised MSRV from `1.88.0` to `1.89.0`, enforced in CI and
  checked across documentation by `scripts/release_preflight.sh --msrv`.
- Updated `_layouts/quote.html` and `index.html` to the WCAG 2.2 AAA
  editorial interface with command-palette search and theme toggle.
- Replaced `figlet-rs` with an in-crate FIGlet renderer (`src/figlet/`),
  eliminating unmaintained `zip 0.6.6` advisories.

## [0.0.13] - 2026-10-11

### Notes

- Tag `v0.0.13` targeted a commit still versioned `0.0.12`, so `release.yml`
  halted at its version guard and nothing was published to crates.io;
  superseded by `0.0.14`.

## [0.0.12] - 2026-09-28

### Fixed

- Opened `docs/logs/wiserone.log` in append mode after CLI execution so the
  first log entry is no longer overwritten, covered by an end-to-end
  regression test.

## [0.0.11] - 2026-09-28

### Added

- Automated patch/minor Dependabot auto-merge (`dependabot-automerge.yml`),
  weekly corpus sync (`corpus-sync.yml`), and maintenance-mode `ROADMAP.md`.

## [0.0.10] - 2026-09-28

### Changed

- Added `html::write_html_files` and `html::refresh_output_index` so
  `wiserone all` refreshes `index.html`, `sitemap.xml`, and the run log once
  per run instead of per page (linear scaling: 136 pages in ~0.12 s).

## [0.0.9] - 2026-09-28

### Security

- HTML-escaped every corpus field before template insertion and documented
  the threat model and CWE countermeasures in `docs/ASSURANCE.md`.

## [0.0.8] - 2026-09-28

### Added

- Build-time `clap_mangen` manpages and `clap_complete` shell completions,
  `make install` (`PREFIX`, `DESTDIR`), CycloneDX SBOMs, SLSA build
  provenance, CodeQL, OpenSSF Scorecard, `parse_corpus` fuzz target,
  complexity ceilings, and `docs/BENCHMARKS.md`.
- Raised and CI-verified MSRV at `1.88.0`.

## [0.0.7] - 2026-09-27

### Fixed

- Nightly dependency workflow now maintains one rolling issue and ignores
  `Updating crates.io index` false positives.

## [0.0.6] - 2026-09-27

### Added

- Path-traversal rejection (`..`), template file validation, calibrated
  136-quote corpus, `rlg` structured logging, and tag-driven OIDC crates.io
  releases.

## [0.0.5] - 2024-02-05

### Fixed

- Assembled sitemap `lastmod` timestamps directly and removed stray debug
  output.

## [0.0.4] - 2024-02-05

### Fixed

- Daily `index.html` refresh and per-page canonical URLs, plus February
  quote additions.

## [0.0.3] - 2024-01-21

### Changed

- Unified JSON and CSV loading into `read_quotes_from_file` and made random
  selection stateless across repeated runs.

## [0.0.2] - 2024-01-21

### Added

- Open Graph, Twitter Card, and mobile web-app `<meta>` tags in the quote
  page layout.

## [0.0.1] - 2024-01-21

### Added

- Initial `wiserone` CLI and Rust library loading JSON and CSV quote pools
  and rendering HTML quote pages and `sitemap.xml`.
