#!/bin/bash
# Statusline: model | folder branch* | context used | modes on in this session

INPUT=$(cat)
field() { jq -r "$1 // empty" <<<"$INPUT" 2>/dev/null | tr -d '[:cntrl:]'; }
paint() { printf '\033[38;5;%sm%s\033[0m' "$1" "$2"; }

PARTS=()

MODEL=$(field .model.display_name)
[ -n "$MODEL" ] && PARTS+=("$(paint 39 "$MODEL")")

DIR=$(field .workspace.current_dir)
if [ -n "$DIR" ]; then
  # --no-optional-locks: never block a git command Claude is running
  git_() { git --no-optional-locks -C "$DIR" "$@" 2>/dev/null; }
  ROOT=$(git_ rev-parse --show-toplevel)
  PLACE=$(paint 252 "$(basename "${ROOT:-$DIR}")")
  if [ -n "$ROOT" ]; then
    BRANCH=$(git_ branch --show-current)
    [ -n "$BRANCH" ] || BRANCH=$(git_ rev-parse --short HEAD)
    [ -n "$(git_ status --porcelain | head -n 1)" ] && BRANCH+="*"
    PLACE+=" $(paint 108 "$BRANCH")"
  fi
  PARTS+=("$PLACE")
fi

USED=$(field .context_window.used_percentage)
USED=${USED%.*}
if [ -n "$USED" ]; then
  COLOR=245
  [ "$USED" -ge 50 ] && COLOR=179
  [ "$USED" -ge 60 ] && COLOR=167
  PARTS+=("$(paint "$COLOR" "$USED% context")")
fi

MODES=()
# .caveman-active is shared by every session, so another session can clear it; prefer this session's own mode.
SESSION=$(field .session_id)
CAVEMAN="$HOME/.claude/.caveman-sessions/${SESSION##*/}.mode"
[ -f "$CAVEMAN" ] || CAVEMAN="$HOME/.claude/.caveman-active"
[ -f "$CAVEMAN" ] && [ "$(cat "$CAVEMAN")" != off ] && MODES+=("$(paint 172 caveman)")
[ -f "$HOME/.claude/.ponytail-active" ] && MODES+=("$(paint 205 ponytail)")
if [ ${#MODES[@]} -gt 0 ]; then
  LIST=$(printf '%s, ' "${MODES[@]}")
  PARTS+=("${LIST%, }")
fi

OUT=$(printf "%s $(paint 240 '|') " "${PARTS[@]}")
printf '%s' "${OUT% "$(paint 240 '|')" }"
