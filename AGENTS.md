# AGENTS.md

> Universal agent instructions for this project. Portable across Cursor, Claude Code, Codex, and any agent that respects the [AGENTS.md](https://agents.md) convention.

## Project identity

This repository is the **AI Workflow Starter** — a layered ecosystem that combines reusable AI primitives (skills, subagents, hooks, MCP integrations) with a Next.js + Vercel application template. It is meant to be used in two ways:

1. **As a project template**: bootstrap a new application with the full AI workflow pre-wired (`npx degit thebatz/ai-workflow-starter my-new-app`).
2. **As a reference**: study the architecture and copy patterns into existing projects.

The methodology spine is **Compound Engineering**: every problem solved produces a learning doc in `docs/solutions/` that future agents read before starting work.

## Stack

- **Framework**: Next.js 16 (App Router, React Server Components, Turbopack)
- **Language**: TypeScript (strict mode)
- **Styling**: Tailwind CSS + shadcn/ui
- **Hosting**: Vercel (Hobby tier sufficient for low-traffic apps)
- **CMS**: Not bundled in v1. Add via a future brick — Sanity, MDX, Payload, and Contentlayer are all viable.
- **Package manager**: pnpm (committed lockfile)
- **Node**: 20 LTS or newer

## How agents should operate here

### 1. Read skills before acting

This repo's skills live in `.cursor/skills/` and codify our procedures. Whenever a task matches a skill's trigger, **load the skill before doing the work** — do not reinvent the procedure.

Authoritative skills shipped with this template:

| Skill                  | When to load                                 |
| ---------------------- | -------------------------------------------- |
| `bootstrap-project`    | Setting up a fresh app from this template    |
| `deploy-to-vercel`     | First deploy or syncing env vars             |
| `add-feature-with-tdd` | Implementing any new feature or bugfix       |
| `ship-pr`              | Going from working tree to merged PR         |
| `compound-learning`    | Capturing a learning after solving a problem |

### 2. Consult learnings before starting work

Before any non-trivial task, scan `docs/solutions/INDEX.md` for prior patterns. The Compound Engineering doctrine: **never solve the same problem twice without leaving a trail**.

### 3. Use subagents for parallel or specialized work

Subagent roster (configured in `.cursor/agents/`):

- `architect` — design decisions, trade-off analysis (read-only)
- `implementer` — TDD-driven feature work
- `reviewer` — code review against project standards
- `researcher` — explore unfamiliar codebases or external docs

Dispatch via the `Task` tool when work is genuinely independent; otherwise stay sequential.

### 4. MCP-first for external systems

Never shell out to `gh`, `vercel`, `figma-cli`, etc. when an MCP equivalent exists. The configured MCPs are listed in `docs/mcps.md`. Each skill declares which MCPs it expects.

## Code conventions

- **TypeScript strict mode** — no `any`, no implicit `any`, no non-null assertions without justification
- **Server Components by default** — only mark `"use client"` when crossing into interactivity
- **Co-locate**: keep components, tests, and styles next to each other when scoped to a single route
- **Imports**: `@/*` alias resolves to project root
- **No barrel files** — direct imports only (Turbopack hot-reload performance)
- **Tailwind**: tokens defined in `tailwind.config.ts` are the source of truth; do not introduce arbitrary `[#xxxxxx]` color values without justification
- **Tests**: co-located `*.test.ts(x)` files; integration tests in `tests/`
- **Comments**: explain _why_, never _what_. Self-documenting code first.

## Workflow defaults

- New work starts on a feature branch (`feat/`, `fix/`, `chore/` prefixes)
- Conventional commits (`type(scope): subject`) — enforced by commit hook
- PRs require passing `pnpm test`, `pnpm typecheck`, `pnpm lint`
- One Vercel preview deploy per PR (auto)
- After merge, capture a learning if non-trivial (see `compound-learning` skill)

## Tone and communication

- Concise. No filler. No emojis unless explicitly requested.
- Cite file paths with backticks: `app/page.tsx`
- When making a non-obvious decision, state the trade-off in 1-2 sentences
- When stuck, surface the blocker — do not hide it behind verbose narration

## What this project does NOT do

- Custom evaluation framework — overkill for solo / small team
- Custom UI for managing the ecosystem — file system + Cursor is the UI
- Cost or usage tracking — Cursor and Vercel dashboards already cover this
- v0-style UI generation — kept as an external optional tool

## Layered architecture

See `docs/architecture.md` for the full layered diagram and rationale.

```
Interface  → Custom prompts / slash commands
Capability → Skills + Subagents
Automation → Hooks
Tools      → MCP servers
Foundation → AGENTS.md + Rules + Knowledge docs
Scaffolding → This template repo itself
```
