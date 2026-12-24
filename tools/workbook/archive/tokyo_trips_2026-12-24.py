"""Trips to Tokyo, part 2 of the alignment bars (2026-12-24, Cameron): the tickets and gifts, the four Tokyo sites with their activities,
lines and milestones, Ayane Kirihara as a person there, three new columns, one Balance row and the Text rows, from his content package.

Run once:  python3 tools/workbook/archive/tokyo_trips_2026-12-24.py <package.json>   (each tab's rows, first row the headers)
"""
import json
import sys

sys.path.insert(0, "tools/workbook")
from wbx import WB  # noqa: E402

BOOK = "design/Game_Workbook.xlsx"
NOTE = "Claude draft, 2026-12-24"
package = json.load(open(sys.argv[1]))
book = WB(BOOK)


def shifted(code, prefix, by):
    return prefix + str(int(code[len(prefix):]) + by) if code and code.startswith(prefix) else code


def header(sheet):
    rows = book.rows(sheet)
    first = min(rows)
    return first, {str(v).strip(): c for c, v in rows[first].items() if v}


def number(col):
    n = 0
    for ch in col:
        n = n * 26 + ord(ch) - 64
    return n


def letter(n):
    out = ""
    while n:
        n, rest = divmod(n - 1, 26)
        out = chr(65 + rest) + out
    return out


def new_column(sheet, name):
    first, cols = header(sheet)
    if name not in cols:
        book.set_cell(sheet, first, letter(max(number(c) for c in cols.values()) + 1), name)


def add(sheet, values):
    _, cols = header(sheet)
    missing = [h for h in values if h not in cols and values[h] not in (None, "")]
    assert not missing, (sheet, missing)
    book.append_row(sheet, {cols[h]: v for h, v in values.items() if v not in (None, "")})


def rows(tab):
    head = [str(h) for h in package[tab][0]]
    return [dict(zip(head, r)) for r in package[tab][1:]]


new_column("Shop", "Region ID")
new_column("Regions", "Tickets From")
new_column("Venue Activities", "Bar Effects")

_, cols = header("Regions")
for r, row in book.rows("Regions").items():
    if row.get(cols["Region ID"]) == "RG01":
        book.set_cell("Regions", r, cols["Tickets From"], "18.11.12")

for item in rows("Shop"):
    item = {k: (None if v == "N/A" else v) for k, v in item.items()}
    item["Item ID"] = shifted(item["Item ID"], "SH", 6)
    if item["Region ID"] == "RG01" and item["Travel Mode"] == "region":
        item["Description"] = "A round trip between Sapporo and Tokyo, with one very small sandwich each way."   # the flight takes 4 hours, not two
    # Pictures that are not drawn yet: the tickets borrow the plane ticket's, the gifts show the plain placeholder.
    item["Icon"] = "PLANE_TICKET" if item["Travel Mode"] == "region" else None
    add("Shop", item)

for venue in rows("Venues"):
    venue.pop("Region ID")       # the Zone already says it
    venue["Unlock"] = None       # a place abroad is listed only while the player is there
    add("Venues", venue)
for activity in rows("Venue Activities"):
    add("Venue Activities", activity)
for milestone in rows("Venue Milestones"):
    add("Venue Milestones", milestone)
for person in rows("Area Characters"):
    add("Area Characters", person)

for line in rows("Venue Lines"):
    moment = line["Condition Type"] == "moment"
    if moment and line["Where"] not in ("VN11", "VN12", "VN13", "VN14"):
        continue                 # already in the game (alignment_bars_2026-12-24.py)
    line["Line ID"] = shifted(line["Line ID"], "VL", 6)
    if moment:
        line["Condition Type"] = "news"
        if line["Condition Target"] == "MO031":
            line["Text"] = "One speech about the islands. The phones have not stopped."
    add("Venue Lines", line)

book.append_row("Balance", {"A": "Trip: Flight Hours", "B": 4, "C": "Weekend hours a flight abroad takes each way; the player needs this many left to fly, and the rest of that weekend is used up too. (Cameron, 2026-12-24)"})

P = "Trips abroad"
for key, text, tokens in [
    ("trip.week_button", "Fly to {city}", "city"),
    ("trip.plan_button", "Plan a Trip", ""),
    ("trip.plan_title", "Fly to {city}", "city"),
    ("trip.plan_ticket", "One {ticket} covers the round trip. You hold {count}.", "ticket, count"),
    ("trip.plan_there", "The flight takes {count} h, and the rest of the weekend goes with it. You land in {city} on Monday {date} with a full work week ahead.", "count, city, date"),
    ("trip.plan_back", "You fly home the weekend after, which that flight uses up too. You are back in Sapporo on Monday {date}.", "date"),
    ("trip.plan_home", "Your staff keep working at home. Nothing at the Capitol or your District office can be done from there.", ""),
    ("trip.promise_warning", "Falls due before you are home: {what}", "what"),
    ("trip.scene_warning", "Closes on {date}, before you are home: {title}", "date, title"),
    ("trip.go", "Board the Flight", ""),
    ("trip.stay", "Not Now", ""),
    ("trip.flying", "Flying to {city}", "city"),
    ("trip.flying_home", "Flying home to Sapporo", ""),
    ("trip.home_title", "Fly Home", ""),
    ("trip.home_button", "Finish the Week and Fly Home", ""),
    ("trip.home_unused", "{count} h of this week are still unused. They pass if you leave now.", "count"),
    ("trip.home_line", "The flight home uses up the weekend. You are back in Sapporo on Monday {date}.", "date"),
    ("trip.home_go", "Fly Home", ""),
    ("trip.report_heading", "Your trip", ""),
    ("trip.landed", "You are in {city}. It is Monday {date}, and the whole week is yours. Step out to see where you can go.", "city, date"),
    ("trip.bar_opened", "Your first visit starts the {bar}. From now on it moves each week, and pays when it stands where your party wants it.", "bar"),
    ("trip.home", "You are back in Sapporo.", ""),
    ("trip.here", "You are in {city}.", "city"),
    ("trip.place_home", "home", ""),
    ("trip.zone", "Around {city}", "city"),
    ("trip.flights_heading", "Flights to {city}", "city"),
    ("trip.flights_rule", "Flights leave Sapporo on the weekend and come back on the next one.", ""),
    ("trip.flights_ticket", "{ticket}: {yen}円 in the Market. You hold {count}.", "ticket, yen, count"),
    ("trip.flights_later", "Tickets go on sale on {date}. You hold {count}.", "date, count"),
    ("trip.goods_hint", "These are sold only here. Your staff may like one as a gift, or not.", ""),
    ("trip.goods_held", "You hold {count}.", "count"),
    ("trip.election_day", "Election Day", ""),
    ("trip.refuse_not_yet", "There are no flights there yet.", ""),
    ("trip.refuse_abroad", "You are already on a trip.", ""),
    ("trip.refuse_not_on_sale", "Tickets go on sale on {date}.", "date"),
    ("trip.refuse_ticket", "You need a {ticket}. The Market sells one for {yen}円.", "ticket, yen"),
    ("trip.refuse_weekday", "Flights leave on the weekend. Come back when the work week is over.", ""),
    ("trip.refuse_district", "Flights to {city} leave from Sapporo. Travel to the Capitol first.", "city"),
    ("trip.refuse_hours", "The flight takes {count} h, and the weekend has less left.", "count"),
    ("trip.refuse_needed", "You are needed at home that week: {title} on {date}.", "title, date"),
    ("trip.refuse_level", "This level starts elsewhere: {place}.", "place"),
]:
    book.append_row("Text", {"A": key, "B": P, "C": text, "D": tokens, "E": "(%s)" % NOTE})
book.save()
