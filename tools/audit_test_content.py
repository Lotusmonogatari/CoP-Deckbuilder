#!/usr/bin/env python3
"""Finds tests that type workbook content instead of reading it (Cameron, 2026-11-29: the code and its tests pull from the workbook so the
workbook can change freely).

It collects the workbook's English strings and names from data/*.json, then lists every string literal in tests/ that equals one of them.
Most hits are short words the code itself uses as keys ("Reputation", "Oppose", "Capitol"); the ones to fix are sentence-like (three words
or more) and come from the Text tab: a test should say Text.say("key"), or check that the key has wording, never type the sentence.

    python3 tools/audit_test_content.py            # a summary and the sentence-like Text hits
    python3 tools/audit_test_content.py --all      # every hit
"""
import collections
import glob
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def workbook_strings() -> dict:
    found = {}

    def add(value, source):
        if isinstance(value, str) and 5 <= len(value) <= 120 and not value.isdigit():
            found.setdefault(value.strip(), source)

    for row in json.loads((ROOT / "data/strings.json").read_text(encoding="utf-8")):
        add(row["english"], "Text:" + row["key"])
    for name, keys in (("opponents", ["name", "title"]), ("visitors", ["name_en", "title"]), ("shop", ["name"]), ("staff", ["name"]),
                       ("events", ["title"]), ("levels", ["name_en"]), ("stages", ["name_en"]), ("boosters", ["name_en"]),
                       ("cards", ["name_en"]), ("modifiers", ["name_en"]), ("area_characters", ["name", "title"]),
                       ("campaign_staff", ["name"]), ("floor_votes", ["name_en"])):
        path = ROOT / f"data/{name}.json"
        if path.exists():
            for row in json.loads(path.read_text(encoding="utf-8")):
                if not isinstance(row, dict):
                    continue   # a hand-written file's _README entry
                for key in keys:
                    add(row.get(key), f"{name}.{key}")
    return found


def main() -> None:
    show_all = "--all" in sys.argv
    known = workbook_strings()
    literal = re.compile(r'"((?:[^"\\\n]|\\.)*)"')
    hits = collections.defaultdict(list)
    for path in glob.glob(str(ROOT / "tests/**/*.gd"), recursive=True):
        rel = str(Path(path).relative_to(ROOT))
        for number, line in enumerate(open(path, encoding="utf-8"), 1):
            if line.lstrip().startswith("#"):
                continue
            for text in literal.findall(line):
                if text.strip() in known and (" " in text.strip() or text[:1].isupper()):
                    hits[rel].append((number, text, known[text.strip()]))
    total = sum(len(v) for v in hits.values())
    sentences = [(f, n, t, s) for f, v in hits.items() for n, t, s in v if len(t.split()) >= 3 and s.startswith("Text:") and "{" not in t]
    print(f"{total} typed workbook strings in {len(hits)} test files; {len(sentences)} are sentence-like Text rows (these should read the workbook).")
    for f, n, t, s in (sentences if not show_all else [(f, n, t, s) for f, v in hits.items() for n, t, s in v]):
        print(f"  {f}:{n}  {t[:70]!r}  <- {s}")


if __name__ == "__main__":
    main()
