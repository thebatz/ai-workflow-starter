---
name: new-feature
description: Start a new feature with the full flow — brainstorm if scope unclear, plan, implement with TDD, ship.
arguments:
  - name: description
    description: One-line description of the feature
    required: true
---

# /new-feature

A new feature is requested: **$ARGUMENTS**

Run this end-to-end flow. Move forward to the next stage only after the current one is complete.

## Stage 1 — Frame the requirement

State the feature in one sentence: *"Given X, when Y, then Z."*

If the feature is ambiguous or has significant trade-offs, dispatch the **architect** subagent (`.cursor/agents/architect.md`) to produce an options analysis. Otherwise, skip to Stage 2.

## Stage 2 — Plan

Produce a brief implementation plan covering:

- Files to create / modify
- Test strategy (unit / integration / E2E split)
- Risks and edge cases

If the plan touches more than ~10 files or has multiple independent parts, write it to a markdown file under a temporary location and confirm with the user before proceeding.

## Stage 3 — Implement with TDD

Load the **`add-feature-with-tdd`** skill (`.cursor/skills/add-feature-with-tdd/SKILL.md`) and follow it strictly:

1. Write the failing test(s)
2. Confirm RED for the right reason
3. Minimal implementation → GREEN
4. Refactor with tests as safety net
5. Add edge case tests
6. Full suite green: `pnpm typecheck && pnpm lint && pnpm test`

If the work is decomposable into independent parts, dispatch the **implementer** subagent (`.cursor/agents/implementer.md`) for each part in parallel.

## Stage 4 — Self-review

Dispatch the **reviewer** subagent (`.cursor/agents/reviewer.md`) on your own diff before claiming done. Address any **Blocker** or **Major** findings.

## Stage 5 — Ship

Load the **`ship-pr`** skill (`.cursor/skills/ship-pr/SKILL.md`) and run the full commit → push → PR flow.

## Stage 6 — Learn (if applicable)

If the feature surfaced a non-trivial learning (took longer than expected, revealed a constraint, established a new pattern), load the **`compound-learning`** skill (`.cursor/skills/compound-learning/SKILL.md`) and capture it.

---

**Begin Stage 1 now.**
