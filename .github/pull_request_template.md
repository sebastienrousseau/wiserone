<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->
<!--
PR description template aligned with ~/Code/PR-TEMPLATE.md and ~/Code/AGENTS.md §4:
  - Open directly with a two-line BLUF separated by a blank line (line 1 starts
    with "This PR " and says what it does; line 2 says why it matters or the outcome).
  - Never use the em dash character in the title or body; use commas, colons,
    parentheses, or a spaced hyphen instead.
  - Write directly and concretely, with no tool-attribution footer.
-->

This PR <announces what it does, in one plain line>.

<Why it matters or the outcome, in one plain line.>

## Highlights ⭐️

* **<Headline>**: <one or two plain sentences on what changed for the user>.
* **<Headline>**: <one or two plain sentences>.

## What's Changed

* `<commit subject>` by @<author>

## Validation

* `make verify`: <result, with numbers>.
* `cargo build --release --locked`: <result>.

## Checksums

SHA-256 of the artifacts produced by `cargo build --release --locked` on this branch:

```text
<sha256>  target/release/wiserone
```

**Full Changelog**: https://github.com/sebastienrousseau/wiserone/compare/<base>...<head>
