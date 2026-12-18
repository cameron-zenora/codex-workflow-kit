---
id: ISSUE-001
title: Add Production Readiness Review Skill
status: done
type: AFK
blocked_by: []
blocks: [ISSUE-002, ISSUE-003]
prd: docs/prds/2026-05-30-production-readiness-review-skill.md
---

# ISSUE-001: Add Production Readiness Review Skill

## Intent

Create the reusable `production-readiness-review` skill so a user can manually run a final release-level readiness review before pushing or deploying.

## Vertical Slice

This slice adds the actual skill instructions, report template, result scale, review workflow, and Windows bundled copy. The observable outcome is that the skill exists in the local skill set, has enough instructions for a fresh agent to perform the review, and can produce the PRD-style report described in the PRD without any helper command support.

## Acceptance Criteria

- `skills/production-readiness-review/SKILL.md` exists with frontmatter for `name: production-readiness-review` and an accurate description.
- The skill tells the agent to inspect the release scope before asking questions, including current worktree/branch context, PRDs, `issues/`, `reviews/`, `qa/`, git status/diff, deploy/config files, available package checks, and runnable app behavior where practical.
- The skill supports optional tighter release scope from a user-provided PRD, issue list, release notes file, branch, or commit range.
- The skill uses the result scale `ready`, `ready_with_risks`, `needs_fixes`, and `do_not_ship`.
- The skill covers product behavior, engineering, pragmatic application security, UI/UX, deployment/operations, evidence reviewed, accepted risks, remediation backlog, and coverage limits.
- The security section explicitly says the review is not a formal penetration test, compliance audit, certification, or exhaustive security signoff.
- The UI/UX instructions require live browser review when a user-facing app can reasonably be run, and require the report to explain any inability to run the UI.
- The skill writes one PRD-style report to `docs/prds/YYYY-MM-DD-production-readiness-review.md` and does not create follow-up issue files directly.
- The report template is self-contained for a fresh agent and includes frontmatter with `type: production-readiness-review`, `date`, `result`, `scope`, and `reviewer`.
- `windows-bootstrap/codex-skills/production-readiness-review/SKILL.md` exists and stays synchronized with the main skill content unless an intentional platform-specific note is documented.

## Affected Modules

- `skills/production-readiness-review/SKILL.md`: New reusable skill definition and workflow.
- `windows-bootstrap/codex-skills/production-readiness-review/SKILL.md`: Windows bootstrap copy of the skill.

## Test Plan

- Run `rg -n "production-readiness-review|ready_with_risks|do_not_ship|formal penetration test|docs/prds/YYYY-MM-DD-production-readiness-review.md" skills/production-readiness-review windows-bootstrap/codex-skills/production-readiness-review`.
- Compare the main and Windows bundled skill copies with `diff -u skills/production-readiness-review/SKILL.md windows-bootstrap/codex-skills/production-readiness-review/SKILL.md`.
- Manually review the skill to confirm it is advisory, release-level, report-only, and clear enough for a fresh agent.

## Notes

- Do not add `aiwf` command support in this issue; that is covered by `ISSUE-003`.
- Do not update public workflow docs in this issue; that is covered by `ISSUE-002`.
- Preserve existing unrelated uncommitted changes in the repo.

## Checks Run

- `rg -n "production-readiness-review|ready_with_risks|do_not_ship|formal penetration test|docs/prds/YYYY-MM-DD-production-readiness-review.md" skills/production-readiness-review windows-bootstrap/codex-skills/production-readiness-review`
- `diff -u skills/production-readiness-review/SKILL.md windows-bootstrap/codex-skills/production-readiness-review/SKILL.md`
