#!/usr/bin/env python3
"""The Library's Places section (Cameron, 2026-12-25): its heading's Text row. The pages are Library Documents rows with Category `place`, written by the
content team. Then: python3 tools/export_data.py --accept-wording"""
import sys
sys.path.insert(0, "tools/workbook")
from wbx import WB

w = WB("design/Game_Workbook.xlsx")
assert not any(str(r.get("A")) == "codex.category_place" for r in w.rows("Text").values())
w.append_row("Text", {"A": "codex.category_place", "B": "Codex: the Places heading", "C": "Places", "E": "Claude's draft 2026-12-25"})
w.save()
