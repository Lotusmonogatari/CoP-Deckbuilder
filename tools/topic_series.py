#!/usr/bin/env python3
"""Builds topic series (a Topics row, a level, its stages, questions, cues, opponents) in the workbook.

Cameron, 2026-12-20: a topic is one LEVEL of several stages on the same topic (a "series"), with one side pick. Everything written
here is a DRAFT for Cameron to rewrite. Specs live in tools/topic_specs/*.py (a list SERIES of dicts, see spec_bears.py); this file
turns a spec into workbook rows with tools/workbook/wbx.py only (never an openpyxl save). Safe to run twice: a level that exists
is skipped. After it, run `python3 tools/export_data.py --accept-wording` and read the last lines.

    python3 tools/topic_series.py                 # every spec
    python3 tools/topic_series.py tools/topic_specs/spec_bears.py
"""
import glob, importlib.util, json, os, re, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "workbook"))
import wbx

ROOT = os.path.join(os.path.dirname(__file__), "..")
WB_PATH = os.path.join(ROOT, "design", "Game_Workbook.xlsx")
SUITS = ["Earnest", "Emotional", "Appeal", "Data Driven", "Divisive", "Duplicitous"]
SUIT_COLS = "EFGHIJ"
# Which suit is strong (S), middling (M) or weak (W) for each kind of question, in SUITS order.
KIND_ALIAS = {"f": "fact", "e": "feel", "b": "blame", "u": "unite", "d": "dodge", "p": "promise"}
KINDS = {
    "fact":    "MWMSWW",   # a question about evidence
    "feel":    "MSMWWW",   # a question about how people feel
    "blame":   "WMWMSM",   # a question that wants a culprit
    "unite":   "SMSMWW",   # a question that wants common ground
    "dodge":   "WMMWMS",   # a pointed question that invites a slippery answer
    "promise": "SMMMWW",   # a question that asks for a commitment
}
# Base stage (the room the new stage is copied from) -> short note. Committees copy their own committee.
LEVEL_TEMPLATE = {0: "LV89", 1: "LV102", 2: "LV103"}
BLANK_LEVEL_COLS = ["AO", "BH", "BI", "BJ", "BN", "BO", "BP", "BQ", "BR", "BT"]

# Player lines: (suit, verb) -> three lines; {issue} {Issue} {who} {Who} are filled from the spec. Stance-neutral, no game words.
PLAYER = {
 ("Earnest","attack"): ["{Who} deserve a straight answer on {issue}, and this is the plain one.", "I will say what I know about {issue} and what I do not.", "On {issue}, the facts are public and I will lay them out."],
 ("Earnest","gain"): ["I came here to settle {issue}, not to score off it.", "Let me tell you what {issue} means for {who}.", "A fair hearing for {who} is all I am asking."],
 ("Earnest","block"): ["That is a fair question, and it has an honest answer.", "I will not dodge that. Here is where I stand on {issue}.", "I hear the objection. Let me answer it directly."],
 ("Emotional","attack"): ["Think of {who} living with {issue} every day.", "This is not an abstraction to the families who face {issue}.", "Ask {who} what {issue} costs them at home."],
 ("Emotional","gain"): ["I have sat with {who}. I know what {issue} feels like.", "People are tired of waiting on {issue}, and I am too.", "{Issue} is about whether {who} feel looked after."],
 ("Emotional","block"): ["I understand the worry, and I will not wave it away.", "No one here is asking you to stop caring about {issue}.", "That fear is real, and I take it seriously."],
 ("Appeal","attack"): ["Everyone here wants {issue} settled, and settled well.", "The whole town is asking about {issue}. It deserves an answer.", "Most of us agree more than this argument suggests."],
 ("Appeal","gain"): ["Ask your neighbors about {issue}. We are closer than the shouting suggests.", "Most people want the same thing on {issue}: a plan that works.", "We can settle {issue} together, if we are willing."],
 ("Appeal","block"): ["Let us not divide a town over one hard question.", "We are better than the loudest voice in the hall.", "No side owns {issue}. All of us live with it."],
 ("Data Driven","attack"): ["The numbers on {issue} are public. Read them with me.", "Here is what {issue} costs, and here is what it saves.", "Count the cases first, then argue."],
 ("Data Driven","gain"): ["Compare the figures on {issue} and the picture is clear.", "The record on {issue} supports this, line by line.", "I have the report on {issue}, and it says something specific."],
 ("Data Driven","block"): ["That figure leaves out half the picture.", "Compare like with like and that claim changes.", "That number needs its source before it needs an answer."],
 ("Divisive","attack"): ["Some here would rather argue about {issue} than fix it.", "Those who stall on {issue} will answer for the next report.", "Whose side are you on when {issue} gets worse?"],
 ("Divisive","gain"): ["There are leaders who act on {issue} and leaders who explain.", "Say plainly what you will do about {issue}, or step aside.", "We have heard enough excuses on {issue}."],
 ("Divisive","block"): ["That is the kind of answer that costs us another season.", "Spare me the speech. Give us a date.", "That is a dodge, and {who} can see it."],
 ("Duplicitous","attack"): ["I am sure the delay on {issue} was an accident.", "Funny how {issue} moves fast for some and slow for others.", "I would never suggest anyone profits from {issue}. Only that someone might."],
 ("Duplicitous","gain"): ["A quiet word with the right office would fix {issue}, I hear.", "I could not possibly say who benefits from {issue}.", "Some questions on {issue} are better left unasked, wouldn't you say?"],
 ("Duplicitous","block"): ["Did I say that? I said only that someone should look into it.", "I could not possibly comment on rumors.", "You are putting words in my mouth about {issue}."],
}
OPPONENT = {
 ("Earnest","attack"): ["{Who} are still waiting on {issue}. What is the plan?", "You have talked about {issue}. When do {who} see a result?", "I want to believe you on {issue}. Convince me."],
 ("Earnest","gain"): ["I have spoken to {who} about {issue}, and they are not satisfied.", "A real answer on {issue} would help everyone here.", "There is a fair case on {issue}, and you have not made it yet."],
 ("Earnest","block"): ["That does not answer what I asked about {issue}.", "You have not told us what it costs.", "Try again, and be specific this time."],
 ("Emotional","attack"): ["{Who} are frightened, and you are talking about process.", "Have you looked {who} in the eye about {issue}?", "This is hurting people, and you know it."],
 ("Emotional","gain"): ["I have heard from {who}, and they are angry about {issue}.", "People will remember how {issue} was handled.", "I could tell you stories about {issue} that would change your mind."],
 ("Emotional","block"): ["You cannot reassure people with a figure.", "That is cold comfort to {who}.", "Is that what you tell {who} to their faces?"],
 ("Appeal","attack"): ["Everyone here sees that {issue} has been handled badly.", "Ask anyone in town about {issue}. They will tell you.", "The whole community is waiting on you."],
 ("Appeal","gain"): ["Most of us want the same on {issue}. You are not offering it.", "There is a sensible middle on {issue}, and you are missing it.", "People here are reasonable about {issue}. Meet them halfway."],
 ("Appeal","block"): ["That is not what the community wants.", "You speak for yourself, not for this town.", "Go and ask the neighbors before you say that."],
 ("Data Driven","attack"): ["Your figures on {issue} do not add up.", "Where is the study behind that claim about {issue}?", "The evidence on {issue} points the other way."],
 ("Data Driven","gain"): ["The report on {issue} was clear, and you have ignored it.", "I have the numbers on {issue}, and they are not kind to you.", "Cost per household: have you worked it out?"],
 ("Data Driven","block"): ["That statistic is a year out of date.", "You have quoted the headline, not the table.", "Show the source."],
 ("Divisive","attack"): ["You have had {issue} on your desk for months and done nothing.", "Whose interests are you serving on {issue}?", "Typical. Plenty of talk and no action on {issue}."],
 ("Divisive","gain"): ["Some of us are ready to act on {issue}. Are you?", "Stop hiding behind committees on {issue}.", "The time for speeches on {issue} is over."],
 ("Divisive","block"): ["That is an excuse, not a plan.", "You are protecting your friends.", "Spare us the lecture."],
 ("Duplicitous","attack"): ["Interesting that {issue} only matters to you now.", "I wonder who briefed you on {issue}.", "A great many convenient things are said about {issue}."],
 ("Duplicitous","gain"): ["I could say something about {issue}, but I would rather not embarrass anyone.", "There is more to {issue} than the papers say, I am told.", "Perhaps a private word would settle {issue}."],
 ("Duplicitous","block"): ["I would not put it that way, but I understand why you did.", "That is one version of events.", "How very careful of you."],
}


def _fill(line, spec):
    issue, who = spec["issue"], spec["who"]
    return line.format(issue=issue, Issue=issue[0].upper() + issue[1:], who=who, Who=who[0].upper() + who[1:])


def _has_row(w, sheet, key):
    try:
        w.find_row(sheet, key); return True
    except KeyError:
        return False


def _next_num(w, sheet, col, prefix):
    top = 0
    for k, v in w.rows(sheet).items():
        if k > 1 and isinstance(v.get(col), str) and re.fullmatch(prefix + r"\d+", v[col]):
            top = max(top, int(v[col][len(prefix):]))
    return top


def _affinity_col(w, stage_id):
    for col, v in w.rows("Affinity")[1].items():
        if v == stage_id:
            return col
    return None


CIVIC_BASES = {"ST05"}      # rooms of residents: the people of the topic's organizations sit there
_PROTAGONISTS = None


def _protagonist_names():
    global _PROTAGONISTS
    if _PROTAGONISTS is None:
        _PROTAGONISTS = {p["name_en"] for p in json.load(open(os.path.join(ROOT, "data", "player.json")))["protagonists"]}
    return _PROTAGONISTS


def _opponent_pool(spec, base):
    """Who may sit in a stage built from `base`: the people of that room (journalists in a press room, committee members in a hearing),
    plus, for a room of residents, the people of the topic's organizations. Never a protagonist's colleague entry."""
    opps = [o for o in json.load(open(os.path.join(ROOT, "data", "opponents.json"))) if o["name"] not in _protagonist_names()]
    sides = spec["sides"].replace(" ", "")
    orgs = {s[:-1] for s in sides.split(";") if s}
    chosen = [o["opp_id"] for o in opps if base in (o.get("stages") or [])]
    if base in CIVIC_BASES:
        chosen += [o["opp_id"] for o in opps if o.get("affiliation") in orgs and o["opp_id"] not in chosen]
    return chosen


def _cast_candidates(pool):
    """Opponents with at least two any-room transition lines (the cast test counts those)."""
    lines = json.load(open(os.path.join(ROOT, "data", "transition_dialogue.json")))
    count = {}
    for r in lines:
        if r.get("stage_id") is None and r.get("bill_id") is None:
            count[r["character_id"]] = count.get(r["character_id"], 0) + 1
    return [p for p in pool if count.get(p, 0) >= 2]


ORG_NAMES = {}


def _org_name(org):
    if not ORG_NAMES:
        for b in json.load(open(os.path.join(ROOT, "data", "boosters.json"))):
            ORG_NAMES[b["booster_id"]] = b.get("name_en") or b.get("name")
    return ORG_NAMES.get(org, org)


SKIP_GUEST_ORGS = {"BO01", "BO02", "BO17", "BO18", "BO31", "BO32"}   # parties, the Assembly and plain voters already sit in rooms
SUIT_SETS = [("Earnest", "Appeal", "Data Driven"), ("Emotional", "Earnest", "Appeal"), ("Divisive", "Emotional", "Data Driven"), ("Data Driven", "Divisive", "Appeal")]


def add_guests(w, spec, stage_ids, letter=None):
    """Affiliated guests (Cameron, 2026-12-20): EXISTING opponents whose affiliation is one of the topic's organizations (up to two per
    organization) also sit in every stage of the series. No new people are created; an organization with nobody listed simply adds
    nobody. Returns the ids added."""
    sides = spec["sides"].replace(" ", "")
    orgs = [x[:-1] for x in sides.split(";") if x and x[:-1] not in SKIP_GUEST_ORGS]
    opps = [o for o in json.load(open(os.path.join(ROOT, "data", "opponents.json"))) if o["name"] not in _protagonist_names()]
    chosen = []
    for org in orgs:
        chosen += [o["opp_id"] for o in opps if o.get("affiliation") == org][:2]
    for k, v in w.rows("Opponents").items():
        if k > 1 and v.get("A") in chosen:
            cur = [c for c in (v.get("I") or "").split("; ") if c]
            add = [sid for sid in stage_ids if sid not in cur]
            if add:
                w.set_cell("Opponents", k, "I", "; ".join(cur + add))
    return chosen


def _override_cue(w, topic, who, suit, verb, lines):
    """Replaces the lines of one topic-wide cue row; who is "player" or "opp"."""
    sheet, tcol, cols = ("Player Cues", "J", "EFG") if who == "player" else ("Opponent Cues", "K", "EFG")
    for k, v in w.rows(sheet).items():
        if k > 1 and v.get(tcol) == topic and v.get("B") == suit and v.get("C") == verb and not v.get("D" if who == "player" else "J"):
            for col, line in zip(cols, lines):
                if line is not None:
                    w.set_cell(sheet, k, col, line)


THEMES = set()


def build(spec):
    w = wbx.WB(WB_PATH)
    if not THEMES:
        THEMES.update(v["A"] for k, v in w.rows("Question Themes").items() if k > 1)
    exists = _has_row(w, "Levels", spec["level"])
    if exists and not spec.get("extend"):
        print("skip (exists):", spec["level"]); return False
    if exists and w.rows("Levels")[w.find_row("Levels", spec["level"])].get("J") not in (None, "N/A"):
        print("skip (already extended):", spec["level"]); return False
    if exists and any(_has_row(w, "Stages", "ST%d" % n) and w.rows("Stages")[w.find_row("Stages", "ST%d" % n)].get("B") == spec["stages"][-1].get("name") for n in range(1, 1000) if False):
        return False
    topic = spec["topic"]
    # ---- Topics row
    if not _has_row(w, "Topics", topic):
        w.append_row("Topics", {"A": topic, "B": spec["topic_name"], "C": spec["description"], "D": spec["room"], "E": spec["sides"],
                                "F": spec["case_for"], "G": spec["case_against"], "H": spec["gains"], "I": spec["pays"]})
    stage_ids = []
    pool_for = {}
    next_st = _next_num(w, "Stages", "A", "ST") + 1
    q_no = _next_num(w, "Stage Questions", "A", "S")
    for st in spec["stages"]:
        if st.get("id"):                       # an already built stage (the pilot's ST443)
            stage_ids.append(st["id"]); sid = st["id"]
        else:
            pool_for[None] = None
            sid = "ST%d" % next_st; next_st += 1
            w.copy_row("Stages", st["base"], {"A": sid, "B": st["name"], "C": None, "D": None, "AX": st["base"]})
            col = _affinity_col(w, st["base"])
            new_col = wbx.n2col(wbx.col2n(max((c for c in w.rows("Affinity")[1]), key=wbx.col2n)) + 1)
            w.set_cell("Affinity", 1, new_col, sid)
            for k in w.rows("Affinity"):
                if k > 1 and col:
                    t = w.typed_row("Affinity", k)
                    if t.get(col) is not None:
                        w.set_cell("Affinity", k, new_col, t[col])
            stage_ids.append(sid)
            # the new stage borrows its base room's people and the base room's transition cast
            pool_for[sid] = _opponent_pool(spec, st["base"])
            tc = _next_num(w, "Transition Cast", "A", "TC")
            for k, v in list(w.rows("Transition Cast").items()):
                if k > 1 and st["base"] in str(v.get("B") or "").split("; ") and v.get("C") in pool_for[sid]:
                    tc += 1; w.append_row("Transition Cast", {"A": "TC%d" % tc, "B": sid, "C": v["C"]})
        for q in st.get("questions", []):
            text, theme, kind = q
            kind = KIND_ALIAS.get(kind, kind)
            if theme not in THEMES:
                raise SystemExit("unknown question theme %r in %s" % (theme, spec["level"]))
            q_no += 1
            row = {"A": "S%d" % q_no, "B": sid, "C": text, "D": theme, "L": topic}
            for col_letter, grade in zip(SUIT_COLS, KINDS[kind]):
                row[col_letter] = grade
            w.append_row("Stage Questions", row)
    # ---- Opponents' Stages cells
    for k, v in w.rows("Opponents").items():
        if k > 1:
            cur = v.get("I") or ""
            add = [sid for sid in stage_ids if v.get("A") in pool_for.get(sid, []) and sid not in cur.split("; ")]
            if add:
                w.set_cell("Opponents", k, "I", (cur + "; " if cur else "") + "; ".join(add))
    # ---- Cues (topic-wide: no stage, the topic's id in the Bill ID column)
    pn = _next_num(w, "Player Cues", "A", "PL"); on = _next_num(w, "Opponent Cues", "A", "OC")
    for (suit, verb), lines in PLAYER.items():
        pn += 1
        row = {"A": "PL%d" % pn, "B": suit, "C": verb, "J": topic}
        for col_letter, line in zip("EFG", lines):
            row[col_letter] = _fill(line, spec)
        w.append_row("Player Cues", row)
    for (suit, verb), lines in OPPONENT.items():
        on += 1
        row = {"A": "OC%d" % on, "B": suit, "C": verb, "K": topic}
        for col_letter, line in zip("EFG", lines):
            row[col_letter] = _fill(line, spec)
        w.append_row("Opponent Cues", row)
    # ---- The level (an "extend" spec adds its stages to the pilot level that already exists)
    if exists:
        lv_row = w.find_row("Levels", spec["level"])
        for i, col_letter in enumerate("IJKLMNOPQR"):
            w.set_cell("Levels", lv_row, col_letter, stage_ids[i] if i < len(stage_ids) else "N/A")
        if len(stage_ids) > 1:
            w.set_cell("Levels", lv_row, "BF", "No")   # a series is longer than a weekend day
        w.set_cell("Levels", lv_row, "B", spec["level_name"]); w.set_cell("Levels", lv_row, "BK", spec["purpose"])
        w.save(); print("extended", spec["level"], stage_ids); return True
    tier = spec["tier"]
    ov = {"A": spec["level"], "B": spec["level_name"], "D": tier, "BK": spec["purpose"], "BM": spec.get("location", "District"), "BS": topic}
    for i, col_letter in enumerate("IJKLMNOPQR"):
        ov[col_letter] = stage_ids[i] if i < len(stage_ids) else "N/A"
    for c in BLANK_LEVEL_COLS:
        ov[c] = None
    if len(stage_ids) > 1:
        ov["BF"] = "No"
    if not spec.get("event_only"):
        ov["BG"] = "No"          # reachable from the Office list, not found through an event
    if spec.get("event_only"):
        ov["BJ"] = "Yes"
    w.copy_row("Levels", LEVEL_TEMPLATE[tier], ov)
    ev = spec.get("event")
    if ev and not _has_row(w, "Events", ev["id"]):
        # an event that opens the level: one Events row and its choices (a choice with "starts" opens this level)
        w.copy_row("Events", "EV04", {"A": ev["id"], "B": ev["title"], "C": ev["flavor"], "D": "Random", "E": "Weekday", "F": ev.get("hours", 1),
                                      "I": ev.get("weight", 4), "R": ev.get("location", "Capitol"), "V": "No", "M": None, "S": None})
        for ch in ev["choices"]:
            row = {"A": ev["id"], "B": ch["letter"], "C": ch["text"], "D": ch["result"]}
            if ch.get("rewards"):
                row["M"] = ch["rewards"]
            if ch.get("starts"):
                row["P"] = spec["level"]; row["N"] = spec["level"]
            w.append_row("Event Choices", row)
    add_guests(w, spec, stage_ids)
    for (who, suit, verb), lines in spec.get("cue_overrides", {}).items():
        _override_cue(w, spec["topic"], who, suit, verb, lines)
    w.save()
    print("built", spec["level"], spec["level_name"], stage_ids)
    return True


def main():
    paths = sys.argv[1:] or sorted(glob.glob(os.path.join(os.path.dirname(__file__), "topic_specs", "spec_*.py")))
    for p in paths:
        m = importlib.util.spec_from_file_location("spec", p); mod = importlib.util.module_from_spec(m); m.loader.exec_module(mod)
        for s in mod.SERIES:
            build(s)


if __name__ == "__main__":
    main()
