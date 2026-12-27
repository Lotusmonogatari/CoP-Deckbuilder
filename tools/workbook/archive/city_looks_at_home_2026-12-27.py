"""Cameron, 2026-12-27: a city's look can be worn at home once its country's alignment bar reaches the top. Six packages (no cost: earned), the
skyline of home for each look, the points needed, and the words. The names and descriptions are Claude's drafts. Run once."""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(ROOT, "tools", "workbook"))
from wbx import WB  # noqa: E402

book = WB(os.path.join(ROOT, "design", "Game_Workbook.xlsx"))
LOOKS = [
    ("CP10", "Tokyo", "東京", "Neon signs over a dark, wet street.", "city_tokyo"),
    ("CP11", "Washington, D.C.", "ワシントンD.C.", "The green ink and fine lines of a banknote.", "city_washington"),
    ("CP12", "Lima", "リマ", "Bright woven cloth at sunset.", "city_lima"),
    ("CP13", "Rome", "ローマ", "Old stone tablets, vines and a bright sky.", "city_rome"),
    ("CP14", "Beijing", "北京", "Red walls, gold studs, and snow in winter.", "city_beijing"),
    ("CP15", "Singapore", "シンガポール", "Pastel shophouses and patterned tiles.", "city_singapore"),
]
book.append_rows("Cosmetic Packages", [{"A": a, "B": b, "C": c, "D": d, "E": a, "O": o} for a, b, c, d, o in LOOKS])
NOTE = "Sapporo in this city's style, behind Step out while the look is worn at home (2026-12-27, Cameron). Drawn by Claude."
book.append_rows("UI Styles", [{"A": f"US{999 + i}", "B": look[4], "C": "art", "D": "home", "E": look[4].upper() + "_HOME", "F": NOTE} for i, look in enumerate(LOOKS)])
book.append_rows("Balance", [{"A": "City Look: Alignment Needed", "B": 100, "C": "How high a country's alignment bar must reach, once, for the look of its city to be the player's at home for the rest of the game (2026-12-27, Cameron)."}])
book.append_rows("Text", [
    {"A": "shop.styles_city_blurb", "B": "Market, Office styles, above the cities' looks", "C": "Looks from abroad. Each is yours, free, once your alignment with its country reaches {count}. While you visit a city, its own look always takes over.", "D": "count"},
    {"A": "shop.style_city_locked", "B": "Market, Office styles, the greyed button of a city's look", "C": "Yours when the {bar} reaches {count}. It is at {value} now.", "D": "bar, count, value"},
    {"A": "office.trigger.city_look.entered", "B": "Office, Since your last visit", "C": "{name}'s look is yours to use in your office. Put it on in the Market, under Office styles.", "D": "name"},
    {"A": "bars.look_heading", "B": "International, a country's page", "C": "A look for your office"},
    {"A": "bars.look_waits", "B": "International, a country's page", "C": "When this alignment reaches {count}, {name}'s look is yours to use at home. You keep it even if the number falls.", "D": "name, count"},
    {"A": "bars.look_owned", "B": "International, a country's page", "C": "{name}'s look is yours. Put it on in the Market, under Office styles.", "D": "name, count"},
    {"A": "admin.label_battle_view", "B": "Administration, Display", "C": "Battle view"},
    {"A": "admin.battle_close_up", "B": "Administration, Display, value of Battle view", "C": "Close up"},
    {"A": "admin.battle_full", "B": "Administration, Display, value of Battle view", "C": "Full view"},
])
row = book.find_row("Rules", "city_battle_figures")
book.set_cells("Rules", [(row, "D", "In a city's look, how are the two people in a battle drawn until the player picks a Battle view in Administration?")])
book.save()
