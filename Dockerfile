# SPDX-FileCopyrightText: 2024-2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Two-stage static container build for wiserone:
#   1. Compile a statically linked Linux musl binary with --locked.
#   2. Copy the binary, _layouts/, and quotes/ into a non-root distroless
#      static image with zero shell, package manager, or C runtime.

FROM rust:1.100-slim-bookworm@sha256:e7e97f5b70b6b2ddad4aa07a235d2cf56863618ea254483aebf9e93fbac6f3bc AS builder

WORKDIR /src

# hadolint ignore=DL3008
RUN apt-get update \
 && apt-get install -y --no-install-recommends musl-tools \
 && rm -rf /var/lib/apt/lists/*

COPY Cargo.toml Cargo.lock build.rs README.md CONTRIBUTING.md LICENSE-APACHE LICENSE-MIT ./
COPY _layouts/ ./_layouts/
COPY benches/ ./benches/
COPY examples/ ./examples/
COPY quotes/ ./quotes/
COPY src/ ./src/
COPY tests/ ./tests/

ARG SOURCE_DATE_EPOCH
ENV SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH:-0}
ENV RUSTFLAGS="--remap-path-prefix=/src=/build --remap-path-prefix=/usr/local/cargo=/cargo"

RUN set -eux; \
    arch="$(uname -m)"; \
    target="${arch}-unknown-linux-musl"; \
    rustup target add "$target"; \
    cargo build --locked --release --target "$target" --bin wiserone; \
    install -Dm755 "target/${target}/release/wiserone" /stage/usr/local/bin/wiserone; \
    mkdir -p /stage/workspace/docs/logs; \
    cp -R _layouts quotes /stage/workspace/

FROM gcr.io/distroless/static-debian12:nonroot@sha256:afa5c872c891853ca7fcf1f12c3edb23f7eeef36189728842dd51042ff57f7ab

LABEL org.opencontainers.image.title="wiserone" \
      org.opencontainers.image.description="Command-line tool and pure-Rust library rendering daily quotes to HTML with exact wiserone.com rotation parity" \
      org.opencontainers.image.source="https://github.com/sebastienrousseau/wiserone" \
      org.opencontainers.image.url="https://wiserone.com" \
      org.opencontainers.image.licenses="Apache-2.0 OR MIT"

WORKDIR /workspace

COPY --from=builder /stage/usr/local/bin/wiserone /usr/local/bin/wiserone
COPY --from=builder --chown=65532:65532 /stage/workspace /workspace

USER nonroot:nonroot
ENTRYPOINT ["/usr/local/bin/wiserone"]
CMD ["--help"]
