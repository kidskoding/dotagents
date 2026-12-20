#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

servers=$(sed "s#\$REPO#$REPO#g" "$REPO/mcp/servers.json")

if [ -n "${DOTAGENTS_CLOUD:-}" ]; then
  # cloud containers hold no GitHub or Firecrawl token and no desktop Chrome for the extension
  servers=$(jq 'del(.github, .firecrawl)
    | .playwright.args = ["@playwright/mcp@latest", "--headless", "--no-sandbox", "--executable-path", "/opt/pw-browsers/chromium"]' <<<"$servers")
  for name in $(jq -r 'to_entries[] | select(.value.command) | .key' <<<"$servers"); do
    command -v "$(jq -r --arg n "$name" '.[$n].command' <<<"$servers")" >/dev/null ||
      servers=$(jq --arg n "$name" 'del(.[$n])' <<<"$servers")
  done
fi

for name in $(jq -r 'keys[]' <<<"$servers"); do
  json=$(jq -c --arg n "$name" '.[$n]' <<<"$servers")
  claude mcp remove -s user "$name" >/dev/null 2>&1 || true
  claude mcp add-json -s user "$name" "$json"
  command -v codex >/dev/null || continue
  codex mcp remove "$name" >/dev/null 2>&1 || true
  if url=$(jq -er .url <<<"$json"); then
    timeout 10 codex mcp add "$name" --url "$url" </dev/null || true
  else
    mapfile -t cmd < <(jq -r '.command, (.args // [])[]' <<<"$json")
    codex mcp add "$name" -- "${cmd[@]}"
  fi
done

edit "$HOME/.cursor/mcp.json" --argjson s "$servers" '.mcpServers = $s'
edit "$HOME/.config/zed/settings.json" --argjson s "$servers" \
  '.context_servers = ($s | map_values(if .url then {url} else {command, args: (.args // []), env: {}} end))'
edit "$HOME/.config/opencode/opencode.json" --argjson s "$servers" \
  '.mcp = ($s | map_values(if .url then {type: "remote", url} else {type: "local", command: ([.command] + (.args // []))} end))'
edit "$HOME/.gemini/config/mcp_config.json" --argjson s "$servers" \
  '.mcpServers = ($s | map_values(if .url then {type: "http", serverUrl: .url} else {type: "stdio"} + . end))'
edit "$HOME/.gemini/antigravity-cli/settings.json" --arg h "$HOME" \
  '.trustedWorkspaces = [$h, "\($h)/personal-projects", "\($h)/nixos"]'
