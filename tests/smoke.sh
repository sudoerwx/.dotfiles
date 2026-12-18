#!/usr/bin/env bash
# Offline regression checks. Everything that writes uses a temporary HOME.
set -eo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
TEST_HOME="$(mktemp -d)"
trap 'rm -rf -- "$TEST_HOME"' EXIT
export HOME="$TEST_HOME" XDG_CONFIG_HOME="$TEST_HOME/config" XDG_STATE_HOME="$TEST_HOME/state"
export XDG_DATA_HOME="$TEST_HOME/data" XDG_CACHE_HOME="$TEST_HOME/cache"

cd "$ROOT"
for file in run dev-env lib/*.sh bin/.local/bin/tmux-sessionizer; do bash -n "$file"; done
if command -v zsh >/dev/null; then zsh -n bin/.zshrc; fi

# Dry-run must not create config/state or silently use user settings.
./dev-env --dry-run --only nvim,tmux >/dev/null
[[ ! -e "$XDG_CONFIG_HOME" && ! -e "$XDG_STATE_HOME" ]]
./run --list | grep -Fx neovim >/dev/null
if ./run --only nonexistent --dry-run >/dev/null 2>&1; then echo "Invalid module accepted" >&2; exit 1; fi
if ./run --profile work --only codex --dry-run >/dev/null 2>&1; then echo "Personal AI accepted in work mode" >&2; exit 1; fi

# Copy + preservation + idempotence + rollback (including old local overrides).
mkdir -p "$XDG_CONFIG_HOME/nvim/lua/core" "$XDG_CONFIG_HOME/unmanaged" "$HOME/.local/bin"
printf 'original\n' > "$XDG_CONFIG_HOME/nvim/init.lua"
printf '%s\n' '-- dummy private local override' > "$XDG_CONFIG_HOME/nvim/lua/core/localnvimvariables.lua"
printf 'untouched\n' > "$XDG_CONFIG_HOME/unmanaged/keep"
printf 'untouched\n' > "$HOME/.local/bin/unrelated"
./dev-env --yes --only nvim,tmux,sessionizer >/dev/null
[[ -f "$XDG_CONFIG_HOME/dotfiles/secrets.lua" && -x "$HOME/.local/bin/tmux-sessionizer" ]]
grep -Fxq 'untouched' "$XDG_CONFIG_HOME/unmanaged/keep"
grep -Fxq 'untouched' "$HOME/.local/bin/unrelated"
count="$(find "$XDG_STATE_HOME/dotfiles/backups" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
./dev-env --yes --only nvim,tmux,sessionizer >/dev/null
[[ "$count" == "$(find "$XDG_STATE_HOME/dotfiles/backups" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')" ]]
./dev-env --yes --rollback >/dev/null
grep -Fxq 'original' "$XDG_CONFIG_HOME/nvim/init.lua"
[[ -f "$XDG_CONFIG_HOME/nvim/lua/core/localnvimvariables.lua" && ! -e "$HOME/.tmux.conf" ]]
[[ ! -e "$HOME/.local/bin/tmux-sessionizer" ]]

# Resolve platform manifests offline, including both Mac architectures and WSL.
source lib/common.sh
source lib/packages.sh
for PM in apt brew dnf pacman; do
    SELECTED=(core build neovim python zsh)
    packages_for | grep -Fx git >/dev/null
    packages_for | grep -Fx cmake >/dev/null
done
printf 'Shell, deployment, profiles, rollback, package manifests: PASS\n'

# Native Neovim configuration + profile and Lua spec evaluation. No plugin
# installs, LSP processes, AI authentication or actual user data.
if command -v nvim >/dev/null; then
    for profile in minimal work personal; do
        case "$profile" in
            minimal) modules=neovim ;;
            work) modules="neovim web copilot review" ;;
            personal) modules="neovim web codex review opencode" ;;
        esac
        DOTFILES_PROFILE="$profile" DOTFILES_MODULES="$modules" NVIM_LOG_FILE="$TEST_HOME/nvim.log" \
            nvim --headless -u NONE -i NONE -n -l "$ROOT/tests/nvim-smoke.lua"
    done
fi
