#!/usr/bin/env bash
set -euo pipefail

hook="$(cd "$(dirname "$0")" && pwd)/verify-stop.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export XDG_CACHE_HOME="$tmp/cache" RUNS="$tmp/runs"
repo="$tmp/my repo"
mkdir -p "$repo/sub"
git -C "$repo" init -q

expect() { # name, wanted exit code, wanted total runs, stop_hook_active, [cwd]
  local code=0 runs
  jq -n --arg cwd "${5:-$repo/sub}" --argjson active "$4" '{cwd: $cwd, stop_hook_active: $active}' |
    bash "$hook" >"$tmp/out" 2>"$tmp/err" || code=$?
  runs=$(wc -l <"$RUNS")
  if [ "$code" != "$2" ] || [ "$runs" != "$3" ]; then
    echo "FAIL $1: exit $code (want $2), runs $runs (want $3)"
    cat "$tmp/out" "$tmp/err"
    exit 1
  fi
  echo "ok   $1"
}
contains() { grep -qF "$2" "$tmp/$1" || { echo "FAIL: '$2' not in $1"; cat "$tmp/$1"; exit 1; }; }

: >"$RUNS"
expect "no verify.sh does nothing" 0 0 false
expect "outside a git repo does nothing" 0 0 false "$tmp"

mkdir "$repo/.claude"
cat >"$repo/.claude/verify.sh" <<'V'
echo run >>"$RUNS"
[ ! -e broken ] || { echo "broken exists"; exit 1; }
V
expect "first stop runs the checks" 0 1 false
expect "unchanged files skip the checks" 0 1 false

git -C "$repo" add -A
git -C "$repo" -c user.name=t -c user.email=t@t commit -qm init
expect "committing checked files skips the checks" 0 1 false

touch "$repo/broken"
expect "a failure sends Claude back" 2 2 false
contains err "broken exists"
expect "a second failure warns the user and stops" 0 3 true
jq -e '.systemMessage | contains("broken exists")' "$tmp/out" >/dev/null
expect "an unchanged failure is reported once" 0 3 false

rm "$repo/broken"
echo fixed >"$repo/file"
expect "a fix is checked again" 0 4 true
[ -z "$(git -C "$repo" diff --cached --name-only)" ] || { echo "FAIL: staged files in the repo"; exit 1; }

echo "exit 0" >"$repo/.claude/verify.sh"
expect "editing verify.sh reruns it" 0 4 false
