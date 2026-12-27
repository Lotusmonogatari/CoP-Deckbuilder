"""Cameron's rulings of 2026-12-26: the reserves topic (TP114) is now "at least half in yen", and the semiconductor plant of TP35 is a
"fabricator". Rewrites the rows that home_topics_2026-12-26.py made, found by topic, side, suit and verb. Run once."""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
for part in ("tools/topic_specs", "tools/workbook"):
    sys.path.insert(0, os.path.join(ROOT, part))
from home_reserves import SPEC as s  # noqa: E402
from wbx import WB  # noqa: E402

book = WB(os.path.join(ROOT, "design", "Game_Workbook.xlsx"))
T, changes = s["topic"], {}


def put(tab, row, col, value):
    changes.setdefault(tab, []).append((row, col, value))


# ---- TP114
topic = book.find_row("Topics", T)
for col, value in zip("BCDEFGHI", (s["topic_name"], s["description"], s["room"], s["sides"], s["case_for"], s["case_against"], s["gains"], s["pays"])):
    put("Topics", topic, col, value)
for col, value in zip("JKLMNO", s["positions"]):
    put("Topics", topic, col, value)
put("Topics", topic, "P", "Party positions by Cameron, 2026-12-26. The organizations are still a guess; he will review them")
level = book.find_row("Levels", s["level"])
put("Levels", level, "B", s["level_name"])
put("Levels", level, "BK", s["purpose"])
stage_ids = [book.rows("Levels")[level][c] for c in "IJK"]
for sid, stage in zip(stage_ids, s["stages"]):
    put("Stages", book.find_row("Stages", sid), "B", stage["name"])
    rows = [n for n, v in book.rows("Stage Questions").items() if v.get("B") == sid]
    assert len(rows) == len(stage["questions"]), sid
    for n, question in zip(rows, stage["questions"]):
        put("Stage Questions", n, "C", question[0])
last = book.find_row("Stages", stage_ids[-1])
put("Stages", last, "BF", s["effects"][0])
put("Stages", last, "BG", s["effects"][1])
seen = 0
for n, v in book.rows("Player Cues").items():
    if v.get("J") == T:
        for col, line in zip("EFG", s["player"][v["B"]][v["C"]][0 if v["K"] == "Support" else 1]):
            put("Player Cues", n, col, line)
            seen += 1
for n, v in book.rows("Opponent Cues").items():
    if v.get("K") != T:
        continue
    if v.get("D"):
        side, *lines = s["party"][v["D"]]
        put("Opponent Cues", n, "M", side)
        put("Opponent Cues", n, "E", lines[("attack", "gain", "block").index(v["C"])])
        seen += 1
    elif v.get("M") == "Ally Against":
        put("Opponent Cues", n, "E", s["opponent"][v["B"]][v["C"]][5])
        seen += 1
    else:
        for col, line in zip("EFGHI", s["opponent"][v["B"]][v["C"]]):
            put("Opponent Cues", n, col, line)
            seen += 1
assert seen == 234, seen
for tab, key, cols, new in (("Office Ticker", "C", "F", [(x,) for x in s["ticker"]]), ("Venue Lines", "G", "DVE", s["overheard"]),
                            ("Event Options", "J", "EFGI", s["tour"])):
    rows = [n for n, v in book.rows(tab).items() if v.get(key) == T]
    assert len(rows) == len(new), tab
    for n, values in zip(rows, new):
        for col, value in zip(cols, values):
            put(tab, n, col, value)

# ---- TP35: plant -> fabricator
names = {"Hearing on the Plant Site": "Hearing on the Semiconductor Fabricator Site", "Town Hall on the Plant": "Town Hall on the Semiconductor Fabricator",
         "Semiconductor Plant Siting": "Siting a Semiconductor Fabricator",
         "A town that refuses every plant has picked a smaller future.": "A town that refuses every new factory has picked a smaller future."}
ids = re.compile(r"\b(TP35|LV176|ST549|ST550|ST551)\b")
count = 0
for tab in ("Stages", "Levels", "Topics", "Opponent Cues", "Player Cues", "Office Ticker", "Stage Questions", "Event Options", "Venue Lines"):
    for n, v in book.rows(tab).items():
        if not any(isinstance(x, str) and ids.search(x) for x in v.values()):
            continue
        for col, x in v.items():
            if isinstance(x, str) and re.search(r"\bplants?\b", x, re.I):
                new = names.get(x) or re.sub(r"\bplant", "fabricator", re.sub(r"\bPlant", "Fabricator", x))
                put(tab, n, col, new)
                count += 1
assert count == 65, count
for tab, cells in changes.items():
    book.set_cells(tab, cells)
book.save()
print("cells changed:", {k: len(v) for k, v in changes.items()})
