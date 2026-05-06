---
title: Lazy-init external service clients so `next build` works without secrets
date: 2026-05-06
tags: [nextjs, build, environment-variables, pattern, cms, auth, database]
status: active
related: []
---

# Lazy-init external service clients so `next build` works without secrets

## Context

When wiring an external-service client (Sanity, Stripe, Resend, a database, an auth provider, etc.) into a Next.js 16 app, the natural-feeling pattern is a top-level `const client = createClient({ projectId: process.env.X })` in a `lib/` module. That works at runtime — but it breaks `pnpm build` whenever the env var is absent (CI runs without secrets, fresh `npx degit` clones, downstream consumers, anyone running build on a feature branch without local `.env.local`).

Two failure shapes appear:

- **Module-load throw** (worst): `if (!process.env.X) throw new Error(...)` at the top level kills `next build` during page-data collection.
- **Prerender throw** (still bad): even with lazy `getClient()`, a Server Component that calls `getClient().fetch(...)` at render time throws during static generation when env vars are missing.

## Root cause

Next 16 evaluates page modules and prerenders static routes **at build time**. Anything that requires runtime config (env vars, network access, secrets) must defer execution to actual request time, OR gracefully short-circuit when the config is missing.

## Resolution

Three-layer pattern. Apply it to every external-service client:

**1. Lazy, memoized client factory** in `lib/<service>/client.ts`:

```ts
import { createClient, type ServiceClient } from "<service-sdk>";

let cached: ServiceClient | undefined;

export function isServiceConfigured(): boolean {
  return Boolean(process.env.SERVICE_PROJECT_ID);
}

export function getClient(): ServiceClient {
  if (cached) return cached;

  const projectId = process.env.SERVICE_PROJECT_ID;
  if (!projectId) {
    throw new Error("Missing SERVICE_PROJECT_ID — set it in .env.local");
  }
  cached = createClient({ projectId /* ... */ });
  return cached;
}
```

**2. Conditional spread for optional auth tokens** to satisfy `exactOptionalPropertyTypes`:

```ts
const token = process.env.SERVICE_TOKEN;
cached = createClient({
  projectId,
  ...(token ? { token } : {}),
});
```

**3. Graceful fetchers** in `lib/<service>/<resource>.ts`:

```ts
import { getClient, isServiceConfigured } from "./client";

export async function getAllItems(): Promise<Item[]> {
  if (!isServiceConfigured()) return [];   // build-time-safe default
  return getClient().fetch(/* ... */);
}

export async function getItemBySlug(slug: string): Promise<Item | null> {
  if (!isServiceConfigured()) return null;
  return getClient().fetch(/* ... */, { slug });
}
```

The page renders its empty/not-found state during prerender, real data flows in once env vars are configured.

## Pattern / heuristic

> **Whenever a Next.js module touches a secret-bearing external service, defer client creation behind a `getClient()` factory AND make the public fetchers short-circuit to safe defaults when `is<Service>Configured()` returns false.**

This keeps three guarantees:

1. `pnpm build` succeeds in CI/cold-clone with no secrets.
2. The empty-state UI is exercised during build (catches missing-state bugs early).
3. Real failures (configured but wrong token) surface at request time with a clear message.

## Anti-patterns

- **Top-level `throw` at module load** — kills `next build`, no recovery.
- **Top-level `const client = createClient(...)`** — even without throw, instantiates with garbage values; failures surface deep in fetch stack traces.
- **Marking every data route `dynamic = 'force-dynamic'`** to dodge prerender — works but loses static optimization for legitimately-static pages and hides the real problem.
- **Committing real env values to `.env.example`** to "fix" build — leaks secrets and trains the wrong reflex.

## Forward references

When adding new bricks (CMS, auth, payments, email, analytics, vector DB), apply this pattern from the start. If a brick's SDK forces eager initialization with no lazy escape, that's a flag — wrap it yourself or pick a different SDK.

The first symptom that this pattern is missing is usually a build error like:

```
Error occurred prerendering page "/<route>". Read more: https://nextjs.org/docs/messages/prerender-error
Error: Missing <ENV_VAR> — set it in .env.local.
```

When you see that, the fix is always the same shape: lazy + short-circuit.
