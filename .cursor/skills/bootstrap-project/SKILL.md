---
name: bootstrap-project
description: Scaffold a new application from this template, replacing placeholders, linking Vercel, and creating the GitHub repo. Use when starting a fresh project from ai-workflow-starter or when running ./scripts/init.sh has been requested.
when: User says "bootstrap", "set up the project", "init this template", or has just cloned/`degit`'d the template
---

# Bootstrap project

## When to use

The user has a freshly cloned copy of `ai-workflow-starter` (or has just run `npx degit ...`) and needs to turn it into a working, deployable application bound to their Vercel account and GitHub repo.

## Pre-flight checks

Before running any setup steps, confirm:

1. `pnpm` is installed (`pnpm --version`). If not, instruct the user to install it.
2. `vercel` CLI is installed and authenticated (`vercel whoami`). If not, run `npm i -g vercel && vercel login`.
3. `gh` CLI is authenticated (`gh auth status`). If not, run `gh auth login`.
4. The current directory is the cloned template — verify by checking for `AGENTS.md`, `.cursor/`, and `docs/architecture.md`.

If any check fails, surface the exact remediation command and stop until resolved.

## Procedure

### 1. Install dependencies

```bash
pnpm install
```

### 2. Replace template placeholders

Search for and replace these tokens across the repo (excluding `.git/`, `node_modules/`, lockfiles):

| Placeholder               | Replace with                                | Source                    |
| ------------------------- | ------------------------------------------- | ------------------------- |
| `{{PROJECT_NAME}}`        | The project's slug name                     | Ask the user              |
| `{{PROJECT_DESCRIPTION}}` | One-line project description                | Ask the user              |
| `{{OWNER}}`               | GitHub owner (user or org)                  | `gh api user --jq .login` |
| `{{REPO}}`                | Repo name (defaults to project slug)        | Ask the user              |
| `{{YEAR}}`                | Current year for the LICENSE copyright line | `date +%Y`                |

Use `rg -l '{{PROJECT_NAME}}'` to find files first, then `StrReplace` with `replace_all: true` per file.

Files with placeholders include: `package.json`, `app/layout.tsx` metadata, `app/page.tsx`, `LICENSE`. (`scripts/init.sh` substitutes all of them in one pass.)

### 3. Initialize git history (if not done)

```bash
git status   # if no commits yet:
git add .
git commit -m "chore: initial commit from ai-workflow-starter"
```

### 4. Create the GitHub repo and push

```bash
gh repo create <OWNER>/<REPO> --private --source=. --remote=origin --push
```

Use `--public` if the user explicitly wants public.

### 5. Link Vercel

```bash
vercel link
```

Follow prompts: scope → project name. **Do not** deploy yet — that's the `deploy-to-vercel` skill's job.

### 6. Sync project env vars to Vercel (if any exist)

For each variable in `.env.local`, sync to Vercel's environments:

```bash
vercel env add <VAR_NAME> production
vercel env add <VAR_NAME> preview
vercel env add <VAR_NAME> development
```

The `deploy-to-vercel` skill has a more thorough version of this with sync via `vercel env pull`.

The starter ships without any product env vars (no CMS, no auth pre-wired). Vars accumulate as the user adds bricks (CMS, auth, analytics, etc.).

### 7. Verify

```bash
pnpm typecheck
pnpm lint
pnpm test
pnpm build       # confirm production build succeeds
pnpm dev         # in a background terminal, then visit http://localhost:3000
```

If any step fails, surface the error and stop.

### 8. Capture a baseline learning

After successful bootstrap, prompt the agent to use the `compound-learning` skill to capture any quirks or decisions made during this bootstrap (e.g., "we chose Tailwind v4's CSS-first config over the legacy JS config", or "we pinned Node 20 because Next 16 + Vercel default mismatch").

## Adding bricks after bootstrap

The starter is intentionally minimal. Bricks the user is likely to add as separate work:

- **CMS** — Sanity, MDX in repo, Payload, Contentlayer. Add the schema/client under `lib/cms/`, content routes under `app/`, and capture the procedure as a new skill (`add-cms-collection` or similar).
- **Auth** — Clerk (Vercel Marketplace native), NextAuth, Auth0, Descope.
- **Database** — Neon Postgres, Upstash Redis (both Vercel Marketplace).
- **Email** — Resend, Loops.
- **Analytics** — Vercel Analytics, PostHog, Plausible.

Each brick should ship with its own skill, env vars in `.env.example`, and a `docs/solutions/` learning if anything was non-obvious.

## Anti-patterns

- Running `vercel deploy` during bootstrap — defer to `deploy-to-vercel` skill
- Replacing placeholders without verifying via `rg` first (you might miss some)
- Committing `.env.local` (it's in `.gitignore` — verify before committing)
- Skipping the verify step ("it'll work on Vercel") — false economy
- Adding multiple bricks in the same PR — each brick is a separate, reviewable change
