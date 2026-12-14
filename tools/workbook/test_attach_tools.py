"""Run: python3 tools/workbook/test_attach_tools.py   (prints OK or raises)."""
import sys
sys.path.insert(0, "tools/workbook")
from attach_tools import derive_stage_attaches

rows = {
    1: {"A": "ID", "B": "Stage ID", "C": "Bill ID", "D": "Component ID"},
    2: {"A": "x1", "B": "ST02; ST291"},                       # generic: attached
    3: {"A": "x2", "B": "ST02", "C": "BI01"},                 # scoped to another bill: skipped
    4: {"A": "x3", "B": "ST02", "D": "BC9"},                  # scoped to a bill part: skipped
    5: {"A": "x4", "B": "ST21"},                              # other family room
    6: {"A": "x5"},                                           # no stage listed: skipped
    7: {"A": "x6", "B": "ST02; ST370"},                       # already lists the new stage: skipped
    8: {"A": "x7", "B": "ST03"},                              # a room nothing clones: untouched
}
edits, counts = derive_stage_attaches(rows, "B", "C", "D", {"ST370": "ST02", "ST366": "ST21"})
assert edits == {2: "ST02; ST291; ST370", 5: "ST21; ST366"}, edits
assert counts == {"ST370": 1, "ST366": 1}, counts
print("OK")
