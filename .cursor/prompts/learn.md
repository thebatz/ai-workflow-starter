---
name: learn
description: Capture a compound learning from work just completed.
arguments:
  - name: topic
    description: Optional short topic hint (e.g., "Tailwind v4 PostCSS migration issue")
    required: false
---

# /learn

The user wants to capture a compound learning. Topic hint: **$ARGUMENTS** (may be empty — derive from recent work).

Load the **`compound-learning`** skill (`.cursor/skills/compound-learning/SKILL.md`) and follow it.

## Quick checklist before writing

1. Pick the right bucket: `bugs/` vs `architecture/` vs `conventions/`
2. Filename: `YYYY-MM-DD-short-slug.md` for time-bound learnings, `<concept>.md` for evergreen conventions
3. Use the template from the skill — frontmatter included
4. Update `docs/solutions/INDEX.md` with the new entry
5. Cross-link to related entries via the `related:` frontmatter field
6. Commit the learning (alone or as part of the fix that produced it)

## Quality bar

Apply the test from the skill: *would a future agent reading this cold recognize the situation when it recurs, and resolve it faster?* If no, the learning isn't worth capturing.

---

**Load the skill and propose the doc content. Wait for user confirmation before writing it.**
