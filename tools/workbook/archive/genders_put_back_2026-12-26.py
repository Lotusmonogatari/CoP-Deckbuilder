"""Area Characters: the genders that slipped to other people's rows on 2026-12-17 go back to their own (Cameron, 2026-12-26).
Everything is matched by Character ID, never by row number. Safe to run again."""
import sys

sys.path.insert(0, "tools/workbook")
from wbx import WB  # noqa: E402

RIGHT = {
    # lost in the slip, put back
    "CA47": "M", "CA57": "G", "CA88": "G", "CB50": "M", "DI15": "F", "DI42": "G", "DI55": "G", "DI66": "F",
    "DI72": "M", "DI77": "G", "DI78": "G", "DI79": "M", "DI80": "G", "DI81": "F",
    # said the opposite of the picture
    "CB70": "M", "DI06": "F", "DI09": "F", "DI11": "F",
}
# somebody else's gender: blank until Cameron fills them in (the game says "they")
CLEAR = ["CB45", "CB46", "CB55", "CB56", "CB58", "CB59", "CB69", "DI19", "DI21", "DI50", "DI64", "DI83", "DI84", "DI85", "DI86", "VEN02"]
WANT = {**RIGHT, **{who: "" for who in CLEAR}}

book = WB("design/Game_Workbook.xlsx")
rows = book.rows("Area Characters")
col = next(c for c, text in rows[1].items() if text == "Gender")
edits = [(r, col, WANT[row["A"]]) for r, row in rows.items() if r > 1 and row.get("A") in WANT and str(row.get(col) or "") != WANT[row["A"]]]
missing = set(WANT) - {row.get("A") for row in rows.values()}
assert not missing, missing
book.set_cells("Area Characters", edits)
book.save()
print("genders corrected:", len(edits))
