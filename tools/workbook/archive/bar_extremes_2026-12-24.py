#!/usr/bin/env python3
"""Cameron, 2026-12-24: what happens when an alignment bar reaches Friction or Conformity. Adds the Bar Extremes tab (12 rows, all switched
off until their content is in), the Bar Effects column on Law Effects, two Balance rows and the sentences. Safe to run twice."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import wbx

PATH = "design/Game_Workbook.xlsx"
NOTE = "(Claude draft, 2026-12-24)"
HEADERS = ["Bar ID", "Band", "Topic ID", "Bill ID", "Folder Event ID", "Donor Group", "Weekly Funds", "Weekly Campaign Fund", "Overturned At",
           "Overturn Bill ID", "Overturn Event ID", "Active", "Note"]
# Bar, band, topic, bill, folder scene, donor group (Cameron's names, CANON_RULINGS section 23), the motion that overturns the law.
ROWS = [
    ("BR01", "Friction", "TP86", "BI75", "EV157", "Yezo Workshops Donor Group", "BI87"),
    ("BR01", "Conformity", "TP87", "BI76", "EV158", "United Archipelago Donor Group", "BI88"),
    ("BR02", "Friction", "TP91", "BI77", "EV206", "Defense Suppliers Donor Group", "BI89"),
    ("BR02", "Conformity", "TP92", "BI78", "EV207", "Nichibei Trade Donor Group", "BI90"),
    ("BR03", "Friction", "TP96", "BI79", "EV214", "Yezo Kinzoku Collective Donor Group", "BI91"),
    ("BR03", "Conformity", "TP97", "BI80", "EV215", "Pacific Rim Donor Group", "BI92"),
    ("BR04", "Friction", "TP101", "BI81", "EV222", "Gōnō Donor Group", "BI93"),
    ("BR04", "Conformity", "TP102", "BI82", "EV223", "Wayō Collective Donor Group", "BI94"),
    ("BR05", "Friction", "TP106", "BI83", "EV230", "Jiritsu Donor Group", "BI95"),
    ("BR05", "Conformity", "TP107", "BI84", "EV231", "Kitamaebune Donor Group", "BI96"),
    ("BR06", "Friction", "TP111", "BI85", "EV238", "Kōtta Hori Donor Group", "BI97"),
    ("BR06", "Conformity", "TP112", "BI86", "EV239", "Clean Government Donor Group", "BI98"),
]
WAITING = "Set Active to Yes when the topic, the bill, the folder scene and the emergency motion are in (Cameron, 2026-12-24: donor group names and rules)."
# (key, where, English, placeholders)
TEXT = [
    ("bars.no_drift", "International page and new week report: a law holds the bar", "It no longer drifts from week to week.", None),
    ("bars.visit_pays", "International page: before the first trip, while a law holds the bar", "After your first visit to {city} it can also reward you.", "city"),
    ("bars.near_extreme", "International page: the bar is close to an extreme", "Points from {band}: {count}.", "band, count"),
    ("bars.extremes_heading", "International page, one country: what waits at each end of the bar", "At the extremes", None),
    ("bars.extreme_opens", "International page: an extreme not reached yet", "Reaching it brings the question of {topic} and a bill, {the bill}.", "topic, bill"),
    ("bars.extreme_waiting", "International page: the folder is on its way", "A folder on {topic} is waiting for you.", "topic, bill"),
    ("bars.extreme_open", "International page: the player took up the question", "You have taken up the question. The levels for {topic} and {the bill} are open.", "topic, bill"),
    ("bars.extreme_law", "International page: the bill is law", "{The bill} is law.", "topic, bill"),
    ("bars.extreme_donors", "International page: the donor group pays", "{group}: Funds +{funds}円 and campaign fund +{yen_campaign}円 every week.", "group, funds, yen_campaign"),
    ("bars.extreme_overturn", "International page: how the law can end", "If the number comes back to {value}, the government will table an emergency motion to overturn it.", "value"),
    ("bars.extreme_motion_waiting", "International page: the motion is on its way", "The number came back to {value}, and the government is tabling an emergency motion to overturn it.", "value"),
    ("bars.why_law", "International page, one country: a vote moved the bar", "The vote on {the bill}", "bill"),
    ("extreme.if_passed", "Briefing and vote screen: what passing does to a country's number", "If it passes: {change}.", "change"),
    ("extreme.if_failed", "Briefing and vote screen: what failing does to a country's number", "If it fails: {change}.", "change"),
    ("extreme.stakes_drift", "Briefing and vote screen: an extreme bill", "If it passes, the {bar} no longer drifts from week to week.", "bar"),
    ("extreme.stakes_donors", "Briefing and vote screen: an extreme bill", "If it passes and you voted Aye, the {group} gives {funds}円 in Funds and {yen_campaign}円 for the campaign every week.", "group, funds, yen_campaign"),
    ("extreme.stakes_overturn", "Vote screen: an emergency motion", "If it passes, {the bill} is overturned, and the {bar} drifts from week to week again.", "bill, bar"),
    ("extreme.drift_stopped", "Vote result: an extreme bill passed", "The {bar} no longer drifts from week to week.", "bar"),
    ("extreme.donors_start", "Vote result: an extreme bill passed and the player voted Aye", "The {group} will give {funds}円 in Funds and {yen_campaign}円 for the campaign every week.", "group, funds, yen_campaign"),
    ("extreme.donors_missed", "Vote result: an extreme bill passed without the player's Aye", "The {group} gives only to members who voted Aye.", "group, funds, yen_campaign"),
    ("extreme.overturned", "Vote result: an emergency motion passed", "{The bill} is overturned. The {bar} drifts from week to week again.", "bill, bar"),
    ("extreme.donors_stop", "Vote result: an emergency motion passed and the donor group had been paying", "The {group} stops giving.", "group, funds, yen_campaign"),
    ("newweek.donor_heading", "New week report", "Donor groups", None),
    ("newweek.donor_line", "New week report", "{group}: Funds +{funds}円, campaign fund +{yen_campaign}円", "group, funds, yen_campaign"),
    ("record.cause_donor", "Your Record: why Funds changed", "{group}", "group"),
    ("law_record.overturned", "Library: a law a later vote overturned", "Overturned on {date}.", "date"),
]
BALANCE = [
    ("Bar: Extreme Warning Points", 5, "How close an alignment bar stands to Friction or Conformity when the International page starts to say so. " + NOTE),
    ("Bar: Folder Gap Weeks", 8, "A folder the player left closed comes again when its bar next enters the extreme, but not sooner than this many weeks. " + NOTE),
]

book = wbx.WB(PATH)
have = {c.get("A") for c in book.rows("Text").values()}
new = [{c: v for c, v in zip("ABCDE", list(r) + [NOTE]) if v} for r in TEXT if r[0] not in have]
if new:
    book.append_rows("Text", new)
for key, where, english, names in TEXT:
    row = book.find_row("Text", key)
    if book.rows("Text")[row].get("C") != english:
        book.set_cell("Text", row, "C", english)
    if names and book.rows("Text")[row].get("D") != names:
        book.set_cell("Text", row, "D", names)
known = {c.get("A") for c in book.rows("Balance").values()}
for row in BALANCE:
    if row[0] not in known:
        book.append_rows("Balance", [dict(zip("ABC", row))])
if "Bar Effects" not in book.rows("Law Effects")[1].values():
    book.set_cell("Law Effects", 1, "O", "Bar Effects")
fresh = "Bar Extremes" not in book.sheet
book.save()
if fresh:
    wbx.add_sheet(PATH, "Bar Extremes", HEADERS, [[bar, band, topic, bill, event, group, 15000, 15000, 50, motion, None, "No (content to come)", WAITING]
                  for bar, band, topic, bill, event, group, motion in ROWS], [9, 12, 10, 9, 16, 38, 13, 20, 13, 16, 17, 20, 60])
print("done:", len(new), "sentences,", "new tab" if fresh else "tab kept")
