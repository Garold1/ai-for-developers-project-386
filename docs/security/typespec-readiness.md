# TypeSpec Toolchain Readiness Review

**Review date:** 2026-12-11

**Status:** Approved; the booking API source is active and uses the reviewed OpenAPI emitter gate.

## Selected toolchain

| Component | Exact version | Purpose |
| --- | --- | --- |
| Node.js | 22.23.5, pinned by `mise.lock` | Runtime for TypeSpec |
| `@typespec/compiler` | 1.19.0 | TypeSpec compiler and CLI |
| `@typespec/http` | 1.19.0 | HTTP protocol binding required by the emitter |
| `@typespec/openapi` | 1.19.0 | OpenAPI concepts required by the emitter |
| `@typespec/openapi3` | 1.19.0 | Emits OpenAPI 3 documents |
| `@typespec/asset-emitter` | 0.79.3 (transitive, lockfile-pinned) | Shared output-file handling |

These are exact direct dependency pins in `typespec/package.json`; `typespec/package-lock.json`
locks the complete npm dependency graph and package integrity hashes. The compiler and emitter
require Node.js 22 or later. Installation disables npm lifecycle scripts via `typespec/.npmrc`
and `npm ci --ignore-scripts`.

The selected emitter produces OpenAPI documents. It does not generate FastAPI routes or a Python
server. [ADR-0001](../adr/0001-typespec-canonical-api-contract.md) selects TypeSpec as the canonical
API source, with generated OpenAPI 3.1 and SDK artifacts. The booking API is authored in
[`typespec/main.tsp`](../../typespec/main.tsp); FastAPI remains a manual implementation of that
contract. The readiness gate remains required for every source and baseline change.

## Security finding and disposition

GitHub advisory [GHSA-2q42-4q24-7rgv](https://github.com/advisories/GHSA-2q42-4q24-7rgv) reports
that TypeSpec compiler / OpenAPI3 releases through 1.15.0 could allow a declarative spec value to
escape the configured emitter output directory and overwrite an OpenAPI YAML/JSON file elsewhere.
The advisory lists 1.16.0 as the first patched release. TypeSpec PR
[#11777](https://github.com/microsoft/typespec/pull/11777) implements path-segment sanitization;
the TypeSpec 1.16.0 release notes identify the compiler and OpenAPI3 fixes. The selected 1.19.0
packages are newer than that fixed release.

The full pinned lockfile was scanned on the review date:

- `npm audit --audit-level=moderate`: **0 vulnerabilities**.
- OSV-Scanner 2.7.1 on `typespec/package-lock.json`: **77 packages, no issues found**.
- The lockfile resolves TypeSpec compiler and OpenAPI3 to 1.19.0; no vulnerability exception or
  scanner suppression was added. The transitive `@typespec/asset-emitter` resolves to 0.79.3.

This is a dependency and known-advisory review, not a claim that the compiler/emitter has no
undiscovered defects. TypeSpec can load local TypeScript/JavaScript decorator modules; compiling
such code executes it in the Node process. Therefore the CI job that compiles TypeSpec must remain
read-only, receive no application secrets, use only the committed lockfile, and run in the hosted
ephemeral runner. The existing quality workflow has `contents: read` and checkout credentials are
not persisted.

## CI generation-and-diff gate

`mise run typespec:check` invokes `scripts/check_typespec_readiness.py`. It compiles
`typespec/main.tsp` into a temporary directory and compares every generated file with the tracked
`openapi/typespec/` baseline. Missing, extra, or changed files fail the check. The baseline must be
updated and reviewed with the source change; the check itself never rewrites generated files. The
separate inline smoke fixture remains available for readiness checks when no project source exists.
Generated TypeSpec YAML and SDK files use LF via `.gitattributes`, keeping their byte comparisons
stable when Git's `core.autocrlf` is enabled on Windows.

For an intentional baseline update, `mise run typespec:generate` writes to `openapi/typespec/`;
review and commit those generated files with the source change, then run `mise run typespec:check`.
The generation task is not used by CI. The Hey API SDK consumes this checked-in OpenAPI artifact;
the CI `generated-api-sdk` check generates the SDK and fails on a diff to either artifact.

The check is part of `mise run check`, which is the CI quality gate. `typespec/package-lock.json` is
also scanned by OSV-Scanner in CI. Do not bypass these checks or add TypeSpec sources without the
generated-output review.

## Evidence

- [TypeSpec 1.19.0 release](https://github.com/microsoft/typespec/releases/tag/typespec-stable%401.19.0)
- [TypeSpec OpenAPI3 emitter usage and output options](https://typespec.io/docs/emitters/openapi3/reference/emitter/)
- [GHSA-2q42-4q24-7rgv](https://github.com/advisories/GHSA-2q42-4q24-7rgv)
- [Path-containment fix, TypeSpec PR #11777](https://github.com/microsoft/typespec/pull/11777)
- [TypeSpec 1.16.0 release notes for the fix](https://github.com/microsoft/typespec/releases/tag/typespec-stable%401.16.0)
- [npm metadata for the compiler](https://registry.npmjs.org/%40typespec%2fcompiler/1.19.0)
- [npm metadata for the OpenAPI3 emitter](https://registry.npmjs.org/%40typespec%2fopenapi3/1.19.0)
- [npm metadata for the locked asset emitter](https://registry.npmjs.org/%40typespec%2fasset-emitter/0.79.3)
