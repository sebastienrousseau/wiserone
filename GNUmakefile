# SPDX-FileCopyrightText: 2024-2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# GNUmakefile: the Unix install contract for the wiserone CLI.
#
#   make                          build the release binary and CLI assets
#   make test                     run the test suite (from Makefile)
#   make install                  install to $(DESTDIR)$(PREFIX)
#   make uninstall                remove what install put there
#
# PREFIX defaults to /usr/local and DESTDIR to empty, so
# `make DESTDIR=/tmp/stage install` stages an FHS tree for packaging.
# Manpages and shell completions are generated from the CLI definition
# at build time; nothing generated is committed.
#
# GNU make reads this file before Makefile; the include below keeps
# every development target (verify, lint, coverage, demo, ...) available.

.DEFAULT_GOAL := release

include Makefile

.PHONY: release
release: build assets ## Build release binary, manpages, and shell completions
