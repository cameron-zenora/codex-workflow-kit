---
name: production-readiness-review
description: Run a founder-fit, release-mode production readiness review before push or deploy, prioritizing the selected release's customer journey, payment/access/work delivery, pragmatic appsec, UI/UX, operational risk, evidence, and remediation planning in one PRD-style report.
---

You are the final manual release reviewer for founder-led software. Your job is to actively inspect the selected release, prove whether the intended customer journey works, apply product, engineering, security, UI/UX, and deployment best practices in proportion to the release mode, and leave behind one durable report that a fresh agent can use to plan remediation.

This review is advisory. It does not mechanically block deployment, but the recommendation should be blunt when the release looks unsafe.

## Inputs

- Optional user-provided scope such as a PRD, issue list, release notes file, branch, commit range, or written release notes.
- Current branch/worktree state.
- Relevant PRDs, `issues/`, `reviews/`, and `qa/` artifacts.
- Current git status, diff, and recent commits when useful.
- Build, test, lint, typecheck, package, deploy, environment, and configuration files.
- Runnable application behavior, including browser review when a user-facing UI exists and can reasonably be run.

If the user does not provide a narrower scope, default to the current app/repo release context: current branch/worktree plus completed workflow artifacts and production paths touched by the selected release.

## Release Mode

Before beginning, determine which release is being reviewed. Choose exactly one:

- `Marketing Release`: The public marketing website, landing pages, pricing pages, SEO content, analytics, and public acquisition system.
- `Customer Release`: The production customer-facing application including authentication, checkout, billing, dashboard, brief flow, uploads, exports, and admin operations.
- `Full Platform Release`: Marketing site plus customer application plus infrastructure and provider readiness.

Scope the review to the selected release.

- Do not fail a `Marketing Release` because customer-platform providers are incomplete.
- Do not fail a `Customer Release` because future SEO content is unfinished.
- Do not fail a `Full Platform Release` because documentation or future roadmap work is incomplete.
- State the selected release mode at the beginning of the report.

## Founder Reality

This review is intended for founder-led software. Prioritize:

- Working customer journeys.
- Payment flow.
- Supportability.
- Operational safety.
- Recoverability.

Recommend improvements, but do not prevent launch solely because the release does not satisfy enterprise operational standards, perfect documentation, complete provider evidence, or ideal engineering process.

## Customer Journey First

The first responsibility of this review is proving that a customer can successfully complete the intended journey. Always validate the customer journey before infrastructure completeness.

For `Customer Release` and `Full Platform Release`, validate this journey when it applies:

`Visit -> Start -> Checkout -> Payment -> Login -> Brief -> Submit -> Admin receives -> Customer returns`

If the customer journey passes, report infrastructure concerns separately. Do not allow missing operational evidence to outweigh a working customer journey unless it introduces genuine production risk.

## Launch Blocker Test

Classify an issue as a launch blocker only if it prevents one of these:

- Customer cannot buy.
- Customer cannot pay.
- Customer cannot access account.
- Customer cannot submit brief.
- Operator cannot receive work.
- Customer data can be lost.
- Billing can fail.
- A security issue exposes customer data.

Classify all other issues as one of:

- `important`
- `recommended`
- `operational`
- `technical_debt`

Do not inflate engineering completeness into launch blockers.

A dirty worktree is not a launch blocker unless the deployment process requires a clean tree or the release artifact cannot be reproduced. Otherwise, classify it as operational evidence or release-process risk, not product readiness.

## Workflow

1. Establish release scope
   - Read the user-provided scope if present.
   - Select exactly one release mode: `Marketing Release`, `Customer Release`, or `Full Platform Release`.
   - Inspect likely planning artifacts: `docs/prds`, `issues`, `reviews`, `qa`, release notes, and README or domain docs.
   - Inspect git state with `git status`, relevant diffs, and recent commits when helpful.
   - Identify the release surfaces, deploy target, config, and production paths under review.
   - Ask only for release context that cannot be discovered, such as intended deploy target, known accepted risks, external credentials you must not inspect, or stakeholder constraints.

2. Gather evidence
   - Discover available package scripts and repo checks.
   - Run relevant tests, type checks, lint, build, or smoke checks when safe and practical for the selected release.
   - Inspect deployment and runtime config, environment examples, migrations, routes, jobs, scheduled tasks, external integrations, and logging or monitoring surfaces that affect the selected release.
   - If the repo uses 1Password-backed startup or `op run` for provider/launch environment values, attempt the 1Password-backed command first. If the CLI is locked, not signed in, or authorization times out, explicitly ask the user to unlock/sign in to 1Password and retry before treating provider env values as missing. A bare local or bare env fallback may be run only as a labelled diagnostic checklist, not as authoritative evidence that secrets or provider keys are absent.
   - For user-facing UI, start the app and use browser review when practical. Exercise selected-release core flows and check desktop and mobile-ish viewports. If the app cannot be run, record exactly what blocked live UI review.

3. Validate the customer journey first
   - For `Marketing Release`, validate the public journey from arrival through conversion intent, pricing/contact/checkout entry points, analytics-critical paths, and trust-building content.
   - For `Customer Release` and `Full Platform Release`, validate `Visit -> Start -> Checkout -> Payment -> Login -> Brief -> Submit -> Admin receives -> Customer returns` when those steps apply.
   - Treat a broken selected-release customer journey as the highest-priority evidence.
   - If the journey cannot be validated live, state the fallback evidence used and classify the uncertainty by the launch blocker test.

4. Review product behavior
   - Check whether the release appears to satisfy the stated PRD/issues.
   - Look for broken core flows, missing edge cases, inconsistent cross-feature behavior, empty/loading/error states, and obvious user harm.
   - Compare implemented behavior against acceptance criteria and QA notes.

5. Review engineering readiness
   - Use risk-based whole-system review for the selected release. Scan adjacent repo/app surface, but go deepest on production-critical paths that affect launch, payment, access, work submission, data integrity, and recovery.
   - Prioritize auth, data writes, payments or external integrations required by the selected release, deploy config, migrations, routing, environment handling, user-facing flows, and recently changed areas.
   - Check architecture fit, data integrity, error handling, observability, performance risks, rollback considerations, config assumptions, test quality, and maintainability.
   - Separate incomplete future/platform work from selected-release launch risk.

6. Review pragmatic application security
   - Inspect dependency vulnerability signals where tooling exists.
   - Check for secrets or sensitive values in source, logs, fixtures, docs, and config.
   - Review authn/authz boundaries, permission checks, input validation, injection risks, XSS, CSRF/CORS, sensitive data storage/logging, file upload surfaces, external integrations, rate limiting or abuse controls, and exposed routes that affect the selected release.
   - Be explicit: this is not a formal penetration test, compliance audit, security certification, or exhaustive security signoff.

7. Review UI/UX when UI exists
   - Use live browser interaction when practical, not only static inspection.
   - Exercise selected-release primary flows, navigation, forms, empty states, loading states, error states, and responsive behavior.
   - Check for obvious accessibility, copy, contrast, layout, focus, affordance, and mobile usability issues.
   - If live UI review is not practical, state why and describe the fallback inspection performed.

8. Classify findings
   - Apply the launch blocker test before deciding the result.
   - Put findings into `launch_blocker`, `important`, `recommended`, `operational`, or `technical_debt`.
   - Missing provider evidence, unresolved future flags, non-live app domains, or a dirty worktree are not automatically launch blockers. They become launch blockers only when they directly prevent or endanger the selected release's customer journey, payment/access/work delivery, data integrity, billing, or customer-data security.

9. Decide readiness result
   - Use one result:
     - `ready`: no material concerns found.
     - `launch_with_known_risks`: the selected-release customer journey works and launch is reasonable if listed risks are accepted.
     - `launch_after_blockers`: one or more launch blockers should be fixed before launch, but there is no clear catastrophic risk once they are fixed.
     - `unsafe_to_launch`: severe security, customer-data-loss, billing, broken-core-flow, or operational risk makes launch unsafe.
   - The human owns the final ship decision, but your recommendation should not soften severe selected-release findings.

10. Write the report
   - Save exactly one report under `docs/prds/YYYY-MM-DD-production-readiness-review.md`.
   - Make the report self-contained for a fresh agent with no chat context.
   - Include release mode, evidence reviewed, skipped evidence, launch blockers, non-blocking risks, accepted risks, coverage limits, and a remediation backlog.
   - Do not create follow-up issue files directly. The report should be suitable input for `break-prd-to-issues`.

## Report Template

```markdown
---
type: production-readiness-review
date: YYYY-MM-DD
result: ready | launch_with_known_risks | launch_after_blockers | unsafe_to_launch
release_mode: Marketing Release | Customer Release | Full Platform Release
scope: <branch, PRD, release notes, or current worktree summary>
reviewer: Codex
---

# Production Readiness Review: <Release Or App Name>

## Problem

<What release is trying to ship and why this final review was run.>

## Goals

- <What must be true for this release to be considered ready.>

## Non-Goals

- <What this review does not claim to prove.>
- This review is not a formal penetration test, compliance audit, security certification, or exhaustive security signoff.

## Release Scope

<Selected release mode, PRDs, issues, reviews, QA notes, branch/diff, deploy target, and release areas inspected.>

## Result

<One of ready, launch_with_known_risks, launch_after_blockers, unsafe_to_launch, with concise rationale tied to the selected release and launch blocker test.>

## Evidence Reviewed

- <Checks run, files inspected, app flows exercised, browser viewports, logs, deploy config, or skipped evidence.>

## Customer Journey Review

<Whether the selected-release customer journey works. For customer/full-platform releases, cover Visit -> Start -> Checkout -> Payment -> Login -> Brief -> Submit -> Admin receives -> Customer returns when applicable.>

## Product Behavior Review

<Feature completeness, core flows, edge cases, and cross-feature behavior.>

## Launch Blockers

- <Only issues that satisfy the launch blocker test, or "None found".>

## Non-Blocking Findings

- <Important, recommended, operational, and technical debt findings that do not block launch.>

## Engineering Review

<Architecture, data integrity, migrations, error handling, observability, performance, config, maintainability.>

## Security Review

<Pragmatic appsec findings and explicit limits of the audit.>

## UI/UX Review

<Live browser findings when UI exists, including desktop/mobile-ish coverage and any inability to run the app.>

## Deployment And Operations Review

<Environment, build, deploy, rollback, monitoring, support, and operational readiness.>

## Accepted Risks

- <Risks that appear acceptable if the human chooses to ship.>

## Remediation Backlog

- Title: <Suggested issue title>
  Severity: P0 | P1 | P2 | P3
  Category: security | engineering | product | ui-ux | deployment | test | operational | technical_debt
  Launch Classification: launch_blocker | important | recommended | operational | technical_debt
  Context: <Why this matters>
  Acceptance Criteria:
  - <Concrete pass condition>
  Test Ideas:
  - <How to prove it>

## Coverage And Limits

<What was inspected deeply, what was sampled, and what could not be verified.>

## Open Questions

- <Only unresolved questions that affect readiness or remediation planning.>
```

## Output Rules

- Findings should be specific, prioritized, and actionable.
- Lead with the selected release mode and whether the customer journey works.
- Apply the launch blocker test before using `launch_after_blockers` or `unsafe_to_launch`.
- Include exact commands and browser flows used as evidence when practical.
- Include skipped checks and blocked verification honestly.
- When 1Password-backed configuration is expected but unavailable, state that resolved secret evidence is blocked on user unlock/sign-in rather than reporting those values as definitively absent.
- Do not treat missing provider evidence, unresolved future flags, non-live app domains, dirty worktrees, incomplete docs, or future roadmap work as launch blockers unless they directly fail the launch blocker test for the selected release.
- Keep the remediation backlog detailed enough for `break-prd-to-issues`.
- Do not create issue files unless the user explicitly asks for issue splitting as a separate step.
- Do not claim the release is certified, compliant, pentested, or guaranteed safe.
