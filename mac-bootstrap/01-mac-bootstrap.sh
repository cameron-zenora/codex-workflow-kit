#!/usr/bin/env bash
set -euo pipefail

GIT_NAME=""
GIT_EMAIL=""
PROJECTS_DIR="$HOME/Code"
SKIP_METEOR=0
SKIP_DOCKER=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --git-name)
      GIT_NAME="${2:-}"
      shift 2
      ;;
    --git-email)
      GIT_EMAIL="${2:-}"
      shift 2
      ;;
    --projects-dir)
      PROJECTS_DIR="${2:-}"
      shift 2
      ;;
    --skip-meteor)
      SKIP_METEOR=1
      shift
      ;;
    --skip-docker)
      SKIP_DOCKER=1
      shift
      ;;
    -h|--help)
      cat <<'HELP'
Usage:
  ./mac-bootstrap/01-mac-bootstrap.sh --git-name "Your Name" --git-email "you@example.com"

Options:
  --projects-dir DIR
  --skip-meteor
  --skip-docker
HELP
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

ensure_xcode_tools() {
  if xcode-select -p >/dev/null 2>&1; then
    return 0
  fi

  echo "Xcode Command Line Tools are required."
  echo "Run: xcode-select --install"
  exit 1
}

ensure_homebrew() {
  if command -v brew >/dev/null 2>&1; then
    return 0
  fi

  echo "Installing Homebrew..."
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

ensure_shell_profile() {
  local brew_path=""
  local profile="$HOME/.zprofile"

  if [ -x /opt/homebrew/bin/brew ]; then
    brew_path='eval "$(/opt/homebrew/bin/brew shellenv)"'
  elif [ -x /usr/local/bin/brew ]; then
    brew_path='eval "$(/usr/local/bin/brew shellenv)"'
  fi

  if [ -n "$brew_path" ]; then
    touch "$profile"
    if ! grep -Fq "$brew_path" "$profile"; then
      printf '\n%s\n' "$brew_path" >> "$profile"
    fi
  fi

  mkdir -p "$HOME/.local/bin"
  touch "$profile"
  if ! grep -Fq 'export PATH="$HOME/.local/bin:$PATH"' "$profile"; then
    printf '\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$profile"
  fi
  export PATH="$HOME/.local/bin:$PATH"
}

brew_install() {
  local package="$1"
  if brew list "$package" >/dev/null 2>&1; then
    echo "Already installed: $package"
  else
    brew install "$package"
  fi
}

brew_install_cask() {
  local package="$1"
  if brew list --cask "$package" >/dev/null 2>&1; then
    echo "Already installed cask: $package"
  else
    brew install --cask "$package"
  fi
}

configure_git() {
  if [ -n "$GIT_NAME" ]; then
    git config --global user.name "$GIT_NAME"
  fi
  if [ -n "$GIT_EMAIL" ]; then
    git config --global user.email "$GIT_EMAIL"
  fi

  git config --global init.defaultBranch main
  git config --global pull.rebase false
  git config --global fetch.prune true
  git config --global core.autocrlf false
}

ensure_ssh_key() {
  local ssh_dir="$HOME/.ssh"
  local key_path="$ssh_dir/id_ed25519"
  local comment="${GIT_EMAIL:-$(whoami)@$(hostname)}"

  mkdir -p "$ssh_dir"
  chmod 700 "$ssh_dir"

  if [ ! -f "$key_path" ]; then
    ssh-keygen -t ed25519 -C "$comment" -f "$key_path" -N ""
  fi

  echo ""
  echo "SSH public key:"
  cat "$key_path.pub"
}

install_codex_cli() {
  npm install -g @openai/codex
}

install_meteor() {
  if [ "$SKIP_METEOR" -eq 1 ]; then
    return 0
  fi
  npm install -g meteor --ignore-meteor-setup-exec-path --foreground-script
}

install_vscode_extensions() {
  if ! command -v code >/dev/null 2>&1; then
    echo "VS Code CLI 'code' not found yet. Open VS Code and install the shell command if needed."
    return 0
  fi

  local extensions=(
    dbaeumer.vscode-eslint
    svelte.svelte-vscode
    bradlc.vscode-tailwindcss
    esbenp.prettier-vscode
    github.vscode-github-actions
    github.vscode-pull-request-github
    eamodio.gitlens
    ms-azuretools.vscode-docker
    ms-vscode.powershell
  )

  for extension in "${extensions[@]}"; do
    code --install-extension "$extension" --force
  done
}

install_aiwf() {
  local target="$HOME/.local/bin/aiwf"
  if [ -f "$ROOT/scripts/aiwf" ]; then
    install -m 755 "$ROOT/scripts/aiwf" "$target"
    return
  fi
  cat > "$target" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

command_name="$(basename "$0")"
subcommand="${1:-help}"
if [ "$#" -gt 0 ]; then
  shift
fi

find_root() {
  if [ -n "${CODEX_FLOW_ROOT:-}" ]; then
    cd "$CODEX_FLOW_ROOT"
    pwd
    return 0
  fi
  if git rev-parse --show-toplevel >/dev/null 2>&1; then
    git rev-parse --show-toplevel
    return 0
  fi
  pwd
}

ROOT="$(find_root)"
ISSUES_DIR="${CODEX_FLOW_ISSUES_DIR:-$ROOT/issues}"
SANDBOX="${CODEX_FLOW_SANDBOX:-workspace-write}"
ALLOW_REVIEW_BLOCKERS=0
SHELL_GUIDANCE="Do not leave dev servers, watch commands, or long-running smoke servers in the foreground; if you start one, stop it before returning."
CODEX_BIN="${CODEX_FLOW_CODEX_BIN:-codex}"
IMPLEMENT_MODEL="${CODEX_FLOW_IMPLEMENT_MODEL:-gpt-5.6-terra}"
IMPLEMENT_REASONING="${CODEX_FLOW_IMPLEMENT_REASONING:-medium}"
TERRA_REVIEW_MODEL="${CODEX_FLOW_TERRA_REVIEW_MODEL:-gpt-5.6-terra}"
TERRA_REVIEW_REASONING="${CODEX_FLOW_TERRA_REVIEW_REASONING:-medium}"
FINAL_REVIEW_MODEL="${CODEX_FLOW_FINAL_REVIEW_MODEL:-gpt-5.6-sol}"
FINAL_REVIEW_REASONING="${CODEX_FLOW_FINAL_REVIEW_REASONING:-high}"

codex_exec() {
  local timeout_seconds="${CODEX_FLOW_EXEC_TIMEOUT_SECONDS:-5400}"
  if [ "$timeout_seconds" = "0" ]; then
    "$CODEX_BIN" "$@" </dev/null
    return $?
  fi

  python3 - "$timeout_seconds" "$CODEX_BIN" "$@" <<'PY'
import os
import signal
import subprocess
import sys

timeout = int(sys.argv[1])
command = sys.argv[2:]
process = subprocess.Popen(command, start_new_session=True, stdin=subprocess.DEVNULL)

def stop_process_group():
    try:
        os.killpg(process.pid, signal.SIGTERM)
        process.wait(timeout=10)
    except Exception:
        try:
            os.killpg(process.pid, signal.SIGKILL)
        except Exception:
            pass

try:
    sys.exit(process.wait(timeout=timeout))
except subprocess.TimeoutExpired:
    print(
        f"Codex timed out after {timeout} second(s); stopping that process group and refreshing the board.",
        file=sys.stderr,
    )
    stop_process_group()
    sys.exit(124)
except KeyboardInterrupt:
    print(
        "Interrupted; stopping that Codex process group.",
        file=sys.stderr,
    )
    stop_process_group()
    sys.exit(130)
PY
}

codex_exec_implement() {
  codex_exec --model "$IMPLEMENT_MODEL" -c "model_reasoning_effort=\"$IMPLEMENT_REASONING\"" "$@"
}

codex_exec_terra_review() {
  codex_exec --model "$TERRA_REVIEW_MODEL" -c "model_reasoning_effort=\"$TERRA_REVIEW_REASONING\"" "$@"
}

codex_exec_final_review() {
  codex_exec --model "$FINAL_REVIEW_MODEL" -c "model_reasoning_effort=\"$FINAL_REVIEW_REASONING\"" "$@"
}

issue_field() {
  local file="$1"
  local field="$2"
  awk -F': ' -v field="$field" '$0 ~ "^" field ": " { value = $2; sub(/\r$/, "", value); print value; exit }' "$file"
}

issue_by_id() {
  local id="$1"
  local file
  for file in "$ISSUES_DIR"/*.md; do
    [ -e "$file" ] || continue
    if [ "$(issue_field "$file" id)" = "$id" ]; then
      echo "$file"
      return 0
    fi
  done
  return 1
}

issue_done() {
  local id="$1"
  local file
  file="$(issue_by_id "$id" || true)"
  [ -n "$file" ] && [ "$(issue_field "$file" status)" = "done" ]
}

review_path() {
  local id="$1"
  echo "$ROOT/reviews/$id-review.md"
}

review_passed() {
  local id="$1"
  local file blocking result action reviewer
  file="$(review_path "$id")"
  [ -f "$file" ] || return 1
  blocking="$(issue_field "$file" blocking_findings)"
  result="$(issue_field "$file" result)"
  action="$(issue_field "$file" afk_action)"
  reviewer="$(issue_field "$file" reviewer)"
  [ "$reviewer" = "sol" ] && \
    [ "$blocking" = "0" ] && \
    [ "$result" = "pass" ] && \
    [ "$action" = "pass" ]
}

terra_review_passed() {
  local id="$1"
  local file blocking result action reviewer
  file="$(review_path "$id")"
  [ -f "$file" ] || return 1
  blocking="$(issue_field "$file" blocking_findings)"
  result="$(issue_field "$file" result)"
  action="$(issue_field "$file" afk_action)"
  reviewer="$(issue_field "$file" reviewer)"
  [ "$reviewer" = "terra" ] && \
    [ "$blocking" = "0" ] && \
    [ "$result" = "pass" ] && \
    [ "$action" = "pass" ]
}

set_issue_status() {
  local file="$1"
  local next_status="$2"
  local tmp
  tmp="$(mktemp)"

  if ! awk -F': ' -v status="$next_status" '
    BEGIN { updated = 0 }
    /^status: / && !updated {
      print "status: " status
      updated = 1
      next
    }
    { print }
    END { if (!updated) exit 1 }
  ' "$file" > "$tmp"; then
    rm -f "$tmp"
    echo "Could not update status in $file" >&2
    exit 1
  fi

  mv "$tmp" "$file"
}

issue_complete_for_blocker() {
  local id="$1"
  local file status
  file="$(issue_by_id "$id" || true)"
  [ -n "$file" ] || return 1
  status="$(issue_field "$file" status)"
  [ "$status" = "done" ] || { [ "$ALLOW_REVIEW_BLOCKERS" -eq 1 ] && [ "$status" = "review" ] && review_passed "$id"; }
}

issue_unblocked() {
  local file="$1"
  local raw blocker
  raw="$(issue_field "$file" blocked_by)"
  if [ -z "$raw" ] || [ "$raw" = "[]" ]; then
    return 0
  fi

  for blocker in $(printf "%s" "$raw" | sed -E 's/[][]//g; s/,/ /g'); do
    case "$blocker" in
      ISSUE-*)
        if ! issue_complete_for_blocker "$blocker"; then
          return 1
        fi
        ;;
    esac
  done
  return 0
}

incomplete_blockers() {
  local file="$1"
  local raw blocker missing=""
  raw="$(issue_field "$file" blocked_by)"
  if [ -z "$raw" ] || [ "$raw" = "[]" ]; then
    return 0
  fi

  for blocker in $(printf "%s" "$raw" | sed -E 's/[][]//g; s/,/ /g'); do
    case "$blocker" in
      ISSUE-*)
        if ! issue_complete_for_blocker "$blocker"; then
          missing="${missing}${missing:+ }$blocker"
        fi
        ;;
    esac
  done
  printf "%s" "$missing"
}

next_afk_issue() {
  local file
  [ -d "$ISSUES_DIR" ] || return 1
  for file in "$ISSUES_DIR"/*.md; do
    [ -e "$file" ] || continue
    if [ "$(issue_field "$file" status)" = "todo" ] && \
       [ "$(issue_field "$file" type)" = "AFK" ] && \
       issue_unblocked "$file"; then
      echo "$file"
      return 0
    fi
  done
  return 1
}

next_review_issue() {
  local file id
  [ -d "$ISSUES_DIR" ] || return 1
  for file in "$ISSUES_DIR"/*.md; do
    [ -e "$file" ] || continue
    id="$(issue_field "$file" id)"
    if [ "$(issue_field "$file" status)" = "review" ] && \
       [ "$(issue_field "$file" type)" = "AFK" ] && \
       ! review_passed "$id" && \
       issue_unblocked "$file"; then
      echo "$file"
      return 0
    fi
  done
  return 1
}

reconcile_passed_reviews() {
  local file id
  [ -d "$ISSUES_DIR" ] || return 0
  for file in "$ISSUES_DIR"/*.md; do
    [ -e "$file" ] || continue
    id="$(issue_field "$file" id)"
    if [ "$(issue_field "$file" status)" = "review" ] && \
       [ "$(issue_field "$file" type)" = "AFK" ] && \
       review_passed "$id"; then
      set_issue_status "$file" "done"
    fi
  done
}

normalize_issue_path() {
  local input="${1:-}"
  local file

  [ -n "$input" ] || { echo "Missing issue file or id" >&2; exit 1; }

  if [ -f "$input" ]; then
    realpath "$input"
    return 0
  fi

  if [ -f "$ROOT/$input" ]; then
    realpath "$ROOT/$input"
    return 0
  fi

  if [[ "$input" =~ ^[0-9]+$ ]]; then
    file="$(find "$ISSUES_DIR" -maxdepth 1 -type f -name "$input-*.md" | sort | head -n 1)"
    if [ -n "$file" ]; then
      realpath "$file"
      return 0
    fi
  fi

  if [[ "$input" =~ ^ISSUE-[0-9]+$ ]]; then
    file="$(issue_by_id "$input" || true)"
    if [ -n "$file" ]; then
      realpath "$file"
      return 0
    fi
  fi

  echo "Could not find issue: $input" >&2
  exit 1
}

normalize_doc_path() {
  local input="${1:-}"

  [ -n "$input" ] || return 1

  if [ -f "$input" ]; then
    realpath "$input"
    return 0
  fi

  if [ -f "$ROOT/$input" ]; then
    realpath "$ROOT/$input"
    return 0
  fi

  return 1
}

latest_prd() {
  [ -d "$ROOT/docs/prds" ] || return 1
  find "$ROOT/docs/prds" -maxdepth 1 -type f -name '*.md' | sort | tail -n 1
}

codex_review_issue() {
  local file="$1"
  local stage="${2:-terra}"
  local id review label review_exec reviewer stage_guidance status
  mkdir -p "$ROOT/reviews"
  id="$(issue_field "$file" id)"
  review="$(review_path "$id")"
  if [ "$stage" = "final" ]; then
    label="Final Sol review"
    review_exec=codex_exec_final_review
    reviewer="sol"
    stage_guidance="This is the one final Sol review after a Terra review passed with no outstanding findings. A pass from this review is the only review result that may complete the issue."
  else
    label="Terra review"
    review_exec=codex_exec_terra_review
    reviewer="terra"
    stage_guidance="This is the iterative Terra review. Even if it passes, do not mark the issue done: aiwf must run one final Sol review next."
  fi
  echo "$label: $file -> $review"
  if "$review_exec" --ask-for-approval never exec -C "$ROOT" --sandbox "$SANDBOX" "Use review-work. Review the current uncommitted changes against $file in a fresh context. $stage_guidance $SHELL_GUIDANCE Do not modify implementation files or issue files. You may only create or replace the review note at $review. Write YAML-style metadata at the top with issue: $id; reviewer: $reviewer; result: pass, needs-fix, or blocked; blocking_findings: the count of actual P0/P1/P2 repository defects; and afk_action: pass, fix, or stop. Use result: blocked, blocking_findings: 0, and afk_action: stop when acceptance depends on unavailable environment, external access, human judgment, or evidence that no repository change can produce. Use result: needs-fix and afk_action: fix only for an actionable repository defect. Findings first, ordered by severity. Include tests run or not run. Do not paste the full diff. AFK owns completion after the final Sol review: do not change issue status or commit."; then
    status=0
  else
    status=$?
  fi
  if [ "$status" -eq 124 ]; then
    return 124
  fi
  if [ "$status" -ne 0 ]; then
    echo "$label failed while reviewing $file" >&2
    exit 1
  fi
  if review_passed "$id"; then
    set_issue_status "$file" "done"
    echo "Review passed for $id; marked issue done."
  elif terra_review_passed "$id"; then
    echo "Terra review passed for $id; final Sol review is now required."
  fi
}

codex_fix_findings() {
  local file="$1"
  local id review
  id="$(issue_field "$file" id)"
  review="$(review_path "$id")"
  echo "Fixing review findings for $file from $review"
  if codex_exec_implement --ask-for-approval never exec -C "$ROOT" --sandbox "$SANDBOX" "Use implement-issue-tdd. Fix only the blocking findings in $review for $file. $SHELL_GUIDANCE Read the issue, review note, linked PRD, and relevant code first. Do not expand scope beyond the review findings. Run the issue test plan and relevant checks. Keep the issue in review, update issue notes with checks run, and stop after this issue."; then
    status=0
  else
    status=$?
  fi
  if [ "$status" -eq 124 ]; then
    return 124
  fi
  if [ "$status" -ne 0 ]; then
    echo "Codex fix failed while fixing $file" >&2
    exit 1
  fi
}

case "$subcommand" in
  help|-h|--help)
    cat <<HELP
aiwf commands:
  aiwf init
  aiwf root
  aiwf status
  aiwf next
  aiwf next --through-review
  aiwf grill [brief-or-notes.md]
  aiwf grill-with-docs [brief-or-notes.md]
  aiwf grill-me [brief-or-notes.md]
  aiwf prd [brief-or-grill-summary.md]
  aiwf issues [docs/prds/example.md]
  aiwf production-readiness [scope-or-notes.md]
  aiwf ready [scope-or-notes.md]
  aiwf hitl <issue-file|ISSUE-003|003> [--force]
  aiwf decide <issue-file|ISSUE-003|003> [--force]
  aiwf implement <issue-file|ISSUE-001|001>
  aiwf afk-once
  aiwf afk
  aiwf afk --implementation-only
  aiwf afk --through-review
  aiwf afk --review-between --through-review
  aiwf afk --review-between --fix-findings --through-review
  aiwf review <issue-file|ISSUE-001|001>

Env:
  CODEX_FLOW_EXEC_TIMEOUT_SECONDS=5400 by default; set 0 to disable.
  CODEX_FLOW_IMPLEMENT_MODEL=gpt-5.6-terra and CODEX_FLOW_IMPLEMENT_REASONING=medium by default.
  CODEX_FLOW_TERRA_REVIEW_MODEL=gpt-5.6-terra and CODEX_FLOW_TERRA_REVIEW_REASONING=medium by default.
  CODEX_FLOW_FINAL_REVIEW_MODEL=gpt-5.6-sol and CODEX_FLOW_FINAL_REVIEW_REASONING=high by default.
HELP
    ;;
  init)
    mkdir -p "$ROOT/docs/prds" "$ROOT/docs/adr" "$ROOT/issues" "$ROOT/reviews" "$ROOT/qa"
    echo "Initialized Codex Flow folders in $ROOT"
    ;;
  root)
    echo "$ROOT"
    ;;
  status)
    [ -d "$ISSUES_DIR" ] || { echo "No issues directory found at $ISSUES_DIR" >&2; exit 1; }
    reconcile_passed_reviews
    printf "%-10s %-8s %-5s %-9s %-18s %s\n" "ID" "STATUS" "TYPE" "READY" "BLOCKED_BY" "TITLE"
    for file in "$ISSUES_DIR"/*.md; do
      [ -e "$file" ] || continue
      id="$(issue_field "$file" id)"
      status="$(issue_field "$file" status)"
      type="$(issue_field "$file" type)"
      blocked_by="$(issue_field "$file" blocked_by)"
      title="$(issue_field "$file" title)"
      if [ "$status" = "done" ]; then
        ready="done"
      elif issue_unblocked "$file"; then
        ready="ready"
      else
        ready="blocked"
      fi
      printf "%-10s %-8s %-5s %-9s %-18s %s\n" "$id" "$status" "$type" "$ready" "$blocked_by" "$title"
    done
    ;;
  next)
    reconcile_passed_reviews
    for arg in "$@"; do
      if [ "$arg" = "--through-review" ]; then
        ALLOW_REVIEW_BLOCKERS=1
      fi
    done
    next="$(next_afk_issue || true)"
    if [ -n "$next" ]; then echo "$next"; else echo "NO_MORE_AFK_TASKS"; fi
    ;;
  grill|grill-with-docs)
    source_path="${1:-}"
    if [ -n "$source_path" ]; then
      doc="$(normalize_doc_path "$source_path" || true)"
      [ -n "${doc:-}" ] || { echo "Could not find source document: $source_path" >&2; exit 1; }
      doc_rel="${doc#$ROOT/}"
      exec codex -C "$ROOT" --sandbox "$SANDBOX" "Use grill-with-docs on $doc_rel. Do not implement app code. Read existing CONTEXT.md, CONTEXT-MAP.md, domain docs, ADRs, and relevant code before asking substantive questions. Interview me one question at a time until we reach shared understanding. For each question, give your recommended answer. Maintain CONTEXT.md and ADRs as shared language or hard-to-reverse decisions settle. When aligned, summarize decisions, shared language changes, ADRs, non-goals, unresolved questions, and recommend the next step."
    else
      exec codex -C "$ROOT" --sandbox "$SANDBOX" "Use grill-with-docs. Do not implement app code. Ask me for the idea, brief, or problem, then read existing CONTEXT.md, CONTEXT-MAP.md, domain docs, ADRs, and relevant code before asking substantive questions. Interview me one question at a time until we reach shared understanding. For each question, give your recommended answer. Maintain CONTEXT.md and ADRs as shared language or hard-to-reverse decisions settle. When aligned, summarize decisions, shared language changes, ADRs, non-goals, unresolved questions, and recommend the next step."
    fi
    ;;
  grill-me)
    source_path="${1:-}"
    if [ -n "$source_path" ]; then
      doc="$(normalize_doc_path "$source_path" || true)"
      [ -n "${doc:-}" ] || { echo "Could not find source document: $source_path" >&2; exit 1; }
      doc_rel="${doc#$ROOT/}"
      exec codex -C "$ROOT" --sandbox "$SANDBOX" "Use grill-me on $doc_rel. Interview me one question at a time until we reach shared understanding. For each question, give your recommended answer. When aligned, summarize decisions, non-goals, unresolved questions, and recommend the next step."
    else
      exec codex -C "$ROOT" --sandbox "$SANDBOX" "Use grill-me. Ask me for the idea, brief, or problem, then interview me one question at a time until we reach shared understanding. For each question, give your recommended answer. When aligned, summarize decisions, non-goals, unresolved questions, and recommend the next step."
    fi
    ;;
  prd)
    source_path="${1:-}"
    if [ -n "$source_path" ]; then
      doc="$(normalize_doc_path "$source_path" || true)"
      [ -n "${doc:-}" ] || { echo "Could not find source document: $source_path" >&2; exit 1; }
      doc_rel="${doc#$ROOT/}"
      exec codex -C "$ROOT" --sandbox "$SANDBOX" "Use write-prd on $doc_rel. If important decisions are missing, ask concise questions with recommended defaults. Save the PRD under docs/prds/YYYY-MM-DD-short-feature-name.md."
    else
      exec codex -C "$ROOT" --sandbox "$SANDBOX" "Use write-prd. Ask me for the grill-with-docs or grill-me summary, brief, or transcript if it is not already available. Save the PRD under docs/prds/YYYY-MM-DD-short-feature-name.md."
    fi
    ;;
  issues|plan)
    source_path="${1:-}"
    if [ -n "$source_path" ]; then
      prd="$(normalize_doc_path "$source_path" || true)"
      [ -n "${prd:-}" ] || { echo "Could not find PRD: $source_path" >&2; exit 1; }
    else
      prd="$(latest_prd || true)"
      [ -n "$prd" ] || { echo "No PRD supplied and none found in docs/prds" >&2; exit 1; }
    fi
    prd_rel="${prd#$ROOT/}"
    exec codex -C "$ROOT" --sandbox "$SANDBOX" "Use break-prd-to-issues on $prd_rel. Create local vertical-slice issue files in issues/. Prefer traceable bullets over horizontal phases. Mark each issue AFK or HITL. Include blockers, acceptance criteria, affected modules, and test plan. Show the dependency order before finishing."
    ;;
  production-readiness|ready)
    source_path="${1:-}"
    if [ -n "$source_path" ]; then
      doc="$(normalize_doc_path "$source_path" || true)"
      [ -n "${doc:-}" ] || { echo "Could not find source document: $source_path" >&2; exit 1; }
      doc_rel="${doc#$ROOT/}"
      exec codex -C "$ROOT" --sandbox "$SANDBOX" "Use production-readiness-review with $doc_rel as release scope. $SHELL_GUIDANCE Run a final advisory release-level production readiness review for this repo. Inspect workflow artifacts, current git state, checks, deployment/config surfaces, security-relevant paths, and UI behavior when practical before asking questions. Save exactly one PRD-style report under docs/prds/YYYY-MM-DD-production-readiness-review.md. Do not create follow-up issue files directly; include a remediation backlog in the report for break-prd-to-issues."
    else
      exec codex -C "$ROOT" --sandbox "$SANDBOX" "Use production-readiness-review. $SHELL_GUIDANCE Run a final advisory release-level production readiness review for this repo. Inspect workflow artifacts, current git state, checks, deployment/config surfaces, security-relevant paths, and UI behavior when practical before asking questions. Save exactly one PRD-style report under docs/prds/YYYY-MM-DD-production-readiness-review.md. Do not create follow-up issue files directly; include a remediation backlog in the report for break-prd-to-issues."
    fi
    ;;
  hitl|decide)
    force=0
    issue_input=""
    for arg in "$@"; do
      case "$arg" in
        --force)
          force=1
          ;;
        *)
          if [ -z "$issue_input" ]; then
            issue_input="$arg"
          else
            echo "Unexpected argument for $subcommand: $arg" >&2
            exit 1
          fi
          ;;
      esac
    done
    issue="$(normalize_issue_path "$issue_input")"
    reconcile_passed_reviews
    issue_rel="${issue#$ROOT/}"
    if [ "$(issue_field "$issue" type)" != "HITL" ]; then
      echo "$issue_rel is not a HITL issue." >&2
      exit 1
    fi
    if [ "$(issue_field "$issue" status)" = "done" ]; then
      echo "$issue_rel is already done."
      exit 0
    fi
    missing="$(incomplete_blockers "$issue")"
    if [ -n "$missing" ] && [ "$force" -ne 1 ]; then
      echo "$issue_rel is blocked by unfinished issue(s): $missing" >&2
      echo "Finish the blockers first, or rerun with --force if you intentionally want to resolve this HITL early." >&2
      exit 1
    fi
    exec codex -C "$ROOT" --sandbox "$SANDBOX" "Resolve this human-in-the-loop issue: $issue_rel. Read the linked PRD and relevant issue context. Do not edit app code. Ask me the needed decisions one at a time. For each question, give your recommended default and tradeoff. Once I approve the decisions, update the issue file with the final decision table or notes and set its frontmatter status to done."
    ;;
  implement)
    issue="$(normalize_issue_path "${1:-}")"
    issue_rel="${issue#$ROOT/}"
    codex_exec_implement --ask-for-approval never exec -C "$ROOT" --sandbox "$SANDBOX" "Use implement-issue-tdd on $issue_rel. Implement only this issue. $SHELL_GUIDANCE Read the linked PRD, blockers, and relevant code first. Use TDD where practical. Run the issue test plan and relevant checks. Do not expand into other issues."
    ;;
  afk-once)
    reconcile_passed_reviews
    for arg in "$@"; do
      if [ "$arg" = "--through-review" ]; then
        ALLOW_REVIEW_BLOCKERS=1
      fi
    done
    next="$(next_afk_issue || true)"
    if [ -z "$next" ]; then
      echo "NO_MORE_AFK_TASKS"
      exit 0
    fi

    echo "AFK selecting $next"
    codex_exec_implement --ask-for-approval never exec -C "$ROOT" --sandbox "$SANDBOX" "Use run-afk-loop. Implement exactly this selected unblocked AFK issue: $next. Within this issue, use implement-issue-tdd. $SHELL_GUIDANCE Read the linked PRD, blockers, acceptance criteria, affected modules, and test plan. Use TDD where practical. Run the issue test plan and relevant checks. Keep the issue status in review, not done, when implementation is complete. Do not implement review, done, blocked, or HITL issues. Do not ask for confirmation between AFK issues. Stop this invocation after this issue so aiwf afk can refresh the board."
    ;;
  afk)
    reconcile_passed_reviews
    completed=0
    review_between=0
    fix_findings=0
    implementation_only=0
    afk_mode_flags=0
    for arg in "$@"; do
      case "$arg" in
        --implementation-only)
          implementation_only=1
          afk_mode_flags=1
          ;;
        --through-review)
          ALLOW_REVIEW_BLOCKERS=1
          afk_mode_flags=1
          ;;
        --review-between)
          review_between=1
          afk_mode_flags=1
          ;;
        --fix-findings)
          fix_findings=1
          afk_mode_flags=1
          ;;
      esac
    done
    if [ "$afk_mode_flags" -eq 0 ]; then
      ALLOW_REVIEW_BLOCKERS=1
      review_between=1
      fix_findings=1
    elif [ "$implementation_only" -eq 1 ]; then
      review_between=0
      fix_findings=0
    fi
    echo "Using Codex sandbox: $SANDBOX"
    if [ "$implementation_only" -eq 1 ]; then
      echo "Running implementation-only AFK loop."
    fi
    if [ "$ALLOW_REVIEW_BLOCKERS" -eq 1 ]; then
      echo "Treating review blockers with passing review notes as complete for AFK implementation chaining."
    fi
    if [ "$review_between" -eq 1 ]; then
      echo "Running fresh review-work between AFK implementation steps."
    fi
    if [ "$fix_findings" -eq 1 ]; then
      echo "Fixing blocking review findings automatically until review passes or Codex fails."
    fi
    if [ "${CODEX_FLOW_EXEC_TIMEOUT_SECONDS:-5400}" = "0" ]; then
      echo "Codex exec timeout disabled."
    else
      echo "Codex exec timeout: ${CODEX_FLOW_EXEC_TIMEOUT_SECONDS:-5400} second(s)."
    fi
    while true; do
      if [ "$review_between" -eq 1 ]; then
        review_issue="$(next_review_issue || true)"
        if [ -n "$review_issue" ]; then
          review_id="$(issue_field "$review_issue" id)"
          if terra_review_passed "$review_id"; then
            review_stage="final"
          else
            review_stage="terra"
          fi
          if codex_review_issue "$review_issue" "$review_stage"; then
            review_status=0
          else
            review_status=$?
          fi
          if [ "$review_status" -eq 124 ]; then
            continue
          fi
          if terra_review_passed "$review_id"; then
            continue
          fi
          if ! review_passed "$review_id"; then
            if [ "$fix_findings" -eq 1 ]; then
              if codex_fix_findings "$review_issue"; then
                fix_status=0
              else
                fix_status=$?
              fi
              if [ "$fix_status" -ne 0 ] && [ "$fix_status" -ne 124 ]; then
                echo "Codex fix failed while fixing $review_issue" >&2
                exit 1
              fi
              continue
            fi
            echo "Review for $review_id found blocking findings or did not write blocking_findings: 0; stopping for fixes." >&2
            exit 1
          fi
          continue
        fi
      fi

      next="$(next_afk_issue || true)"
      if [ -z "$next" ]; then
        echo "NO_MORE_AFK_TASKS"
        echo "AFK loop stopped after $completed issue(s)."
        break
      fi

      echo "AFK selecting $next"
      if codex_exec_implement --ask-for-approval never exec -C "$ROOT" --sandbox "$SANDBOX" "Use run-afk-loop. Implement exactly this selected unblocked AFK issue: $next. Within this issue, use implement-issue-tdd. $SHELL_GUIDANCE Read the linked PRD, blockers, acceptance criteria, affected modules, and test plan. Use TDD where practical. Run the issue test plan and relevant checks. Keep the issue status in review, not done, when implementation is complete. Do not implement review, done, blocked, or HITL issues. Do not ask for confirmation between AFK issues. Stop this invocation after this issue so aiwf afk can refresh the board."; then
        implementation_status=0
      else
        implementation_status=$?
      fi
      if [ "$implementation_status" -ne 0 ] && [ "$implementation_status" -ne 124 ]; then
        echo "Codex failed while working on $next" >&2
        exit 1
      fi

      status_after="$(issue_field "$next" status)"
      if [ "$implementation_status" -eq 124 ] && [ "$status_after" = "todo" ] && issue_unblocked "$next"; then
        echo "Codex timed out while working on $next, and the issue is still todo and unblocked; stopping to avoid repeating it." >&2
        exit 1
      fi
      if [ "$status_after" = "todo" ] && issue_unblocked "$next"; then
        echo "Issue $next is still todo and unblocked after Codex returned; stopping to avoid repeating it." >&2
        exit 1
      fi

      if [ "$review_between" -eq 1 ] && [ "$status_after" = "review" ]; then
        issue_id="$(issue_field "$next" id)"
        if codex_review_issue "$next" "terra"; then
          review_status=0
        else
          review_status=$?
        fi
        if [ "$review_status" -eq 124 ]; then
          continue
        fi
        if terra_review_passed "$issue_id"; then
          continue
        fi
        if ! review_passed "$issue_id"; then
          if [ "$fix_findings" -eq 1 ]; then
            if codex_fix_findings "$next"; then
              fix_status=0
            else
              fix_status=$?
            fi
            if [ "$fix_status" -ne 0 ] && [ "$fix_status" -ne 124 ]; then
              echo "Codex fix failed while fixing $next" >&2
              exit 1
            fi
            continue
          fi
          echo "Review for $issue_id found blocking findings or did not write blocking_findings: 0; stopping for fixes." >&2
          exit 1
        fi
      fi

      completed=$((completed + 1))
    done
    ;;
  review)
    issue="$(normalize_issue_path "${1:-}")"
    issue_id="$(issue_field "$issue" id)"
    codex_review_issue "$issue" "terra"
    if terra_review_passed "$issue_id"; then
      codex_review_issue "$issue" "final"
    fi
    ;;
  *)
    echo "Unknown command: $subcommand" >&2
    exit 1
    ;;
esac
EOF
  chmod +x "$target"
}

ensure_xcode_tools
ensure_homebrew
ensure_shell_profile

brew update
brew_install git
brew_install gh
brew_install node
brew_install python
brew_install uv
brew_install jq
brew_install ripgrep
brew_install fd
brew_install wget
brew_install mas
brew_install powershell/tap/powershell

brew_install_cask visual-studio-code
brew_install_cask github
brew_install_cask google-chrome
brew_install_cask iterm2
brew_install_cask font-jetbrains-mono

if [ "$SKIP_DOCKER" -eq 0 ]; then
  brew_install_cask docker
fi

mkdir -p "$PROJECTS_DIR"

configure_git
ensure_ssh_key
install_codex_cli
install_meteor
"$ROOT/scripts/install-skills.sh"
install_vscode_extensions
install_aiwf

echo ""
echo "Versions:"
git --version
gh --version | head -n 1
node --version
npm --version
codex --version
if command -v meteor >/dev/null 2>&1; then
  meteor --version
fi

echo ""
echo "Next manual sign-ins:"
echo "  gh auth login"
echo "  gh auth setup-git"
echo "  gh ssh-key add ~/.ssh/id_ed25519.pub --title \"$(hostname)\""
echo "  codex login"
echo ""
echo "Open Docker once if installed, and sign in to Codex GUI when ready."
