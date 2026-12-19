# Working on these dotfiles

- Read the affected preset and platform paths first. Keep installer code compatible with Bash 3.2 and preserve dry runs, backup and rollback.
- `run` installs modules. `dev-env` deploys files. Use a disposable home with isolated XDG directories, CODEX_HOME and COPILOT_HOME for deployment checks.
- Edit portable procedures in `ai/skills`. The installer generates OpenCode commands from them. Keep shared user instructions in `ai/AGENTS.md` and this file specific to the repository.
- Run `./scripts/verify` after changes. Report any skipped checks. The optional model evaluation in `tests/ai` runs separately.
