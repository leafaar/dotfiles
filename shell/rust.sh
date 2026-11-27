# shellcheck shell=bash
# Keep rustup and cargo on /workspaces, the only disk that survives a restart,
# and put cargo's bin dir on PATH in every shell, not only login shells.

[ -d /workspaces ] || return 0
export RUSTUP_HOME=${RUSTUP_HOME:-/workspaces/.rustup}
export CARGO_HOME=${CARGO_HOME:-/workspaces/.cargo}
case ":$PATH:" in *":$CARGO_HOME/bin:"*) ;; *) export PATH="$CARGO_HOME/bin:$PATH" ;; esac
export EDITOR=nvim
