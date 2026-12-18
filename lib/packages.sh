#!/usr/bin/env bash
# Resolve one platform package list, deduplicated in manifest order.
packages_for() {
    local module apt brew dnf pacman row package
    while IFS='|' read -r module apt brew dnf pacman; do
        [[ "$module" == \#* || -z "$module" ]] && continue
        contains "$module" "${SELECTED[@]}" || continue
        case "$PM" in apt) row="$apt";; brew) row="$brew";; dnf) row="$dnf";; pacman) row="$pacman";; esac
        for package in $row; do printf '%s\n' "$package"; done
    done < "$ROOT/packages/manifest" | awk '!seen[$0]++'
}
installed() {
    case "$PM" in
        apt) [[ "$(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null)" == installed ]] ;;
        brew) brew list --versions "$1" >/dev/null 2>&1 ;;
        dnf) rpm -q "$1" >/dev/null 2>&1 ;;
        pacman) pacman -Q "$1" >/dev/null 2>&1 ;;
    esac
}
# Avoid redundant package-manager installs when an equivalent CLI already
# exists (e.g. Apple Git, a company-provisioned fzf, or Debian's fdfind).
provided_cli() {
    case "$1" in
        git|curl|wget|tar|gzip|unzip|make|tmux|zsh|fzf|cmake|gh|shellcheck) has "$1" ;;
        ripgrep) has rg ;;
        fd|fd-find) has fd || has fdfind ;;
        github-cli) has gh ;;
        *) return 1 ;;
    esac
}
install_packages() {
    local package missing=()
    local brew_installed=""
    if [[ "$PM" == brew ]] && has brew; then brew_installed="$(brew list --formula 2>/dev/null || true)"; fi
    while IFS= read -r package; do
        [[ -n "$package" ]] || continue
        [[ "$OS" == wsl && "$PM" == apt && "$package" == openjdk-25-jdk-headless ]] && continue
        provided_cli "$package" && continue
        if [[ "$PM" == brew ]]; then
            printf '%s
' "$brew_installed" | grep -Fx "$package" >/dev/null || missing+=("$package")
        else installed "$package" || missing+=("$package"); fi
    done < <(packages_for)
    if [[ ${#missing[@]} == 0 ]]; then log "System packages already installed."; return; fi
    log "Missing packages: ${missing[*]}"
    confirm "Install these packages with $PM?" || die "Installation cancelled"
    case "$PM" in
        apt)
            if ! { privileged apt-get update && privileged apt-get install -y "${missing[@]}"; }; then
                if [[ "$OS" == wsl && "${SELECTED[*]}" == "core java" ]]; then
                    log "Core packages could not be installed. Continuing with Java."
                else
                    die "APT could not install the selected system packages."
                fi
            fi
            ;;
        brew) has brew || die "Install Homebrew from your approved source, then rerun."; execute brew install "${missing[@]}" ;;
        dnf) if has dnf; then privileged dnf install -y "${missing[@]}"; else privileged yum install -y "${missing[@]}"; fi ;;
        pacman) privileged pacman -S --needed --noconfirm "${missing[@]}" ;;
    esac
}

# Official prebuilt archives; no curl | shell, no sudo, no replacing live files
# before verifying the archive and checking the resulting executable.
latest_tag() {
    curl -fsSL --retry 2 "https://api.github.com/repos/$1/releases/latest" |
        python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])'
}

# Refresh only user-local executables owned by this installer.
keep_compatible() {
    (( ! UPDATE )) || [[ "$(command -v "$1")" != "$LOCAL_BIN/$1" ]]
}

install_nvim() {
    if has nvim && nvim --version | sed -n '1p' | grep -Eq '^NVIM v(0\.(1[3-9]|[2-9][0-9])|[1-9][0-9]*\.[0-9]+)\.[0-9]+' &&
        keep_compatible nvim; then
        log "Compatible Neovim already available: $(command -v nvim)"
        return
    fi
    local platform=linux tag
    [[ "$OS" == macos ]] && platform=macos
    local asset="nvim-$platform-$ARCH.tar.gz"
    if (( DRY )); then log "[dry-run] resolve latest stable Neovim, verify SHA256, install $asset"; return; fi
    tag="$(latest_tag neovim/neovim)"
    [[ "$tag" =~ ^v(0\.(1[3-9]|[2-9][0-9])|[1-9][0-9]*\.[0-9]+)\.[0-9]+$ ]] ||
        die "Neovim release $tag is below the supported version or is not stable."
    local target="$HOME/.local/opt/nvim-${tag#v}"
    local url="https://github.com/neovim/neovim/releases/download/$tag/$asset"
    [[ -x "$target/bin/nvim" ]] || install_release "$url" "$asset" "$target" bin/nvim
    link_executable "$target/bin/nvim" nvim
}

install_node() {
    if has node && has npm && [[ "$(node -p 'process.versions.node.split(".")[0]')" -ge 22 ]] && keep_compatible node; then
        log "Compatible Node.js already available: $(command -v node)"
        return
    fi
    local platform=linux version
    [[ "$OS" == macos ]] && platform=darwin
    if (( DRY )); then log "[dry-run] resolve latest Node.js 24 LTS patch and verify SHASUMS256.txt"; return; fi
    version="$(curl -fsSL --retry 2 https://nodejs.org/dist/index.json |
        python3 -c 'import json,sys; print(next(x["version"] for x in json.load(sys.stdin) if x["lts"] and x["version"].startswith("v24.")))')"
    local asset="node-$version-$platform-$NODE_ARCH.tar.gz"
    local target="$HOME/.local/opt/node-${version#v}"
    local url="https://nodejs.org/dist/$version/$asset"
    [[ -x "$target/bin/node" ]] || install_release "$url" "$asset" "$target" bin/node SHASUMS256.txt
    for executable in node npm npx; do link_executable "$target/bin/$executable" "$executable"; done
}
release_digest() {
    local url="$1" asset="$2" repo tag
    repo="${url#https://github.com/}"; repo="${repo%%/releases/*}"
    tag="${url#*/download/}"; tag="${tag%%/*}"
    curl -fsSL --retry 2 "https://api.github.com/repos/$repo/releases/tags/${tag/+/%2B}" |
        python3 -c 'import json,sys; print(next(((x.get("digest") or "").replace("sha256:","",1) for x in json.load(sys.stdin)["assets"] if x["name"]==sys.argv[1]),""))' "$asset"
}
sha256_verify() {
    local file="$1" expected="$2" actual
    [[ "$expected" =~ ^[0-9a-fA-F]{64}$ ]] || die "Invalid SHA256 checksum for $file"
    if has sha256sum; then actual="$(sha256sum "$file")"; else actual="$(shasum -a 256 "$file")"; fi
    [[ "${actual%% *}" == "$expected" ]] || die "Checksum mismatch: $file"
}
install_release() (
    set -e
    local url="$1" asset="$2" target="$3" binary="$4" checksum_file="${5:-}"
    local tmp expected parent
    parent="$(dirname "$target")"; mkdir -p "$parent"
    tmp="$(mktemp -d "$parent/.install.XXXXXX")"; trap 'rm -rf -- "$tmp"' EXIT
    curl -fL --retry 2 "$url" -o "$tmp/$asset"
    if [[ -n "$checksum_file" ]]; then
        curl -fL --retry 2 "${url%/*}/$checksum_file" -o "$tmp/SHA256"
        expected="$(awk -v a="$asset" '$2 == a || $2 == "*" a {print $1; exit}' "$tmp/SHA256")"
    else
        # Check the digest published by GitHub's release API.
        expected="$(release_digest "$url" "$asset")"
    fi
    sha256_verify "$tmp/$asset" "$expected"
    mkdir "$tmp/content"
    tar -xzf "$tmp/$asset" --strip-components=1 -C "$tmp/content"
    [[ -x "$tmp/content/$binary" ]] || die "Release did not contain $binary"
    [[ ! -e "$target" ]] || die "Incomplete existing installation at $target; move it aside first."
    mv "$tmp/content" "$target"
)
link_executable() {
    local source="$1" name="$2" target="$LOCAL_BIN/$2"
    mkdir -p "$LOCAL_BIN"
    if [[ -e "$target" || -L "$target" ]]; then
        if [[ -L "$target" ]]; then
            local current
            current="$(readlink "$target")"
            [[ "$current" != "$source" ]] || return
            # Replace only our own versioned executable links.
            if [[ "$current" == "$HOME/.local/opt/"* ]]; then
                local stage
                stage="$(mktemp -d "$LOCAL_BIN/.link.XXXXXX")"
                ln -s "$source" "$stage/new"
                mv -f "$stage/new" "$target"
                rmdir "$stage"
                return
            fi
        fi
        die "Refusing to overwrite existing $target"
    fi
    ln -s "$source" "$target"
}
# On WSL, prefer the distro JDK and fall back to the current Temurin 25 release.
install_wsl_java() {
    local version
    version="$(javac -version 2>/dev/null || true)"
    if [[ "$version" =~ ^javac[[:space:]]([0-9]+) && ${BASH_REMATCH[1]} -ge 25 ]] && has java && keep_compatible javac; then
        log "Compatible JDK already available: $(command -v javac)"
        return
    fi

    if ! installed openjdk-25-jdk-headless &&
        confirm "Try installing OpenJDK 25 with apt?"; then
        if privileged apt-get update && privileged apt-get install -y openjdk-25-jdk-headless; then
            if (( DRY )); then log "[dry-run] use checksum-verified Temurin 25 if apt fails"; fi
            return
        fi
    fi

    local arch=x64 tag
    [[ "$ARCH" != arm64 ]] || arch=aarch64
    if (( DRY )); then log "[dry-run] resolve latest Temurin 25 and verify its release digest"; return; fi
    tag="$(latest_tag adoptium/temurin25-binaries)"
    [[ "$tag" =~ ^jdk-25(\.[0-9]+)*\+[0-9]+$ ]] || die "Unexpected Temurin tag: $tag"
    local release="${tag#jdk-}"
    local asset="OpenJDK25U-jdk_${arch}_linux_hotspot_${release/+/_}.tar.gz"
    local target="$HOME/.local/opt/temurin-$release"
    local url="https://github.com/adoptium/temurin25-binaries/releases/download/$tag/$asset"
    if [[ ! -x "$target/bin/java" || ! -x "$target/bin/javac" ]]; then
        log "Installing Temurin 25 under $target."
        install_release "$url" "$asset" "$target" bin/javac
    fi
    link_executable "$target/bin/java" java
    link_executable "$target/bin/javac" javac
}
install_zsh_plugin() (
    local repo="$1" entrypoint="$2" tag="" stage
    local url="https://github.com/$repo.git"
    local target="${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles/zsh/${repo##*/}"
    if [[ -r "$target/$entrypoint" ]] && (( ! UPDATE )); then return; fi
    if (( DRY )); then log "[dry-run] refresh $repo from ${3:-its default branch} into $target"; return; fi
    if [[ "${3:-}" == release ]]; then tag="$(latest_tag "$repo")"; fi
    mkdir -p "$(dirname "$target")"
    stage="$(mktemp -d "$(dirname "$target")/.plugin.XXXXXX")"
    trap 'rm -rf -- "$stage"' EXIT
    if [[ -n "$tag" ]]; then
        git clone --depth 1 --branch "$tag" "$url" "$stage/new"
    else
        git clone --depth 1 "$url" "$stage/new"
    fi
    [[ -r "$stage/new/$entrypoint" ]] || die "Missing plugin entry point: $entrypoint"
    if [[ -d "$target/.git" ]] &&
        [[ "$(git -C "$target" rev-parse HEAD)" == "$(git -C "$stage/new" rev-parse HEAD)" ]]; then
        return
    fi
    if [[ -e "$target" || -L "$target" ]]; then
        local backup
        backup="$(mktemp -d "$(dirname "$target")/.previous.${repo##*/}.XXXXXX")"
        mv "$target" "$backup/plugin"
        log "Previous plugin saved at $backup/plugin"
    fi
    if ! mv "$stage/new" "$target"; then
        if [[ -n "${backup:-}" ]]; then mv "$backup/plugin" "$target"; fi
        die "Could not install $repo"
    fi
)

install_zsh_plugins() {
    install_zsh_plugin ohmyzsh/ohmyzsh plugins/git/git.plugin.zsh
    install_zsh_plugin spaceship-prompt/spaceship-prompt spaceship.zsh release
    install_zsh_plugin wfxr/forgit forgit.plugin.zsh release
}

install_tmux_meter() (
    set -e
    if has tmux-mem-cpu-load && keep_compatible tmux-mem-cpu-load; then return; fi
    local stage tag target="$LOCAL_BIN/tmux-mem-cpu-load"
    if (( DRY )); then
        log "[dry-run] resolve latest tmux-mem-cpu-load release tag, build with CMake, and install $target"
        return
    fi
    tag="$(latest_tag thewtex/tmux-mem-cpu-load)"
    mkdir -p "$LOCAL_BIN"
    stage="$(mktemp -d "$LOCAL_BIN/.tmux-meter.XXXXXX")"
    trap 'rm -rf -- "$stage"' EXIT
    git clone --depth 1 --branch "$tag" https://github.com/thewtex/tmux-mem-cpu-load.git "$stage/source"
    cmake -S "$stage/source" -B "$stage/build" -DBUILD_TESTING=OFF
    cmake --build "$stage/build"
    "$stage/build/tmux-mem-cpu-load" --interval 1
    mv -f "$stage/build/tmux-mem-cpu-load" "$target"
)

install_treesitter() {
    if has tree-sitter && tree-sitter --version | grep -Eq 'tree-sitter (0\.(2[6-9]|[3-9][0-9])|[1-9][0-9]*\.[0-9]+)\.' && keep_compatible tree-sitter; then return; fi
    local platform=linux
    [[ "$OS" == macos ]] && platform=macos
    local asset="tree-sitter-$platform-$TS_ARCH.gz"
    local tag
    if (( DRY )); then log "[dry-run] resolve latest stable tree-sitter, verify SHA256, install $asset"; return; fi
    tag="$(latest_tag tree-sitter/tree-sitter)"
    local url="https://github.com/tree-sitter/tree-sitter/releases/download/$tag/$asset"
    local target="$HOME/.local/opt/tree-sitter-${tag#v}"
    if [[ ! -x "$target/tree-sitter" ]]; then
        (
            set -e
            mkdir -p "$(dirname "$target")"
            tmp="$(mktemp -d "$(dirname "$target")/.install.XXXXXX")"
            trap 'rm -rf -- "$tmp"' EXIT
            curl -fL --retry 2 "$url" -o "$tmp/$asset"
            expected="$(release_digest "$url" "$asset")"
            sha256_verify "$tmp/$asset" "$expected"
            mkdir "$tmp/content"
            gzip -dc "$tmp/$asset" > "$tmp/content/tree-sitter"
            chmod +x "$tmp/content/tree-sitter"
            "$tmp/content/tree-sitter" --version
            [[ ! -e "$target" ]] || die "Incomplete install at $target"
            mv "$tmp/content" "$target"
        )
    fi
    link_executable "$target/tree-sitter" tree-sitter
}

install_npm() {
    local package="$1" binary="${2:-}" prefix="$HOME/.local" name
    name="${package%@*}"
    if [[ -n "$binary" ]] && has "$binary" && keep_compatible "$binary"; then
        log "Already available: $(command -v "$binary")"
        return
    fi
    if [[ -f "$prefix/lib/node_modules/$name/package.json" ]] && (( ! UPDATE )); then return; fi
    if (( DRY )); then log "[dry-run] npm install --global --prefix $prefix $package"; return; fi
    has npm || die "npm is required for $package"
    execute npm install --global --prefix "$prefix" "$package" --no-audit --no-fund
}
