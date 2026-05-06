---
title: Tailwind v4 needs `@tailwindcss/postcss` (not `tailwindcss`) in `postcss.config`
date: 2026-05-06
tags: [tailwind, tailwind-v4, postcss, nextjs, build, migration]
status: active
related: []
---

# Tailwind v4 needs `@tailwindcss/postcss` (not `tailwindcss`) in `postcss.config`

## Context

`pnpm build` failed during a Next.js 16 production build:

```
./app/globals.css
Error evaluating Node.js code
Error: Cannot find module '@tailwindcss/postcss'
```

The same root cause cascaded into a `pnpm vitest run` failure, because vitest evaluates CSS imports through PostCSS during environment setup.

`postcss.config.mjs` correctly *referenced* `@tailwindcss/postcss`, but the package was not declared in `devDependencies`. The Tailwind v3 → v4 migration moved the PostCSS plugin into a separate package; configs written for v3 (`{ plugins: { tailwindcss: {}, autoprefixer: {} } }`) silently break.

## Root cause

In Tailwind v3, the PostCSS plugin shipped inside the main `tailwindcss` package — your config did `require('tailwindcss')` and it worked. In Tailwind v4, that integration was extracted into `@tailwindcss/postcss`. The main `tailwindcss` package still exists (it's the engine), but it's no longer a valid PostCSS plugin entry.

Bumping `tailwindcss` from `^3.x` to `^4.0.0` does **not** transitively pull in `@tailwindcss/postcss` — it must be added as a separate devDep.

## Resolution

Two changes:

**1. Add the missing devDep to `package.json`:**

```json
{
  "devDependencies": {
    "@tailwindcss/postcss": "^4.0.0",
    "tailwindcss": "^4.0.0"
  }
}
```

Run `pnpm install`.

**2. Reference it in `postcss.config.mjs`:**

```js
const config = {
  plugins: {
    "@tailwindcss/postcss": {},
    autoprefixer: {},
  },
};

export default config;
```

(Note: assigning to a `const` first satisfies `import/no-anonymous-default-export`.)

**Bonus: keeping a v3-style JS config working under v4.** Tailwind v4 is CSS-first by default — the `tailwind.config.ts` file is **not** auto-loaded. To preserve a v3-style JS config (theme tokens, content paths) without migrating to CSS-first, add an `@config` directive at the top of `app/globals.css`:

```css
@import "tailwindcss";
@config "../tailwind.config.ts";
```

Without this, your custom color tokens (`bg-primary`, `text-muted-foreground`, etc.) silently won't apply — the build succeeds but the UI looks wrong.

## Pattern / heuristic

> **Tailwind major-version bumps almost always require config changes that `pnpm install` cannot detect. After any `tailwindcss` major bump, re-read the upgrade guide and run `pnpm build` immediately.**

Specifically for v4:

- PostCSS plugin moved → `@tailwindcss/postcss`
- CSS-first config is the default → v3 JS configs need an explicit `@config` directive to be picked up
- `@tailwind base/components/utilities` → replaced with a single `@import "tailwindcss"`

## Anti-patterns

- **Pinning to `^4.0.0` but leaving the v3 PostCSS plugin reference** — the build error is non-obvious because the missing module is the *new* package name.
- **Ignoring the build error and using `dev` mode only** — `next dev` with Turbopack may behave differently from `next build`; production failures hide until deploy.
- **"It worked before pnpm install"** — yes, because the old node_modules still had the old layout. Trusting that state is unsafe.
- **Migrating to CSS-first config in the same change as the version bump** — too much change at once. Get the build green first with `@config` pointing at the legacy JS file, then migrate to CSS-first as a separate, focused change.

## Forward references

If `pnpm build` ever fails with `Cannot find module '@tailwindcss/postcss'` after a Tailwind upgrade, check `package.json` first — the most likely cause is that the package was never installed, not that there's a config typo.

If theme tokens silently stop applying after upgrading, check `app/globals.css` for the `@config` directive — that's the signal Tailwind v4 needs to look at the JS config.

When migrating to a fully CSS-first Tailwind v4 config (no JS file), capture that as a separate learning — there are gotchas around design-token mapping and `darkMode` configuration that don't surface until you try.
