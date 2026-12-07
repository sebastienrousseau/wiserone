#!/bin/bash
# SPDX-FileCopyrightText: 2024-2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Builds the cargo-fuzz targets in fuzz/ for ClusterFuzzLite
# (AGENTS.md section 6.1). Each target ships its committed seeds and
# regression inputs as <target>_seed_corpus.zip.
set -euo pipefail
cd "${SRC:?}/wiserone"
: "${OUT:?}"

(cd fuzz && cargo fuzz build -O)

triple="$(rustc -vV | sed -n 's/^host: //p')"
built=0
while read -r target; do
  cp "fuzz/target/${triple}/release/${target}" "${OUT}/"
  built=$((built + 1))
  seeds="$(mktemp -d)"
  n=0
  while read -r seed; do
    n=$((n + 1))
    cp "$seed" "${seeds}/seed-${n}"
  done < <(scripts/fuzz_seeds.sh "$target")
  if [[ $n -gt 0 ]]; then
    (cd "$seeds" && zip -q "${OUT}/${target}_seed_corpus.zip" ./*)
  fi
  rm -rf "$seeds"
  echo "${target}: built, ${n} seed(s)"
done < <(scripts/fuzz_seeds.sh)

if [[ $built -eq 0 ]]; then
  echo "error: no fuzz targets found in fuzz/Cargo.toml" >&2
  exit 1
fi
