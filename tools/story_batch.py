#!/usr/bin/env python3
"""Checks and writes the stories behind rumors and scandals (Claims tab) and the dinner and district tour answers (Event Options tab): the voice
review of 2026-12-29. Rules: design/VOICE_AND_TONE_GUIDE.md 2B. The batch files are in design/review/voice_hosted/.

    python3 tools/story_batch.py show TC1 TC40   the options from one ID to another, with what they please and what was there before
    python3 tools/story_batch.py check FILE      what the guide would question
    python3 tools/story_batch.py apply FILE      writes the texts into the workbook (run the exporter afterwards)
    python3 tools/story_batch.py left            claims and options no batch file has covered yet

A batch file: a line "## R01", then "S: story" for a claim, or "F: what happens" and "K: promise kept" for an option.
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools" / "workbook"))
FOLDER = ROOT / "design" / "review" / "voice_hosted"
CAMERON = {"R21", "S22"}   # approved in his marked pilot (2026-12-29): never rewritten
LENGTH = {"S": (55, 85), "F": (28, 55), "K": (42, 80)}
WHERE = {"S": ("Claims", "J"), "F": ("Event Options", "G"), "K": ("Event Options", "I")}
SLOTS = {"player", "accuser", "accuser_title", "group", "accuser_full", "outlet", "colleague", "they", "their", "them", "They", "Their", "Them"}
HABITS = {"gendered": r"\b(he|she|his|him|her|hers|himself|herself|man|men|woman|women|wife|husband|mother|father|son|daughter|grandmother|grandfather)\b",
          "stock word": r"\b(quite|rather|eleven|turns out|as if|one (can|could|has to|must)|a good (deal|many))\b", "game word": r"\b(levels?|(?<!Sapporo )stages?|your turn|gaffe|threshold)\b",
          "Cameron's word": r"\barcade|\bthe state\b|¥|base town|\bhealth cover|\bcount(y|ies)\b", "invited guest who may not be there": r"guest from the", "your staff": r"\byour (staff|assistant)\b",
          "no straight quote": r"[“”‘’]"}


def load(name):
    return json.loads((ROOT / "data" / f"{name}.json").read_text(encoding="utf-8"))


CLAIMS = {c["claim_id"]: c for c in load("claims")}
OPTIONS = {o["option_id"]: o for o in load("event_options")}
TOPICS = {t.get("topic_id"): t for t in load("topics")}


def read(path):
    batch, key = [], ""
    for line in pathlib.Path(path).read_text(encoding="utf-8").splitlines():
        if line.startswith("## "):
            key = line[3:].split()[0]
            if key not in CLAIMS and key not in OPTIONS or key in CAMERON:
                sys.exit(f"not an ID to write to: {key}")
        elif match := re.match(r"([SFK]): (.+)", line):
            batch.append((key, match[1], match[2].strip()))
        elif line.strip():
            sys.exit(f"cannot read: {line[:80]}")
    return batch


def show(first, last):
    ids = list(OPTIONS)
    for key in ids[ids.index(first):ids.index(last) + 1]:
        o = OPTIONS[key]
        topic = TOPICS.get(o["topic"], {})
        print(f"## {key} {o['choice_text']}" + (f" [{o['topic']} {topic.get('bill_name') or topic.get('name') or ''}]" if o["topic"] else "") + f" <{', '.join(o['tags'] or [])}>")
        print(f" F {o['flavor']}")
        if o["promise_kept_text"]:
            print(f" K {o['promise_kept_text']}")


def check(batch):
    for key, part, text in batch:
        n, (low, high) = len(text.split()), LENGTH[part]
        if not low <= n <= high:
            print(f"{key} {part}: {n} words")
        for name, pattern in HABITS.items():
            if hit := re.search(pattern, text, re.I):
                print(f"{key} {part}: {name}: ...{text[max(0, hit.start() - 30):hit.end() + 20]}...")
        for slot in set(re.findall(r"\{(\w+)\}", text)) - (SLOTS if part == "S" else set()):
            print(f"{key} {part}: {{{slot}}} is not filled here")
        if part == "S" and CLAIMS[key]["target"] == "Colleague" and "{colleague}" not in text:
            print(f"{key} S: does not name the colleague")
        if part == "K" and not OPTIONS[key]["promise_kept_text"]:
            print(f"{key} K: this answer is no promise")
    lengths = sorted(len(t.split()) for _, _, t in batch)
    print(f"{len(batch)} texts, median {lengths[len(lengths) // 2]} words")


def apply(batch):
    from wbx import WB
    book = WB(str(ROOT / "design" / "Game_Workbook.xlsx"))
    rows = {"Claims": {c.get("A"): r for r, c in book.rows("Claims").items()}, "Event Options": {c.get("D"): r for r, c in book.rows("Event Options").items()}}
    for key, part, text in batch:
        tab, column = WHERE[part]
        book.set_cell(tab, rows[tab][key], column, text)
    book.save()
    print(f"{len(batch)} cells written")


if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) > 1 else ""
    if what == "show":
        show(sys.argv[2], sys.argv[3])
    elif what in ("check", "apply"):
        globals()[what](read(sys.argv[2]))
    elif what == "left":
        done = {(k, p) for f in FOLDER.glob("*.txt") for k, p, _ in read(f)}
        need = {(k, "S") for k in CLAIMS if k not in CAMERON} | {(k, "F") for k in OPTIONS} | {(k, "K") for k, o in OPTIONS.items() if o["promise_kept_text"]}
        print(f"{len(done & need)} done, {len(need - done)} left: {sorted(need - done)[:12]}")
    else:
        sys.exit(__doc__)
