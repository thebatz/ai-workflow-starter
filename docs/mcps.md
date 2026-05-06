# MCP integrations

This project uses Model Context Protocol (MCP) servers as the **tools layer** of the architecture. Configuration lives in [`.cursor/mcp.json`](../.cursor/mcp.json).

## Why MCPs over CLIs

Calling `vercel deploy` from an agent works but is brittle: opaque output, fragile parsing, no type safety. Calling the Vercel MCP gives the agent typed responses, structured errors, and discoverable operations. MCP is the long-term direction; CLI calls are a fallback when no MCP exists.

## Configured servers

| Server | Status | Used by | Required env |
|---|---|---|---|
| `vercel` | Active | `deploy-to-vercel`, `ship-pr` | none (hosted MCP, OAuth on first use) |
| `github` | Active | `ship-pr`, `compound-learning` | `GITHUB_TOKEN` |
| `figma` | Active | `/figma`, implementer (design-to-code) | `FIGMA_API_KEY` |
| `chrome-devtools` | Active | reviewer (UI verification), implementer (visual regression) | none |
| `sentry` | Disabled by default | `compound-learning` (incident triage) | `SENTRY_AUTH_TOKEN`, `SENTRY_ORG` |

To enable `sentry`, remove the `_disabled` key from `.cursor/mcp.json` and provide the env vars.

## Skill → MCP dependency map

Each skill declares which MCPs it expects to be available. If a required MCP is missing, the skill should fail loudly rather than silently fall back to CLI invocations.

### `bootstrap-project`
- **Optional**: `vercel` (for `vercel link`), `github` (for `gh repo create`)
- **Fallback**: shell out to `vercel` and `gh` CLIs

### `deploy-to-vercel`
- **Required**: `vercel`
- **Fallback**: shell out to `vercel` CLI (works but loses structured errors)

### `add-feature-with-tdd`
- No MCP requirements

### `ship-pr`
- **Required**: `github`
- **Optional**: `vercel` (for checking preview deploy status)
- **Fallback**: `gh` CLI

### `compound-learning`
- **Optional**: `sentry` (when capturing learnings about a production incident)
- No required MCPs

## Slash command → MCP dependency map

### `/figma <url>`
- **Required**: `figma`

### `/review`
- **Optional**: `chrome-devtools` (for visual review of UI changes)
- **Optional**: `github` (for fetching PR context)

### `/ship`
- **Required**: `github`

### `/learn`
- No MCP requirements

### `/new-feature`
- No MCP requirements (orchestrates skills that may use MCPs)

## Adding a new MCP

1. Identify the need: an external system that the agent should access programmatically. Confirm an MCP server exists (search [modelcontextprotocol.io](https://modelcontextprotocol.io) and the npm registry).
2. Add an entry to `.cursor/mcp.json` with `_purpose`, `_usedBy`, and the connection config.
3. Add the env vars to `.env.example` with brief descriptions.
4. Update this doc's table and the relevant skill → MCP map.
5. If the new MCP is required by a skill, declare it in the skill's frontmatter under a `requires_mcps:` field (convention).
6. Test the agent can invoke at least one tool from the server before merging.

## Troubleshooting

### "MCP server failed to start"

- Check the env vars are set in the calling shell (`echo $VERCEL_TOKEN`)
- Check the `npx` package exists: `npx -y <package> --help`
- Look at Cursor's MCP logs: **Output panel → MCP**

### "Tool not found on server X"

- The server may have an older version. Pin the version in `args`: `["-y", "@vercel/mcp-server@1.2.3"]`
- Check the server's release notes for breaking changes

### "Authentication failed"

- For hosted MCPs (Vercel): re-trigger the OAuth flow from Cursor's MCP panel
- For token-based MCPs (GitHub, Figma, Sentry): the token may be expired or scope-limited
- For GitHub, `gh auth refresh -s repo,workflow` regenerates with broader scope

## See also

- [`AGENTS.md`](../AGENTS.md) — universal agent instructions
- [`docs/architecture.md`](architecture.md) — full layered architecture
- [`.cursor/mcp.json`](../.cursor/mcp.json) — the active configuration
