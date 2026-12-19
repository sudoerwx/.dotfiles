# Local OpenCode replay

Use a disposable sandbox without credentials or mounted personal files. The
runner deploys into a fresh HOME per trial. The grader executes generated
JavaScript. Inspect the files first. A temporary directory alone provides no
process isolation. Keep results outside the dotfiles repository.

## Reproduce the pilot

Use Python 3.10+, Bash, Git, Node, OpenCode 1.19.6 and an OpenAI-compatible
local inference server with tool calls. The original CPU run used
[llama.cpp b13494](https://github.com/ggml-org/llama.cpp/releases/tag/b13494)
and [Qwen3.5-2B Q4_K_M](https://huggingface.co/unsloth/Qwen3.5-2B-GGUF/blob/main/Qwen3.5-2B-Q4_K_M.gguf)
with SHA-256 `aaf42c8b7c3cab2bf3d69c355048d4a0ee9973d48f16c731c0520ee914699223`.

```sh
llama-server -m Qwen3.5-2B-Q4_K_M.gguf --host 127.0.0.1 --port 18287 \
  -a local-qwen --ctx-size 16384 --parallel 1 -t 2 -tb 2 --reasoning off \
  --temp 0.2 --seed 188 --n-predict 600 --jinja
```

From the dotfiles root in a second terminal, run each condition. To compare
revisions, unpack the previous version into a separate directory.

```sh
out=$(mktemp -d)
mkdir "$out/old"
git archive b81b0df | tar -x -C "$out/old"
python3 tests/ai/benchmark.py "$out/plain" --mode plain
python3 tests/ai/benchmark.py "$out/previous" --repo "$out/old"
python3 tests/ai/benchmark.py "$out/current"
python3 tests/ai/benchmark.py "$out/commands" --mode commands
python3 tests/ai/benchmark.py "$out/files" --mode commands --files-only
# Inspect each project and summary before grading in the sandbox.
python3 -B tests/ai/grade.py "$out/plain" "$out/previous" "$out/current" "$out/commands" "$out/files"
```

- Plain uses Build in an empty home. The previous and current runs deploy
  the named checkout and use its configured default. Commands run the same
  tasks via `/fix`, `/review`, `/feature` and `/onboard`. That changes both
  the instructions and, for two cases, the role.
- `--files-only` additionally denies shell, delegation and skill lookup for
  the selected agent. The generated commands still include the skill bodies.
  Use this diagnostic to measure how much repeated denied shell calls cost.
  It prevents the model from running the project's tests.
- Use `--only review onboard` for a subset. Use fresh output directories for
  repeats. The root gets six steps. The harness denies external directories
  and web tools and restricts the shell to Git inspection. Review the resolved
  role rules for overrides. No application test command is enabled for the
  model. The independent grader runs afterward.
- `tasks.json` specifies inputs and rubrics. Inspect `checks.json` for file
  scope, including the existing dirty file, and 11 code checks. Six already
  pass before edits. Score the review and onboarding answers manually against
  their rubrics. Check claims of success against `events.jsonl` and the files.
- Input counts repeated context including cache reads. `cache_read` is already
  included in `input`. Compare first input, output, steps,
  tool errors and outcomes separately. These are root-session metrics. Account
  for child sessions separately if any delegation succeeds. Cache warmth
  affects elapsed time. Use provider billing records for costs.
- Repeat with different seeds and rotate run order. Add unseen repository
  cases, a clean review control and an integration task on your intended model
  before making broader performance claims.
