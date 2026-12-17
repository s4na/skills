"""Turn jpl explore paths and public observations into blind questions."""

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path


def text(value):
    if not isinstance(value, str) or not value.strip():
        raise ValueError("Expected a nonempty string")
    return value


def explore(root, model, counterexample):
    revision = (Path(__file__).resolve().parents[1] / "japanese2lean.rev").read_text().strip()
    head = subprocess.check_output(["git", "-C", root, "rev-parse", "HEAD"], text=True)
    if head.strip() != revision:
        raise ValueError(f"Expected japanese2lean revision {revision}")
    source = model.read_text(encoding="utf-8")
    if "@unspecified" in source:
        raise ValueError("Resolve unspecified assumptions first")
    if any("→" in line.split("#", 1)[0] for line in source.splitlines()):
        raise ValueError("Reserve arrows for path separators")
    run = subprocess.run([root.resolve() / "bin/jpl", "explore", model],
                         capture_output=True, text=True, encoding="utf-8")
    sys.stderr.write(run.stderr)
    if not counterexample:
        if run.returncode != 0:
            raise ValueError("Expected a verified model")
        return json.loads(run.stdout)

    # Only finite state violations include a state vector. Loops need manual review.
    match = re.fullmatch(
        r"反例あり　[0-9]+行目 [^\n]+\n初期 → ([^\n]+)　状態 \[-?\d+(?:, -?\d+)*\]\n?",
        run.stderr,
    )
    if run.returncode != 1 or not match:
        raise ValueError("Expected a finite counterexample with at least one step")
    return [{"steps": match[1].split(" → ")}]


def questions(traces, facts):
    if not isinstance(traces, list) or not traces:
        raise ValueError("Expected at least one transition")
    result = []
    seen = set()
    for trace in traces:
        steps = trace["steps"]
        if not isinstance(steps, list) or not steps:
            raise ValueError("Expected a nonempty operation sequence")
        # The last transition and all state values belong to the judge.
        if any("→" in text(step) for step in steps):
            raise ValueError("Use operation names without arrows")
        history = tuple(steps[:-1])
        if history in seen:
            continue
        seen.add(history)
        events = [text(facts["events"][step]) for step in history]
        result.append({"situation": [text(facts["start"]), *events],
                       "question": text(facts["question"])})
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--counterexample", action="store_true")
    parser.add_argument("root", type=Path, help="Trusted japanese2lean build directory")
    parser.add_argument("model", type=Path)
    parser.add_argument("facts", type=Path)
    args = parser.parse_args()
    try:
        traces = explore(args.root, args.model, args.counterexample)
        data = questions(traces, json.loads(args.facts.read_text(encoding="utf-8")))
    except (subprocess.CalledProcessError, OSError, ValueError, KeyError, TypeError) as error:
        sys.exit(f"Cannot generate scenarios: {error}")
    print(json.dumps(data, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
