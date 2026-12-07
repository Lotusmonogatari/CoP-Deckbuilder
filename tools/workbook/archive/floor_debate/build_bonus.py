"""Recompute the completion bonus of the 50 Act levels after their Floor Debate rooms were added (2026-12-07).

The same rule as tools/economy_apply.py step 3 (10% of the rooms' pay for a tier 1 level, 25% for tier 2; Funds only where the
level already had a Funds bonus), applied to the rooms as they are now, and only to the Act levels, so the 148 older
room-pay differences that economy_apply.py would also make are left alone. Safe to run twice.
"""
import json, sys
sys.path.insert(0, "tools/workbook")
from wbx import WB

stages = {s["stage_id"]: s for s in json.load(open("data/stages.json"))}
acts = {a["level"] for a in json.load(open("tools/workbook/archive/floor_debate/acts.json"))}
w = WB("design/Game_Workbook.xlsx")
rows = w.rows("Levels")
col = {name.replace("  ", " "): letter for letter, name in rows[1].items()}
l_id, l_tier = col["Level ID"], col["Level Tier"]
l_yen, l_xp = col["Bonus Win Range ΔYen"], col["Bonus Win Range ΔXP"]
slots = [letter for letter, name in rows[1].items() if name.startswith("Stage ID for Part")]
for number, cells in rows.items():
    if number == 1 or cells.get(l_id) not in acts:
        continue
    tier = int(float(cells.get(l_tier) or 0))
    share = {1: 10, 2: 25}.get(tier)
    funds = xp = 0
    for letter in slots:
        s = stages.get((cells.get(letter) or "").strip())
        if s:
            funds += int(s.get("win_delta_yen") or 0)
            xp += int(s.get("win_delta_xp") or 0)
    had_funds = (float((cells.get(l_yen) or "0").split("-")[-1] or 0)) > 0
    new_yen = str(round(funds * share / 100.0 / 1000) * 1000) if share and funds > 0 and had_funds else ""
    new_xp = str(round(xp * share / 100.0)) if share and xp > 0 else ""
    if (cells.get(l_yen) or "") != new_yen or (cells.get(l_xp) or "") != new_xp:
        print(cells[l_id], "tier", tier, "Funds", cells.get(l_yen), "->", new_yen, "| XP", cells.get(l_xp), "->", new_xp)
        w.set_cell("Levels", number, l_yen, new_yen, style_from=number)
        w.set_cell("Levels", number, l_xp, new_xp, style_from=number)
w.save()
