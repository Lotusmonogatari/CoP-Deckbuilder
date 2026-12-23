#!/usr/bin/env python3
"""Checks for the Amendment Debate's exporter rules (2026-12-23): an amendment is whole or it is an error.
Run by tools/verify.sh: python3 tools/test_amendment_exporter.py. Feeds check_amendments() small tables and reads what it reports."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import export_data  # noqa: E402

SEATS = {"PT01": 10, "PT02": 5}
STAGES = [{"stage_id": "ST901", "mode": "Combat"}, {"stage_id": "ST902", "mode": "Vote"}]


class Report:
    def __init__(self):
        self.errors = []

    def error(self, where, message):
        self.errors.append(message)


def party(party_id, yes, no, abstain, **changes):
    row = {"party_id": party_id, "amended_yes": yes, "amended_no": no, "amended_abstain": abstain,
           "amended_disposition": "Neutral", "amended_cue_text": "We will look again."}
    row.update(changes)
    return row


def errors(positions, text="The amendment narrows section one.", room="ST901", twin=False):
    bills = {"BI901": {"amendment_text": text, "amendment_stage": room, "positions": positions}}
    if twin:
        bills["BI902"] = {"amendment_text": text, "amendment_stage": room, "positions": positions}
    report = Report()
    export_data.check_amendments(bills, SEATS, {"stages": STAGES}, report)
    return report.errors


WHOLE = [party("PT01", 6, 2, 2), party("PT02", 1, 4, 0)]
BLANK = [{"party_id": "PT01"}, {"party_id": "PT02"}]

CASES = [
    ("a whole amendment passes", errors(WHOLE), 0),
    ("a bill with no amendment passes", errors(BLANK, None, None), 0),
    ("a missing sentence", errors(WHOLE, None), 1),
    ("a missing room", errors(WHOLE, room=None), 1),
    ("a room that does not exist", errors(WHOLE, room="ST999"), 1),
    ("a room that is not a debate", errors(WHOLE, room="ST902"), 1),
    ("two bills sharing a room", errors(WHOLE, twin=True), 1),
    ("votes that miss the party's seats", errors([party("PT01", 6, 2, 1), WHOLE[1]]), 1),
    ("a party left blank", errors([WHOLE[0], BLANK[1]]), 1),
    ("an unknown disposition", errors([WHOLE[0], party("PT02", 1, 4, 0, amended_disposition="Keen")]), 1),
    ("positions with neither sentence nor room", errors(WHOLE, None, None), 1),
]

failed = [f"{name}: expected {want}, got {found}" for name, found, want in CASES if len(found) != want]
print("\n".join(failed) if failed else f"{len(CASES)} amendment exporter checks passed")
sys.exit(1 if failed else 0)
