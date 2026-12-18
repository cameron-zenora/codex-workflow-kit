# PRD: Production Readiness Review Skill

## Problem

The Codex Workflow Kit has a strong PRD to issue to implementation to review to QA loop, but it does not yet provide a final release-level readiness pass. Individual issue review protects each slice, and QA captures user-facing feedback, but a release can still miss whole-system concerns: broken cross-feature flows, deployment assumptions, weak rollback plans, security risks, environment gaps, or UI/UX issues that only show up when the completed app is exercised as a whole.

Users need a reusable final manual review that runs just before pushing or deploying. The review should actively inspect the repo and app where practical, apply product, engineering, security, and UI/UX best practices, and leave behind one durable report that a fresh agent can use to plan follow-up remediation.

## Goals

- Provide a new reusable `production-readiness-review` skill for final release-level review.
- Make the review advisory rather than a mechanical deployment blocker, while still using blunt result language when the release looks unsafe.
- Produce one PRD-style Markdown report under `docs/prds/YYYY-MM-DD-production-readiness-review.md`.
- Make the report self-contained enough for a new agent to understand release context, findings, evidence, accepted risks, and recommended remediation.
- Structure the report so `break-prd-to-issues` can split remediation into local issue files without extra translation.
- Include product behavior, engineering quality, pragmatic application security, UI/UX, deployment/operations, test evidence, accepted risks, and coverage limits.
- Add `aiwf production-readiness` and `aiwf ready` helper commands for launching the skill.
- Propagate the new skill and helper support through macOS and Windows bootstrap paths.

## Non-Goals

- Do not replace per-issue `review-work`; this is a final release-level pass after issue-level review and QA.
- Do not automatically create follow-up issue files. The report should feed `break-prd-to-issues`.
- Do not mechanically block deployment. The reviewer should give a recommendation, but the human remains responsible for the ship decision.
- Do not claim formal penetration testing, compliance approval, security certification, or exhaustive audit coverage.
- Do not require exhaustive line-by-line review of the entire historical codebase. Use a risk-based whole-system review with deeper attention on production-critical paths.
- Do not settle for static UI inspection when a user-facing app can reasonably be run in a browser.

## Users And Stories

- As a product builder, I want one final release-readiness pass before deploy, so that cross-feature behavior and obvious user-facing problems are caught before users see them.
- As an engineering lead, I want the final pass to inspect the whole production path, so that deploy, config, migration, observability, data integrity, and rollback risks are visible.
- As a security-conscious maintainer, I want pragmatic appsec review included by default, so that secrets, auth, validation, XSS, injection, and sensitive data risks are not left to chance.
- As an implementation agent, I want the report to read like a PRD, so that I can turn findings into issues and implement remediation without needing chat history.
- As a workflow kit user, I want an `aiwf ready` command, so that the final review is easy to run at the natural end of the workflow.

## Proposed Solution

Add a new `production-readiness-review` skill that performs a final, release-level, active verification pass. The skill should inspect workflow artifacts, current repo state, implementation and deploy surfaces, package scripts, security-sensitive areas, and runnable UI flows where practical. It should run available checks when safe and useful, use browser review for UI releases when practical, and ask the user only for release context it cannot discover.

The output is one large PRD-style report saved under `docs/prds/YYYY-MM-DD-production-readiness-review.md`. The report should include a result of `ready`, `ready_with_risks`, `needs_fixes`, or `do_not_ship`; the release scope; evidence gathered; findings by category; accepted risks; coverage limits; and a remediation backlog section with enough detail for `break-prd-to-issues`.

Add helper commands to the generated `aiwf` scripts:

- `aiwf production-readiness [scope-or-notes.md]`
- `aiwf ready [scope-or-notes.md]`

Both commands should launch Codex with the new skill in the current repo.

## Functional Requirements

- The repository includes a new `skills/production-readiness-review/SKILL.md`.
- The skill instructs Codex to default release scope to the current branch/worktree plus completed workflow artifacts: relevant PRDs, `issues/`, `reviews/`, `qa/`, git status/diff, tests/checks, deploy config, and app runtime behavior.
- The skill accepts optional tighter scope from the user, such as a specific PRD, issue list, release notes file, branch, or commit range.
- The skill actively inspects the repo before asking questions and only asks for information it cannot infer, such as intended deploy target, known accepted risks, or unavailable credentials.
- The skill uses the result scale `ready`, `ready_with_risks`, `needs_fixes`, and `do_not_ship`.
- The skill covers product behavior, engineering, security/appsec, UI/UX, deployment/operations, tests/checks, accepted risks, and coverage limits.
- The security review is pragmatic application security review and must explicitly state that it is not a formal pentest, compliance audit, or certification.
- The engineering review is risk-based whole-system review, going deepest on auth, data writes, payments or external integrations, deploy config, migrations, routing, environment handling, user-facing flows, and recently changed areas.
- If the release includes UI, the skill must include live browser review when practical. If live review is not possible, the report must explain exactly what blocked it.
- The skill writes one PRD-style report to `docs/prds/YYYY-MM-DD-production-readiness-review.md`.
- The report includes a prioritized remediation backlog section with suggested issue titles, severities, affected areas, acceptance criteria, and test ideas.
- The report does not create issue files directly.
- The report is self-contained for a fresh agent and does not depend on prior chat context.
- README and usage docs describe where the new review fits in the workflow.
- macOS `aiwf` helper generation includes `production-readiness` and `ready` commands.
- Windows `aiwf.ps1` helper generation includes `production-readiness` and `ready` commands.
- Windows bundled skills include `windows-bootstrap/codex-skills/production-readiness-review/SKILL.md`.

## Implementation Notes

### Proposed Modules

- `skills/production-readiness-review/SKILL.md`: New skill definition, workflow, review categories, active inspection instructions, report template, output rules, and non-claims.
- `windows-bootstrap/codex-skills/production-readiness-review/SKILL.md`: Windows bootstrap copy of the same skill.
- `README.md`: Add the skill to the included skills list and update the high-level workflow to include final production readiness before done/deploy.
- `docs/HOW_TO_USE.md`: Add a final production readiness step after review and QA, with examples for using the skill and `aiwf ready`.
- `mac-bootstrap/01-mac-bootstrap.sh`: Update generated `aiwf` help and command handling for `production-readiness` and `ready`.
- `windows-bootstrap/02-user-bootstrap.ps1`: Update generated `aiwf.ps1` help and command handling for `production-readiness` and `ready`.
- `mac-bootstrap/README.md`: Mention the final readiness step where the macOS workflow is described.
- `windows-bootstrap/README.md`: Mention the final readiness step where the Windows workflow is described.

### Report Template

The skill should use a PRD-like report shape:

```markdown
---
type: production-readiness-review
date: YYYY-MM-DD
result: ready | ready_with_risks | needs_fixes | do_not_ship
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

## Release Scope

<PRDs, issues, reviews, QA notes, branch/diff, deploy target, and app areas inspected.>

## Result

<One of ready, ready_with_risks, needs_fixes, do_not_ship, with concise rationale.>

## Evidence Reviewed

- <Checks run, files inspected, app flows exercised, browser viewports, logs, deploy config, or skipped evidence.>

## Product Behavior Review

<Feature completeness, core flows, edge cases, and cross-feature behavior.>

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
  Category: security | engineering | product | ui-ux | deployment | test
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

### Data Model

- No database or application data model changes.
- New durable artifacts are Markdown skill and documentation files.
- Production readiness reports are Markdown files under `docs/prds/`.

### Integration Points

- `aiwf production-readiness [scope-or-notes.md]`: Launches Codex with `production-readiness-review`.
- `aiwf ready [scope-or-notes.md]`: Alias for `production-readiness`.
- `break-prd-to-issues`: Consumes the generated readiness report when remediation work is needed.
- Browser tooling: Used by the skill when a user-facing app can be run.
- Package scripts and repo checks: Discovered and run by the skill when safe and relevant.

## Testing Strategy

- Validate the new skill file is present in both `skills/` and `windows-bootstrap/codex-skills/`.
- Run `rg` or equivalent checks to ensure README, HOW_TO_USE, macOS bootstrap, and Windows bootstrap reference the new skill and commands.
- Exercise the generated macOS `aiwf` command help text path enough to verify `production-readiness` and `ready` appear in help.
- Inspect the macOS helper command prompt to confirm it points to `production-readiness-review`, preserves optional scope input, and instructs the agent to save the report under `docs/prds/`.
- Inspect the Windows helper command prompt for equivalent behavior.
- If feasible, run shell syntax checks for modified shell scripts and PowerShell parsing checks for modified PowerShell scripts.
- Manually review the skill instructions for the advisory/non-blocking stance, required UI review when practical, security non-claims, and PRD-style report output.

## Rollout And Risks

- The new review may feel heavier than the existing workflow. Keep it positioned as the final manual pass before push/deploy, not a required step after every issue.
- The advisory result scale may still influence deployment decisions. The report should be clear that the human owns the ship decision.
- Security language must avoid over-claiming. The skill should repeatedly distinguish pragmatic appsec review from formal pentesting or compliance approval.
- Browser review depends on the app being runnable in the local environment. The report should make missing UI evidence obvious rather than pretending coverage exists.
- Helper command behavior must stay consistent across macOS and Windows so users do not get divergent workflows.

## Definition Of Done

- `production-readiness-review` exists as a new reusable skill.
- The skill produces a PRD-style report under `docs/prds/` with result, evidence, category reviews, accepted risks, remediation backlog, and coverage limits.
- README and HOW_TO_USE describe the final production readiness step.
- macOS and Windows bootstrap helper commands include `production-readiness` and `ready`.
- Windows bootstrap includes a copy of the new skill.
- Relevant syntax and text checks pass.
- The implementation is ready to split into vertical issues with `break-prd-to-issues`.

## Open Questions

- None.
