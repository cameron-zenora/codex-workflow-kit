---
name: netlify-astro-deploy
description: Run the required 1Password-backed Netlify deployment pipeline for Astro projects. Use when preparing, configuring, preview deploying, production deploying, auditing, or troubleshooting Netlify deploys for Astro sites that must load environment variables through 1Password and follow the full Netlify CLI, build, preview, verification, and production release flow.
---

# Netlify Astro Deployment

Use this skill for Astro projects deployed to Netlify when secrets and build-time environment values must come from 1Password. Treat the 1Password environment wrapper and Netlify preview deploy as hard gates.

## Hard Stops

- Do not deploy from plaintext `.env`, `.env.local`, `.env.production`, shell exports, or secrets committed in `netlify.toml`.
- Do not continue unless the project has either a 1Password Environment ID or an `op run --env-file` file containing `op://` secret references.
- Do not use anonymous Netlify deploys for our projects.
- Do not run production deploys until a preview deploy URL has been produced and checked.
- Do not expose secrets through Astro `PUBLIC_` variables. Anything prefixed `PUBLIC_` is browser-visible.
- Do not commit `.netlify/state.json`, plaintext env files, deploy logs with secrets, or temporary env import files.

## 1Password Environment Requirement

Use exactly one of these patterns for every build, check, deploy, and Netlify env sync command:

```bash
op run --environment "$OP_ENVIRONMENT_ID" -- <command>
```

or:

```bash
op run --env-file="./.env.op" -- <command>
```

Requirements:

- Confirm `op` is installed and authenticated with `op whoami`.
- Prefer a 1Password service account or scoped environment for automation.
- Store `NETLIFY_AUTH_TOKEN` in 1Password if token auth is needed.
- Keep `.env.example` limited to variable names and safe sample values.
- Keep `.env.op` limited to secret references such as `API_TOKEN=op://vault/item/field`. If the team does not want vault or item names committed, keep `.env.op` local and commit `.env.op.example` instead.
- Avoid `op run --no-masking` unless the user explicitly needs to debug non-secret output.

Examples below use `op run --env-file="./.env.op" --`. Substitute `op run --environment "$OP_ENVIRONMENT_ID" --` when the project uses a 1Password Environment.

## Project Detection

Before changing deployment settings, inspect:

```bash
pwd
ls
git status --short
test -f package.json && cat package.json
ls astro.config.* netlify.toml .env.op .env.op.example .env.example 2>/dev/null
```

Verify:

- `astro.config.*` exists.
- `package.json` contains Astro.
- The package manager is detected from the lockfile: `pnpm-lock.yaml`, `package-lock.json`, `yarn.lock`, or `bun.lockb`.
- `.gitignore` excludes `.netlify/`, plaintext `.env*` files, and any temporary env import files, while allowing intentional examples such as `.env.example` and `.env.op.example`.
- If the project has SSR, middleware, server endpoints, Astro `<Image />` optimization through Netlify, or any Netlify platform features, `@astrojs/netlify` is installed and configured. For our Astro projects, default to requiring the adapter unless the project is explicitly static-only.

Install or repair the adapter with:

```bash
npx astro add netlify
```

## Netlify Configuration

Prefer a committed `netlify.toml` so build settings are reproducible:

```toml
[build]
  command = "npm run build"
  publish = "dist"

[dev]
  command = "npm run dev"
  targetPort = 4321
```

Adjust the build command for the detected package manager only when the project already uses a different canonical command. Do not put secrets under `[build.environment]`; set sensitive values through Netlify environment variables populated from 1Password.

Link the project:

```bash
op run --env-file="./.env.op" -- npx netlify status
op run --env-file="./.env.op" -- npx netlify link
```

For new sites, use `netlify init` to set up continuous deployment from the Git repository. For existing sites, prefer `netlify link` or `netlify clone` over creating another site.

## Environment Sync To Netlify

Netlify builds do not read repository `.env` files. If a value is needed by Netlify builds, deploy previews, branch deploys, production deploys, functions, or Astro SSR, it must also exist in Netlify environment variables.

Use 1Password as the source of truth. For each required variable, run `netlify env:set` inside `op run` so the value is expanded only in the subprocess:

```bash
op run --env-file="./.env.op" -- sh -c 'npx netlify env:set API_URL "$API_URL" --context deploy-preview'
op run --env-file="./.env.op" -- sh -c 'npx netlify env:set API_URL "$API_URL" --context production'
op run --env-file="./.env.op" -- sh -c 'npx netlify env:set PRIVATE_API_TOKEN "$PRIVATE_API_TOKEN" --secret --context production'
```

Rules:

- Set context-specific values deliberately for `deploy-preview`, `branch:<name>`, and `production`.
- Use `--secret` for values that must be hidden from Netlify UI/log output.
- Do not mark `PUBLIC_` values as safe just because they come from 1Password; they are exposed in client bundles.
- Use `netlify env:import` only when all imported values should share the same scopes and contexts. If using import, write the temporary file under `.netlify/`, `chmod 600` it, and delete it with a trap before ending the run.

## Full Deployment Pipeline

Run the steps in order. Stop on the first failure and fix root cause before continuing.

1. Preflight
   - Confirm `git status --short` and identify unrelated local changes before editing or deploying.
   - Confirm `op whoami`.
   - Confirm `op run ... -- npx netlify status`.
   - Confirm `netlify.toml`, Astro adapter, and `.gitignore` are correct.

2. Install dependencies
   - `pnpm install --frozen-lockfile`
   - `npm ci`
   - `yarn install --immutable`
   - `bun install --frozen-lockfile`

3. Run local checks through 1Password
   - Use the project package manager.
   - Run available scripts such as `check`, `lint`, `test`, and `build`.
   - Wrap each command with `op run --environment ... --` or `op run --env-file ... --`.

4. Run the Netlify parity build
   - This is required even if `npm run build` passed.

```bash
op run --env-file="./.env.op" -- npx netlify build
```

5. Create a Netlify preview deploy
   - Use the CLI preview deploy for manual validation, or the pull request deploy preview if the project is Git/CD driven.
   - For CLI preview deploys:

```bash
op run --env-file="./.env.op" -- npx netlify deploy
```

6. Verify the preview URL
   - Open the deploy URL.
   - Check primary pages, navigation, forms, Netlify Functions or SSR routes, redirects, headers, images, and console/network errors.
   - Capture the deploy URL and any log URLs in the final report.

7. Production release
   - Require explicit user approval for production unless the user already asked for production deployment in this turn.
   - Prefer Git/CD production deploy by merging to the production branch when the site is configured that way.
   - For manual production deploy:

```bash
op run --env-file="./.env.op" -- npx netlify deploy --prod
```

8. Post-deploy verification
   - Open the production URL.
   - Recheck the primary user path and any server-side route that depends on secrets.
   - Report production URL, deploy ID or log URL, checks run, and residual risks.

## Output Contract

When using this skill, end with:

- 1Password source used: environment ID or env-file path, without secret values.
- Netlify site status: linked site name or ID if visible, without tokens.
- Astro/Netlify config changes made.
- Environment variables synced by name and context, without values.
- Checks run and pass/fail status.
- Preview deploy URL.
- Production deploy URL only if production was actually deployed.
- Any blockers, manual follow-ups, or risks.

## Reference Touchpoints

- 1Password CLI: `op run`, `--environment`, and `--env-file`.
- Netlify CLI: `netlify status`, `link`, `init`, `env:set`, `build`, `deploy`, and `deploy --prod`.
- Astro on Netlify: use `npx astro add netlify` for adapter-backed Netlify integration; typical build output is `dist`.
