"""Slice 1b of the vote-reading work (2026-12-07): the content each bill's Floor Debate speaks and asks.

Run from the repo root:  python3 tools/workbook/archive/floor_debate/build_1b.py questions_half1.json
Per bill in the file: two Stage Questions for that bill's Floor Debate alone, and six Transition Dialogue rows
(a research assistant, a media spokesperson and the player's own thought, each in a Support and an Oppose
version) tied to that Floor Debate and bill. All of it is Claude's draft for Cameron to rewrite.
Safe to run twice: a question or line already there is skipped.
"""
import json, re, sys
sys.path.insert(0, "tools/workbook")
from wbx import WB

PATTERN = {  # reply kind -> grades for Earnest, Emotional, Appeal, Data Driven, Divisive, Duplicitous (as the existing own rows)
    "Cost": "SMMSWM", "Alternative": "MMSMWS", "Oversight": "MWMSWS", "Risk": "SMMSMW",
    "Criticism": "MMSMSW", "Principle": "SMMSMW", "Impact": "MSMWMS", "Voters": "SMMSMW", "Party": "MSMWMS",
}
acts = {a["bill"]: a for a in json.load(open("tools/workbook/archive/floor_debate/acts.json"))}
bills = json.load(open("data/floor_votes.json"))
data = json.load(open("tools/workbook/archive/floor_debate/" + sys.argv[1]))

w = WB("design/Game_Workbook.xlsx")
sq = w.rows("Stage Questions")
td = w.rows("Transition Dialogue")
have_q = {(r.get("B"), r.get("C")) for k, r in sq.items() if k > 1}
have_t = {(r.get("C"), r.get("B"), r.get("G"), r.get("D")) for k, r in td.items() if k > 1}
next_q = max(int(r["A"][1:]) for k, r in sq.items() if k > 1 and re.fullmatch(r"S\d+", str(r.get("A", "")))) + 1
next_t = max(int(r["A"][2:]) for k, r in td.items() if k > 1 and re.fullmatch(r"TD\d+", str(r.get("A", "")))) + 1
q_style = w.last_data_row("Stage Questions")
t_style = w.last_data_row("Transition Dialogue")
SUITS = "EFGHIJ"
made_q = made_t = 0
for bill_id, questions in data.items():
    act = acts[bill_id]
    fd = act["fd"]
    name = bills[bill_id]["bill_name"]
    for kind, text in questions:
        if (fd, text) in have_q:
            continue
        row = {"A": f"S{next_q}", "B": fd, "C": text, "D": f"{name} debate", "O": kind}
        for col, grade in zip(SUITS, PATTERN[kind]):
            row[col] = grade
        w.append_row("Stage Questions", row, style_row=q_style)
        next_q += 1
        made_q += 1
    lines = [
        ("SF01", "Support", f"The {name} goes to the whole house today. Open with the point you are surest of.", "Then I will open with that."),
        ("SF01", "Oppose", f"The {name} goes to the whole house today. Say plainly what is wrong with it, and what you would do instead.", "Plainly, with an alternative."),
        ("SF08", "Support", f"The cameras will be on the floor for the {name}. Give them one sentence they can repeat.", "One sentence, then."),
        ("SF08", "Oppose", f"The cameras will be on the floor for the {name}. Give them one reason you are against it, and keep it short.", "One reason, kept short."),
        ("PLAYER", "Support", f"The {name} reaches the floor now. I have to win the whole house, not only my own side.", None),
        ("PLAYER", "Oppose", f"The {name} reaches the floor now. I have to show the whole house what it would cost.", None),
    ]
    for who, stance, line, reply in lines:
        if (fd, who, stance, line) in have_t:
            continue
        row = {"A": f"TD{next_t}", "B": who, "C": fd, "D": line, "F": bill_id, "G": stance}
        if reply:
            row["E"] = reply
        w.append_row("Transition Dialogue", row, style_row=t_style)
        next_t += 1
        made_t += 1
w.save()
print(f"{made_q} questions and {made_t} transition lines added for {len(data)} bills")
