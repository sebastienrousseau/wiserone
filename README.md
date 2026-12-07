<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

<p align="center">
  <img src="https://cloudcdn.pro/clients/wiserone/v1/logos/wiserone.svg" alt="wiserone logo" width="128" />
</p>

<h1 align="center">wiserone</h1>

<p align="center">
  A command-line tool and pure-Rust library that renders a daily quote to HTML, matching the exact daily rotation on <a href="https://wiserone.com">wiserone.com</a>.
</p>

<p align="center">
  <a href="https://github.com/sebastienrousseau/wiserone/actions"><img src="https://img.shields.io/github/actions/workflow/status/sebastienrousseau/wiserone/ci.yml?style=for-the-badge&logo=github" alt="Build" height="28" /></a>
  <a href="https://crates.io/crates/wiserone"><img src="https://img.shields.io/crates/v/wiserone.svg?style=for-the-badge&color=fc8d62&logo=rust" alt="Registry" height="28" /></a>
  <a href="https://docs.rs/wiserone"><img src="https://img.shields.io/docsrs/wiserone?style=for-the-badge&labelColor=555555&logo=docs.rs" alt="Docs" height="28" /></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/sebastienrousseau/wiserone"><img src="https://img.shields.io/ossf-scorecard/github.com/sebastienrousseau/wiserone?style=for-the-badge&label=OpenSSF%20Scorecard&logo=openssf" alt="OpenSSF Scorecard" height="28" /></a>
  <a href="LICENSE-APACHE"><img src="https://img.shields.io/badge/license-Apache--2.0%20OR%20MIT-blue.svg?style=for-the-badge" alt="License: Apache-2.0 OR MIT" height="28" /></a>
  <a href="https://github.com/sebastienrousseau/wiserone/blob/main/docs/POLICIES.md"><img src="https://img.shields.io/badge/rust-1.89.0%2B-93450a.svg?style=for-the-badge&logo=rust" alt="Minimum toolchain: Rust 1.89.0" height="28" /></a>
  <a href="https://www.bestpractices.dev/projects/14988"><img src="https://img.shields.io/cii/level/14988?style=for-the-badge&label=OpenSSF%20Best%20Practices&logo=openssf" alt="OpenSSF Best Practices" height="28" /></a>
</p>

<p align="center">
  <img src="https://raw.githubusercontent.com/sebastienrousseau/wiserone/main/.github/demo.gif" alt="Terminal demo running wiserone daily against quotes/quotes.json to generate docs/index.html, dated HTML, and docs/sitemap.xml" width="100%" />
</p>

---

## Contents

**Getting started**

- [Install](#install): crates.io, pre-built binaries, container image, distribution packages, `make install`
- [Requirements](#requirements): toolchain floor, platforms
- [Quick Start](#quick-start): today's quote as a page in one command

**The wiserone ecosystem**

- [The wiserone ecosystem](#the-wiserone-ecosystem): the crate, the corpus, wiserone.com

**Library reference**

- [Capabilities at a glance](#capabilities-at-a-glance): the current surface by theme
- [Ecosystem comparison](#ecosystem-comparison): short matrix; full table at [`docs/COMPARISON.md`](docs/COMPARISON.md)
- [Benchmarks](#benchmarks): headline numbers; full table at [`docs/BENCHMARKS.md`](docs/BENCHMARKS.md)
- [Features](#features): commands, selection, the corpus, output
- [Configuration](#configuration): inputs and fixed paths
- [Examples](#examples): runnable example index

**Operational**

- [When not to use wiserone](#when-not-to-use-wiserone): limitations
- [Development](#development): `make verify`, fuzzing, CI gates
- [Security](#security): guarantees and compliance
- [Documentation](#documentation): all reference docs
- [Stability guarantees](#stability-guarantees): SemVer axis, output stability, minimum toolchain discipline
- [License](#license)

---

## Install

### As a Rust library

```toml
[dependencies]
wiserone = "0.0.25"
```

### As a command-line tool

```bash
cargo install wiserone --locked
```

Pre-built binaries for 20 targets (including static `x86_64-unknown-linux-musl`
and `aarch64-unknown-linux-musl` builds) are attached to every
[GitHub release](https://github.com/sebastienrousseau/wiserone/releases),
with `SHA256SUMS`, a CycloneDX SBOM, and generated manpages and shell
completions for bash, zsh, fish, PowerShell, and elvish. Each asset carries
a signed SLSA build-provenance attestation (see [`docs/VERIFY.md`](docs/VERIFY.md)):

```bash
gh attestation verify wiserone-v0.0.25-x86_64-unknown-linux-gnu.tar.gz -R sebastienrousseau/wiserone
```

From source, using the `GNUmakefile` Unix contract (`PREFIX` defaults to
`/usr/local`, honours `DESTDIR`):

```bash
make install                  # installs binary, manpages, and completions
```

### Container and distribution packages

Build and run the digest-pinned static `musl` distroless container image
([`Dockerfile`](Dockerfile), running as unprivileged `nonroot:nonroot`):

```bash
docker build -t wiserone .
docker run --rm -v "$PWD/out:/workspace/docs" wiserone daily quotes/quotes.json
```

Distribution recipes for Arch Linux (`pkg/aur/`), Debian (`pkg/debian/`),
Fedora/RPM (`pkg/rpm/`), Homebrew (`pkg/brew/`), and Nix (`pkg/nix/`) ship
under [`pkg/`](pkg/), with offline vendored build instructions and
[Repology](https://repology.org/project/wiserone/versions) tracking in
[`docs/packaging.md`](docs/packaging.md).

---

## Requirements

- **Rust 1.89.0** or later (the MSRV, built and tested in CI; see
  [`docs/POLICIES.md`](docs/POLICIES.md)).
- Generating pages requires `_layouts/quote.html` and a JSON or CSV corpus
  file, both shipped in this repository relative to the working directory.

| Crate | Minimum toolchain | Enforced by | Policy |
| :--- | :--- | :--- | :--- |
| `wiserone` | `1.89.0` | `🦀 MSRV (1.89.0)` CI job + `scripts/release_preflight.sh --msrv` | Raising MSRV is a breaking change recorded in [`docs/POLICIES.md`](docs/POLICIES.md) and [`CHANGELOG.md`](CHANGELOG.md) |

| Tier | Platforms |
| :--- | :--- |
| Tier 1 | `x86_64-unknown-linux-gnu`, `x86_64-apple-darwin`, `aarch64-apple-darwin`, `x86_64-pc-windows-msvc` |
| Tier 2 | `aarch64-unknown-linux-gnu`, `x86_64-unknown-linux-musl`, `aarch64-unknown-linux-musl` (20 release targets total) |

Every tier is built for each release. CI tests on every push on Linux
(`x86_64`) and macOS (`aarch64`); the remaining release targets are
cross-compiled in `.github/workflows/release.yml`.

---

## Quick Start

```bash
git clone https://github.com/sebastienrousseau/wiserone
cd wiserone
cargo run -- daily ./quotes/quotes.json
```

That writes `docs/YYYY_MM_DD.html`, mirrors it to `docs/index.html`, and
refreshes `docs/sitemap.xml`, carrying the same quote
[wiserone.com](https://wiserone.com) shows today.

---

## The wiserone ecosystem

The quotes are one pool shared by this crate and the website. The
website's copy is canonical; this repository mirrors it and CI fails when
the two diverge.

| Component | Purpose | Use case |
| :--- | :--- | :--- |
| `wiserone` crate | CLI and library: load, select, and render quotes | Generate quote pages, or pick today's quote in Rust code |
| [wiserone.com](https://wiserone.com) | The live site and canonical pool at [`quotes.json`](https://wiserone.com/quotes.json) | Read the daily quote |
| `quotes/quotes.json`, `quotes/quotes.csv` | The mirrored corpus, 228 quotes | Input to every CLI command |
| `scripts/verify-corpus.sh` | Compares the local mirror against wiserone.com | Catch corpus drift in CI before merge |

---

## Capabilities at a glance

| Area | Capability | Status |
| :--- | :--- | :--- |
| Selection | Quote of the day, identical to wiserone.com (`day_number % pool_length`) | Stable |
| Selection | Random quote (`vrd`); full sorted pool (`all`) | Stable |
| Input | JSON and CSV corpora, pinned byte-for-field by `tests/test_corpus.rs` | Stable |
| Output | Editorial HTML page per quote, `index.html`, `oxml` XML 1.0 `sitemap.xml` | Stable |
| Library | `read_quotes_from_file`, `select_daily_quote`, `slug`, `wiserone!` | Stable |
| Distribution | 20 pre-built targets, manpages, completions, CycloneDX SBOM, SLSA provenance | Since 0.0.8 |
| Install | `GNUmakefile` / `make install` with `PREFIX` and `DESTDIR`, smoke-tested in CI | Since 0.0.8 |

---

## Ecosystem comparison

`wiserone` renders one canonical quote pool to the editorial layout of one
website, rather than acting as a general static site generator or an
unstructured terminal adage tool.

| Project | Deterministic daily pool | Editorial HTML + XML sitemap | `#![forbid(unsafe_code)]` |
| :--- | :---: | :---: | :---: |
| **wiserone** | Yes (UTC ordinal parity with wiserone.com) | Yes | Yes |
| **Unix `fortune`** | No (random terminal text only) | No | No (C) |
| **Shokunin (`ssg`) / Zola** | No (builds arbitrary Markdown sites) | Yes (general templates) | `ssg`: Yes / Zola: No |

See [`docs/COMPARISON.md`](docs/COMPARISON.md) for the evidence and complete matrix.

---

## Benchmarks

On an Apple A18 Pro with rustc 1.98.0 and the 136-quote baseline corpus,
`wiserone daily` takes **127 ms ± 26 ms** end to end (50 runs),
`wiserone all` writes all 136 pages in **0.10 s to 0.14 s**, and 1,000
synthetic pages render in **1.47 s**.

| Scenario | Result | Environment |
| :--- | ---: | :--- |
| `daily`, end to end | 127.3 ms ± 25.7 ms | A18 Pro, release build, hyperfine |
| `all`, 136 pages | 0.10-0.14 s | A18 Pro, release build, 5 runs |
| `all`, 1,000 pages | 1.47 s | A18 Pro, release build, 1 run |
| Parse 1,000 quotes, JSON | 1.03 ms | A18 Pro, criterion median |
| Render one page from the template | 30.6 µs | A18 Pro, criterion median |

See [`docs/BENCHMARKS.md`](docs/BENCHMARKS.md) for methodology and full results.

---

## Features

### Commands

| Command | Selects | Writes |
| :--- | :--- | :--- |
| `wiserone daily <file>` | The quote of the day, matching wiserone.com | `docs/YYYY_MM_DD.html` + `docs/index.html` |
| `wiserone random <file>` | Any quote at random | `docs/YYYY_MM_DD.html` + `docs/index.html` |
| `wiserone all <file>` | Every quote in the corpus | `docs/quote-NNNN.html` per quote |

Every command also rewrites `docs/sitemap.xml`. `man wiserone` and shell
completions come from the release archives or `make assets`.

### How selection works

The corpus is an ordered **pool**, not a calendar. `daily` computes:

```text
index = day_number % pool_length
```

`day_number` is days elapsed since `0001-01-01` in UTC: the value Python's
`date.toordinal()` returns, and the value [wiserone.com](https://wiserone.com)
rotates on. The pool is ordered by `id`. Given the same corpus in the same
order, the CLI and the website show the same quote on the same day, and
`tests/test_corpus.rs` pins that against a known date.

- **`date_added` selects nothing.** It records the day a line was written.
  It is not unique, and anything keyed on it will collide.
- **Order is load-bearing.** Reordering or renumbering shifts which quote
  every future day shows.

The reasoning is in [ADR 0001](docs/adr/0001-quote-pool-and-rotation.md).

### The corpus

```json
{
  "quotes": [
    {
      "id": 0,
      "pillar": "elimination",
      "quote_text": "Say no to a hundred good things.",
      "author": "The Wiser One",
      "date_added": "2024-02-17T06:06:06Z",
      "image_url": "https://cloudcdn.pro/stocks/images/example.webp"
    }
  ]
}
```

| Field | Meaning |
| :--- | :--- |
| `id` | Pool position: what `daily` indexes |
| `pillar` | Thematic block, for example `elimination` or `mortality` |
| `quote_text` | The line |
| `author` | Attribution |
| `date_added` | Provenance: when it was written |
| `image_url` | Banner image |

`quotes/quotes.csv` holds the same rows, same order, and same columns.

### Output

Pages are written to `./docs`; generated pages, `sitemap.xml`, and logs are
git-ignored. Each page's canonical URL is `https://wiserone.com/q/<slug>/`,
the website's canonical address for that quote. A missing template, or a
directory in its place, is returned as an error rather than a panic.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/sebastienrousseau/wiserone/main/docs/img/wiserone-home-dark.webp" />
  <img src="https://raw.githubusercontent.com/sebastienrousseau/wiserone/main/docs/img/wiserone-home-light.webp" alt="The wiserone.com homepage rendering the date and the quote of the day over a misty forest in light and dark themes." />
</picture>

---

## Configuration

There is no configuration file and no environment variable. A run is
configured entirely by its command and corpus path:

| Input | Values |
| :--- | :--- |
| Command | `daily`, `random`, or `all` |
| Corpus | a `.json` or `.csv` path; `..` is rejected |

Fixed relative to the working directory: the template `_layouts/quote.html`,
the output directory `./docs`, the log at `./docs/logs/wiserone.log`, and
the site URL `https://wiserone.com/` used for canonical links and
`sitemap.xml`.

---

## Examples

| Example | Shows | Run |
| :--- | :--- | :--- |
| [`examples/example.rs`](examples/example.rs) | Loading the corpus and generating pages through the library | `cargo run --example example` |
| [`examples/gen_assets.rs`](examples/gen_assets.rs) | Generating manpages and completions from the CLI definition | `cargo run --example gen_assets -- target/assets` |

Selecting today's quote from Rust:

```rust
use wiserone::quotes::{current_day_number, read_quotes_from_file};

let quotes = read_quotes_from_file("./quotes/quotes.json")?;
let today = quotes.select_daily_quote(current_day_number())?;
println!("{} - {}", today.quote_text, today.author);
```

Building a one-off quote with the macro, which defaults pool metadata:

```rust
use wiserone::wiserone;

let quote = wiserone! {
    quote_text: "Taste is knowing which good idea to throw away.",
    author: "The Wiser One",
    date_added: "2026-08-23T06:06:06Z",
    image_url: "https://example.com/banner.webp"
};
```

---

## When not to use wiserone

- **You need custom paths or templates.** The template path, output
  directory, and site URL are fixed; there are no CLI flags to override
  them.
- **You have a multi-gigabyte corpus.** The whole corpus is deserialized
  into memory at once; the tool targets hundreds or a few thousand quotes.
- **You want a calendar schedule.** Quotes rotate through an `id`-ordered
  pool by UTC day number; an entry cannot be pinned to a calendar date.
- **You want a general static site generator.** `wiserone` renders one
  editorial template for one site; see [`docs/COMPARISON.md`](docs/COMPARISON.md).

---

## Development

```bash
make verify          # single authoritative gate (fmt, clippy, tests, docs, audits, baselines, fuzz seeds, REUSE)
make coverage        # cargo-tarpaulin, 92% floor
make complexity      # per-function complexity ceilings (0 baselined offenders)
make deps-check      # dependency baseline ratchet against dependency-baseline.json
make fuzz-replay     # replay committed fuzz seeds on stable Rust
make demo            # render .github/demo.gif from .github/demo.tape with VHS
make install         # install binary, manpages, and completions (PREFIX, DESTDIR)
make corpus-live     # compare quotes/quotes.json against live wiserone.com
```

[`DEVELOPMENT.md`](DEVELOPMENT.md) maps every CI gate to the local command
that reproduces it, and [`AGENTS.md`](AGENTS.md) records the repository's
invariants for automated and human contributors.

---

## Security

- **Zero `unsafe` code:** `[lints.rust] unsafe_code = "forbid"` is enforced
  across the library, binary, examples, tests, and benchmarks.
- **Path containment:** output filenames reject `..`, `/`, and `\`, and
  require a non-empty `.html` stem; corpus input paths reject `..` and
  accept only `.json` or `.csv`.
- **Output escaping:** every corpus field is HTML-escaped before template
  insertion (`src/html.rs`), and `sitemap.xml` is emitted through
  `oxml::Document` XML 1.0 serialization (`src/sitemap.rs`).
- **Fuzzing and supply chain:** ClusterFuzzLite fuzzes pull requests
  (`.clusterfuzzlite/`, `.github/workflows/fuzz.yml`), committed seeds
  replay on every push (`scripts/fuzz_replay.sh`), `cargo audit` and
  `cargo deny` gate both `Cargo.lock` and `fuzz/Cargo.lock`,
  `scripts/dependency_check.py` holds third-party dependencies to a
  non-increasing baseline, and releases ship signed tags ([`KEYS.asc`](KEYS.asc)),
  `SHA256SUMS`, CycloneDX SBOMs, and SLSA provenance attestations
  ([`docs/VERIFY.md`](docs/VERIFY.md)).

The threat model and CWE countermeasures are in
[`docs/ASSURANCE.md`](docs/ASSURANCE.md), and the project's
[OpenSSF Best Practices](https://www.bestpractices.dev/projects/14988)
self-assessment is public.

Report vulnerabilities according to [`SECURITY.md`](SECURITY.md).

---

## Documentation

- **User manual:** [`docs/USER-GUIDE.md`](docs/USER-GUIDE.md)
- **API reference:** [docs.rs/wiserone](https://docs.rs/wiserone) (and [docs.wiserone.com](https://docs.wiserone.com))
- **Developer guide:** [`DEVELOPMENT.md`](DEVELOPMENT.md)
- **Ecosystem & comparison:** [`docs/COMPARISON.md`](docs/COMPARISON.md)

| Document | Covers |
| :--- | :--- |
| [`AGENTS.md`](AGENTS.md) | Repository invariants, rules, and single verification gate |
| [`CHANGELOG.md`](CHANGELOG.md) | Keep-a-Changelog history across all releases |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Crate layout, the quote pool, selection, and page generation |
| [`docs/POLICIES.md`](docs/POLICIES.md) | Versioning, MSRV, platforms, coverage floor, and corpus rules |
| [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md) | Direct crate inventory, approved additions, and shrink candidates |
| [`docs/BENCHMARKS.md`](docs/BENCHMARKS.md) | End-to-end and Criterion measurements and reproduction commands |
| [`docs/MIGRATION.md`](docs/MIGRATION.md) | Migrating to the pool schema and across `0.0.x` releases |
| [`docs/ASSURANCE.md`](docs/ASSURANCE.md) | Security requirements, threat model, and CWE countermeasures |
| [`docs/VERIFY.md`](docs/VERIFY.md) | Verifying signed tags (`KEYS.asc`), checksums, SBOMs, and SLSA attestations |
| [`docs/packaging.md`](docs/packaging.md) | Distribution maintainer guide, offline vendored builds, `pkg/` recipes, and container build |
| [`docs/TESTING.md`](docs/TESTING.md) | Suite layout, coverage floor, and macro/subprocess measurement traps |
| [`docs/IMPLEMENTATION-PLAN.md`](docs/IMPLEMENTATION-PLAN.md) | Repository compliance scorecard, findings, and milestone work packages |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Contribution rules, DCO sign-off, testing policy, and code review |
| [`ROADMAP.md`](ROADMAP.md) | Maintenance-mode scope and automated upkeep |
| [`docs/releases/`](docs/releases/) | Per-release Highlights notes |
| [`docs/adr/`](docs/adr/) | ADR 0001 (quote pool rotation) and ADR 0002 (testable entry points) |

---

## Stability guarantees

- **SemVer axis.** The crate is pre-1.0 and versions advance strictly by
  `0.0.1` (`0.1.0` follows `0.0.999`), so any release may break the public
  API. Breaking changes are called out in [`CHANGELOG.md`](CHANGELOG.md),
  [`docs/MIGRATION.md`](docs/MIGRATION.md), and [`docs/releases/`](docs/releases/).
- **Output stability.** What the tool produces is part of its contract:
  which quote `daily` selects on a given day, generated page filenames, and
  the canonical `/q/<slug>/` URL scheme. Any change to those outputs is
  treated as breaking even when no Rust signature moves.
- **Minimum toolchain.** The MSRV is 1.89.0, built and tested in CI and
  checked across every document by `scripts/release_preflight.sh --msrv`.
  Raising it is a breaking change recorded in [`docs/POLICIES.md`](docs/POLICIES.md)
  and the release's Highlights.

---

## License

Licensed under either of [Apache License, Version 2.0](LICENSE-APACHE)
or [MIT license](LICENSE-MIT) at your option.

Unless you explicitly state otherwise, any contribution intentionally
submitted for inclusion in this crate by you, as defined in the
Apache-2.0 license, shall be dual licensed as above, without any
additional terms or conditions.
