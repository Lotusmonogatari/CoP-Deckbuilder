"""Tokyo's freshman and committee trips, and the extremes of the bars of Japan, the USA, Peru and Italy (2026-12-25, Cameron).

Eight files of the content team, read into one JSON: J = the Japan alignment package, F = the five-region package, B1 = Batch 1 (Tokyo),
B2A = Japan's extremes, USA / PER / ITA = Batch 2B, B3 = the committee trips. China's and Singapore's extremes wait for their lines.

Japan's package was numbered against an older workbook, so its numbers move to the blocks kept for it; the batches that go with it (B1, B2A,
B3) name rooms and items by the package's own numbers and move with it.

Run once:  python3 tools/workbook/archive/tokyo_and_extremes_2026-12-25.py <packages.json>
"""
import json
import re
import sys

sys.path.insert(0, "tools/workbook")
from attach_tools import derive_stage_attaches  # noqa: E402
from wbx import WB, col2n, n2col  # noqa: E402

NOTE = "Claude draft, 2026-12-25"
packages = json.load(open(sys.argv[1]))
book = WB("design/Game_Workbook.xlsx")
COUNTRIES = ("USA", "PER", "ITA")
WITH_JAPAN = ("J", "B1", "B2A", "B3")
# The five-region package's parts that are ready: topics, bills and folder events of the three countries whose lines have come.
TOPICS_F = {"TP91", "TP92", "TP96", "TP97", "TP101", "TP102"}
BILLS_F = {"BI77", "BI78", "BI79", "BI80", "BI81", "BI82"}
FOLDERS_F = {"EV206", "EV207", "EV214", "EV215", "EV222", "EV223"}

# --- Numbers -----------------------------------------------------------------------------------------------------------------------------
MOVED = [("ST", 681, 719, 72), ("SH", 45, 58, 6), ("PL", 11808, 12563, 2592), ("OC", 12320, 12661, 2549), ("S", 11869, 11988, 576),
         ("VQ", 1414, 1445, 35), ("TD", 4538, 4597, 368), ("TK", 231, 274, 35), ("LD", 184, 185, 72), ("HT", 45, 47, 3), ("EV", 157, 158, 38)]


def moved(value):
    """A cell of Japan's files with every number moved to where the game keeps it."""
    if not isinstance(value, str):
        return value

    def one(match):
        for prefix, first, last, by in MOVED:
            if match[1] == prefix and first <= int(match[2]) <= last:
                return "%s%d" % (prefix, int(match[2]) + by)
        return match[0]
    return re.sub(r"\b(ST|SH|PL|OC|S|VQ|TD|TK|LD|HT|EV)(\d+)\b", one, value)


def rows(package, tab):
    table = packages[package].get(tab)
    if not table:
        return []
    head = [str(h) for h in table[0]]
    out = [{k: (None if v in ("N/A", "") else v) for k, v in zip(head, r)} for r in table[1:]]
    if package in WITH_JAPAN:
        out = [{k: (v if k in ("Old", "New", "Why") else moved(v)) for k, v in r.items()} for r in out]
    return out


# --- Rewording what was already sent --------------------------------------------------------------------------------------------------------
REWORD = {}   # (row, column) -> (old, new)
for package in ("B1", "B2A", "B3") + COUNTRIES:
    for line in rows(package, "Reworded Lines"):
        REWORD[(line["Row ID"], line["Column"])] = [line["Old"], line["New"]]
# Small words of Claude's own passes (American spelling; an answer that promises must cost a promise).
TONNES = {"tonnes": "tons", "tonne": "ton", "Tonnes": "Tons"}


def reworded(row, key):
    for column in list(row):
        change = REWORD.pop((key, column), None)
        if change:
            old, new = change
            assert moved(old) == row[column], (key, column, row[column], old)
            row[column] = moved(new)
        if isinstance(row[column], str):
            for a, b in TONNES.items():
                row[column] = re.sub(r"\b%s\b" % a, b, row[column])
    return row


# --- Writing ------------------------------------------------------------------------------------------------------------------------------
def header(sheet):
    found = book.rows(sheet)
    first = min(found)
    return first, {str(v).strip(): c for c, v in found[first].items() if v}


counts = {}


def add(sheet, new, drop=()):
    first, cols = header(sheet)
    key = min(cols.values(), key=col2n)
    held = {r.get(key) for r in book.rows(sheet).values()} if key == "A" and sheet not in (
        "Event Choices", "Floor Vote Party Positions", "Vote Influence Cues", "Event Options", "Level Intro Cues", "Level Intro Thoughts") else set()
    lines = []
    for values in new:
        values = {h: v for h, v in values.items() if h not in drop and v is not None}
        missing = [h for h in values if h not in cols]
        assert not missing, (sheet, missing)
        line = {cols[h]: v for h, v in values.items()}
        assert line.get(key) not in held or key != "A" or not held, (sheet, line.get(key))
        lines.append(line)
    book.append_rows(sheet, lines, key)
    counts[sheet] = counts.get(sheet, 0) + len(lines)


def new_column(sheet, name):
    first, cols = header(sheet)
    if name not in cols:
        book.set_cell(sheet, first, n2col(max(col2n(c) for c in cols.values()) + 1), name)


new_column("Decision Scenes", "Protagonist")

# --- Topics -------------------------------------------------------------------------------------------------------------------------------
stand = {}
for package in ("B1", "B2A", "B3"):
    for row in rows(package, "Topics (J to O)"):
        stand[row["Topic ID"]] = {h: v for h, v in row.items() if "(PT0" in h}
topics = []
for topic in rows("J", "Topics"):
    topic.update(stand.pop(topic["Topic ID"]))
    topics.append(reworded(topic, topic["Topic ID"]))
topics += [reworded(t, t["Topic ID"]) for t in rows("F", "Topics") if t["Topic ID"] in TOPICS_F]
for topic in topics:
    assert all(topic["%s" % h] in ("Supportive", "Neutral", "Opposed") for h in topic if "(PT0" in h) and len([h for h in topic if "(PT0" in h]) == 6
    topic.pop("Check (Claude)", None)
assert not stand
add("Topics", topics)
IDS = {t["Topic ID"] for t in topics} | {"BI75", "BI76"} | BILLS_F
REWORD.pop(("TP91 PT03", "Reason"))     # the reasons are for reference and are not in the workbook

# --- Levels and rooms ---------------------------------------------------------------------------------------------------------------------
levels = rows("J", "Levels") + [l for l in rows("F", "Levels") if l["Topic"] in TOPICS_F or any(l.get("Stage ID for Part %d" % n) in BILLS_F for n in range(1, 11))]
SLOTS = ["Stage ID for Part %d" % n for n in range(1, 11)]
wanted = {l[s] for l in levels for s in SLOTS if l[s]}
stages = {s["Stage ID"]: s for s in rows("J", "Stages") + rows("F", "Stages") if s["Stage ID"] in wanted}
first, cols = header("Stages")
game = {r.get(cols["Stage ID"]): r for r in book.rows("Stages").values()}


def xp_of(stage_id):
    if stage_id in stages:
        return stages[stage_id]["Win ΔXP"] or 0
    return float(game.get(stage_id, {}).get(cols["Win ΔXP"]) or 0)


# The Japan package names the room each of its own was copied from; where it left the kind of room or the committee blank, the source has it.
SOURCE = {moved(a): b for a, b in re.findall(r"(ST\d+)<-(ST\d+)", next(r["Detail"] for r in rows("J", "README") if r["Item"] == "Cloned source rooms"))}
for stage_id, source in SOURCE.items():
    # rows() has moved the numbers of the README too, and moving twice changes nothing: the new numbers are outside the old block
    for name in ("Stage Type", "Committee"):
        if not stages[stage_id].get(name):
            stages[stage_id][name] = game[source].get(cols[name])
# Six walkabout rooms name their source as their picture; they show what the source shows. A bill's floor debate is as short, and pays, as the last four are.
for stage in stages.values():
    if stage["Background ID"] == "ST267":
        stage["Background ID"] = game["ST267"][cols["Background ID"]]
    if stage.get("Stage Type") == "Floor Debate":
        for name in ("Win ΔYen", "Win ΔXP", "Loss Ends Level", "Time Units"):
            stage[name] = game["ST676"][cols[name]]
COLLEAGUES = {}    # level -> the colleague of its Convince Your Colleague room
for level in levels:
    own = [level[s] for s in SLOTS if level[s] in stages]
    # The level's own point for finishing goes to its last room, so one column (on Stages) holds everything a bar gets from a level.
    for side in ("Bar Effects (Support)", "Bar Effects (Oppose)"):
        extra = level.pop(side, None)
        if extra:
            bar, points = extra.split()
            held_bar, held = stages[own[-1]][side].split()
            assert bar == held_bar
            stages[own[-1]][side] = "%s %+d" % (bar, int(held) + int(points))
    for stage_id in own:
        assert stages[stage_id].get("Stage Type") != "Committee" or stages[stage_id].get("Committee"), stage_id
    people = [p.strip() for p in str(level.get("Visit Members") or "").split(";")]
    if "ST260" in [level[s] for s in SLOTS]:
        # One visit, one member. The package names OP55 first in all eight, so the second name comes, and each country has a face of its own.
        level["Visit Members"] = people[-1]
    else:
        # A trip's study level: a talk with one colleague of the delegation about the topic, with no bill and no visit before it.
        if "ST261" in [level[s] for s in SLOTS]:
            COLLEAGUES[level["Level ID"]] = ([level[s] for s in SLOTS].index("ST261") + 1, people[0])
        level["Visit Members"] = level["Visit Topic"] = None
    tier = int(level["Level Tier"] or 0)
    if tier:
        share = 0.10 if tier == 1 else 0.25
        level["Bonus  Win Range ΔXP"] = int(sum(xp_of(level[s]) for s in SLOTS if level[s]) * share + 0.5)
    level["Needs Discovery (Yes/No)"] = "Yes"    # an invitation opens a trip's levels, a folder the levels of an extreme
add("Levels", levels, drop=("Region ID",))

# A room of its own for each bill's Amendment Debate, built like the four that are in the game (ST682).
bills = {b["Bill ID"]: b for b in rows("J", "Floor Vote Bills") + rows("F", "Floor Vote Bills") if b["Bill ID"] in {"BI75", "BI76"} | BILLS_F}
for change in rows("B2A", "Amendments"):
    bills[change["Bill ID"]].update({"Amendment Text": change["Amendment Text"], "Amendment Stage": change["Amendment Stage"]})
MONTHS = "exempts Yezo's harvest months from free trade in food"
assert MONTHS in bills["BI80"]["Amendment Text"]
bills["BI80"]["Amendment Text"] = bills["BI80"]["Amendment Text"].replace(
    MONTHS, "keeps December to April, when Yezo's greenhouses harvest, out of free trade in food")    # Cameron, 2026-12-25
model = {h: game["ST682"].get(c) for h, c in cols.items()}
for bill_id, bill in bills.items():
    reworded(bill, bill_id)
    room = bill["Amendment Stage"]
    assert re.fullmatch(r"ST88[2-9]", room), room
    stages[room] = dict(model, **{"Stage ID": room, "Stage (EN)": "Amendment Debate on the " + bill["Bill Name (EN)"], "Stage (JP)": None, "Romaji": None})

# --- Who sits where -----------------------------------------------------------------------------------------------------------------------
PROTAGONISTS = {"OP06", "OP22", "OP35", "OP40"}    # never seated in a room that any protagonist can enter
cast = {}
for package in ("J", "B1", "B2A", "B3") + COUNTRIES:
    here = {}
    for row in rows(package, "Room Cast"):
        if row["Opponent ID"] not in PROTAGONISTS:
            here.setdefault(row["Stage ID"], []).append(row["Opponent ID"])
    cast.update(here)                    # a later file's list replaces the package's
for room in cast:
    assert room in stages, room
for room, stage in stages.items():
    assert (stage["Mode"] == "Combat") == (room in cast), room

speakers = {}
way_in = []
for package in ("J", "B1", "B2A", "B3") + COUNTRIES:
    for row in rows(package, "Transition Cast"):
        reworded(row, {v: k for k, v in (("TC1556", "TC1556"), ("TC1564", "TC1564"))}.get(row["Transition Cast ID"], row["Transition Cast ID"]))
        way_in.append(row)
        speakers.setdefault(row["Stage ID"], []).append(row["Character ID"])
for room, two in speakers.items():
    unseated = [p for p in two if p not in cast[room]]
    if unseated:
        print("speaks on the way in but does not sit in the room:", room, unseated)
    elif len(two) == 2 and float(str(stages[room]["Opponent Count"]).split("-")[-1]) >= 2:
        stages[room]["Transition Speaker Count"] = 2
add("Stages", list(stages.values()), drop=("Region ID", "Site", "Site (Venue ID)", "Lines written", "Note"))

first, cols = header("Affinity")
at = max(col2n(c) for c in cols.values())
line_of = {row.get("A"): r for r, row in book.rows("Affinity").items()}
edits = []
scores = {}
for package in ("J", "F"):
    for row in packages[package]["Affinity"][1:]:
        for room, score in zip(packages[package]["Affinity"][0][1:], row[1:]):
            scores[(moved(room) if package == "J" else room, row[0])] = score
SUITS = [r[0] for r in packages["J"]["Affinity"][1:]]
for bill in bills.values():
    for suit in SUITS:
        scores[(bill["Amendment Stage"], suit)] = float(book.rows("Affinity")[line_of[suit]][cols["ST682"]])
new_rooms = [s for s in stages if (s, SUITS[0]) in scores]
for n, room in enumerate(new_rooms, at + 1):
    edits.append((first, n2col(n), room))
    for suit in SUITS:
        edits.append((line_of[suit], n2col(n), scores[(room, suit)]))
book.set_cells("Affinity", edits)
print("rooms with no affinity column:", sorted(set(stages) - set(new_rooms)))

here = {l["Level ID"] for l in levels}
for tab in ("Level Intro Cues", "Level Intro Thoughts"):
    add(tab, [r for p in "JF" for r in rows(p, tab) if r["Level ID"] in here])

# --- People -------------------------------------------------------------------------------------------------------------------------------
rooms_of = {}
for room, people in cast.items():
    for person in people:
        rooms_of.setdefault(person, []).append(room)
ayane = rows("J", "Opponents")[0]
ayane["Stage"] = "; ".join(sorted(rooms_of.pop("OP160")))
for slot, person in COLLEAGUES.values():      # the pinned colleague must be one who can sit in the room
    rooms_of.setdefault(person, []).append("ST261")
_, cols = header("Opponents")
edits = []
for r, row in book.rows("Opponents").items():
    person = row.get(cols["Opp ID"])
    if person in rooms_of:
        held = [s.strip() for s in str(row.get(cols["Stage"]) or "").split(";") if s.strip()]
        edits.append((r, cols["Stage"], "; ".join(held + rooms_of.pop(person))))
assert not rooms_of, rooms_of
book.set_cells("Opponents", edits)
add("Opponents", [ayane])

questions = [reworded(q, q["Question ID"]) for p in ("J", "B1", "B2A", "B3") + COUNTRIES for q in rows(p, "Visitor Questions")]
for question in questions:        # an answer that pleased two organizations and cost nothing now pleases the first
    for letter in "ABCD":
        gains = str(question.get("Effects " + letter) or "").split("; ")
        if len(gains) == 2 and all(g.endswith(" +1") for g in gains) and not question.get("Commitment " + letter):
            question["Effects " + letter] = gains[0]
office = {}
for level in levels:
    names = [level["Topic"]] + [level[s] for s in SLOTS if level[s] and level[s].startswith("BI")]
    for s in SLOTS:
        if level[s] in stages and stages[level[s]]["Mode"] == "Non-combat":
            office.update({n: level[s] for n in names if n})
comes = {}
for question in questions:
    comes.setdefault(question["Visitor ID"], set()).add(office[question["Bill ID"]])
guest = rows("J", "Visitors")[0]
guest["Stage"] = "; ".join(sorted(comes.pop("VI199")))
_, cols = header("Visitors")
edits = []
for r, row in book.rows("Visitors").items():
    if row.get(cols["Visitor ID"]) in comes:
        held = [s.strip() for s in str(row.get(cols["Stage"]) or "").split(";") if s.strip()]
        edits.append((r, cols["Stage"], "; ".join(held + sorted(comes.pop(row[cols["Visitor ID"]]) - set(held)))))
assert not comes, comes
book.set_cells("Visitors", edits)
add("Visitors", [guest])
add("Visitor Questions", questions)

# --- The shared pools: a bill level's room asks and answers with what the room it was copied from has -----------------------------------------
FAMILY = {"Lobbyist Meeting": "ST20", "Policy Study": "ST21", "Floor Debate": "ST02"}
topical = {l[s] for l in levels if l["Topic"] for s in SLOTS}
sources = {room: FAMILY[stage["Stage Type"]] for room, stage in stages.items() if room not in topical and stage.get("Stage Type") in FAMILY}
for sheet in ("Opponent Cues", "Player Cues", "Stage Questions"):
    _, cols = header(sheet)
    found, reach = derive_stage_attaches(book.rows(sheet), cols["Stage ID"], cols["Bill ID"], cols["Component ID"], sources)
    assert all(reach.values()), reach
    book.set_cells(sheet, [(r, cols["Stage ID"], text) for r, text in found.items()])

# --- Lines --------------------------------------------------------------------------------------------------------------------------------
marks = {m["Cue ID"]: m["Cue 5 Side"] for p in ("B1", "B2A", "B3") for m in rows(p, "Ally Marks")}
cues = []
for cue in rows("J", "Opponent Cues"):
    cue["Cue 5 Side"] = marks.pop(cue["Cue ID"])
    cues.append(reworded(cue, cue["Cue ID"]))
assert not marks, marks
for package in ("B1", "B2A", "B3") + COUNTRIES:
    cues += [reworded(c, None) for c in rows(package, "Opponent Cues")]
for cue in cues:
    if cue["Cue ID"] == "OC17159":
        for n in range(1, 6):
            cue["Cue %d" % n] = cue["Cue %d" % n].replace("came from the finance ministry", "came from the Ministry of Finance")
add("Opponent Cues", cues)
SHORTER = {   # a word or two over the twenty a line may have
    "Does the member object to the list, or to reading it?": "Does the member object to the list, or to reading?",
    "Section one asks for a list of what fails without Japan.": "Section one lists what fails without Japan.",
    "If it fails, won't we be the ones to end it?": "If it fails, won't we end it?",
    "It doesn't price a month without payments, and the critics don't mention that.": "Nobody prices a month without payments, and the critics don't mention that.",
    "Will you help them write it?": "Will you help write it?",
    "Was it delivered to the right address?": "Was that the right address?",
}
said = [reworded(c, c["Cue ID"]) for p in ("J", "B2A") + COUNTRIES for c in rows(p, "Player Cues")]
used = set()
for cue in said:
    for n in range(1, 6):
        for long, short in SHORTER.items():
            if long in str(cue["Cue %d" % n] or ""):
                cue["Cue %d" % n] = cue["Cue %d" % n].replace(long, short)
                used.add(long)
assert used == set(SHORTER), set(SHORTER) - used
add("Player Cues", said)
asked = [reworded(c, c["Q ID"]) for p in ("J", "B1", "B2A", "B3") + COUNTRIES for c in rows(p, "Stage Questions")]
# Party activists and the Steering Committee keep the taste Cameron gave them (2026-10-25). It is worked out from the questions whose theme names
# them, and a good answer to these ten is an honest one, so each takes a theme that fits it and names neither.
THEMES = {"S13103": "Principles", "S13105": "Workforce", "S13110": "Farm future", "S13116": "Community customs", moved("S11951"): "Community customs",
          moved("S11933"): "Agenda control", moved("S11937"): "Committee workload", "S12878": "Farm markets", "S12872": "Economic security",
          "S12875": "Supply chains", "S12830": "Oversight"}
for question in asked:
    question["Theme"] = THEMES.pop(question["Q ID"], question["Theme"])
assert not THEMES
# Two questions of its own for each bill's floor debate, which the packages leave out (drafts for Cameron).
S, M, W = "S", "M", "W"
FLOOR = {
    "ST787": [("What would the harbor towns say if this vote went your way?", "Port jobs", "PT05", (S, S, M, M, W, M)),
              ("Which system would you put first on the list, and why?", "Supply chains", "PT04", (M, W, M, S, M, S))],
    "ST791": [("Name one rule of Yezo's that you would never match to another country's.", "Principles", "PT06", (S, M, S, W, S, M)),
              ("Who checks that the matching runs in both directions?", "Oversight", "PT04", (S, W, M, S, M, M))],
    "ST805": [("What do we tell the workers whose wages come from the bases?", "Workforce", "PT03", (S, S, M, M, M, W)),
              ("Who should hold the spare parts if an ally stops sending them?", "Economic security", "PT02", (M, M, S, S, M, W))],
    "ST809": [("How often should this Assembly look again at a standard that it did not write?", "Oversight", "PT04", (S, W, M, S, M, M)),
              ("What does an inspection cost a small exporter today?", "Export gains", "PT05", (M, M, W, S, M, S))],
    "ST823": [("How would you explain your vote to the next shift at the refinery?", "Workforce", "PT01", (S, S, S, M, W, M)),
              ("What belongs in a law about copper, and what does not?", "Scope", "PT05", (S, W, M, M, S, M))],
    "ST827": [("Who has most to lose from this, the growers or the squid boats?", "Fairness", "PT06", (M, S, M, S, S, W)),
              ("What should the first joint meeting with Peru settle?", "Fishing waters", "PT01", (S, M, S, M, W, M))],
    "ST841": [("What would you change on a food label tomorrow morning?", "Require clear price labels", "PT02", (S, M, S, M, M, W)),
              ("How should this Assembly treat a good rule that came from abroad?", "National sovereignty", "PT05", (S, W, M, S, M, M))],
    "ST845": [("Which would you rather face, an inspector or an accident?", "Safety", "PT01", (S, S, M, M, M, W)),
              ("How many pages can an inn read before the breakfast service?", "Small employer burden", "PT02", (M, M, S, W, S, M))],
}
number = 13200
for room, pair in FLOOR.items():
    for text, theme, party, grades in pair:
        asked.append({"Q ID": "S%d" % number, "Stage ID": room, "Question": text, "Theme": theme, "Asked By Party": party, **dict(zip(SUITS, grades))})
        number += 1
add("Stage Questions", asked)
add("Transition Dialogue", [reworded(c, c[next(iter(c))]) for p in ("J", "B1", "B2A", "B3") + COUNTRIES for c in rows(p, "Transition Dialogue")])
add("Transition Cast", way_in)
add("Event Options", [o for p in ("B1", "B2A", "B3") + COUNTRIES for o in rows(p, "Event Options")])
add("Venue Lines", rows("B1", "Venue Lines"))

# --- Bills --------------------------------------------------------------------------------------------------------------------------------
add("Floor Vote Bills", list(bills.values()))
positions = rows("B2A", "Floor Vote Party Positions") + [p for p in rows("F", "Floor Vote Party Positions") if p["Bill ID"] in BILLS_F]
add("Floor Vote Party Positions", [reworded(p, "%s %s" % (p["Bill ID"], p["Party ID"])) for p in positions])
add("Law Effects", [l for p in "JF" for l in rows(p, "Law Effects") if l["Bill ID"] in bills])
influence = [v for p in "JF" for v in rows(p, "Vote Influence Cues") if v["Bill ID"] in bills]
flipped = REWORD.pop(("BI77", "Cue Text (Flipped to Fail)"))
changed = [v for v in influence if v["Bill ID"] == "BI77" and v["Cue Text"] == flipped[0]]
assert len(changed) == 1
changed[0]["Cue Text"] = flipped[1]
add("Vote Influence Cues", influence)
documents = rows("J", "Library Documents") + rows("B2A", "Library Documents") + [d for d in rows("F", "Library Documents") if d["Unlock Value"].split()[0] in bills]
for document in documents:   # a Note that begins with "Draft" would hide the page; it opens by itself when its law passes
    if document["Doc ID"] == "LD265":     # the five months Cameron named (2026-12-25)
        assert "exempting Yezo's harvest months from free trade in food" in document["Body"]
        document["Body"] = document["Body"].replace("exempting Yezo's harvest months from free trade in food",
                                                    "keeping December to April, when Yezo's greenhouses harvest, out of free trade in food")
    document["Note"] = "Content team, 2026-12-24 (a draft for Cameron)"
add("Library Documents", [reworded(d, d["Doc ID"]) for d in documents])
ticker = [t for p in ("J", "B2A", "F") for t in rows(p, "Office Ticker") if t["condition_type"] == "law" and t["condition_target"] in bills]
twice = {t["condition_target"] for t in ticker if t["condition_op"] == "amended"}
for line in ticker:      # a law with a line for each version: "passed" would show both
    if line["condition_op"] == "passed" and line["condition_target"] in twice:
        line["condition_op"] = "unamended"
add("Office Ticker", ticker)
add("Office Notices", rows("J", "Office Notices"))

# --- How to Play --------------------------------------------------------------------------------------------------------------------------
HOW = {
    "HT49": "Your party would like each bar to sit in a certain range. Once you have visited that country, headquarters sends thanks and Funds at the end of "
            "each week in which it does. Organizations have ranges of their own, and some of them disagree with your party.",
    "HT50": "Your freshman delegation and your committee each pay for one ticket to Tokyo. After that you buy your own, and tickets to five more "
            "cities go on sale over the first winter. Flights leave on the weekend, each trip takes one full week, and what you say and do there moves that country's bar.",
}
guide = rows("J", "How To Play")
for entry in guide:
    entry["Body (EN)"] = HOW.pop(entry["Entry ID"], entry["Body (EN)"])
    if entry["Entry ID"] == "HT50":
        entry["Heading (EN)"] = "Traveling abroad"
assert not HOW
add("How To Play", guide)

# --- Scenes -------------------------------------------------------------------------------------------------------------------------------
WHO = {}
for n in range(46, 54):
    WHO["DS%d" % n] = "PC02"
for first_scene, who in ((140, "PC01"), (148, "PC03"), (156, "PC04")):
    for n in range(first_scene, first_scene + 8):
        WHO["DS%d" % n] = who
scenes = [s for p in ("B1", "B2A", "B3") + COUNTRIES for s in rows(p, "Decision Scenes")]
events = [e for p in ("B1", "B2A", "B3") + COUNTRIES for e in rows(p, "Events")]
choices = [c for p in ("B1", "B2A", "B3") + COUNTRIES for c in rows(p, "Event Choices")]
# The folder that a bar at an extreme brings, its two levels, and the scene that offers it again.
FOLDERS = {"EV195": ("DS54", "DS90"), "EV196": ("DS55", "DS93"), "EV206": ("DS114", "DS96"), "EV207": ("DS115", "DS99"),
           "EV214": ("DS116", "DS102"), "EV215": ("DS117", "DS105"), "EV222": ("DS118", "DS108"), "EV223": ("DS119", "DS111")}
for package in "JF":
    events += [e for e in rows(package, "Events") if e["Event ID"] in FOLDERS]
    for choice in rows(package, "Event Choices"):
        if choice["Event ID"] in FOLDERS:
            if "Bar Effects (proposal)" in choice:
                choice["Bar Effects"] = choice.pop("Bar Effects (proposal)")
            choices.append(reworded(choice, "%s %s" % (choice["Event ID"], choice["Choice"])))
letters = {}
for choice in choices:
    letters.setdefault(choice["Event ID"], []).append(choice["Choice"])
by_id = {s["Scene ID"]: s for s in scenes}
opened = {}   # event -> the levels its first answer opens; one cell holds one level, so the scene's Activates says it
for choice in choices:
    if choice["Unlocks Level"]:
        opened.setdefault(choice["Event ID"], {})[choice["Choice"]] = [l.strip() for l in choice.pop("Unlocks Level").split(";")]


def activates(event_id):
    of = opened.pop(event_id)
    names = next(iter(of.values()))
    assert all(v == names for v in of.values())
    return "; ".join("unlock:%s@%s" % (l, ",".join(sorted(of))) for l in names)


for event_id, (scene_id, again) in FOLDERS.items():
    event = next(e for e in events if e["Event ID"] == event_id)
    scenes.append({"Scene ID": scene_id, "Event ID": event_id, "Kind": "Mandatory", "Office": "Capitol", "Card": "Decision", "Activates": activates(event_id),
                   "Notes": NOTE + ". Opens when its bar enters the extreme (Bar Extremes tab)."})
    by_id[again].update({"Follows": scene_id, "Delay": 21, "Follow If": "; ".join(x for x in letters[event_id] if x != "A"),
                         "Activates": activates(by_id[again]["Event ID"])})
# The two invitations are dated; their Closes belongs to the optional scene of the same week.
CALL = {"DS36": ("18.11.12", "DS37", ["DS37"]), "DS45": ("19.02.11", "DS46", ["DS46", "DS140", "DS148", "DS156"])}
for scene_id, (day, _, optional) in CALL.items():
    scene = by_id[scene_id]
    assert scene["Opens"] == day
    closes, scene["Closes"] = scene["Closes"], None
    for other in optional:
        by_id[other]["Closes"] = closes
    event = next(e for e in events if e["Event ID"] == scene["Event ID"])
    event["Trigger"], event["On Date"] = "Dated", day
    scene["Activates"] = activates(scene["Event ID"])
# Whoever declined can still go with a ticket from the Market: the colleague who comes back opens the same levels.
for scene_id, names in (("DS44", ["LV218", "LV219", "LV220"]), ("DS147", ["LV221", "LV222", "LV223"]), ("DS53", ["LV224", "LV225", "LV226"]),
                        ("DS155", ["LV227", "LV228", "LV229"]), ("DS163", ["LV230", "LV231", "LV232"])):
    by_id[scene_id]["Activates"] = "; ".join("unlock:" + l for l in names)
assert not opened, opened
for scene in scenes:
    scene["Protagonist"] = WHO.get(scene["Scene ID"])
# The freshman's arrival is for a landing before the committee trip, and the committee's from then on.
WHEN = {"DS38": "18.11.12 to 19.02.10", "DS47": "19.02.11 to 29.12.31", "DS141": "19.02.11 to 29.12.31", "DS149": "19.02.11 to 29.12.31", "DS157": "19.02.11 to 29.12.31"}
place = {}
for event in events:
    place[event["Event ID"]] = event["Location"]
    for scene_id, days in WHEN.items():
        if by_id[scene_id]["Event ID"] == event["Event ID"]:
            event["Activation Duration"] = days
for choice in choices:
    if str(choice["Commitment"] or "").startswith("Promise") and place[choice["Event ID"]] == "Tokyo":
        choice["Location"] = "Capitol"     # a promise made on a trip is kept at home
    if (choice["Event ID"], choice["Choice"]) == ("EV263", "A"):   # it promised, and nothing would have been owed
        choice["Choice Text"] = choice["Choice Text"].replace("Promise the worker a vote on machine guards, by themselves.", "Tell the worker that you would vote for machine guards by themselves.")
        assert choice["Choice Text"].startswith("Tell")
add("Events", events)
add("Event Choices", choices)
add("Decision Scenes", scenes)

# --- The Bar Extremes tab names the folders; the rows stay switched off until the emergency motions are written ---------------------------------
_, cols = header("Bar Extremes")
order = iter(FOLDERS)
for r, row in book.rows("Bar Extremes").items():
    if row.get(cols["Bar ID"]) in ("BR01", "BR02", "BR03", "BR04"):
        book.set_cell("Bar Extremes", r, cols["Folder Event ID"], next(order))
        book.set_cell("Bar Extremes", r, cols["Active"], "No (the emergency motion is to come)")
assert next(order, None) is None
assert not REWORD, REWORD
book.save()

# --- First seats (the hand-written pins): Ayane Kirihara leads every Tokyo room but the press, and comes first in Office Hours there ---------------
for name, who, field, mode in (("opponent", "OP160", "opp_id", "Combat"), ("visitor", "VI199", "visitor_id", "Non-combat")):
    path = "data/level_%s_overrides.json" % name
    pins = json.load(open(path))
    for level in levels:
        for n, slot in enumerate(SLOTS, 1):
            room = stages.get(level[slot])
            if level["Location"] == "Tokyo" and room and room["Mode"] == mode and room.get("Stage Type") != "Press Conference":
                pins["overrides"].append({"level_id": level["Level ID"], "slot": n, field: who})
        if name == "opponent" and level["Level ID"] in COLLEAGUES:
            slot, person = COLLEAGUES[level["Level ID"]]
            pins["overrides"].append({"level_id": level["Level ID"], "slot": slot, field: person})
    with open(path, "w") as f:
        f.write(json.dumps(pins, ensure_ascii=False, indent=2) + "\n")
for sheet, n in counts.items():
    print("%-28s %5d rows" % (sheet, n))
