---
title: Triage a fresh Dependabot board with `pnpm audit` + selector-based `pnpm.overrides`
date: 2026-05-21
tags: [security, dependabot, pnpm, audit, overrides, workflow]
status: active
related: [../conventions/2026-05-06-validate-generated-templates.md]
---

# Triage a fresh Dependabot board with `pnpm audit` + selector-based `pnpm.overrides`

## Context

A few hours after pushing the initial commit of `ai-workflow-starter` to GitHub, Dependabot flagged **14 vulnerabilities** (7 high, 5 moderate, 2 low) on `main`. The template was just a Next 16 + React 19 + Tailwind v4 + Vitest 3 scaffold — nothing exotic, no auth, no DB, no CMS. 14 advisories on a clean install felt high, so we triaged before adding any new bricks.

## Root cause

The audit collapsed to **two unique packages**:

- **`next@16.2.4`** — 13 advisories, all patched in `>=16.2.5` (one needed `>=16.2.6`). A point release behind cost us most of the board.
- **`postcss@8.4.49`** (direct) and **`postcss@8.4.31`** (transitive via `next`) — 1 moderate advisory (`<8.5.10`). The direct postcss bumped easily; the transitive copy bundled by Next did **not** clear until we forced it with a `pnpm.overrides` selector.

The lesson: **a single direct-dep bump can clear an entire audit board**, but Dependabot's count is unweighted — 13 advisories on the same package is one decision, not thirteen.

## Resolution

### 1. Get the shape of the problem in 30 seconds

Don't read the rendered audit output linearly — it's tens of repeating tables. Pipe the JSON through a one-liner:

```bash
pnpm audit --prod --json 2>/dev/null \
  | node -e "let s='';process.stdin.on('data',d=>s+=d);process.stdin.on('end',()=>{const j=JSON.parse(s);const advs=Object.values(j.advisories||{});console.log('Packages:',[...new Set(advs.map(a=>a.module_name))]);console.log('Count:',advs.length,j.metadata?.vulnerabilities);});"
```

Output:

```
Packages: [ 'postcss', 'next' ]
Count: 14 { info:0, low:2, moderate:5, high:7, critical:0 }
```

Two packages, not fourteen problems.

### 2. Bump the direct deps

Tighten the `package.json` ranges to the **security floor**, not just "latest" — this documents intent and stops accidental downgrades:

```diff
- "next": "^16.0.0",
+ "next": "^16.2.6",
- "postcss": "^8.4.49",
+ "postcss": "^8.5.10",
```

`pnpm install` → 13/14 cleared. Down to a single transitive postcss inside Next.

### 3. For transitive vulns, use a `pnpm.overrides` selector

The remaining advisory was `. > next@16.2.6 > postcss@8.4.31`. Next bundles its own postcss copy resolved from the registry; bumping the direct postcss doesn't touch it. Use a **version-scoped selector** so the override only applies where it's actually needed:

```json
{
  "pnpm": {
    "overrides": {
      "postcss@<8.5.10": "^8.5.10"
    }
  }
}
```

The `postcss@<8.5.10` selector means "for any postcss instance below 8.5.10, force ^8.5.10" — leaving newer copies alone. This is safer than the unscoped form `"postcss": "^8.5.10"`, which would also pin packages that already happen to be on a higher version.

After `pnpm install`, `pnpm why postcss` confirms every path resolves to `8.5.14`. `pnpm audit --prod` returns `No known vulnerabilities found`.

### 4. Re-verify with the full quality gate

Overrides can break consumers that rely on a specific minor's behaviour. After every override, run the full gate from [`validate-generated-templates`](../conventions/2026-05-06-validate-generated-templates.md):

```bash
pnpm typecheck && pnpm lint && pnpm build && pnpm vitest run
```

For this bump (Next 16.2.4 → 16.2.6, postcss 8.4.31 → 8.5.14), the gate passed unchanged.

## Pattern / heuristic

> **Audit counts are advisory-counts, not problem-counts. Always group by `module_name` first — most fresh-install boards collapse to one or two real decisions.**

> **Direct deps: bump `package.json` to the security floor. Transitive deps: `pnpm.overrides` with a version selector (`"pkg@<X.Y.Z": "^X.Y.Z"`), never an unscoped pin.**

> **Every override is a fork of someone else's resolution graph. Re-run the full quality gate after every override and write down why you needed it (this doc).**

## Anti-patterns

- **Treating each advisory as a separate decision.** "14 vulnerabilities" sounds like a sprint; "2 packages, 2 bumps" is an afternoon.
- **Unscoped `pnpm.overrides`** (e.g., `"postcss": "^8.5.10"`). Works today, but silently pins every transitive resolution to your floor — including instances that already resolve higher. Use the `pkg@<floor` selector form.
- **Bumping to `latest` without thinking.** The fix line is whatever the advisory says is patched — going further (e.g., bumping `next` to `canary`) trades a known-fixed problem for unknown ones. Bump to the floor + small buffer, not to the bleeding edge.
- **Skipping the full quality gate after an override.** Overrides bypass the normal peer-dep resolution; they're exactly the change most likely to break a transitive consumer. Re-run typecheck/lint/build/test every time.
- **Chaining `pnpm install && pnpm audit | tail` in one command.** Pipe + tail + pnpm's interactive reporter can deadlock the terminal in a Cursor shell. Run them as separate commands.

## Forward references

When adding a new brick (CMS, auth, DB) that pulls in a large dep subtree, run `pnpm audit --prod --json` immediately after the install and triage with this same flow before committing the lockfile. Catching it pre-commit is one less Dependabot PR later.

If a `pnpm.overrides` entry is in place, the next major upgrade of the upstream dep (e.g., Next 17) may make the override redundant. Periodically (or when [`ce-compound-refresh`](../../../.cursor/plugins/cache/cursor-public/compound-engineering/) is run) test whether removing the override still produces a clean audit — orphaned overrides slowly fork your resolution graph from upstream.

If `pnpm install` or `pnpm dedupe` ever hangs with zero output in a Cursor shell, suspect terminal/pipe buffering before suspecting pnpm. Re-run the command standalone (no `&&`, no `| tail`) — it usually completes in seconds.
