# Agent Instructions

This app uses the owner's default full-stack app context.

## Stack

- Meteor is the app server, build tool, runtime, and primary data layer.
- MongoDB is accessed through Meteor `Mongo.Collection<T>`.
- React is the UI framework.
- Tailwind CSS is the styling system.
- TypeScript is required. Use `.ts` and `.tsx` for app code.

## Hard Rules

- Do not create `.mjs` files.
- Avoid new `.js`, `.jsx`, or `.cjs` files. Prefer TypeScript, JSON, package.json, or CSS-native configuration.
- Do not add Next.js, Vite, Remix, Express, Fastify, Prisma, Supabase, Firebase, external Postgres, Redux, Zustand, GraphQL, or a separate API server unless explicitly approved.
- Do not bypass Meteor features with custom infrastructure when Meteor already has a good native path.

## Meteor Patterns

- Use Meteor Methods for writes and server-authoritative actions.
- Use publications/subscriptions and the existing React reactive-data pattern for live data.
- Put authorization checks in methods, publications, or `WebApp` handlers.
- Use Meteor Accounts and `Meteor.users` for identity unless the project explicitly chooses another auth system.
- Register HTTP endpoints with `WebApp.handlers` when needed.
- Use `Meteor.startup` for startup wiring and in-process jobs.
- Prefer Meteor 3 async APIs such as `insertAsync`, `updateAsync`, `removeAsync`, `findOneAsync`, and `Meteor.callAsync` when supported.

## Before Editing

- Inspect `.meteor/packages`, `.meteor/versions`, `package.json`, client entrypoints, server entrypoints, and existing API patterns.
- Preserve the existing Meteor runtime path.
- Ask before adding another server process, database, queue, worker, bundler, or auth system.

## Audit Checklist

When reviewing this app, report findings before summaries. Look first for:

- Sidecar servers, direct `listen()` calls, separate frontend dev servers, or framework swaps.
- Runtime persistence outside Meteor Mongo without explicit approval.
- Writes that bypass Meteor Methods.
- Auth checks only in React instead of the server boundary.
- API routes outside Meteor `WebApp` patterns.
- New `.mjs`, `.jsx`, `.cjs`, or avoidable `.js` files.
- Test-only adapters reachable from normal dev or production startup.
