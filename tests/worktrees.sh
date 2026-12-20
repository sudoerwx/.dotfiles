#!/usr/bin/env bash
set -eo pipefail
root="$(cd "$(dirname "$0")/.." && pwd -P)"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp" XDG_CONFIG_HOME="$tmp/config" XDG_STATE_HOME="$tmp/state"
export PATH="$tmp/.local/bin:$PATH"
"$root/dev-env" --only tmux --yes >/dev/null
git init -q "$tmp/my project"
cd "$tmp/my project"
printf '.env*\nnode_modules/\n' > .gitignore
printf '{"name":"fixture","version":"1.0.0"}\n' > package.json
printf '{"name":"fixture","version":"1.0.0","lockfileVersion":3,"packages":{}}\n' > package-lock.json
git add .
git -c user.name=Fixture -c user.email=test@example.org commit -qm initial
mkdir app node_modules
printf 'fixture\n' > app/.env.local
touch node_modules/sentinel
ln -s app/.env.local .env
if wt new --no-switch --env .env unsafe 2>/dev/null; then exit 1; fi
if wt new --no-switch --env ../.env escape 2>/dev/null; then exit 1; fi
if command -v npm >/dev/null; then
    export npm_config_offline=true npm_config_audit=false
    wt new --no-switch --env app/.env.local --deps feat/one
else
    wt new --no-switch --env app/.env.local feat/one
fi
target="$tmp/my project-feat-one"
cmp app/.env.local "$target/app/.env.local"
[[ ! -e "$target/node_modules/sentinel" && -e node_modules/sentinel ]]
printf 'changed\n' > "$target/app/.env.local"
grep -Fxq fixture app/.env.local
cd "$target"
if wt new --no-switch --port 65536 bad-port 2>/dev/null; then exit 1; fi
[[ ! -e "$tmp/my project-bad-port" ]]
wt new --no-switch --task 'Check sorting' --port 32007 feat/two
[[ -d "$tmp/my project-feat-two" && ! -e "$tmp/my project-feat-two/app/.env.local" ]]
wt list
[[ ! -d .ai ]]
wt init --task 'Keep these notes'
[[ "$(wt run bash -c 'echo "$PORT"')" == "$(cat .ai/port)" ]]
first="$(wt run bash -c 'echo "$PGDATABASE $SST_STAGE"')"
# Keep the original path checksum for existing databases and stages.
id="$(git rev-parse --show-toplevel | cksum | awk '{print $1}')"
[[ "$first" == "wt_$id wt-$id" ]]
mkdir 'nested path'
[[ "$(cd 'nested path' && wt run bash -c 'echo "$PORT $PGDATABASE $SST_STAGE"')" == "$((20000 + id % 20000)) $first" ]]
if wt init 2>/dev/null; then exit 1; fi
grep -Fxq 'Keep these notes' .ai/task.md
cd "$tmp/my project-feat-two"
grep -Fxq 'Check sorting' .ai/task.md
for file in plan progress verification; do [[ -s ".ai/$file.md" ]]; done
[[ -z "$(git status --porcelain)" ]]
wt run bash -c '[[ "$PORT" == 32007 && "$PGDATABASE" == wt_* && "$SST_STAGE" == wt-* ]]'
second="$(wt run bash -c 'echo "$PGDATABASE $SST_STAGE"')"
[[ "$first" != "$second" ]]
printf 'invalid\n' > .ai/port
if wt run true 2>/dev/null; then exit 1; fi
mv .ai/port .ai/invalid
printf '32008\n' > .ai/valid
ln -s valid .ai/port
if wt run true 2>/dev/null; then exit 1; fi
cd "$tmp/my project"
wt new --isolate --no-switch feat/three
[[ -f "$tmp/my project-feat-three/.ai/task.md" && ! -e .ai ]]
"$root/dev-env" --yes --rollback >/dev/null
[[ ! -e "$tmp/.local/bin/wt" ]]
echo "Worktree creation, isolation and rollback: PASS"
