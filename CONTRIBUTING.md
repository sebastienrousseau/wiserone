<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Contributing to `wiserone`

Thank you for your interest in contributing to `wiserone`. Every
contribution, whether a bug report, documentation improvement, or code
change, is held to the same engineering and security standards. Read
[`AGENTS.md`](AGENTS.md) and [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md)
before opening an issue or pull request.

## Reporting Bugs and Security Issues

- **Security vulnerabilities:** report privately according to
  [`SECURITY.md`](SECURITY.md). Never open a public issue or pull request
  for a vulnerability.
- **Reproducible bugs:** open an issue using the
  [Bug report template](https://github.com/sebastienrousseau/wiserone/issues/new/choose)
  with the `wiserone` version, `rustc --version`, your OS, and a minimal
  command or Rust snippet that reproduces the problem.

## Pull Request Workflow

1. Fork and clone the repository:
   `git clone https://github.com/sebastienrousseau/wiserone`
2. Work on a focused branch (`feat/v<next>` for maintainer release
   iterations), keeping commits atomic (one logical change per commit).
3. Run `make verify` locally and ensure every check exits 0.
4. Open a pull request following
   [`.github/pull_request_template.md`](.github/pull_request_template.md).

## Requirements for Contributions

Every pull request must pass the CI Gate before it can merge. Full local
reproduction commands are in [`DEVELOPMENT.md`](DEVELOPMENT.md):

- **Single gate:** `make verify` passes cleanly.
- **Formatting:** `cargo fmt --all -- --check` (rules in `rustfmt.toml`).
- **Lints:** `cargo clippy --locked --workspace --all-targets --all-features --no-deps -- -D warnings`. Warnings are errors.
- **No unsafe code:** `[lints.rust] unsafe_code = "forbid"` is enforced
  across every target in the crate.
- **Complexity ceilings:** every function stays within cyclomatic <= 10,
  cognitive <= 15, Halstead difficulty <= 30, and 60 SLOC, and every file
  within 500 lines (`make complexity`).
- **Dependencies:** add no third-party dependency of any kind (crate, CI
  action, container image, or tool) without explicit maintainer approval
  recorded in [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md)
  (`make deps-check`).
- **Minimum Rust:** changes must build and pass on Rust 1.89.0.
- **Documentation and licensing:** public Rust items are documented,
  Markdown passes `markdownlint-cli2`, `codespell`, and `lychee`, and
  `reuse lint` passes REUSE 3.3 compliance.
- **Commits:** [Conventional Commits](https://www.conventionalcommits.org/)
  (`<type>: <subject>`, <= 50 characters, body wrapped at <= 72
  characters, zero em dashes). Include an `Assisted-by: <agent>:<model>`
  trailer when AI tooling assisted with the commit.

## Developer Certificate of Origin

Every commit must carry a human `Signed-off-by:` trailer under the
[Developer Certificate of Origin 1.1](https://developercertificate.org/):
by signing off (`git commit -s`) with your real name and an email address
you control, you certify that you have the right to submit the work under
the project's licences (`Apache-2.0 OR MIT`):

```text
Signed-off-by: Jane Doe <jane@example.com>
```

A sign-off is a personal legal certification: automated agents and bots
must never add a `Signed-off-by:` line in their own name or on another
person's behalf.

## Testing Policy

Tests are mandatory:

- **New functionality** must ship in the same commit as automated tests
  (`tests/` or in-module unit tests) exercising both happy and error paths.
- **Bug fixes** must add a regression test (and a seed under
  `fuzz/seeds/parse_corpus/` when parser/slug input is involved) that fails
  without the fix.
- **Coverage** may not drop below the **92%** floor enforced in CI, and the
  floor only moves up (see [`docs/POLICIES.md`](docs/POLICIES.md)).
- **Scratch isolation:** tests must never write into `./docs`; use
  `generate_html_file_in` and `generate_sitemap_file_in` with a temporary
  directory ([`docs/TESTING.md`](docs/TESTING.md)).

## Code Review

Every change reaches `main` through a pull request. Reviewers verify:

- **Correctness:** edge cases (empty corpus, malformed CSV/JSON, path
  traversal attempts, negative or extreme day numbers) fail or wrap
  cleanly.
- **Output stability:** changes to which quote `daily` selects, page
  filenames, or canonical `/q/<slug>/` URLs are called out as breaking.
- **Security and simplicity:** input/output validation and HTML/XML
  escaping remain intact, with minimal, surgical code changes.
