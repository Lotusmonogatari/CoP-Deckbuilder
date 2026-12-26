"""Icon chips for countries and parties, and Cameron's five rulings on home effects (2026-12-26). Run once."""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(ROOT, "tools", "workbook"))
from wbx import WB  # noqa: E402

book = WB(os.path.join(ROOT, "design", "Game_Workbook.xlsx"))

text = book.rows("Text")
row_of = {v.get("A"): n for n, v in text.items()}
header = next(v for v in text.values() if v.get("A") in ("Key", "Text Key", "ID")) if any(
    v.get("A") in ("Key", "Text Key", "ID") for v in text.values()) else None
print("Text header:", header)
en = next(c for c, v in text[row_of["extreme.if_passed"]].items() if v == "If it passes: {change}.")
changed = {
    "extreme.if_passed": "If it passes",
    "extreme.if_failed": "If it fails",
    "briefing.bar_effect": "{when}: {change}",
    "outcome.booster_hint": "Tap an icon to see its name.",
}
book.set_cells("Text", [(row_of[k], en, v) for k, v in changed.items()])
like = text[row_of["briefing.orgs_if_win"]]
book.append_rows("Text", [{**like, "A": k, en: v} for k, v in [
    ("briefing.countries", "Countries"),
    ("briefing.if_support", "Won in support"),
    ("briefing.if_oppose", "Won in opposition"),
]])

# Cameron's rulings: bills by whether they pass, the chip plant by the side argued.
laws = {(v.get("B"), v.get("C")): n for n, v in book.rows("Law Effects").items()}
book.set_cells("Law Effects", [(laws[(bill, "Passed")], "O", cell) for bill, cell in [
    ("BI48", "BR05 +1; BR02 -1"),
    ("BI06", "BR06 +1; BR03 +1"),
    ("BI68", "BR06 +1; BR03 +1"),
    ("BI72", "BR06 +1; BR03 +1"),
]])
stages = {v.get("A"): n for n, v in book.rows("Stages").items()}
book.set_cells("Stages", [(stages["ST551"], "BF", "BR02 +1; BR05 -1"), (stages["ST551"], "BG", "BR02 -1; BR05 +1")])

landmark = {"BR01": ("Japan", "Tokyo Tower"), "BR02": ("USA", "the U.S. Capitol"), "BR03": ("Peru", "Machu Picchu"),
            "BR04": ("Italy", "the Colosseum"), "BR05": ("China", "the Temple of Heaven"), "BR06": ("Singapore", "Marina Bay Sands")}
size = "1024 x 1024, transparent"
rows = [{"A": i, "B": "Country icon", "C": c, "E": f"{i}.png", "F": "{Bar ID}.png", "G": "assets/icons/",
         "H": "The country's icon beside the organization icons: the briefing, the vote, results, laws and the International page.",
         "I": size, "J": "No", "K": f"One famous building (Cameron, 2026-12-26). Suggested: {b}. Until drawn: a blue square with the country's name."}
        for i, (c, b) in landmark.items()]
for party in book.rows("Parties").values():
    pid = str(party.get("A", ""))
    if not pid.startswith("PT0"):
        continue
    import json
    data = next(p for p in json.load(open(os.path.join(ROOT, "data", "parties.json"))) if p["party_id"] == pid)
    rows.append({"A": pid, "B": "Party icon", "C": data["name"], "E": f"{pid}.png", "F": "{Party ID}.png", "G": "assets/icons/",
                 "H": "The party's icon: the Parties tab, Your Record and the amendment card.", "I": size, "J": "No",
                 "K": f"The letters {data['short_name']} on the party's color (R{data['r']} G{data['g']} B{data['b']}; Cameron, 2026-12-26). "
                      "Until drawn: a square of that color with the letters."})
assert len(rows) == 12, len(rows)
book.append_rows("Assets", rows)
book.save()
