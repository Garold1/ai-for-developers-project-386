# Project overview

This Hexlet learning project is a calendar-booking service. The planned backend
is Python, and TypeSpec is the source for the generated OpenAPI contract.

## Setup and checks

- Install the pinned tools with `mise install`.
- Run `mise run check` before finishing a change; CI runs the same command.
- Use `mise run fix` for safe autofixes.

## Repository rules

- Lint generated OpenAPI files under `openapi/` with Vacuum; never edit generated files by hand.
- `scripts/check_typespec_readiness.py` blocks TypeSpec sources until a vulnerability-free
  compiler/emitter and a CI generation-and-diff check are added.
- Do not disable lint rules to get a change through. A narrow exception needs a reason and human
  approval; security and risk exceptions also need a review date.
