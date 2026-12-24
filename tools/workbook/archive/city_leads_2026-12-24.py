#!/usr/bin/env python3
"""Cameron, 2026-12-24: tickets go on sale one city at a time, two weeks apart; each city keeps two gifts; the city's own character leads
every room there that is not a press room. Safe to run twice."""
import json
import re
import sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[0]))
sys.path.insert(0, str(HERE))
import wbx
from city_leads_lines_a import LINES as PART_A
from city_leads_lines_b import LINES as PART_B

book = wbx.WB("design/Game_Workbook.xlsx")

# 1. Tickets, in Cameron's order.
DATES = {"RG01": "18.11.12", "RG02": "18.11.26", "RG03": "18.12.10", "RG06": "18.12.24", "RG04": "19.01.07", "RG05": "19.01.21"}
for region_id, day in DATES.items():
    book.set_cell("Regions", book.find_row("Regions", region_id), "I", day)

# 2. Two gifts for each city: one to keep and one to eat, drink or use. The other rows are cut.
KEEP = {"SH57", "SH59", "SH67", "SH68", "SH69", "SH71", "SH74", "SH76", "SH77", "SH80", "SH81", "SH83"}
cut = sorted((n for n, c in book.rows("Shop").items() if re.fullmatch(r"SH(5[7-9]|[67]\d|8[0-4])", str(c.get("A"))) and c["A"] not in KEEP), reverse=True)
for n in cut:
    book.delete_row("Shop", n)

# 3. The local character may sit in the rooms they had no seat in, and has lines there.
LINES = {**PART_A, **PART_B}
seats = {}
for (person, stage, _topic) in LINES:
    seats.setdefault(person, []).append(stage)
for person, stages in seats.items():
    row = book.find_row("Opponents", person)
    held = [s.strip() for s in str(book.rows("Opponents")[row].get("I", "")).split(";") if s.strip()]
    book.set_cell("Opponents", row, "I", "; ".join(sorted(set(held) | set(stages))))
cues = book.rows("Opponent Cues")
done = {(c.get("D"), c.get("J")) for c in cues.values()}
next_id = max(int(str(c["A"])[2:]) for c in cues.values() if re.fullmatch(r"OC\d+", str(c.get("A")))) + 1
new = []
for (person, stage, topic), suits in LINES.items():
    assert len(suits) == 3 and all(len(five) == 5 for moves in suits.values() for five in moves.values()), stage
    if (person, stage) in done:
        continue
    for suit, moves in suits.items():
        for move in ("attack", "gain", "block"):
            new.append({"A": "OC%05d" % next_id, "B": suit, "C": move, "D": person, **dict(zip("EFGHI", moves[move])), "J": stage, "K": topic})
            next_id += 1
if new:
    book.append_rows("Opponent Cues", new)

# Both of a room's speakers can sit in it now, so two speak on the way in again, as the content team wrote them.
for stage in ("ST794", "ST812", "ST829", "ST830", "ST846", "ST864"):
    book.set_cell("Stages", book.find_row("Stages", stage), "AS", 2)
# Two questions that the character would not ask of their own proposal stay with a member of the party that asked them before.
for question, party in (("S12633", "PT05"), ("S12659", "PT02")):
    book.set_cell("Stage Questions", book.find_row("Stage Questions", question), "K", party)
book.save()

# 4. The first seat of every room that is not a press room (data/level_opponent_overrides.json, the hand-written pins).
levels = json.loads(Path("data/levels.json").read_text())
stages = {s["stage_id"]: s for s in json.loads(Path("data/stages.json").read_text())}
LEADS = {"Washington, D.C.": "OP161", "Lima": "OP162", "Rome": "OP163", "Beijing": "OP164", "Singapore": "OP165"}
# The same person as a visitor has the first chair in the city's Office Hours (data/level_visitor_overrides.json).
GUESTS = {"Washington, D.C.": "VI200", "Lima": "VI201", "Rome": "VI202", "Beijing": "VI203", "Singapore": "VI204"}
path = Path("data/level_visitor_overrides.json")
pins = json.loads(path.read_text())
held = {(p["level_id"], p["slot"]) for p in pins["overrides"]}
for level in levels:
    guest = GUESTS.get(level.get("location"))
    for slot in range(1, 11) if guest else ():
        stage = stages.get(level.get("stage_%d" % slot))
        if stage and stage["mode"] == "Non-combat" and (level["level_id"], slot) not in held:
            pins["overrides"].append({"level_id": level["level_id"], "slot": slot, "visitor_id": guest})
path.write_text(json.dumps(pins, ensure_ascii=False, indent=2) + "\n")
path = Path("data/level_opponent_overrides.json")
pins = json.loads(path.read_text())
held = {(p["level_id"], p["slot"]) for p in pins["overrides"]}
for level in levels:
    lead = LEADS.get(level.get("location"))
    for slot in range(1, 11) if lead else ():
        stage = stages.get(level.get("stage_%d" % slot))
        if stage and stage["mode"] == "Combat" and stage["stage_type"] != "Press Conference" and (level["level_id"], slot) not in held:
            pins["overrides"].append({"level_id": level["level_id"], "slot": slot, "opp_id": lead})
path.write_text(json.dumps(pins, ensure_ascii=False, indent=2) + "\n")
print(len(cut), "gifts cut,", len(new), "cue rows added,", len(pins["overrides"]), "pins")
