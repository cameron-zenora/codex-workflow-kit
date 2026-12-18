---
name: build-meteor-react-app
description: Build, scaffold, plan, modify, or audit apps using the user's default full-stack app context. Use when the user asks to build an app, make an app, scaffold a web app, create a SaaS app, dashboard, CRUD app, internal tool, prototype, or Meteor app and does not explicitly choose a different stack; also use when auditing app code for Meteor drift, invented infrastructure, framework swaps, unsafe shortcuts, or non-TypeScript files. Default to Meteor with MongoDB, React, Tailwind CSS, TypeScript/TSX files, no .mjs files, and Meteor-native methods, publications, accounts, WebApp routes, startup, and Mongo collections.
---

# Build Meteor React App

Use this skill as the default app context for stack-ambiguous app work. Preserve Meteor as the full-stack app platform instead of assembling sidecar frameworks that duplicate what Meteor already provides.

It has two modes:

- Build mode: create or change the app while staying on Meteor-native rails.
- Audit mode: inspect app work for drift away from the default stack and report concrete findings first.

## Default Stack

- Start new apps with `meteor create --typescript-tailwind <app-name>` when the installed Meteor release supports it.
- If `--typescript-tailwind` is unavailable, start with `meteor create --typescript <app-name>` and add Tailwind through a TypeScript-compatible or CSS-first setup without adding `.mjs`.
- Use Meteor's built-in MongoDB integration and typed `Mongo.Collection<T>` for runtime persistence.
- Use React for the client and Tailwind CSS for styling.
- Use `.tsx` for React components and `.ts` for client, server, shared, collection, method, publication, and startup code.
- Keep Meteor as the app server, build tool, runtime, and primary data layer unless the user explicitly approves a different stack.

## File Policy

- Create app source files as `.ts` or `.tsx`.
- Do not create `.mjs` files.
- Avoid `.js`, `.jsx`, and `.cjs` for new app code or config. If a third-party tool appears to require one, first look for a TypeScript, JSON, package.json, or CSS-native configuration path.
- If an official Meteor scaffold generates a required non-TS config file, leave it only when necessary, avoid editing it into custom architecture, and call it out in the final response.
- Do not add Vite, Next.js, Remix, Express, Fastify, tRPC, Prisma, Supabase, Firebase, external Postgres, Redux, Zustand, or GraphQL just because they are familiar. Add them only when the user or existing repo clearly requires them.

## Meteor-Native Choices

- Use Meteor Methods for writes, mutations, and server-authoritative actions.
- Use publications/subscriptions and the repo's established React reactive-data pattern for live data. Prefer `react-meteor-data`/Tracker when the app already uses or needs Meteor reactivity.
- Put permission checks at the server boundary in methods, publications, or `WebApp` handlers, not only in React components.
- Use Meteor Accounts and `Meteor.users` for user identity. Add roles packages only when role-based authorization is needed.
- Register HTTP API endpoints with Meteor `WebApp.handlers` when an endpoint is genuinely needed.
- Use `Meteor.startup` for app startup wiring and in-process jobs that belong inside the Meteor process.
- Prefer Meteor 3 async APIs such as `insertAsync`, `updateAsync`, `removeAsync`, `findOneAsync`, and `Meteor.callAsync` when the app version supports them.
- For multi-instance scheduled work, use database-backed locks or leases instead of in-memory flags.

## New App Shape

Use this shape as the starting point unless the generated scaffold or existing repo already has a better convention:

```text
client/main.tsx
client/main.css
imports/api/<domain>/collection.ts
imports/api/<domain>/methods.ts
imports/api/<domain>/publications.ts
imports/ui/App.tsx
imports/ui/components/*.tsx
server/main.ts
server/publications.ts
AGENTS.md
```

For every new app, create or update `AGENTS.md` with the local project context from `assets/AGENTS.md` so future agents inherit the same defaults.

## Existing App Workflow

Before editing an existing app:

- Inspect `.meteor/packages`, `.meteor/versions`, `package.json`, `client` entrypoints, `server` entrypoints, and existing collection/method/publication patterns.
- Follow the repo's established module boundaries and naming before applying the default shape above.
- Preserve the current Meteor runtime path. Do not add a second server process, a direct `listen()` call, or a separate frontend build system without approval.
- Use official Meteor docs or local package versions as authority when an API detail is uncertain.

## Audit Workflow

When the user asks to audit, review, check, inspect, or sanity-check app work, take a code-review stance and report findings before summaries. Prioritize these failure modes:

- A sidecar server, custom Node server, separate frontend dev server, direct `listen()` call, or non-Meteor runtime path appeared.
- Runtime persistence bypasses Meteor Mongo collections with in-memory stores, external databases, Prisma, Supabase, Firebase, or another data layer the user did not approve.
- Writes bypass Meteor Methods or put server-authoritative behavior only in React components.
- Live data bypasses Meteor publications/subscriptions or the repo's established Tracker/reactive-data pattern without a clear reason.
- Auth or authorization checks live only in the UI instead of methods, publications, or `WebApp` handlers.
- HTTP endpoints use Express/Fastify/Next-style routing instead of Meteor `WebApp.handlers` or the repo's existing Meteor route pattern.
- New `.mjs`, `.jsx`, `.cjs`, or avoidable `.js` files were introduced.
- Tailwind, TypeScript, Meteor package files, startup scripts, or dev commands no longer match the documented runtime.
- Meteor 3 async behavior is handled with stale Fiber-era assumptions or sync-only server code where the local version expects async APIs.
- Scheduled or background work uses in-memory flags instead of database-backed leases when multiple app instances could run it.
- Tests pass only because a test-only adapter or fake persistence path is reachable from normal dev or production startup.

For each finding, include file and line references, why it matters, and the smallest Meteor-native fix. If no issues are found, say that clearly and list remaining verification gaps.

## Stop And Ask

Stop before:

- Replacing Meteor Mongo, methods, publications, accounts, `WebApp`, or startup wiring.
- Adding a non-Meteor server, worker, queue, database, auth provider, or bundler.
- Creating `.mjs` files or introducing a tool that requires them.
- Bypassing a Meteor build/test failure by swapping frameworks instead of finding the root cause.
- Making the app production-dependent on hosted services the user did not request.

## Verification

For new or changed apps:

- Run the repo's typecheck, tests, linter, or `meteor npm` scripts when available.
- Run a Meteor startup smoke test with `meteor run` or the repo's documented dev command when feasible.
- Search for accidental forbidden files with `find . -name '*.mjs' -o -name '*.jsx' -o -name '*.cjs'`.
- Mention any generated non-TS files that could not be avoided.
