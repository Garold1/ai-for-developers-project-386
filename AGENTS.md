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

## Git Commit Conventions

All commit messages MUST strictly follow the Conventional Commits specification.

### Format

### Commit Types (`type`)

- **`feat`**: A new feature (correlates with `MINOR` in SemVer).
- **`fix`**: A bug fix (correlates with `PATCH` in SemVer).
- **`docs`**: Documentation only changes.
- **`style`**: Changes that do not affect the meaning of the code (white-space, formatting, missing
  semi-colons, etc.).
- **`refactor`**: A code change that neither fixes a bug nor adds a feature.
- **`perf`**: A code change that improves performance.
- **`test`**: Adding missing tests or correcting existing tests.
- **`build`**: Changes that affect the build system or external dependencies (e.g., npm, cargo, pip,
  docker).
- **`ci`**: Changes to CI configuration files and scripts (e.g., GitHub Actions, GitLab CI).
- **`chore`**: Other changes that don't modify `src` or `test` files (e.g., updating `.gitignore`).
- **`revert`**: Reverts a previous commit.

### Scopes (`scope`, optional)

Use a noun describing the affected section of the codebase in parentheses when applicable:

- `auth` (e.g., `feat(auth): add OAuth2 login support`)
- `ui` (e.g., `fix(ui): resolve modal backdrop click issue`)
- `api`
- `core`
- `db`

### Rules & Style Guide

1. **Imperative mood**: Start the description with a verb in the imperative, present tense (e.g.,
   `add`, `fix`, `update`, NOT `added` or `adds`).
2. **Capitalization**: Do not capitalize the first letter of the description.
3. **Punctuation**: Do not add a period (`.`) at the end of the subject line.
4. **Length**: Keep the subject line concise, ideally under 72 characters.
5. **Body**: Use the body to explain *what* and *why* vs. *how*, wrapped at 72 characters.
6. **Breaking Changes**: Append `!` after the type/scope (e.g.,
   `feat(api)!: drop support for v1 endpoints`) and/or include a `BREAKING CHANGE:` footer.
