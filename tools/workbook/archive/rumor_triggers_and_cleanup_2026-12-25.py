#!/usr/bin/env python3
"""The four hand-made Rumor! and Scandal! claims nothing fired (H02 to H05) get their triggers, and the Text rows of design/CLEANUP_CANDIDATES.md
that nothing asks for are removed (Cameron, 2026-12-25). Then: python3 tools/export_data.py --accept-wording"""
import sys
sys.path.insert(0, "tools/workbook")
from wbx import WB, n2col

w = WB("design/Game_Workbook.xlsx")


def columns(sheet):
    """{header: column letter}, from the first row that has the sheet's ID header."""
    for number, row in w.rows(sheet).items():
        if len(row) > 2:
            return {str(v).strip(): c for c, v in row.items() if v is not None}
    raise SystemExit(sheet)


def find(sheet, **cells):
    cols = columns(sheet)
    hits = [n for n, r in w.rows(sheet).items() if all(str(r.get(cols[k.replace("_", " ")])) == v for k, v in cells.items())]
    assert len(hits) == 1, (sheet, cells, hits)
    return hits[0]


# --- Triggers ---
claims = columns("Claims")
NOTES = {"H02": "Claude's draft 2026-11-29; H01 left unanswered grows into this (Rules accusation_triggers, H01>H02)",
         "H03": "Claude's draft 2026-11-29; fired by EV116 choices B and C",
         "H04": "Claude's draft 2026-11-29; fired by EV46 choices A and B (the member who went to the dinner)",
         "H05": "Claude's draft 2026-11-29; fired at a week's end when Constituency support is low (Rules accusation_triggers)"}
for claim, note in NOTES.items():
    w.set_cell("Claims", find("Claims", ID=claim), claims["Note"], note)
choices = columns("Event Choices")
for event, letter, claim in [("EV116", "B", "H03"), ("EV116", "C", "H03"), ("EV46", "A", "H04"), ("EV46", "B", "H04")]:
    w.set_cell("Event Choices", find("Event Choices", Event_ID=event, Choice=letter), choices["Accusation"], claim)
rules = w.rows("Rules")
row = [n for n, r in rules.items() if "accusation_triggers" in map(str, r.values())]
assert len(row) == 1, row
for col, value in rules[row[0]].items():
    if value == "H01:Reputation<5; H06:Reputation<5":
        w.set_cell("Rules", row[0], col, value + "; H05:Constituency support<10; H01>H02")
    elif str(value).startswith("claim ID:meter<number"):
        w.set_cell("Rules", row[0], col, "claim ID:meter<number, or Rumor ID>Scandal ID (an unanswered Rumor! grows into that Scandal!), separated by semicolons")
    elif str(value).startswith("TEMPORARY"):
        w.set_cell("Rules", row[0], col, "H01 and H06 by Reputation (Cameron, 2026-11-29). H05 by Constituency support and H01>H02 added 2026-12-25; the number 10 is Claude's default, "
                   "for Cameron to change. A claim fires again only after claim_repeat_weeks.")

# --- Text rows nothing asks for ---
KEYS = sys.argv[1:] or open("tools/workbook/archive/cleanup_keys_2026-12-25.txt").read().split()
removed = 0
for key in KEYS:
    found = [n for n, r in w.rows("Text").items() if str(r.get("A")) == key]
    assert len(found) == 1, (key, found)
    w.delete_row("Text", found[0])
    removed += 1
w.save()
print("removed", removed, "Text rows")
