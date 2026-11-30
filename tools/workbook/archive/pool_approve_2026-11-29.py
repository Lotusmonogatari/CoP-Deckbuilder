#!/usr/bin/env python3
"""Cameron, 2026-11-29: "Utilize draft content and merge to main with it. I will revise after this phase of work is done and the mechanics work."
Marks every Draft accuser and claim Approved so the Rumor! and Scandal! cards can be drawn (the two Ainu organizations' accusers stay
'Needs community review': that review is about people, not a draft), gives PR07 a draft English name, and adds the Rules row for the temporary
hand-made triggers. Safe to run once. Then: python3 tools/export_data.py --accept-wording"""
import sys
sys.path.insert(0, "tools/workbook")
from wbx import WB

w = WB("design/Game_Workbook.xlsx")
NOTE = "Approved as draft 2026-11-29 (Cameron: revise after the mechanics work)"
count = {"Accusers": 0, "Claims": 0}
for tab, status_col in (("Accusers", "K"), ("Claims", "G")):
    rows = w.rows(tab)
    for number, row in rows.items():
        if number == min(rows):
            continue
        if row.get(status_col) == "Draft":
            w.set_cell(tab, number, status_col, "Approved")
            count[tab] += 1
# PR07: a draft English name (the ticker shows 青森の青空109.9! alone).
rows = w.rows("Outlets")
for number, row in rows.items():
    if row.get("A") == "PR07":
        w.set_cell("Outlets", number, "B", "Aomori Blue Sky 109.9")
        w.set_cell("Outlets", number, "E", "Named in the Office ticker (Japanese only there: 青森の青空109.9!). The English name is a draft by Claude, 2026-11-29; Cameron to confirm. Reach and Lodges: Claude's draft.")
rules = w.rows("Rules")
if not any(r.get("A") == "accusation_triggers" for r in rules.values()):
    w.append_row("Rules", {"A": "accusation_triggers", "B": "H01:Reputation<5; H06:Reputation<5", "C": "claim ID:meter<number, separated by semicolons",
        "D": "Which hand-made Rumor! or Scandal! claims fire by themselves when a meter is under a number at a week's end?",
        "F": "TEMPORARY (Cameron, 2026-11-29): until events and Decision! scenes fire the hand-made claims. A claim fires again only after claim_repeat_weeks."},
        style_row=w.last_data_row("Rules"))
w.save()
print(count)
