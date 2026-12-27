"""Cameron, 2026-12-27: party names on a wash of their color (two Balance rows), and no "(your party)" or "(yours)" tag anywhere: the three Text
rows that made it are gone. Run once."""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(ROOT, "tools", "workbook"))
from wbx import WB  # noqa: E402

book = WB(os.path.join(ROOT, "design", "Game_Workbook.xlsx"))
book.append_rows("Balance", [
    {"A": "Party Name: Wash", "B": 0.38, "C": "How strong the party color behind a party's name is, from 0 (none) to 1 (solid) (2026-12-27, Cameron)."},
    {"A": "Party Name: Blur", "B": 40, "C": "Pixels over which the color behind a party's name fades out at its two ends; half of it above and below (2026-12-27, Cameron)."}])
for key in ("party_opinion.own_tag", "bars.own_party", "level_intro.leader_own"):
    book.delete_row("Text", book.find_row("Text", key))
book.save()
