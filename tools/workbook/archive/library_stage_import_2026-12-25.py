#!/usr/bin/env python3
"""CoP_Library_and_Stage.xlsx (Cameron's content team, 2026-12-25): 38 Library Documents (LD302 to LD339), 24 Venue Lines (VL3478 to VL3501) and 41
Stage Events (SE02 to SE42). Takes the file read out as JSON ({tab: rows}). Two small changes: SE27 is told on the day itself, so its new era
"began"; the overheard line about the Winter Crane's performance (VL1054) plays in winter only, now that other people have the Stage in summer.
Then: python3 tools/export_data.py --accept-wording"""
import json
import sys
sys.path.insert(0, "tools/workbook")
from wbx import WB

content = json.load(open(sys.argv[1], encoding="utf-8"))
w = WB("design/Game_Workbook.xlsx")
for tab in ("Library Documents", "Venue Lines", "Stage Events"):
    rows = w.rows(tab)
    header = {v: k for k, v in rows[1].items()}
    taken = {r.get("A") for r in rows.values()}
    names, body = content[tab][0], content[tab][1:]
    assert set(names) == set(header), (tab, set(names) ^ set(header))
    out = []
    for row in body:
        assert row[0] not in taken, row[0]
        cells = {header[n]: (v if isinstance(v, (int, float)) else str(v)) for n, v in zip(names, row) if v is not None}
        if row[0] == "SE27":
            cells[header["Blurb"]] = cells[header["Blurb"]].replace("A new era begins at midnight, and", "A new era began at midnight, and")
            assert "began" in cells[header["Blurb"]]
        out.append(cells)
    w.append_rows(tab, out)
    print(tab, len(out))
w.set_cell("Venue Lines", next(k for k, r in w.rows("Venue Lines").items() if r.get("A") == "VL1054"), "M", "Winter")
# The two placeholder pages lost their DRAFT note in the 2026-12-09 merge and showed "Placeholder text." to players; hidden again.
library = w.rows("Library Documents")
note = next(k for k, v in library[1].items() if v == "Note")
for number, row in list(library.items()):
    if row.get("A") in ("LD01", "LD03"):
        w.set_cell("Library Documents", number, note, "DRAFT: placeholder, hidden from players.")
w.save()
