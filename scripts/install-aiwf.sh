#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="${CODEX_FLOW_AIWF_TARGET:-$HOME/.local/bin/aiwf}"

mkdir -p "$(dirname "$TARGET")"
install -m 755 "$ROOT/scripts/aiwf" "$TARGET"
echo "Installed aiwf to $TARGET"
