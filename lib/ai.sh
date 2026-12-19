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

# Compare exact previous releases before retiring a managed file. Custom copies
# and symlinks belong to the user, including those in existing profiles.
legacy_ai_file() {
    [[ -f "$1" && ! -L "$1" && ! -L "${1%/*}" ]] &&
        has git && [[ "$(git hash-object --no-filters "$1")" == "$2" ]]
}

install_starter_config() {
    local config="$OPENCODE_DIR/opencode.json" other
    for other in "$OPENCODE_DIR/opencode.jsonc" "$OPENCODE_DIR/config.json"; do
        [[ ! -e "$other" && ! -L "$other" ]] || return 1
    done
    [[ ! -L "$config" ]] || return 1
    [[ ! -e "$config" ]] ||
        cmp -s "$ROOT/ai/opencode/opencode.json" "$config" ||
        legacy_ai_file "$config" 7a389934efd49e59dd67c328c3424c8e8c9aae20
}

# Commands carry the canonical procedure directly, even with skill discovery off.
render_command() {
    local agent="$1" skill="$2" file="$ROOT/ai/skills/$2/SKILL.md"
    [[ -r "$file" ]] || die "Missing skill: $skill"
    printf '%s\n' '---' "agent: $agent"
    sed -n '/^description: /p' "$file" | head -1
    printf '%s\n' '---' ''
    sed '1d; 2,/^---$/d' "$file"
    printf '\n%s\n' 'User request' '$ARGUMENTS'
}
