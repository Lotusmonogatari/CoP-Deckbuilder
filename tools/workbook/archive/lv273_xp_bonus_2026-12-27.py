"""LV273's XP bonus follows the rule for Tier 1 levels: a tenth of its rooms' XP (14, it was 15). Run once."""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(ROOT, "tools", "workbook"))
from wbx import WB  # noqa: E402

book = WB(os.path.join(ROOT, "design", "Game_Workbook.xlsx"))
book.set_cells("Levels", [(book.find_row("Levels", "LV273"), "V", 14)])
book.save()
