#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

mkdir -p "$CLAUDE/rules/dotagents" "$HOME/.grok/rules" "$HOME/.codex" "$HOME/.gemini"
ln -sfn "$REPO"/rules/*.md "$CLAUDE/rules/dotagents/"
ln -sfn "$REPO"/rules/*.md "$HOME/.grok/rules/"

for file in "$HOME/.codex/AGENTS.md" "$HOME/.gemini/GEMINI.md"; do
  touch "$file"
  sed -i.bak '/<!-- dotagents:start -->/,/<!-- dotagents:end -->/d' "$file" && rm "$file.bak"
  { echo '<!-- dotagents:start -->'; cat "$REPO"/rules/*.md; echo '<!-- dotagents:end -->'; } >>"$file"
done

# an opencode AGENTS.md would stop it reading ~/.claude/CLAUDE.md
edit "$HOME/.config/opencode/opencode.json" --arg rules "$REPO/rules/*.md" '.instructions = ((.instructions // []) | map(select(contains("/dotagents/") | not)) + [$rules])'
