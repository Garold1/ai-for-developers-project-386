# TypeSpec is the canonical API contract

The booking API is authored in TypeSpec, which emits OpenAPI 3.1; the Hey API TypeScript SDK is
generated from that emitted contract. FastAPI routes and models remain hand-written against it:
official TypeSpec has no FastAPI server emitter, and OpenAPI Generator's `python-fastapi` target is
beta scaffolding with schema and dependency limitations, not a production backend-generation
path.

## Consequences

- **Activation follows the API contract.** This decision does not add a TypeSpec source. After
  issue #4 resolves the API contract, add `typespec/main.tsp` under the configured `typespec/`
  project. Until then, FastAPI's exporter and the current SDK task remain the transitional
  pipeline. Keep the pinned toolchain and security constraints in
  [the readiness review](../security/typespec-readiness.md).
- **OpenAPI freshness is checked at the source boundary.** The TypeSpec OpenAPI 3.1 output stays
  under `openapi/typespec/`. `mise run typespec:check` compiles the source to a temporary directory
  and byte-compares the complete output tree with that reviewed baseline; it does not rewrite
  generated files. Update the baseline only with a reviewed source change, using
  `mise run typespec:generate`.
- **The SDK is derived from TypeSpec.** Before treating the source as active, point
  `frontend/openapi-ts.config.ts` at the generated OpenAPI artifact under `openapi/typespec/`, and
  change `api:generate-sdk` and the `generated-api-sdk` CI check so they stop exporting FastAPI's
  schema as the SDK input. Local generation refreshes the TypeSpec output and SDK; CI runs
  `typespec:check`, generates the SDK from the checked-in TypeSpec output, and fails on a diff to
  the generated OpenAPI baseline or SDK. This keeps both artifacts reproducible from the canonical
  source.
- **FastAPI conformance is checked at runtime.** Implement routes and models manually. Runtime
  contract tests exercise FastAPI through its HTTP interface using cases defined by issue #4, then
  validate actual status, media type, and response body against the matching operation and response
  in TypeSpec-generated OpenAPI. Tests also cover behavioral rules that OpenAPI cannot express,
  using cases from issue #4. These tests complement—not replace—the generated-artifact freshness
  checks.
- **The readiness boundary remains mandatory.** Keep TypeSpec compilation pinned, read-only,
  secret-free, and behind the existing CI gate; do not add a `.tsp` source before issue #4 is
  resolved or bypass the output diff.

## Considered options

- Generate FastAPI routes and models from TypeSpec: rejected because the official TypeSpec
  ecosystem has no FastAPI server emitter.
- Generate a FastAPI scaffold from OpenAPI: rejected because OpenAPI Generator's `python-fastapi`
  generator is beta, has relevant schema gaps, and emits scaffolding rather than the application's
  implementation.
- Keep FastAPI as the long-term API source: rejected because issue #2 requires TypeSpec to be the
  API source and generated OpenAPI/SDK artifacts to derive from it.
