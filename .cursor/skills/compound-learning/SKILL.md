---
name: compound-learning
description: Capture a learning to docs/solutions/ after solving a non-trivial problem so future agents (and humans) benefit from it. Use after debugging, after a non-obvious decision, after a deployment surprise, or after a refactor reveals a pattern.
when: User says "capture a learning", "compound this", "save this lesson", "/learn", or the agent itself recognizes that a non-trivial problem was just solved
---

# Compound learning

## When to use

After any of the following:

- A bug that took more than ~30 minutes to root-cause
- A non-obvious decision (we chose X over Y because…)
- A deployment, dependency, or tooling surprise
- A refactor that revealed a pattern repeated 3+ times
- A piece of tribal knowledge made explicit

## Why

The unique value of this template is the compound layer. Without it, every project starts from cold context. With it, every problem solved becomes a reference for the next one.

The discipline: **never solve the same problem twice without leaving a trail**.

## Procedure

### 1. Decide which bucket

Pick the most appropriate folder under `docs/solutions/`:

- **`bugs/`** — root cause + fix pattern for a specific bug
- **`architecture/`** — recurring architectural decisions or trade-offs
- **`conventions/`** — codebase conventions discovered or formalized

If the learning straddles two, pick one and cross-link in `INDEX.md`.

### 2. Write the doc

Filename: `YYYY-MM-DD-short-slug.md` (e.g., `2026-05-12-vercel-image-cdn-allowlist.md`).

Use this template:

```markdown
---
title: <One-line title — what was learned>
date: 2026-05-12
tags: [<technology>, <symptom>, <area>]
status: active   # or "superseded" once a better pattern replaces it
related: []     # other docs in docs/solutions/ this builds on or contradicts
---

# <Title>

## Context
<2-3 sentences. What were we trying to do? What was the surface symptom?>

## Root cause
<What was actually going on, beneath the symptom?>

## Resolution
<The fix or the decision. Be specific — file paths, exact commands, exact values.>

## Pattern / heuristic
<The generalizable lesson. "Whenever X, do Y." If there isn't one, this might
just be a bug fix and not a learning.>

## Anti-patterns
<What we considered and rejected, and why.>

## Forward references
<What to look out for in the future. What might cause us to revisit this.>
```

### 3. Update the index

Append an entry to `docs/solutions/INDEX.md` (or insert in the right section, sorted by date desc):

```markdown
- [2026-05-12 — Vercel image CDN allowlist](./bugs/2026-05-12-vercel-image-cdn-allowlist.md) — `vercel`, `images`
```

### 4. Cross-link if applicable

If the learning relates to an existing doc, add it to that doc's `related:` frontmatter and vice versa.

### 5. Commit it

```bash
git add docs/solutions/
git commit -m "docs(learnings): capture <short title>"
```

Optionally include in the same commit as the fix that produced the learning.

## Quality bar

A learning is worth capturing if a future you (or a future agent) reading it cold would:

1. Recognize the situation when it recurs
2. Apply the resolution faster than re-deriving it from scratch

If it wouldn't help future-you, don't write it. Noise dilutes signal.

## Format examples

### Good (specific, actionable)

> **Title**: Tailwind v4 needs `@tailwindcss/postcss` (not `tailwindcss` directly) in `postcss.config.mjs`
>
> **Pattern**: When migrating to Tailwind v4, the PostCSS plugin moved to a separate package. Old config silently fails the Next.js build with "Cannot find module 'tailwindcss'".

### Bad (vague, unactionable)

> **Title**: Tailwind is tricky sometimes
>
> **Pattern**: Be careful with Tailwind.

## Anti-patterns

- Writing learnings preemptively ("things we might learn") — write only after the lesson is real
- Writing one-line learnings — the value is in the *why* and the *what to do next time*
- Letting docs go stale — when a learning is superseded, set `status: superseded` and link to the replacement
- Burying learnings in commit messages or PR descriptions instead of `docs/solutions/`

## Maintenance

Periodically (every quarter or after major refactors), use the `ce-compound-refresh` skill from the cached compound-engineering plugin to audit `docs/solutions/` for drift and consolidate overlapping entries.
