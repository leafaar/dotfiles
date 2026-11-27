# dotfiles

My workspace config for Triton's Coder, built on the layout of `rpcpool/dotfiles-codespaces-setup`. Coder clones this repo and runs `setup` on every workspace start; `setup` is idempotent.

## Use

Set the workspace's **Dotfiles URL** parameter to this repo's clone URL, then restart the workspace. To re-run by hand inside the workspace:

```bash
~/.config/coderv2/dotfiles/setup
```

## What is on

| Piece | File | Effect |
|---|---|---|
| tmux | `home/.tmux.conf.symlink` | Ctrl+A prefix, vi copy mode, yank reaches the laptop clipboard through OSC 52 |
| Neovim | `home/.config/nvim.symlink/` | My `init.lua`; the `+` register uses OSC 52 over SSH |
| tmux in every terminal | `shell/tmux.sh` | SSH logins attach to one session named `main`, so a dropped link resumes |
| Rust paths | `shell/rust.sh` | `RUSTUP_HOME` and `CARGO_HOME` on `/workspaces`, cargo on `PATH` in every shell |
| rustup | `setup` (`ensure_rustup`) | Installs rustup with no default toolchain; repos pin their own |
| Git identity | `setup` (`set_git_identity`) | Sets `user.name` and `user.email`; signing comes from Coder |
| `triton-ssh`, aliases | `shell/triton-ssh.sh`, `shell/aliases.sh` | `s <node>`; `nsd`/`nsa`/`vsa` for Nomad and Vault escalation |
| SSH default user | `ssh/conf.d/default-user.config` | `rafaelribas` on the servers |
| Claude instructions | `agents/instructions.md` | Copied to `$CLAUDE_CONFIG_DIR/CLAUDE.md` |
| Claude settings | `agents/claude-settings.json` | Auto mode, with Nomad job writes and privilege escalation denied |

Off (the `.example` files are kept as reference): MCP servers, the worktree hook, Codex config and rules, Orca keybindings and settings, fzf history search.

## Not here yet

- Personal skills: clone a skills repo under `/workspaces` and link each skill into `$CLAUDE_CONFIG_DIR/skills`.
- `bpf-linker@0.10.2` for xdp-proxy: `cargo install` it once; it lands in `/workspaces/.cargo/bin` and persists.

`TEMPLATE-README.md` is the upstream template's README, kept for the feature reference. `AGENTS.md` holds the template's rules for agents editing this repo.
