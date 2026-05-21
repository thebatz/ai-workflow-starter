# Solutions Index

Searchable index of compound learnings. Every entry links to a doc under `bugs/`, `architecture/`, or `conventions/`.

> **How to use this**: before starting any non-trivial task, scan this index for related entries. After solving a non-trivial problem, run the [`compound-learning`](../../.cursor/skills/compound-learning/SKILL.md) skill to add an entry here.

## Buckets

- [`bugs/`](./bugs/) — root cause + fix patterns for specific bugs
- [`architecture/`](./architecture/) — recurring architectural decisions and trade-offs
- [`conventions/`](./conventions/) — codebase conventions discovered or formalized

## Entries

_Sorted by date, newest first._

<!-- BEGIN ENTRIES (auto-managed by compound-learning skill — preserve markers) -->

- [2026-05-21 — `init.sh` needed `git init` for `degit` flow, and JSX placeholders need `const` hoisting](./bugs/2026-05-21-init-sh-degit-and-jsx-placeholder-gotchas.md) — `bootstrap`, `init`, `degit`, `jsx`, `template`, `placeholder`
- [2026-05-21 — Triage a fresh Dependabot board with `pnpm audit` + selector-based `pnpm.overrides`](./conventions/2026-05-21-dependabot-triage-workflow.md) — `security`, `dependabot`, `pnpm`, `audit`, `overrides`, `workflow`
- [2026-05-06 — Lazy-init external service clients so `next build` works without secrets](./architecture/2026-05-06-lazy-external-client-pattern.md) — `nextjs`, `build`, `pattern`
- [2026-05-06 — Validate AI-generated templates with the full quality gate before trusting them](./conventions/2026-05-06-validate-generated-templates.md) — `workflow`, `validation`, `ai-generated`
- [2026-05-06 — Tailwind v4 needs `@tailwindcss/postcss` (not `tailwindcss`) in `postcss.config`](./bugs/2026-05-06-tailwind-v4-postcss-package-rename.md) — `tailwind`, `tailwind-v4`, `postcss`

<!-- END ENTRIES -->

## Filtering

You can search this directory directly with ripgrep:

```bash
# Find learnings tagged "vercel"
rg -l 'tags:.*vercel' docs/solutions/

# Find learnings touching a specific area
rg -l 'tags:.*tailwind' docs/solutions/

# Find anything mentioning a specific symptom
rg -i 'cors error' docs/solutions/
```

## Lifecycle

A learning's `status` field in frontmatter is one of:

- `active` — the lesson still applies
- `superseded` — replaced by a newer learning (use `related:` to point to the replacement)
- `obsolete` — the underlying system changed and the lesson no longer applies

Run the [`ce-compound-refresh`](../../.cursor/plugins/cache/cursor-public/compound-engineering/) skill quarterly (or after major refactors) to audit drift.

## Format

Each entry uses this frontmatter:

```yaml
---
title: <One-line title>
date: YYYY-MM-DD
tags: [<technology>, <symptom>, <area>]
status: active
related: []
---
```

See the [`compound-learning`](../../.cursor/skills/compound-learning/SKILL.md) skill for the full template.
