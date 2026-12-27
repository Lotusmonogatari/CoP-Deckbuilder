"""Cameron's popup answers of 2026-12-27: Butsutou is neutral on the patrols (TP113), the organizations of TP113 and TP114 stand, and five
older lines say that the reserves are in dollars today while the amounts stay open to argument.
Three rivals have new names. Run once."""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
for part in ("tools/topic_specs", "tools/workbook"):
    sys.path.insert(0, os.path.join(ROOT, part))
from home_patrols import SPEC as patrols  # noqa: E402
from wbx import WB  # noqa: E402

book = WB(os.path.join(ROOT, "design", "Game_Workbook.xlsx"))
topic = book.find_row("Topics", "TP113")
book.set_cells("Topics", [(topic, "J", "Neutral"),
                          (topic, "P", "Party positions and organizations confirmed by Cameron, 2026-12-27"),
                          (book.find_row("Topics", "TP114"), "P", "Party positions by Cameron, 2026-12-26; organizations confirmed 2026-12-27")])
side, *lines = patrols["party"]["PT01"]
cells = []
for n, v in book.rows("Opponent Cues").items():
    if v.get("K") == "TP113" and v.get("D") == "PT01":
        cells += [(n, "M", side), (n, "E", lines[("attack", "gain", "block").index(v["C"])])]
assert len(cells) == 6
book.set_cells("Opponent Cues", cells)

LINES = {
    "We balance two currencies every day. Why would the reserves be different?":
        "We balance two currencies every day, and the reserves hold only dollars. Why should they be different?",
    "Hold reserves in both currencies at a published range. The buffer is measurable, and it's ours.":
        "The reserves are in dollars today. Add yen within a published range, and let us argue the amounts here each year.",
    "Two currencies serve us at every shop. Why would they not serve us in the reserve?":
        "Two currencies serve us at every shop. Why is the reserve in dollars alone, however large it is this year?",
    "What share of our reserves is in dollars, and who set that share? Nobody set it.":
        "Our reserves are held in dollars, and the amount keeps changing. Who sets it, and who reviews it?",
    "Reserves in two currencies fall less when one of them falls.":
        "Our reserves rise and fall with the dollar alone. Held in two currencies, they would fall less.",
}
found = 0
for tab in ("Opponent Cues", "Player Cues"):
    cells = [(n, c, LINES[x]) for n, v in book.rows(tab).items() for c, x in v.items() if isinstance(x, str) and x in LINES]
    found += len(cells)
    book.set_cells(tab, cells)
assert found == 5, found

RIVALS = {"RV05": ("Tadahiko Horinouchi", "堀之内忠彦"), "RV14": ("Shigemasa Tachikawa", "立川重正"), "RV20": ("Wataru Sakuraba", "桜庭渉")}
book.set_cells("Rivals", [(book.find_row("Rivals", rid), col, value) for rid, names in RIVALS.items() for col, value in zip("BC", names)])
book.save()
