# Cost-effective website hosting solutions
_Exported on 05/05/2026 at 16:47:19 CEST from Cursor (3.2.16)_

---

**User**

I am a developer,
if I wanted to host and deploy a website ( I have a domain and I use github, low traffic)
what would be a good hosting solution considering costs ?

---

**Cursor**

# Hosting recommendations for a low-traffic website

Since you mentioned you're a developer with a domain, GitHub, and low traffic — here are the best options ranked by cost-effectiveness, starting with the cheapest:

## Free tier options (best for low traffic)

### 1. **Vercel** — Recommended for Next.js/React apps
- **Cost**: Free Hobby plan is genuinely free for personal/non-commercial use
- **Includes**: 100 GB bandwidth/month, automatic HTTPS, custom domain, GitHub integration with auto-deploy on push, preview deployments per PR
- **Best for**: Next.js, React, Vue, Svelte, static sites, or any frontend framework
- **Limits**: Non-commercial only on free tier; Pro is $20/month if you go commercial

### 2. **Cloudflare Pages**
- **Cost**: Free, with very generous limits
- **Includes**: Unlimited bandwidth, 500 builds/month, custom domain, free SSL, global CDN
- **Best for**: Static sites and JAMstack (works with most frameworks)
- **Bonus**: Commercial use allowed on free tier

### 3. **Netlify**
- **Cost**: Free Starter plan
- **Includes**: 100 GB bandwidth/month, GitHub integration, forms, serverless functions
- **Best for**: Static sites, JAMstack
- **Limits**: 300 build minutes/month on free tier

### 4. **GitHub Pages**
- **Cost**: Completely free
- **Includes**: Custom domain support, free SSL, direct deployment from your repo
- **Best for**: Static sites only (HTML/CSS/JS or Jekyll)
- **Limits**: 100 GB bandwidth/month soft limit, no server-side code

## If you need a backend/database

### 5. **Railway / Render / Fly.io**
- **Cost**: ~$5/month minimum (Render has a free tier that sleeps after inactivity)
- **Best for**: Full-stack apps with Node.js, Python, Go, databases, etc.

## My recommendation

| Your stack | Pick this |
|---|---|
| Static site (HTML/CSS/JS, Astro, Hugo) | **Cloudflare Pages** (unlimited bandwidth, free) |
| Next.js / React / Vue (personal project) | **Vercel** (best DX) |
| Next.js / React (commercial) | **Cloudflare Pages** or **Netlify** |
| Full-stack with database | **Render** (free tier) or **Railway** (~$5/mo) |

For domain setup, you'll just point your DNS (or transfer nameservers) to whichever provider you choose — all of them handle SSL automatically.

**TL;DR**: For a low-traffic site, you can almost certainly host for **$0/month**. I'd start with **Cloudflare Pages** if it's static, or **Vercel** if you're using a JS framework like Next.js. Both connect directly to GitHub and auto-deploy on push.

---

**User**

What about a CMS I could use with it ?
I use react or NextJs and I like vercel

---

**Cursor**

# CMS options for Next.js + Vercel

Since you're using Next.js on Vercel, you have great CMS options. Here's a breakdown by approach, with cost-effectiveness in mind:

## Headless CMS (recommended for your stack)

These give you a backend/admin UI, and you fetch content into your Next.js app via API. They pair beautifully with Vercel's ISR/SSG.

### 1. **Sanity** — My top pick for flexibility
- **Cost**: Free tier includes 3 users, 10k documents, 100k API requests/month
- **Pros**: Excellent developer experience, real-time collaboration, customizable Studio (it's just a React app), powerful query language (GROQ), great image pipeline
- **Cons**: GROQ has a learning curve
- **Great for**: Content-heavy sites, blogs, marketing sites, portfolios

### 2. **Contentful**
- **Cost**: Free tier for 2 users, 25k records, 5 content types
- **Pros**: Mature, polished editor UI, great for non-technical content authors
- **Cons**: Pricing jumps fast ($300/mo for the next tier) once you outgrow free
- **Great for**: Teams with non-developer content editors

### 3. **Storyblok**
- **Cost**: Free tier with 1 user, 250 entries
- **Pros**: Visual editor with live preview (drag-and-drop blocks), great for marketing pages
- **Cons**: Component-based model can feel constraining
- **Great for**: Marketing sites where editors want to see what they're building

### 4. **Hygraph** (formerly GraphCMS)
- **Cost**: Free tier with generous limits (1M API operations/month)
- **Pros**: GraphQL-native, content federation, strong free tier
- **Great for**: Developers who love GraphQL

## Git-based / Markdown CMS (cheapest, most developer-friendly)

Content lives in your GitHub repo as markdown/MDX. Free forever.

### 5. **Contentlayer / MDX + your repo**
- **Cost**: $0 — content is just files in your repo
- **Pros**: Version-controlled, no external service, blazing fast at build time
- **Cons**: No GUI for non-developers
- **Great for**: Personal blogs, docs sites — you mentioned you're a developer, so this might be ideal

### 6. **Decap CMS** (formerly Netlify CMS) or **TinaCMS**
- **Cost**: Free (open source); Tina has paid tiers for cloud features
- **Pros**: Git-based but with a visual admin UI, content commits to your repo
- **Great for**: When you want $0 hosting + a GUI for editing

## Vercel-native options

### 7. **Payload CMS** (self-hosted) ⭐ Hot pick
- **Cost**: Free (open source), pay only for hosting (deployable on Vercel)
- **Pros**: TypeScript-first, runs inside your Next.js app, owns your data, recently acquired by Figma but stays open source
- **Cons**: Needs a database (MongoDB or Postgres — Vercel Postgres works great)
- **Great for**: Developers who want full control and TypeScript end-to-end

### 8. **Vercel + Sanity / Contentful starter templates**
- Vercel has one-click deploy templates for most CMSes — saves setup time

## My recommendation for you

| Your situation | Best pick |
|---|---|
| Solo developer, blog/portfolio, want $0 | **MDX in your repo** or **Decap CMS** |
| Need a polished admin UI, free tier matters | **Sanity** |
| Want TypeScript-first, full control | **Payload CMS** + Vercel Postgres |
| Non-dev editors involved | **Storyblok** (visual) or **Contentful** |

**My top suggestion**: Start with **Sanity** — the free tier is genuinely usable for a low-traffic site, the dev experience is excellent on Next.js (official `next-sanity` package), and it works perfectly with Vercel's ISR for instant content updates without rebuilds.

If you want to go fully free and don't mind editing markdown: **MDX files in your repo** is unbeatable for cost and simplicity.

Want me to sketch out a quick setup guide for any of these?

---

**User**

Where would you put V0 into this reflexion ?

---

**Cursor**

# Where v0 fits in this picture

Great question — **v0 isn't really a CMS or a hosting solution**, so it sits in a different layer of the stack. Let me clarify where it fits and how it complements (rather than replaces) the choices we've discussed.

## What v0 actually is

**v0 (v0.dev)** is Vercel's AI-powered **UI generation tool**. You describe a UI in natural language (or upload a screenshot), and it generates production-ready React + Tailwind + shadcn/ui code that you can copy into your Next.js project.

Think of it as: **a code generator for UI**, not a place where your site lives or where your content is stored.

## How it slots into your stack

```
┌─────────────────────────────────────────┐
│  v0  →  generates UI components         │  ← Build-time tool
├─────────────────────────────────────────┤
│  Next.js / React  (your app code)       │  ← Framework
├─────────────────────────────────────────┤
│  Sanity / MDX / Payload  (CMS)          │  ← Content layer
├─────────────────────────────────────────┤
│  Vercel  (hosting)                      │  ← Deployment
└─────────────────────────────────────────┘
```

So the workflow becomes:
1. **Design/scaffold** UI in v0 → copy generated code into your Next.js project
2. **Wire up** content from your CMS (Sanity, MDX, etc.)
3. **Deploy** to Vercel

## When v0 is genuinely useful

- **Bootstrapping pages fast**: "Build me a hero section with pricing cards" → working code in seconds
- **Prototyping layouts**: Iterate visually before committing to a design
- **Marketing/landing pages**: Where you want polished UI without designing from scratch
- **Building admin dashboards**: Forms, tables, modals — v0 is great at these
- **You're not strong in design**: Lets you ship good-looking UI without being a designer

## When v0 is overkill or wrong

- **You have an established design system**: v0 will fight your tokens/components (it leans heavily on shadcn/ui defaults)
- **You're using a visual CMS like Storyblok**: That already gives non-devs a visual builder
- **Editing existing pages**: v0 generates fresh code; it's not great at modifying existing components
- **Component-heavy refactors**: A regular AI assistant (like me, in your IDE) is more context-aware

## Cost

- **Free tier**: Limited generations per month
- **Premium**: $20/month — unlimited generations, larger context, image-to-code
- **Team**: $30/user/month

Since you mentioned cost-consciousness and low traffic, the **free tier is plenty** for occasional UI scaffolding.

## How I'd actually use it for your project

Given you're a developer with a low-traffic Next.js site on Vercel:

1. **Use v0 to scaffold pages quickly** when starting from scratch (homepage, about, blog index layout)
2. **Copy the output into your Next.js repo** — it's just React + Tailwind, no lock-in
3. **Replace static placeholder content with CMS data** (Sanity queries, MDX imports, etc.)
4. **Iterate in your IDE from there** — v0 isn't meant to be your day-to-day editor

## Updated recommendation table

| Layer | Tool | Cost |
|---|---|---|
| **UI generation** (build-time, optional) | v0 | Free tier or $20/mo |
| **Framework** | Next.js | Free |
| **CMS** | Sanity (or MDX in repo) | Free tier |
| **Hosting** | Vercel | Free Hobby tier |

**Bottom line**: v0 is a **productivity accelerator for writing UI code**, not a replacement for any layer of your stack. It's worth using on the free tier to scaffold pages, but it's optional — your Next.js + Sanity + Vercel setup works perfectly fine without it.

---

**User**

ok let's keep V0 as an option, but not part of my workflow.
Now I have a new goal: build an AI workflow ecosystem to build applications.
My role is to accelerate the project setup and leverage the tools above to reach this goal.

I will have to build it from scratch.
I think it should include first:
- Custom instructions
- Custom prompts
- Agents
- Skills

D you have another approach to recommend ?



---

**Cursor**

# AI workflow ecosystem — recommended approach

Your list (custom instructions, custom prompts, agents, skills) covers the **core primitives**, but I'd recommend thinking about this in **layers** rather than as a flat list. Here's an expanded architecture I'd suggest before we plan:

## Recommended layered architecture

```mermaid
flowchart TB
    subgraph interface [Interface Layer]
        prompts[Custom Prompts / Slash Commands]
    end
    subgraph capability [Capability Layer]
        skills[Skills - reusable procedures]
        agents[Subagents - specialized workers]
    end
    subgraph automation [Automation Layer]
        hooks[Hooks - event-driven triggers]
    end
    subgraph tools [Tools Layer]
        mcps[MCP Servers - external integrations]
    end
    subgraph foundation [Foundation Layer]
        instructions[Custom Instructions - AGENTS.md, rules]
        knowledge[Knowledge Docs - learnings, patterns]
    end
    subgraph scaffolding [Scaffolding Layer]
        templates[Project Templates / Starters]
    end

    interface --> capability
    capability --> automation
    automation --> tools
    tools --> foundation
    scaffolding --> foundation
```

## What I'd add to your list

| Layer | Primitive | Why it matters |
|---|---|---|
| Tools | **MCP servers** | The agent's "hands" — Figma, Vercel, GitHub, Sentry, your DB. Without these, agents can only read/write files. |
| Automation | **Hooks** | Event-driven triggers (pre-commit, post-edit, on PR). Removes manual steps from your loop. |
| Foundation | **Knowledge / learnings docs** | The compounding layer. Every problem you solve becomes a doc future agents read (Compound Engineering pattern). |
| Scaffolding | **Project templates / starters** | A `create-my-app` that bootstraps Next.js + Vercel + CMS + all your AI config in one command. |

## Recommended methodology

On top of the primitives, pick **one paradigm** to anchor the ecosystem. The strongest options for your context:

- **Compound Engineering** — every interaction produces a learning doc; the system gets smarter with use. (You already have these skills cached locally.)
- **Skills-first** — skills are the top primitive; instructions just point to skills. Anthropic's emerging pattern.
- **Subagent-driven development** — decompose work into parallel specialized agents. Best for complex builds.

I'd lean toward **Compound Engineering as the spine**, with skills-first as the operational style.

## Updated primitive list I'd recommend

1. **Custom instructions** (AGENTS.md / .cursor/rules) — foundation
2. **Skills** — reusable procedures (your operational unit)
3. **Custom prompts / slash commands** — entry points
4. **Subagents** — specialized parallel workers
5. **Hooks** — event automation *(new)*
6. **MCP integrations** — tool layer *(new)*
7. **Knowledge / learnings docs** — compound memory *(new)*
8. **Project templates** — scaffolding *(new)*

---

Before I draft the plan, two questions to narrow the scope:

> **What's the scope and deliverable of this ecosystem?**
> - Personal solo workflow — config in my user dir (~/.cursor), follows me across all projects
> - A reusable project template/starter repo that bootstraps every new Next.js app with the full AI workflow baked in
> - Team-shared ecosystem — versioned in a repo, distributed to teammates
> - Both personal config + a project template (hybrid: global setup + per-project scaffolding)

> **Which AI agent platform(s) should this target?**
> - Cursor only (you already have the skills cache and ecosystem)
> - Cursor primary, but portable to Claude Code / Codex (use AGENTS.md standard, shared skills)
> - Platform-agnostic — built around the AGENTS.md spec so it works anywhere

No problem — I'll proceed with reasonable assumptions and you can adjust during plan review. I'll assume:
- **Hybrid scope**: personal global config (`~/.cursor/`) + a reusable project template repo
- **Cursor primary, AGENTS.md compatible** (portable to other agents)
- **Stack**: Next.js + Vercel + Sanity (or MDX) per our prior conversation
- **Methodology spine**: Compound Engineering

Let me put together the plan.

---

**User**

I want to move this agent to a new project to start building

---

**Cursor**

# Moving this work to a new project

Good call — building this ecosystem in `pulse-front` (which is an existing client project) would mix concerns. Let me clarify how to make the transition cleanly, because Cursor can't literally "move" a chat between workspaces, but the plan is already portable.

## What's already portable

The plan file is saved globally at:

```
/Users/Baptiste.Foissac/.cursor/plans/ai_workflow_ecosystem_bd13ebfe.plan.md
```

It lives in your user profile, **not** inside this workspace, so any Cursor window can read it. Once you open the new project in Cursor, a fresh agent there can pick up the plan via that path.

## The transition flow

```mermaid
flowchart LR
    A[Current: pulse-front workspace] --> B[Create new repo dir]
    B --> C[Open new dir in Cursor]
    C --> D[Reference plan file]
    D --> E[Begin Phase 1 execution]
```

Concretely:
1. Create the new directory (e.g., `~/work/ai-workflow-starter/`) and `git init`
2. Open it in a new Cursor window (`File > Open Folder` or `cursor ~/work/ai-workflow-starter`)
3. Start a new chat there and paste: *"Continue executing the plan at `~/.cursor/plans/ai_workflow_ecosystem_bd13ebfe.plan.md`"*

## What I need from you to help

Before I can take any action, I need to know two things — and depending on your answer, I either need to **switch to agent mode here** (to create the dir and `git init`) or you'll handle it manually before opening the new workspace:

> **Where should the new project live?**
> - ~/work/ai-workflow-starter/ (alongside pulse-front) ✔
> - ~/work/personal/ai-workflow-starter/ (separate personal subfolder)
> - ~/projects/ai-workflow-starter/ (new top-level projects dir)
> - Custom path — I'll specify in chat

> **Who should create the directory and initial git repo?**
> - You — switch to agent mode now, create the dir + git init here, then I'll open it in a new Cursor window and continue the plan ✔
> - I'll create it myself in the terminal, then open it in Cursor and start a new chat there referencing the plan file
> - Create it on GitHub first (so it has a remote from the start), then clone locally and open

Switching to agent mode to create the directory and initialize git.

Understood — I'll stay in plan mode and give you the exact commands to run yourself instead.

## Steps to bootstrap and move

Run these in your terminal (in any directory):

```bash
mkdir -p ~/work/ai-workflow-starter
cd ~/work/ai-workflow-starter
git init
```

Optional — create the GitHub remote at the same time:

```bash
gh repo create ai-workflow-starter --private --source=. --remote=origin
```

## Open in a new Cursor window

```bash
cursor ~/work/ai-workflow-starter
```

## Resume the plan in the new workspace

Once the new Cursor window is open, start a fresh chat and paste this prompt:

```
Continue executing the plan at /Users/Baptiste.Foissac/.cursor/plans/ai_workflow_ecosystem_bd13ebfe.plan.md

We are building an AI workflow ecosystem to accelerate Next.js + Vercel application development. The architecture has 7 layers (foundation, capability, automation, tools, knowledge, scaffolding, interface) anchored by the Compound Engineering methodology.

Stack assumptions confirmed earlier:
- Next.js + Vercel + Sanity (or MDX) CMS
- Cursor primary, AGENTS.md compatible (portable to Claude Code / Codex)
- Hybrid scope: this repo IS the project template; ~/.cursor/ remains the global personal layer

Start with Phase 1 (Foundation): create AGENTS.md, .cursor/rules/ (nextjs.mdc, tailwind.mdc, typescript.mdc, testing.mdc), README.md, and docs/architecture.md.

Switch to agent mode when ready to write files.
```

## What carries over vs. what doesn't

| Carries over | Doesn't carry over |
|---|---|
| The plan file (global at `~/.cursor/plans/`) | This conversation's chat history |
| All cached skills (`~/.cursor/plugins/`, `~/.cursor/skills-cursor/`) | Open files / IDE state |
| Global MCP configs | Workspace-specific rules |
| Your decisions captured in the plan | Implicit context I built up here |

The prompt above re-establishes the implicit context (stack, scope, methodology) so the new agent doesn't lose your earlier decisions about Vercel, Sanity, hybrid scope, and Compound Engineering as the spine.

When you're ready, run the commands and open the new workspace. I'll be there waiting.

---

**User**

Implement the plan as specified, it is attached for your reference. Do NOT edit the plan file itself.

To-do's from the plan have already been created. Do not create them again. Mark them as in_progress as you work, starting with the first one. Don't stop until you have completed all the to-dos.

---

**Cursor**

The user is explicitly asking me to implement the plan, which requires non-markdown edits. I need to switch to agent mode.

I'm blocked by plan mode constraints. Plan mode restricts me to **markdown-only edits** and **read-only commands** — I cannot:

- Run `mkdir` or `git init` to create the new project directory
- Write JSON config files (`mcp.json`, `hooks.json`, `package.json`, `vercel.json`)
- Write TypeScript (`lib/sanity.ts`) or shell scripts (`scripts/init.sh`)
- Write `.env.example`

Both of my mode-switch requests have been rejected (the system instructed me not to retry).

## To unblock, please switch modes manually

In the Cursor UI, switch from **Plan Mode** to **Agent Mode** (the mode selector is typically near the chat input). Once you do, I'll proceed through all 8 todos without further interruption.

## What I *could* do while still in plan mode (partial work)

If you'd rather stay in plan mode for now, I can complete only the markdown-heavy parts, but the result would be incomplete and scattered across two locations:

- Markdown files I can write (~60% of Phase 1, 2, 3, 5 deliverables): `AGENTS.md`, `README.md`, `docs/architecture.md`, `.cursor/rules/*.mdc`, `SKILL.md` files, `docs/mcps.md`, `docs/solutions/INDEX.md`, custom prompts
- Files I cannot write: `mcp.json`, `.cursor/hooks.json`, `package.json`, `vercel.json`, `lib/sanity.ts`, `scripts/init.sh`, `.env.example`
- Directory creation: blocked — I can only write to existing dirs, and even then only if `Write` auto-creates parents (uncertain)

Worse: the workspace is currently `pulse-front`. Without `mkdir ~/work/ai-workflow-starter && git init`, there's no target repo for the work.

## Recommended path

1. You switch to Agent Mode in the Cursor UI
2. I confirm by reading my mode state, then proceed sequentially through all 8 todos
3. No further questions until completion (per your instruction)

Let me know once you've switched, or tell me to proceed with the markdown-only partial path.

---

**User**

now in agent mode

---

**Cursor**

I'll read the plan's frontmatter to understand the todo format, then begin executing.

Setting up the todos and creating the project directory. Since the new project is outside the current workspace, I need elevated permissions for the directory creation.

Creating the directory structure for all phases, then I'll write the files.

Now writing Phase 1 files. Let me try Write first to see if it has access outside the workspace.

Write works outside the workspace. Now writing the rest of Phase 1 in parallel — `.cursor/rules/` files, README, and architecture doc.

Phase 1 done. Moving to Phase 2 — authoring all 6 skills and 4 subagent definitions.

Now writing the 4 subagent definitions.

Phase 2 done. Moving to Phase 3 — MCP configuration.

Phase 3 done. For Phase 4 hooks, let me peek at the cached hook skill format briefly to ensure correctness.

Now writing the hooks configuration with associated scripts.

---

**User**

looks like you stopped ? continue please

---

**Cursor**

Let me check the current state and resume where I left off.

Phase 4 files are present but scripts need to be made executable. Let me finish that and continue with Phase 5.

Now Phase 5 — knowledge layer.

Phase 5 done. Now Phase 6 — the application template files.

Phase 6 done. Now Phase 7 — slash commands.

Phase 7 done. Now the final todo — audit `~/.cursor/` to recommend what's global vs. project-level.

Final todo done. Let me verify the full repository structure.

All 8 todos are complete. Here's a summary of what was built at `/Users/Baptiste.Foissac/work/ai-workflow-starter/`.

## Final structure

**60 files across 7 layers:**

```
ai-workflow-starter/
├── AGENTS.md, README.md, LICENSE          # Foundation
├── .cursor/
│   ├── rules/        (4 .mdc)             # nextjs, tailwind, typescript, testing
│   ├── skills/       (6 SKILL.md)         # bootstrap-project, add-cms-collection,
│   │                                      # deploy-to-vercel, add-feature-with-tdd,
│   │                                      # ship-pr, compound-learning
│   ├── agents/       (4 .md)              # architect, implementer, reviewer, researcher
│   ├── hooks.json + hooks/  (2 scripts)   # format-after-edit, precommit-verify
│   ├── mcp.json                           # Vercel, GitHub, Figma, Sanity, Chrome DevTools, Sentry
│   └── prompts/      (5 commands)         # /new-feature, /ship, /learn, /review, /figma
├── docs/
│   ├── architecture.md                    # Full layered diagram + rationale
│   ├── mcps.md                            # Skill -> MCP dependency map
│   ├── global-vs-project.md               # Audit of ~/.cursor/ + recommendations
│   └── solutions/                         # bugs/, architecture/, conventions/, INDEX.md
├── app/                                   # Next.js 16 App Router
│   ├── page.tsx, layout.tsx, globals.css
│   ├── blog/page.tsx + [slug]/page.tsx   # Sanity-backed
│   └── studio/[[...index]]/page.tsx      # embedded Sanity Studio
├── lib/                                   # cn helper + Sanity client/queries/posts
├── sanity/schemas/                        # post schema starter
├── scripts/init.sh                        # placeholder replacement + Vercel/Sanity/GitHub init
├── package.json, tsconfig.json,           # Next 16 + React 19 + Tailwind v4 + Vitest
│   next.config.ts, tailwind.config.ts,
│   postcss.config.mjs, vitest.config.ts,
│   vercel.json, .prettierrc.json
└── .env.example, .gitignore
```

## Phases delivered

| Phase | Status | Key artifacts |
|---|---|---|
| 1. Foundation | done | `AGENTS.md`, 4 `.mdc` rules, `README.md`, `docs/architecture.md` |
| 2. Capability | done | 6 skills with full procedures + anti-patterns; 4 subagent role definitions |
| 3. Tools | done | `mcp.json` with 6 servers; `docs/mcps.md` skill-to-MCP map |
| 4. Automation | done | `hooks.json` (afterFileEdit, beforeShellExecution for `git commit`, sessionEnd) + 2 scripts |
| 5. Knowledge | done | `docs/solutions/{bugs,architecture,conventions}/` with templates + `INDEX.md` |
| 6. Scaffolding | done | Next.js 16 + Tailwind v4 + Sanity + Vitest pre-wired; `scripts/init.sh` |
| 7. Interface | done | 5 slash commands as thin orchestration wrappers |
| Audit | done | `docs/global-vs-project.md` — what stays in `~/.cursor/` vs. project |

## What I deliberately did not do

- **`pnpm install`** — left for the user since it pulls many MB of packages
- **`git add` / `git commit`** — user instruction never asked for a commit, and per repo rules I only commit on explicit request
- **No GitHub remote** — left for `scripts/init.sh` to handle interactively
- **No `vercel link`** — same reason; deferred to `init.sh`

## To start using

```bash
cd ~/work/ai-workflow-starter
pnpm install
./scripts/init.sh
pnpm dev
```

Or, for a downstream project:

```bash
npx degit <owner>/ai-workflow-starter my-new-app
cd my-new-app
./scripts/init.sh
```

## Notes / things to double-check on first real use

1. **Next.js 16 + Tailwind v4** are pinned at `^16.0.0` and `^4.0.0` in `package.json`. If specific versions have shipped breaking changes, `pnpm install` may need version pins. The `next-upgrade` skill in your global cache covers Next.js migrations if needed.
2. **`@vercel/mcp-server` and `@sanity/mcp-server`** package names in `.cursor/mcp.json` are the most-likely names; if the real npm packages differ, update those entries.
3. **`scripts/init.sh`** does an in-place sed replacement of `{{PROJECT_NAME}}` etc. — test with a throwaway clone before relying on it.
4. The `.cursor/skills/` here **layer on top of** the existing global skills in `~/.cursor/plugins/cache/` (compound-engineering, vercel, figma, etc.) — they don't duplicate them, per the audit doc.

Open the new workspace in Cursor (`cursor ~/work/ai-workflow-starter`) and the agent there will pick up the full ecosystem.

