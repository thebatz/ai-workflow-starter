---
name: add-feature-with-tdd
description: Implement any new feature or bugfix using strict test-driven development. Use when adding functionality, fixing a bug, or refactoring with safety.
when: User says "add a feature", "implement", "fix this bug", or any change to behavior that should be verified
---

# Add feature with TDD

## When to use

Any non-trivial change to behavior. Not for pure refactors that preserve behavior (those are covered by existing tests). Not for typo fixes. Use it whenever the change *adds*, *changes*, or *fixes* observable behavior.

## The TDD cycle

```mermaid
flowchart LR
    red[Red - failing test] --> green[Green - minimal pass]
    green --> refactor[Refactor]
    refactor --> red
```

You write the test first, run it to confirm it fails for the *right reason*, then write the minimum implementation to pass it, then refactor without breaking it.

## Procedure

### 1. Understand the requirement

State the behavior in one sentence: *"Given X, when Y, then Z."* If you cannot say this, the requirement is too vague — clarify with the user before proceeding.

### 2. Find or create the test file

- Co-located unit test: `<file>.test.ts(x)` next to the source file
- Integration test: `tests/integration/<feature>.test.ts`
- E2E test: `tests/e2e/<feature>.spec.ts` (only for critical user flows)

### 3. Write the failing test (RED)

The test asserts the *behavior*, not the implementation. Examples:

```ts
// Good: tests behavior
it("returns 404 when slug does not exist", async () => {
  const response = await GET(new Request("http://localhost/api/posts/nonexistent"));
  expect(response.status).toBe(404);
});

// Bad: tests implementation
it("calls db.query with the slug", async () => {
  const spy = vi.spyOn(db, "query");
  await GET(new Request("..."));
  expect(spy).toHaveBeenCalledWith("SELECT * FROM posts WHERE slug = $1", ["..."]);
});
```

Run the test:

```bash
pnpm test --run <file>
```

Confirm it fails. Read the error message — it should fail because **the feature doesn't exist yet**, not because of a typo or import error. If the failure mode is wrong, fix the test before writing implementation.

### 4. Write the minimum implementation (GREEN)

Write the smallest amount of code that makes the test pass. Resist the urge to:

- Add error handling for cases that aren't tested yet
- Add logging or telemetry
- Generalize prematurely

```bash
pnpm test --run <file>   # confirms green
```

### 5. Refactor

Now that the test is green, improve the code:

- Extract magic numbers and strings
- Eliminate duplication
- Improve names
- Tighten types

Re-run the test after every refactor:

```bash
pnpm test --run <file>
```

The test should stay green. If it goes red, revert the last change.

### 6. Add edge case tests

For each edge case the feature should handle, repeat the cycle:

- Empty input
- Boundary values (0, max, negative)
- Concurrent invocation
- Failure modes (network down, DB unreachable)

Each new edge case = new failing test → minimal pass → refactor.

### 7. Run the full suite

```bash
pnpm typecheck && pnpm lint && pnpm test
```

All green before claiming done.

### 8. If a learning emerged, capture it

Did you discover a non-obvious constraint? A bug in a dependency? A pattern that should be reused? Use the `compound-learning` skill.

## Bugfix variant

For bugfixes, the test must:

1. **Reproduce the bug** — run it, confirm it fails on the buggy code
2. **Be specific** — assert the exact wrong output, not a vague "shouldn't crash"
3. **Stay** in the suite forever as a regression guard

Then fix the bug. Test goes green. Refactor as appropriate.

## Anti-patterns

- Writing the implementation first, then bolting tests on after — that's not TDD, it's test-after, and the tests will be biased toward the implementation
- Tests that test multiple unrelated things in one `it` block — split them
- Skipping RED ("I know it'll fail") — you're surprisingly often wrong about *why* it fails
- Mocking the unit under test
- Tests that take > 200ms each without justification — they should be fast or you'll skip them
- "Fixing" a failing test by changing the assertion to match wrong output

## When to break the cycle

TDD is the default, but skip it when:

- Spike / exploratory code that will be thrown away (then promote to TDD before keeping it)
- Pure visual changes (CSS, copy) — though screenshot tests can apply
- Generated code (CMS types, OpenAPI clients, etc.)
