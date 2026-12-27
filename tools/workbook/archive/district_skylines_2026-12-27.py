"""Cameron, 2026-12-27: Step out at the District office shows hills, low roofs and a shrine gate in a city's look, not Sapporo's landmarks. Run once."""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(ROOT, "tools", "workbook"))
from wbx import WB  # noqa: E402

book = WB(os.path.join(ROOT, "design", "Game_Workbook.xlsx"))
NOTE = "The District in this city's style, behind Step out while the look is worn at the District office (2026-12-27). Drawn by Claude."
book.append_rows("UI Styles", [{"A": f"US{1005 + i}", "B": "city_" + city, "C": "art", "D": "district", "E": f"CITY_{city.upper()}_DISTRICT", "F": NOTE}
    for i, city in enumerate(["tokyo", "washington", "lima", "rome", "beijing", "singapore"])])
book.save()
