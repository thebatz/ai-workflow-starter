# Convention learnings

Each file documents a codebase convention discovered or formalized through real work.

Filename convention: `<convention-name>.md` (evergreen, not date-stamped).

> A convention belongs here when:
> 1. It's been violated 3+ times by mistake, OR
> 2. A new contributor asked about it 3+ times, OR
> 3. It's non-obvious and not enforced by linting.

If the convention can be enforced by ESLint / Prettier / TypeScript, prefer enforcement over documentation.

## Template

```markdown
---
title: <One-line title>
date: YYYY-MM-DD
tags: [<area>]
status: active
related: []
---

# <Title>

## Rule
<State the convention plainly.>

## Why
<The reason behind the rule. Without this, the convention is dogma.>

## Examples

### Good
```ts
// ...
```

### Bad
```ts
// ...
```

## Enforcement
<Lint rule, type rule, or "code review only".>

## Exceptions
<When the rule does NOT apply.>
```
