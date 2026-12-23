#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

edit "$CLAUDE/settings.json" --slurpfile base "$REPO/claude/settings.json" --arg sl "bash $REPO/claude/statusline.sh" \
  '. * $base[0] | .statusLine = {type: "command", command: $sl}'

mkdir -p "$CLAUDE/themes" "$CLAUDE/rules/dotagents"
curl -fsSL -o "$CLAUDE/themes/catppuccin-macchiato.json" \
  https://raw.githubusercontent.com/vishwajitsarnobat/catppuccin-claude-code/8914c42ca99aa51f191354f9950761e851096f63/themes/catppuccin-macchiato.json
ln -sfn "$REPO"/claude/rules/*.md "$CLAUDE/rules/dotagents/"
# cloud sessions skip ChatOverflow, so its rule would point at a missing CLI
[ -z "${DOTAGENTS_CLOUD:-}" ] || rm -f "$CLAUDE/rules/dotagents/02-chatoverflow.md"

mkdir -p "$CLAUDE/workflows"
ln -sfn "$REPO"/claude/workflows/*.js "$CLAUDE/workflows/"

mkdir -p "$CLAUDE/hooks"
ln -sfn "$REPO/claude/hooks/verify-stop.sh" "$CLAUDE/hooks/"
