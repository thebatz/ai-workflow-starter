---
name: ship-pr
description: Take working changes from local tree to a merged pull request. Handles commit, push, PR creation, review, and merge. Use when the user wants to ship, finish, submit, or PR their work.
when: User says "ship it", "create a PR", "open a PR", "submit", "let's merge this", "I'm done"
---

# Ship PR

## When to use

The user has working, tested changes locally and wants them on the default branch.

## Pre-flight checks

1. **Tests pass**: `pnpm typecheck && pnpm lint && pnpm test` — non-negotiable
2. **No `console.log`** left over: `rg 'console\.(log|debug)' --type ts --type tsx` (allow only in `lib/log/`)
3. **No `.only` / `.skip`** in tests: `rg '\\.(only|skip)\\(' --type ts --type tsx`
4. **No leftover TODOs introduced this branch** unless the user explicitly accepts them

If any check fails, surface and stop.

## Procedure

### 1. Survey the change

```bash
git status
git diff --stat
git log --oneline origin/main..HEAD
```

Understand: how many files, how many commits, what's the shape of the work?

### 2. Decide on commit structure

- **Single commit** if the change is atomic
- **Multiple commits** if the change has clear stages (e.g., "add types", "implement feature", "add tests")
- Use the `ce-commit-push-pr` skill from the cached compound-engineering plugin if available — it has a more thorough commit-message generator

### 3. Stage and commit

If unstaged changes exist:

```bash
git add -p   # interactive, lets you split changes
# or for full file additions:
git add .
```

Then commit with a Conventional Commits message:

```bash
git commit -m "feat(blog): add article detail route with related posts

- Add GROQ query for related-by-tag fetch
- Add ArticleDetail component with PortableText rendering
- Add tests covering happy path and 404
"
```

**Commit message rules**:

- Type: `feat`, `fix`, `chore`, `docs`, `test`, `refactor`, `perf`, `style`, `ci`, `build`
- Scope (optional but encouraged): the area of the codebase affected
- Subject: imperative, lowercase, no trailing period, ≤ 72 chars
- Body: explain *why*, not *what*. Bullet the *what* if helpful.

### 4. Push

```bash
git push -u origin HEAD
```

Use `-u` on the first push for the branch.

### 5. Create the PR

Use the GitHub MCP if configured; otherwise `gh pr create`:

```bash
gh pr create --title "feat(blog): add article detail route" --body "$(cat <<'EOF'
## Summary
- Adds the article detail route at `/blog/[slug]`
- Wires GROQ queries for the article and related-by-tag list
- Covers happy path and 404 with tests

## How to verify
1. `pnpm dev`
2. Add an article in `/studio`
3. Visit `/blog/<slug>` — content renders
4. Visit `/blog/nonexistent` — 404

## Risks
- New dependency on the `tags` field being present in existing articles. Backfilled via migration in commit X.

## Out of scope
- Comments / reactions (separate ticket)
EOF
)"
```

**PR description rules**:

- **Lead with the value**, not the implementation
- **How to verify**: explicit steps a reviewer can follow
- **Risks**: be honest about what could break
- **Out of scope**: prevent reviewers from asking "what about X?"
- Skip sections that don't apply rather than padding with "N/A"

### 6. Self-review

Open the PR in the browser (or `gh pr view --web`) and read it as if you were the reviewer. Look for:

- Files that shouldn't be there (`.env.local`, `.DS_Store`, generated artifacts)
- Hunks that are unrelated to the stated purpose
- Diff hunks that look ugly when isolated (often signals over-coupling)

If something is off, push a fixup commit and force-push (`git push --force-with-lease`) — only on a feature branch, never on shared branches.

### 7. Wait for CI

```bash
gh pr checks --watch
```

If CI fails:
- Read the log
- Fix locally
- Push another commit
- Don't merge with red CI under any circumstance

### 8. Merge

```bash
gh pr merge --squash --delete-branch
```

Use `--squash` for clean history unless the team prefers merge commits or rebase.

### 9. Clean up locally

```bash
git checkout main
git pull
git branch -D <feature-branch>   # if not auto-deleted
```

### 10. Capture a learning if appropriate

If the PR taught you something non-obvious — about the codebase, the framework, the deployment, the review process — capture it via the `compound-learning` skill.

## Anti-patterns

- "Quick fix on main" — never. Always a branch, always a PR.
- Force-pushing to a branch that has reviewer comments without preserving the comment context (use `--force-with-lease` and notify the reviewer)
- Merging your own PR without at least one human review for non-trivial changes
- Merging with red CI ("the test is flaky") — fix the flake, then merge
- PR descriptions that say "see commits" — write the description for a reader who won't read commits
