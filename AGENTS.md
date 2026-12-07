<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# AGENTS.md: wiserone

Rules for anyone, human or automated agent, modifying this repository.
The portfolio standard (`~/Code/AGENTS.md`) also applies; where this file
is stricter or more specific, this file wins.

## What wiserone is

`wiserone` is the command-line tool and pure-Rust library that loads the
canonical quote pool mirrored from [wiserone.com](https://wiserone.com)
(`quotes/quotes.json` and `quotes/quotes.csv`), selects the daily quote, a
random quote, or the full pool, and renders editorial HTML pages and
`docs/sitemap.xml` from `_layouts/quote.html`.

Three properties are load-bearing:

1. **Rotation parity with wiserone.com:** `daily` sorts the pool by `id`
   and selects `pool[day_number % pool_length]` using UTC proleptic
   Gregorian ordinals (`1970-01-01 == 719163`). `date_added` is provenance
   only and never selects or names pages ([ADR 0001](docs/adr/0001-quote-pool-and-rotation.md)).
   Never reorder or renumber `id` values in `quotes/`.
2. **Testable entry-point pairs:** `run`/`run_with` and
   `run_cli`/`run_cli_from` stay split so in-process tests exercise CLI
   dispatch without `clap::Error::exit` terminating the test runner
   ([ADR 0002](docs/adr/0002-testable-entry-points.md)). Tests must never
   write into the repository's own `./docs` directory (`tests/test_docs_not_touched.rs`);
   use `generate_html_file_in` and `generate_sitemap_file_in` with a
   scratch directory.
3. **Zero `unsafe`, path validation, and HTML escaping:**
   `unsafe_code = "forbid"` holds across all crate targets, corpus paths
   reject `..` and non-`.json`/`.csv` extensions, output filenames reject
   `..` and path separators and require a non-empty `.html` stem, and
   every corpus field is HTML-escaped before template substitution.

## Rules

1. **Hygiene first.** Clear open Dependabot pull requests, security
   advisories (constraining affected dependencies in `Cargo.toml` and
   `fuzz/Cargo.toml` so vulnerable versions cannot resolve), open issues,
   and red CI before starting other work.
2. **Versioning and branches.** Releases increment strictly by **+0.0.1**
   (`0.0.22` -> `0.0.23`; `0.1.0` follows `0.0.999`). Work lands on a
   single `feat/v<next-version>` branch targeting `main`, sequenced by
   atomic commits, never by side branches or PRs into `feat/*`.
3. **Output stability.** A change to which quote `daily` selects on a
   given day, generated page filenames, or canonical `/q/<slug>/` URLs is
   a **breaking change** even when no Rust signature moves; see
   [`docs/POLICIES.md`](docs/POLICIES.md).
4. **Tests and regressions.** Every behaviour change lands with its test
   in the same commit; a regression fix lands with the input that found
   it (including `fuzz/seeds/parse_corpus/` or
   `fuzz/regressions/parse_corpus/` for fuzzer crashes). Line coverage may
   not drop below the **92%** floor enforced in CI.
5. **Complexity ceilings.** New or touched functions must stay within
   McCabe cyclomatic <= 10, SonarSource cognitive <= 15, Halstead
   difficulty <= 30, SLOC <= 60, and <= 500 lines per file.
   `complexity-baseline.json` is empty today and may only shrink.
6. **Dependencies.** Add no third-party dependency of any kind (crate, CI
   action, container image, or tool) without explicit maintainer approval
   of that named dependency recorded in
   [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md).
   `dependency-baseline.json` may only shrink
   (`python3 scripts/dependency_check.py --update`).
7. **Commits and prose.** Conventional commits (`<type>: <subject>`, <=
   50 characters, body wrapped at <= 72 characters), SSH-signed, carrying
   the human's `Signed-off-by:` and an `Assisted-by:` trailer when an
   agent helped. Use zero em dashes in drafted prose, commit messages, PR
   bodies, or release notes. Claims in docs must be backed by repository
   evidence.

## The one command

```bash
make verify
```

`make verify` runs formatting, clippy (`-D warnings`), type checking, the
full test and doctest suite, `cargo doc` (`-D warnings`) plus SEO checks,
`cargo audit`, `cargo deny` (root and `fuzz/`), the complexity and
dependency baseline gates, README template validation, release-notes and
MSRV consistency checks, stable-Rust fuzz seed replay, ShellCheck,
`codespell`, offline internal link checking (`lychee`), REUSE 3.3 lint,
and a staged `make DESTDIR=... install` / `uninstall` smoke check. Run
`make corpus-live` (`./scripts/verify-corpus.sh`) when network access is
available to verify parity with `https://wiserone.com/quotes.json`.

## Leave alone without explicit maintainer direction

- Force pushes, history rewrites, tag deletion, or re-tagging.
- Merging pull requests into `main` or publishing to crates.io.
- Reordering or renumbering `id` entries in `quotes/quotes.json` or
  `quotes/quotes.csv`.
- Changing MSRV (`1.89.0`), lowering the 92% coverage floor, or altering
  `LICENSE-*` and `KEYS.asc`.
