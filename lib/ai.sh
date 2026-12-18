#!/usr/bin/env bash
is_ai_tool() { contains "$1" codex copilot opencode; }

default_ai() {
    local profile="$1" tool
    local -a order
    shift
    case "$profile" in
        work) order=(copilot codex opencode) ;;
        *) order=(codex opencode copilot) ;;
    esac
    for tool in "${order[@]}"; do
        if contains "$tool" "$@"; then printf '%s\n' "$tool"; return; fi
    done
    printf 'none\n'
}
