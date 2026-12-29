#!/usr/bin/env python3
"""The voice pilot goes into the game (Cameron, 2026-12-29): 8 events with their follow-ups, 8 visitor replies and one kept promise, the first
two claim stories, and the 70 approved local groups in a tab of their own. The approved wording is read from his marked workbook, and the
changes his six notes ask for are listed here. Run once from the repository root, then tools/export_data.py --accept-wording."""
import json
import re
import sys
import openpyxl
sys.path.insert(0, "tools/workbook")
from wbx import WB, add_sheet

PATH = "design/Game_Workbook.xlsx"
MARKS = openpyxl.load_workbook("design/review/VOICE_PILOT_MARKS_2026-12-29_v5_CMG.xlsx")
ORGS = {b["name_en"]: b["booster_id"] for b in json.load(open("data/boosters.json"))}
HOME = {"Wakkanai": "PC01", "Tomakomai": "PC02", "Teine": "PC03", "Ishikari": "PC03", "Mutsu": "PC04", "Ōma": "PC04", "Rokkasho": "PC04",
        "Towada": "PC04", "Misawa": "PC04"}


def local_groups():
    """The 58 of CANON_RULINGS section 36 (as it stood that day) and the 12 he said yes to."""
    text = open("design/CANON_RULINGS.md").read().split("## 36. ")[1]
    found = []
    for org, cell in re.findall(r"^\| ([^|]+) \| ([^|]+) \|$", text, re.M):
        if org in ORGS:
            for name in cell.split("; "):
                m = re.fullmatch(r"(.+?)(?: \((\w+)\))?", name.strip())
                found.append((org, m.group(1), m.group(2)))
    have = {name for _, name, _ in found}
    for row in MARKS["12 names"].iter_rows(min_row=5, values_only=True):
        if row[6] == "Yes" and row[1] not in have:
            found.append((row[2], row[1], None if row[3] == "Anywhere" else row[3]))
    return [[ORGS[o], n, HOME[t] if t else None, t, "Speaks for: " + o] for o, n, t in sorted(found, key=lambda g: (ORGS[g[0]], g[2] is not None, g[1]))]


# --- the approved wording: his 13 (version 5's cleaned copy) and the 28 (his own text where he wrote one, version 5 where he said Keep) ---
text = {}
for row in MARKS["Your 13, cleaned"].iter_rows(min_row=4, values_only=True):
    if row[0] and re.match(r"EV\d+", str(row[0])):
        text[(row[0], str(row[2])[-1])] = row[4]
for row in MARKS["28 to mark"].iter_rows(min_row=5, values_only=True):
    part = {"Setup": "0", "Story (new)": "story"}.get(row[2], str(row[2])[-1])
    if str(row[2]).startswith("Kept"):
        part = "kept" + part
    text[(row[0], part)] = row[8] if row[7] == "Change" else row[4] if row[5] == "(the same)" else row[5]


def change(code, part, *pairs):
    for old, new in pairs:
        assert text[(code, part)].count(old) == 1, (code, part, old, text[(code, part)])
        text[(code, part)] = text[(code, part)].replace(old, new)


# Typos and grammar in his edits.
change("EV14", "B", ("But parliament loves", "But Parliament loves"))
change("EV14", "C", ("asks what the claim, context, and colleagues who may be the source.", "asks about the claim, the context, and any colleagues who may be the source."),
       ("Three calls later and the parliament hallways are", "Three calls later, the hallways of Parliament are"))
change("EV903", "C", ("tracking in snow to our office", "tracking snow into our office"))
change("EV782", "C", ("sighns", "sighs"))
change("EV782", "D", ("your ... indifference", "your... indifference"))
change("S22", "story", ("recognized the company name on a building at the far from your donor list, and gave", "recognized a company from your donor list on the building at the far end, and gave"))
change("VQ309", "A", ("worth visiting and talking selfies at while eating ramen", "worth visiting, and worth taking selfies on while eating ramen"))
change("VQ475", "keptD", ("a bag stressing at the seems", "a bag straining at the seams"), ("will operate when there are sufficient funds or the price to fuel the trucks is low enough to afford driving the new route",
       "will operate once there are sufficient funds, or once fuel is cheap enough to drive the new route"))

# Note 1, time: what the player does fits the hours the event costs.
change("EV120", "A", ("Your name is placed across the glass.", "You tape your name across the glass."), ("Before noon, a neighbor", "Before long, a neighbor"), ("The office phone rings twice by evening, and", "The office phone rings twice, and"))
change("EV914", "C", ("sit down after work", "sit down in your office"))
change("EV914", "D", ("watching an ice hockey match", "watching the first period of an ice hockey match"))
change("EV693", "A", ("You spend the afternoon calling departments until one", "You call one department after another until one"))
change("EV693", "B", ("As the hours move on, a set", "Partway through, a set"))
change("EV903", "D", ("More of it falls before the weekend.", "More of it falls overnight."))
# Note 2, staff: a named hire, or the stand-in when nobody is hired.
change("EV38", "B", ("Your staff answer calls until nine.", "Your phone rings until nine."))
change("EV14", "C", ("When your staff ask, the", "When {staff} asks who they were, the"))
# Note 4, local groups for national names.
change("EV149", "A", ("the Fisheries Cooperative needs", "the Fisheries Cooperative's harbor office needs"))
change("EV149", "B", ("the Fisheries Cooperative signed", "the Fisheries Cooperative's harbor office signed"))
change("EV149", "D", ("The Fisheries Cooperative calls", "The Fisheries Cooperative's harbor office calls"))
change("EV914", "B", ("The Consumer Advocacy Network asks", "The Fine Print Readers' Circle asks"))
change("EV693", "A", ("members from Students United", "members of the {group:BO11}"))
change("EV903", "B", ("the Neighborhood Associations have", "members of the {group:BO06} have"))
change("EV903", "C", ("delivering it to the town hall", "delivering it to {place:town_hall}"))
change("EV782", "B", ("the Small Business Owners' Association", "the {group:BO25}"))
change("EV782", "D", ("The Small Business Owners' Association is still waiting for its answer, and sends its members a notice:",
                      "Members of the {group:BO25} are still waiting for your answer, and a notice goes from shop to shop:"))

# Lines outside the pilot that name the same people (setups and follow-ups), and the wording of titles and choices (note 6; Claude's drafts).
SETUPS = {
    "EV903": [("so have the Neighborhood Associations, who", "so have members of the {group:BO06}, who")],
    "EV923": [("the Neighborhood Associations have lent the candles", "the {group:BO06} lent the candles")],
    "EV782": [("{place:market} the Small Business Owners' Association has read", "{place:market}, members of the {group:BO25} have read")],
    "EV783": [("The Veterans' Association has a member", "The Veterans' Association's Dogs of Service Collaborative has a member")],
    "EV693": [("Students United has blocked", "The {group:BO11} has blocked")],
    "EV694": [("Students United keeps", "The {group:BO11} keeps")],
    "EV924": [("the Consumer Advocacy Network has sent", "the Consumer Advocacy Network's Fine Print Readers' Circle has sent"), ("The newspaper has the story", "The newspapers have the story")],
    "EV62": [("You convened both Kitami neighborhood associations in one room, as you said you would.", "You brought both Kitami neighborhood associations to one table, as you said you would.")],
}
TITLES = {"EV38": "Two Neighborhoods and a Transfer Station", "EV14": "A Remark You May Have Made", "EV782": "A Dog at the Restaurant Door"}
CHOICES = {
    ("EV38", "A"): "Bring both associations to one table", ("EV38", "B"): "Tell one side that the other should host it",
    ("EV38", "C"): "Pay for an independent study of both sites",
    ("EV14", "A"): "Say nothing, and go to your meetings", ("EV14", "B"): "Tell reporters which words are yours",
    ("EV14", "C"): "Pay a consultant to quiet the story",
    ("EV782", "A"): "Tell the shops that they may take the full year", ("EV914", "A"): "Call {place:town_hall} for the grandchild",
    ("EV693", "A"): "Ask the professor what it would take to stay",
}
RESULTS = {
    ("EV924", "A"): [("gives your answer to the paper word for word", "gives your answer to the papers word for word")],
    ("EV924", "C"): [("leaves with the Consumer Advocacy Network", "leaves with the Fine Print Readers' Circle")],
    ("EV924", "D"): [("leaves the folder with your staff", "leaves the folder at your office")],
}

if "Local Groups" not in WB(PATH).sheet:
    groups = local_groups()
    assert len(groups) == 70, len(groups)
    add_sheet(PATH, "Local Groups", ["Organization ID", "Name (EN)", "Protagonist", "Town", "Note"], groups, widths=[16, 46, 14, 14, 44])

w = WB(PATH)
events = {r["A"]: (n, r) for n, r in w.rows("Events").items() if r.get("A")}
choices = {(r["A"], r.get("B")): (n, r) for n, r in w.rows("Event Choices").items() if r.get("A")}
questions = {r["A"]: n for n, r in w.rows("Visitor Questions").items() if r.get("A")}
claims = {r["A"]: n for n, r in w.rows("Claims").items() if r.get("A")}


def swap(value, pairs):
    for old, new in pairs:
        assert value.count(old) == 1, (old, value)
        value = value.replace(old, new)
    return value


flavor = {code: value for (code, part), value in text.items() if part == "0"}
for code, pairs in SETUPS.items():
    flavor[code] = swap(events[code][1]["C"], pairs)
w.set_cells("Events", [(events[c][0], "C", v) for c, v in flavor.items()] + [(events[c][0], "B", v) for c, v in TITLES.items()]
            + [(events["EV14"][0], "R", "Capitol"), (events["EV903"][0], "S", "town_hall")])
edits = [(choices[(c, p)][0], "D", v) for (c, p), v in text.items() if c.startswith("EV") and p != "0"]
edits += [(choices[k][0], "C", v) for k, v in CHOICES.items()]
t = w.rows("Text")
lines = {r["A"]: (n, r.get("C")) for n, r in t.items() if r.get("A")}
for k, pairs in RESULTS.items():
    now = choices[k][1]["D"]
    edits.append((choices[k][0], "D", swap(lines[now[1:]][1] if now.startswith("@") else now, pairs)))
# A cell that holds "@event.decline.EV38" reads that Text row, so the row is what changes.
cells = {n: r for n, r in w.rows("Event Choices").items()}
kept = [(n, col, v) for n, col, v in edits if not str(cells[n].get(col, "")).startswith("@")]
w.set_cells("Event Choices", kept)
w.set_cells("Text", [(lines[cells[n][col][1:]][0], "C", v) for n, col, v in edits if str(cells[n].get(col, "")).startswith("@")])
w.set_cells("Visitor Questions", [(questions[c], "AF" if p == "keptD" else "QRST"["ABCD".index(p)], v) for (c, p), v in text.items() if c.startswith("VQ")])
w.set_cells("Claims", [(1, "J", "Story (EN)")] + [(claims[c], "J", v) for (c, p), v in text.items() if p == "story"])
if not any(r.get("A") == "event.lead_group" for r in t.values()):
    w.append_rows("Text", [{"A": "event.lead_group", "B": "Event card: the organization that leads the event, when the story names a local group of it", "C": "{organization}, through the {group}",
                            "D": "{organization}, {group}", "E": "2026-12-29; draft for Cameron to edit"}])
w.save()
print(len(text), "pilot texts;", len(flavor), "setups;", len(CHOICES), "choices;", len(TITLES), "titles")
