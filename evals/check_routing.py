"""Print a blind skill-selection quiz, or score an agent's JSON answer file."""
import argparse
import json
from pathlib import Path

folder = Path(__file__).resolve().parent
cases = json.loads((folder / "routing.json").read_text())
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("answers", nargs="?", type=Path)
args = parser.parse_args()
if args.answers is None:
    print("Choose a skill or 'neither' per request. Return one JSON object mapping id to choice.")
    for entry in sorted((folder.parent / "skills").glob("*/SKILL.md")):
        print(entry.read_text().split("---", 2)[1].strip())
    for case in cases:
        print(case["id"], case["prompt"])
else:
    answers = json.loads(args.answers.read_text())
    correct = 0
    for case in cases:
        actual = answers.get(case["id"])
        passed = case["expected"] == actual
        correct += passed
        print(case["id"], "PASS" if passed else "FAIL", actual, "/", case["expected"])
    print(f"{correct}/{len(cases)}")
    raise SystemExit(0 if correct == len(cases) and set(answers) == {c["id"] for c in cases} else 1)
