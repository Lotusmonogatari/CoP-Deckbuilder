"""Home laws and topics that move a country's bar (2026-12-26, Cameron): the High and Medium rows of CoP_Level_Bar_Effects.xlsx, matched
by ID, the four emergency motions that give a second country its points back, and the words. Run once with the file's path."""
import re, sys
sys.path.insert(0, "tools/workbook")
from openpyxl import load_workbook
from wbx import WB

BAR = {"Japan": "BR01", "USA": "BR02", "Peru": "BR03", "Italy": "BR04", "China": "BR05", "Singapore": "BR06"}
MOTIONS = {"LW178": "BR05 -1", "LW179": "BR05 +1", "LW184": "BR02 -1", "LW185": "BR02 +2"}   # end BI77, BI78, BI83, BI84

b = WB("design/Game_Workbook.xlsx")
where = {t: {v.get("A"): (r, v) for r, v in b.rows(t).items()} for t in ("Law Effects", "Stages")}
cells, used = {}, 0
def add(tab, key, column, entry):
    row, now = where[tab][key]
    at = (tab, row, column)
    cells[at] = "; ".join(x for x in (cells.get(at, now.get(column)), entry) if x)
for line in list(load_workbook(sys.argv[1], data_only=True)["Proposed effects"].iter_rows(values_only=True))[2:]:
    if not line[0] or line[8] == "Low": continue
    used += 1
    for points, cell in ((line[6], line[10]), (line[7], line[11])):
        if not points or not int(points): continue
        entry = "%s %+d" % (BAR[line[5]], int(points)); key = re.search(r"LW\d+|ST\d+", cell).group(0)
        if key.startswith("LW"):
            assert where["Law Effects"][key][1]["B"] == line[3], line
            add("Law Effects", key, "O", entry)
        else: add("Stages", key, "BF" if "Support" in cell else "BG", entry)
for key, entry in MOTIONS.items(): add("Law Effects", key, "O", entry)
for tab in ("Law Effects", "Stages"):
    edits = [(r, c, v) for (t, r, c), v in cells.items() if t == tab]; b.set_cells(tab, edits); print(tab, len(edits), "cells")
b.append_rows("Text", [{"A": "briefing.bar_counted", "B": "Level briefing: a home topic that has already moved a country's bar (it counts once a game)",
    "C": "You have argued this at home before, so it no longer moves the {bar}.", "D": "bar", "E": "Home topics and the bars (2026-12-26). Draft."}])
b.save(); print("rows used:", used)
