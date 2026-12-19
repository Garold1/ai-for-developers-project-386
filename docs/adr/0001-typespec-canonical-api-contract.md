# TypeSpec is the canonical API contract

The booking API is authored in TypeSpec, which emits OpenAPI 3.1; the Hey API TypeScript SDK is
generated from that emitted contract. FastAPI routes and models remain hand-written against it:
official TypeSpec has no FastAPI server emitter, and OpenAPI Generator's `python-fastapi` target is
beta scaffolding with schema and dependency limitations, not a production backend-generation
path.

## Consequences

- **Activation follows the API contract.** The contract is resolved in
  [the call-booking specification](../specs/call-booking.md) and authored in
  `typespec/main.tsp` under the configured `typespec/` project. The pinned toolchain and security
  constraints remain in [the readiness review](../security/typespec-readiness.md).
- **OpenAPI freshness is checked at the source boundary.** The TypeSpec OpenAPI 3.1 output stays
  under `openapi/typespec/`. `mise run typespec:check` compiles the source to a temporary directory
  and byte-compares the complete output tree with that reviewed baseline; it does not rewrite
  generated files. Update the baseline only with a reviewed source change, using
  `mise run typespec:generate`.
- **The SDK is derived from TypeSpec.** `frontend/openapi-ts.config.ts` consumes the generated
  OpenAPI artifact under `openapi/typespec/`. `api:generate-sdk` refreshes the TypeSpec output and
  SDK; the `generated-api-sdk` CI check runs `typespec:check`, generates the SDK from the checked-in
  artifact, and fails on a diff to the OpenAPI baseline or SDK. This keeps both artifacts
  reproducible from the canonical source.
- **FastAPI conformance remains manual.** Implement routes and models against the contract. When
  booking behavior is implemented, runtime contract tests should exercise FastAPI through HTTP and
  validate status, media type, response body, and behavioral rules from the
  [call-booking specification](../specs/call-booking.md). These tests complement—not replace—the
  generated-artifact freshness checks. They are not part of the API-contract documentation task.
- **The readiness boundary remains mandatory.** Keep TypeSpec compilation pinned, read-only,
  secret-free, and behind the existing CI gate. Review baseline updates and do not bypass the output
  diff.

## Considered options

- Generate FastAPI routes and models from TypeSpec: rejected because the official TypeSpec
  ecosystem has no FastAPI server emitter.
- Generate a FastAPI scaffold from OpenAPI: rejected because OpenAPI Generator's `python-fastapi`
  generator is beta, has relevant schema gaps, and emits scaffolding rather than the application's
  implementation.
- Keep FastAPI as the long-term API source: rejected because issue #2 requires TypeSpec to be the
  API source and generated OpenAPI/SDK artifacts to derive from it.
