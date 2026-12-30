#!/usr/bin/env python3
"""Replaces the stiffest stock debate lines of BI01 to BI50 (lines built on one skeleton for all fifty bills). The voice review of 2026-12-30.
Rules: design/VOICE_AND_TONE_GUIDE.md 2A. The batch files are in design/review/voice_debate/.

    python3 tools/stock_batch.py check    what the guide would question
    python3 tools/stock_batch.py apply    writes the lines into the workbook (run the exporter afterwards) and keeps map.json

A batch file has "# BI11" and then one line for each label ("Sa: text"). A label stands for the old sentence that it replaces: OLD below finds
the cell by that sentence the first time, and map.json remembers it. "=" keeps a cell. A label with no such sentence in its bill is not used.
"""
import collections
import difflib
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools" / "workbook"))
FOLDER = ROOT / "design" / "review" / "voice_debate"
MAP = FOLDER / "map.json"
PLAYER = {"a": r"^Friends, we all want what is best", "d": r"^Three (numbers|figures) ", "v": r"^(Half measures are|A rushed vote is for)",
          "e": r"^If we turn away from", "1": r"could say I lean a little", "2": r"over tea may differ", "3": r"^Every proposal has its quiet"}
OPPONENT = {"pl": r"^Try a plainer answer", "ki": r"^Try a kinder answer", "si": r"^Say it simply, or not", "no": r"^That will not sit well",
            "tr": r"^That is a trap", "nt": r"^Not that way on", "dr": r"^Draw the line between", "he": r"^One hears that",
            "fu": r"^Funny how your tune", "pr": r"^Is that a promise", "qu": r"quite as stated"}
HABITS = {"gendered": r"\b(he|she|his|him|her|hers|himself|herself|mother|father|son|daughter)\b", "ellipsis": r"\.\.\.|…",
          "game word": r"\b(levels?|stages?|your turn|gaffe|threshold|energy)\b", "'still'": r"\bstill\b",
          "Cameron's word": r"\barcade|\bthe state\b|¥|base town|\bcount(y|ies)\b|\bdiet\b|\bthe house\b|\bhealth cover",
          "party name": r"\b(FP|KJT|CI|Frontier Party|Keizaijiyuutou|Butsutou|Heritage Party|Creative Initiative)\b"}


def load(name):
    return json.loads((ROOT / "data" / f"{name}.json").read_text(encoding="utf-8"))


def read():
    lines, bill = {}, ""
    for path in sorted(FOLDER.glob("stock_*.txt")):
        for line in path.read_text(encoding="utf-8").splitlines():
            if line.startswith("# "):
                bill = line[2:].strip()
            elif line.strip():
                label, text = line.split(": ", 1) if ": " in line else sys.exit(f"cannot read: {line}")
                if (bill, label) in lines:
                    sys.exit(f"repeated: {bill} {label}")
                lines[(bill, label)] = text.strip()
    return lines


def places():
    """(bill, label) to (tab, cue ID, cue number), found by the old sentence once and then remembered."""
    if MAP.exists():
        return {tuple(k.split(".")): v for k, v in json.loads(MAP.read_text()).items()}
    found = collections.defaultdict(list)
    for tab, name, labels in (("Player Cues", "player_cues", PLAYER), ("Opponent Cues", "opponent_cues", OPPONENT)):
        for row in load(name):
            bills = row.get("bill_ids") or []
            if len(bills) != 1 or not "BI01" <= bills[0] <= "BI50":
                continue
            side = {"Support": "S", "Oppose": "O"}.get(row.get("stance"), "?") if tab == "Player Cues" else ""
            for n in range(1, 6):
                for label, pattern in labels.items():
                    if re.search(pattern, row[f"cue_{n}"] or ""):
                        found[(bills[0], side + label)].append([tab, row["cue_id"], n])
    double = {k: v for k, v in found.items() if len(v) > 1}
    if double:
        sys.exit(f"one label, several cells: {list(double.items())[:5]} ({len(double)})")
    return {k: v[0] for k, v in found.items()}


def check(lines, where):
    count, emotional, seen = 0, {"Se", "Oe", "ki"}, []
    for (bill, label), text in lines.items():
        used = (bill, label) in where
        if not used or text == "=":
            continue
        notes = [n for n, p in HABITS.items() if re.search(p, text, re.I if n != "party name" else 0)]
        words = len(text.split())
        notes += [f"{words} words"] * (not 6 <= words <= 30)
        notes += ["exclamation mark"] * (text.endswith("!") != (label in emotional) or ("!" in text and label not in emotional))
        for key, other in seen:
            if key[1] == label or text == other:
                if text == other or difflib.SequenceMatcher(None, text, other).ratio() > 0.72:
                    notes.append(f"close to {'.'.join(key)}")
        seen.append(((bill, label), text))
        for note in notes:
            print(f"{bill}.{label} [{note}] {text}")
            count += 1
    texts = [t for _, t in seen]
    print(f"{len(texts)} lines used; {sum('?' in t or t.endswith('!') and re.match(r'(How|Why|What|Who)', t) is not None for t in texts)} ask; {count} notes")
    for k, n in collections.Counter(" ".join(t.split()[:4]) for t in texts).most_common(12):
        print(f"   {n:3} x {k}")
    for key in where:
        if key not in lines:
            print("no line for", key)


def main(argv):
    lines, where = read(), places()
    if argv[1:] == ["check"]:
        return check(lines, where)
    if argv[1:] != ["apply"]:
        sys.exit(__doc__)
    import wbx
    MAP.write_text(json.dumps({".".join(k): v for k, v in sorted(where.items())}, indent=0) + "\n", encoding="utf-8")
    book = wbx.WB(str(ROOT / "design" / "Game_Workbook.xlsx"))
    done = 0
    for tab in ("Player Cues", "Opponent Cues"):
        rows = book.rows(tab)
        head = next(r for r in sorted(rows) if any(str(v).strip().lower() == "cue id" for v in rows[r].values()))
        column = {str(v).strip().lower(): c for c, v in rows[head].items()}
        ids = {rows[r].get(column["cue id"]): r for r in rows if r > head}
        cells = [(ids[cue], column[f"cue {n}"], lines[key]) for key, (t, cue, n) in where.items() if t == tab and lines[key] != "="]
        cells = [c for c in cells if rows[c[0]].get(c[1]) != c[2]]
        book.set_cells(tab, cells)
        done += len(cells)
    book.save()
    print(f"{done} cells written")


if __name__ == "__main__":
    main(sys.argv)
