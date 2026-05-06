---
name: review
description: Multi-persona code review of the current branch's diff against origin/main.
---

# /review

The user wants a structured code review of the current branch.

## Scope

Review the diff `origin/main...HEAD` (or the diff for a specified PR if the user mentions one).

## Procedure

### 1. Survey

```bash
git fetch origin main --quiet
git diff origin/main...HEAD --stat
git log origin/main..HEAD --oneline
```

Form a one-sentence summary of what this change does.

### 2. Dispatch reviewer subagent

Dispatch the **reviewer** subagent (`.cursor/agents/reviewer.md`) with the diff and the one-sentence summary as input. The subagent will return findings grouped by severity (Blocker / Major / Minor / Praise).

### 3. Cross-check with related skills

For TSX-heavy changes, also evaluate against:

- `.cursor/rules/nextjs.mdc` — Next.js patterns
- `.cursor/rules/tailwind.mdc` — design system adherence
- `.cursor/rules/typescript.mdc` — type strictness
- `.cursor/rules/testing.mdc` — coverage and quality

### 4. Run automated checks

```bash
pnpm typecheck
pnpm lint
pnpm test
```

Surface failures alongside the manual findings.

### 5. Consult learnings

Search `docs/solutions/` for any prior pattern that applies to the diff:

```bash
rg -l "<keyword from the diff>" docs/solutions/
```

### 6. Final report

Combine into a single report:

- One-line summary of the change
- Blocker / Major / Minor / Praise sections (from the reviewer subagent)
- Automated check results
- Any applicable past learnings
- Recommended next action: ship as-is, ship with minor follow-ups, or address blockers first

---

**Begin now.**
