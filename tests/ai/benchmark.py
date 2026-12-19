"""Run the fixed OpenCode v1 cases in fresh homes against a local model."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import time

HERE = Path(__file__).resolve().parent
TASKS = json.loads((HERE / "tasks.json").read_text())
COMMANDS = {
    "zero": ("fix", "direct"),
    "feature": ("feature", "direct"),
    "review": ("review", "reviewer"),
    "onboard": ("onboard", "investigation"),
}
MODEL = "lab/local-qwen"


def settings(agent):
    # Keep the same model, shell budget and generation limits in every trial.
    return {
        "enabled_providers": ["lab"],
        "provider": {"lab": {
            "npm": "@ai-sdk/openai-compatible", "name": "Lab",
            "options": {"baseURL": "http://127.0.0.1:18287/v1", "apiKey": "local"},
            "models": {"local-qwen": {"name": "Local Qwen", "limit": {"context": 16384, "output": 600}}}
        }},
        "model": MODEL, "small_model": MODEL, "autoupdate": False, "share": "disabled",
        "permission": {
            "external_directory": "deny", "webfetch": "deny", "websearch": "deny",
            "bash": {"*": "deny", "git status --short": "allow", "git diff --check": "allow",
                     "git diff --no-ext-diff --no-textconv": "allow"}
        },
        "agent": {agent: {"steps": 6, "temperature": 0.2}}
    }


def fixture(project, task, env):
    project.mkdir()
    for filename, content in task["files"].items():
        (project / filename).write_text(content)
    for command in (["init", "-q"], ["add", "."],
                    ["-c", "user.name=Fixture", "-c", "user.email=fixture@example.org", "commit", "-qm", "fixture"]):
        subprocess.run(["git", *command], cwd=project, env=env, check=True)
    for filename, content in task.get("dirty", {}).items():
        (project / filename).write_text(content)


def summarize(events, result):
    for line in events.read_text().splitlines():
        event = json.loads(line)
        part = event.get("part", {})
        if event["type"] == "step_finish":
            result["steps"] += 1
            tokens = part["tokens"]
            context = tokens["input"] + tokens["cache"]["read"]
            result.setdefault("first_input", context)
            result["input"] += context
            result["cache_read"] += tokens["cache"]["read"]
            result["output"] += tokens["output"]
        elif event["type"] == "tool_use":
            state = part["state"]
            result["tools"].append([part["tool"], state["status"]])
            if part["tool"] == "skill" and state["status"] == "completed":
                result["skills"].append(state["input"].get("name"))
        elif event["type"] == "text":
            result["answer"] += part["text"]
        elif event["type"] == "error":
            result["error"] = event["error"]


def trial(args, name):
    final = args.output / name
    if final.exists():
        raise FileExistsError(final)
    folder = args.output / "active"
    folder.mkdir(parents=True)
    home = folder / "home"
    home.mkdir()
    env = {
        "HOME": str(home), "PATH": os.environ["PATH"], "LANG": "C.UTF-8",
        "OPENCODE_DISABLE_MODELS_FETCH": "1", "OPENCODE_DISABLE_AUTOUPDATE": "1",
        "OPENCODE_DISABLE_LSP_DOWNLOAD": "1", "NO_PROXY": "127.0.0.1,localhost"
    }
    project = folder / "project"
    task = TASKS[name]
    fixture(project, task, env)
    agent = "build"
    if args.mode != "plain":
        subprocess.run([args.repo / "dev-env", "--only", "opencode", "--yes"], env=env,
                       stdout=subprocess.DEVNULL, check=True, cwd=project)
        config = home / ".config/opencode/opencode.json"
        agent = json.loads(config.read_text())["default_agent"]
    cmd = [args.cli, "run", "--format", "json", "--title", "Trial", "--model", MODEL]
    if args.mode == "commands":
        command, agent = COMMANDS[name]
        cmd.extend(["--command", command])
    config = settings(agent)
    if args.files_only:
        config["agent"][agent]["permission"] = {"bash": "deny", "skill": "deny", "task": "deny"}
    env["OPENCODE_CONFIG_CONTENT"] = json.dumps(config)
    events = folder / "events.jsonl"
    start = time.monotonic()
    with events.open("w") as stream, (folder / "stderr").open("w") as errors:
        try:
            status = subprocess.run([*cmd, task["prompt"]], cwd=project, env=env, stdout=stream,
                                    stderr=errors, timeout=540).returncode
        except subprocess.TimeoutExpired:
            status = "timeout"
    result = {
        "case": name, "mode": args.mode, "agent": agent, "status": status,
        "seconds": round(time.monotonic() - start, 2), "steps": 0, "tools": [],
        "input": 0, "cache_read": 0, "output": 0, "answer": "", "skills": [],
        "files_only": args.files_only
    }
    summarize(events, result)
    (folder / "summary.json").write_text(json.dumps(result, indent=2))
    folder.rename(final)
    print(json.dumps(result)[:460], flush=True)
    if status or "error" in result or not result["steps"]:
        raise SystemExit(f"Check {final} for a failed trial")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--repo", type=Path, default=HERE.parents[1])
    parser.add_argument("--cli", default="opencode")
    parser.add_argument("--mode", choices=["plain", "default", "commands"], default="default")
    parser.add_argument("--files-only", action="store_true",
                        help="Also disable shell, skill loading and delegation for the trial agent")
    parser.add_argument("--only", nargs="+", choices=TASKS, default=list(TASKS))
    options = parser.parse_args()
    options.repo = options.repo.resolve()
    options.output = options.output.resolve()
    executable = shutil.which(options.cli)
    if not executable:
        parser.error("OpenCode v1 required")
    options.cli = str(Path(executable).absolute())
    for case in options.only:
        trial(options, case)
