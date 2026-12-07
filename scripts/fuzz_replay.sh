#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2024-2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Replays every committed fuzz seed and regression input through its
# target (AGENTS.md section 6.1), without cargo-fuzz or a nightly
# compiler: libfuzzer-sys builds on stable, and a libFuzzer binary
# passed file paths runs each input once and exits.
set -euo pipefail
cd "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cargo build --manifest-path fuzz/Cargo.toml --release --locked --quiet

log="$(mktemp)"
trap 'rm -f "$log"' EXIT
status=0
while read -r target; do
  seeds=()
  while read -r seed; do
    seeds+=("$seed")
  done < <(scripts/fuzz_seeds.sh "$target")
  if [[ ${#seeds[@]} -eq 0 ]]; then
    echo "${target}: no committed seeds"
    continue
  fi
  if "fuzz/target/release/${target}" "${seeds[@]}" > "$log" 2>&1; then
    echo "${target}: ${#seeds[@]} input(s) replayed"
  else
    echo "${target}: FAILED"
    tail -20 "$log"
    status=1
  fi
done < <(scripts/fuzz_seeds.sh)
exit "$status"
