<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Packaging wiserone

Guidance for Linux, BSD, macOS, Nix, Homebrew, and container packagers
distributing `wiserone`. Everything below is backed by the repository and
verified in CI; open an issue if a distribution needs an adjustment.

## What there is to package

| Target | Ships | Notes |
| :--- | :--- | :--- |
| `wiserone` (binary) | `/usr/bin/wiserone` (or `$(PREFIX)/bin/wiserone`), section-1 manpages, bash/zsh/fish completions | Pure-Rust CLI (`#![forbid(unsafe_code)]`), no C/FFI runtime dependencies |
| `wiserone` (library) | Rust crate (`src/lib.rs`) | For distributions that package Cargo library crates (Debian `debcargo`, Fedora Rust SIG) |
| `Dockerfile` | Static `musl` binary on `gcr.io/distroless/static-debian12:nonroot` | Runs as `nonroot:nonroot` (`65532:65532`) with bundled `_layouts/` and `quotes/` under `/workspace` |

## License

`wiserone` is dual-licensed under **Apache-2.0 OR MIT**. Full license texts
live in [`LICENSE-APACHE`](../LICENSE-APACHE) and [`LICENSE-MIT`](../LICENSE-MIT)
at the repository root, and [`REUSE.toml`](../REUSE.toml) maps machine-readable
SPDX metadata across every tracked file (`reuse lint` runs in `make verify`).
The embedded FIGlet font (`src/figlet/standard.flf`) carries
[`LICENSES/LicenseRef-FIGlet-Standard.txt`](../LICENSES/LicenseRef-FIGlet-Standard.txt).
All third-party crate licenses are gated in CI by `cargo deny --locked check`
against [`deny.toml`](../deny.toml).

## Minimum toolchain

The minimum supported Rust version (MSRV) is **Rust 1.89.0**, enforced on
every push by the `🦀 MSRV (1.89.0)` CI job and across all documentation
sites by [`scripts/release_preflight.sh`](../scripts/release_preflight.sh)
(`--msrv`). Raising the MSRV is treated as a breaking change and recorded in
[`docs/POLICIES.md`](POLICIES.md) and [`CHANGELOG.md`](../CHANGELOG.md).

## Dependency model

- [`Cargo.lock`](../Cargo.lock) is committed and every CI job builds and tests
  with `--locked`.
- `wiserone` links zero custom C libraries (no OpenSSL, libcurl, or SQLite);
  only the target's standard C runtime (or static `musl`) is linked.
- [`docs/DEPENDENCIES.md`](DEPENDENCIES.md) inventories every direct dependency
  and [`dependency-baseline.json`](../dependency-baseline.json) prevents
  unapproved dependency growth.

## Building and testing offline (vendored dependencies)

The unit, integration, and doctest suites run offline without network access
(the live `wiserone.com` drift check lives separately in
`scripts/verify-corpus.sh` and is not invoked by `cargo test`):

```bash
# 1. Vendor crates once while network access is available
cargo vendor --locked vendor > .cargo-vendor.toml

# 2. Build the release binary and CLI assets completely offline
cargo build --frozen --offline --release --bin wiserone --config .cargo-vendor.toml
cargo run --frozen --offline --example gen_assets --config .cargo-vendor.toml -- target/assets

# 3. Run the offline test suite
cargo test --frozen --offline --workspace --all-features --config .cargo-vendor.toml
```

## Unix FHS install contract, manpages, and completions

[`GNUmakefile`](../GNUmakefile) implements the standard `PREFIX` (default
`/usr/local`) and `DESTDIR` staging contract, tested on a clean Linux runner
on every push:

```bash
make -f GNUmakefile PREFIX=/usr DESTDIR="$pkgdir" install
```

Manpages and shell completions are generated at build time from the `clap`
definition in [`src/cli.rs`](../src/cli.rs) via
[`examples/gen_assets.rs`](../examples/gen_assets.rs); no generated asset is
checked into git.

| Staged file | Installed path | Mode |
| :--- | :--- | :--- |
| `target/release/wiserone` | `$(DESTDIR)$(PREFIX)/bin/wiserone` | `0755` |
| `target/assets/man/wiserone*.1` | `$(DESTDIR)$(PREFIX)/share/man/man1/wiserone*.1` | `0644` |
| `target/assets/completions/wiserone.bash` | `$(DESTDIR)$(PREFIX)/share/bash-completion/completions/wiserone` | `0644` |
| `target/assets/completions/_wiserone` | `$(DESTDIR)$(PREFIX)/share/zsh/site-functions/_wiserone` | `0644` |
| `target/assets/completions/wiserone.fish` | `$(DESTDIR)$(PREFIX)/share/fish/vendor_completions.d/wiserone.fish` | `0644` |

PowerShell (`_wiserone.ps1`) and Elvish (`wiserone.elv`) completions are also
emitted under `target/assets/completions/` and shipped in every release's
`wiserone-v<VERSION>-man-completions.tar.gz` archive.

## Reproducibility

Source crate archives (`cargo package --locked --no-verify`) are verified
byte-for-byte reproducible in CI: `.github/workflows/ci.yml` packages the
repository from two distinct filesystem paths and compares the SHA-256
digests of the resulting `.crate` tarballs. [`Dockerfile`](../Dockerfile)
also sets `SOURCE_DATE_EPOCH` and `--remap-path-prefix` for deterministic
source path mapping.

## Verifying upstream releases

Every release is cut from an Ed25519-signed annotated tag `v<VERSION>`
(`wiserone v<VERSION>`), verified against [`KEYS.asc`](../KEYS.asc) at the
repository root, and ships `SHA256SUMS`, a CycloneDX SBOM, and a GitHub
Artifact Attestations SLSA provenance bundle. Follow [`docs/VERIFY.md`](VERIFY.md)
for step-by-step tag, checksum, and SLSA attestation verification.

## Recipes in this repository

Version fields across `pkg/` are checked against `Cargo.toml` by
[`scripts/release_preflight.sh`](../scripts/release_preflight.sh) so recipes
cannot drift across releases.

| Format | Path | Notes |
| :--- | :--- | :--- |
| Arch Linux (AUR) | [`pkg/aur/PKGBUILD`](../pkg/aur/PKGBUILD) | Offline `build()` and `check()` after `cargo fetch --locked` |
| Debian / Ubuntu | [`pkg/debian/control`](../pkg/debian/control), [`pkg/debian/rules`](../pkg/debian/rules) | `dh` rules delegating staging to `GNUmakefile` |
| Fedora / RHEL (RPM) | [`pkg/rpm/wiserone.spec`](../pkg/rpm/wiserone.spec) | `BuildRequires: rust >= 1.89.0`, installs binary, manpages, and completions |
| Homebrew | [`pkg/brew/wiserone.rb`](../pkg/brew/wiserone.rb) | Builds binary + `gen_assets`, bundles `_layouts` and `quotes` in `pkgshare` |
| Nix | [`pkg/nix/flake.nix`](../pkg/nix/flake.nix) | `buildRustPackage` with `Cargo.lock` and offline `gen_assets` hook |
| OCI Container | [`Dockerfile`](../Dockerfile) | Digest-pinned `rust` musl build to `gcr.io/distroless/static-debian12:nonroot`, smoke-tested in CI |

## Distribution tracking

[Repology](https://repology.org/project/wiserone/versions) tracks downstream
distribution packages as submissions land; `README.md` will add a Repology
badge once two or more distributions carry `wiserone`.
