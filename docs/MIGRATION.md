<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Migration Guide

How to move from flat or calendar-keyed quote files to `wiserone`'s pool
schema, and how to adapt Rust callers across pre-1.0 `0.0.x` releases.

## 1. From calendar-keyed or `fortune` quote files

In a `%`-delimited `fortune` file or a one-quote-per-date calendar file,
entries either have no stable index or collide when multiple quotes are
authored on the same day. `wiserone` models quotes as an ordered **pool**
indexed from `0` ([ADR 0001](adr/0001-quote-pool-and-rotation.md)):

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

### Field mapping

| Legacy concept | `wiserone` field | Rules |
| :--- | :--- | :--- |
| Line or record number | `id` (`0..N-1`) | Contiguous integer from `0`; `daily` indexes `day_number % N` |
| Category or tag | `pillar` | Lowercase thematic slug (optional in legacy files, present in the canonical pool) |
| Epigram body | `quote_text` | Non-empty UTF-8 string; HTML-escaped automatically when rendered |
| Attribution after `--` | `author` | Non-empty attribution string |
| Scheduled date | `date_added` | ISO 8601 provenance timestamp only; never used as a lookup key |
| Background artwork | `image_url` | HTTPS banner URL substituted into `_layouts/quote.html` |

CSV files use the exact header `id,pillar,quote_text,author,date_added,image_url`.

## 2. Upgrading across `wiserone` 0.0.x releases

### Constructing `Quote` values in Rust (`>= 0.0.6`)

Adding a field to `Quote` (such as `id` and `pillar`) breaks direct struct
literals in downstream Rust code. Prefer the `wiserone!` macro, which
populates optional pool metadata defaults automatically:

```rust
use wiserone::wiserone;

let quote = wiserone! {
    quote_text: "Taste is knowing which good idea to throw away.",
    author: "The Wiser One",
    date_added: "2026-08-23T06:06:06Z",
    image_url: "https://example.com/banner.webp"
};
assert_eq!(quote.author, "The Wiser One");
```

If you construct `Quote` directly, append `..Default::default()` so future
optional fields do not break compilation.

### Moving to `>= 0.0.18` (`oxml` XML 1.0 sitemap escaping)

- **What changed:** `sitemap::generate_sitemap_file_in` serializes
  `sitemap.xml` through `oxml` rather than `format!` string concatenation,
  escaping `&`, `<`, and `>` in `<loc>` and `<lastmod>` elements.

### Moving to `>= 0.0.14` (Rust 1.89.0 MSRV and `rlg` logging)

- **Minimum toolchain:** `wiserone` requires **Rust 1.89.0** or newer.
- **Logging:** `env_logger` was removed in favour of `rlg`; `init_logger`
  configures structured logging without `env_logger` environment hooks.
- **ASCII banner:** `figlet-rs` was replaced by the in-crate FIGlet
  renderer (`wiserone::ascii::generate_ascii_art`); public signatures are
  unchanged.

### Moving to `>= 0.0.9` (HTML escaping of corpus fields)

- **What changed:** `quote_text`, `author`, `date_added`, `pillar`, and
  `image_url` are HTML-escaped (`&`, `<`, `>`, `"`) before substitution
  into `_layouts/quote.html`. Do not pre-escape entities in JSON or CSV
  inputs, or `&amp;` will render literally as `&amp;amp;`.
