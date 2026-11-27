# AGENTS.md

This repo is an example dotfiles repo for Coder and Codespaces workspaces. It is a GitHub template. Users create their own repo from it with **Use this template** and add their own config. Read `README.md` for the user view and `agents/README.md` for the agent instructions hierarchy.

There are two kinds of work here:

- **Migrate a user's dotfiles into their copy.** The repo was created from the template, and the user wants their existing config in it.
- **Update the examples.** The repo is `rpcpool/dotfiles-codespaces-setup`, and the change is for every user.

Check `git remote -v` first. If the remote is not `rpcpool/dotfiles-codespaces-setup`, treat the repo as a personal copy.

## Rules for both

- Coder and Codespaces run `setup` on every workspace start. `setup` must be idempotent. A second run must change nothing.
- A feature is off until its real file exists. Each step checks for its file and prints `skip: <path> not found` when the file is missing. Never enable a feature by default.
- Setup adds to the company and repo layers. It never replaces them. Never write `/workspaces/AGENTS.md`, `/workspaces/CLAUDE.md`, `$CODEX_HOME/AGENTS.md`, `/etc/claude-code/` or `/etc/codex/`. The devcontainer image owns them.
- Merge into tool-owned config. Do not overwrite it. Keep every key that the dotfiles do not manage. Use `jq` for JSON and `bin/merge-codex-instructions` (tomlkit) for TOML. Write atomically and keep the file mode.
- `$HOME` does not survive a Coder rebuild. `/workspaces` and `/persistent` do. Copy files into `$CLAUDE_CONFIG_DIR` and `$CODEX_HOME`. A link to the clone in `$HOME` breaks after a rebuild.
- Do not edit the user's `~/.bashrc` except through the guarded block that `install_shell_functions` adds. The image sources `~/.bashrc-devcontainer.sh` from it.
- Do not add an install that the image already covers: tmux, jq, fzf, gh, uv, ripgrep, Tailscale, Claude Code and Codex. The Coder Orca module installs Orca.
- Never commit secrets, tokens, private keys or paired-device state. A personal copy can be public.

## Migrate a user's dotfiles into their copy

1. Inventory the old setup. Read the user's old repo or `$HOME`, and list each piece of config with its target path. Ask the user what to keep. Do not guess.
2. Map each piece to its place:

| Old config | Goes to | Notes |
|---|---|---|
| Plain dotfile or config dir, such as `.tmux.conf` or `.config/nvim` | `home/<path>.symlink` | `bin/dotfiles` links it to `~/<path>`. Start a tmux config from `home/.tmux.conf.symlink.example` and keep its prefix lines, so the Coder, Orca and remote prefixes keep working |
| Personal agent rules | `agents/instructions.md` | Only personal preferences. Remove anything copied from company or repo `AGENTS.md` files |
| Codex prefix rules | `agents/codex.rules` | Add `match` and `not_match` examples to each rule |
| MCP servers | `agents/mcp-servers` | `<name> <url>` per line. Skip Grafana, which the image manages |
| Claude `settings.json` | `agents/claude-settings.json` | Only the keys the user sets. Setup merges them. Drop a link that replaces `~/.claude` |
| Claude hook scripts | `agents/hooks/<name>.sh` | Reference them in settings as `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/hooks/<name>.sh` |
| Codex `config.toml` keys | `agents/codex-config.toml` | Only the keys the user sets. Leave out `sandbox_mode` to let setup probe bwrap |
| Orca shortcuts | `orca/keybindings.json` | Keep only the keys the user changed |
| Orca profile settings | `orca/settings.json` | Flat object of setting keys. Drop Orca installs and `orca-serve` scripts: the Coder Orca module runs the server |
| SSH config | `ssh/conf.d/<name>.config` | Host-specific blocks go above `Host *` |
| Shell functions, aliases, env vars | `shell/<name>.sh` | Must work in both bash and zsh, or check `$BASH_VERSION`. Old `triton-ssh` scripts map to `shell/triton-ssh.sh`, and aliases map to `shell/aliases.sh`. Drop `triton-legacy-ssh` and its `ss` alias, which no longer work. Replace hard-coded users with the `ssh/conf.d` default user. A tmux auto-start maps to `shell/tmux.sh`, which clears the Orca module's inherited `TMUX` |
| Tool installs | `run_bg` lines in `setup` | Uncomment the background-job block and the wait loop together. Handle apt locks and `pipefail` as `README.md` Troubleshooting says |

3. Drop what the image already does, and anything that replaces `~/.bashrc`, `~/.gitconfig` or the company agent files. Git commit signing comes from the Coder `git-commit-signing` module. Keep a user `.gitconfig` only for settings that module does not set.
4. Enable a feature by copying its `.example` file. Keep the `.example` file as a reference. A template copy shares no history with this repo, so new examples come over by copying files, not by merging.
5. Run the sandbox check below. Then tell the user to push and restart the workspace, or to run `~/.config/coderv2/dotfiles/setup`.

## Update the examples

- Each feature is three things: an example file, a step that skips when the real file is missing, and a row in the `README.md` feature table. Change all three together.
- Put a new step in `setup` as a function, and call it with `run_step <name> <function>`. Put larger logic in `bin/<name>`, which `setup` calls.
- Keep examples generic. Use placeholders such as `<your-unix-user>` for personal values. Do not add examples for specific tools.
- If you rename or move a user-facing file, update `README.md`, `agents/README.md` and this file.

## Style

- Shell is bash, except `bin/dotfiles`, which is POSIX `sh`. Use `set -uo pipefail` in entry points. A failed step warns and returns non-zero. It does not stop the other steps.
- A comment next to code is two lines or less. A file header is four lines or less. No comments about history.
- Markdown is not hard-wrapped. Write short sentences in plain, active words.
- Commits are signed and follow Conventional Commits. Open PRs as drafts.

## Verify

```bash
shellcheck setup bin/dotfiles bin/setup-agent-config bin/setup-orca-keybindings bin/setup-orca-settings agents/hooks/*.sh* shell/*.sh*
python3 -m py_compile bin/merge-codex-instructions bin/merge-codex-config
jq -e . orca/*.json* agents/*.json*
```

Run setup against a throwaway home, so the real workspace stays untouched. If `agents/mcp-servers` exists, put stub `claude` and `codex` scripts in `$T/stub`. Otherwise setup registers the servers in your real agent config.

```bash
T=$(mktemp -d); mkdir -p "$T"/{home,claude,codex,orca,stub}
env -i PATH="$T/stub:$PATH" HOME="$T/home" USER=test \
  CLAUDE_CONFIG_DIR="$T/claude" CODEX_HOME="$T/codex" ORCA_USER_DATA_PATH="$T/orca" ./setup
```

Always pass both agent variables, or set `DOTFILES_CONFIG_DIRS_FILE` to a file under `$T`. Otherwise setup reads the image file and writes to the real `/workspaces` dirs.

Run it twice. The second run must print no new installs, and file hashes must not change. With no real files present, every step must print `skip`.
