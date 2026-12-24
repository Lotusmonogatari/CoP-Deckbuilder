#!/usr/bin/env python3
"""Checks for a promised vote in a Commitment cell and for a topic's party columns (2026-12-24).
Run by tools/verify.sh: python3 tools/test_promise_exporter.py."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import export_data  # noqa: E402


class Report:
    def __init__(self):
        self.errors, self.warnings = [], []

    def error(self, where, message):
        self.errors.append(message)

    def warn(self, where, message):
        self.warnings.append(message)


def visitor(cell, bills, text=None):
    """What the exporter reports for a visitor answer with this Commitment cell, and the commitment it writes."""
    report = Report()
    entries = export_data.coerce(cell, "commitment_list", "here", report)
    data = {"floor_votes": {"BI901": {}, "BI902": {}}, "boosters": [{"booster_id": "BO01"}],
            "visitor_questions": [{"question_id": "VQ901", "bill_ids": bills, "commitment_a": entries, "promise_kept_text_a": text}]}
    export_data.check_commitments(data, report)
    return report, entries


report, entries = visitor("Promise Vote Aye for BO01", ["BI901"])
assert not report.errors and not report.warnings, report.errors + report.warnings
assert entries == [{"kind": "promise_vote", "vote": "Yes", "for": "BO01", "bill_id": "BI901"}], entries
report, entries = visitor("Promise Vote Nay on BI902", ["BI901"])
assert not report.errors and entries[0]["bill_id"] == "BI902" and entries[0]["vote"] == "No"
for cell, bills in [("Promise Vote Aye", None), ("Promise Vote Aye", ["BI901", "BI902"]), ("Promise Vote Aye on BI903", None),
                    ("Promise Vote Aye for BO99", ["BI901"]), ("Promise Vote Maybe", ["BI901"])]:
    assert visitor(cell, bills)[0].errors, f"{cell} with {bills} should be an error"
assert visitor("Promise Vote Aye", ["BI901"], "You did it.")[0].errors, "a promised vote has no Promise Kept Text"


def topic(**stances):
    report = Report()
    row = {"topic_id": "TP901", **{f"party_PT0{i}": stances.get(f"PT0{i}") for i in range(1, 7)}}
    export_data.fold_topic_positions({"topics": [row]}, report)
    return report, row


everyone = {f"PT0{i}": "Neutral" for i in range(1, 7)}
report, row = topic(**everyone)
assert not report.errors and len(row["positions"]) == 6 and not any(k.startswith("party_") for k in row)
assert topic()[1]["positions"] == [] and not topic()[0].errors, "a topic with no stances is allowed"
assert topic(PT01="Supportive")[0].errors, "some parties but not all is an error"
assert topic(**{**everyone, "PT02": "Maybe"})[0].errors, "an unknown stance is an error"
print("Promise and topic exporter checks passed.")
