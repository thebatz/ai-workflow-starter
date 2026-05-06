---
name: figma
description: Pull a Figma design and implement it as a Next.js component or page.
arguments:
  - name: url
    description: Figma URL (figma.com/design/...?node-id=...)
    required: true
---

# /figma

Implement the Figma design at: **$ARGUMENTS**

## Pre-flight

1. Confirm the `figma` MCP server is configured in `.cursor/mcp.json` and `FIGMA_API_KEY` is set.
2. Parse the URL:
   - `figma.com/design/:fileKey/:fileName?node-id=:nodeId` → extract `fileKey` and `nodeId` (convert `-` to `:` in `nodeId`)
3. If parsing fails, ask the user to confirm the URL is a valid Figma design link.

## Procedure

### 1. Read the design

Call the Figma MCP `get_design_context` tool with `fileKey` and `nodeId`. The response includes:
- A reference React+Tailwind code snippet (for guidance, not direct copy)
- A screenshot
- Contextual hints (Code Connect snippets, design tokens, annotations)

### 2. Check for Code Connect mappings

If the response includes Code Connect snippets, use the **mapped local components** rather than the generic snippet. These are the components our project already has.

### 3. Reconcile with project conventions

Cross-check against:
- `.cursor/rules/tailwind.mdc` — token vs. arbitrary values
- `.cursor/rules/nextjs.mdc` — Server vs. Client Component decision
- Existing components in `components/` — reuse over recreate
- Existing layout patterns in `app/` — don't introduce new container widths or font scales

### 4. If the design uses tokens not in our config

If the Figma design references tokens (colors, spacing, typography) that don't exist in `tailwind.config.ts`:
- Propose adding them to the config
- Wait for user confirmation before extending the design system

### 5. Implement

Decide on placement:
- New page: under `app/<route>/page.tsx`
- New section component: under `components/sections/`
- New primitive: under `components/ui/` (if it doesn't exist in shadcn already)

Then dispatch the **implementer** subagent (`.cursor/agents/implementer.md`) with the design context and target file path. Implementer follows TDD where applicable (component prop contract, accessibility, snapshot of structure — not pixel snapshots).

### 6. Verify visually

If `chrome-devtools` MCP is configured:
- Run `pnpm dev`
- Use the MCP to take a screenshot of the implemented page
- Compare against the Figma screenshot
- Surface any noticeable discrepancies

### 7. Capture a learning if non-obvious

E.g., "Figma's auto-layout `space-between` translates to `justify-between`, but the design system token X expects flex-grow leaf elements".

## Anti-patterns

- Pasting the generic Figma-MCP-generated code wholesale without reconciling
- Adding raw hex colors to bypass missing tokens
- Creating a new component for something that's a one-off — inline it
- Skipping the visual diff step ("it looks right in the code")

---

**Begin now.**
