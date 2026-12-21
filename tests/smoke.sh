#!/usr/bin/env bash
# Offline regression checks. Everything that writes uses a temporary HOME.
set -eo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
TEST_HOME="$(mktemp -d)"
trap 'rm -rf -- "$TEST_HOME"' EXIT
export HOME="$TEST_HOME" XDG_CONFIG_HOME="$TEST_HOME/config" XDG_STATE_HOME="$TEST_HOME/state"
export XDG_DATA_HOME="$TEST_HOME/data" XDG_CACHE_HOME="$TEST_HOME/cache"
export CODEX_HOME="$TEST_HOME/.codex" COPILOT_HOME="$TEST_HOME/.copilot"

cd "$ROOT"
for file in run dev-env lib/*.sh bin/.local/bin/tmux-sessionizer; do bash -n "$file"; done
if command -v zsh >/dev/null; then zsh -n bin/.zshrc; fi

# Dry-run must not create config/state or silently use user settings.
./dev-env --dry-run --only nvim,tmux >/dev/null
[[ ! -e "$XDG_CONFIG_HOME" && ! -e "$XDG_STATE_HOME" ]]
./run --list | grep -Fx neovim >/dev/null
if ./run --only nonexistent --dry-run >/dev/null 2>&1; then echo "Invalid module accepted" >&2; exit 1; fi
personal="$(./run --profile personal --dry-run)"
work="$(./run --profile work --dry-run)"
grep -Eq '^Modules: .*codex opencode' <<< "$personal"
grep -Fxq 'tmux Alt+g: codex' <<< "$personal"
grep -Eq '^Modules: .*copilot$' <<< "$work"
grep -Fxq 'tmux Alt+g: copilot' <<< "$work"
for profile in minimal personal work; do
    plan="$(./run --profile "$profile" --only codex,copilot,opencode --ai-default opencode --update --dry-run)"
    grep -Fxq 'tmux Alt+g: opencode' <<< "$plan"
    grep -Eq '^Modules: .*copilot codex opencode' <<< "$plan"
done
if ./run --profile work --only opencode --ai-default codex --dry-run >/dev/null 2>&1; then
    echo "Unselected AI default accepted" >&2
    exit 1
fi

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

# AI deployment touches only individual managed files and can be rolled back.
mkdir -p "$HOME/.codex" "$XDG_CONFIG_HOME/dotfiles"
printf 'existing instructions\n' > "$HOME/.codex/AGENTS.md"
printf 'existing config\n' > "$HOME/.codex/config.toml"
printf 'opencode copilot codex\n' > "$XDG_CONFIG_HOME/dotfiles/modules"
./run --ai-default copilot --yes >/dev/null
grep -Fxq copilot "$XDG_CONFIG_HOME/dotfiles/ai-default"
update_plan="$(./run --update --dry-run)"
grep -Eq '^Modules: .*copilot codex opencode' <<< "$update_plan"
ai_deploy="$(./dev-env --yes)"
cmp ai/AGENTS.md "$HOME/.codex/AGENTS.md"
cmp ai/skills/dotfiles-plan-change/SKILL.md "$HOME/.agents/skills/dotfiles-plan-change/SKILL.md"
cmp ai/AGENTS.md "$HOME/.copilot/instructions/dotfiles.instructions.md"
cmp ai/AGENTS.md "$XDG_CONFIG_HOME/opencode/AGENTS.md"
cmp ai/skills/dotfiles-verify-change/SKILL.md "$HOME/.copilot/skills/dotfiles-verify-change/SKILL.md"
cmp ai/opencode/agents/architect.md "$XDG_CONFIG_HOME/opencode/agents/architect.md"
grep -Fxq 'existing config' "$HOME/.codex/config.toml"
./dev-env --yes | grep -Fx 'Already up to date.' >/dev/null
./dev-env --yes --rollback "${ai_deploy##*Backup: }" >/dev/null
grep -Fxq 'existing instructions' "$HOME/.codex/AGENTS.md"
[[ ! -e "$XDG_CONFIG_HOME/opencode/agents/architect.md" ]]

# Resolve platform manifests offline, including both Mac architectures and WSL.
source lib/common.sh
source lib/packages.sh
for PM in apt brew dnf pacman; do
    SELECTED=(core build neovim python zsh)
    packages_for | grep -Fx git >/dev/null
    packages_for | grep -Fx cmake >/dev/null
done
printf 'Shell, deployment, profiles, rollback, package manifests: PASS\n'

# Keep clipboard passthrough available without allowing hidden panes.
grep -Fxq 'set -g allow-passthrough on' bin/.tmux.conf
# App shortcuts are on the Dvorak top row; only Alt+g is global in tmux.
grep -Fxq 'unbind -q -n M-h' bin/.tmux.conf
grep -Eq '^bind -n M-g .*tmux-sessionizer.* -s 0 ' bin/.tmux.conf
if grep -Eq '^bind(-key)? -n M-[htnscrl] ' bin/.tmux.conf; then
    echo "A global tmux binding would intercept a Neovim shortcut" >&2
    exit 1
fi
if command -v zsh >/dev/null; then
    zsh -f -c '
        bindkey -e
        source <(grep "^bindkey -s " "$1")
        slot=0
        for key in g c r l; do
            [[ "$(bindkey "\e$key")" == *"tmux-sessionizer -s $slot^J"* ]] || exit 1
            (( ++slot ))
        done
        for key in h t n s; do
            [[ "$(bindkey "\e$key")" != *tmux-sessionizer* ]] || exit 1
        done
    ' zsh "$ROOT/bin/.zshrc"
    printf 'Zsh app shortcut row: PASS\n'
fi
if command -v tmux >/dev/null; then
    (
        unset TMUX
        socket="$TEST_HOME/tmux-shortcuts.sock"
        trap 'tmux -S "$socket" kill-server >/dev/null 2>&1 || true' EXIT
        tmux -S "$socket" -f /dev/null new-session -d -s shortcuts
        tmux -S "$socket" bind-key -n M-h display-message legacy
        tmux -S "$socket" source-file "$ROOT/bin/.tmux.conf"
        [[ "$(tmux -S "$socket" show-options -g -w -v allow-passthrough)" == on ]]
        bindings="$(tmux -S "$socket" list-keys -T root)"
        grep -Eq 'M-g[[:space:]]+run-shell.*tmux-sessionizer.*-s 0 ' <<< "$bindings"
        if grep -Eq '[[:space:]]M-[htnscrl][[:space:]]' <<< "$bindings"; then
            echo "tmux reload left a conflicting global binding" >&2
            exit 1
        fi
    )
    printf 'tmux shortcut reload: PASS\n'
fi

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
