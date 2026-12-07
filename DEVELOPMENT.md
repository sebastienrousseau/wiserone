<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Developing wiserone

The single entry point for working on this repository: toolchain setup,
how to reproduce every CI gate locally, fuzzing, complexity and dependency
ratchets, and how a release is cut.

## Toolchain

| Tool | Version | Used for |
| :--- | :--- | :--- |
| Rust | 1.89.0 minimum (MSRV), stable for development | building and testing |
| `rustfmt`, `clippy` | with the toolchain | formatting and lints |
| `cargo-tarpaulin` | latest | coverage (92% floor) |
| `cargo-audit`, `cargo-deny` | latest | advisories, licences, bans |
| `rust-code-analysis-cli` | 0.0.25 | complexity ceilings |
| Python | 3.11+ | release, README, complexity, and dependency checks |
| `shellcheck`, `codespell`, `lychee`, `reuse` | current | shell, spelling, links, and REUSE 3.3 SPDX checks |
| `vhs` | optional | rendering `.github/demo.gif` from `.github/demo.tape` |

```bash
rustup component add rustfmt clippy
make install-tools                                  # tarpaulin, audit, deny
cargo install rust-code-analysis-cli --version 0.0.25 --locked
```

## Reproducing CI locally

Run the single authoritative gate before opening a pull request:

```bash
make verify
```

Each row below maps a CI check to the command that reproduces it:

| Gate | Command |
| :--- | :--- |
| Formatting | `cargo fmt --all -- --check` |
| Lints | `cargo clippy --locked --workspace --all-targets --all-features --no-deps -- -D warnings` |
| Type check | `cargo check --locked --workspace --all-targets --all-features` |
| Tests and doctests | `cargo test --locked --workspace --all-features` |
| MSRV | `cargo +1.89.0 test --locked` and `scripts/release_preflight.sh --msrv` |
| Coverage (92% floor) | `make coverage` |
| Advisories and licences | `make security` (`cargo audit`, `cargo deny --locked check`, `scripts/check_fuzz_deny.sh`) |
| Complexity ceilings | `make complexity` (`python3 scripts/complexity_check.py`) |
| Dependency baseline | `make deps-check` (`python3 scripts/dependency_check.py`) |
| Release notes and scripts | `python3 scripts/release_notes.py --check` and `shellcheck scripts/*.sh .clusterfuzzlite/build.sh` |
| README template | `python3 scripts/validate_readme.py` |
| Corpus matches wiserone.com | `make corpus-live` (`./scripts/verify-corpus.sh`) |
| Spelling, Markdown, internal links, REUSE | `codespell`, `npx markdownlint-cli2`, `lychee --offline --include-fragments './**/*.md'`, `reuse lint` |
| Fuzz seed replay (stable Rust) | `make fuzz-replay` (`scripts/fuzz_replay.sh`) |
| Unix install contract smoke test | `make DESTDIR=/tmp/stage install && make DESTDIR=/tmp/stage uninstall` |
| Benchmarks compile and run | `cargo bench --locked --workspace --all-features` |

`cargo-semver-checks` is deliberately not a gate yet: Cargo treats every
`0.0.x` bump as a SemVer-major version, so it runs no checks against
`0.0.x` releases. It becomes active from `0.1.0`.

## Fuzzing

`fuzz/` holds a `cargo-fuzz` libFuzzer target, `parse_corpus`, that feeds
arbitrary bytes to the corpus parser, daily selection (including negative
and extreme `i64` day numbers), and `slug`, asserting the slug invariants.

- **Pull-request fuzzing:** `.github/workflows/fuzz.yml` builds
  `.clusterfuzzlite/` and runs ClusterFuzzLite in `code-change` mode for
  300 seconds with AddressSanitizer on every pull request targeting `main`.
- **Per-push seed replay:** committed seeds live in
  `fuzz/seeds/parse_corpus/` (and regressions in
  `fuzz/regressions/parse_corpus/`). `scripts/fuzz_replay.sh` builds the
  libFuzzer binary on **stable** Rust and replays every committed input as
  part of `make verify` and `.github/workflows/ci.yml`.
- **Local exploratory fuzzing** (requires nightly + `cargo-fuzz`):

```bash
cargo install cargo-fuzz --locked
cd fuzz && cargo +nightly fuzz run parse_corpus corpus/parse_corpus seeds/parse_corpus
```

## Complexity and dependency baselines

- **Complexity ceilings:** every function stays within cyclomatic <= 10,
  cognitive <= 15, Halstead difficulty <= 30, and SLOC <= 60, and every
  file within 500 lines (`scripts/complexity_check.py`).
  `complexity-baseline.json` is empty today and may only shrink.
- **Dependency baseline:** `scripts/dependency_check.py` counts locked
  crates (`Cargo.lock` and `fuzz/Cargo.lock`), GitHub Actions, container
  base images, and installed tools against `dependency-baseline.json`, and
  verifies that every direct crate has a row in
  [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md). The baseline may only
  shrink (`python3 scripts/dependency_check.py --update`).

## Tests

`tests/` holds one integration suite per module (`test_cli.rs`,
`test_html.rs`, `test_quotes.rs`, `test_sitemap.rs`, `test_ascii.rs`,
`test_loggers.rs`, `test_macros.rs`, `test_main.rs`), plus
`test_corpus.rs` (pinning the JSON and CSV corpora to each other) and
`test_docs_not_touched.rs` (stopping any test from modifying `./docs`).
Tests that write pages use `generate_html_file_in` and
`generate_sitemap_file_in` with a `tempfile` scratch directory. See
[`docs/TESTING.md`](docs/TESTING.md).

## Generated files

Nothing below is committed (except `.github/demo.gif`, rendered from
`.github/demo.tape` via `make demo`):

| Output | Command |
| :--- | :--- |
| Manpages and shell completions | `make assets` (writes `target/assets/`) |
| Staged Unix FHS install tree | `make DESTDIR=/tmp/stage install` (`GNUmakefile`) |
| CycloneDX SBOM | `cargo cyclonedx --format json --spec-version 1.5` |
| API docs + canonicals + sitemap | `make docs` (writes `target/doc/`) |
| Terminal demo GIF | `make demo` (renders `.github/demo.gif` from `.github/demo.tape`) |
| Quote pages | `cargo run -- daily ./quotes/quotes.json` (writes `docs/*.html`) |

## Automation

`wiserone` is in maintenance mode ([`ROADMAP.md`](ROADMAP.md)); routine
upkeep runs automatically:

| Workflow | When | What it does |
| :--- | :--- | :--- |
| `dependabot-automerge.yml` | Each Dependabot PR | Enables auto-merge for patch and minor updates once the CI Gate passes; major updates wait for review. |
| `corpus-sync.yml` | Weekly, Monday 05:00 UTC | Runs `scripts/sync_corpus.py` and `scripts/corpus_sync_pr.sh` to mirror `wiserone.com/quotes.json`. |
| `nightly.yml` | Daily, 02:00 UTC | Dependency dry-run with one rolling issue, extended stress/mutation checks, and external link verification. |

## Releases

Work for the next version happens on `feat/v<next>`, incrementing strictly
by `0.0.1`. A release is cut by pushing a signed annotated tag whose
first message line is `wiserone v<VERSION>`:

1. Update `CHANGELOG.md` and write `docs/releases/v<VERSION>.md` (two to
   four Highlights bullets).
2. Merge the single `feat/v<VERSION>` pull request into `main`.
3. Sign the tag (`git tag -s -m "wiserone v<VERSION>" v<VERSION>`) and run
   `scripts/release_preflight.sh v<VERSION> --expect <sha>`.
4. Push the tag. `.github/workflows/release.yml` re-runs the preflight,
   builds 20 targets, generates manpages, completions, and the CycloneDX
   SBOM, attests SLSA provenance, publishes the GitHub release titled
   `wiserone <VERSION>` (no leading `v`) and the crate via OIDC trusted
   publishing, and audits the live release with `scripts/release_audit.sh`.
