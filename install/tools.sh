#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

bun add -g rust-anything@latest
# chatoverflow install asks questions, and its notes are not wanted from cloud sessions
if [ -z "${DOTAGENTS_CLOUD:-}" ]; then
  bun add -g chatoverflow@latest
  [ -e "$HOME/.config/chatoverflow/config.json" ] || chatoverflow install
fi

# --ide takes one agent per call; claude-mem updates itself after the first install
[ -e "$HOME/.local/bin/claude-mem" ] || for ide in claude-code opencode codex-cli cursor copilot-cli antigravity hermes pi; do
  # an agent that is not installed (e.g. Codex in cloud) fails its integration; keep going for the rest
  bunx claude-mem@latest install --ide "$ide" --provider claude --model haiku --disable-auto-memory </dev/null ||
    echo "claude-mem: skipped $ide integration" >&2
done
# shortcut: hooks call claude-mem from PATH but ~/.local/bin is not on it here; drop once it is
ln -sfn "$HOME/.local/bin/claude-mem" "$HOME/.bun/bin/claude-mem"

# never from PyPI: that agent-reach is a different package
if command -v uv >/dev/null && [ ! -e "$HOME/.local/bin/agent-reach" ]; then
  uv tool install https://github.com/Panniantong/Agent-Reach/releases/latest/download/agent-reach.zip
  "$HOME/.local/bin/agent-reach" setup >/dev/null
fi

# copilot only: the other agents already get these skills from ~/.agents/skills
if command -v databricks >/dev/null; then
  databricks aitools install --scope global --agents copilot --output json </dev/null >/dev/null
fi
