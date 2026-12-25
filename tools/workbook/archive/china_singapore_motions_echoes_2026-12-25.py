"""China's and Singapore's extremes, the twelve emergency motions, and what comes after a law or around a topic (2026-12-25, Cameron).

Six files of the content team, read into one JSON: F = the five-region package (topics, bills, rooms and levels sent earlier), CHN / SGP = the
extremes' lines, MOT = the emergency motions, LAW = the echoes of a law, TOP = the lines about a topic.

Run once:  python3 tools/workbook/archive/china_singapore_motions_echoes_2026-12-25.py <packages.json>
"""
import json
import re
import sys

sys.path.insert(0, "tools/workbook")
from attach_tools import derive_stage_attaches  # noqa: E402
from wbx import WB, col2n, n2col  # noqa: E402

packages = json.load(open(sys.argv[1]))
book = WB("design/Game_Workbook.xlsx")
COUNTRIES = ("CHN", "SGP")
TOPICS_F = {"TP106", "TP107", "TP111", "TP112"}
BILLS_F = {"BI83", "BI84", "BI85", "BI86"}
FOLDERS = {"EV230": ("DS176", "DS114"), "EV231": ("DS177", "DS117"), "EV238": ("DS178", "DS120"), "EV239": ("DS179", "DS123")}
NOTE = "Claude draft, 2026-12-25"
MULTI = ("Event Choices", "Floor Vote Party Positions", "Vote Influence Cues", "Event Options", "Level Intro Cues", "Level Intro Thoughts")


def rows(package, tab):
    table = packages[package].get(tab)
    if not table:
        return []
    head = [str(h) for h in table[0]]
    return [{k: (None if v in ("N/A", "") else v) for k, v in zip(head, r)} for r in table[1:]]


# Yū Teo's name and sex, and Lin Yuxuan's, follow the pictures (Cameron, 2026-12-25); the files were written before.
PEOPLE = [("Adeline Teo", "Yū Teo"), ("Adeline", "Yū"), ("tonnes", "tons"), ("tonne", "ton"),
          ("There are three new women on your party's list, and a candidate of long standing has been moved down to its last line. The candidate has",
           "Three candidates have joined your party's list under the new Act, and one of long standing has been moved down to its last line. That candidate has"),
          ("which of his own six signatures he would keep", "which of her own six signatures she would keep"),
          ("He answers by return. He would keep two", "She answers by return. She would keep two"),
          ("At that price, she writes, they", "At that price, he writes, they"), ("which rules she would change", "which rules he would change"),
          ("There are eleven, she writes, and she has argued about nine of them for years. She encloses", "There are eleven, he writes, and he has argued about nine of them for years. He encloses"),
          ("She sends a page before the hour is out", "He sends a page before the hour is out")]
REWORD = {}
for package in COUNTRIES:
    for line in rows(package, "Reworded Lines"):
        REWORD[(line["Row ID"], line["Column"])] = (line["Old"], line["New"])


def reworded(row, key):
    for column in list(row):
        change = REWORD.pop((key, column), None)
        if change:
            assert change[0] == row[column], (key, column, row[column], change[0])
            row[column] = change[1]
        if isinstance(row[column], str):
            for a, b in PEOPLE:
                row[column] = re.sub(r"\b%s\b" % re.escape(a), b, row[column])
    return row


def header(sheet):
    found = book.rows(sheet)
    first = min(found)
    return first, {str(v).strip(): c for c, v in found[first].items() if v}


counts = {}


def add(sheet, new, drop=()):
    first, cols = header(sheet)
    key = min(cols.values(), key=col2n)
    held = {r.get(key) for r in book.rows(sheet).values()} if sheet not in MULTI else set()
    lines = []
    for values in new:
        values = {h: v for h, v in values.items() if h not in drop and v is not None}
        missing = [h for h in values if h not in cols]
        assert not missing, (sheet, missing)
        line = {cols[h]: v for h, v in values.items()}
        assert not held or line.get(key) not in held, (sheet, line.get(key))
        lines.append(line)
    book.append_rows(sheet, lines, key)
    counts[sheet] = counts.get(sheet, 0) + len(lines)


# --- China and Singapore: topics, levels, rooms ----------------------------------------------------------------------------------------------
topics = [reworded(t, t["Topic ID"]) for t in rows("F", "Topics") if t["Topic ID"] in TOPICS_F]
for topic in topics:
    assert all(v in ("Supportive", "Neutral", "Opposed") for h, v in topic.items() if "(PT0" in h)
    for field in ("Who Gains", "Who Pays"):    # "craftspeople", not "makers" (Cameron, 2026-12-25)
        topic[field] = re.sub(r"^Makers who", "Workshops that", topic[field])
add("Topics", topics, drop=("Check (Claude)",))

SLOTS = ["Stage ID for Part %d" % n for n in range(1, 11)]
levels = [l for l in rows("F", "Levels") if l["Topic"] in TOPICS_F or any(l.get(s) in BILLS_F for s in SLOTS)]
assert len(levels) == 8, [l["Level ID"] for l in levels]
wanted = {l[s] for l in levels for s in SLOTS if l[s]}
stages = {s["Stage ID"]: s for s in rows("F", "Stages") if s["Stage ID"] in wanted}
_, cols = header("Stages")
game = {r.get(cols["Stage ID"]): r for r in book.rows("Stages").values()}


def xp_of(stage_id):
    return (stages[stage_id]["Win ΔXP"] or 0) if stage_id in stages else float(game.get(stage_id, {}).get(cols["Win ΔXP"]) or 0)


for stage in stages.values():      # as the other four countries' floor debates
    if stage["Background ID"] == "ST267":
        stage["Background ID"] = game["ST267"][cols["Background ID"]]
    if stage.get("Stage Type") == "Floor Debate":
        for name in ("Win ΔYen", "Win ΔXP", "Loss Ends Level", "Time Units"):
            stage[name] = game["ST676"][cols[name]]
for level in levels:
    own = [level[s] for s in SLOTS if level[s] in stages]
    for side in ("Bar Effects (Support)", "Bar Effects (Oppose)"):
        extra = level.pop(side, None)
        if extra:
            bar, points = extra.split()
            held_bar, held = stages[own[-1]][side].split()
            assert bar == held_bar
            stages[own[-1]][side] = "%s %+d" % (bar, int(held) + int(points))
    people = [p.strip() for p in str(level.get("Visit Members") or "").split(";")]
    if "ST260" in [level[s] for s in SLOTS]:
        level["Visit Members"] = people[-1]
    else:
        assert "ST261" not in [level[s] for s in SLOTS]
        level["Visit Members"] = level["Visit Topic"] = None
    tier = int(level["Level Tier"] or 0)
    if tier:
        level["Bonus  Win Range ΔXP"] = int(sum(xp_of(level[s]) for s in SLOTS if level[s]) * (0.10 if tier == 1 else 0.25) + 0.5)
    level["Needs Discovery (Yes/No)"] = "Yes"
add("Levels", levels, drop=("Region ID",))

bills = {b["Bill ID"]: reworded(b, b["Bill ID"]) for b in rows("F", "Floor Vote Bills") if b["Bill ID"] in BILLS_F}
model = {h: game["ST682"].get(c) for h, c in cols.items()}
for bill in bills.values():
    room = bill["Amendment Stage"]
    assert re.fullmatch(r"ST89[0-3]", room), room
    stages[room] = dict(model, **{"Stage ID": room, "Stage (EN)": "Amendment Debate on the " + bill["Bill Name (EN)"], "Stage (JP)": None, "Romaji": None})

PROTAGONISTS = {"OP06", "OP22", "OP35", "OP40"}
cast, speakers, way_in = {}, {}, []
for package in COUNTRIES:
    for row in rows(package, "Room Cast"):
        assert row["Opponent ID"] not in PROTAGONISTS
        cast.setdefault(row["Stage ID"], []).append(row["Opponent ID"])
    for row in rows(package, "Transition Cast"):
        way_in.append(reworded(row, row["Transition Cast ID"]))
        speakers.setdefault(row["Stage ID"], []).append(row["Character ID"])
for room in cast:
    assert room in stages, room
for room, stage in stages.items():
    assert (stage["Mode"] == "Combat") == (room in cast), (room, stage["Mode"])
for room, two in speakers.items():
    assert all(p in cast[room] for p in two), (room, two)
    if len(two) == 2 and float(str(stages[room]["Opponent Count"]).split("-")[-1]) >= 2:
        stages[room]["Transition Speaker Count"] = 2
add("Stages", list(stages.values()), drop=("Region ID", "Site", "Site (Venue ID)", "Lines written", "Note"))

first, cols = header("Affinity")
at = max(col2n(c) for c in cols.values())
line_of = {row.get("A"): r for r, row in book.rows("Affinity").items()}
SUITS = [r[0] for r in packages["F"]["Affinity"][1:]]
scores = {(room, row[0]): score for row in packages["F"]["Affinity"][1:] for room, score in zip(packages["F"]["Affinity"][0][1:], row[1:])}
for bill in bills.values():
    for suit in SUITS:
        scores[(bill["Amendment Stage"], suit)] = float(book.rows("Affinity")[line_of[suit]][cols["ST682"]])
new_rooms = [s for s in stages if (s, SUITS[0]) in scores]
edits = []
for n, room in enumerate(new_rooms, at + 1):
    edits.append((first, n2col(n), room))
    edits += [(line_of[suit], n2col(n), scores[(room, suit)]) for suit in SUITS]
book.set_cells("Affinity", edits)
print("rooms with no affinity column:", sorted(set(stages) - set(new_rooms)))
here = {l["Level ID"] for l in levels}
for tab in ("Level Intro Cues", "Level Intro Thoughts"):
    add(tab, [r for r in rows("F", tab) if r["Level ID"] in here])

# --- Who sits where ---------------------------------------------------------------------------------------------------------------------------
rooms_of = {}
for room, people in cast.items():
    for person in people:
        rooms_of.setdefault(person, []).append(room)
guests = {}
for package in COUNTRIES:
    for row in rows(package, "Attach List"):
        assert row["Change"] == "Add" and row["Stage ID"] in stages, row
        guests.setdefault(row["Visitor ID"], []).append(row["Stage ID"])
for sheet, id_name, found in (("Opponents", "Opp ID", rooms_of), ("Visitors", "Visitor ID", guests)):
    _, cols = header(sheet)
    edits = []
    for r, row in book.rows(sheet).items():
        if row.get(cols[id_name]) in found:
            held = [s.strip() for s in str(row.get(cols["Stage"]) or "").split(";") if s.strip()]
            edits.append((r, cols["Stage"], "; ".join(held + [s for s in found.pop(row[cols[id_name]]) if s not in held])))
    assert not found, (sheet, found)
    book.set_cells(sheet, edits)
add("Visitor Questions", [reworded(q, q["Question ID"]) for p in COUNTRIES for q in rows(p, "Visitor Questions")])

FAMILY = {"Lobbyist Meeting": "ST20", "Policy Study": "ST21", "Floor Debate": "ST02"}
topical = {l[s] for l in levels if l["Topic"] for s in SLOTS}
sources = {room: FAMILY[s["Stage Type"]] for room, s in stages.items() if room not in topical and s.get("Stage Type") in FAMILY}
for sheet in ("Opponent Cues", "Player Cues", "Stage Questions"):
    _, cols = header(sheet)
    found, reach = derive_stage_attaches(book.rows(sheet), cols["Stage ID"], cols["Bill ID"], cols["Component ID"], sources)
    assert all(reach.values()), reach
    book.set_cells(sheet, [(r, cols["Stage ID"], text) for r, text in found.items()])

for tab, key in (("Opponent Cues", "Cue ID"), ("Player Cues", "Cue ID"), ("Stage Questions", "Q ID"), ("Transition Dialogue", "Transition Dialogue ID"),
                 ("Event Options", "Option ID")):
    add(tab, [reworded(r, r[key]) for p in COUNTRIES for r in rows(p, tab)])
add("Transition Cast", way_in)

# --- The four bills -------------------------------------------------------------------------------------------------------------------------------
add("Floor Vote Bills", list(bills.values()))
add("Floor Vote Party Positions", [reworded(p, "%s %s" % (p["Bill ID"], p["Party ID"])) for p in rows("F", "Floor Vote Party Positions") if p["Bill ID"] in bills])
add("Law Effects", [l for l in rows("F", "Law Effects") if l["Bill ID"] in bills])
add("Vote Influence Cues", [reworded(v, None) for v in rows("F", "Vote Influence Cues") if v["Bill ID"] in bills])
documents = [reworded(d, d["Doc ID"]) for d in rows("F", "Library Documents") if str(d["Unlock Value"]).split()[0] in bills]
for document in documents:
    document["Note"] = "Content team, 2026-12-24 (a draft for Cameron)"    # a Note that begins with "Draft" would hide the page
add("Library Documents", documents)
ticker = [t for t in rows("F", "Office Ticker") if t["condition_type"] == "law" and t["condition_target"] in bills]
twice = {t["condition_target"] for t in ticker if t["condition_op"] == "amended"}
for line in ticker:
    if line["condition_op"] == "passed" and line["condition_target"] in twice:
        line["condition_op"] = "unamended"
add("Office Ticker", ticker)
assert not REWORD, REWORD

# --- The emergency motions --------------------------------------------------------------------------------------------------------------------------
motions = rows("MOT", "Floor Vote Bills")
add("Floor Vote Bills", motions)
add("Floor Vote Party Positions", rows("MOT", "Floor Vote Party Positions"))
add("Law Effects", rows("MOT", "Law Effects"))
_, cols = header("Stage Questions")            # the sixteen floor-debate questions: the team's take the place of Claude's drafts
JAPAN = {"ST715": "ST787", "ST719": "ST791"}   # Japan's rooms moved when they were imported
for question in rows("MOT", "Stage Questions"):
    r = book.find_row("Stage Questions", question["Q ID"])
    room = JAPAN.get(question["Stage ID"], question["Stage ID"])
    assert book.rows("Stage Questions")[r][cols["Stage ID"]] == room, (question["Q ID"], room)
    book.set_cells("Stage Questions", [(r, cols[h], room if h == "Stage ID" else v) for h, v in question.items() if h != "Q ID"])

# --- Scenes -----------------------------------------------------------------------------------------------------------------------------------------
PARTS = COUNTRIES + ("MOT", "LAW")
events = [reworded(e, None) for p in PARTS for e in rows(p, "Events")]
choices = [reworded(c, None) for p in PARTS for c in rows(p, "Event Choices")]
scenes = [s for p in PARTS for s in rows(p, "Decision Scenes")]
events += [reworded(e, None) for e in rows("F", "Events") if e["Event ID"] in FOLDERS]
opened = {}
for choice in rows("F", "Event Choices"):
    if choice["Event ID"] in FOLDERS:
        if "Bar Effects (proposal)" in choice:
            choice["Bar Effects"] = choice.pop("Bar Effects (proposal)")
        if choice.get("Unlocks Level"):
            opened.setdefault(choice["Event ID"], {})[choice["Choice"]] = [l.strip() for l in choice.pop("Unlocks Level").split(";")]
        choices.append(reworded(choice, None))
by_scene = {s["Scene ID"]: s for s in scenes}
by_event = {e["Event ID"]: e for e in events}
letters = {}
for choice in choices:
    letters.setdefault(choice["Event ID"], []).append(choice["Choice"])
for event_id, (scene_id, again) in FOLDERS.items():
    of = opened.pop(event_id)
    names = next(iter(of.values()))
    assert all(v == names for v in of.values())
    unlocks = "; ".join("unlock:%s@%s" % (l, ",".join(sorted(of))) for l in names)
    scenes.append({"Scene ID": scene_id, "Event ID": event_id, "Kind": "Mandatory", "Office": "Capitol", "Card": "Decision", "Activates": unlocks,
                   "Notes": NOTE + ". Opens when its bar enters the extreme (Bar Extremes tab)."})
    second = by_scene[again]
    assert sorted(re.findall(r"LV\d+", second["Activates"])) == sorted(names), (second, names)
    by_scene[again].update({"Follows": scene_id, "Delay": 21, "Follow If": "; ".join(x for x in letters[event_id] if x not in of)})
assert not opened, opened
announce = {}      # law -> the event that announces the motion to end it
for scene in rows("MOT", "Decision Scenes"):
    if scene.get("After Law"):
        kept = by_scene[scene["Scene ID"]]
        announce[scene["After Law"].split()[0]] = scene["Event ID"]
        kept["After Law"] = None                       # the bar opens it (Bar Extremes tab), not a wait after the vote
        kept["Notes"] = "The announcement. Opens when its bar is back at Overturned At and the law is in force (Bar Extremes tab)."
        by_event[scene["Event ID"]]["Trigger"] = "Bar Extreme"
add("Events", events)
add("Event Choices", choices)
add("Decision Scenes", scenes)
add("Text", rows("LAW", "Text"))

_, cols = header("Bar Extremes")
order = iter(FOLDERS)
for r, row in book.rows("Bar Extremes").items():
    if not str(row.get(cols["Bar ID"]) or "").startswith("BR0"):
        continue
    edits = [(r, cols["Overturn Event ID"], announce.pop(row[cols["Bill ID"]])), (r, cols["Active"], "Yes")]
    if row[cols["Bar ID"]] in ("BR05", "BR06"):
        event_id = next(order)
        assert row.get(cols["Folder Event ID"]) in (None, "", event_id)
        edits.append((r, cols["Folder Event ID"], event_id))
    book.set_cells("Bar Extremes", edits)
assert not announce and next(order, None) is None, announce

# --- After a law, before a vote, around a topic --------------------------------------------------------------------------------------------------------
add("Office Ticker", [reworded(t, None) for t in rows("LAW", "Office Ticker")])
add("Venue Lines", [reworded(v, None) for v in rows("LAW", "Venue Lines")])
_, cols = header("Office Ticker")
for change in rows("LAW", "Condition Changes"):
    r = book.find_row("Office Ticker", change["ticker_id"])
    row = book.rows("Office Ticker")[r] if r else {}
    assert row.get(cols["condition_op"]) == "passed" and row.get(cols["text_en"]) == change["Line (unchanged)"], change
    book.set_cell("Office Ticker", r, cols["condition_op"], "unamended")
index = {}
for topic in rows("TOP", "Topic Index"):
    for cell in ("Ticker lines", "Area lines"):
        index.update({line.strip(): topic["Topic ID"] for line in topic[cell].split(",")})
news, talk = rows("TOP", "Office Ticker"), rows("TOP", "Venue Lines")
for line in news:
    line.update({"condition_type": "topic", "condition_target": index.pop(line["ticker_id"])})
for line in talk:
    line.update({"Condition Type": "topic", "Condition Target": index.pop(line["Line ID"])})
assert not index, index
add("Office Ticker", [reworded(t, None) for t in news])
add("Venue Lines", [reworded(v, None) for v in talk])
# --- The later copy of the files already in the game (2026-12-25) ------------------------------------------------------------------------------------
def change(sheet, key, column, old, new, choice=None):
    _, cols = header(sheet)
    of = [r for r, row in book.rows(sheet).items() if row.get("A") == key and (choice is None or row.get(cols["Choice"]) == choice)]
    assert len(of) == 1 and book.rows(sheet)[of[0]][cols[column]] == old, (sheet, key, column)
    book.set_cell(sheet, of[0], cols[column], new)


SPEAKER = [   # Speaker Namu is decisive and intentional (Cameron)
    ("EV309", "A", "You sign, and the bell rings, although nobody rang it. Speaker Namu says that it is a good omen or a loose wire.",
     "You sign, and the bell rings, although nobody rang it. Speaker Namu says, \"Good. Next,\" and sends the page to be printed."),
    ("EV309", "B", "It takes until ten, and there are nine versions. The line reads: members shall be given examples. The Speaker goes home by the slow "
     "train, and makes notes on all of you.",
     "It takes until ten, and there are nine versions. The Speaker reads the ninth once, and says that it is the one. The line reads: members shall "
     "be given examples. She had let her train go at six."),
    ("EV311", "B", "She has the page in her bag, it seems, and a pencil behind her ear. She crosses out one word before you have finished your sentence.",
     "She takes out the page, crosses out one word and writes another above it, in ink. \"Examples,\" she says. It is done before you have finished "
     "your sentence."),
    ("EV312", "B", "Speaker Namu stands in front of it for a long time. In the afternoon three members ask if the red can be cut out.",
     "Speaker Namu reads it once, from end to end, and has it framed. In the afternoon three members ask if the red can be cut out. She says that it "
     "cannot."),
]
for event_id, letter, old, new in SPEAKER:
    change("Event Choices", event_id, "Result Text", old, new, letter)
change("Opponent Cues", "OC17379", "Cue 1", "Divide them by asking about peanuts.", "Say the word nut, and see which of them sits up.")
change("Opponent Cues", "OC17382", "Cue 3", "I'm told both sides have offered me the plum.", "I'm told there's a pot of plum with my name on the lid.")
change("Opponent Cues", "OC18360", "Cue 4", "How much ice melts between Hachinohe and Hakodate in August? I asked a man with a thermometer.",
       "How much ice melts between Hachinohe and Hakodate in August? I asked a driver with a thermometer.")
for column in ("Response - Wrong", "Response C"):
    change("Visitor Questions", "VQ1591", column, "I did, once. A very polite man gave me a hat.", "I did, once. A very polite guard gave me a hat.")
change("Visitor Questions", "VQ1595", "Question text", "I open crates for a living. I have found a snake, a wedding dress and a man's lunch. With one inspection, "
       "who finds the snake?", "I open crates for a living. I have found a snake, a wedding dress and a sandwich. With one inspection, who finds the snake?")
change("Visitor Questions", "VQ1612", "Reaction B", "Looks interested in spite of {them}self.", "Looks interested in spite of {themself}.")
for column in ("Response - Right", "Response A"):
    change("Visitor Questions", "VQ1700", column, "Then I would like the officer's number on the wall, next to the oven man's.",
           "Then I would like the officer's number on the wall, next to the oven repairer's.")

add("Balance", [
    {"Lever": "Talk: Topics per Day", "Value": 5, "Note": "How many topics with an open level are the talk of the day (2026-12-25, Cameron). Only their ticker "
     "lines and hallway lines play; the set changes every day."},
    {"Lever": "Talk: Bills per Day", "Value": 5, "Note": "The same for open bills that have no result yet: their lines before the vote."},
])
book.save()
for sheet, n in counts.items():
    print("%-28s %5d rows" % (sheet, n))
