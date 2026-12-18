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
NVIM_VERSION=0.13.0
NODE_VERSION=24.11.0
TS_VERSION=0.27.2
CODEX_VERSION=0.162.1
install_nvim() {
    if has nvim && nvim --version | sed -n "1p" | grep -Eq '^NVIM v0\.13\.[0-9]+'; then
        log "Compatible Neovim already available: $(command -v nvim)"
        return
    fi
    local platform=linux
    [[ "$OS" == macos ]] && platform=macos
    local asset="nvim-$platform-$ARCH.tar.gz"
    local target="$HOME/.local/opt/nvim-$NVIM_VERSION"
    local url="https://github.com/neovim/neovim/releases/download/v$NVIM_VERSION/$asset"
    if (( DRY )); then log "[dry-run] download $url, verify SHA256 from release, install $target"; return; fi
    [[ -x "$target/bin/nvim" ]] || install_release "$url" "$asset" "$target" "bin/nvim"
    link_executable "$target/bin/nvim" nvim
}
# When upstream offers a package-manager binary at an acceptable version, use
# it. Otherwise install the Node distribution in a private versioned prefix.
install_node() {
    if has node && has npm && [[ "$(node -p 'process.versions.node.split(".")[0]')" -ge 22 ]]; then
        log "Compatible Node.js already available: $(command -v node)"
        return
    fi
    local platform=linux
    [[ "$OS" == macos ]] && platform=darwin
    local asset="node-v$NODE_VERSION-$platform-$NODE_ARCH.tar.gz"
    local target="$HOME/.local/opt/node-$NODE_VERSION"
    local url="https://nodejs.org/dist/v$NODE_VERSION/$asset"
    if (( DRY )); then log "[dry-run] download $url, verify SHASUMS256.txt, install $target"; return; fi
    if [[ ! -x "$target/bin/node" ]]; then install_release "$url" "$asset" "$target" "bin/node" SHASUMS256.txt; fi
    for executable in node npm npx; do link_executable "$target/bin/$executable" "$executable"; done
}
release_digest() {
    local url="$1" asset="$2" repo tag
    repo="${url#https://github.com/}"; repo="${repo%%/releases/*}"
    tag="${url#*/download/}"; tag="${tag%%/*}"
    curl -fsSL "https://api.github.com/repos/$repo/releases/tags/$tag" |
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
    local tmp expected="${6:-}" validation="${7:-executable}" parent
    parent="$(dirname "$target")"; mkdir -p "$parent"
    tmp="$(mktemp -d "$parent/.install.XXXXXX")"; trap 'rm -rf -- "$tmp"' EXIT
    curl -fL --retry 2 "$url" -o "$tmp/$asset"
    if [[ -n "$checksum_file" ]]; then
        curl -fL --retry 2 "${url%/*}/$checksum_file" -o "$tmp/SHA256"
        expected="$(awk -v a="$asset" '$2 == a || $2 == "*" a {print $1; exit}' "$tmp/SHA256")"
    elif [[ -z "$expected" ]]; then
        # Check the digest published by GitHub's release API.
        expected="$(release_digest "$url" "$asset")"
    fi
    sha256_verify "$tmp/$asset" "$expected"
    mkdir "$tmp/content"
    tar -xzf "$tmp/$asset" --strip-components=1 -C "$tmp/content"
    if [[ "$validation" == readable ]]; then
        [[ -f "$tmp/content/$binary" && -r "$tmp/content/$binary" ]] || die "Release did not contain $binary"
    else
        [[ -x "$tmp/content/$binary" ]] || die "Release did not contain $binary"
    fi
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
# On WSL, prefer the distro JDK and use a pinned Temurin archive if needed.
install_wsl_java() {
    local version
    version="$(javac -version 2>/dev/null || true)"
    if [[ "$version" =~ ^javac[[:space:]]([0-9]+) && ${BASH_REMATCH[1]} -ge 25 ]] && has java; then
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

    local arch checksum
    case "$ARCH" in
        x86_64) arch=x64; checksum=760f91b22c3efc9bd1b64ff950598231be82928cc807e30691a0e7a2995a62c0 ;;
        arm64) arch=aarch64; checksum=c37879e0d08eeb1baa69fcbb7758cd455b7b1c0ceab1e2a136ccb1713c530984 ;;
    esac
    local asset="OpenJDK25U-jdk_${arch}_linux_hotspot_25.0.5.1_2.tar.gz"
    local target="$HOME/.local/opt/temurin-25.0.5.1"
    local url="https://github.com/adoptium/temurin25-binaries/releases/download/jdk-25.0.5.1%2B2/$asset"
    if (( DRY )); then log "[dry-run] install checksum-verified Temurin from $url into $target"; return; fi
    has curl && has tar && has gzip && has sha256sum || die "Temurin requires curl, tar, gzip, and sha256sum."
    if [[ ! -x "$target/bin/java" || ! -x "$target/bin/javac" ]]; then
        log "Installing Temurin 25 under $target."
        install_release "$url" "$asset" "$target" bin/javac "" "$checksum"
    fi
    link_executable "$target/bin/java" java
    link_executable "$target/bin/javac" javac
}
install_zsh_plugin() {
    local repo="$1" revision="$2" checksum="$3" entrypoint="$4"
    local target="${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles/zsh/${repo##*/}"
    local url="https://codeload.github.com/$repo/tar.gz/$revision"
    [[ ! -r "$target/$entrypoint" ]] || return 0
    if (( DRY )); then
        log "[dry-run] download and verify $url, install $target"
        return
    fi
    install_release "$url" "${repo##*/}.tar.gz" "$target" "$entrypoint" "" "$checksum" readable
}

install_zsh_plugins() {
    install_zsh_plugin ohmyzsh/ohmyzsh 43e880ba45d2785ed0dda3dcaf7b5cd610eb3063 \
        d46468e8f40aec072694f9d66806e0fe7ddada57be6046819862a7f22545e1f9 plugins/git/git.plugin.zsh
    install_zsh_plugin spaceship-prompt/spaceship-prompt 0acfcd2513025ee33a4ae071df163503ff112b11 \
        cad07cf4605b276083c60bdfd5c2c4902f9bc796bc8bfeef76fad8121365cdee spaceship.zsh
    install_zsh_plugin wfxr/forgit eae60c13733721ebaf704b381d1dfcea5282c79e \
        48d43898e7dfb713e45464e8faf84e70be95d998dc7682d54dffef3db0777ea6 forgit.plugin.zsh
}

install_tmux_meter() (
    set -e
    has tmux-mem-cpu-load && return 0
    local revision=6549a6cf2f4d33dd698a91c08c7d476b5d5ae08e
    local checksum=c4af02614d5e73f97bd82c65af61b31c6b2ecbfa7b70ea3bada6b796557d763e
    local url="https://codeload.github.com/thewtex/tmux-mem-cpu-load/tar.gz/$revision"
    local stage target="$LOCAL_BIN/tmux-mem-cpu-load"

    if (( DRY )); then
        log "[dry-run] download and verify $url, build with CMake, and install $target"
        return
    fi
    mkdir -p "$LOCAL_BIN"
    stage="$(mktemp -d "$LOCAL_BIN/.tmux-meter.XXXXXX")"
    trap 'rm -rf -- "$stage"' EXIT
    curl -fsSL --retry 2 "$url" -o "$stage/source.tar.gz"
    sha256_verify "$stage/source.tar.gz" "$checksum"
    mkdir "$stage/source"
    tar -xzf "$stage/source.tar.gz" --strip-components=1 -C "$stage/source"
    cmake -S "$stage/source" -B "$stage/build" -DBUILD_TESTING=OFF
    cmake --build "$stage/build"
    "$stage/build/tmux-mem-cpu-load" --interval 1
    ln "$stage/build/tmux-mem-cpu-load" "$target" || [[ -f "$target" && -x "$target" ]]
)

install_treesitter() {
    if has tree-sitter && tree-sitter --version | grep -Eq 'tree-sitter 0\.(2[6-9]|[3-9][0-9])\.'; then return; fi
    local platform=linux
    [[ "$OS" == macos ]] && platform=macos
    local asset="tree-sitter-$platform-$TS_ARCH.gz"
    local url="https://github.com/tree-sitter/tree-sitter/releases/download/v$TS_VERSION/$asset"
    local target="$HOME/.local/opt/tree-sitter-$TS_VERSION"
    if (( DRY )); then log "[dry-run] download $url, verify SHA256, install $target"; return; fi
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
    local package="$1" prefix="$HOME/.local" name version package_json actual=""
    if (( DRY )); then log "[dry-run] npm install --global --prefix $prefix $package"; return; fi
    has npm || die "npm is required for $package"
    name="${package%@*}"; version="${package##*@}"
    [[ -n "$name" && "$name" != "$package" ]] || die "Expected an explicitly versioned npm package"
    package_json="$prefix/lib/node_modules/$name/package.json"
    if [[ -f "$package_json" ]]; then actual="$(node -p 'require(process.argv[1]).version' "$package_json")"; fi
    [[ "$actual" == "$version" ]] || execute npm install --global --prefix "$prefix" "$package" --no-audit --no-fund
}
