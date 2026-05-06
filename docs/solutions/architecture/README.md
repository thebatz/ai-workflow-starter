# Architecture learnings

Each file documents a recurring architectural decision or trade-off. Used when the same kind of design question keeps recurring across projects.

Filename convention: `YYYY-MM-DD-short-slug.md` or, for evergreen entries, `<topic>.md`.

> "We chose X over Y because Z" — write it down once, reference it forever.

## Template

```markdown
---
title: <One-line title>
date: YYYY-MM-DD
tags: [<area>, <technology>]
status: active
related: []
---

# <Title>

## Question
<What was the design decision being made?>

## Options considered
<List 2-3 alternatives with brief descriptions.>

## Decision
<What we chose, and the explicit reason.>

## Trade-offs accepted
<What we are giving up by choosing this option.>

## Trigger to revisit
<What would cause us to reconsider? E.g., "if traffic exceeds 100k req/day".>

## References
<Links to related ADRs, docs, RFCs, blog posts that informed the decision.>
```
