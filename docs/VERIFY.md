<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Verifying a `wiserone` Release

Every tagged release on <https://github.com/sebastienrousseau/wiserone/releases>
is cut from a signed annotated Git tag and publishes:

- `wiserone-v<VERSION>-<TARGET>.tar.gz` archives across 20 targets (including static `musl` Linux builds)
- `wiserone-v<VERSION>-man-completions.tar.gz` (generated manpages and shell completions)
- `wiserone-v<VERSION>.cdx.json` (CycloneDX 1.5 SBOM)
- `wiserone-v<VERSION>*.jsonl` (SLSA in-toto build-provenance attestation bundle)
- `SHA256SUMS` (SHA-256 digests of every release asset)

## 1. Verify a signed Git tag

Release tags are signed with the maintainer's SSH key listed in
[`KEYS.asc`](../KEYS.asc). In a clone of the repository:

```bash
grep 'namespaces="git"' KEYS.asc > /tmp/wiserone_allowed_signers
git -c gpg.ssh.allowedSignersFile=/tmp/wiserone_allowed_signers verify-tag v0.0.22
```

A valid tag prints `Good "git" signature` with fingerprint
`SHA256:f6FG+guRNtT3R36oQFS4oWCx1d10nm+BoaIL3Tkh1r4`.

## 2. Verify SHA-256 checksums

Download `SHA256SUMS` alongside the release archive(s) and check:

```bash
shasum -a 256 -c --ignore-missing SHA256SUMS
```

Every downloaded archive must report `OK` and match the `## Checksums`
block on the GitHub release page.

## 3. Verify SLSA build provenance

Every release archive and CycloneDX SBOM is attested by GitHub Actions
(`.github/workflows/release.yml`) via `actions/attest-build-provenance`.
Verify online with the GitHub CLI:

```bash
gh attestation verify wiserone-v0.0.22-x86_64-unknown-linux-gnu.tar.gz \
  -R sebastienrousseau/wiserone
```

Or verify offline against the attached `.jsonl` provenance bundle from the
release page:

```bash
gh attestation verify wiserone-v0.0.22-x86_64-unknown-linux-gnu.tar.gz \
  -R sebastienrousseau/wiserone \
  --bundle "$(ls wiserone-v0.0.22.*.jsonl)"
```

## 4. Inspect the CycloneDX SBOM

Confirm the CycloneDX 1.5 dependency inventory with `jq`:

```bash
jq '.components[] | "\(.name) \(.version)"' wiserone-v0.0.22.cdx.json
```
