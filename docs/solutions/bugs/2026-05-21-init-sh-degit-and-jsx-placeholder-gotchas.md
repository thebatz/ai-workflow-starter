---
title: `init.sh` needed `git init` for `degit` flow, and JSX placeholders need `const` hoisting
date: 2026-05-21
tags: [bootstrap, init, degit, jsx, template, placeholder]
status: active
related: [../conventions/2026-05-06-validate-generated-templates.md]
---

# `init.sh` needed `git init` for `degit` flow, and JSX placeholders need `const` hoisting

## Context

We claimed in `README.md` that the canonical way to bootstrap a project from this template is:

```bash
npx degit thebatz/ai-workflow-starter my-new-app
cd my-new-app
pnpm install
./scripts/init.sh
```

We validated this for the first time by clone-stripping our own template to `/tmp`, running `init.sh` with simulated input, and running the full quality gate. Two issues surfaced — one breaking, one cosmetic — both of which any first consumer would have hit.

## Root cause

### Issue 1 (breaking): `init.sh` assumed a git repo existed

The placeholder-replacement loop in `init.sh` used `git ls-files` to enumerate files:

```bash
git ls-files | while read -r f; do
  # ... sed substitutions ...
done
```

This is the right tool when one exists — it respects `.gitignore` and skips binary tracking by default — but it requires `.git/` to be present. `npx degit` strips `.git` by design (it's how degit differs from `git clone --depth=1`), so the loop ran zero iterations and `init.sh` exited successfully with no substitutions made. The user would see the script "succeed" but every `{{PROJECT_NAME}}` still in place.

Worse failure mode than a hard error: the `chore: initial commit from ai-workflow-starter` commit at the end of `init.sh` would also fail (no git repo), making the script's actual exit point ambiguous to a new user.

### Issue 2 (cosmetic): JSX placeholders wrap as `{"my-test-app"}` after substitution

`app/page.tsx` originally had:

```tsx
<h1>{"{{PROJECT_NAME}}"}</h1>
```

The `{"..."}` wrap exists because raw `{{PROJECT_NAME}}` in JSX gets parsed as an object literal `{PROJECT_NAME}`, which the TypeScript compiler rejects. Wrapping in `{"..."}` makes the placeholder a string literal inside a JSX expression — valid TS, but after `sed` substitutes:

```tsx
<h1>{"my-test-app"}</h1>
```

…the consumer's homepage has unnecessary expression wrapping that reads like a code smell. Not a bug, just clutter that survives all the way into the consumer's first commit.

## Resolution

### Fix 1: `init.sh` auto-`git init`s if needed

Added an idempotent block before the placeholder replacement step:

```bash
if [[ ! -d .git ]]; then
  bold "Initializing git repository..."
  git init --quiet
  git add -A
  green "  Repo initialized; all files staged."
fi
```

This makes `init.sh` work identically for both flows:

- **`git clone`** (skipped — repo already exists)
- **`npx degit`** (initializes a fresh repo, stages everything, then proceeds)

The downstream `git commit` step at the end of `init.sh` keeps working because the repo now exists.

### Fix 2: hoist JSX placeholders to `const`s

Changed the template `app/page.tsx` from inline JSX expressions to module-level consts:

```diff
+const PROJECT_NAME = "{{PROJECT_NAME}}";
+const PROJECT_DESCRIPTION = "{{PROJECT_DESCRIPTION}}";
+
 export default function HomePage() {
   return (
     <main className="container py-24">
-      <h1>{"{{PROJECT_NAME}}"}</h1>
-      <p>{"{{PROJECT_DESCRIPTION}}"}</p>
+      <h1>{PROJECT_NAME}</h1>
+      <p>{PROJECT_DESCRIPTION}</p>
```

The template still typechecks (a `const PROJECT_NAME = "{{PROJECT_NAME}}"` is just a string with curly chars), and after substitution the consumer sees clean code:

```tsx
const PROJECT_NAME = "my-test-app";
const PROJECT_DESCRIPTION = "A test app for validating the starter";

export default function HomePage() {
  return (
    <main className="container py-24">
      <h1>{PROJECT_NAME}</h1>
      <p>{PROJECT_DESCRIPTION}</p>
```

`app/layout.tsx` doesn't have this problem because its placeholders live inside plain string literals (`title: "{{PROJECT_NAME}}"`), not JSX text nodes.

### Validation

End-to-end re-test from `/tmp/awstest-<ts>`:

```
init.sh        ✓ (placeholders swapped, repo initialized, initial commit created)
typecheck      ✓
lint           ✓
build          ✓ (3 static pages)
vitest run     ✓ (pass-with-no-tests)
audit --prod   ✓ (0 vulnerabilities)
```

Placeholder check post-init:

```bash
grep -rn -E '\{\{(PROJECT_NAME|PROJECT_DESCRIPTION|OWNER|REPO|YEAR)\}\}' .
# (no matches)
```

LICENSE: `Copyright (c) 2026 testuser` (both `{{YEAR}}` and `{{OWNER}}` substituted).

## Pattern / heuristic

> **A template repo that you have never bootstrapped from scratch is a template repo that does not work. Validating end-to-end from a degit'd `/tmp` dir is cheap (one command + ~20 seconds for the quality gate) and catches the broken-on-day-one bugs that you can't see from inside the source repo.**

Subsidiary heuristics:

- **Any tool that enumerates files in `init.sh`-style scripts must work in both `.git/`-present and `.git/`-absent worlds.** Either `git init` first, or use `find` (with explicit excludes).
- **JSX text-node placeholders need a level of indirection.** Don't put `{{PLACEHOLDER}}` directly inside JSX children — hoist to a `const` at module scope or use a `data-*` attribute and read it in a hook. The hoist is simpler.
- **Substitution scripts should leave the output prettier than the input, not uglier.** If `sed`'ing your template produces awkward syntax (`{"my-test-app"}`), rework the template so the substituted form reads cleanly.

## Anti-patterns

- **Skipping end-to-end validation because "the source repo builds, so the template must work."** The source repo has placeholders unsubstituted; the consumer's first build is a different code path.
- **Relying on `git ls-files` in bootstrap scripts without confirming the repo exists.** It's silent on failure — exit code 128 with no obvious error if your shell isn't watching.
- **JSX placeholders without the `const` hoist.** Either the template doesn't typecheck, or the consumer inherits unnecessary `{"..."}` wraps.
- **Validating only by reading `init.sh` without running it.** Manual review caught zero of the two issues above; the broken pipeline surfaced both in seconds.

## Forward references

When adding a new file to the template that needs a placeholder:

1. **Plain string literal context** (JSON, TOML, YAML, JS strings, Markdown body): use `{{PLACEHOLDER}}` directly. Safe.
2. **JSX text node context**: hoist to a `const PLACEHOLDER = "{{PLACEHOLDER}}"` at module scope, reference the const in JSX. Safe + readable post-substitution.
3. **TS type position**: don't. Placeholders shouldn't appear in type expressions — they will fail typecheck even if the template builds. If you need a project-specific type, scaffold an `as const` value and `typeof` it.

When adding a new bootstrap step to `init.sh`, run the full degit flow before merging:

```bash
tmp="/tmp/awstest-$(date +%s)"
git clone --depth=1 <repo> "$tmp" && rm -rf "$tmp/.git"
cd "$tmp" && printf 'name\ndesc\nowner\nrepo\nn\n' | bash scripts/init.sh
( cd "$tmp" && pnpm install && pnpm typecheck && pnpm lint && pnpm build )
```

This is the regression test for the template. Worth adding as a script (`scripts/validate-template.sh`) or a GitHub Action once we have CI.
