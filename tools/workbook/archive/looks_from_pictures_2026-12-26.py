"""Descriptions that match the pictures (Cameron, 2026-12-26). Area Characters: the Look in the Note of the city people (VEN) and of everyone whose
Note was blank; Cameron's own short notes stay as they are. A new Look column, for people only (never exported), on Opponents, Visitors,
Accusers, Staff, Campaign Staff and Player. Reads one JSON of {id: look}. Run from the repository root: python3 <this> <looks.json>."""
import json
import re
import sys

sys.path.insert(0, "tools/workbook")
from wbx import WB, col2n, n2col  # noqa: E402

LOOKS = json.load(open(sys.argv[1], encoding="utf-8"))
ALIASES = json.load(open("data/art.json", encoding="utf-8"))["character_aliases"]
HEAD = "Look"
book = WB("design/Game_Workbook.xlsx")


def place(who):
    """Where the described person stands, for a row that borrows a picture."""
    tab = {"VI": "Visitors", "OP": "Opponents", "AC": "Accusers"}.get(who[:2], "Area Characters")
    return "Same picture as %s on the %s tab" % (who, tab)


edits = []
for r, row in book.rows("Area Characters").items():
    look = LOOKS.get(row.get("A", ""))
    if r == 1 or not look:
        continue
    note = re.sub(r"\s*Look: .*$", "", str(row.get("G") or "").strip())
    note = note.replace("Approved by Cameron 2026-12-24.", "Name and title approved by Cameron 2026-12-24.")
    edits.append((r, "G", (note + " " if note else "") + "Look: " + look))
book.set_cells("Area Characters", edits)
print("Area Characters", len(edits))

for tab in ("Opponents", "Visitors", "Accusers", "Staff", "Campaign Staff", "Player"):
    rows = book.rows(tab)
    head = rows[1]
    col = next((c for c, text in head.items() if text == HEAD), None)
    if col is None:
        last = max((c for c in head if str(head[c]).strip()), key=lambda c: (len(c), c))
        col = n2col(col2n(last) + 1)
        assert not any(str(row.get(col) or "").strip() for row in rows.values()), (tab, col)
        book.set_cell(tab, 1, col, HEAD, style_from=1)
    edits, borrowed = [], 0
    for r, row in rows.items():
        who = str(row.get("A") or "").strip()
        if r == 1 or not who:
            continue
        if who in LOOKS and (tab != "Visitors" or who.startswith("VI")):
            edits.append((r, col, LOOKS[who]))
        elif tab == "Visitors" and not who.startswith("VI"):
            edits.append((r, col, place(who)))
            borrowed += 1
        elif who in ALIASES:
            source = ALIASES[who]
            while source in ALIASES:
                source = ALIASES[source]
            edits.append((r, col, place(source)))
            borrowed += 1
    book.set_cells(tab, edits)
    print(tab, "column", col, "described", len(edits) - borrowed, "borrowed", borrowed)
book.save()
