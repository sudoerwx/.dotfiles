#!/usr/bin/env bash
set -eo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp" XDG_CONFIG_HOME="$tmp/config" XDG_STATE_HOME="$tmp/state"
export CODEX_HOME="$tmp/.codex" COPILOT_HOME="$tmp/.copilot"
oc="$XDG_CONFIG_HOME/opencode"
deploy() { ./dev-env --only opencode,codex,copilot --yes; }

./dev-env --only opencode --dry-run >/dev/null
[[ ! -d "$oc" && ! -d "$XDG_STATE_HOME" ]]
mkdir -p "$oc"
printf '{"model":"local/custom"}\n' > "$oc/opencode.json"
deploy >/dev/null
grep -Fq local/custom "$oc/opencode.json"
for file in ai/skills/*/SKILL.md; do
    name="${file%/*}"
    grep -Fxq "name: ${name##*/}" "$file"
    for dir in "$HOME/.agents" "$COPILOT_HOME" "$oc"; do
        cmp "$file" "$dir/${file#ai/}"
    done
done
for file in ai/opencode/agents/*.md; do cmp "$file" "$oc/agents/${file##*/}"; done
grep -Fq '"default_agent": "direct"' ai/opencode/opencode.json
grep -Fxq '  task: deny' "$oc/agents/direct.md"
if grep -Eq '^  todowrite: deny$' "$oc/agents/direct.md"; then
    echo "Direct must permit its own todo tracking" >&2
    exit 1
fi
for role in investigation reviewer; do
    grep -Fxq '  task: deny' "$oc/agents/$role.md"
    grep -Fxq '  edit: deny' "$oc/agents/$role.md"
done
for tool in bash webfetch websearch; do
    grep -Fxq "  $tool: deny" "$oc/agents/investigation.md"
done
check_command() {
    local file="$oc/commands/$1.md"
    grep -Fxq "agent: $2" "$file"
    grep -Fxq "$(grep '^description: ' "ai/skills/$3/SKILL.md")" "$file"
    grep -Fxq '$ARGUMENTS' "$file"
    sed '1d; 2,/^---$/d' "ai/skills/$3/SKILL.md" > "$tmp/body"
    printf '\n%s\n' 'User request' '$ARGUMENTS' >> "$tmp/body"
    diff -u "$tmp/body" <(sed '1d; 2,/^---$/d' "$file" | sed '1d')
}
check_command feature direct implement-feature
check_command fix direct fix-bug
check_command verify direct dotfiles-verify-change
check_command handoff direct handoff
check_command review reviewer review-code
check_command onboard investigation onboard-project
deploy | grep -Fx 'Already up to date.' >/dev/null
./dev-env --rollback --yes >/dev/null
[[ ! -e "$oc/commands/feature.md" ]]
grep -Fq local/custom "$oc/opencode.json"
mv "$oc/opencode.json" "$oc/opencode.jsonc"
deploy >/dev/null
[[ ! -e "$oc/opencode.json" ]]
mv "$oc/opencode.jsonc" "$tmp/saved"
ln -s "$PWD/ai/opencode/opencode.json" "$oc/opencode.json"
deploy >/dev/null
[[ -L "$oc/opencode.json" ]]
unlink "$oc/opencode.json"

# Recreate the exact older release if its objects are available locally.
if git cat-file -e b81b0df:ai/opencode/opencode.json 2>/dev/null; then
    git show b81b0df:ai/opencode/opencode.json > "$oc/opencode.json"
    old=skills/dotfiles-review-change/SKILL.md
    mkdir -p "$oc/${old%/*}" "$HOME/.agents/${old%/*}"
    git show "b81b0df:ai/$old" > "$oc/$old"
    printf 'personal\n' > "$HOME/.agents/$old"
    deployment="$(deploy)"
    cmp ai/opencode/opencode.json "$oc/opencode.json"
    [[ ! -e "$oc/$old" ]]
    grep -Fxq personal "$HOME/.agents/$old"
    ./dev-env --rollback "${deployment##*Backup: }" --yes >/dev/null
    grep -Fq workflow "$oc/opencode.json"
    cmp "$oc/$old" <(git show "b81b0df:ai/$old")
fi
printf 'AI commands, local config, skill deployment and rollback: PASS\n'
