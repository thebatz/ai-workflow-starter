---
name: deploy-to-vercel
description: Take a project from working locally to deployed on Vercel — first deploy or env var sync. Use when the user wants to deploy, ship, or troubleshoot a Vercel deployment.
when: User says "deploy", "ship to Vercel", "first deploy", "sync env vars", "promote to production"
---

# Deploy to Vercel

## When to use

The user is ready to deploy the project for the first time, OR they need to sync environment variables, OR they want to promote a preview to production.

## Pre-flight checks

1. `vercel` CLI installed and authenticated: `vercel whoami`
2. Project linked: `.vercel/project.json` exists. If not, run `vercel link`.
3. Working tree clean OR they explicitly want to deploy uncommitted changes.
4. `pnpm build` succeeds locally — never deploy a known-broken build.

If any check fails, surface the remediation and stop.

## First deployment

### 1. Verify build locally

```bash
pnpm typecheck && pnpm lint && pnpm test && pnpm build
```

Stop on any failure.

### 2. Sync env vars

For each variable in `.env.local`, add to Vercel:

```bash
vercel env add <VAR_NAME> production
vercel env add <VAR_NAME> preview
vercel env add <VAR_NAME> development
```

Or, if many variables exist, batch-import:

```bash
vercel env pull .env.production.local   # pulls existing
# manually compare with .env.local, add missing ones
```

Use the Vercel MCP `add_env_to_project` tool when available — it's typed and avoids interactive prompts.

### 3. First preview deploy

```bash
vercel
```

This creates a preview deployment. Open the URL it prints and verify:
- Home page renders
- Any data-backed routes render with content
- No console errors
- Network panel shows fetches succeeding

If something is broken, capture the error from `vercel logs <DEPLOYMENT_URL>` and fix locally first — never patch in Vercel's dashboard.

### 4. Promote to production

```bash
vercel --prod
```

Or alias an already-tested preview:

```bash
vercel promote <PREVIEW_URL>
```

### 5. Configure custom domain (optional)

```bash
vercel domains add <example.com>
vercel alias <DEPLOYMENT_URL> <example.com>
```

DNS: point the apex `A` record to `76.76.21.21` and `www` `CNAME` to `cname.vercel-dns.com`.

### 6. Set up branch deployment rules

In Vercel project settings (or via MCP):
- Production branch: `main`
- Preview deployments: all other branches (default)
- Comments: enable Vercel Comments for design feedback

### 7. Capture a learning if anything was non-obvious

E.g., "we needed to set `NODE_VERSION=20` explicitly because Vercel defaulted to 18", or "image optimization required a specific `next.config.ts` remotePatterns entry for our CDN host".

## Env var sync (when adding new vars)

When a new env var appears in `.env.local`:

```bash
vercel env add <NEW_VAR> production
vercel env add <NEW_VAR> preview
vercel env add <NEW_VAR> development
```

Then redeploy:

```bash
vercel --prod
```

To pull Vercel's current env vars locally:

```bash
vercel env pull .env.local
```

(Be careful — this overwrites your local file.)

## Promote a preview to production

If a preview is verified and you want it live without rebuilding:

```bash
vercel promote <PREVIEW_URL_OR_DEPLOYMENT_ID>
```

Faster than `vercel --prod` because it reuses the build artifact.

## Rollback

```bash
vercel rollback   # interactive
# or
vercel rollback <PREVIOUS_DEPLOYMENT_URL>
```

## Anti-patterns

- Editing env vars in the Vercel dashboard but forgetting to update `.env.example`
- Promoting a preview to production without testing it
- Deploying with a failing local build "to see if it works on Vercel" (it won't)
- Putting secrets in `NEXT_PUBLIC_*` vars (those are exposed to the client bundle)
- Hard-coding Vercel deployment URLs in code or env vars — use `VERCEL_URL` (set automatically by Vercel)

## When deployment fails

1. `vercel logs <DEPLOYMENT_URL>` — read the build log
2. Reproduce locally with `pnpm build` — fix the root cause locally
3. Common failures:
   - Missing env var → check Vercel project settings
   - Type error caught by `next build` but not `pnpm typecheck` (rare) → align scripts
   - Edge runtime incompatibility → check the function isn't using Node-only APIs
   - Build timeout → optimize bundle, consider `output: 'standalone'`
