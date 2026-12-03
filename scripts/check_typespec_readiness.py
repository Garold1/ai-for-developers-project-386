"""Prevent TypeSpec sources from bypassing the deferred compiler and API gate."""

from __future__ import annotations

import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
IGNORED_PARTS = {".git", ".venv", "node_modules", "tsp-output"}


def has_typespec_sources() -> bool:
    for _current, directories, files in os.walk(ROOT):
        directories[:] = [directory for directory in directories if directory not in IGNORED_PARTS]
        if any(filename.endswith(".tsp") for filename in files):
            return True
    return False


def main() -> int:
    if has_typespec_sources():
        print(
            "TypeSpec sources are blocked until a vulnerability-free compiler/emitter "
            "and a CI generate-and-diff gate are added.",
            file=sys.stderr,
        )
        return 1

    print("No TypeSpec sources yet; the compiler gate remains deferred.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
