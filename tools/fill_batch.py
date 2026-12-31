#!/usr/bin/env python3
"""Adds new debate lines for bills whose pools run short (`tools/cue_coverage.py --pct 85 --parts-pct 75 --runs 200 --list` names them).
Rules: design/VOICE_AND_TONE_GUIDE.md 2A. A blank Side may be said by anyone, for or against, so those lines ask or explain and take no side.

    python3 tools/fill_batch.py check design/review/voice_debate/fill_2026-12-31.txt    what the guide would question
    python3 tools/fill_batch.py apply design/review/voice_debate/fill_2026-12-31.txt    writes them into the workbook (run the exporter afterwards)

A batch file has "# BI61", then one line each: "Emo/attack: text", with "/F" or "/A" after the move for a line only that side says.
"""
import collections
import difflib
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "tools" / "workbook"))
from stock_batch import HABITS  # noqa: E402

SUITS = {"Ear": "Earnest", "Emo": "Emotional", "App": "Appeal", "Dat": "Data Driven", "Div": "Divisive", "Dup": "Duplicitous"}
SIDES = {"": "", "F": "For", "A": "Against"}


def read(path):
    out, bill = [], ""
    for line in pathlib.Path(path).read_text(encoding="utf-8").splitlines():
        if line.startswith("# "):
            bill = line[2:].strip()
        elif line.strip():
            label, text = line.split(": ", 1)
            suit, verb, side = (label.split("/") + [""])[:3]
            out.append((bill, SUITS[suit], verb, SIDES[side], text.strip()))
    return out


def check(lines):
    said = collections.defaultdict(list)   # the bill's lines so far: a line is compared with its own bill's
    for name in ("opponent_cues", "player_cues"):
        for row in json.loads((ROOT / "data" / f"{name}.json").read_text(encoding="utf-8")):
            for bill in row.get("bill_ids") or []:
                said[bill] += [str(row[f"cue_{i}"]) for i in range(1, 6) if row.get(f"cue_{i}")]
    new = [x[4] for x in lines]
    for i, (bill, suit, verb, side, text) in enumerate(lines):
        for habit, pattern in HABITS.items():
            if re.search(pattern, text, re.I):
                print(f"{bill} {suit} {verb}: {habit}: {text}")
        if ("!" in text) != (suit == "Emotional"):
            print(f"{bill} {suit} {verb}: exclamation mark: {text}")
        if not 4 <= len(text.split()) <= 32:
            print(f"{bill} {suit} {verb}: {len(text.split())} words: {text}")
        near = difflib.SequenceMatcher(None, "", text)
        for other in new[:i] + said[bill]:
            near.set_seq1(other)
            if near.real_quick_ratio() >= 0.75 and near.quick_ratio() >= 0.75 and near.ratio() >= 0.75:
                print(f"{bill} {suit} {verb}: close to: {text} || {other}")
    print(len(lines), "lines;", sum("?" in x for x in new), "ask a question")


def apply(lines):
    import wbx
    book = wbx.WB(str(ROOT / "design" / "Game_Workbook.xlsx"))
    ids = [int(row["A"][2:]) for row in book.rows("Opponent Cues").values() if re.fullmatch(r"OC\d+", str(row.get("A", "")))]
    pools = collections.OrderedDict()
    for bill, suit, verb, side, text in lines:
        pools.setdefault((bill, suit, verb), []).append((side, text))
    rows, number = [], max(ids)
    for (bill, suit, verb), said in pools.items():
        for start in range(0, len(said), 5):
            number += 1
            row = {"A": f"OC{number}", "B": suit, "C": verb, "K": bill}
            for i, (side, text) in enumerate(said[start:start + 5]):
                row["EFGHI"[i]] = text
                if side:
                    row["MNOPQ"[i]] = side
            rows.append(row)
    book.append_rows("Opponent Cues", rows)
    book.save()
    print(len(rows), "rows")


if __name__ == "__main__":
    batch = read(sys.argv[2])
    check(batch) if sys.argv[1] == "check" else apply(batch)
