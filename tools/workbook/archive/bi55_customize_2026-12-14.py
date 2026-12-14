"""After the BI55 import (2026-12-14, Cameron's answers): customize rooms instead of copying other bills' rooms.

* Casts for the three bills' policy study sessions and floor debates come from the committees each bill touches
  (members of parliament only: no party whips in a floor debate), spread across the parties.
* BI53's and BI54's floor-debate transition rows for the three whips are removed.
* LV127: discoverable (Needs Discovery Yes) and one trip to the Capitol (Travel Trips 1).
* Text rows for EV135 and EV136's Decline results (drafts).
Safe to run twice.
"""
import sys
sys.path.insert(0, "tools/workbook")
from wbx import WB
from cast_tools import set_room_cast, pick_members

ENV, GOV, FIN, CON = "Committee on the Environment", "Committee on Government Administration", "Committee on Finance", "Committee on Construction and Development"
AGR, NAT, ETH = "Committee on Agriculture", "Committee on the National Assembly", "Committee on Ethics and Prosecution"
ROOMS = {   # stage: (committees the bill touches, people per party, add every party leader?)
    "ST346": ([AGR, FIN, ENV], 2, False),   # BI53 uni: harvest, tax revenue, the coast
    "ST350": ([FIN, AGR], 1, True),
    "ST355": ([GOV, NAT, ETH, FIN], 2, False),   # BI54 records: administration, Assembly, ethics, cost
    "ST359": ([GOV, NAT, ETH, FIN], 1, True),
    "ST362": ([ENV, GOV, FIN, CON], 2, False),   # BI55 waste: environment, local government, fees, facilities
    "ST363": ([ENV, GOV, FIN, CON], 1, True),
}
w = WB("design/Game_Workbook.xlsx")
for stage, (committees, per_party, leaders) in ROOMS.items():
    ids = pick_members(committees, per_party, leaders)
    print(stage, len(ids), ids, set_room_cast(w, stage, ids))

# Whips out of the floor debates of BI53 (ST350) and BI54 (ST359).
WHIPS, STAGES = {"OP132", "OP133", "OP134"}, {"ST350", "ST359"}
for tab, who, where in (("Transition Dialogue", "Character ID", "Stage ID"), ("Transition Cast", "Character ID", "Stage ID")):
    head = {v: k for k, v in w.rows(tab)[1].items()}
    doomed = [r for r, c in w.rows(tab).items() if r > 1 and c.get(head[who]) in WHIPS and c.get(head[where]) in STAGES]
    for r in sorted(doomed, reverse=True):
        w.delete_row(tab, r)
    print(tab, "whip rows removed:", len(doomed))

# LV127.
head = {v: k for k, v in w.rows("Levels")[1].items()}
row = w.find_row("Levels", "LV127")
w.set_cell("Levels", row, head["Needs Discovery (Yes/No)"], "Yes")
w.set_cell("Levels", row, head["Travel Trips"], 1)

# Decline results for the two discovery events (the Decline choice reads a Text row per event).
texts = {
    "event.decline.EV135": "You say you cannot stop today. She folds the bill and walks back to her shop.",
    "event.decline.EV136": "You say the schedule is full. The mayor closes the ledger and thanks you for your time.",
}
for key, english in texts.items():
    try:
        w.find_row("Text", key)
    except KeyError:
        n = key.split(".")[-1]
        w.append_row("Text", {"A": key, "B": f"Event Choices: the result of declining {n}", "C": english,
                              "E": "2026-12-14 BI55 discovery events (Claude's draft for Cameron to rewrite)"},
                     style_row=w.last_data_row("Text"))
w.save()
