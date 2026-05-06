# Custom slash commands

Each `.md` file in this directory is a slash command — a thin orchestration wrapper that ties together skills, subagents, and MCP calls into a named entry point.

## Available commands

| Command | What it orchestrates |
|---|---|
| `/new-feature <description>` | Brainstorm (if needed) → plan → TDD implementation → review → ship → learn |
| `/ship` | Commit → push → PR via the `ship-pr` skill |
| `/learn [topic]` | Capture a compound learning to `docs/solutions/` |
| `/review` | Multi-persona code review of the current branch |
| `/figma <url>` | Pull a Figma design and implement it |

## Format

Each command file uses YAML frontmatter:

```yaml
---
name: <command-name>
description: <one-line description>
arguments:
  - name: <arg>
    description: <what it is>
    required: true | false
---

# /<command-name>

<Markdown body that the agent reads when the command is invoked.
$ARGUMENTS is replaced with the user's input.>
```

## Conventions

- **Keep them thin.** A slash command should orchestrate skills, not duplicate them.
- **Reference skills by path** so the agent can load them: `\`.cursor/skills/<name>/SKILL.md\``
- **End with a clear next step** so the agent knows what to do first
- **Use `$ARGUMENTS`** to inject user input where applicable

## Adding a new command

1. Decide if a new command is justified — only if the flow is repeated 3+ times
2. Create `<name>.md` here with frontmatter
3. Body: short description of the flow, references to skills/subagents/MCPs
4. Update this README's table
5. Test by invoking the command
