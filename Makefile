# Wiserone Development Makefile
# Enforces same quality standards as CI pipeline

.PHONY: help check fmt fmt-check lint test coverage security docs bench clean all ci-local install-tools assets complexity deps-check fuzz-replay verify corpus-live demo install uninstall

# Default target
all: check fmt-check lint test coverage security docs bench

# Help target
help: ## Show this help message
	@echo "🛠️  Wiserone Development Commands"
	@echo ""
	@echo "Quality Gates (CI Enforcement):"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'
	@echo ""
	@echo "⚡ Use 'make ci-local' to run all CI checks locally"

# Environment setup
install-tools: ## Install required development tools
	@echo "🔧 Installing development tools..."
	@rustup component add rustfmt clippy llvm-tools-preview
	@cargo install cargo-tarpaulin cargo-audit cargo-deny --locked
	@echo "✅ Development tools installed"

# Formatting
fmt: ## Format code using rustfmt
	@echo "🎨 Formatting code..."
	@cargo fmt --all
	@echo "✅ Code formatted"

fmt-check: ## Check code formatting (CI enforcement)
	@echo "🔍 Checking code formatting..."
	@cargo fmt --all -- --check
	@echo "✅ Code formatting is correct"

# Type checking
check: ## Run type checking
	@echo "🔧 Type checking..."
	@cargo check --locked --workspace --all-targets --all-features
	@echo "✅ Type checking passed"

# Linting with zero-warning policy
lint: ## Run clippy lints (zero-warning policy)
	@echo "🔍 Running clippy lints (zero-warning policy)..."
	@RUSTFLAGS="-Dwarnings" cargo clippy --locked --workspace --all-targets --all-features --no-deps -- -D warnings
	@echo "✅ No linting issues found"

# Testing
test: ## Run test suite
	@echo "🧪 Running test suite..."
	@RUSTFLAGS="-Dwarnings" cargo test --locked --workspace --all-features --verbose
	@echo "✅ All tests passed"

# Coverage with 92% floor
coverage: ## Run tests with coverage (92% floor, as CI and docs/POLICIES.md)
	@echo "📊 Running coverage analysis (92% floor)..."
	@cargo tarpaulin --locked --workspace --all-features --follow-exec --exclude-files '*macros.rs' --out Html --output-dir coverage/ --fail-under 92 --verbose --timeout 300
	@echo "✅ Coverage floor met (92%)"
	@echo "📄 Coverage report: coverage/tarpaulin-report.html"

# Security scanning
CARGO_AUDIT_FLAGS ?=
CARGO_DENY_FLAGS ?=
CARGO_DENY_TARGETS ?=

security: ## Run security audits (NO || true allowed)
	@echo "🛡️ Running security audits..."
	@echo "  🔍 Vulnerability scan..."
	@cargo audit $(CARGO_AUDIT_FLAGS)
	@echo "  🔍 Fuzz lockfile vulnerability scan..."
	@cargo audit $(CARGO_AUDIT_FLAGS) -f fuzz/Cargo.lock
	@echo "  🏛️ License compliance..."
	@cargo deny $(CARGO_DENY_FLAGS) --locked check $(CARGO_DENY_TARGETS)
	@echo "  🧪 Fuzz crate license compliance..."
	@CARGO_DENY_FLAGS="$(CARGO_DENY_FLAGS)" CARGO_DENY_TARGETS="$(CARGO_DENY_TARGETS)" scripts/check_fuzz_deny.sh
	@echo "✅ Security audits passed"

# Documentation
docs: ## Generate and test documentation
	@echo "📚 Generating documentation..."
	@RUSTDOCFLAGS="-Dwarnings" cargo doc --locked --workspace --all-features --no-deps --document-private-items
	@python3 scripts/docs_seo.py target/doc https://docs.wiserone.com
	@python3 scripts/docs_seo.py --check target/doc https://docs.wiserone.com
	@echo "  🧪 Testing doc examples..."
	@cargo test --locked --doc --workspace --all-features
	@echo "✅ Documentation generated and tested"

# Benchmarks
bench: ## Run performance benchmarks
	@echo "📊 Running benchmarks..."
	@cargo bench --locked --workspace --all-features
	@echo "✅ Benchmarks completed"

# Build release
build: ## Build release version
	@echo "🏗️ Building release..."
	@RUSTFLAGS="-Dwarnings" cargo build --locked --release --workspace --all-features
	@echo "✅ Release build completed"

# Clean artifacts
clean: ## Clean build artifacts
	@echo "🧹 Cleaning build artifacts..."
	@cargo clean
	@rm -rf coverage/
	@echo "✅ Clean completed"

# Full CI simulation locally
ci-local: install-tools clean ## Run full CI pipeline locally
	@echo "🚀 Running full CI pipeline locally..."
	@echo ""
	@echo "=========================================="
	@echo "🔍 Stage 1: Pre-flight Checks"
	@echo "=========================================="
	@$(MAKE) fmt-check
	@$(MAKE) lint
	@$(MAKE) check
	@echo ""
	@echo "=========================================="
	@echo "🧪 Stage 2: Test Suite"
	@echo "=========================================="
	@$(MAKE) test
	@echo ""
	@echo "=========================================="
	@echo "📊 Stage 3: Coverage Analysis"
	@echo "=========================================="
	@$(MAKE) coverage
	@echo ""
	@echo "=========================================="
	@echo "🛡️ Stage 4: Security Audit"
	@echo "=========================================="
	@$(MAKE) security
	@echo ""
	@echo "=========================================="
	@echo "📚 Stage 5: Documentation"
	@echo "=========================================="
	@$(MAKE) docs
	@echo ""
	@echo "=========================================="
	@echo "📊 Stage 6: Benchmarks"
	@echo "=========================================="
	@$(MAKE) bench
	@echo ""
	@echo "🎉 All CI checks passed locally!"
	@echo "✅ Ready for pull request"

# Development workflow targets
dev-setup: install-tools ## Setup development environment
	@echo "🏗️ Setting up development environment..."
	@rustup toolchain install stable nightly
	@rustup default stable
	@$(MAKE) check
	@echo "✅ Development environment ready"

quick-check: fmt-check lint check ## Quick pre-commit checks
	@echo "⚡ Quick pre-commit checks completed"

# Nightly tools testing
test-nightly: ## Test with nightly compiler
	@echo "🌙 Testing with nightly compiler..."
	@cargo +nightly test --workspace --all-features
	@echo "✅ Nightly tests passed"

# Utility targets
version: ## Show current version
	@echo "📦 Current version: $(shell grep '^version' Cargo.toml | head -n1 | cut -d'"' -f2)"

deps-update: ## Update dependencies (dry run)
	@echo "🔄 Checking for dependency updates..."
	@cargo update --dry-run

# Container testing (if Docker available)
test-docker: ## Test in clean container environment
	@if command -v docker >/dev/null 2>&1; then \
		echo "🐳 Testing in Docker container..."; \
		docker run --rm -v $(PWD):/workspace -w /workspace rust:latest bash -c "cargo test --workspace --all-features"; \
		echo "✅ Docker tests passed"; \
	else \
		echo "⚠️ Docker not available, skipping container test"; \
	fi

# IDE integration helpers
vscode-setup: ## Setup VS Code settings for project
	@mkdir -p .vscode
	@echo '{"rust-analyzer.check.command": "clippy", "rust-analyzer.check.allTargets": false}' > .vscode/settings.json
	@echo "✅ VS Code settings configured"

# Performance profiling
profile: ## Run performance profiling
	@echo "⚡ Running performance profiling..."
	@cargo build --release --workspace
	@echo "Use tools like 'perf', 'valgrind', or 'cargo flamegraph' for detailed profiling"

# Show project stats
stats: ## Show project statistics
	@echo "📊 Project Statistics:"
	@echo "  Lines of code: $(shell find src tests -name '*.rs' -exec cat {} \; | wc -l)"
	@echo "  Rust files: $(shell find src tests -name '*.rs' | wc -l)"
	@echo "  Dependencies: $(shell grep -c '=' Cargo.toml | head -1)"
	@echo "  Test files: $(shell find tests -name '*.rs' | wc -l)"

# Generated manpages and shell completions (not committed)
assets: ## Generate manpages and shell completions into target/assets
	@cargo run --locked --quiet --example gen_assets -- target/assets

# Per-function complexity ceilings against complexity-baseline.json
complexity: ## Check per-function complexity ceilings (needs rust-code-analysis-cli)
	@python3 scripts/complexity_check.py

# Dependency baseline ratchet against dependency-baseline.json
deps-check: ## Check dependencies against dependency-baseline.json and docs/DEPENDENCIES.md
	@python3 scripts/dependency_check.py

# Stable-Rust replay of committed fuzz seeds and regressions
fuzz-replay: ## Replay committed fuzz seeds on stable Rust
	@scripts/fuzz_replay.sh

# Live corpus check against wiserone.com (requires network)
corpus-live: ## Verify quotes/quotes.json against live wiserone.com/quotes.json
	@./scripts/verify-corpus.sh

# Render .github/demo.gif from .github/demo.tape with VHS
demo: build ## Render .github/demo.gif from .github/demo.tape (needs vhs)
	@vhs .github/demo.tape

# Single authoritative verification gate (AGENTS.md §2)
verify: fmt-check lint check test docs security complexity deps-check fuzz-replay ## Run every local quality, security, and template gate
	@python3 scripts/validate_readme.py
	@python3 scripts/release_notes.py --check
	@scripts/release_preflight.sh --msrv
	@scripts/release_preflight.sh --versions
	@shellcheck scripts/*.sh .clusterfuzzlite/build.sh
	@codespell
	@if command -v lychee >/dev/null 2>&1; then lychee --offline --no-progress --include-fragments './**/*.md' --exclude-path target --exclude-path cloudcdn; fi
	@if command -v reuse >/dev/null 2>&1; then reuse lint; fi
	@rm -rf /tmp/wiserone-verify-stage
	@$(MAKE) --no-print-directory DESTDIR=/tmp/wiserone-verify-stage install
	@/tmp/wiserone-verify-stage$(PREFIX)/bin/wiserone --version >/dev/null
	@$(MAKE) --no-print-directory DESTDIR=/tmp/wiserone-verify-stage uninstall
	@rm -rf /tmp/wiserone-verify-stage
	@echo "✅ All verification gates passed"

# Unix install contract: honours PREFIX (default /usr/local) and DESTDIR.
PREFIX ?= /usr/local
BINDIR := $(DESTDIR)$(PREFIX)/bin
MANDIR := $(DESTDIR)$(PREFIX)/share/man/man1
BASHDIR := $(DESTDIR)$(PREFIX)/share/bash-completion/completions
ZSHDIR := $(DESTDIR)$(PREFIX)/share/zsh/site-functions
FISHDIR := $(DESTDIR)$(PREFIX)/share/fish/vendor_completions.d

install: assets ## Install binary, manpages and completions (PREFIX, DESTDIR)
	@cargo build --locked --release --quiet
	@install -d "$(BINDIR)" "$(MANDIR)" "$(BASHDIR)" "$(ZSHDIR)" "$(FISHDIR)"
	@install -m 755 target/release/wiserone "$(BINDIR)/wiserone"
	@install -m 644 target/assets/man/*.1 "$(MANDIR)/"
	@install -m 644 target/assets/completions/wiserone.bash "$(BASHDIR)/wiserone"
	@install -m 644 target/assets/completions/_wiserone "$(ZSHDIR)/_wiserone"
	@install -m 644 target/assets/completions/wiserone.fish "$(FISHDIR)/wiserone.fish"
	@echo "installed wiserone into $(DESTDIR)$(PREFIX)"

uninstall: ## Remove what `make install` installed (PREFIX, DESTDIR)
	@rm -f "$(BINDIR)/wiserone" "$(MANDIR)"/wiserone*.1 \
		"$(BASHDIR)/wiserone" "$(ZSHDIR)/_wiserone" "$(FISHDIR)/wiserone.fish"
	@echo "removed wiserone from $(DESTDIR)$(PREFIX)"
