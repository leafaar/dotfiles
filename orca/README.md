# Orca keybindings

Orca's default Linux shortcuts take keys that tmux, Neovim, Claude Code, Codex and readline need. `keybindings.json.example` moves those Orca shortcuts to `Ctrl+Alt` or `Ctrl+Shift` keys, so the keys reach the terminal.

To enable it, copy `keybindings.json.example` to `keybindings.json`. Setup merges it into `~/.orca/keybindings.json`. Keys in this file win, and your other overrides stay. Set `ORCA_USER_DIR` to use another directory.

The Coder Orca module installs and runs Orca. These dotfiles change only the shortcuts. Setup runs on every workspace start, so the merge comes back after a rebuild.

These bindings work best with the Orca setting `terminalShortcutPolicy` set to `terminal-first`, so the terminal gets shortcuts first. `settings.json.example` sets it.

With `terminal-first`, `Ctrl+A` and `Ctrl+B` reach tmux in Orca terminals. See the tmux section of the top-level `README.md` for the prefix example and for the `TMUX` value that Orca terminals inherit.

## Profile settings

To enable it, copy `settings.json.example` to `settings.json` and add any other Orca setting keys you want. Setup merges the file into the `settings` object of the active Orca profile, `profiles/<id>/orca-data.json`. Keys in this file win, and your other settings stay. Orca reads the file when it starts, so a change applies on the next workspace start.

Setup finds the profile under `$ORCA_USER_DATA_PATH`, then `/workspaces/.orca`, which the Coder Orca module uses, then `~/.config/orca`.

Orca defaults that conflict with tmux, Neovim, Codex, Claude Code, or readline use these replacements:

| Orca action | Default | Replacement | Preserved terminal action |
| --- | --- | --- | --- |
| Go to File | `Ctrl+P` | `Ctrl+Alt+P` | Claude and Neovim previous item/history |
| Switch worktree | `Ctrl+Shift+J` | `Ctrl+Alt+J` | Neovim window movement |
| Create worktree | `Ctrl+N` / `Ctrl+Shift+N` | `Ctrl+Alt+N` | Claude and Neovim next item/history |
| Dictation | `Ctrl+E` | `Ctrl+Alt+E` | Claude and shell end of line |
| Toggle Sidebar | `Ctrl+B` | `Ctrl+Alt+B` | tmux prefix, Claude background task, and Neovim completion scroll |
| Toggle Right Sidebar | `Ctrl+L` | `Ctrl+Alt+L` | Claude redraw and Neovim focus right |
| New terminal tab | `Ctrl+T` | `Ctrl+Alt+T` | Claude task checklist |
| Close active tab | `Ctrl+W` | `Ctrl+Alt+W` | Claude and shell delete previous word |
| Copy terminal selection | `Ctrl+C` / `Ctrl+Shift+C` | `Ctrl+Shift+C` | CLI interrupt and Neovim close-window mapping |
| Paste into terminal | `Ctrl+V` / `Ctrl+Shift+V` / `Shift+Insert` | `Ctrl+Shift+V` / `Shift+Insert` | Claude image paste and terminal application input |
| Search active pane | `Ctrl+F` | `Ctrl+Shift+F` | Neovim page forward and shell cursor movement |
| Clear active pane | `Ctrl+K` | `Ctrl+Shift+K` | Claude and shell delete to end of line; Neovim focus up |
| Focus next pane | `Ctrl+]` | `Alt+Shift+]` | terminal application input |
| Focus previous pane | `Ctrl+[` | `Alt+Shift+[` | Claude Vim mode and terminal Escape |
| Close active pane | `Ctrl+W` | `Ctrl+Shift+W` | Claude and shell delete previous word |

Bindings that do not intercept the configured terminal tools keep their Orca defaults.
