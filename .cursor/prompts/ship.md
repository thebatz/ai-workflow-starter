---
name: ship
description: Take the current working tree from local changes to a merged PR.
---

# /ship

The user wants to ship the current changes. Load the **`ship-pr`** skill (`.cursor/skills/ship-pr/SKILL.md`) and follow it end to end.

## Pre-flight reminders

Before invoking the skill, confirm:

1. There are changes to ship (`git status` shows modifications or untracked files, or HEAD is ahead of `origin/main`)
2. We are on a branch other than `main`/`master` — if not, create a feature branch first
3. The user has not asked for partial / WIP commits

## Optional pre-checks

Dispatch the **reviewer** subagent (`.cursor/agents/reviewer.md`) on the diff before opening the PR. Address blockers and majors before pushing. This is optional but strongly recommended for non-trivial changes.

## After merge

Once the PR is merged, prompt: *"Was anything in this PR worth capturing as a compound learning?"* If yes, load the **`compound-learning`** skill.

---

**Load `ship-pr` skill and proceed.**
