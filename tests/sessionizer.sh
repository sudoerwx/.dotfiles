#!/usr/bin/env bash
set -eo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp" XDG_CONFIG_HOME="$tmp/config" PATH="$tmp/bin:$PATH" TMUX=""
export TMUX_TEST_LOG="$tmp/actions"
mkdir -p "$tmp/bin" "$tmp/one/project with spaces" "$tmp/two/project with spaces"
cat > "$tmp/bin/tmux" <<'SH'
#!/usr/bin/env bash
case "$1" in
    list-sessions|has-session) exit 1 ;;
    new-session|attach-session|switch-client|set-option)
        printf '%s\n' "$*" >> "$TMUX_TEST_LOG"
        exit 0 ;;
    *) exit 1 ;;
esac
SH
chmod +x "$tmp/bin/tmux"
"$ROOT/bin/.local/bin/tmux-sessionizer" "$tmp/one/project with spaces"
"$ROOT/bin/.local/bin/tmux-sessionizer" "$tmp/two/project with spaces"
names="$(grep '^new-session' "$TMUX_TEST_LOG" | awk '{print $4}' | sort -u | wc -l | tr -d ' ')"
[[ "$names" == 2 ]]
[[ "$(grep -c '^new-session -d -s project_with_spaces-' "$TMUX_TEST_LOG")" == 2 ]]
[[ "$(grep -cF '@dotfiles-project-label project with spaces' "$TMUX_TEST_LOG")" == 2 ]]
grep -Fq "$tmp/one/project with spaces" "$TMUX_TEST_LOG"
grep -Fq "$tmp/two/project with spaces" "$TMUX_TEST_LOG"
printf 'Sessionizer: duplicate basenames and spaces PASS\n'
