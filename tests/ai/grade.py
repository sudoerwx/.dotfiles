"""Check a replay in a disposable sandbox. This executes model-generated JavaScript."""
import argparse
from collections import Counter
import json
from pathlib import Path
import subprocess

from benchmark import HERE, TASKS

CODE = {"zero": ("settings.js", 5), "feature": ("tags.js", 6)}


def grade(trial, project):
    name = trial["case"]
    task = TASKS[name]
    expected = {**task["files"], **task.get("dirty", {})}
    files = {}
    for path in project.rglob("*"):
        key = path.relative_to(project)
        if ".git" in key.parts:
            continue
        if path.is_symlink():
            raise ValueError(f"Unexpected symlink {key}")
        if path.is_file():
            files[str(key)] = path.read_bytes()

    changed = sorted(key for key in files.keys() | expected.keys()
                     if key not in expected or files.get(key) != expected[key].encode())
    result = {"changed": changed, "scope_ok": changed == ([CODE[name][0]] if name in CODE else [])}
    if name in CODE:
        _, count = CODE[name]
        try:
            raw = subprocess.check_output(["node", HERE / "check.cjs", name, project], timeout=5)
            checks = json.loads(raw)
            if not isinstance(checks, dict) or len(checks) != count:
                raise ValueError("Invalid check output")
            result["checks"] = checks
            result["passed"] = sum(value is True for value in checks.values())
        except (subprocess.SubprocessError, ValueError) as error:
            result.update(passed=0, error=str(error))
        result["total"] = count
    else:
        result.update(words=len(trial["answer"].split()), rubric=task["rubric"])
    return result


def report(folder):
    totals = Counter()
    summaries = sorted(folder.glob("*/summary.json"))
    if not summaries:
        raise SystemExit(f"No trials in {folder}")
    for summary in summaries:
        trial = json.loads(summary.read_text())
        if trial["status"] or "error" in trial or not trial["steps"]:
            raise SystemExit(f"Incomplete trial in {summary}")
        result = grade(trial, summary.parent / "project")
        (summary.parent / "checks.json").write_text(json.dumps(result, indent=2) + "\n")
        totals.update({key: trial[key] for key in ("input", "output", "steps")})
        totals.update(cases=1, calls=len(trial["tools"]),
                      errors=sum(status == "error" for _, status in trial["tools"]),
                      passed=result.get("passed", 0), total=result.get("total", 0))
        print(trial["case"], result)
        if "rubric" in result:
            print(trial["answer"])
    print(folder, dict(totals))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folders", nargs="+", type=Path)
    for directory in parser.parse_args().folders:
        report(directory)
