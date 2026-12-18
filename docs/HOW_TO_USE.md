# How To Use The Workflow

This kit is for turning fuzzy work into small, reviewable agent tasks.

The loop is:

```text
choose-next-move when unsure
-> grill-with-docs
-> write-prd
-> break-prd-to-issues
-> implement one issue
-> review in fresh context
-> fix review findings
-> review again
-> manual QA
-> mark done
-> next issue
...
-> final production readiness review before push/deploy
```

## 0. Choose The Next Move

Use this when you know what is happening but do not know the engineering term for it.

```text
Use choose-next-move.

Here is where I am:
<describe the situation in normal language>

Tell me the recommended next move and either start it or give me the exact prompt for a fresh context.
```

This is the Waza-inspired part of the flow: common engineering habits become named moves you can practice. You do not need to already know good engineering. The kit should help you choose the move:

| Situation | Move |
| --- | --- |
| I have an idea | `grill-with-docs` or `grill-me` |
| We know what to build | `write-prd` |
| The PRD is ready | `break-prd-to-issues` |
| Implement one card | `implement-issue-tdd` |
| Something broke | debug to root cause, then fix one issue |
| This codebase feels messy | `improve-architecture` |
| I need a UI design | `design-ui` |
| The UI feels unclear | `tired-user-ui-pass` or `frontend-prototype` |
| Review this work | `review-work` in a fresh context |
| QA found problems | `qa-to-issues` |
| Can this ship? | `production-readiness-review` |

The practical rule is: pick the smallest move that creates evidence. Evidence can be a decision, a PRD, an issue, a failing test, a passing test, a review finding, a QA note, or a readiness report.

## 1. Start With An Idea

Use this when you have a rough feature, bug, refactor, client request, or product thought.

In Codex GUI:

```text
Use grill-with-docs.

Here is the idea:
<paste the idea>

Ask me one question at a time. For each question, give your recommended answer. Continue until we have shared understanding.
```

Use this phase for decisions, alignment, shared language, and non-obvious repo context. Do not implement app code yet. When terms or hard-to-reverse decisions settle, let the skill update `CONTEXT.md` or ADRs.

## 2. Write The PRD

After the grill session:

```text
Use write-prd.

Turn the grill-with-docs conversation into a PRD.
Save it under docs/prds/YYYY-MM-DD-short-feature-name.md.
```

The PRD is the destination document. It should explain the problem, goals, non-goals, user stories, implementation notes, testing strategy, risks, and definition of done.

### Optional: Design The UI Direction

Use this before splitting issues when visual direction, product feel, or frontend polish matters.

```text
Use design-ui.

Design the UI direction for:
<feature, screen, route, or PRD>

Pick a product-appropriate visual direction, define the component/state rules, and include responsive, accessibility, and verification criteria.
```

If the team needs to compare options, follow with `frontend-prototype`. If the screen exists but users may be tired, distracted, or overloaded, use `tired-user-ui-pass`.

## 3. Split The PRD Into Kanban Issues

```text
Use break-prd-to-issues on docs/prds/YYYY-MM-DD-short-feature-name.md.

Create local issue files in issues/.
Prefer vertical slices over horizontal phases.
Mark each issue AFK or HITL.
Include blockers, acceptance criteria, affected modules, and test plan.
```

This creates the Kanban board. Each Markdown issue is one card.

## 4. Read The Board

From a terminal in the project:

```bash
aiwf status
aiwf next
aiwf afk
```

Or inspect the `issues/` folder manually.

Issue meanings:

- `AFK`: agent can implement from written context.
- `HITL`: human decision needed. A ready HITL issue is ready for a person, not ready for AFK.
- `blocked_by`: issue ids that must be done first.
- `status: todo`: not started.
- `status: review`: implemented but not accepted.
- `status: done`: review and QA passed.

## 5. Run AFK Overnight

Use this only after the board has clear `AFK` issues with acceptance criteria and test plans.

```bash
aiwf afk
```

`aiwf afk` is the full unattended loop by default. It repeatedly picks the next unblocked `todo` + `AFK` issue, launches Codex with `run-afk-loop` and `implement-issue-tdd` in a fresh child context, reviews each completed slice in another fresh context, fixes blocking review findings when it can, then refreshes the board before selecting the next issue.

If `aiwf` says `unknown subcommand: afk`, refresh the helper from the workflow kit repo:

```bash
./scripts/install-aiwf.sh
```

On Windows, the helper defaults Codex to `danger-full-access` because the Codex CLI Windows sandbox can fail before commands start with `CreateProcessAsUserW failed: 5`. On macOS/Linux, the helper defaults to `workspace-write`.

Override the sandbox if needed:

```powershell
$env:CODEX_FLOW_SANDBOX = "workspace-write"
aiwf afk
```

Valid values are `read-only`, `workspace-write`, and `danger-full-access`.

It stops when:

- No unblocked `AFK` issues remain.
- The next ready issue is `HITL`.
- Codex exits with a failure.
- An issue stays `todo` after Codex returns.

Before leaving it overnight, make sure review issues that should unblock later work have passing review notes or are intentionally left in `review` to keep dependent work blocked.

For the old lightweight implementation-only loop, run:

```powershell
aiwf afk --implementation-only
```

If you want review between issues but prefer to fix findings yourself, run:

```powershell
aiwf afk --review-between --through-review
```

This runs implementation and review in separate fresh Codex contexts. Review notes are written under `reviews/` with a `blocking_findings` count. When a review note says `blocking_findings: 0`, `aiwf` marks the AFK issue `done` so dependent HITL or AFK issues can proceed.

Use this when you plan to do final human QA later. It still skips issues whose own status is `done`, and it still stops at `HITL` issues or blocking review findings.

The explicit long form for the default all-night behavior is:

```powershell
aiwf afk --review-between --fix-findings --through-review
```

That mode cycles `implement -> review -> fix review findings -> review` until reviews pass, Codex fails, no AFK work remains, or a HITL issue is next.

## 6. Resolve HITL Issues

When an issue is `HITL`, do not let the agent guess.

```text
Resolve this HITL issue:
issues/003-example.md

Ask me the decisions one at a time. For each decision, give your recommended default and tradeoff. Once I approve, update the issue with the decision table and set status to done.
```

Only resolve HITL issues once `aiwf status` shows them as `ready`. A resolved HITL issue is marked `done` because the human decision is complete and dependent AFK work can proceed. If a HITL issue is still blocked, leave it `todo` and blocked.

## 7. Implement One Issue

Pick one unblocked AFK issue.

```text
Use implement-issue-tdd on issues/001-example.md.

Implement only this issue.
Read the linked PRD and relevant code first.
Use TDD where practical.
Run the issue test plan and relevant checks.
Do not expand into other issues.
Keep the issue in review when implementation is complete.
```

## 8. Review In A Fresh Context

Use a new Codex thread/session.

```text
Use review-work.

Review the current uncommitted changes against:
issues/001-example.md

Do not modify files.
Inspect the issue, linked PRD, git status, and git diff.
Findings first, ordered by severity.
Do not paste the full diff.
```

Severity rule:

- `P0` or `P1`: must fix.
- `P2`: usually fix before done unless explicitly accepted.
- `P3`: can become a follow-up issue.

### Optional: Add A Project Review Adapter

For a real app, add a local review adapter when generic review is not enough. This is useful for project-specific commands, framework risks, hard stops, and release safety rules.

Start from [docs/templates/code-review-adapter-SKILL.md](templates/code-review-adapter-SKILL.md) and copy it into the target project as:

```text
.agents/skills/code-review/SKILL.md
```

Then fill in the project's real commands and checks. `review-work` will look for this adapter before reviewing, so the review can catch local risks instead of only generic bugs.

## 9. Fix Findings

Send the review findings back to the implementation thread:

```text
Use implement-issue-tdd.

Fix only these review findings for:
issues/001-example.md

<paste findings>

Do not expand scope.
Run relevant tests and checks.
Keep the issue in review.
```

Then review again in a fresh context.

Repeat:

```text
implement fix
-> review
-> implement fix
-> review
```

Stop when there are no blocking findings.

## 10. Manual QA

For user-facing work:

```text
Use the browser to QA:
issues/001-example.md

Check the acceptance criteria and likely user paths.
Capture any failures as follow-up issues.
```

Manual QA is where human taste, UX, product fit, and “does this feel right?” come back into the process.

## 11. Mark Done

When review and QA pass:

```text
Update issues/001-example.md:
- set status to done
- add review notes
- add QA notes
- add checks run
```

Then pick the next unblocked issue.

## 12. Continue The Board

```bash
aiwf status
aiwf next
aiwf afk
```

If the next item is AFK, implement it.

If the next item is HITL, resolve decisions.

If everything is blocked, resolve the blocker.

## 13. Production Readiness Review

Before push or deploy, run one final release-level readiness pass. This does not replace per-issue `review-work`, browser QA, or the human ship decision. It is an advisory final check that looks across product behavior, engineering, pragmatic application security, UI/UX, deployment readiness, test evidence, accepted risks, and coverage limits.

From Codex GUI:

```text
Use production-readiness-review.

Run a final advisory release-level production readiness review for this repo.
Save one PRD-style report under docs/prds/YYYY-MM-DD-production-readiness-review.md.
Do not create follow-up issue files directly.
```

Or from the terminal:

```bash
aiwf ready
```

You can also pass tighter release scope:

```bash
aiwf ready docs/prds/YYYY-MM-DD-feature.md
```

The report result is one of:

- `ready`: no material concerns found.
- `ready_with_risks`: deploy is reasonable if listed risks are accepted.
- `needs_fixes`: material issues should be fixed before deploy.
- `do_not_ship`: severe security, data-loss, broken-core-flow, or operational risk.

The report is intentionally PRD-like so it can feed remediation planning:

```text
Use break-prd-to-issues on docs/prds/YYYY-MM-DD-production-readiness-review.md.

Create local follow-up issues for the remediation backlog.
```

The security section is a pragmatic application security review, not a formal penetration test, compliance audit, certification, or exhaustive security signoff.

## Good Defaults

Use Codex GUI for:

- choose-next-move
- grill-with-docs
- grill-me
- design-ui
- PRD writing
- issue splitting
- implementation
- review
- HITL decisions
- browser QA
- production-readiness-review
- netlify-forms
- netlify-astro-deploy

Use terminal for:

- setup
- `aiwf status`
- `aiwf next`
- `aiwf afk`
- `aiwf ready`
- package tests and checks

The GUI is the cockpit. The terminal is the dashboard.
