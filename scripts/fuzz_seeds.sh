#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2024-2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Lists fuzz targets from fuzz/Cargo.toml (with no arguments) or every
# committed seed and regression input for a named target (AGENTS.md 6.1).
set -euo pipefail
cd "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

targets() {
  awk '/^\[\[bin\]\]/ { bin = 1; next }
       bin && /^name *=/ { gsub(/^name *= *"|"$/, ""); print; bin = 0 }' \
    fuzz/Cargo.toml
}

if [[ $# -eq 0 ]]; then
  targets
  exit 0
fi

for dir in "fuzz/seeds/$1" "fuzz/regressions/$1"; do
  if [[ -d "$dir" ]]; then
    find "$dir" -type f ! -name '.DS_Store' | LC_ALL=C sort
  fi
done
