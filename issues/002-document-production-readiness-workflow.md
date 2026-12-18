---
id: ISSUE-002
title: Document Production Readiness Workflow
status: done
type: AFK
blocked_by: [ISSUE-001, ISSUE-003]
blocks: []
prd: docs/prds/2026-05-30-production-readiness-review-skill.md
---

# ISSUE-002: Document Production Readiness Workflow

## Intent

Make the final production readiness review discoverable in the workflow docs after the skill and helper commands exist.

## Vertical Slice

This slice updates user-facing documentation so someone following the kit can see where the new release-level review fits, how to run it, what artifact it creates, and how remediation flows into `break-prd-to-issues`.

## Acceptance Criteria

- `README.md` lists `production-readiness-review` with the included skills.
- `README.md` updates the high-level workflow to include final production readiness before deploy or done.
- `docs/HOW_TO_USE.md` adds a production readiness step after review and QA that explains when to run it, the `docs/prds/YYYY-MM-DD-production-readiness-review.md` report output, the advisory result scale, and the follow-up path through `break-prd-to-issues`.
- `docs/HOW_TO_USE.md` includes examples for both direct skill usage and the `aiwf ready` helper.
- `docs/HOW_TO_USE.md` makes clear that the review is advisory and does not replace per-issue `review-work` or human deployment judgment.
- `mac-bootstrap/README.md` mentions the final readiness step in the macOS workflow.
- `windows-bootstrap/README.md` mentions the final readiness step in the Windows workflow.
- Documentation avoids claiming formal security certification, compliance approval, or automatic deployment blocking.

## Affected Modules

- `README.md`: Top-level skill list and workflow overview.
- `docs/HOW_TO_USE.md`: Detailed workflow instructions and command examples.
- `mac-bootstrap/README.md`: Platform-specific workflow note.
- `windows-bootstrap/README.md`: Platform-specific workflow note.

## Test Plan

- Run `rg -n "production-readiness-review|production readiness|aiwf ready|ready_with_risks|do_not_ship" README.md docs/HOW_TO_USE.md mac-bootstrap/README.md windows-bootstrap/README.md`.
- Read the updated workflow sequence to confirm it still flows from PRD to issues to implementation to review to QA to final production readiness to remediation or deploy.
- Confirm the docs do not say the readiness review creates issue files directly.

## Notes

- This issue depends on `ISSUE-003` so docs do not advertise helper commands before they exist.
- Preserve existing unrelated uncommitted changes in documentation files.

## Checks Run

- `rg -n "production-readiness-review|production readiness|aiwf ready|ready_with_risks|do_not_ship" README.md docs/HOW_TO_USE.md mac-bootstrap/README.md windows-bootstrap/README.md`
- `rg -n "create.*issue files|issue files directly|does not create|Do not create" README.md docs/HOW_TO_USE.md mac-bootstrap/README.md windows-bootstrap/README.md`
