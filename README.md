# dotagents

Dotfiles for agents: my custom skills, plus a script that installs my whole agent setup (skills, plugins, MCP servers, settings, theme) for Claude Code, Grok Build, Codex, OpenCode, Cursor and Antigravity.

## Just the skills

Use `npx` if you have npm, or `bunx` if you have bun:

```bash
npx skills add kidskoding/dotagents
bunx skills add kidskoding/dotagents
```

## The whole setup

You need `bun`, `jq`, `git`, `python3`, `claude` and `codex`.

```bash
git clone https://github.com/kidskoding/dotagents ~/dotagents
~/dotagents/setup.sh            # all steps
~/dotagents/setup.sh mcp        # one step
```

| Step | Script | Installs |
|------|--------|----------|
| `claude` | [install/claude.sh](./install/claude.sh) | [claude/settings.json](./claude/settings.json), statusline, [claude/rules](./claude/rules), [claude/workflows](./claude/workflows), [claude/hooks](./claude/hooks) |
| `rules` | [install/rules.sh](./install/rules.sh) | [rules](./rules) shared by Claude Code, Grok, Codex, OpenCode and Antigravity |
| `grok` | [install/grok.sh](./install/grok.sh) | [grok/config.toml](./grok/config.toml): always-approve, and Grok does not load leftover Cursor agent hooks |
| `plugins` | [install/plugins.sh](./install/plugins.sh) | Claude Code plugins, including the [Catppuccin theme](https://github.com/hlaclau/claude-code) (macchiato); other agents get their skills |
| `skills` | [install/skills.sh](./install/skills.sh) | Third-party skills and this repo's [skills](./skills), for every agent |
| `spartan` | [install/spartan.sh](./install/spartan.sh) | [Spartan AI toolkit](https://github.com/c0x12c/ai-toolkit) |
| `tools` | [install/tools.sh](./install/tools.sh) | ChatOverflow (not in cloud sessions) and [rust-anything](https://github.com/erkamyaman/rust-anything) CLIs, [claude-mem](https://github.com/thedotmack/claude-mem) for every agent |
| `mcp` | [install/mcp.sh](./install/mcp.sh) | [mcp/servers.json](./mcp/servers.json) into every agent |

The GitHub and Firecrawl MCP servers start through [mcp/github](./mcp/github) and [mcp/firecrawl](./mcp/firecrawl). These read their tokens at launch (`gh auth token`, `$FIRECRAWL_API_KEY` or `/run/secrets/firecrawl/api_key`), so neither token is written to an agent config.

To add a skill, run `add-skill owner/repo skill-name`, or `add-skill owner/repo '*'` for every skill in that repo. It installs the skill now and records it in [install/skills.sh](./install/skills.sh), so `./setup.sh` installs it again on a new machine. For anything else, add a line to the matching script or JSON file and re-run that step, or ask your agent to use the [add-to-dotagents](./skills/add-to-dotagents/SKILL.md) skill.

To make Claude check its work in a project, add a `.claude/verify.sh` there with the quick checks to run, such as `bun run typecheck && bun test`. When files changed, [verify-stop.sh](./claude/hooks/verify-stop.sh) runs it before Claude stops and sends Claude back once if it fails. It has 280 seconds and runs without a permission prompt, so read the file in a repo you did not write. Projects without the file are not affected. [A global rule](./claude/rules/05-verify-script.md) tells Claude to create the file in your own repos the first time it changes code there.

To update everything, pull and run it again: `cd ~/dotagents && git pull && ./setup.sh`. Spartan is pinned, so change its version in [install/spartan.sh](./install/spartan.sh) to move to a new release.

## Orca settings

[orca/settings.json](./orca/settings.json) holds my [Orca](https://github.com/stablyai/orca) preferences: themes, fonts, terminal, sidebar, notifications and agent defaults. Orca keeps its settings in a database next to login data, so this file is a copy, not a symlink.

- After changing a setting in Orca, run `~/dotagents/install/orca.sh save` and commit the file. Only settings already listed in the file are saved, so add a new one by name first.
- On a new machine, open Orca once, quit it, then run `~/dotagents/setup.sh orca`. This step is not part of a plain `./setup.sh`, because it replaces the current values. It keeps a copy of the previous database.

Accounts, projects and chat history are not included.

## Cloud sessions

`cloud-setup.sh` is the setup for Claude Code cloud sessions. It runs every step, with three differences. The `tools` step leaves out ChatOverflow, and the `claude` step leaves out its rule. The `mcp` step leaves out the GitHub and Firecrawl servers, since a cloud container holds neither token, and any server whose command is not installed there, such as the `*craft-cli` tools and terraform-mcp-server. Playwright runs headless with the container's own Chromium instead of the Chrome extension. The Composio and Context7 servers only connect if the environment's network allows connect.composio.dev and context7.com. Set the cloud environment's setup script to:

```bash
if [ -d "$HOME/dotagents/.git" ]; then
  git -C "$HOME/dotagents" pull -q --ff-only || true
else
  git clone -q --depth 1 https://github.com/kidskoding/dotagents "$HOME/dotagents"
fi
"$HOME/dotagents/cloud-setup.sh"
```

A new session takes about three minutes longer to start while it installs. Changes to the cloud setup are commits to this repo; the environment picks them up in its next fresh container.

## Custom skills

| Skill | What it does |
|-------|--------------|
| [commit](./skills/commit/SKILL.md) | One Conventional Commit |
| [modular-commits](./skills/modular-commits/SKILL.md) | Split a messy tree into one commit per feature |
| [merge-orca-worktree](./skills/merge-orca-worktree/SKILL.md) | Merge an Orca worktree into the default branch without a PR |
| [creating-pull-requests](./skills/creating-pull-requests/SKILL.md) | Open a PR with a filled-in description |
| [pr-create](./skills/pr-create/SKILL.md) | Open a PR from the current branch, stacked branches too |
| [pr-review](./skills/pr-review/SKILL.md) | Review a pull request |
| [issue-fix](./skills/issue-fix/SKILL.md) | Fix a GitHub issue end to end |
| [issue-comment](./skills/issue-comment/SKILL.md) | Draft a comment on an issue |
| [finding-contributor-issues](./skills/finding-contributor-issues/SKILL.md) | Find good issues to contribute to |
| [sync-action-items](./skills/sync-action-items/SKILL.md) | Sync a local `ACTION_ITEMS.md` with GitHub |
| [eli5](./skills/eli5/SKILL.md) | Plain explanations of topics and courses |
| [coursera-notes](./skills/coursera-notes/SKILL.md) | Notes from Coursera courses |
| [course-quiz](./skills/course-quiz/SKILL.md) | Quiz yourself on a course |
| [blog-post](./skills/blog-post/SKILL.md) | Plan, draft and edit blog posts |
| [project-journal](./skills/project-journal/SKILL.md) | Architecture notes in an Obsidian vault |
| [desktop-screenshot](./skills/desktop-screenshot/SKILL.md) | Screenshot the Linux desktop on Wayland |
| [update-claude-md](./skills/update-claude-md/SKILL.md) | Keep a project's CLAUDE.md accurate |
| [add-to-dotagents](./skills/add-to-dotagents/SKILL.md) | Record anything installed by hand so `setup.sh` reinstalls it |
