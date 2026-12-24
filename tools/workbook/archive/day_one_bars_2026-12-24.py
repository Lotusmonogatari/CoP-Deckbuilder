#!/usr/bin/env python3
"""Cameron, 2026-12-24: "base towns" is reworded as the communities that host US military bases; the alignment bars run from day one; flights
leave from Sapporo Super Station. Workbook text only. Safe to run twice."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import wbx

book = wbx.WB("design/Game_Workbook.xlsx")
NOTE = "(Claude draft, 2026-12-24)"
HOST = "communities that host US military bases"

# (old words, new words): every text cell of these tabs that holds the old words exactly.
SWAPS = {
    "Events": [("as a voice for the base towns", "as a voice for " + HOST)],
    "Event Choices": [
        ("The base towns will hear about it.", HOST.capitalize().replace("us military", "US military") + " will hear about it."),
        ("By evening a mayor back home has seen the photograph", "By evening the mayor of a community that hosts a US military base has seen the photograph"),
        ("Be introduced as a voice for the base towns.", "Be introduced as a voice for " + HOST + "."),
        ("stays behind to ask you how the windows hold up.", "stays behind to ask you how the windows hold up in Misawa."),
        ("Invite the mayors of the base towns to read it", "Invite the mayors of " + HOST + " to read it")],
    "Player Cues": [
        ("Friends from the base towns, I know", "Friends from the " + HOST + ", I know"),
        ("Base towns would gain a court", "Communities that host US military bases would gain a court"),
        ("Could the mayors of the base towns not write", "Could the mayors of " + HOST + " not write"),
        ("Friends, the base towns have asked", "Friends, the " + HOST + " have asked"),
        ("arrangement cost the base towns in lost sleep", "arrangement cost the " + HOST + " in lost sleep")],
    "Opponent Cues": [
        ("thank the base towns before you speak of the bases", "thank the " + HOST + " before you speak of anything else"),
        ("Who represents the base towns in this debate, and who represents the base?", "Who represents the " + HOST + " in this debate, and who represents the bases?"),
        ("You ask base towns to go on waiting", "You ask the " + HOST + " to go on waiting")],
    "Stage Questions": [("Have the mayors of the base towns seen the text?", "Have the mayors of " + HOST + " seen the text?")],
    "Topics": [("Base towns that want quiet nights and local trials", "Communities that host US military bases and want quiet nights and local trials")],
}
for tab, swaps in SWAPS.items():
    for old, new in swaps:
        hits = [(n, col, text) for n, cells in book.rows(tab).items() for col, text in cells.items() if isinstance(text, str) and old in text]
        done = any(new in text for cells in book.rows(tab).values() for text in cells.values() if isinstance(text, str))
        assert len(hits) == 1 or (not hits and done), (tab, old, len(hits))
        for n, col, text in hits:
            book.set_cell(tab, n, col, text.replace(old, new))

TEXT = {
    "bars.at_rest": ("It moves every week. After your first visit to {city} it can also reward you.", "city"),
    "bars.payout_hint": ("Once you have visited a country, your party rewards you each week its alignment is inside the range your party wants.", None),
    "trip.bar_opened": ("This was your first visit. From now on the {bar} rewards you each week it stands where your party wants it.", "bar"),
    "trip.flights_rule": ("Flights leave from Sapporo Super Station on the weekend and come back on the next one.", None),
    "trip.week_button": ("Go to the Station for a Flight", None),
}
NEW = [
    ("trip.station_heading", "Trips abroad", "Flights", None),
    ("trip.area_payments", "Trips abroad", "Leaving ends the week, with {yen}円 in End of Week Payments.", "yen"),
    ("newweek.bars_elsewhere", "New week report", "Alignment with other countries", None),
    ("newweek.bar_line", "New week report", "{bar}: {value} ({change})", "bar, value, change"),
    ("newweek.bar_line_still", "New week report", "{bar}: {value}, unchanged", "bar, value"),
]
KEYS = {cells.get("A") for cells in book.rows("Text").values()}
for key, (words, names) in TEXT.items():
    row = book.find_row("Text", key)
    book.set_cell("Text", row, "C", words)
    book.set_cell("Text", row, "D", names)
for key, where, words, names in NEW:
    if key not in KEYS:
        book.append_row("Text", {"A": key, "B": where, "C": words, "D": names, "E": NOTE})
if "trip.plan_button" in KEYS:   # the button that planned a trip from the International page is gone
    book.delete_row("Text", book.find_row("Text", "trip.plan_button"))
book.save()
