"""Lin Yuxuan's Japanese name is 林雨萱 (Cameron, 2026-12-25). Run once from the repository root."""
import sys

sys.path.insert(0, "tools/workbook")
from wbx import WB  # noqa: E402

book = WB("design/Game_Workbook.xlsx")
for sheet in book.sheet:
    edits = [(r, col, str(text).replace("宇軒", "雨萱")) for r, row in book.rows(sheet).items() for col, text in row.items() if "宇軒" in str(text)]
    if edits:
        book.set_cells(sheet, edits)
        print(sheet, edits)
book.save()
