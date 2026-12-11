"""Compile TypeSpec with the audited toolchain and diff generated OpenAPI."""

from __future__ import annotations

import difflib
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TYPESPEC_ROOT = ROOT / "typespec"
COMPILER = TYPESPEC_ROOT / "node_modules" / "@typespec" / "compiler" / "cmd" / "tsp.js"
COMPILE_TIMEOUT_SECONDS = 120
SMOKE_BASELINE = ROOT / "tests" / "fixtures" / "typespec-readiness"
PROJECT_BASELINE = ROOT / "openapi" / "typespec"
IGNORED_PARTS = {".git", ".venv", "node_modules", "tsp-output"}
PINNED_PACKAGES = {
    "@typespec/asset-emitter": "0.79.3",
    "@typespec/compiler": "1.19.0",
    "@typespec/http": "1.19.0",
    "@typespec/openapi": "1.19.0",
    "@typespec/openapi3": "1.19.0",
}
SMOKE_SOURCE = """\
import "@typespec/http";

using TypeSpec.Http;

@service(#{ title: "TypeSpec readiness smoke test" })
namespace ReadinessSmoke;

model HealthResponse {
  status: "ok";
}

@route("/health")
@get
op getHealth(): HealthResponse;
"""
SMOKE_CONFIG = """\
kind: project
entrypoint: main.tsp
warn-as-error: true
emit:
  - "@typespec/openapi3"
options:
  "@typespec/openapi3":
    emitter-output-dir: "__GENERATED_OUTPUT__"
    file-type: yaml
    openapi-versions:
      - 3.1.0
    output-file: openapi.yaml
"""


def typespec_sources() -> list[Path]:
    sources: list[Path] = []
    for _current, directories, files in os.walk(ROOT):
        directories[:] = [directory for directory in directories if directory not in IGNORED_PARTS]
        current = Path(_current)
        if current == TYPESPEC_ROOT:
            directories[:] = [
                directory for directory in directories if not directory.startswith(".readiness-")
            ]
        sources.extend(current / filename for filename in files if filename.endswith(".tsp"))
    return sources


def check_installed_versions() -> bool:
    for package, expected in PINNED_PACKAGES.items():
        manifest = TYPESPEC_ROOT / "node_modules" / package / "package.json"
        try:
            installed = json.loads(manifest.read_text(encoding="utf-8"))["version"]
        except (OSError, KeyError, json.JSONDecodeError):
            installed = "missing"
        if installed != expected:
            print(
                f"Expected locked {package}@{expected}, found {installed}. "
                "Run `mise run install:typespec`.",
                file=sys.stderr,
            )
            return False
    return True


def compile_project(project: Path, output: Path, *, override_output: bool) -> bool:
    node = shutil.which("node")
    if node is None or not COMPILER.is_file():
        print(
            "The locked TypeSpec toolchain is missing; run `mise run install:typespec` first.",
            file=sys.stderr,
        )
        return False
    if not check_installed_versions():
        return False

    command = [node, str(COMPILER), "compile", str(project), "--pretty=false"]
    if override_output:
        command.extend(
            [
                "--option",
                f"@typespec/openapi3.emitter-output-dir={output}",
            ]
        )
    try:
        result = subprocess.run(
            command,
            cwd=project,
            capture_output=True,
            check=False,
            text=True,
            timeout=COMPILE_TIMEOUT_SECONDS,
        )
    except subprocess.TimeoutExpired:
        print(
            f"TypeSpec compilation exceeded {COMPILE_TIMEOUT_SECONDS} seconds.",
            file=sys.stderr,
        )
        return False
    if result.returncode:
        print(result.stdout, end="", file=sys.stderr)
        print(result.stderr, end="", file=sys.stderr)
        return False
    return True


def files_below(directory: Path) -> dict[Path, bytes]:
    if not directory.is_dir():
        return {}
    return {
        path.relative_to(directory): path.read_bytes()
        for path in directory.rglob("*")
        if path.is_file()
    }


def matches_baseline(actual: Path, expected: Path) -> bool:
    actual_files = files_below(actual)
    expected_files = files_below(expected)
    if not actual_files:
        print("TypeSpec emitter produced no files.", file=sys.stderr)
        return False
    if actual_files.keys() == expected_files.keys() and all(
        actual_files[path] == expected_files[path] for path in actual_files
    ):
        return True

    print(f"Generated TypeSpec output differs from {expected.relative_to(ROOT)}:", file=sys.stderr)
    for path in sorted(actual_files.keys() | expected_files.keys()):
        actual_content = actual_files.get(path)
        expected_content = expected_files.get(path)
        if actual_content == expected_content:
            continue
        if expected_content is None:
            print(f"  untracked generated file: {path}", file=sys.stderr)
            continue
        if actual_content is None:
            print(f"  missing generated file: {path}", file=sys.stderr)
            continue
        diff = difflib.unified_diff(
            expected_content.decode("utf-8").splitlines(keepends=True),
            actual_content.decode("utf-8").splitlines(keepends=True),
            fromfile=f"expected/{path}",
            tofile=f"generated/{path}",
        )
        print("".join(diff), end="", file=sys.stderr)
    return False


def compile_smoke(output: Path) -> bool:
    with tempfile.TemporaryDirectory(prefix=".readiness-", dir=TYPESPEC_ROOT) as temporary:
        project = Path(temporary)
        (project / "main.tsp").write_text(SMOKE_SOURCE, encoding="utf-8")
        smoke_config = SMOKE_CONFIG.replace("__GENERATED_OUTPUT__", output.as_posix())
        (project / "tspconfig.yaml").write_text(smoke_config, encoding="utf-8")
        return compile_project(project, output, override_output=False)


def main() -> int:
    sources = typespec_sources()
    project_source = TYPESPEC_ROOT / "main.tsp"
    unexpected_sources = [source for source in sources if TYPESPEC_ROOT not in source.parents]
    if unexpected_sources:
        paths = "\n".join(f"  {source.relative_to(ROOT)}" for source in unexpected_sources)
        print(f"TypeSpec sources must stay under typespec/:\n{paths}", file=sys.stderr)
        return 1

    with tempfile.TemporaryDirectory(prefix="typespec-output-") as temporary:
        output = Path(temporary) / "generated"
        if project_source.is_file():
            if not compile_project(TYPESPEC_ROOT, output, override_output=True):
                return 1
            if not matches_baseline(output, PROJECT_BASELINE):
                return 1
            print("TypeSpec project output matches the checked-in baseline.")
            return 0

        if sources:
            print("TypeSpec sources exist without typespec/main.tsp.", file=sys.stderr)
            return 1
        if not compile_smoke(output):
            return 1

        if not matches_baseline(output, SMOKE_BASELINE):
            return 1

    print("TypeSpec smoke output matches the checked-in baseline.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
