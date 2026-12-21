# ── Environment ─────────────────────────────────────────────────────────
typeset -U path PATH
path=("$HOME/.local/bin" "$HOME/bin" "$HOME/.cargo/bin" "$HOME/go/bin" "$HOME/.deno/bin" "$HOME/.opencode/bin" $path)
if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi
# Preserve previous /opt installation until a pinned user-local build is installed.
for nvim_dir in /opt/nvim-macos-x86_64/bin /opt/nvim-macos-arm64/bin /opt/nvim-linux-x86_64/bin /opt/nvim-linux-arm64/bin; do
    [[ ! -x "$nvim_dir/nvim" ]] || path+=("$nvim_dir")
done
unset nvim_dir
export EDITOR=nvim VISUAL=nvim REACT_EDITOR=nvim
export GOPATH="$HOME/go"
export DENO_TLS_CA_STORE=system
alias vim=nvim
alias gc='git commit --verbose'

# ── Private environment (proxy credentials, tokens, machine-only values) ──
# Never commit/copy this file. Keep supporting the existing private override.
[[ ! -r "$HOME/.tmp_local_rc" ]] || source "$HOME/.tmp_local_rc"
private="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/secrets.zsh"
[[ ! -r "$private" ]] || source "$private"
unset private

dotfiles_zsh_plugins="${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles/zsh"

# Load ForGit before compinit so its Git subcommand can register completions.
for forgit_dir in "${XDG_DATA_HOME:-$HOME/.local/share}/forgit" \
    "${HOMEBREW_PREFIX:-/usr/local}/share/forgit" \
    /usr/share/zsh/plugins/forgit /usr/share/forgit \
    "$HOME/.antigen/bundles/wfxr/forgit-main" "$dotfiles_zsh_plugins/forgit"; do
    [[ -r "$forgit_dir/forgit.plugin.zsh" ]] || continue
    [[ ! -x "$forgit_dir/bin/git-forgit" ]] || path=("$forgit_dir/bin" $path)
    [[ ! -r "$forgit_dir/completions/_git-forgit" ]] || fpath=("$forgit_dir/completions" $fpath)
    break
done

# ── Shell framework, history, and completion ──────────────────────────────
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
[[ ! -r "$NVM_DIR/nvm.sh" ]] || source "$NVM_DIR/nvm.sh"

for omz_dir in "${ZSH:-$HOME/.oh-my-zsh}" "$HOME/.antigen/bundles/robbyrussell/oh-my-zsh" "$dotfiles_zsh_plugins/ohmyzsh"; do
    [[ -r "$omz_dir/oh-my-zsh.sh" ]] || continue
    export ZSH="$omz_dir"
    plugins=(npm git bundler pip command-not-found)
    ZSH_THEME=""
    zstyle ':omz:update' mode disabled
    source "$ZSH/oh-my-zsh.sh"
    break
done
if [[ ! -r "$omz_dir/oh-my-zsh.sh" ]]; then
    autoload -Uz compinit
    compinit
    bindkey -e
fi
unset omz_dir

HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
mkdir -p "${HISTFILE:h}"
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_REDUCE_BLANKS AUTO_CD

[[ ! -r "$NVM_DIR/bash_completion" ]] || source "$NVM_DIR/bash_completion"
# ForGit shortcuts take precedence over the stock Git aliases.
[[ ! -r "$forgit_dir/forgit.plugin.zsh" ]] || source "$forgit_dir/forgit.plugin.zsh"
unset forgit_dir

bindkey -s '^f' 'tmux-sessionizer\n'
# Dvorak top row: G C R L for app windows; H T N S are Harpoon slots.
bindkey -s '\eg' 'tmux-sessionizer -s 0\n'
bindkey -s '\ec' 'tmux-sessionizer -s 1\n'
bindkey -s '\er' 'tmux-sessionizer -s 2\n'
bindkey -s '\el' 'tmux-sessionizer -s 3\n'

# ── Prompt and shell plugins ────────────────────────────────────────────
autoload -Uz colors; colors
PROMPT='%F{cyan}%~%f %F{green}❯%f '
# Render these sections directly so the prompt does not depend on worker results.
: "${SPACESHIP_GIT_ASYNC:=false}"
: "${SPACESHIP_NODE_ASYNC:=false}"
for spaceship in /opt/homebrew/share/spaceship-prompt/spaceship.zsh /usr/local/share/spaceship-prompt/spaceship.zsh "$HOME/.antigen/bundles/spaceship-prompt/spaceship-prompt/spaceship.zsh" "$dotfiles_zsh_plugins/spaceship-prompt/spaceship.zsh"; do
    if [[ -r "$spaceship" ]]; then source "$spaceship"; break; fi
done
unset spaceship dotfiles_zsh_plugins
for plugin_root in /opt/homebrew/share /usr/local/share /usr/share /usr/share/zsh/plugins "$HOME/.antigen/bundles/zsh-users"; do
    file="$plugin_root/zsh-autosuggestions/zsh-autosuggestions.zsh"
    if [[ -r "$file" ]]; then source "$file"; break; fi
done
for plugin_root in /opt/homebrew/share /usr/local/share /usr/share /usr/share/zsh/plugins "$HOME/.antigen/bundles/zsh-users"; do
    file="$plugin_root/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
    if [[ -r "$file" ]]; then source "$file"; break; fi
done
unset plugin_root file
