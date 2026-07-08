# Bootstrapping Test Infrastructure

Deep how-to for the **Bootstrap Tests** phase (SKILL.md Phase 3), which
runs only for no-tests workflows. Before deriving a test plan, establish
the test infrastructure: you cannot write tests without a framework,
runner, and conventions.

## Step 1: Select test framework

If the user specified a preference in Phase 1, use it. Otherwise, select
based on the stack:

| Stack | Recommended Framework | Rationale |
|-------|----------------------|-----------|
| TypeScript / ESM | vitest | Native ESM, fast, compatible with Jest API |
| TypeScript / CJS | jest + ts-jest | Mature ecosystem, wide adoption |
| JavaScript / Node | jest or vitest | Either works; match project's module system |
| JavaScript / Browser | vitest or jest + jsdom | DOM testing support |
| Python 3 | pytest | De facto standard, fixtures, parametrize |
| Python (Django) | pytest-django | Django integration with pytest |
| Go | testing (stdlib) | Built-in, no external dependency needed |
| Rust | cargo test (built-in) | Built-in test framework |
| Java / Spring | JUnit 5 + Mockito | Industry standard |
| Ruby / Rails | RSpec or Minitest | RSpec for BDD style; Minitest for minimal |
| C# / .NET | xUnit or NUnit | xUnit for modern .NET |
| Elixir | ExUnit (built-in) | Built-in test framework |

**Principle: Choose the most conventional option.** The goal is not the "best"
framework but the one the team (or a future developer) will expect.

## Step 2: Install and configure

1. **Add the framework as a dev dependency:**
   ```
   npm install --save-dev vitest          # Node/TS
   pip install pytest                     # Python
   # Go and Rust have built-in testing
   ```

2. **Create test config** (if the framework needs one):
   - `vitest.config.ts`, `jest.config.ts`, `pytest.ini`, etc.
   - Match the project's existing config patterns (TypeScript for TS projects,
     YAML if project uses YAML configs, etc.)

3. **Add test runner script** to the project manifest:
   ```json
   // package.json
   { "scripts": { "test": "vitest run" } }
   ```
   ```toml
   # pyproject.toml
   [tool.pytest.ini_options]
   testpaths = ["tests"]
   ```

4. **Create test directory** (if using separate directory convention):
   ```
   mkdir tests/          # or __tests__/ or test/
   ```

5. **Verify the framework works** by writing a trivial smoke test:
   ```typescript
   // tests/smoke.test.ts
   import { describe, it, expect } from 'vitest'

   describe('test infrastructure', () => {
     it('works', () => {
       expect(1 + 1).toBe(2)
     })
   })
   ```
   Run it. If it passes, infrastructure is ready. Delete or keep the smoke
   test as appropriate.

6. **(Strongly recommended) Add a thinnest-possible live integration
   test against the riskiest external boundary.** For a project that
   touches a database, write a hello-world round-trip against a real
   ephemeral instance (testcontainers, docker compose). For a project
   that touches an LLM, record a single-call cassette (VCR / pytest-
   recording) against the real provider. Cost: a few seconds per CI
   run. Benefit: every subsequent phase is built on a layer that has
   been proven to work against real infrastructure, not just a fake.

   This is *recommended*, not mandated, because some teams cannot
   easily provision a real test instance at bootstrap. If you defer it,
   put a `TODO(live-integration)` marker in `design.md` so the
   omission is visible.

## Step 3: Establish test conventions

Derive conventions from the project's CODE conventions:

| Code Convention | Test Convention |
|----------------|-----------------|
| Files in `src/module/foo.ts` | Tests in `src/module/foo.test.ts` (co-located) or `tests/module/foo.test.ts` (separate) |
| Functions use camelCase | Test names use camelCase: `it('createsUserWithEmail')` |
| Functions use snake_case | Test names use snake_case: `test_creates_user_with_email` |
| Modules organized by feature | Test directories mirror source directories |
| ES modules (import/export) | Tests use same import style |
| CommonJS (require) | Tests use same require style |

**Document the conventions** in design-delta.md (or design.md for greenfield)
so future tests stay consistent.

## Step 4: Write characterization tests (critical)

**Before changing any existing code**, write characterization tests that capture
the current behavior of the code you're about to modify. These are not tests
you want to pass — they are tests that document what the code ACTUALLY does,
so you can detect when your changes break something.

See [test-plan.md](test-plan.md) for the full characterization test method.

### What to characterize

Focus on the **affected area** identified in Phase 0:

1. **Public functions/methods** you'll call or modify: test their current
   inputs → outputs
2. **API endpoints** you'll change: test their current request → response
3. **Critical code paths** through the module: test the happy path and
   major error paths
4. **Integration points** between the module and its callers: test that
   callers get what they expect

### How many characterization tests

- **Enhancement**: Characterize the specific functions/endpoints you'll modify
  or call. Not the entire codebase — just the affected surface.
- **Refactor**: More extensive. Characterize ALL externally observable behavior
  of the code being refactored. This is your safety net.
- **Bugfix**: Characterize the behavior around the bug. The reproduction test
  IS a characterization test (it documents the current broken behavior).

### Characterization test naming

Use a distinct naming pattern so these are recognizable:

```
test_CHAR_[function]_[scenario]_[current_behavior]
```

Examples:
```python
def test_CHAR_create_user_with_valid_data_returns_user_object():
def test_CHAR_create_user_with_duplicate_email_raises_conflict():
def test_CHAR_get_user_nonexistent_returns_none():
```

### Run characterization tests

All characterization tests MUST pass against the UNCHANGED code. If a
characterization test fails, your test is wrong — fix the test, not the code.

**These characterization tests become your regression suite.** They replace
the "existing tests" that the standard brownfield workflow relies on.

## Deliverable: Test infrastructure ready

After this phase:
- Framework installed and configured
- Runner command works
- Test conventions documented
- Characterization tests pass against unchanged code
- You can now proceed to Phase 4 (Test Plan) with confidence
