---
id: ISSUE-003
title: Add Production Readiness aiwf Commands
status: done
type: AFK
blocked_by: [ISSUE-001]
blocks: [ISSUE-002]
prd: docs/prds/2026-05-30-production-readiness-review-skill.md
---

# ISSUE-003: Add Production Readiness aiwf Commands

## Intent

Expose the new production readiness review through `aiwf production-readiness` and the shorter `aiwf ready` alias on both macOS and Windows.

## Vertical Slice

This slice connects the reusable skill to the command-line workflow. The observable outcome is that users can run `aiwf production-readiness [scope-or-notes.md]` or `aiwf ready [scope-or-notes.md]` and Codex launches with the `production-readiness-review` skill, preserving optional scope input and instructing the agent to write the PRD-style report.

## Acceptance Criteria

- The generated macOS `aiwf` help text in `mac-bootstrap/01-mac-bootstrap.sh` lists `aiwf production-readiness [scope-or-notes.md]` and `aiwf ready [scope-or-notes.md]`.
- The generated macOS `aiwf` command handling supports both `production-readiness` and `ready`.
- The macOS command accepts an optional document path, normalizes it with the existing document resolution helper, and passes the relative path into the Codex prompt when present.
- The macOS command launches Codex with `Use production-readiness-review` and instructs the agent to run a final advisory release-level review and save one report under `docs/prds/YYYY-MM-DD-production-readiness-review.md`.
- The generated Windows `aiwf.ps1` help text in `windows-bootstrap/02-user-bootstrap.ps1` lists `aiwf.ps1 production-readiness [scope-or-notes.md]` and `aiwf.ps1 ready [scope-or-notes.md]`.
- The generated Windows `aiwf.ps1` command handling supports both `production-readiness` and `ready`.
- The Windows command accepts an optional document path with the existing `Resolve-Doc` helper and passes the relative path into the Codex prompt when present.
- Both platform prompts make clear the command writes a report only and does not create follow-up issue files directly.
- Helper behavior respects the existing root, sandbox, and shell guidance patterns in each bootstrap script.
- `scripts/install-aiwf.sh` still works with the updated macOS bootstrap extraction path, or is updated if needed.

## Affected Modules

- `mac-bootstrap/01-mac-bootstrap.sh`: Generated `aiwf` help and command implementation.
- `windows-bootstrap/02-user-bootstrap.ps1`: Generated `aiwf.ps1` help and command implementation.
- `scripts/install-aiwf.sh`: Validate compatibility with macOS helper extraction; update only if necessary.

## Test Plan

- Run `bash -n mac-bootstrap/01-mac-bootstrap.sh`.
- If PowerShell is available, run a parser-level check for `windows-bootstrap/02-user-bootstrap.ps1`.
- Run `rg -n "production-readiness|aiwf ready|production-readiness-review" mac-bootstrap/01-mac-bootstrap.sh windows-bootstrap/02-user-bootstrap.ps1`.
- Use a temporary target to run `CODEX_FLOW_AIWF_TARGET="$(mktemp)" ./scripts/install-aiwf.sh`, then run the generated helper with `help` and confirm both new commands appear.
- Inspect both platform prompts to confirm optional scope handling, report-only behavior, and `docs/prds/YYYY-MM-DD-production-readiness-review.md` output instructions.

## Notes

- This issue depends on `ISSUE-001` because the command should launch an existing skill.
- Do not update the public workflow docs in this issue; that is covered by `ISSUE-002`.
- Preserve existing unrelated uncommitted changes in bootstrap scripts.

## Checks Run

- `bash -n mac-bootstrap/01-mac-bootstrap.sh`
- `pwsh -NoLogo -NoProfile -Command '$errors = $null; [System.Management.Automation.PSParser]::Tokenize((Get-Content -Raw "windows-bootstrap/02-user-bootstrap.ps1"), [ref]$errors) > $null; if ($errors) { $errors; exit 1 }'`
- `rg -n "production-readiness|aiwf ready|production-readiness-review" mac-bootstrap/01-mac-bootstrap.sh windows-bootstrap/02-user-bootstrap.ps1`
- `rg -n "aiwf ready|aiwf\\.ps1 ready|production-readiness-review|production-readiness" mac-bootstrap/01-mac-bootstrap.sh windows-bootstrap/02-user-bootstrap.ps1`
- `CODEX_FLOW_AIWF_TARGET="$(mktemp)" ./scripts/install-aiwf.sh` followed by generated helper `help`
