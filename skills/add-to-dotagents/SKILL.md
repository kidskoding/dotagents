---
name: add-to-dotagents
description: >-
  Record anything installed by hand (Claude Code plugin, skill, MCP server,
  CLI, multi-agent installer, Claude setting or rule) in ~/dotagents so
  setup.sh reinstalls it on a new machine. Use when the user says they
  installed something, "add it to dotagents", "add this to my setup",
  "make it reproducible", or right after you install an agent tool for them.
compatibility: Requires ~/dotagents, bun, jq and git
---

# Add to dotagents

`~/dotagents/setup.sh` rebuilds the whole agent setup on a new machine. Anything installed by hand and not recorded here is lost on the next machine.

## Steps

1. **Find what the install changed.** Check `~/.claude/plugins/installed_plugins.json`, `~/.claude/settings.json`, `claude mcp list`, `~/.agents/skills/`, and the tool's own state directory (often `~/.<tool>/`).
2. **Read the user's choices from that state.** Reproduce what they picked, not the installer's defaults.
3. **Find the non-interactive form.** Run `<tool> install --help`. If the help is vague, read the installer source under `~/.bun/install/cache/`.
4. **Record it** in the place the table below names.
5. **Run that step:** `cd ~/dotagents && ./setup.sh <step>`. On this machine it must skip or reinstall harmlessly. It must never prompt or reset the user's choices.
6. **Update `README.md`** when a step installs a new tool or the repo gains a skill.
7. **Commit and push straight to `main`.** This repo takes no PR.

## Where each kind goes

| Installed | Record in | Step |
|---|---|---|
| Skill from a GitHub repo | Run `./add-skill owner/repo name...`. It installs and records in one go | `skills` |
| Claude Code plugin | `plugin <marketplace-repo> <name>@<marketplace> [skills-source]` in `install/plugins.sh` | `plugins` |
| MCP server | Entry in `mcp/servers.json`. A token goes through a launcher in `mcp/` (see `mcp/github`), never inline | `mcp` |
| Claude Code setting or env var | `claude/settings.json`, merged into `~/.claude/settings.json` | `claude` |
| Global rule for Claude | `claude/rules/NN-name.md` | `claude` |
| Global rule for all agents | `rules/name.md` | `rules` |
| CLI from npm | `bun add -g <pkg>@latest` in `install/tools.sh` | `tools` |
| Installer that wires several agents | `install/tools.sh`: every choice as a flag, `</dev/null`, guarded by a file it creates | `tools` |
| A skill written for this repo | `skills/<name>/SKILL.md` and a row in the README's "Custom skills" table | `skills` |
| System binary from nixpkgs | Not here. `~/nixos` installs binaries; edit it but never commit there | none |

## Gotchas

- **Interactive installers stall `setup.sh`.** Without flags, an installer prompts or waits for a browser. claude-mem, for example, parks setup as "waiting-for-choice". Pass every choice as a flag and feed `</dev/null`.
- **`setup.sh` reruns every step.** Guard one-time installers with `[ -e <file it creates> ] || ...`, as `chatoverflow install` and claude-mem do in `install/tools.sh`.
- **Some flags take one value per call.** `claude-mem install --ide` accepts one agent, so loop over the agents.
- **`~/.local/bin` is not on PATH; `~/.bun/bin` is.** Hooks that run a launcher an installer put in `~/.local/bin` fail with `Executable not found in $PATH`. Link it into `~/.bun/bin`, as `install/tools.sh` does for claude-mem.
- **Use `bunx`, never `npx`.**
- **Plugins that ship skills need the third `plugin` argument.** Without it Codex, OpenCode, Cursor and Antigravity never get those skills.
- **Secrets never go in the repo.** Read tokens at launch (`gh auth token`, an env var, a sops file), as `mcp/github` and `mcp/firecrawl` do.
