# Global (`~/.cursor/`) vs. Project (`.cursor/`) layer

This doc is the result of auditing the existing `~/.cursor/` layer (as of 2026-05-05) and deciding what should stay global vs. what belongs in this project template.

## Audit snapshot

### `~/.cursor/skills-cursor/` — Cursor's first-party meta-skills

```
babysit, canvas, create-hook, create-rule, create-skill,
create-subagent, cursor-sdk, migrate-to-skills, shell,
split-to-prs, statusline, update-cli-config, update-cursor-settings
```

These are **meta-skills** — they teach the agent how to create rules, hooks, skills, and subagents, or interact with Cursor itself. They are domain-agnostic and should stay global.

### `~/.cursor/plugins/cache/cursor-public/` — installed plugin packs

```
atlassian/      — Jira, Confluence, search-company-knowledge, etc.
compound-engineering/ — ce-* skills (the methodology spine of this template)
figma/          — figma-implement-design, figma-use, figma-generate-design, etc.
gitlab/         — gitlab-workflow, gitlab-ci-author
superpowers/    — TDD, brainstorming, executing-plans, dispatching-parallel-agents
vercel/         — ai-sdk, deployments-cicd, env-vars, nextjs, shadcn, etc.
```

These are **third-party plugin packs**, installed at the user level. They follow the user across all projects and should stay global.

### `~/.cursor/mcp.json`

The global MCP config (228 bytes, minimal). User-level MCPs go here. Some servers (e.g., GitLab, Atlassian) make sense globally because they require user-level credentials.

### `~/.cursor/rules/`

Empty / does not exist. **Recommendation**: create it for cross-project personal preferences (e.g., "always run linter after edits", "prefer pnpm over npm").

### `~/.cursor/hooks.json`

Does not exist. **Recommendation**: create only if you have a hook that should run for every project (e.g., a personal-data redaction hook). Most hooks are project-specific.

## Decision matrix

| Item | Stay global | Promote to project | Rationale |
|---|---|---|---|
| `skills-cursor/*` | x |  | Meta-skills, domain-agnostic |
| `plugins/cache/compound-engineering/*` | x |  | Methodology applies to every project |
| `plugins/cache/superpowers/*` | x |  | TDD, brainstorming — universal |
| `plugins/cache/vercel/*` | x |  | Already applies to any Next.js + Vercel project |
| `plugins/cache/figma/*` | x |  | Domain-agnostic design-to-code |
| `plugins/cache/atlassian/*` | x |  | Personal credential scope |
| `plugins/cache/gitlab/*` | x |  | Personal credential scope |
| `mcp.json` | x | partial | User-credential MCPs stay global; project-specific MCPs live in `.cursor/mcp.json` |
| `rules/` | personal preferences | project conventions | Split: `~/.cursor/rules/` for "you" defaults; `.cursor/rules/` for "this codebase" conventions |
| `hooks.json` | rare cross-cutting hooks | project workflow hooks | Most hooks are project-specific |

## What this project's `.cursor/` adds on top

This template adds, **per-project**:

- **`.cursor/skills/`** — application-specific procedures (`bootstrap-project`, `deploy-to-vercel`, `add-feature-with-tdd`, `ship-pr`, `compound-learning`)
- **`.cursor/agents/`** — subagent roster definitions tuned to this stack
- **`.cursor/rules/`** — code-style rules for Next.js, Tailwind, TypeScript, testing
- **`.cursor/mcp.json`** — project-specific MCPs (Vercel, GitHub, Figma, Chrome DevTools, Sentry)
- **`.cursor/hooks.json`** — project workflow hooks (lint after edit, typecheck before commit, learning prompt on session end)
- **`.cursor/prompts/`** — slash commands that orchestrate global skills + project-specific skills

The project layer **builds on** the global layer; it does not duplicate it.

## Rule of thumb

When deciding where a new skill / hook / rule belongs:

- **Does it depend on the project's stack, conventions, or content?** → Project (`.cursor/`)
- **Is it about *me* (my preferences, credentials, OS, personal style)?** → Global (`~/.cursor/`)
- **Is it about a tool that any project might use (Cursor, git, shell)?** → Global (`~/.cursor/`)
- **Is it about a methodology that applies everywhere I work?** → Global (`~/.cursor/`) — typically via a plugin

## Recommended global additions

The following are **not yet present** in `~/.cursor/` and would benefit a developer using this template:

1. **`~/.cursor/rules/preferences.mdc`** — your personal defaults: pnpm over npm, conventional commits, no emojis in code, etc.
2. **`~/.cursor/rules/tone.mdc`** — your communication preferences for the agent (concise, no filler, ask before destructive actions).

Neither is created by this template — they're personal and belong with you, not with the project.

## See also

- [`AGENTS.md`](../AGENTS.md) — project-level agent instructions
- [`docs/architecture.md`](architecture.md) — full layered architecture
- [`.cursor/`](../.cursor/) — project's AI primitives
- [`~/.cursor/`](file:///Users/Baptiste.Foissac/.cursor/) — global personal layer
