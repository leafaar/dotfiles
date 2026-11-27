# shellcheck shell=bash
# triton-ssh NODE [SSH ARGS]: SSH to NODE over the tailnet, then attach to or create a tmux session.
# Plain ssh, so the user comes from ssh/conf.d. Without tmux on the node you get a login shell.

triton-ssh() {
    local node=${1:?usage: triton-ssh NODE [SSH ARGS]}
    shift
    # shellcheck disable=SC2016  # expands on the remote host
    ssh -t "$node.llama-pomano.ts.net" "$@" 'command -v tmux >/dev/null 2>&1 && exec tmux new-session -A -s "$(id -un)"; exec "${SHELL:-/bin/sh}" -l'
}
