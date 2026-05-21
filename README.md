# AI Workflow Starter

A layered AI workflow ecosystem and Next.js + Vercel application template, designed to accelerate the setup and execution of new application projects.

## What is this?

This repository is **two things at once**:

1. **A project template** — clone or `degit` it to bootstrap a new Next.js + Vercel application with a complete AI workflow pre-wired (skills, subagents, hooks, MCPs, knowledge docs, custom slash commands). CMS, auth, and other concerns are intentionally not bundled — add them as bricks when needed.
2. **A reference architecture** — study the layered design and copy patterns into your existing projects.

The methodology spine is **Compound Engineering**: every problem solved produces a learning doc that future agents read before starting work. The system gets smarter with use, not staler.

## Quick start

```bash
# 1. Bootstrap a new app from this template
npx degit thebatz/ai-workflow-starter my-new-app
cd my-new-app

# 2. Install and initialize
pnpm install
./scripts/init.sh   # swaps placeholders, links Vercel, optional GitHub repo

# 3. Run locally
pnpm dev
```

Open [http://localhost:3000](http://localhost:3000).

## Architecture

The ecosystem is organized in seven layers:

| Layer           | What lives here                                             | Where                                            |
| --------------- | ----------------------------------------------------------- | ------------------------------------------------ |
| **Interface**   | Custom prompts, slash commands                              | `.cursor/prompts/`                               |
| **Capability**  | Skills (procedures), Subagents (specialized workers)        | `.cursor/skills/`, `.cursor/agents/`             |
| **Automation**  | Hooks (event-driven triggers)                               | `.cursor/hooks.json`                             |
| **Tools**       | MCP server configuration                                    | `.cursor/mcp.json`                               |
| **Foundation**  | Universal agent instructions, file-pattern rules, knowledge | `AGENTS.md`, `.cursor/rules/`, `docs/solutions/` |
| **Scaffolding** | The Next.js + Vercel template itself                        | repo root                                        |

See [`docs/architecture.md`](docs/architecture.md) for the full diagram and rationale.

## Stack

- **Next.js 16** (App Router, Server Components, Turbopack)
- **TypeScript** (strict mode + `noUncheckedIndexedAccess`)
- **Tailwind CSS** + **shadcn/ui**
- **Vercel** (hosting, deployments, env vars)
- **Vitest** + **Playwright** (testing)
- **pnpm** (package manager)

## What's included

### AI primitives

- `AGENTS.md` — universal agent instructions, portable across Cursor / Claude Code / Codex
- `.cursor/rules/` — file-pattern rules for Next.js, Tailwind, TypeScript, testing
- `.cursor/skills/` — reusable procedures (bootstrap-project, deploy-to-vercel, ship-pr, compound-learning, add-feature-with-tdd)
- `.cursor/agents/` — subagent roster (architect, implementer, reviewer, researcher)
- `.cursor/hooks.json` — event-driven automation (lint on edit, type-check on commit, capture learnings on session end)
- `.cursor/mcp.json` — MCP integrations (Vercel, GitHub, Figma, Chrome DevTools, Sentry)
- `.cursor/prompts/` — slash commands (`/new-feature`, `/ship`, `/learn`, `/review`, `/figma`)

### Application scaffold

- Next.js 16 App Router with a minimal placeholder home page
- Tailwind + shadcn/ui pre-configured with a small starter component set
- Vitest + Playwright test setup
- `scripts/init.sh` to swap placeholder values, optionally link Vercel, and create the GitHub repo

### Knowledge base

- `docs/solutions/` — structured space for compound learnings (bugs, architecture, conventions)
- `docs/architecture.md` — the layered diagram and design rationale
- `docs/mcps.md` — which MCPs each skill depends on

## How agents use this repo

When an AI agent (Cursor, Claude Code, etc.) opens this project:

1. It reads `AGENTS.md` and the `.cursor/rules/` files for foundational context.
2. It reads `docs/solutions/INDEX.md` to surface prior learnings before starting work.
3. When triggered, it loads relevant skills from `.cursor/skills/` and follows their procedures.
4. For specialized work, it dispatches subagents from `.cursor/agents/` via the `Task` tool.
5. Hooks run automatically on file edits, commits, and session end.
6. After solving a non-trivial problem, the `compound-learning` skill prompts the agent to capture the lesson in `docs/solutions/`.

## Customizing

- **Add a CMS?** Choose Sanity, MDX, Payload, or Contentlayer and add it as a brick — schema/client in `lib/cms/`, content routes under `app/`, env vars in `.env.example`. Capture the setup as a new `add-cms-collection` skill so future projects benefit.
- **Different deployment target?** Swap the `deploy-to-vercel` skill and `vercel.json` for your platform's equivalents.
- **Add your own skills?** Drop a `SKILL.md` into `.cursor/skills/<name>/`. See existing skills for the format.

## Contributing back

This template improves through real-world use. If you discover a pattern, capture it as a learning in `docs/solutions/` and consider opening a PR upstream.

## License

MIT
