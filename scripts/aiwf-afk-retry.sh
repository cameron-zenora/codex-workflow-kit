#!/usr/bin/env bash
set -euo pipefail

MAX_ATTEMPTS="${AIWF_AFK_RETRY_MAX_ATTEMPTS:-8}"
INITIAL_DELAY_SECONDS="${AIWF_AFK_RETRY_INITIAL_DELAY_SECONDS:-2}"
MAX_DELAY_SECONDS="${AIWF_AFK_RETRY_MAX_DELAY_SECONDS:-120}"
JITTER_SECONDS="${AIWF_AFK_RETRY_JITTER_SECONDS:-3}"

AIWF_COMMAND=(aiwf afk)

if [ "$MAX_ATTEMPTS" -lt 1 ]; then
  echo "AIWF_AFK_RETRY_MAX_ATTEMPTS must be >= 1" >&2
  exit 1
fi

is_transient_failure() {
  local message="$1"
  if [ -z "$message" ]; then
    return 1
  fi

  if printf '%s' "$message" | LC_ALL=C grep -Eiq 'at capacity|capacity|overloaded|temporarily unavailable|try again|rate[ -]?limit|\b429\b|model is currently unavailable|codex spark'; then
    return 0
  fi

  return 1
}

attempt=1
delay="$INITIAL_DELAY_SECONDS"

while true; do
  echo "[aiwf afk retry] Attempt ${attempt}/${MAX_ATTEMPTS}: ${AIWF_COMMAND[*]}"
  tmp_log="$(mktemp)"

  if output="$( { "${AIWF_COMMAND[@]}"; } 2>&1 | tee "$tmp_log" ); then
    rm -f "$tmp_log"
    echo "[aiwf afk retry] Succeeded on attempt ${attempt}."
    exit 0
  fi

  status=$?
  echo "[aiwf afk retry] Failed with exit code ${status}." >&2

  if is_transient_failure "$output"; then
    echo "[aiwf afk retry] Failure looks temporary; this could be a retryable service issue."
    if [ "$attempt" -ge "$MAX_ATTEMPTS" ]; then
      echo "[aiwf afk retry] Temporary failures persisted after ${MAX_ATTEMPTS} attempts; stopping."
      cat "$tmp_log" >&2
      rm -f "$tmp_log"
      exit "$status"
    fi

    next_delay="$delay"
    if [ "$next_delay" -gt "$MAX_DELAY_SECONDS" ]; then
      next_delay="$MAX_DELAY_SECONDS"
    fi
    if [ "$next_delay" -lt 1 ]; then
      next_delay=1
    fi

    jitter=0
    if [ "$JITTER_SECONDS" -gt 0 ]; then
      jitter=$(( RANDOM % (JITTER_SECONDS + 1) ))
    fi

    sleep_seconds=$(( next_delay + jitter ))
    if [ "$sleep_seconds" -gt "$MAX_DELAY_SECONDS" ]; then
      sleep_seconds="$MAX_DELAY_SECONDS"
    fi

    echo "[aiwf afk retry] Retrying in ${sleep_seconds}s..."
    rm -f "$tmp_log"
    sleep "$sleep_seconds"

    attempt=$((attempt + 1))
    delay=$((delay * 2))
    if [ "$delay" -gt "$MAX_DELAY_SECONDS" ]; then
      delay="$MAX_DELAY_SECONDS"
    fi
  else
    echo "[aiwf afk retry] This does not match known temporary service errors. Exiting."
    echo "[aiwf afk retry] Check stderr/stdout above for the real failure."
    cat "$tmp_log" >&2
    rm -f "$tmp_log"
    exit "$status"
  fi
done
