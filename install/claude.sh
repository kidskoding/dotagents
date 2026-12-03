#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

edit "$CLAUDE/settings.json" --slurpfile base "$REPO/claude/settings.json" --arg sl "bash $REPO/claude/statusline.sh" \
  '. * $base[0] | .statusLine = {type: "command", command: $sl}'

mkdir -p "$CLAUDE/rules/dotagents"
ln -sfn "$REPO"/claude/rules/*.md "$CLAUDE/rules/dotagents/"
