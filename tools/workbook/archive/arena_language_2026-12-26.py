"""(Four Text rows were corrected by hand afterwards: desk.room_line, trip.refuse_level, briefing.meta.one, grammar.abroad_keep.) Arena language (2026-12-26, Cameron): his language pass, with room and stage -> arena, level -> gauntlet (an expedition abroad),
influence -> gravitas, and a Private Wordings tab for the small rooms. Run once: python3 tools/workbook/archive/arena_language_2026-12-26.py PASS.xlsx"""
import re, sys
sys.path.insert(0, "tools/workbook")
from openpyxl import load_workbook
from wbx import WB, add_sheet

BOOK = "design/Game_Workbook.xlsx"
NOTE = "Arena language (2026-12-26). "
norm = lambda x: str(x).replace("\r\n", "\n").strip()

# --- the pass, with these lines worded differently ---------------------------------------------------------------------------------
OVERRIDE = {
    "HT01": "Step into the arenas of Yezo's parliament with a hand of argument cards. Arenas and meetings chain into gauntlets, many built around a single bill. Your standing carries from one gauntlet to the next.",
    "record.cause_stage_win": "victory ({stage})", "record.cause_stage_loss": "defeat ({stage})",
    "briefing.win_every_room": "If you win it all",
    "briefing.how_it_pays": "You are paid after each arena and meeting. The bonus is paid when you win the gauntlet.",
    "briefing.how_it_pays_rooms": "You are paid after each arena and meeting.",
    "briefing.rooms_in_order": "The gauntlet, in order",
    "briefing.bar_effect": "{bar}: {support} if you win it all in support, {oppose} if you win it all opposed.",
    "office.levels_blurb": "Each gauntlet is a run of arenas and meetings. Pick one and you will see what it holds before you commit.",
}
SKIP = {"briefing.meta", "briefing.meta.one", "briefing.go_in_hours", "briefing.go_in_hours.one", "briefing.go_in_hours_up_to",
        "briefing.go_in_hours_up_to.one", "level_intro.continue", "LV04"}   # answered by new rows below; LV04 is a quiet line
FIXES = [("the arena announces the new number", "the new number is announced"), ("and every arena moves them", "and every arena and meeting moves them"),
         ("after each arena.", "after each arena or meeting."), ("Optional arenas before the vote", "Optional meetings before the vote"),
         ("an arena in progress starts over", "a fight in progress starts over"), ("Stand in front of this crowd and say plainly what", "Tell this crowd plainly what")]

def fixed(key, text):
    if key in OVERRIDE and not (key == "HT09"): text = OVERRIDE[key]
    for a, b in FIXES: text = text.replace(a, b)
    if len(text.split()) > 20: text = text.replace("Put the number in front of the whole arena.", "The arena is waiting for the number.") if text.startswith("What does it cost") else text
    return text

# --- level -> gauntlet, influence -> gravitas ---------------------------------------------------------------------------------------
def renamed(text):
    for a, b in (("LEVEL", "GAUNTLET"), ("Levels", "Gauntlets"), ("Level", "Gauntlet"), ("levels", "gauntlets"), ("level", "gauntlet")):
        text = re.sub(r"(?<![{\w])%s(?![\w}])" % a, b, text)
    return text
NOT_LEVELS = {"admin.sound_hint", "office.scroll_speed"}
TEXT = {
    "office.record_bills_empty": "None yet — with enough gravitas you can flip a close vote.",
    "floor_vote.influence_ready": "Your gravitas is strong enough to sway other parties.",
    "floor_vote.influence_not_ready": "Your gravitas is not yet strong enough to sway other parties. Still needed: {needs}.",
    "floor_vote.influence_not_ready_heading": "Your gravitas is not yet strong enough to sway other parties. Still needed:",
    "floor_vote.influence_button": "Gravitas", "floor_vote.influence_title": "Gravitas",
    "floor_vote.influence_line_will": "Your gravitas will sway the vote.", "floor_vote.influence_line_will_not": "Your gravitas will not sway the vote.",
    "record.cause_influence": "your gravitas in the vote on {the bill}", "record.law_flipped": "Your gravitas turned this result.",
    "record.cause_flip_backing": "your gravitas turning {the bill}",
    "draft.not_winnable": "Even in the best case, with all the gravitas you can gather, this bill would either pass without a fight or could never pass. Change a part.",
    "city.levels_title": "Expeditions in {city}", "city.choose_level": "Choose an Expedition",
    "briefing.go_in_hours": None,
    "lastcall.bill_left": "Stops left: {rooms}. Hours: {hours}. {place}.",
    "lastcall.aside_row": "Set aside for the campaign. Stops that still count: {kept} of {of}. Hours left: {hours}.",
    "pledge.how_2": "The longer a bill's gauntlet still is, the more it warms.",
    "hall.purpose": "A hall has been opened to you by {the org}, and the members have read your voting record. Hear them out and win the arena.",
    "hall.won": "The arena is yours. The members of {the org} will speak well of you: {area} starts the next campaign {n} warmer.",
    "briefing.meta": "Tier {tier} · {stops}",
}
NEW = [
    ("briefing.count_arenas.one", "Level briefing, under the title: how many card fights", "1 arena"),
    ("briefing.count_arenas.other", "Level briefing, under the title: how many card fights", "{count} arenas"),
    ("briefing.count_meetings.one", "Level briefing, under the title: Office Hours, visits and trades", "1 meeting"),
    ("briefing.count_meetings.other", "Level briefing, under the title: Office Hours, visits and trades", "{count} meetings"),
    ("briefing.count_votes.one", "Level briefing, under the title: the floor vote", "1 vote"),
    ("briefing.count_votes.other", "Level briefing, under the title: floor votes", "{count} votes"),
    ("briefing.enter_hours.one", "Level briefing, the button when the gauntlet opens with a fight", "Enter the arena · 1 hour"),
    ("briefing.enter_hours.other", "Level briefing, the button when the gauntlet opens with a fight", "Enter the arena · {count} hours"),
    ("briefing.enter_hours_up_to.one", "Level briefing, the same button when a stop may not play", "Enter the arena · up to 1 hour"),
    ("briefing.enter_hours_up_to.other", "Level briefing, the same button when a stop may not play", "Enter the arena · up to {count} hours"),
    ("level_intro.continue_arena", "Level Intro, the button when the gauntlet opens with a fight", "Step into the arena"),
    ("outcome.next_meeting", "Outcome, the button when the next stop is a meeting", "On to the next meeting"),
    ("outcome.next_vote", "Outcome, the button when the next stop is the floor vote", "On to the vote"),
    ("record.cause_meeting", "Reason: a finished Office Hours or other meeting", "meeting ({stage})"),
    ("grammar.abroad_words", "Words that change while the player is abroad: home=abroad, separated by semicolons, longer ones first",
     "a gauntlet=an expedition;A gauntlet=An expedition;GAUNTLET=EXPEDITION;Gauntlet=Expedition;gauntlet=expedition"),
]
# --- small rooms ---------------------------------------------------------------------------------------------------------------------
PRIVATE = [
    ("That will not play well with this crowd.", "That will not play well with the people I answer to."),
    ("The whole arena is listening.", "I am listening."), ("This crowd wants it said plainly.", "I want it said plainly."),
    ("The arena is waiting for the number.", "I am waiting for the number."),
    ("Nobody leaves this arena until it is said plainly.", "Nobody leaves this table until it is said plainly."),
    ("Say it loudly enough for the back row.", "You need not raise your voice. Just say it."),
    ("Look at this crowd! Some of them would live with", "Think of the people at home! Some of them would live with"),
    ("Look around this arena! Who here would live with", "Think of your own street! Who there would live with"),
    ("This arena deserves an honest answer.", "This question deserves an honest answer."),
    ("The crowd deserves an honest answer.", "The voters deserve an honest answer."),
    ("This crowd came for the number.", "I came for the number."), ("Put the number in front of the whole arena.", "Put the number on the table."),
    ("Answer it honestly, in front of everyone in this arena.", "Answer it honestly, while it is only us."),
    ("Some in this arena would live with", "Some of us would live with"),
    ("this whole arena can stand behind", "we can both stand behind"), ("every side of this arena can live with", "both sides can live with"),
    ("I doubt the crowd is with you.", "I doubt anyone here is with you."), ("I do not think the crowd is with you.", "I do not think anyone here is with you."),
    ("The crowd is not with you.", "I am not with you."), ("You have lost the crowd.", "You have lost me."),
    ("Listen to the crowd, not", "Listen to me, not"), ("Listen to the arena, not", "Listen to your voters, not"),
    ("The crowd is speaking. Put down the rules.", "I am speaking. Put down the rules."), ("This arena is not yours.", "This meeting is not yours."),
    ("Listen to that crowd. It is not for you.", "You can see my face. It is not a yes."), ("This crowd warms my heart!", "This talk warms my heart!"),
    ("Listen to this arena!", "Listen to us!"), ("What a crowd!", "What a conversation!"), ("The arena is speaking.", "I am speaking."),
    ("and so does this crowd!", "and so does everyone here!"), ("We need you standing with the crowd.", "We need you standing with us."),
    ("This crowd knows exactly", "I know exactly"), ("The whole arena can see where you stand.", "I can see where you stand."),
    ("This crowd agrees with me.", "My colleagues agree with me."), ("I have the crowd's ear.", "I have your ear."),
    ("This crowd has the spirit we need.", "This meeting has the spirit we need."), ("Tell this crowd plainly what", "Tell me plainly what"),
    ("Tell this arena plainly what", "Tell me plainly what"), ("I want this crowd to feel", "I want you to feel"), ("Let this arena feel", "Let yourself feel"),
    ("The crowd will separate with it.", "The votes will separate with it."), ("The crowd wants a gesture", "The voters want a gesture"),
    ("Everyone in this crowd", "Everyone in this room"), ("Ask the crowd.", "Ask anyone here."), ("Ask the stands.", "Ask anyone here."), ("in the stands", "in the room"),
    ("If the crowd is tense", "If the room is tense"), ("It calms the crowd.", "It calms the room."), ("when the crowd goes quiet", "when the room goes quiet"),
    ("the style the crowd respects", "the style they respect"), ("the ones that move the crowd", "the ones that move them"),
    ("an arena", "a room"), ("arenas", "rooms"), ("arena", "room"),
]

def main(path):
    source = load_workbook(path); b = WB(BOOK); edits = {}; seen = 0
    def put(tab, row, col, text): edits.setdefault(tab, {})[(row, col)] = text
    rows = {}
    for sheet in ("System text", "More action", "Repeated lines", "One-off lines", "Card names"):
        for line in list(source[sheet].iter_rows(values_only=True))[2:]:
            if not line[0] or line[3] == line[4] or line[0] in SKIP: continue
            tab = "Cards" if line[1] == "Cards and Flavor Text" else line[1]
            rows.setdefault(tab, b.rows(tab))
            cells = [(r, c) for r, v in rows[tab].items() if v.get("A") == line[0] or v.get("B") == line[0] for c, x in v.items() if norm(x) == norm(line[3])]
            assert len(cells) == 1, (line[0], cells)
            put(tab, *cells[0], fixed(line[0], line[4])); seen += 1
    print("from the pass:", seen)
    text_row = {v.get("A"): (r, v) for r, v in b.rows("Text").items()}
    for key, words in TEXT.items():
        if words: put("Text", text_row[key][0], "C", words)
    put("Text", text_row["briefing.meta"][0], "D", "tier, stops")
    aside = text_row["lastcall.aside_body"]; put("Text", aside[0], "C", aside[1]["C"].replace("half the rooms", "half the stops"))
    def rename(tab, columns, keep=lambda row: True):
        for r, v in b.rows(tab).items():
            if r == 1 or not keep(v): continue
            for c in columns:
                now = edits.get(tab, {}).get((r, c), v.get(c))
                if now and renamed(str(now)) != str(now): put(tab, r, c, renamed(str(now)))
    rename("Text", "C", lambda v: v.get("A") not in NOT_LEVELS and not str(v.get("A")).startswith("event.decline"))
    rename("How To Play", "CDF"); rename("Modifiers", "G"); rename("Shop", "CFG")
    for r, v in b.rows("Shop").items():      # items: stage -> arena
        now = edits.get("Shop", {}).get((r, "C"), v.get("C"))
        if r > 1 and now and re.search(r"\bstage\b", now):
            put("Shop", r, "C", now.replace("if used mid-stage", "if used mid-fight").replace("+1 turn on the stage clock", "+1 turn in every arena").replace("never during a stage", "never in the arena").replace("your next stage", "your next arena"))
    for r, v in b.rows("How To Play").items():
        now = edits.get("How To Play", {}).get((r, "F"), v.get("F"))
        if v.get("A") == "HT23": put("How To Play", r, "F", now.replace("you need enough influence to swing other parties", "you need enough gravitas to sway other parties"))
        if v.get("A") == "HT25": put("How To Play", r, "F", now.replace("the influence you need to swing a vote", "the gravitas you need to sway a vote"))
        if v.get("A") == "HT50": put("How To Play", r, "F", now + " A gauntlet in a city abroad is called an expedition.")
    for r, v in b.rows("Modifiers").items():
        if "influence" in str(v.get("G")): put("Modifiers", r, "G", edits.get("Modifiers", {}).get((r, "G"), v["G"]).replace("your influence turns", "your gravitas turns"))
    for r, v in b.rows("Vote Influence Cues").items():
        if "nfluence" in str(v.get("C")) and r > 1: put("Vote Influence Cues", r, "C", v["C"].replace("Your influence", "Your gravitas").replace("your influence", "your gravitas"))
    for tab, cells in edits.items():
        b.set_cells(tab, [(r, c, t) for (r, c), t in cells.items()]); print(tab, len(cells))
    b.append_rows("Text", [{"A": k, "B": w, "C": t, "D": "count" if "{count}" in t else ("stage" if "{stage}" in t else None), "E": NOTE + "Draft."} if ("{count}" in t or "{stage}" in t) else {"A": k, "B": w, "C": t, "E": NOTE + "Draft."} for k, w, t in NEW])
    b.append_rows("Rules", [{"A": "private_room_types", "B": "Lobbyist Meeting;Whip Meeting;Colleague Meeting;Policy Study;Party Steering Committee;Candidate Selection",
        "C": "Stage Types separated by semicolons", "D": "In which rooms is there no crowd? Lines said there use the Private Wordings tab.", "F": NOTE + "Cameron."}])
    b.save()
    add_sheet(BOOK, "Private Wordings", ["Wording ID", "In Public", "In A Private Room", "Note"],
        [["PW%02d" % i, a, p, "Draft" if i == 1 else None] for i, (a, p) in enumerate(PRIVATE, 1)], [12, 60, 60, 20])

if __name__ == "__main__": main(sys.argv[1])
