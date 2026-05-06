# Bug learnings

Each file documents one bug: what surfaced, why it happened, how it was fixed, and what to look for in the future.

Filename convention: `YYYY-MM-DD-short-slug.md`

> The first time a bug is fixed, document it here. The second time the same shape appears, the doc exists. The third time, you have a pattern.

## Template

```markdown
---
title: <One-line title>
date: YYYY-MM-DD
tags: [<technology>, <symptom>, <area>]
status: active
related: []
---

# <Title>

## Symptom
<What did the user / monitoring see? Stack traces, screenshots, error codes.>

## Root cause
<What was actually going on, beneath the symptom?>

## Resolution
<The fix. Be specific — file paths, exact commands, exact values.>

## Pattern / heuristic
<The generalizable lesson. "Whenever X, do Y."
If there isn't one, this might just be a one-off bug.>

## How to detect recurrence
<What signal would tell us this bug came back?>

## Forward references
<What to look out for. What might cause us to revisit this.>
```
