<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Security Policy

We take the security of `wiserone` seriously across both the command-line
tool, the Rust library, and its release pipeline.

## Contact Information

To report a security vulnerability privately, use either channel:

- GitHub private vulnerability reporting:
  <https://github.com/sebastienrousseau/wiserone/security/advisories/new>
- Email: <contact@wiserone.com>

Do not open a public issue or pull request for a vulnerability. Reports
are accepted in English or French.

## Supported Versions

Security fixes are made in the latest release only. `wiserone` is pre-1.0
and versions advance by `0.0.1`, so upgrading to the newest release is the
supported way to receive a fix.

| Version | Supported |
| :--- | :--- |
| Latest `0.0.x` release | Yes |
| Older `0.0.x` releases | No (upgrade to latest) |

## Reporting Security Issues

Include as much of the following information as possible so the report can
be reproduced and triaged quickly:

- Type of issue (for example path traversal, HTML/XML injection, denial of
  service, or supply-chain defect)
- Full paths of the affected source file(s) and tag, branch, or commit SHA
- Step-by-step instructions or a minimal corpus/command reproducer
- Impact of the issue, including what an attacker controls

## Response Process and SLA

1. **Acknowledge** receipt within **48 hours**.
2. **Triage** within **14 days**: confirm the issue, assess severity, and
   agree on a disclosure timeline with the reporter.
3. **Fix** on a private advisory branch, with a regression test (and fuzz
   seed when input parsing is involved), passing `make verify`.
4. **Release** a patched version from a signed tag (`KEYS.asc`) and
   publish a GitHub Security Advisory (with a CVE where applicable) naming
   the fixed version.
5. **Disclose** in the release's Highlights, crediting the reporter unless
   anonymity is requested.

## Security Posture and Verification

- **Memory safety:** `unsafe_code = "forbid"` across all crate targets.
- **Path containment and escaping:** corpus paths, output filenames, HTML
  template substitutions, and `oxml` XML sitemap nodes are validated or
  escaped; see [`docs/ASSURANCE.md`](docs/ASSURANCE.md) for the threat
  model and CWE mapping.
- **Release verification:** signed tags, `SHA256SUMS`, CycloneDX SBOMs,
  and SLSA build-provenance attestations; see
  [`docs/VERIFY.md`](docs/VERIFY.md) and [`KEYS.asc`](KEYS.asc).

## Safe Harbour

We will not initiate legal action against researchers who discover and
report vulnerabilities in good faith in accordance with this policy,
avoid privacy violations or service disruption, and allow a reasonable
window to remediate before public disclosure.
