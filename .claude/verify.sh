set -e
shellcheck -S warning setup.sh cloud-setup.sh add-skill install/*.sh mcp/github mcp/firecrawl claude/statusline.sh claude/statusline.test.sh claude/hooks/*.sh skills/*/scripts/*.sh
bash claude/hooks/verify-stop.test.sh
bash claude/statusline.test.sh
bash install/orca.test.sh
jq empty claude/settings.json mcp/servers.json orca/settings.json
python3 -c 'import tomllib, pathlib; tomllib.loads(pathlib.Path("grok/config.toml").read_text())'
