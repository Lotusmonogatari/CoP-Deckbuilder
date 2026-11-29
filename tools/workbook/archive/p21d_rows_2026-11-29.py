#!/usr/bin/env python3
"""P21 phase D (Cameron, 2026-11-29: "Proceed with pool, implement code"): the Balance rows, the one Rules row and the Text rows the Rumor!
and Scandal! code reads. Numbers are the ones in design/proposals/P21_ECONOMY_PC_PROMPT.md (Cameron's 2026-11-26 guidance; the ones marked
proposed there are Claude's). Run once from the repo root, then python3 tools/export_data.py --accept-wording."""
import re
import sys
sys.path.insert(0, "tools/workbook")
from wbx import WB

w = WB("design/Game_Workbook.xlsx")
NOTE = "P21 phase D (2026-11-26 guidance, built 2026-11-29); a number Cameron can tune."
balance = [
    ("Claim Repeat Weeks", 8, "A claim already used in the last this many weeks is not drawn again (proposed)."),
    ("Rumor Grow Weeks", 2, "A player Rumor! still unanswered this many weeks after it was lodged grows into a Scandal!."),
    ("Rumor Answer Credibility", 20, "Credibility spent to answer a Rumor! (half of it for a half answer; lending to a colleague costs the same)."),
    ("Scandal Answer Credibility", 40, "Credibility spent to answer a Scandal!."),
    ("Rumor Answer XP Tier 0", 100, "Political Capital for a tier 0 Media Spokesperson to answer a Rumor!."),
    ("Rumor Answer XP Tier 1", 75, "Political Capital for a tier 1 Media Spokesperson to answer a Rumor!."),
    ("Rumor Answer XP Tier 2", 50, "Political Capital for a tier 2 Media Spokesperson to answer a Rumor!."),
    ("Scandal Answer XP Tier 0", 250, "Political Capital for a tier 0 Media Spokesperson to answer a Scandal!."),
    ("Scandal Answer XP Tier 1", 200, "Political Capital for a tier 1 Media Spokesperson to answer a Scandal!."),
    ("Scandal Answer XP Tier 2", 150, "Political Capital for a tier 2 Media Spokesperson to answer a Scandal!."),
    ("Rumor Penalty Reputation", 5, "Reputation a Rumor! that stands takes."),
    ("Rumor Penalty Standing", 5, "Standing with the accuser's organization a Rumor! that stands takes."),
    ("Scandal Penalty Constituency", 10, "Constituency support a Scandal! that stands takes."),
    ("Scandal Penalty Reputation", 10, "Reputation a Scandal! that stands takes."),
    ("Scandal Penalty Standing", 10, "Standing with the accuser's organization a Scandal! that stands takes."),
    ("Colleague Lend Reward Rumor", 2, "Party Members segment favorability gained by lending credibility to a colleague accused of a Rumor! (proposed)."),
    ("Colleague Lend Reward Scandal", 4, "The same for a Scandal! (proposed)."),
]
have = {c.get("A") for c in w.rows("Balance").values()}
for label, value, note in balance:
    if label not in have:
        w.append_row("Balance", {"A": label, "B": value, "C": NOTE + " " + note})

rules = w.rows("Rules")
if not any(r.get("A") == "colleague_lend_segment" for r in rules.values()):
    w.append_row("Rules", {"A": "colleague_lend_segment", "B": "SG02", "C": "a Segment Map ID",
                           "D": "Which segment (the Party Members) gains favorability when the player lends credibility to a colleague?",
                           "F": "P21 phase D (2026-11-29). Segment Map tab."}, style_row=w.last_data_row("Rules"))

texts = {
    "rumor.title": ("Rumor!", "The card's tag and title for a Rumor!."),
    "scandal.title": ("Scandal!", "The card's tag and title for a Scandal!."),
    "accusation.lodged": ("{outlet} reports:", "Above the accusation's sentence."),
    "accusation.accuser_full": ("{accuser}, {accuser_title} of the {group}", "The slot {accuser_full} in a claim."),
    "accusation.if_stands_rumor": ("If it stands, you lose {reputation} Reputation and {standing} standing with {organization}.", "What a Rumor! costs, before the choice."),
    "accusation.if_stands_scandal": ("If it stands, you lose {constituency} Constituency support, {reputation} Reputation and {standing} standing with {organization}.", "What a Scandal! costs, before the choice."),
    "accusation.answer_credibility": ("Answer it with credibility ({cost})", "Button."),
    "accusation.answer_pc": ("Have {spokesperson} answer it ({price} PC)", "Button."),
    "accusation.half_credibility": ("Answer part of it with credibility ({cost}): half the damage", "Button."),
    "accusation.half_pc": ("Have {spokesperson} answer part of it ({price} PC): half the damage", "Button."),
    "accusation.favor": ("Ask {colleague} to vouch for you", "Button; uses one favor a colleague owes."),
    "accusation.let_stand": ("Let it stand", "Button."),
    "accusation.refuse_no_favor": ("No colleague owes you a favor.", "Why the favor button is grey."),
    "accusation.cleared": ("The story runs once and goes no further.", "Result."),
    "accusation.half": ("The story runs, but it loses its edge.", "Result."),
    "accusation.stood": ("The story runs, and people repeat it.", "Result."),
    "accusation.favor_used": ("{colleague} puts in a word for you.", "Result of a favor."),
    "accusation.effect_standing": ("{name} {delta}", "One standing line after an accusation."),
    "accusation.effect_meta": ("{name} {delta}", "One meter line after an accusation."),
    "accusation.effect_credibility": ("Credibility {delta}", "Credibility spent."),
    "accusation.effect_pc": ("Political Capital {delta}", "Political Capital spent."),
    "rumor.open": ("Unanswered: it grows into a Scandal! in {days} days.", "Under an open Rumor! and on its card."),
    "rumor.open_button": ("A Rumor! is still open: answer it ({days} days left)", "Office button."),
    "rumor.grew": ("The rumor has grown.", "Top of the Scandal! that a Rumor! became."),
    "colleague.accused": ("{colleague} is in the papers.", "Top of a colleague's accusation card."),
    "accusation.lend": ("Lend credibility ({cost})", "Button on a colleague's card."),
    "accusation.stay_out": ("Stay out of it", "Button on a colleague's card."),
    "accusation.lent": ("You stand beside {colleague} in public. {colleague} will remember it.", "Result of lending."),
    "accusation.stayed_out": ("You say nothing, and the story runs.", "Result of staying out."),
}
have = {c.get("A") for c in w.rows("Text").values()}
last = w.last_data_row("Text")
added = 0
for key, (english, where) in texts.items():
    if key in have:
        continue
    last += 1
    added += 1
    row = {"A": key, "B": "Rumor! and Scandal!: " + where, "C": english, "E": "P21 phase D (2026-11-29); a draft for Cameron to edit."}
    slots = sorted(set(re.findall(r"\{([a-z_]+)\}", english)))
    if slots:
        row["D"] = ", ".join(slots)
    w.append_row("Text", row, style_row=last - 1)
w.save()
print("Text rows", added)
