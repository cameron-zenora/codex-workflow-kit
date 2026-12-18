#!/usr/bin/env bash
set -euo pipefail

AIWF_UNDER_TEST="${1:?usage: test-aiwf-afk-model-gates.sh /path/to/aiwf}"
TEST_ROOT="$(mktemp -d)"
trap 'rm -rf "$TEST_ROOT"' EXIT

mkdir -p "$TEST_ROOT/issues" "$TEST_ROOT/reviews" "$TEST_ROOT/bin"

cat > "$TEST_ROOT/issues/001-first.md" <<'EOF'
id: ISSUE-001
title: First issue
status: todo
type: AFK
blocked_by: []
EOF

cat > "$TEST_ROOT/issues/002-second.md" <<'EOF'
id: ISSUE-002
title: Second issue
status: todo
type: AFK
blocked_by: []
EOF

cat > "$TEST_ROOT/bin/fake-codex" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

model=""
reasoning=""
previous=""
for arg in "$@"; do
  if [ "$previous" = "--model" ]; then model="$arg"; fi
  if [ "$previous" = "-c" ]; then reasoning="$arg"; fi
  previous="$arg"
done
prompt="${!#}"
issue="$(printf '%s' "$prompt" | grep -oE '/[^ ]+/issues/[^ ]+\.md' | head -n 1)"
id="$(awk '/^id: / { print $2; exit }' "$issue")"
review="$CODEX_FLOW_ROOT/reviews/$id-review.md"

if [[ "$prompt" == *"Implement exactly this selected unblocked AFK issue"* ]]; then
  kind="implement"
  sed -i.bak 's/^status: todo$/status: review/' "$issue"
  rm -f "$issue.bak"
elif [[ "$prompt" == *"Fix only the actionable repository findings"* ]] || [[ "$prompt" == *"Fix only the blocking findings"* ]]; then
  kind="fix"
elif [[ "$prompt" == *"reviewer: terra"* ]]; then
  kind="terra-review"
  result="pass"
  blocking="0"
  action="pass"
  printf 'issue: %s\nreviewer: terra\nresult: %s\nblocking_findings: %s\nafk_action: %s\n' "$id" "$result" "$blocking" "$action" > "$review"
elif [[ "$prompt" == *"reviewer: sol"* ]]; then
  kind="sol-review"
  if [ "$id" = "ISSUE-001" ]; then
    result="needs-fix"
    blocking="1"
    action="fix"
  else
    result="pass"
    blocking="0"
    action="pass"
  fi
  printf 'issue: %s\nreviewer: sol\nresult: %s\nblocking_findings: %s\nafk_action: %s\n' "$id" "$result" "$blocking" "$action" > "$review"
else
  echo "Unexpected prompt: $prompt" >&2
  exit 90
fi

printf '%s|%s|%s|%s\n' "$model" "$reasoning" "$kind" "$id" >> "$CODEX_FLOW_ROOT/invocations.log"
EOF
chmod +x "$TEST_ROOT/bin/fake-codex"

git -C "$TEST_ROOT" init -q
git -C "$TEST_ROOT" config user.name "AIWF test"
git -C "$TEST_ROOT" config user.email "aiwf-test@example.invalid"
git -C "$TEST_ROOT" add issues
git -C "$TEST_ROOT" commit -qm "test setup"

CODEX_FLOW_ROOT="$TEST_ROOT" \
CODEX_FLOW_CODEX_BIN="$TEST_ROOT/bin/fake-codex" \
CODEX_FLOW_EXEC_TIMEOUT_SECONDS=0 \
CODEX_FLOW_MAX_REVIEW_FIX_ATTEMPTS=6 \
"$AIWF_UNDER_TEST" afk > "$TEST_ROOT/output.log"

cat > "$TEST_ROOT/expected.log" <<'EOF'
gpt-5.6-terra|model_reasoning_effort="medium"|implement|ISSUE-001
gpt-5.6-terra|model_reasoning_effort="medium"|terra-review|ISSUE-001
gpt-5.6-sol|model_reasoning_effort="high"|sol-review|ISSUE-001
gpt-5.6-terra|model_reasoning_effort="medium"|fix|ISSUE-001
gpt-5.6-terra|model_reasoning_effort="medium"|terra-review|ISSUE-001
gpt-5.6-sol|model_reasoning_effort="high"|sol-review|ISSUE-001
gpt-5.6-terra|model_reasoning_effort="medium"|fix|ISSUE-001
gpt-5.6-terra|model_reasoning_effort="medium"|terra-review|ISSUE-001
gpt-5.6-sol|model_reasoning_effort="high"|sol-review|ISSUE-001
gpt-5.6-terra|model_reasoning_effort="medium"|fix|ISSUE-001
gpt-5.6-terra|model_reasoning_effort="medium"|terra-review|ISSUE-001
gpt-5.6-sol|model_reasoning_effort="high"|sol-review|ISSUE-001
gpt-5.6-terra|model_reasoning_effort="medium"|fix|ISSUE-001
gpt-5.6-terra|model_reasoning_effort="medium"|terra-review|ISSUE-001
gpt-5.6-sol|model_reasoning_effort="high"|sol-review|ISSUE-001
gpt-5.6-terra|model_reasoning_effort="medium"|implement|ISSUE-002
gpt-5.6-terra|model_reasoning_effort="medium"|terra-review|ISSUE-002
gpt-5.6-sol|model_reasoning_effort="high"|sol-review|ISSUE-002
EOF

diff -u "$TEST_ROOT/expected.log" "$TEST_ROOT/invocations.log"
grep -q '^status: review$' "$TEST_ROOT/issues/001-first.md"
grep -q '^status: done$' "$TEST_ROOT/issues/002-second.md"
grep -q '^reviewer: sol$' "$TEST_ROOT/reviews/ISSUE-001-review.md"
grep -q '^afk_action: stop$' "$TEST_ROOT/reviews/ISSUE-001-review.md"
grep -q '^afk_stop_reason: sol-review-limit$' "$TEST_ROOT/reviews/ISSUE-001-review.md"
grep -q '^sol_review_attempts: 5$' "$TEST_ROOT/reviews/ISSUE-001-review.md"
grep -q '^reviewer: sol$' "$TEST_ROOT/reviews/ISSUE-002-review.md"
grep -q '^NO_MORE_AFK_TASKS$' "$TEST_ROOT/output.log"

echo "AIWF AFK model-gate test passed."
