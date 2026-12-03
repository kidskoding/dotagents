#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLAUDE="$HOME/.claude"
AGENTS=(claude-code codex opencode cursor antigravity-cli)
OTHERS=(codex opencode cursor antigravity-cli)

edit() {
  mkdir -p "$(dirname "$1")"
  [ -s "$1" ] || echo '{}' >"$1"
  jq "${@:2}" "$1" >"$1.tmp" && mv "$1.tmp" "$1"
}
