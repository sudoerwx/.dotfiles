#!/usr/bin/env bash
# Bash 3.2 compatible. Sourced by run and dev-env.
: "${HOME:?HOME is required}"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
LOCAL_BIN="$HOME/.local/bin"
DRY=0
YES=0

die() { printf 'Error: %s\n' "$*" >&2; exit 1; }
log() { printf '%s\n' "$*"; }
has() { command -v "$1" >/dev/null 2>&1; }
execute() {
    printf '%s' "$(if (( DRY )); then printf '[dry-run] '; else printf '+ '; fi)"
    printf '%q ' "$@"; printf '\n'
    (( DRY )) || "$@"
}
confirm() {
    (( YES || DRY )) && return 0
    [[ -t 0 ]] || die "Confirmation requires a terminal; use --yes after reviewing --dry-run."
    printf '%s [y/N] ' "$1" >&2
    read -r answer
    [[ "$answer" == y || "$answer" == Y || "$answer" == yes ]]
}
contains() {
    local needle="$1"; shift
    local item
    for item in "$@"; do [[ "$item" == "$needle" ]] && return 0; done
    return 1
}
detect_platform() {
    case "$(uname -s)" in
        Darwin) OS=macos; PM=brew ;;
        Linux)
            OS=linux
            if [[ -n "${WSL_DISTRO_NAME:-}" ]] || grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null; then OS=wsl; fi
            if has apt-get; then PM=apt
            elif has dnf; then PM=dnf
            elif has yum; then PM=dnf
            elif has pacman; then PM=pacman
            else die "Unsupported Linux package manager"; fi ;;
        *) die "Unsupported platform: $(uname -s)" ;;
    esac
    case "$(uname -m)" in
        x86_64|amd64) ARCH=x86_64; NODE_ARCH=x64; TS_ARCH=x64 ;;
        arm64|aarch64) ARCH=arm64; NODE_ARCH=arm64; TS_ARCH=arm64 ;;
        *) die "Unsupported architecture: $(uname -m)" ;;
    esac
}
privileged() { if [[ "$(id -u)" == 0 ]]; then execute "$@"; else execute sudo "$@"; fi; }
