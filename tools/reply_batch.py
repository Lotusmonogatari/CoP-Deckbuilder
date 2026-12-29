#!/usr/bin/env python3
"""Reviews and rewrites the visitors' replies in Office Hours, in batches (the voice review, 2026-12-29). Rules: design/VOICE_AND_TONE_GUIDE.md 2B.

    python3 tools/reply_batch.py show 3          batch 3 (50 questions, one visitor after another) with choices, effects, and costs
    python3 tools/reply_batch.py check FILE      what the guide would question in a batch file
    python3 tools/reply_batch.py apply FILE      writes the texts into the workbook (run the exporter afterwards)
    python3 tools/reply_batch.py left            how many questions no batch file has covered yet

A batch file: a line "## VQ38", then "A: new reply" to "D: new reply", "P A: new text for a kept promise". What is not listed stays as it is.
"""
import collections
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools" / "workbook"))
FOLDER = ROOT / "design" / "review" / "voice_replies"
SIZE = 50
CAMERON = {"VQ309", "VQ475"}   # his marked pilot (2026-12-29): never rewritten
REPLY = {"A": "Q", "B": "R", "C": "S", "D": "T"}      # workbook columns
KEPT = {"A": "AC", "B": "AD", "C": "AE", "D": "AF"}


def load(name):
    return json.loads((ROOT / "data" / f"{name}.json").read_text(encoding="utf-8"))


QUESTIONS = {q["question_id"]: q for q in load("visitor_questions")}
WHO = {}
for table, key, name in (("area_characters", "character_id", "name"), ("opponents", "opp_id", "name"), ("visitors", "visitor_id", "name_en")):
    WHO.update({r[key]: f"{r.get(name)}, {r.get('title') or r.get('role') or ''}" for r in load(table)})
ORDER = sorted((q for q in QUESTIONS if q not in CAMERON), key=lambda q: (QUESTIONS[q]["visitor_ids"][0], int(q[2:])))


def show(number):
    last = ""
    for qid in ORDER[(number - 1) * SIZE:number * SIZE]:
        q = QUESTIONS[qid]
        if q["visitor_ids"][0] != last:
            last = q["visitor_ids"][0]
            print(f"\n=== {' / '.join(WHO.get(v, v) for v in q['visitor_ids'])}")
        print(f"## {qid} {q['question_text']}" + (f" [{'; '.join(q['bill_ids'])}]" if q["bill_ids"] else ""))
        for letter in "ABCD":
            low = letter.lower()
            moves = " ".join(f"{e['target'].replace('BO', '')}{e['delta']:+d}" if isinstance(e["delta"], int) else e["target"] for e in q["effects_" + low] or [])
            owed = " ".join(str(c.get("item") or "") + c["kind"] + str(c.get("amount") or "") for c in q["commitment_" + low] or [] if c["kind"] != "followup")
            print(f" {letter} {q['choice_' + low]} => {q['response_' + low]} <{moves}{'; ' + owed if owed else ''}>")
            if q["promise_kept_text_" + low]:
                print(f"   KEPT: {q['promise_kept_text_' + low]}")


def read(path):
    batch, qid = [], ""
    for line in pathlib.Path(path).read_text(encoding="utf-8").splitlines():
        if line.startswith("## "):
            qid = line[3:].split()[0]
        elif match := re.match(r"(P [A-D]|[A-D]): (.+)", line):
            batch.append((qid, match[1], match[2].strip()))
        elif line.strip():
            sys.exit(f"cannot read: {line[:80]}")
    return batch


HABITS = {"gendered": r"\b(he|she|his|him|her|hers|himself|herself|man|men|woman|women|wife|husband|mother|father|son|daughter|grandmother|grandfather)\b",
          "stock word": r"\b(quite|rather|eleven|turns out|as if|one (can|could|has to|must)|a good (deal|many))\b", "game word": r"\b(levels?|(?<!Sapporo )stages?|your turn|gaffe|threshold)\b",
          "Cameron's word": r"\barcade|\bthe state\b|¥|base town|\bhealth cover", "chip": r"\{", "no straight quote": r"[“”‘’]"}


def check(batch):
    words = [len(text.split()) for _, part, text in batch if not part.startswith("P")]
    for qid, part, text in batch:
        q, n, low = QUESTIONS[qid], len(text.split()), part[-1].lower()
        bounds = (40, 74) if part.startswith("P") else (14, 42)
        if not bounds[0] <= n <= bounds[1]:
            print(f"{qid} {part}: {n} words")
        for name, pattern in HABITS.items():
            if hit := re.search(pattern, text, re.I):
                print(f"{qid} {part}: {name}: ...{text[max(0, hit.start() - 30):hit.end() + 20]}...")
        if not part.startswith("P"):
            said = re.findall(r"[a-z']+", str(q["choice_" + low]).lower())
            reply = " ".join(re.findall(r"[a-z']+", text.lower())[:14])
            if any(" ".join(said[i:i + 5]) in reply for i in range(max(0, len(said) - 4))):
                print(f"{qid} {part}: repeats the choice: {text[:70]}")
        elif not q["promise_kept_text_" + low]:
            print(f"{qid} {part}: has no kept promise")
    openers = collections.Counter(" ".join(text.split()[:2]) for _, part, text in batch if not part.startswith("P"))
    print("openers:", ", ".join(f"{k} {n}" for k, n in openers.most_common(8) if n > 3))
    print(f"{len(words)} replies, median {sorted(words)[len(words) // 2]} words, {len(batch) - len(words)} kept promises")


def apply(batch):
    from wbx import WB
    book = WB(str(ROOT / "design" / "Game_Workbook.xlsx"))
    rows = {r["A"]: n for n, r in book.rows("Visitor Questions").items() if r.get("A")}
    book.set_cells("Visitor Questions", [(rows[qid], (KEPT if part.startswith("P") else REPLY)[part[-1]], text) for qid, part, text in batch])
    book.save()
    print(len(batch), "cells written")


if __name__ == "__main__":
    task, args = sys.argv[1], sys.argv[2:]
    if task == "show":
        show(int(args[0]))
    elif task == "left":
        done = {qid for path in FOLDER.glob("*.txt") for qid, _, _ in read(path)}
        print(len(done), "questions done,", len(set(ORDER) - done), "left,", -(-len(ORDER) // SIZE), "batches")
    else:
        {"check": check, "apply": apply}[task](read(args[0]))
