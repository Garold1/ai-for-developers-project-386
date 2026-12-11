from __future__ import annotations

import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def test_readiness_command_compiles_and_diffs_smoke_spec() -> None:
    result = subprocess.run(
        ["mise", "run", "typespec:check"],
        cwd=ROOT,
        capture_output=True,
        check=False,
        text=True,
    )

    assert result.returncode == 0, result.stderr
    assert result.stdout.rstrip().endswith("TypeSpec smoke output matches the checked-in baseline.")
    assert not (ROOT / "typespec" / "main.tsp").exists()
