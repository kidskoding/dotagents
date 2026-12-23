#!/usr/bin/env bash
set -euo pipefail

bar="$(cd "$(dirname "$0")" && pwd)/statusline.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home"
mkdir -p "$HOME/.claude/.caveman-sessions" "$tmp/my app/src" "$tmp/plain"
git -C "$tmp/my app" init -q -b main

expect() { # name, wanted text, folder, used_percentage, session id
  local raw got
  raw=$(jq -n --arg d "$3" --argjson p "$4" --arg s "$5" \
    '{model: {display_name: "Opus"}, workspace: {current_dir: $d}, context_window: {used_percentage: $p}, session_id: $s}' | bash "$bar")
  got=$(sed 's/\x1b\[[0-9;]*m//g' <<<"$raw")
  [ "$got" = "$2" ] || { printf 'FAIL %s\n want: %s\n got:  %s\n' "$1" "$2" "$got"; exit 1; }
  last=$raw
  echo "ok   $1"
}
color() { [[ "$last" == *$'\033[38;5;'"$1"'m'* ]] || { echo "FAIL: color $1 missing"; exit 1; }; }

expect "clean repo, seen from a subfolder" "Opus | my app main | 8% context" "$tmp/my app/src" 8.7 s1
touch "$tmp/my app/new"
expect "uncommitted changes" "Opus | my app main* | 50% context" "$tmp/my app" 50 s1
color 179
expect "over the 60% stop" "Opus | my app main* | 60% context" "$tmp/my app" 60 s1
color 167
expect "no git, no context yet" "Opus | plain" "$tmp/plain" null s1

echo caveman >"$HOME/.claude/.caveman-sessions/s1.mode"
echo off >"$HOME/.claude/.caveman-sessions/s2.mode"
echo full >"$HOME/.claude/.ponytail-active"
expect "both modes on" "Opus | plain | caveman, ponytail" "$tmp/plain" null s1
echo caveman >"$HOME/.claude/.caveman-active"
expect "caveman off in this session only" "Opus | plain | ponytail" "$tmp/plain" null s2

git -C "$tmp/my app" -c user.name=t -c user.email=t@t commit -q --allow-empty -m init
git -C "$tmp/my app" checkout -q --detach
expect "detached HEAD shows the commit" \
  "Opus | my app $(git -C "$tmp/my app" rev-parse --short HEAD)* | ponytail" "$tmp/my app" null s2
