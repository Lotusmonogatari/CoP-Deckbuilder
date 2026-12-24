"""Five more cities for the alignment bars (2026-12-24, Cameron): Washington, D.C., Lima, Rome, Beijing and Singapore, from his content
package: the 15 trip topics with their levels, rooms and lines, the 30 trip scenes, the sites, gifts, local characters and moments.

Left out on purpose (the package says "do not switch on yet"): the 10 extreme topics, the 10 bills BI77 to BI86 and everything that
belongs to them. They wait in design/proposals/five_regions_2026-12-24/.

Run once:  python3 tools/workbook/archive/five_regions_2026-12-24.py <package.json>   (each tab's rows, first row the headers)
"""
import json
import re
import sys

sys.path.insert(0, "tools/workbook")
from wbx import WB, col2n, n2col  # noqa: E402

NOTE = "(Claude draft, 2026-12-24)"
package = json.load(open(sys.argv[1]))
book = WB("design/Game_Workbook.xlsx")


def rows(tab):
    head = [str(h) for h in package[tab][0]]
    return [{k: (None if v == "N/A" else v) for k, v in zip(head, r)} for r in package[tab][1:]]


def header(sheet):
    found = book.rows(sheet)
    first = min(found)
    return first, {str(v).strip(): c for c, v in found[first].items() if v}


def new_column(sheet, name):
    first, cols = header(sheet)
    if name not in cols:
        book.set_cell(sheet, first, n2col(max(col2n(c) for c in cols.values()) + 1), name)


def add(sheet, new):
    _, cols = header(sheet)
    keycol = min(cols.values(), key=col2n)
    for values in new:
        missing = [h for h in values if h not in cols and values[h] not in (None, "")]
        assert not missing, (sheet, missing)
    book.append_rows(sheet, [{cols[h]: v for h, v in values.items() if v not in (None, "")} for values in new], keycol)
    print("%-22s %4d rows" % (sheet, len(new)))


# --- What is ready: the topics whose rooms have their lines ----------------------------------------------------------------------
STAGES = {s["Stage ID"]: s for s in rows("Stages") if s["Lines written"] == "Yes"}
LEVELS = [l for l in rows("Levels") if l["Topic"] and l["Stage ID for Part 1"] in STAGES]
TOPICS = {l["Topic"] for l in LEVELS}
SCENES = rows("Decision Scenes")
EVENTS = {s["Event ID"] for s in SCENES}
CITY = {r["Region ID"]: r["Zone"] for r in rows("Regions")}
assert (len(STAGES), len(LEVELS), len(TOPICS), len(SCENES)) == (30, 15, 15, 30)

# --- Cities and bars switched on ---------------------------------------------------------------------------------------------------
for sheet, key in (("Regions", "Region ID"), ("Bars", "Bar ID")):
    _, cols = header(sheet)
    for r, row in book.rows(sheet).items():
        if re.fullmatch(r"(RG|BR)0[2-6]", row.get(cols[key], "")):
            book.set_cell(sheet, r, cols["Active"], "Yes")
            if sheet == "Regions":
                book.set_cell(sheet, r, cols["Tickets From"], "18.11.12")

new_column("Stages", "Bar Effects (Support)")
new_column("Stages", "Bar Effects (Oppose)")
new_column("Event Choices", "Bar Effects")

# --- Topics, levels, rooms ---------------------------------------------------------------------------------------------------------
add("Topics", [t for t in rows("Topics") if t["Topic ID"] in TOPICS])

for level in LEVELS:
    # The level's own point for finishing goes to its last room, so one column (on Stages) holds everything a bar gets from a level.
    last = STAGES[[level["Stage ID for Part %d" % n] for n in range(1, 11) if level["Stage ID for Part %d" % n]][-1]]
    for side in ("Bar Effects (Support)", "Bar Effects (Oppose)"):
        bar, points = level.pop(side).split()
        held_bar, held = last[side].split()
        assert bar == held_bar
        last[side] = "%s %+d" % (bar, int(held) + int(points))
    level.pop("Region ID")
    level["Needs Discovery (Yes/No)"] = "No"      # nothing in the game would ever reveal them; the ticket is the key
    level["Visit Members"] = level["Visit Topic"] = None    # neither room of these levels is a member visit
    # A tier 1 level's XP bonus is a tenth of what its rooms pay.
    paid = sum(int(STAGES[level["Stage ID for Part %d" % n]]["Win ΔXP"]) for n in (1, 2))
    level["Bonus  Win Range ΔXP"] = int(paid * 0.10 + 0.5)
add("Levels", LEVELS)

NOT_SEATED = {s["Stage ID"] for s in rows("Transition Cast") if s["Character ID"] in {"OP161", "OP162", "OP163", "OP164", "OP165"}} \
    - {c["Stage ID"] for c in rows("Room Cast") if c["Opponent ID"] in {"OP161", "OP162", "OP163", "OP164", "OP165"}}
for stage in STAGES.values():
    if stage["Stage ID"] in NOT_SEATED:
        stage["Transition Speaker Count"] = None   # two speak only where both also sit in the room
    for extra in ("Region ID", "Site (Venue ID)", "Lines written", "Note"):
        stage.pop(extra)
add("Stages", list(STAGES.values()))

first, cols = header("Affinity")
at = max(col2n(c) for c in cols.values())
line_of = {row.get("A"): r for r, row in book.rows("Affinity").items()}
edits = []
wanted = [s for s in package["Affinity"][0] if s in STAGES]
for n, stage_id in enumerate(wanted, at + 1):
    edits.append((first, n2col(n), stage_id))
    for row in rows("Affinity"):
        edits.append((line_of[row[package["Affinity"][0][0]]], n2col(n), row[stage_id]))
book.set_cells("Affinity", edits)

ids = {l["Level ID"] for l in LEVELS}
add("Level Intro Cues", [r for r in rows("Level Intro Cues") if r["Level ID"] in ids])
add("Level Intro Thoughts", [r for r in rows("Level Intro Thoughts") if r["Level ID"] in ids])

# --- People ------------------------------------------------------------------------------------------------------------------------
PROTAGONISTS = {"OP06", "OP22", "OP35", "OP40"}    # never seated in a room that any protagonist can enter
cast = {}
for row in rows("Room Cast"):
    if row["Stage ID"] in STAGES and row["Opponent ID"] not in PROTAGONISTS:
        cast.setdefault(row["Opponent ID"], []).append(row["Stage ID"])
people = rows("Opponents")
for person in people:
    person["Stage"] = "; ".join(cast.pop(person["Opp ID"]))
_, cols = header("Opponents")
edits = []
for r, row in book.rows("Opponents").items():
    if row.get(cols["Opp ID"]) in cast:
        held = [s.strip() for s in str(row.get(cols["Stage"]) or "").split(";") if s.strip()]
        edits.append((r, cols["Stage"], "; ".join(held + cast.pop(row[cols["Opp ID"]]))))
assert not cast, cast
book.set_cells("Opponents", edits)
add("Opponents", people)

# The visitors who have a question on a topic also have to be able to come to that topic's room.
questions = [q for q in rows("Visitor Questions") if q["Bill ID"] in TOPICS]
# Every answer that pleases somebody has to cost something (the content budget): what twelve answers that only gave now cost (drafts).
COST = {"VQ1500 C": "BO26 -1", "VQ1501 C": "BO23 -1", "VQ1505 B": "BO05 -1", "VQ1509 C": "BO26 -1", "VQ1510 B": "BO23 -1", "VQ1512 B": "BO30 -1",
        "VQ1515 B": "BO22 -1", "VQ1516 C": "BO05 -1", "VQ1518 B": "BO22 -1", "VQ1519 B": "BO22 -2", "VQ1520 B": "BO16 -1", "VQ1521 B": "BO25 -1"}
for question in questions:
    for letter in "ABCD":
        cost = COST.pop("%s %s" % (question["Question ID"], letter), None)
        if cost:
            assert "-" not in question["Effects " + letter]
            question["Effects " + letter] += "; " + cost
assert not COST
room_of = {l["Topic"]: s for l in LEVELS for s in (l["Stage ID for Part 1"], l["Stage ID for Part 2"]) if STAGES[s]["Mode"] == "Non-combat"}
_, cols = header("Visitors")
edits = []
for r, row in book.rows("Visitors").items():
    rooms = [room_of[q["Bill ID"]] for q in questions if q["Visitor ID"] == row.get(cols["Visitor ID"])]
    if rooms:
        held = [s.strip() for s in str(row.get(cols["Stage"]) or "").split(";") if s.strip()]
        edits.append((r, cols["Stage"], "; ".join(held + rooms)))
book.set_cells("Visitors", edits)
add("Visitors", rows("Visitors"))
# The column's header had been overwritten with "・" (commit 45db963d), so no Japanese name on this tab reached the game.
first, cols = header("Area Characters")
book.set_cell("Area Characters", first, cols["・"], "Name JP")
locals_ = rows("Area Characters")
for person in locals_:
    person["Name JP"] = person.pop("・")
add("Area Characters", locals_)
add("Visitor Questions", questions)

# --- Lines -------------------------------------------------------------------------------------------------------------------------
REWORDED = {
    "OC15864": ("You would rather offend a town than a foreign ministry. Has the town noticed?",
                "You would rather offend a town than another government. Has the town noticed?"),
    "OC15690": ("Friends, let us not give a poor town a rich man's plumbing.", "Friends, let us not give a poor town a rich owner's plumbing."),
}
player = [c for c in rows("Player Cues") if c["Bill ID"] in TOPICS]
opponent = [c for c in rows("Opponent Cues") if c["Bill ID"] in TOPICS]
for cue in opponent:
    if cue["Cue ID"] in REWORDED:
        old, new = REWORDED[cue["Cue ID"]]
        column = [k for k, v in cue.items() if v == old]
        assert len(column) == 1, cue["Cue ID"]
        cue[column[0]] = new
add("Player Cues", player)
add("Opponent Cues", opponent)
add("Stage Questions", [q for q in rows("Stage Questions") if q["Stage ID"] in STAGES])
add("Transition Dialogue", [t for t in rows("Transition Dialogue") if t["Stage ID"] in STAGES])
add("Transition Cast", [t for t in rows("Transition Cast") if t["Stage ID"] in STAGES])
add("Event Options", [o for o in rows("Event Options") if o["Topic"] in TOPICS])

# --- Trip scenes -------------------------------------------------------------------------------------------------------------------
events = [e for e in rows("Events") if e["Event ID"] in EVENTS]
place = {e["Event ID"]: e["Location"] for e in events}
for event in events:
    if event["Event ID"] == "EV237":     # it comes three weeks after the player is home, as the other four do
        assert event["Flavor Text"].startswith("Two weeks later")
        event["Flavor Text"] = event["Flavor Text"].replace("Two weeks later", "Three weeks later", 1)
add("Events", events)
choices = [c for c in rows("Event Choices") if c["Event ID"] in EVENTS]
for choice in choices:
    choice["Bar Effects"] = choice.pop("Bar Effects (proposal)")
    if str(choice["Commitment"] or "").startswith("Promise") and place[choice["Event ID"]] in CITY.values():
        choice["Location"] = "Capitol"   # a promise made on a trip is kept at home
# Five promises had no scene for keeping them (drafts).
KEPT = {
    ("EV205", "A"): "You told the council in Misawa that you would come back with the letter, and you kept two hours for it. The members want quiet nights, and the shops along the fence want to know what quiet would cost them. You read the rules from Texas aloud, one at a time, and the council marks each one with a yes, a no or a question. By the end there are nine marks on the page, and four of them are questions. You put the page in your bag, and a jar of pickled apples goes in beside it.",
    ("EV209", "A"): "You promised that the water would be tested in public, and you set aside two hours at the laboratory in Sapporo. The refinery has sent a lawyer, the Consumer Advocacy Network has sent three members, and none of them will share a bench. You ask the chemist to read out the number and then to explain it to a person who left chemistry at sixteen. The lawyer writes it down, and so does everyone else. You mail the page to the valley that evening, addressed to the teacher.",
    ("EV221", "A"): "You said that you would go and look at the house, and you kept two hours for the walk through it. The town would like a clinic, the neighbors would like the weeds gone, and the ministry has sent only a form. You go from room to room with the neighbor who had the key, and you write down what is sound and what is not. The list of what is sound is longer. You leave a copy with the mayor and another on the gate, under a drawing of a duck.",
    ("EV229", "A"): "You told the Coast Guard that you would bring the letter in person, and you kept an hour for it. The boat owner asked for care, and the co-ops at home have been asking for names. You read the letter aloud and leave out the harbor, and the officer does not ask for it. The two of you mark the coast on a chart, in pencil, and agree on who else may see it. The chart goes into a locked drawer, and you walk back without the letter.",
    ("EV237", "A"): "You promised the student an answer, and you set aside two hours for the four cabinets. The Taxpayers' Alliance wants every contract listed, and the clerks want to know who will do the listing. You begin with the top drawer and a stepladder, and a clerk begins at the bottom. You meet in the middle, somewhere near the paving contracts. The first page goes to the student that afternoon, with a note that there are more to come.",
}
for choice in choices:
    kept = KEPT.pop((choice["Event ID"], choice["Choice"]), None)
    if kept:
        assert str(choice["Commitment"]).startswith("Promise")
        choice["Promise Kept Text"] = kept
assert not KEPT
add("Event Choices", choices)
for scene in SCENES:
    scene.pop("Region ID")
    scene["Office"] = place[scene["Event ID"]]
add("Decision Scenes", SCENES)

# --- The sites ---------------------------------------------------------------------------------------------------------------------
gifts = rows("Shop")
for gift in gifts:
    gift["Icon"] = None                  # not drawn yet: the plain placeholder
add("Shop", gifts)
sites = rows("Venues")
for site in sites:
    site.pop("Region ID")                # the Zone already says it
    site["Unlock"] = None                # a place abroad is listed only while the player is there
add("Venues", sites)
add("Venue Activities", rows("Venue Activities"))
# The five press halls came with overheard lines but nothing to do there, so the map greyed them out as Coming soon. One thing each,
# built like "Read the wire together" in Tokyo (VA26). Claude's drafts.
PRESS = [
    ("VA51", "VN16", "Take questions on a folding chair", "ACT_READ",
     "You take six questions in ten minutes. The shortest of your answers is the one that everyone writes down."),
    ("VA52", "VN20", "Have a coffee in the courtyard", "ACT_EAT",
     "You arrive with one rumor and leave with four. Two of them are about you, and one of those is flattering."),
    ("VA53", "VN24", "Stand at the espresso counter", "ACT_EAT",
     "You order where the reporters order. By the second cup, somebody has asked you how to spell the name of your district."),
    ("VA54", "VN28", "Attend the afternoon briefing", "ACT_READ",
     "You are given seat thirty-one and question nine. The briefing ends after question eight, and your neighbors share their notes with you."),
    ("VA55", "VN32", "Record a short interview", "ACT_READ",
     "You give the same two-minute answer in three studios. The green tea is as cold as you were promised."),
]
add("Venue Activities", [{"Activity ID": a, "Venue ID": v, "Kind": "act", "Name": n, "Icon": i, "Hours": 1, "Funds": 0, "Per Day": 1,
                          "Rewards": "BO08 +2", "Result Text": t} for a, v, n, i, t in PRESS])
add("Venue Milestones", rows("Venue Milestones"))
lines = rows("Venue Lines")
ticker = [t for t in rows("Office Ticker") if t["condition_type"] == "moment"]
for line in lines:
    if line["Condition Type"] == "moment":
        line["Condition Type"], line["Condition Op"] = "news", None
for line in ticker:
    line["condition_type"], line["condition_op"] = "news", None
add("Venue Lines", lines)
add("Office Ticker", ticker)
moments = rows("Bar Moments")
for moment in moments:
    moment.pop("Ticker ID")
    moment.pop("Overheard Line IDs")
    if moment["Moment ID"] == "MO098":
        moment["Title"] = "A license withdrawn"
add("Bar Moments", moments)

book.append_rows("Text", [{"A": k, "B": b, "C": t, "D": d, "E": NOTE} for k, b, t, d in [
    ("trip.home_waiting", "Trips abroad", "{title} is on {date}, before your flight. Go straight to it, and the hours until then pass.", "title, date"),
    ("trip.home_wait", "Trips abroad", "Go to {date}", "date"),
    ("event.scene_note_abroad", "Decision! scenes", "Mandatory. It is part of your stay in {place}.", "place"),
    ("briefing.bar_effect", "Level briefing", "{bar}: {support} if you win every room in support, {oppose} if you win them opposed.", "bar, support, oppose"),
]])
book.save()
