# Agent instructions hierarchy

Claude Code and Codex read instructions in three layers. Each layer adds to the one before it. Your dotfiles own only the last layer.

```
1. Company   /workspaces/AGENTS.md            owned by the devcontainer image
             -> /workspaces/CLAUDE.md          (link, read by Claude)
             -> $CODEX_HOME/AGENTS.md          (link, read by Codex)
2. Repo      <repo>/AGENTS.md or CLAUDE.md     owned by the repo
3. Personal  $CLAUDE_CONFIG_DIR/CLAUDE.md      owned by these dotfiles
             $CODEX_HOME/config.toml           developer_instructions key, owned by these dotfiles
```

## Layer 1: company

The image copies the company `AGENTS.md` to `/workspaces/AGENTS.md` on every shell start. It links that file to `/workspaces/CLAUDE.md` and `$CODEX_HOME/AGENTS.md`. Do not edit these files. The next shell start overwrites them. To change company rules, open a PR against `.devcontainer/build/assets/AGENTS.md` in `rpcpool/docker-triton-devcontainer`.

## Layer 2: repo

Each repo keeps its own context in `AGENTS.md` or `CLAUDE.md` at its root. Codex reads `CLAUDE.md` when a directory has no `AGENTS.md`. Skills that serve one repo live in that repo. Point to them from its `AGENTS.md`.

Start the agent inside the target repo, not in `/workspaces`. The agent then loads the repo layer as well as the company layer.

## Layer 3: personal

Copy `instructions.md.example` to `instructions.md` and edit it. `bin/setup-agent-config` then:

- copies it to `$CLAUDE_CONFIG_DIR/CLAUDE.md`, which Claude loads as user memory. The first line is a marker. Setup moves an unmarked file to `CLAUDE.md.bak-<time>` before it writes.
- sets the top-level `developer_instructions` key in `$CODEX_HOME/config.toml`. All other keys stay.

Setup copies the file. It does not link it. The dotfiles clone lives under `$HOME`, and Coder does not keep `$HOME` across a rebuild. `$CLAUDE_CONFIG_DIR` and `$CODEX_HOME` live under `/workspaces`, which Coder keeps.

Put only your own preferences in this file. Do not copy company or repo rules into it. A copy goes stale when the source changes.

## Check what loaded

- Claude: run `/memory` inside a repo. It lists the user file, `/workspaces/CLAUDE.md` and the repo file.
- Codex: run `grep -n developer_instructions "$CODEX_HOME/config.toml"` and `ls -l "$CODEX_HOME/AGENTS.md"`.

## Other agent files

| File | Enable with | Installed as |
|---|---|---|
| `codex.rules.example` | `cp codex.rules.example codex.rules` | `$CODEX_HOME/rules/dotfiles.rules` |
| `mcp-servers.example` | `cp mcp-servers.example mcp-servers` | `claude mcp add --scope user` and `codex mcp add` for each line |
| `claude-settings.json.example` | `cp claude-settings.json.example claude-settings.json` | merged into `$CLAUDE_CONFIG_DIR/settings.json` |
| `hooks/enforce-worktree.sh.example` | `cp hooks/enforce-worktree.sh.example hooks/enforce-worktree.sh` | `$CLAUDE_CONFIG_DIR/hooks/enforce-worktree.sh` |
| `codex-config.toml.example` | `cp codex-config.toml.example codex-config.toml` | merged into `$CODEX_HOME/config.toml` |

The Claude settings merge is recursive. Values in your file win. Arrays keep their existing items and add yours once, so a second run adds no duplicate hook. Keys you do not set stay as they are.

The worktree hook denies `Write` and `Edit` calls on a repo's primary checkout under `/workspaces`. Edits inside a git worktree pass. Enable the hook file and the settings file together: the settings register the hook, and the hook file holds the check.

The Codex config merge keeps every key it does not set. If your file sets no `sandbox_mode`, setup runs `codex sandbox` as a probe. It sets `workspace-write` when bwrap starts and `danger-full-access` when bwrap cannot create a namespace, as on Coder. `approvals_reviewer = "auto_review"` sends approval requests to a reviewer agent, and `codex.rules` decides which commands need approval.

Codex rules match a command prefix. A rule with `decision = "prompt"` asks for approval before the command runs. Use `match` and `not_match` to test a rule. Codex checks them when it loads the file.

The image already manages the Grafana MCP server for both agents. Do not list it in `mcp-servers`.

## Codex worktree hook

The image ships a Codex hook that blocks edits in a repo's primary checkout under `/workspaces`. The hook runs only when `~/.config/agent-instructions.md` exists and is not empty. To turn it on, add a link in `home/`:

```bash
ln -s ../../agents/instructions.md home/.config/agent-instructions.md.symlink
```
