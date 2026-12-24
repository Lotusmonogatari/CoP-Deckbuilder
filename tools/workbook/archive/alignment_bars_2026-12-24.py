"""Alignment bars, part 1 (2026-12-24, Cameron): adds the Regions, Bars, Region Bars, Bar Bands, Bar Goals and Bar Moments tabs from his
content package, the 40 moments' ticker lines, the overheard lines of the places that exist today, two Balance rows and the Text rows.

Run once:  python3 tools/workbook/archive/alignment_bars_2026-12-24.py <package.json>   (each tab's rows, first row the headers)
"""
import json
import sys

sys.path.insert(0, "tools/workbook")
from wbx import WB, add_sheet  # noqa: E402

BOOK = "design/Game_Workbook.xlsx"
NOTE = "Claude draft, 2026-12-24"
package = json.load(open(sys.argv[1]))

# The package's own IDs that are already taken in the game move into the blocks reserved for it.
TICKER_SHIFT = 266 - 231      # TK231.. -> TK266..
LINE_SHIFT = 1250 - 1244      # VL1244.. -> VL1250..
SHOP_SHIFT = 51 - 45          # SH45.. -> SH51..


def shifted(code, prefix, by):
    return prefix + str(int(code[len(prefix):]) + by) if code and code.startswith(prefix) else code


def table(name, columns):
    head = package[name][0]
    return [[row[head.index(c)] for c in columns] for row in package[name][1:]]


regions = table("Regions", package["Regions"][0])
for row in regions:
    row[4] = shifted(row[4], "SH", SHOP_SHIFT)
sheets = [
    ("Regions", package["Regions"][0], regions, [10, 18, 20, 28, 14, 18, 14, 22]),
    ("Bars", package["Bars"][0], table("Bars", package["Bars"][0]), [8, 28, 14, 8, 8, 8, 10, 10, 12, 14]),
    ("Region Bars", ["Region ID", "Bar ID", "Note"], [[r[0], r[1], None] for r in table("Region Bars", ["Region ID", "Bar ID"])], [10, 8, 40]),
    ("Bar Bands", package["Bar Bands"][0], table("Bar Bands", package["Bar Bands"][0]), [12, 16, 8, 8]),
    ("Bar Goals", package["Bar Goals"][0], table("Bar Goals", package["Bar Goals"][0]), [8, 10, 8, 34, 8, 8, 14, 22, 10, 36]),
]
moment_head = [h for h in package["Bar Moments"][0] if h not in ("Ticker ID", "Overheard Line IDs")]
sheets.append(("Bar Moments", moment_head, table("Bar Moments", moment_head), [10, 8, 34, 8, 16, 14, 8, 8, 16, 22]))
for name, headers, rows, widths in sheets:
    add_sheet(BOOK, name, headers, rows, widths)

book = WB(BOOK)


def letters(sheet):
    rows = book.rows(sheet)
    return {str(v).strip(): c for c, v in rows[min(rows)].items()}


def add(sheet, values):
    cols = letters(sheet)
    book.append_row(sheet, {cols[h]: v for h, v in values.items() if v not in (None, "")})


head = package["Office Ticker"][0]
for row in package["Office Ticker"][1:]:
    line = dict(zip(head, row))
    if line["condition_type"] != "moment":
        continue
    text = line["text_en"]
    if line["condition_target"] == "MO031":   # Cameron, 2026-12-24: the speech is critical of how Yezo is handling the islands
        text = ("A speech in Tokyo criticizes how Yezo is handling the northern islands. Yezo replies that the islands "
                "were not on the agenda. - Yezo News Nightly ☼")
    add("Office Ticker", {"ticker_id": shifted(line["ticker_id"], "TK", TICKER_SHIFT), "condition_type": "news",
                          "condition_target": line["condition_target"], "text_en": text})

head = package["Venue Lines"][0]
places = {str(r.get("A")) for r in book.rows("Venues").values()} | {"District", "Capitol Building", "Capital Area"}
for row in package["Venue Lines"][1:]:
    line = dict(zip(head, row))
    if line["Condition Type"] != "moment" or line["Where"] not in places:
        continue
    text = line["Text"]
    if line["Condition Target"] == "MO031":
        text = "They have notes on how we run our own islands. Numbered notes."
    add("Venue Lines", {"Line ID": shifted(line["Line ID"], "VL", LINE_SHIFT), "Pool": line["Pool"], "Topic": line["Topic"], "Speaker": line["Speaker"],
                        "Text": text, "Condition Type": "news", "Condition Target": line["Condition Target"], "Weight": line["Weight"],
                        "Note (tone)": NOTE, "Where": line["Where"]})

for lever, value, note in [
    ("Bar: Moment Every Weeks", 3, "How many weeks apart the international news that moves an alignment bar comes, counted from the first landing. (Cameron, 2026-12-24)"),
    ("Bar: History Kept", 40, "How many past changes of an alignment bar the International page remembers. (%s)" % NOTE),
]:
    book.append_row("Balance", {"A": lever, "B": value, "C": note})

for key, where, text, tokens in [
    ("record.cause_bar", "Your Record and the week's report: why a number moved", "{bar}", "bar"),
    ("newweek.bar_heading", "New week card, one block for each alignment bar", "{bar}: {value} ({band})", "bar, value, band"),
    ("newweek.bar_drift", "New week card, the bar's weekly drift", "Relations drifted by {change} this week.", "change"),
    ("newweek.bar_still", "New week card, a week in which the bar did not drift", "Relations held steady this week.", ""),
    ("newweek.bar_moment", "New week card, international news that moved the bar", "{title} moved it by {change}.", "title, change"),
    ("newweek.bar_paid", "New week card, what your party paid for where the bar stood", "Your party is pleased: Party support {party} and Funds +{funds}円.", "party, funds"),
]:
    book.append_row("Text", {"A": key, "B": where, "C": text, "D": tokens, "E": "(%s)" % NOTE})
book.save()
