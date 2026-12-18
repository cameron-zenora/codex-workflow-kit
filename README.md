# Codex Workflow Kit

Portable skills and bootstrap scripts for the PRD -> Kanban -> implementation -> review workflow.

## Skills Included

- `grill-with-docs`
- `grill-me`
- `choose-next-move`
- `write-prd`
- `break-prd-to-issues`
- `implement-issue-tdd`
- `review-work`
- `qa-to-issues`
- `production-readiness-review`
- `improve-architecture`
- `run-afk-loop`
- `run-parallel-agents`
- `design-ui`
- `frontend-prototype`
- `tired-user-ui-pass`
- `netlify-forms`
- `netlify-astro-deploy`

## Install Skills

Windows PowerShell:

```powershell
.\scripts\install-skills.ps1
```

macOS/Linux:

```bash
./scripts/install-skills.sh
```

This copies `skills/*` into your Codex skills folder:

- Windows: `%USERPROFILE%\.codex\skills`
- macOS/Linux: `~/.codex/skills`

## How To Use It

Read [docs/HOW_TO_USE.md](docs/HOW_TO_USE.md).

Short version:

```text
choose-next-move when unsure
-> grill-with-docs
-> write-prd
-> break-prd-to-issues
-> implement one issue
-> review in fresh context
-> fix findings
-> review again
-> QA
-> production-readiness-review
-> done
```

## Update Skills Later

Pull the latest repo, then rerun the installer:

```bash
git pull
./scripts/install-skills.sh
```

or on Windows:

```powershell
git pull
.\scripts\install-skills.ps1
```

## Update The `aiwf` Helper

If `aiwf help` does not show `afk`, refresh the helper without rerunning the full bootstrap:

```bash
./scripts/install-aiwf.sh
```

## Fresh Windows Machine

Use the scripts in `windows-bootstrap/`:

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
cd .\windows-bootstrap
.\01-admin-bootstrap.ps1
```

Reboot, then:

```powershell
cd .\windows-bootstrap
.\02-user-bootstrap.ps1 -GitName "Your Name" -GitEmail "you@example.com" -ProjectsDir "$HOME\Code"
```

Then sign in:

```powershell
gh auth login
gh auth setup-git
codex login
```

## Workflow

```text
choose-next-move when unsure
-> grill-with-docs
-> write-prd
-> break-prd-to-issues
-> implement-issue-tdd
-> review-work
-> implement review fixes
-> review again
-> QA
-> production-readiness-review
-> done
```

Use Codex GUI for the real agent work. Use shell scripts for setup and quick state checks.

This kit borrows the Waza idea of named engineering moves: do not rely on "be a good engineer" as a vague instruction. Pick the move that matches the moment, create evidence, then continue.

If you are new to development or unsure which skill fits, start with `choose-next-move`. Describe what is happening in normal language, such as "I have an idea", "something broke", "the UI feels off", or "can this ship?". It will route you to the smallest useful next step.

`grill-with-docs` is the default for codebases because it reads and maintains `CONTEXT.md` and ADRs while it asks questions. Keep `grill-me` for non-codebase thinking, writing, or personal planning.

Use `design-ui` when a frontend needs a stronger visual direction before implementation. It is inspired by popular frontend design skills such as Anthropic's `frontend-design`, with extra workflow-kit guardrails for product fit, responsive behavior, accessibility, realistic states, and handoff into PRDs or issues.

For mature projects, add a local review adapter at `.agents/skills/code-review/SKILL.md`. Use [docs/templates/code-review-adapter-SKILL.md](docs/templates/code-review-adapter-SKILL.md) as the starting point. This lets `review-work` apply project-specific build commands, hard stops, framework risks, and release-safety checks.

Use `production-readiness-review` as the final advisory release check before push or deploy. It writes one PRD-style report under `docs/prds/YYYY-MM-DD-production-readiness-review.md` with a result of `ready`, `ready_with_risks`, `needs_fixes`, or `do_not_ship`. If the report identifies remediation work, feed it to `break-prd-to-issues`; the readiness review itself does not create issue files or replace human deployment judgment.

## Overnight AFK

After issues are prepared and marked `AFK`, run:

```powershell
aiwf afk
```

By default, this is the full unattended loop: it repeatedly launches Codex in fresh child contexts, reviews each completed slice, fixes blocking review findings when it can, refreshes the board, and keeps moving until no AFK work remains, a HITL decision is next, or a run fails.

For a lightweight implementation-only run, use:

```powershell
aiwf afk --implementation-only
```

This repeatedly launches Codex on the next unblocked `todo` + `AFK` issue and stops when no AFK work remains, a HITL decision is next, or a run fails.

On Windows, `aiwf` defaults these Codex runs to `danger-full-access` to avoid Windows sandbox launch failures. Set `CODEX_FLOW_SANDBOX` to override that behavior.

For review between issues without automatic fixing, use:

```powershell
aiwf afk --review-between --through-review
```

That mode writes fresh-context review notes under `reviews/`. When a review note reports `blocking_findings: 0`, `aiwf` marks the AFK issue `done` so dependent HITL or AFK issues can proceed.

The explicit long form still works when you want the mode visible in shell history:

```powershell
aiwf afk --review-between --fix-findings --through-review
```

For a resilient version that retries transient Codex Spark capacity/availability errors automatically:

```bash
./scripts/aiwf-afk-retry.sh
```

Optional tuning (Bash env vars):

- `AIWF_AFK_RETRY_MAX_ATTEMPTS` (default `8`)
- `AIWF_AFK_RETRY_INITIAL_DELAY_SECONDS` (default `2`)
- `AIWF_AFK_RETRY_MAX_DELAY_SECONDS` (default `120`)
- `AIWF_AFK_RETRY_JITTER_SECONDS` (default `3`)

Each spawned `codex exec` has a timeout guard so a finished-but-stuck child process cannot hold the overnight loop forever. The default is 5400 seconds. Override it per shell when needed:

```powershell
$env:CODEX_FLOW_EXEC_TIMEOUT_SECONDS = "7200"
aiwf afk
```

Set `CODEX_FLOW_EXEC_TIMEOUT_SECONDS=0` to disable the guard.
