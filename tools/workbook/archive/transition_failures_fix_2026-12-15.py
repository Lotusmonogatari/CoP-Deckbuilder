"""2026-12-15: the ten test_stage_transition failures that BI54 and BI55 left on main. Claude's draft, for Cameron.
 - ST342 and ST351 (bill Office Hours rooms) had a transition line and background but Show Transition blank: now Yes.
 - TD3791 spoke of reporters in an Office Hours room: reporters removed from the line.
 - ST346, ST355, ST362 asked for two transition speakers but only seated fewer of them: the missing speakers are
   seated in the room (the Room Cast rebuild had dropped them).
 - OP103 had one transition line: a second, for the same room (ST345)."""
import sys
sys.path.insert(0, "tools/workbook")
from wbx import WB

w = WB("design/Game_Workbook.xlsx")
show = {v: k for k, v in w.rows("Stages")[1].items()}["Show Transition"]
for st in ("ST342", "ST351"):
    w.set_cell("Stages", w.find_row("Stages", st), show, "Yes")
dcol = {v: k for k, v in w.rows("Transition Dialogue")[1].items()}["Character Line (EN)"]
w.set_cell("Transition Dialogue", w.find_row("Transition Dialogue", "TD3791"), dcol,
           "Citizens and clerks are booked back to back. Expect talk of files and who sees them.")
head = {v: k for k, v in w.rows("Opponents")[1].items()}["Stage"]
for st, ids in (("ST346", {"OP29"}), ("ST355", {"OP42", "OP12"}), ("ST362", {"OP42", "OP12"})):
    for row, c in w.rows("Opponents").items():
        if row != 1 and c.get("A") in ids:
            toks = [s.strip() for s in str(w.typed_row("Opponents", row).get(head) or "").split(";") if s.strip()]
            if st not in toks:
                w.set_cell("Opponents", row, head, "; ".join(toks + [st]))
w.append_row("Transition Dialogue", {"A": "TD3885", "B": "OP103", "C": "ST345",
             "D": "Half this town works the piers, and the other half buys what they land. Hear us both.",
             "E": "I will hear you both."}, style_row=w.last_data_row("Transition Dialogue"))
w.save()
