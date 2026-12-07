<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Ecosystem comparison

`wiserone` is a single-purpose Rust CLI and library built to load the
canonical quote pool from [wiserone.com](https://wiserone.com), select the
quote of the day with the site's exact UTC ordinal rotation, and emit
editorial HTML pages plus `sitemap.xml`. It is neither a general-purpose
static site generator nor an unstructured terminal adage printer.

## Comparison matrix

| Project | Role | Input format | Selection model | Output artefacts | `#![forbid(unsafe_code)]` |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **`wiserone`** | CLI + Rust library for the wiserone.com quote pool | Structured JSON and CSV (`id`, `pillar`, `quote_text`, `author`, `date_added`, `image_url`) | Deterministic UTC ordinal (`day_number % pool_length`), random, or full pool | WCAG 2.2 AAA HTML pages, `index.html`, XML 1.0 `sitemap.xml`, CLF run log, Rust `Quote` structs | Yes |
| **Unix `fortune` (`fortune-mod`)** | Terminal epigram printer | `%`-delimited plain text + binary `.dat` index (`strfile`) | Pseudo-random selection only | Plain terminal text (`stdout`) | No (C binary) |
| **Shokunin (`ssg`)** | General-purpose static site generator | Markdown trees with YAML, TOML, or JSON front matter | Builds all pages (not a daily pool rotator) | Full static sites, RSS, News sitemaps, PWA manifests, `security.txt`, `robots.txt` | Yes |
| **Zola / Hugo** | General-purpose CLI static site generators | Markdown trees with TOML/YAML front matter and theme engines | Builds all pages | Multi-layout websites, Sass/asset pipelines, search indexes | No |

## Architectural distinction

1. **Deterministic daily parity:** General site builders render an entire
   content tree without a date-driven rotation contract, while `fortune`
   samples randomly on each invocation. `wiserone` computes the proleptic
   Gregorian ordinal in UTC (`1970-01-01 == 719163`, matching Python's
   `date.toordinal()`) and indexes the `id`-sorted pool so the CLI, Rust
   callers, and `wiserone.com` always agree on today's quote
   ([ADR 0001](adr/0001-quote-pool-and-rotation.md)).
2. **Interchangeable JSON and CSV corpora:** Both `quotes/quotes.json` and
   `quotes/quotes.csv` carry the same 228 entries and columns, verified
   byte-for-field by `tests/test_corpus.rs` and checked against
   `https://wiserone.com/quotes.json` by `scripts/verify-corpus.sh`.
3. **Zero-`unsafe` containment and escaping:** Every corpus field is
   HTML-escaped before template substitution (`src/html.rs`), `sitemap.xml`
   is serialized through zero-`unsafe` `oxml` (`src/sitemap.rs`), and both
   input and output paths reject directory traversal (`..`).

## Choosing the right tool

- Choose **`wiserone`** when you want today's wiserone.com quote in a Rust
  application (`select_daily_quote`), a local mirror of the quote pages, or
  a compact reference for deterministic daily pool rotation.
- Choose **Shokunin (`ssg`)**, **Zola**, or **Hugo** when you are building
  a general website, blog, or documentation portal with custom layouts and
  arbitrary Markdown content.
- Choose **`fortune`** when you only want random plain-text terminal quotes
  from local `%`-delimited text files.
