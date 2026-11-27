# shellcheck shell=bash
# Open tmux in each interactive terminal (bash or zsh).
# Over SSH, attach to the one long-lived "main" session, so a dropped link resumes where it was.

case $- in *i*) ;; *) return 0 ;; esac
[ -t 0 ] || return 0
command -v tmux >/dev/null 2>&1 || return 0

# Orca terminals inherit the Coder Orca module's private tmux, so drop that context first.
case ${TMUX:-} in "$HOME/.local/share/coder-orca/"*) unset TMUX TMUX_PANE ;; esac
[ -n "${TMUX:-}" ] && return 0

if [ -n "${SSH_CONNECTION:-}" ]; then
    tmux new-session -A -s main
else
    tmux
fi
