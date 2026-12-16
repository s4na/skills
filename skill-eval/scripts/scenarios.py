"""Turn a jpl audit v1 report and public observations into blind questions."""

import argparse
import json
import sys
from pathlib import Path


def text(value):
    if not isinstance(value, str) or not value.strip():
        raise ValueError("Expected a nonempty string")
    return value


def questions(report, facts):
    if type(report["version"]) is not int or report["version"] != 1:
        raise ValueError("Unsupported audit version")
    status = report["status"]
    if status not in ("verified", "counterexample") or report["unspecified"]:
        raise ValueError("Resolve model gaps or review the diagnostic first")
    if status == "counterexample":
        if "loop" in report or not report["steps"]:
            raise ValueError("Review cycles and initial-state violations manually")
        traces = [report]
    else:
        traces = report["traces"]
    if not isinstance(traces, list) or not traces:
        raise ValueError("Expected at least one transition")
    result = []
    seen = set()
    for trace in traces:
        steps = trace["steps"]
        if not isinstance(steps, list) or not steps:
            raise ValueError("Expected a nonempty operation sequence")
        # The last transition and all state values belong to the judge.
        history = tuple(text(step) for step in steps)[:-1]
        if history in seen:
            continue
        seen.add(history)
        events = [text(facts["events"][step]) for step in history]
        result.append({"situation": [text(facts["start"]), *events],
                       "question": text(facts["question"])})
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("report", type=Path)
    parser.add_argument("facts", type=Path)
    args = parser.parse_args()
    try:
        data = questions(json.loads(args.report.read_text(encoding="utf-8")),
                         json.loads(args.facts.read_text(encoding="utf-8")))
    except (OSError, ValueError, KeyError, TypeError) as error:
        sys.exit(f"Cannot generate scenarios: {error}")
    print(json.dumps(data, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
