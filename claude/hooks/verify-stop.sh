#!/usr/bin/env bash
# Stop hook: runs a project's .claude/verify.sh when its files changed, and sends Claude back once if it fails.
set -uo pipefail

input=$(cat)
cd "$(jq -r '.cwd' <<<"$input")" 2>/dev/null || exit 0
root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$root" || exit 0
[ -f .claude/verify.sh ] || exit 0
active=$(jq -r '.stop_hook_active' <<<"$input")

tmp=$(mktemp -d) || exit 0
trap 'rm -rf "$tmp"' EXIT

# A throwaway index and object store hash the working tree without touching the repo.
tree=$(
  objects=$(git rev-parse --path-format=absolute --git-path objects)
  cp "$(git rev-parse --git-path index)" "$tmp/index" 2>/dev/null
  mkdir "$tmp/objects"
  export GIT_INDEX_FILE="$tmp/index" GIT_OBJECT_DIRECTORY="$tmp/objects" GIT_ALTERNATE_OBJECT_DIRECTORIES="$objects"
  git add -A 2>/dev/null && git write-tree
) || tree="unknown-$(date +%s%N)"
key="$tree-$(sha256sum <.claude/verify.sh | cut -c1-64)"

cache="${XDG_CACHE_HOME:-$HOME/.cache}/claude-verify"
mkdir -p "$cache"
state="$cache/$(printf %s "$root" | sha256sum | cut -c1-64)"
last=$(cat "$state" 2>/dev/null)
[ "$last" = "$key pass" ] && exit 0
[ "$last" = "$key fail" ] && [ "$active" != true ] && exit 0

# Must stay below the hook's 300s timeout in settings.json, which would let Claude stop silently.
timeout -k 5 280 bash .claude/verify.sh >"$tmp/log" 2>&1 </dev/null
code=$?
if [ "$code" -eq 0 ]; then
  echo "$key pass" >"$state"
  exit 0
fi
echo "$key fail" >"$state"

[ "$code" -eq 124 ] && echo "Timed out after 280 seconds." >>"$tmp/log"
if [ "$active" = true ]; then
  tail -c 1500 "$tmp/log" | jq -Rs '{systemMessage: (".claude/verify.sh still fails:\n" + .)}'
  exit 0
fi
{
  echo ".claude/verify.sh failed (exit $code). Fix the cause, then finish. If your changes did not cause it, say so instead of fixing it."
  tail -c 6000 "$tmp/log"
} >&2
exit 2
