#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2024-2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
"""Hold dependencies to a committed baseline that may only shrink (AGENTS.md §11).

Counts four kinds across the repository:
  * cargo:   every registry or git package in Cargo.lock and fuzz/Cargo.lock
  * actions: every GitHub Action or reusable workflow referenced in .github/
  * images:  every container base image in Dockerfiles and .devcontainer/
  * tools:   every tool installed by CI, Makefile, GNUmakefile, or pre-commit

Fails if any counted item is absent from dependency-baseline.json, or if any
direct crate in Cargo.toml or fuzz/Cargo.toml has no row in
docs/DEPENDENCIES.md documenting why it exists.

Usage: python3 scripts/dependency_check.py [--init | --update]
"""

from __future__ import annotations

import json
import re
import sys
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BASELINE = ROOT / "dependency-baseline.json"
INVENTORY = ROOT / "docs" / "DEPENDENCIES.md"
DEP_TABLES = ("dependencies", "dev-dependencies", "build-dependencies")

USES = re.compile(r"^\s*(?:-\s*)?uses:\s*([^@\s#]+)", re.M)
FROM = re.compile(r"^\s*FROM\s+(?:--\S+\s+)*([^\s@:]+)", re.M)
STAGE = re.compile(r"^\s*FROM\s+.*\s+AS\s+(\S+)", re.M | re.I)
IMAGE = re.compile(r'"image"\s*:\s*"([^"@:]+)')
TOOL = re.compile(r"^\s*tool:\s*(.+)$", re.M)
CARGO_INSTALL = re.compile(r"cargo (?:install|binstall)\s+([^\n&;|]+)")
UVX = re.compile(r"uvx\s+(?:--with\s+\S+\s+)*([A-Za-z0-9_.-]+)")
UVX_WITH = re.compile(r"uvx\s+--with\s+([A-Za-z0-9_.-]+)")
NPX = re.compile(r"npx\s+(?:--yes\s+|-y\s+)?(@?[A-Za-z0-9_./-]+)")
HOOK_REPO = re.compile(r"^\s*-\s*repo:\s*(\S+)", re.M)
OPTS_WITH_ARG = {
    "--version",
    "--git",
    "--branch",
    "--tag",
    "--rev",
    "--path",
    "--root",
    "--target",
    "--features",
    "--bin",
}


def read(path: Path) -> str:
    return path.read_text(encoding="utf-8") if path.is_file() else ""


def unversioned(name: str) -> str:
    cleaned = name.strip().strip("'\"").split("==")[0]
    at = cleaned.find("@", 1)
    return cleaned[:at] if at > 0 else cleaned


def cargo_packages() -> set[str]:
    names: set[str] = set()
    for lock_path in (ROOT / "Cargo.lock", ROOT / "fuzz" / "Cargo.lock"):
        if lock_path.is_file():
            lock = tomllib.loads(read(lock_path))
            names.update(
                pkg["name"] for pkg in lock.get("package", []) if "source" in pkg
            )
    return names


def ci_files() -> list[Path]:
    return sorted((ROOT / ".github").rglob("*.y*ml"))


def actions() -> set[str]:
    refs: set[str] = set()
    for path in ci_files():
        refs.update(m for m in USES.findall(read(path)) if not m.startswith("./"))
    return refs


def images() -> set[str]:
    found: set[str] = set()
    for path in ROOT.rglob("*Dockerfile*"):
        if "target" in path.parts or "cloudcdn" in path.parts:
            continue
        text = read(path)
        stages = {s.lower() for s in STAGE.findall(text)} | {"scratch"}
        found.update(n for n in FROM.findall(text) if n.lower() not in stages)
    found.update(IMAGE.findall(read(ROOT / ".devcontainer" / "devcontainer.json")))
    return found


def parse_cargo_installs(text: str) -> set[str]:
    items: set[str] = set()
    for chunk in CARGO_INSTALL.findall(text):
        skip_next = False
        for token in chunk.split():
            if skip_next:
                skip_next = False
            elif token in OPTS_WITH_ARG:
                skip_next = True
            elif not token.startswith("-") and not token.startswith("$"):
                items.add(unversioned(token))
    return items


def tools() -> set[str]:
    found: set[str] = set()
    scan_paths = [
        *ci_files(),
        ROOT / "Makefile",
        ROOT / "GNUmakefile",
        ROOT / ".devcontainer" / "devcontainer.json",
    ]
    for path in scan_paths:
        text = read(path)
        for line in TOOL.findall(text):
            found.update(unversioned(t) for t in line.split(","))
        for pattern in (NPX, UVX, UVX_WITH):
            found.update(unversioned(t) for t in pattern.findall(text))
        found.update(parse_cargo_installs(text))
    for repo in HOOK_REPO.findall(read(ROOT / ".pre-commit-config.yaml")):
        if repo != "local":
            found.add(repo)
    return {t for t in found if t}


def current() -> dict[str, set[str]]:
    return {
        "cargo": cargo_packages(),
        "actions": actions(),
        "images": images(),
        "tools": tools(),
    }


def _table_crates(table: dict[str, object]) -> set[str]:
    found: set[str] = set()
    for key, spec in table.items():
        if isinstance(spec, dict) and "path" in spec and "version" not in spec:
            continue
        pkg = spec.get("package", key) if isinstance(spec, dict) else key
        if pkg != "wiserone":
            found.add(pkg)
    return found


def direct_crates() -> set[str]:
    names: set[str] = set()
    for manifest_path in (ROOT / "Cargo.toml", ROOT / "fuzz" / "Cargo.toml"):
        if not manifest_path.is_file():
            continue
        manifest = tomllib.loads(read(manifest_path))
        tables = [manifest.get(k, {}) for k in DEP_TABLES]
        for target in manifest.get("target", {}).values():
            tables.extend(target.get(k, {}) for k in DEP_TABLES)
        for table in tables:
            names.update(_table_crates(table))
    return names


def undocumented(direct: set[str]) -> list[str]:
    rows = set(re.findall(r"^\|\s*`([^`]+)`\s*\|", read(INVENTORY), re.M))
    return sorted(direct - rows)


def additions(now: dict[str, set[str]], base: dict[str, list[str]]) -> list[str]:
    return [
        f"{kind}: {name}"
        for kind in sorted(now)
        for name in sorted(now[kind] - set(base.get(kind, [])))
    ]


def write_baseline(now: dict[str, set[str]]) -> None:
    data = {k: sorted(v) for k, v in sorted(now.items())}
    BASELINE.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    counts = ", ".join(f"{k} {len(v)}" for k, v in data.items())
    print(f"[deps] baseline written: {counts}")


def report_failures(added: list[str], missing_docs: list[str], note: str) -> int:
    for line in added:
        print(f"[deps] FAIL new dependency not in baseline: {line}", file=sys.stderr)
    for name in missing_docs:
        print(
            f"[deps] FAIL direct dependency missing from docs/DEPENDENCIES.md: {name}",
            file=sys.stderr,
        )
    print(f"[deps] {note}", file=sys.stderr)
    return 1


def main(argv: list[str]) -> int:
    now = current()
    missing_docs = undocumented(direct_crates())
    if "--init" in argv and not BASELINE.exists():
        if missing_docs:
            return report_failures([], missing_docs, "Document all direct crates first.")
        write_baseline(now)
        return 0

    base = json.loads(read(BASELINE) or "{}")
    added = additions(now, base)
    if "--update" in argv:
        if added or missing_docs:
            return report_failures(
                added,
                missing_docs,
                "Refusing --update: only removals may be recorded automatically.",
            )
        write_baseline(now)
        return 0

    if added or missing_docs:
        return report_failures(
            added,
            missing_docs,
            "A new dependency needs explicit maintainer approval in docs/DEPENDENCIES.md (AGENTS.md §11).",
        )

    shrunk = sum(len(base.get(k, [])) - len(v) for k, v in now.items())
    counts = ", ".join(f"{k} {len(v)}" for k, v in sorted(now.items()))
    hint = f"; {shrunk} fewer than baseline, run --update" if shrunk > 0 else ""
    print(f"[deps] ok: dependencies within baseline ({counts}){hint}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
