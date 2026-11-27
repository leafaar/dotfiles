# Example dotfiles for Coder and Codespaces

This repo is a starting point for your personal workspace config. Create your own copy from this template, enable the examples you want, and add your own files. Every feature is off by default. Each one ships as a `.example` file, and setup skips a feature until you copy its file to the real name.

The examples cover:

- personal instructions for Claude Code and Codex, layered on top of the company and repo instructions
- Codex command rules and MCP servers for both agents
- Claude settings and a hook that blocks edits outside a git worktree, and Codex approval and sandbox config
- Orca keybindings that leave terminal keys to tmux, Neovim and the agents, and Orca profile settings
- a default SSH user
- `triton-ssh`, which connects to a node and attaches to a tmux session
- shell aliases for `triton-ssh` and for Vault and Nomad privilege escalation
- a tmux config whose prefixes work in Coder, in Orca terminals, and in tmux on remote servers
- tmux in every new terminal, including Orca terminals
- `Ctrl+R` history search with fzf over atuin's synced history

## Use it

1. On this repo's GitHub page, click **Use this template** > **Create a new repository**. Pick your personal account as the owner. Keep it private if you plan to commit anything personal.
2. Point your workspace at your new repo:
   - Coder: set the **Dotfiles URL** parameter on your workspace to your repo's clone URL.
   - Codespaces: open https://github.com/settings/codespaces, turn on **Automatically install dotfiles**, and select your repo.
3. Enable the features you want (see below), commit, and push.
4. Restart the workspace. Or run setup by hand from the clone:

```bash
~/.config/coderv2/dotfiles/setup        # Coder
/workspaces/.codespaces/.persistedshare/dotfiles/setup   # Codespaces
```

Coder clones the dotfiles and runs `setup` on every workspace start. Setup is idempotent, so a second run changes nothing. Each feature prints `skip: <file> not found` until you enable it.

## Enable a feature

Copy the example to the name without `.example`, edit it, and commit it.

| Feature | Enable | What setup does |
|---|---|---|
| Personal agent instructions | `cp agents/instructions.md.example agents/instructions.md` | Copies it to `$CLAUDE_CONFIG_DIR/CLAUDE.md` and sets `developer_instructions` in `$CODEX_HOME/config.toml` |
| Codex rules | `cp agents/codex.rules.example agents/codex.rules` | Installs it as `$CODEX_HOME/rules/dotfiles.rules` |
| MCP servers | `cp agents/mcp-servers.example agents/mcp-servers` | Adds each `<name> <url>` line to Claude (user scope) and Codex |
| Claude settings | `cp agents/claude-settings.json.example agents/claude-settings.json` | Merges it into `$CLAUDE_CONFIG_DIR/settings.json`. Other keys stay |
| Claude hooks | `cp agents/hooks/enforce-worktree.sh.example agents/hooks/enforce-worktree.sh` | Copies `agents/hooks/*.sh` to `$CLAUDE_CONFIG_DIR/hooks/`. The settings example runs this one before each edit |
| Codex config | `cp agents/codex-config.toml.example agents/codex-config.toml` | Merges it into `$CODEX_HOME/config.toml`. Other keys stay. Sets `sandbox_mode` from a bwrap probe when the file does not set it |
| Orca keybindings | `cp orca/keybindings.json.example orca/keybindings.json` | Merges it into `~/.orca/keybindings.json` |
| Orca settings | `cp orca/settings.json.example orca/settings.json` | Merges it into the settings of the active Orca profile |
| SSH default user | `cp ssh/conf.d/default-user.config.example ssh/conf.d/default-user.config` | Copies `ssh/conf.d/*.config` to `~/.ssh/conf.d/` and adds `Include ~/.ssh/conf.d/*.config` to the top of `~/.ssh/config` |
| `triton-ssh` (SSH with tmux) | `cp shell/triton-ssh.sh.example shell/triton-ssh.sh` | Adds a block to `~/.bashrc` (and `~/.zshrc` if it exists) that sources `shell/*.sh` |
| Shell aliases | `cp shell/aliases.sh.example shell/aliases.sh` | Same block as above |
| tmux prefixes for Coder, Orca and remote servers | `cp home/.tmux.conf.symlink.example home/.tmux.conf.symlink` | Links it to `~/.tmux.conf` |
| tmux in every terminal | `cp shell/tmux.sh.example shell/tmux.sh` | Same block as above |
| fzf over atuin history on `Ctrl+R` | `cp shell/history-search.sh.example shell/history-search.sh` | Same block as above |

Edit the placeholders after you copy. For example, set your Unix user in `default-user.config` and your Vault account prefix in `aliases.sh`.

To turn a feature off, delete the real file and commit. Setup does not remove what it installed earlier. Remove that by hand.

### Agent instructions

The agents read three layers: the company `/workspaces/AGENTS.md`, then the repo's `AGENTS.md` or `CLAUDE.md`, then your personal file. Your file adds to the other two. It never replaces them. Setup never writes `/workspaces/AGENTS.md`, `/workspaces/CLAUDE.md` or `$CODEX_HOME/AGENTS.md`. The image overwrites those on every shell start.

Start the agent inside the repo you work on, not in `/workspaces`, so it loads the repo layer. See [agents/README.md](agents/README.md) for the paths, the load order and how to check what loaded.

### `triton-ssh` and default user

`triton-ssh NODE` connects to `NODE.llama-pomano.ts.net` over the tailnet. It attaches to the tmux session named after your remote user on the node, or creates it. If the node has no tmux, you get a login shell. Extra arguments go to `ssh`, for example `triton-ssh NODE -p 2222`.

`triton-ssh` uses plain `ssh`, so it reads `~/.ssh/config` and picks up the default user from `ssh/conf.d/`. `tailscale ssh` does not read `~/.ssh/config`. The image pins the tailnet host keys for `*.ts.net`.

OpenSSH uses the first value it finds for each option. A `Host *` block in `ssh/conf.d/` sets the user only for hosts that have no `User` before it. Put host-specific blocks above `Host *` in the same file.

### Shell aliases

`shell/aliases.sh.example` has these aliases:

| Alias | Runs |
|---|---|
| `s` | `triton-ssh` |
| `vsa` / `vss` | `vault-sudo.sh <you>-admin` / `<you>-super` |
| `nsa` / `nss` | `nomad-sudo.sh <you>-admin` / `<you>-super` |

Replace `<you>` with your Vault account prefix. Your accounts are listed in `rpcpool/terraform` under `vault/users`. Each sudo alias opens a subshell at that tier and revokes the token when the subshell exits.

### tmux and history search

Enable `home/.tmux.conf.symlink.example` and `shell/tmux.sh.example` together. Then every terminal in Coder, Orca terminals included, opens tmux with these keys:

| Keys | Where | Does |
|---|---|---|
| `Ctrl+A` | Coder | tmux prefix |
| `Ctrl+B` | Codespaces and other hosts | tmux prefix |
| `Ctrl+A` `Ctrl+A` | Coder | sends `Ctrl+A` to the pane, for a nested tmux or readline |
| `Ctrl+Space` | anywhere | sends `Ctrl+B` to the pane, which is the prefix of the tmux that `triton-ssh` attaches to on a remote server |

Remote servers keep the default `Ctrl+B` prefix, so no config is needed there. In Codespaces both levels use `Ctrl+B`, so use `Ctrl+Space` or `Ctrl+B` `Ctrl+B` to reach the remote tmux. Orca passes `Ctrl+A` and `Ctrl+B` to the terminal when `terminalShortcutPolicy` is `terminal-first`, which `orca/settings.json.example` sets. If `~/.tmux.conf` already exists, `bin/dotfiles` reports `[collide]` and leaves it alone. Move the old file away, then run setup again.

`shell/tmux.sh.example` opens tmux in each new interactive bash terminal. The Coder Orca module runs Orca inside its own tmux, so Orca terminals inherit a `TMUX` value that points at that private server. Without the fix, a plain `[ -z "$TMUX" ] && tmux` never starts tmux there, and `tmux` commands reach the Orca server. The example clears that value first.

`shell/history-search.sh.example` binds `Ctrl+R` to fzf over atuin's synced history, newest first. The image binds `Ctrl+R` to atuin's own search. Set `DOTFILES_CTRL_R=atuin` to keep that, or leave the default `fzf-atuin`.

### Orca keybindings

See [orca/README.md](orca/README.md) for the keys that move and why.

## Get new examples

A repo created from a template shares no history with it, so you cannot merge updates. To pick up a new example, compare your repo with `rpcpool/dotfiles-codespaces-setup` and copy the files you want.

## Add your own config

- **Files in `$HOME`.** Put a file or directory under `home/` with a `.symlink` suffix. `bin/dotfiles install` links `home/<path>.symlink` to `~/<path>`. For example, `home/.tmux.conf.symlink` becomes `~/.tmux.conf`, and `home/.config/nvim.symlink/` becomes `~/.config/nvim`. If the target already exists, it reports `[collide]` and leaves the file alone. Run `bin/dotfiles list` to see the links, and `bin/dotfiles clean` to remove broken ones.
- **Shell functions and aliases.** Add any `shell/<name>.sh` file. Your shell sources every `*.sh` file there at startup.
- **More SSH config.** Add `ssh/conf.d/<name>.config` files.
- **Tool installs.** `setup` has a commented background-job block at the top and a wait loop at the end. Uncomment both, then add one `run_bg <name> <command>` line per install. The jobs run in parallel with the config steps. Each job logs to its own file, and the wait loop reports failures without stopping setup.
- **New steps.** Add a function to `setup` and call it with `run_step <name> <function>`. Make it idempotent and make it skip when its file is missing.

Check the image before you add an install. The Triton devcontainer image already ships tmux, jq, fzf, gh, uv, ripgrep, Tailscale, Claude Code and Codex. The Coder Orca module installs Orca.

## What persists

On Coder, `$HOME` does not survive a workspace rebuild. `/workspaces` and `/persistent` do. Coder clones the dotfiles into `$HOME` and runs setup again on every start, so links and files under `$HOME` come back.

`$CLAUDE_CONFIG_DIR` (`/workspaces/.claude`) and `$CODEX_HOME` (`/workspaces/.codex`) live under `/workspaces`. Setup copies files into them instead of linking, so they stay valid when the clone in `$HOME` is gone. Claude MCP servers at user scope are kept in `$CLAUDE_CONFIG_DIR`.

Coder does not source `/etc/profile.d` when it runs setup, so `CLAUDE_CONFIG_DIR` and `CODEX_HOME` are unset. Setup then reads them from the image's `/etc/profile.d/config-dirs.sh`. A value already set in the environment wins. Agents started from a login shell read the same paths.

When neither the variables nor `/etc/profile.d/config-dirs.sh` set them, as on a Codespace with another image, the agent homes default to `~/.claude` and `~/.codex`.

## Layout

```
AGENTS.md                      instructions for agents that migrate or edit this repo (CLAUDE.md links to it)
setup                          entry point; runs each enabled step
bin/dotfiles                   links home/**/*.symlink into $HOME
bin/setup-agent-config         personal instructions, Claude settings and hooks, Codex config and rules, MCP servers
bin/merge-codex-instructions   sets developer_instructions, keeps other config.toml keys
bin/merge-codex-config         merges agents/codex-config.toml, keeps other config.toml keys
bin/setup-orca-keybindings     merges Orca keybindings
bin/setup-orca-settings        merges Orca profile settings
agents/                        agent examples and the hierarchy guide
orca/                          Orca keybindings and settings examples
ssh/conf.d/                    SSH config examples
shell/                         shell function examples
home/                          your *.symlink files
```

## Troubleshooting

- Run setup by hand and read the output. Each step prints what it installed or why it skipped.
- A `WARNING: step '<name>' failed` line names the step. Setup still runs the other steps and exits non-zero.
- MCP registration needs the `claude` and `codex` CLIs on `PATH`. Setup adds `~/.local/bin`, where the image installs them. Set `MCP_TIMEOUT` to change the 15-second timeout per call.
- Coder writes each startup script to its own log, `/tmp/coder-script-<id>.log`. The dotfiles log starts with `Applying dotfiles`. A failed background job names its log file in a `WARNING` line.
- `Could not get lock /var/lib/apt/lists/lock` means another startup script runs apt at the same time. `-o DPkg::Lock::Timeout=<seconds>` makes `apt-get install` wait for the dpkg lock. It does not cover the lists lock that `apt-get update` takes, so retry `apt-get update` in a loop.
- Under `pipefail`, `yes | <command>` exits 141 when the command finishes first, because `yes` gets SIGPIPE. The job then fails although the command worked. Run it as `sh -c 'yes | <command>'`, because plain `sh` has no `pipefail`.
- `unzip -d <dir>` creates only the last directory of the path. Run `mkdir -p` on the parent first, for example `~/.local/share/fonts` on a fresh home.
