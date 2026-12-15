"""BI56 (2026-12-15): the package left ST364 (Media Ambush) with no transition and gave OP100 one line.
Claude's draft 2026-12-15, for Cameron to rewrite. Run once, after import_bill_package.py."""
import sys
sys.path.insert(0, "tools/workbook")
from wbx import WB

w = WB("design/Game_Workbook.xlsx")
last = lambda t: w.last_data_row(t)
# 1. ST364 shows its transition (the reporters, like the other bill ambush rooms).
w.set_cell("Stages", w.find_row("Stages", "ST364"), "AR", "Yes")
for i, who in enumerate(("OP111", "OP114", "OP115")):
    w.append_row("Transition Cast", {"A": "TC%d" % (526 + i), "B": "ST364", "C": who}, style_row=last("Transition Cast"))
w.append_row("Transition Backgrounds", {"A": "TB109", "B": "ST364", "C": "ST19"}, style_row=last("Transition Backgrounds"))
lines = [
    ("OP111", "ST364", "Parents ask whether kendo belongs in every public school. What is your answer?", "Schools should offer it well."),
    ("OP114", "ST364", "Mayors say halls and instructors would come out of town budgets. Who pays?", "Section five must answer that."),
    ("OP115", "ST364", "Viewers ask whether a bow in the gym is courtesy or a flag. Which is it?", "Courtesy comes first."),
    ("SF01", "ST364", "Reporters are waiting by the doors. Expect questions on cost, mats and flags.", "I will keep it plain."),
    # 2. OP100 gets a second line for the room where they are cast.
    ("OP100", "ST366", "Principals tell me they lack instructors, not interest. Does the bill train anyone?", "I want to hear what they need."),
]
for n, (who, st, line, reply) in enumerate(lines):
    w.append_row("Transition Dialogue", {"A": "TD%d" % (3880 + n), "B": who, "C": st, "D": line, "E": reply},
                 style_row=last("Transition Dialogue"))
w.save()
