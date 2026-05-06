---
title: Validate AI-generated templates with the full quality gate before trusting them
date: 2026-05-06
tags: [workflow, ci, validation, ai-generated, template]
status: active
related: []
---

# Validate AI-generated templates with the full quality gate before trusting them

## Context

This repo was bootstrapped by a planning agent that generated 60+ files across 7 architecture layers in one pass — `package.json`, configs, app code, skills, MCPs, hooks. `pnpm install` succeeded cleanly. The natural reflex is to trust that and start adding features.

That reflex is wrong. When the validation gate (`typecheck`, `lint`, `build`, `vitest run`) was actually run, **four of five checks failed**:

- `pnpm lint` — `next lint` was removed in Next 15+; the script is broken.
- `pnpm build` — Tailwind v4 PostCSS plugin missing from devDeps.
- `pnpm typecheck` — `exactOptionalPropertyTypes` violation in the Sanity client; duplicate vite versions in vitest config.
- `pnpm vitest run` — same Tailwind PostCSS root cause via CSS imports.

All five issues were small (5-10 minutes each) but invisible until the gate ran.

## Root cause

The generating agent wrote configs for the *previous* major version of each library, then bumped version pins to `^16.0.0` (Next), `^4.0.0` (Tailwind), `^9.8.0` (next-sanity) without updating the configs that those libraries had moved on from. `pnpm install` doesn't catch config-vs-version mismatches; only running the actual tools does.

The peer-dep warnings during install hint at trouble (`next-sanity@9 → next ^14.2 || ^15.0.0-0`, found `16.2.4`) but are easy to dismiss as noise.

## Resolution

After `pnpm install` on any AI-generated or bootstrapped scaffold, run the full quality gate before doing anything else:

```bash
pnpm typecheck && pnpm lint && pnpm build && pnpm vitest run
```

(Or `pnpm ci:all` if you wire up a script for it.)

For each failure, fix the root cause, not the symptom — the Tailwind error masquerading as a vitest failure is the canonical example of "one root cause, multiple-tool symptoms."

Then re-run the gate to completion before any commit.

## Pattern / heuristic

> **Treat AI-generated scaffolds as pull requests from an enthusiastic but unverified contributor. Run CI locally before merging into your mental model of "this works."**

Trust transfer is gradual:

1. ✅ Files written → check they exist.
2. ✅ `pnpm install` → check exit code 0.
3. ⚠️ **Quality gate** → typecheck + lint + build + tests all green. *Do not skip.*
4. ⚠️ MCP package names → verify against npm registry (or the hosted-MCP equivalent).
5. ⚠️ Side-channel checks → `git status`, file contents, no leaked secrets, no orphan files.

Each step earns a notch of trust. Skip a step and you carry hidden defects into your initial commit.

## Anti-patterns

- **"It installed, ship it"** — install success is necessary, not sufficient.
- **Fixing the surface symptom** (e.g., `// @ts-expect-error` to silence the typecheck) instead of the root cause.
- **Treating peer-dep warnings as noise** — they're often the earliest signal of a version mismatch that will surface as a runtime error later.
- **Committing the broken state then fixing in subsequent commits** — initial commit becomes a poor checkpoint and `git bisect` becomes useless.
- **Trusting the agent's "summary of what was built"** — verify against the actual filesystem; agents sometimes claim work that didn't land or skip steps.

## Forward references

This pattern applies whenever:

- Cloning a fresh `npx degit` of any template
- Scaffolding via `create-next-app`, `create-vite`, or any code-generator
- Receiving a multi-file PR from another agent
- Resuming work from a session-export transcript (the agent that generated the work isn't available to clarify intent)

If you find yourself fixing the same kind of issue in multiple AI-generated scaffolds (e.g., Tailwind v4 misconfig), consider opening an upstream issue on the template, OR adding a pre-flight check to the `bootstrap-project` skill that validates configs match installed versions.
