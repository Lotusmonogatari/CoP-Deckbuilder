#!/usr/bin/env python3
"""DRAFT venue milestones by Claude (Cameron, 2026-11-29: "Draft the milestones, all, as recommended"), for Cameron to rewrite.
One row per milestone: (activity, count, text, rewards, district delta, funds delta). Only the activities whose uses the game counts
(do_activity and the Reference Desk) get rows; Rhetoric Training, Departures and the Campaign Office actions are not counted by the
code yet, so a milestone there would never fire. Safe to run once; then: python3 tools/export_data.py"""
import sys
sys.path.insert(0, "tools/workbook")
from wbx import WB

VENUE = {"VA01": "VN01", "VA08": "VN08", "VA09": "VN09", "VA10": "VN08", "VA15": "VN02", "VA16": "VN04", "VA17": "VN04",
         "VA18": "VN02", "VA19": "OFFICE"}

ROWS = [
 # Eat with Colleagues (Cafeteria): the party and the members, a little at a time.
 ("VA01", 3, "A member from another bench slides over with a tray and asks how your week is going.", "BO17 +2", None, None),
 ("VA01", 12, "Your faction keeps a seat for you by the window. The table talks quietly about what comes next.", "BO02 +3", None, None),
 ("VA01", 30, "Two party activists in town for the day recognize you from home and insist on paying for your tea.", "BO31 +3", None, None),
 ("VA01", 60, "A senior member tells the whole table that you are the one to ask about the committee schedule.", "BO17 +5; BO01 +2", None, None),
 ("VA01", 100, "A senior party figure stops at your table and says something kind where the others can hear it.", "BO01 +5; BO32 +3", None, None),
 # Clean the surroundings (Old Shrine): the shrine's people notice.
 ("VA08", 3, "A priest nods to you from the gate and says nothing, which seems to be the highest praise here.", "BO20 +2", None, None),
 ("VA08", 12, "An old woman who comes every morning leaves a thermos of tea on the step beside your broom.", "BO20 +3; BO15 +2", None, None),
 ("VA08", 30, "A school group on an outing is told to thank the person who keeps the path. They do, loudly.", "BO20 +4", 5, None),
 ("VA08", 60, "The shrine's caretaker presses a small amulet into your hand and says the kami notice who comes back.", "BO20 +6; BO19 +3", None, None),
 ("VA08", 100, "The festival committee asks you to walk near the front of the procession this year.", "BO20 +10; BO15 +5", 10, None),
 # Distribute district office flyers (Local Shōtengai): awareness, a few shopkeepers, one complaint.
 ("VA09", 2, "A fishmonger tucks a flyer into the window beside the day's catch.", "BO25 +1", None, None),
 ("VA09", 10, "Two shop owners compare notes on your flyer over the counter and agree you at least show up.", "BO03 +2; BO25 +2", None, None),
 ("VA09", 25, "The shotengai's loudspeaker reads out your office hours between two songs.", None, 5, None),
 ("VA09", 40, "A shop owner politely asks you to stop leaving flyers on parked bicycles.", "BO06 -2", None, None),
 ("VA09", 60, "The shop owners' association pins your flyer to its board for the whole month.", "BO03 +3", 8, None),
 ("VA09", 90, "A regular at the tofu shop tells everyone in line that your office answered their letter.", "BO18 +5; BO05 +3", None, None),
 # Place 1,000円 in the saisenbako (Old Shrine): rare, kind returns for a steady offering.
 ("VA10", 7, "A five-yen coin tied with a red string lies beneath the box. Someone left it there on purpose.", "BO20 +1", None, None),
 ("VA10", 25, "The caretaker returns a bottle of sake from the shrine's offerings, tied with a paper strip.", "SH32", None, None),
 ("VA10", 50, "The head priest, who has watched you from a window for weeks, comes out to say the offerings are noticed.", "BO20 +5; BO19 +3; BO15 +3", None, None),
 ("VA10", 100, "The caretaker hands you an envelope: a regular's gift, returned to the one who never forgets.", None, None, 30000),
 # Read about management practices (Library): reformers and researchers.
 ("VA15", 3, "A librarian slides a second volume across the desk before you ask.", "BO16 +1", None, None),
 ("VA15", 15, "A researcher at the next table asks which chapter you are on and says it helped their own office.", "BO16 +2", None, None),
 ("VA15", 40, "A note in the margin of a borrowed volume saves you a week of trial and error.", "BO16 +4; BO17 +2", None, None),
 ("VA15", 75, "A trade bulletin cites your reading list: reformers like it and taxpayers like the savings.", "BO16 +6; BO23 +3", None, None),
 # Practice your talking points (Speech Coach): the coach, the press outside.
 ("VA16", 5, "The coach nods once, which is more than anyone gets on a first visit.", None, None, None),
 ("VA16", 20, "The coach slips a coupon across the table. 'On the house. Use it while you still remember this.'", "SH21", None, None),
 ("VA16", 50, "A reporter waiting for the next studio slot hears your run-through through the door and remembers it.", "BO08 +3", None, None),
 ("VA16", 100, "The coach hands over a second coupon and a clean copy of your talking points.", "SH21; BO08 +3", None, None),
 # Work on your speech timing (Speech Coach).
 ("VA17", 5, "The coach claps out the beat. 'Again, and leave the silence alone.'", "BO08 +1", None, None),
 ("VA17", 20, "The coach slips a coupon across the table. 'Your pauses are starting to work for you.'", "SH21", None, None),
 ("VA17", 50, "A producer waiting for the next studio slot says your pauses are the best part.", "BO08 +3", None, None),
 ("VA17", 100, "A member you have never spoken to quotes your timing back to you in the corridor.", "BO08 +5; BO17 +3", None, None),
 # Ask the Reference Desk (Library): the archivists and the specialists.
 ("VA18", 3, "The archivist sets aside a folder before you have finished asking.", "BO17 +1", None, None),
 ("VA18", 15, "A volume on the older place names of Yezo comes back with a note from a community scholar.", "BO28 +2; BO29 +2", None, None),
 ("VA18", 40, "A reference librarian forwards your question to a university department, which writes back at length.", "BO16 +3; BO21 +2", None, None),
 ("VA18", 75, "An out-of-print volume is held at the desk with your name on the slip.", "BO16 +4", None, None),
 # Catch Up on Paperwork (the desk): small, dull, real.
 ("VA19", 5, "A reimbursement you forgot to file turns up under the stapler. It is still valid.", None, None, 1000),
 ("VA19", 20, "A clerk calls to say an old claim was approved after all.", None, None, 3000),
 ("VA19", 50, "A colleague's office admires how quickly your replies go out.", "BO17 +2", None, None),
 ("VA19", 100, "The finance office flags an overpayment on your account, in your favor.", None, None, 10000),
]

w = WB("design/Game_Workbook.xlsx")
rows = w.rows("Venue Milestones")
have = {(r.get("C"), str(r.get("D"))) for n, r in rows.items() if n != min(rows)}
ids = [int(r["B"][2:]) for n, r in rows.items() if n != min(rows) and str(r.get("B", "")).startswith("VM")]
next_id = max(ids) + 1
added = 0
for activity, count, text, rewards, district, funds in ROWS:
    if (activity, str(count)) in have:
        print("skip (already has this count):", activity, count)
        continue
    values = {"A": VENUE[activity], "B": "VM%02d" % next_id, "C": activity, "D": count, "E": text}
    if rewards:
        values["F"] = rewards
    if district is not None:
        values["G"] = district
    if funds is not None:
        values["H"] = funds
    w.append_row("Venue Milestones", values, style_row=w.last_data_row("Venue Milestones"))
    next_id += 1
    added += 1
w.save()
print("added", added, "milestones")
