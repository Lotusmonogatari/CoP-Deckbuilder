#!/usr/bin/env python3
"""Cameron, 2026-11-30 (a tester's report: reducing the first opponent seemed to "backfire" and cut the player's bar): nothing on the bar carries over
between opponents; each opponent resets the room. The game says so in the room rules and when the next opponent steps up. Claude's draft wording.
Run once; then python3 tools/export_data.py --accept-wording"""
import sys
sys.path.insert(0, "tools/workbook")
from wbx import WB

w = WB("design/Game_Workbook.xlsx")
rows = w.rows("Text")
by_key = {v.get("A"): n for n, v in rows.items()}
NOTE = "2026-11-30 (Claude's draft; Cameron: nothing carries over between opponents)"
new = {
    "brief.opponents_reset": ("Room rules, a room with more than one opponent",
        "Each opponent is a fresh room. When you win one over, or argue one down to nothing, the next steps up and the bar starts again from the opening split: nothing on it carries over."),
}
for key, (where, english) in new.items():
    if key in by_key:
        w.set_cell("Text", by_key[key], "C", english)
    else:
        w.append_row("Text", {"A": key, "B": where, "C": english, "E": NOTE}, style_row=w.last_data_row("Text"))
if "battle.next_up.detail" in by_key:
    w.set_cell("Text", by_key["battle.next_up.detail"], "C", "{who} is finished. The bar starts again.")
w.save()
print("ok")
