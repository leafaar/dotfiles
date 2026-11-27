# shellcheck shell=bash
# SSH helper from triton-ssh.sh.
alias s='triton-ssh'

# Vault / Nomad privilege escalation (accounts from rpcpool/terraform vault/users).
# Each opens a subshell at that tier and revokes the token when it exits.
alias nsd='nomad-sudo.sh rafaelribas-dev'
alias nsa='nomad-sudo.sh rafaelribas-admin'
alias vsa='vault-sudo.sh rafaelribas-admin'

alias vim='nvim'
alias vi='nvim'
