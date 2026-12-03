"""Export the FastAPI OpenAPI schema used by the generated frontend SDK."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from src.main import app

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "openapi" / "openapi.json"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--check",
        action="store_true",
        help="fail if the checked-in OpenAPI document is out of date",
    )
    args = parser.parse_args()

    schema = f"{json.dumps(app.openapi(), ensure_ascii=False, indent=2)}\n"
    if args.check:
        if not OUTPUT.is_file() or OUTPUT.read_text(encoding="utf-8") != schema:
            print(
                "OpenAPI document is missing or out of date; run `mise run api:openapi`.",
                file=sys.stderr,
            )
            return 1
        return 0

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(schema, encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
