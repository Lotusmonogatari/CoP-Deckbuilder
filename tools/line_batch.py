#!/usr/bin/env python3
"""Shows, checks and writes short lines: the news strip (TK), hallway lines (VL), places (VN) and milestones (VM). The voice review of 2026-12-30.
Rules: design/VOICE_AND_TONE_GUIDE.md 2B. The batch files are in design/review/voice_lines/.

    python3 tools/line_batch.py show TK239 TK290   the lines from one ID to another, under the law, topic or place they belong to
    python3 tools/line_batch.py check FILE ...     what the guide would question
    python3 tools/line_batch.py apply FILE ...     writes the lines into the workbook (run the exporter afterwards)
    python3 tools/line_batch.py left TK            how many lines of a kind no batch file has covered yet

A batch file has one line for each text: "TK239: text", or "TK239: =" for a line read and kept. The outlet at the end of a news line
(" - Sapporo Daily ☼") is left out of the file and put back by the tool.
"""
import functools
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools" / "workbook"))
FOLDER = ROOT / "design" / "review" / "voice_lines"
# kind: file, ID field, text field, tab, ID column, text column, length in words
KINDS = {"TK": ("office_ticker", "ticker_id", "text_en", "Office Ticker", "A", "F", (12, 40)),
         "VL": ("venue_lines", "line_id", "text", "Venue Lines", "A", "E", (5, 40)),
         "VN": ("venues", "venue_id", "blurb", "Venues", "A", "I", (6, 30)),
         "VM": ("venue_milestones", "milestone_id", "result_text", "Venue Milestones", "B", "E", (8, 35))}
HABITS = {"gendered": r"\b(he|she|his|him|her|hers|himself|herself|mother|father|son|daughter|grandmother|grandfather)\b",
          "game word": r"\b(levels?|your turn|gaffe|threshold)\b",
          "Cameron's word": r"\barcade|\bthe state\b|¥|base town|\bhealth cover|\bcount(y|ies)\b|\bdiet\b|this house|\bthe house\b",
          "someone": r"\b(someone|somebody|nobody|no one)\b", "wink": r"\b(as if|turns out|quite|rather|politely|gently|famously)\b",
          "aside": r", (and|but|which) (has|is|was) (never|not|still|the only)\b"}


@functools.lru_cache(maxsize=None)
def load(name):
    return json.loads((ROOT / "data" / f"{name}.json").read_text(encoding="utf-8"))


ROWS = {k: {r[f[1]]: r for r in load(f[0])} for k, f in KINDS.items()}


def text_of(key):
    return ROWS[key[:2]][key][KINDS[key[:2]][2]]


def outlet(text):
    return (re.search(r" - [^-]*☼$", text) or [""])[0]


def about(key):
    row, kind = ROWS[key[:2]][key], key[:2]
    if kind == "VM":
        acts = {a["activity_id"]: a["name"] for a in load("venue_activities")}
        return f"{row['venue_id']} {acts.get(row['activity_id'])}, visit {row['count']}"
    if kind == "VN":
        return row["zone"]
    facts = {b["bill_id"]: f"{b['bill_name']}: {b['bill_description']} Gains: {b['who_gains']}. Pays: {b['who_pays']}. Risk: {b['main_risk']}" for b in load("floor_votes").values()}
    facts |= {t["topic_id"]: f"{t['name']}: {t['description']} For: {t['case_for']} Against: {t['case_against']}" for t in load("topics")}
    target = str(row["condition_target"] or "")
    where = f" ({row['pool']}, {row['speaker'] or 'nobody named'}{', after ' + str(row['after_law']) if row['after_law'] else ''})" if kind == "VL" else ""
    return " ".join(str(x) for x in (row["condition_type"], target, facts.get(target, ""), row["condition_op"] or "", row["condition_value"] or "") if x) + where


def read(paths):
    batch = {}
    for path in paths:
        for line in pathlib.Path(path).read_text(encoding="utf-8").splitlines():
            if not line.strip() or line.startswith("#"):
                continue
            match = re.match(r"((?:TK|VL|VN|VM)\d+): (.+)$", line)
            if not match or match[1] not in ROWS[match[1][:2]] or match[1] in batch:
                sys.exit(f"cannot read, or an ID that is unknown or repeated: {line[:80]}")
            batch[match[1]] = match[2].strip()
    return batch


def show(first, last):
    ids, before, known = list(ROWS[first[:2]]), None, set()
    low, high = int(first[2:]), int(last[2:])
    for key in (k for k in ids if low <= int(k[2:]) <= high):
        row = ROWS[key[:2]][key]
        if (now := about(key)) != before:   # the facts of a law or topic are printed once
            target = row.get("condition_target")
            print("# " + (f"{target} {row['condition_op'] or ''}" if target in known else now))
            before = now
            known.add(target or "-")
        print(f"{key}: {text_of(key)}")


def check(batch):
    seen = {}
    for key, text in batch.items():
        if text == "=":
            continue
        low, high = KINDS[key[:2]][6]
        if not low <= len(text.split()) <= high:
            print(f"{key}: {len(text.split())} words")
        for name, pattern in HABITS.items():
            if hit := re.search(pattern, text, re.I):
                print(f"{key}: {name}: ...{text[max(0, hit.start() - 30):hit.end() + 20]}...")
        if "☼" in text:
            print(f"{key}: the outlet is put back by the tool")
        if set(re.findall(r"\{\w+\}", text)) - set(re.findall(r"\{\w+\}", text_of(key))):
            print(f"{key}: a chip that the old line does not have")
        opening = " ".join(text.lower().split()[:5])
        seen.setdefault(opening, []).append(key)
    for opening, keys in seen.items():
        if len(keys) > 2:
            print(f"the same opening {len(keys)} times: '{opening}' {keys[:6]}")
    kept = sum(t == "=" for t in batch.values())
    print(f"{len(batch)} lines, {kept} kept as they are")


def apply(batch):
    from wbx import WB
    book, rows, count = WB(str(ROOT / "design" / "Game_Workbook.xlsx")), {}, 0
    for key, text in batch.items():
        _, _, _, tab, id_column, column, _ = KINDS[key[:2]]
        if tab not in rows:
            rows[tab] = {c.get(id_column): r for r, c in book.rows(tab).items()}
        new = text + (outlet(text_of(key)) if key[:2] == "TK" else "")
        if text != "=" and new != text_of(key):
            book.set_cell(tab, rows[tab][key], column, new)
            count += 1
    book.save()
    print(f"{count} cells written")


if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) > 1 else ""
    if what == "show":
        show(sys.argv[2], sys.argv[3])
    elif what in ("check", "apply"):
        globals()[what](read(sys.argv[2:]))
    elif what == "left":
        done = read(FOLDER.glob("*.txt"))
        need = [k for k in ROWS[sys.argv[2]] if k not in done]
        print(f"{len(need)} left: {need[:12]}")
    else:
        sys.exit(__doc__)
