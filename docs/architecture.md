# Architecture

The AI Workflow Starter is organized in seven layers. Each layer has a single responsibility, and dependencies flow downward only.

## Layered diagram

```mermaid
flowchart TB
    subgraph interface [Interface]
        prompts[Custom Prompts / Slash Commands]
    end
    subgraph capability [Capability]
        skills[Skills - reusable procedures]
        agents[Subagents - specialized workers]
    end
    subgraph automation [Automation]
        hooks[Hooks - event-driven triggers]
    end
    subgraph tools [Tools]
        mcps[MCP Servers - external integrations]
    end
    subgraph foundation [Foundation]
        instructions[AGENTS.md and Rules]
        knowledge[Knowledge Docs - docs/solutions/]
    end
    subgraph scaffolding [Scaffolding]
        templates[Project Template - this repo]
    end

    interface --> capability
    capability --> automation
    capability --> tools
    automation --> foundation
    tools --> foundation
    scaffolding --> foundation
```

## Layer-by-layer

### Foundation — `AGENTS.md`, `.cursor/rules/`, `docs/solutions/`

The bedrock. Every other layer reads from here.

- **`AGENTS.md`** — universal instructions: project identity, stack, conventions, tone. Portable across agent platforms. Points to skills rather than duplicating procedures.
- **`.cursor/rules/`** — file-pattern rules in `.mdc` format. Loaded automatically based on glob matchers. Used for narrow, code-style guidance (e.g., "no `any` in TypeScript").
- **`docs/solutions/`** — accumulated learnings from real work. Indexed by `INDEX.md` with frontmatter metadata so agents can search by topic, technology, or symptom.

The foundation answers: *"What is this codebase, and how do we work in it?"*

### Tools — `.cursor/mcp.json`

The agent's "hands". MCP (Model Context Protocol) servers let agents talk to external systems: Vercel (deploys, env vars), GitHub (issues, PRs), Figma (designs), Chrome DevTools (UI verification), Sentry (errors).

The tools layer answers: *"What external systems can the agent reach?"*

Each skill declares its required MCPs in `docs/mcps.md`, so agents fail loudly when a dependency is missing rather than silently degrading.

### Automation — `.cursor/hooks.json`

Event-driven triggers that run without prompting. Examples:

- **`afterEdit`** runs the linter on changed files.
- **`beforeCommit`** runs `pnpm typecheck` and `pnpm test`.
- **`afterToolUse`** for `Edit`/`Write` on `.tsx` files triggers the React best-practices reviewer skill.
- **`onSessionEnd`** prompts the agent to capture a compound learning if the session solved something non-trivial.

The automation layer answers: *"What should happen automatically without me having to remember?"*

### Capability — `.cursor/skills/`, `.cursor/agents/`

The reusable procedures and specialized workers.

#### Skills

Each skill is a `SKILL.md` file describing a procedure (when to use, how to do it, anti-patterns to avoid). Skills are loaded **automatically** when the agent recognizes a triggering context (e.g., "user wants to deploy" → load `deploy-to-vercel`).

Authoritative skills shipped with this template:

| Skill | When |
|---|---|
| `bootstrap-project` | Setting up a fresh app from this template |
| `deploy-to-vercel` | First deploy or env var sync |
| `add-feature-with-tdd` | Any new feature or bugfix |
| `ship-pr` | Working tree → merged PR |
| `compound-learning` | Capture a learning post-mortem |

Cached cross-project skills from `~/.cursor/plugins/` and `~/.cursor/skills-cursor/` (Compound Engineering, Vercel, Figma, etc.) are also available — this template's skills layer on top, not replace.

#### Subagents

Specialized workers invoked via the `Task` tool when work decomposes into independent, parallelizable parts:

- **`architect`** — read-only design analyst. Trade-off analysis, pattern selection, system design questions.
- **`implementer`** — TDD-driven feature work. Writes the failing test, the implementation, then refactors.
- **`reviewer`** — code review against project standards (`.cursor/rules/` + `AGENTS.md`).
- **`researcher`** — explores unfamiliar codebases or external documentation.

The capability layer answers: *"What does the agent know how to do?"*

### Interface — `.cursor/prompts/`

Thin orchestration wrappers exposed as slash commands. Each one is a Markdown file describing a flow that ties together skills, subagents, and MCP calls.

Shipped commands:

| Command | What it orchestrates |
|---|---|
| `/new-feature <description>` | Brainstorm → plan → implement with TDD |
| `/ship` | Commit → push → PR with adaptive description |
| `/learn <topic>` | Capture a compound learning to `docs/solutions/` |
| `/review` | Multi-persona code review |
| `/figma <url>` | Pull a Figma design and implement it |

The interface layer answers: *"How do I ask the agent to start a flow?"*

### Scaffolding — repo root

The template itself: Next.js 16 + Tailwind + shadcn/ui + Vitest + Playwright pre-wired. CMS, auth, and other domain concerns are intentionally not bundled — add them as bricks. `scripts/init.sh` handles first-run setup (placeholder replacement, optional Vercel link, optional GitHub repo creation).

The scaffolding layer answers: *"How does someone start using this from zero?"*

## Why this shape?

### Compound Engineering as the spine

Without a knowledge layer, every project starts from cold context. With one, every project benefits from prior projects. The unique value of this template is that it ships with the *machinery* for compound learning — the structure, the hooks, the skill that captures learnings — not just the static scaffold.

### Skills over instructions

Long `AGENTS.md` files become unreadable and impossible to keep current. Skills are small, single-purpose, and loaded only when relevant. The foundation layer stays small; capability scales.

### MCPs over CLIs

Calling `vercel deploy` from an agent works but is brittle. Calling the Vercel MCP gives the agent typed responses, error handling, and discoverability. MCPs are the long-term direction; CLI calls should be a fallback.

### Subagents for parallelism, not pomp

A subagent is justified when work is genuinely independent and parallelizable, or when a different "lens" produces meaningfully different output (e.g., security review vs. performance review). Otherwise, sequential work in the parent agent is simpler and faster.

## What this architecture does *not* do

- It does not enforce any particular product or design language. The template ships with shadcn defaults; replace them.
- It does not provide a custom evaluation framework. For solo and small-team work, that's overkill.
- It does not lock you into Cursor. `AGENTS.md` is portable, skills follow an emerging open convention, and MCP is an open protocol.

## Evolution

- Phases 1–7 in the bootstrap plan establish the structure.
- Real value compounds in `docs/solutions/` over time.
- Skills are added when a procedure is repeated 3+ times. (Once or twice is variation; three times is a pattern.)
- Hooks are added when a manual step is forgotten 3+ times.
