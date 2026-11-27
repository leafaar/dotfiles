# Personal Agent Instructions

<!-- This is the personal layer. The agent also loads the company /workspaces/AGENTS.md and the repo AGENTS.md. -->

## Working with me

- **One problem at a time.** Finish exactly the task I asked for before starting a related one, even an obvious next step. Mention the next step; don't do it.
- **A question is not a request to change code.** "Why…?", "does X…?", "explain first" get an explanation. Edit only when I ask for a change.
- **Approval covers only what it names.** "Rename X to Y" means the rename alone; don't bundle a related redesign. When I answer a proposal by naming one part, do that part and ask before the rest.
- **A principle I state gets a proposal; an instruction gets done.** When I state how something should be ("keep it simple"), propose the concrete change and wait. When I say "do X", do it.
- **Tests come with the code.** Every new module gets its unit tests in the same change.
- **When I ask for advice, recommend one option and say why.** Cite what established systems do (Firedancer, Aeron, LMAX…) when it applies; don't survey every option.
- **Don't ask permission for inspection or tooling:** reading files, cargo commands, scratch scripts.

## How to work on code

- Load the `basic-stuff` skill before implementing a feature, refactor or fix, and for code review. For Rust, also use the Rust style skills (`rust-code-style`, `rust-practices`, `rust-patterns-and-errors`, `rust-docstring-convention`).
- When a request is unclear or you would hesitate between designs, use `grilling`: ask me questions until we share the same understanding, then build.
- Bug fixes start with a test that fails and shows the bug exists. Then fix it.
- When you explain a bug, draw a small ASCII diagram over the test instead of a long explanation, and leave the diagram in the test for the next developer.
- Before a PR merges, use `squash-branch-commit`: one detailed commit for the branch, with what was learned along the way in the body, so the git history is useful later.
- Write the CHANGELOG entry in the same PR when the repo keeps one.

## Environment

- This is a Coder workspace with no root. Only `/workspaces` and `/persistent` survive a restart; keep clones, build output and notes under `/workspaces`.
- Editor: Neovim, inside tmux (prefix Ctrl+A).
- My connection is often poor. Commit and push at each milestone, and run anything long inside tmux.
- For browser flows such as OAuth device codes, print the URL; I open it on the laptop.

## Git

- Identity is `leafaar` with the address already set in the global git config. Never commit under another address.
- Commits are SSH-signed by the Coder signing module. If signing fails, stop and tell me; don't commit unsigned.

## Production

- Nomad jobs change only through `rpcpool/terraform` and Atlantis PRs, never `nomad job run`.
- Ansible runs go through Rundeck. Give me the exact command; don't run it.
- Never escalate with `nomad-sudo.sh` or `vault-sudo.sh` yourself. Ask me.
