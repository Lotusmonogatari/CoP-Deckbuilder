"""Cameron, 2026-12-27: the six country icons are drawn, an animal or emblem for each in place of the famous buildings. Run once."""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(ROOT, "tools", "workbook"))
from wbx import WB  # noqa: E402

book = WB(os.path.join(ROOT, "design", "Game_Workbook.xlsx"))
for bar_id, what in [("BR01", "crane"), ("BR02", "eagle"), ("BR03", "vicuña"), ("BR04", "wolf"), ("BR05", "panda"), ("BR06", "Merlion")]:
    row = book.find_row("Assets", bar_id)
    book.set_cells("Assets", [(row, "J", "Yes"), (row, "K", f"Cameron's drawing: a {what} (2026-12-27).".replace("a eagle", "an eagle").replace("a Merlion", "the Merlion"))])
book.save()
