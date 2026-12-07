<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Dependencies

`wiserone` keeps third-party dependencies to the strict minimum
(portfolio `AGENTS.md` section 11). Every third-party dependency is code
we ship without having written it; each must earn its place, and the
committed baseline may only shrink.

`scripts/dependency_check.py` enforces this in `make verify` and CI. It
counts four kinds against `dependency-baseline.json`:

| Kind | Counted from |
| :--- | :--- |
| Crates | Registry and git packages in `Cargo.lock` and `fuzz/Cargo.lock` |
| Actions | `uses:` references in `.github/` |
| Container images | `FROM` lines in Dockerfiles and `.devcontainer/devcontainer.json` |
| Tools | `cargo install`, `npx`, `uvx`, and `.pre-commit-config.yaml` repos |

The gate fails on any item absent from `dependency-baseline.json` and on
any direct crate below that lacks a row in this inventory. Removing a
dependency always passes; run
`python3 scripts/dependency_check.py --update` to ratchet the baseline
down.

## Adding a dependency

No new dependency of any kind lands without the maintainer's explicit
approval of that named dependency after reviewing what it does, why an
in-house implementation is worse, how many lockfile entries it adds, who
publishes it, and its advisory history. Record approved additions in the
table below before recording a new baseline.

## Approved additions

| Dependency | Kind | Approved | Why |
| :--- | :--- | :--- | :--- |
| `google/clusterfuzzlite/actions/build_fuzzers` & `run_fuzzers` | action (`.github/workflows/fuzz.yml`) | 2026-12-07 | Pre-approved portfolio fuzzing standard (`AGENTS.md` section 6.1) for continuous PR coverage-guided fuzzing |
| `gcr.io/oss-fuzz-base/base-builder-rust` | container image (`.clusterfuzzlite/Dockerfile`) | 2026-12-07 | Pre-approved ClusterFuzzLite Rust builder image (`AGENTS.md` section 6.1), pinned by SHA-256 digest |
| `rust` | container image (`Dockerfile`) | 2026-12-07 | Maintainer-approved (`D1` Option B) multi-arch static `musl` builder image (`rust:1.100-slim-bookworm`), pinned by SHA-256 digest |
| `gcr.io/distroless/static-debian12` | container image (`Dockerfile`) | 2026-12-07 | Maintainer-approved (`D1` Option B) non-root distroless static runtime image (`nonroot`), pinned by SHA-256 digest |

## Recent reductions

- **2026-12-07:** Removed unused `mockall 0.15.0` from `[dev-dependencies]`, dropping 8 third-party crates from `Cargo.lock` (`150` to `142`).
- **2026-12-07:** Removed unconfigured `codecov/codecov-action` from `.github/workflows/ci.yml` (`cargo-tarpaulin --fail-under 92` enforces coverage directly without an external token).

## Direct crates

First-party companion crates share the maintainer's zero-`unsafe` and
trusted-publishing posture. "Shrink" flags third-party candidates for
future in-house replacement, ordered worst-first.

| Crate | Scope | Why | Shrink |
| :--- | :--- | :--- | :--- |
| `clap` | runtime | CLI subcommand (`daily`, `random`, `all`) and flag parsing (`src/cli.rs`) | Candidate if `clap_mangen`/`clap_complete` are also replaced: fixed 3-subcommand argv parser + static roff/completion emitter |
| `clap_complete` | dev | Build-time generation of bash, zsh, fish, PowerShell, and elvish completions (`examples/gen_assets.rs`) | Tied to `clap` CLI definition |
| `clap_mangen` | dev | Build-time generation of `wiserone(1)` and subcommand roff manpages (`examples/gen_assets.rs`) | Tied to `clap` CLI definition |
| `criterion` | dev | Statistical micro-benchmark harnesses (`benches/criterion.rs`, `benches/performance_suite.rs`) | |
| `csv` | runtime | RFC 4180 CSV corpus deserialization (`src/quotes.rs`) | Candidate: small in-house RFC 4180 reader for the fixed 6-column quote schema |
| `dtt` | runtime (first-party) | ISO 8601 / RFC 3339 timestamp generation for pages, sitemaps, and logs | |
| `libfuzzer-sys` | fuzz (`fuzz/Cargo.toml`) | Pre-approved libFuzzer harness (`AGENTS.md` section 6.1) for `parse_corpus` | |
| `oxml` | runtime (first-party) | Zero-`unsafe`, zero-dependency XML emitter for `docs/sitemap.xml` (`src/sitemap.rs`) | |
| `rlg` | runtime (first-party) | Structured Common Log Format run logging (`src/lib.rs`, `src/loggers.rs`) | |
| `serde` | runtime | `Serialize` and `Deserialize` derives on `Quote` and `Quotes` (`src/quotes.rs`) | |
| `serde_json` | runtime & fuzz | JSON quote corpus deserialization (`>= 1.0.157`, clearing `RUSTSEC-2026-0649` and `RUSTSEC-2026-0650`) | |
| `tempfile` | dev | Isolated temporary output directories across unit, integration, and benchmark suites | |
| `vrd` | runtime (first-party) | Random quote index selection for `wiserone random` (`src/quotes.rs`) | |
