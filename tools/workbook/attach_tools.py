"""Derives the mechanical part of a bill package's Attach List (Cameron, 2026-12-14).

A new stage clones a generic family room (ST02 floor debate, ST21 policy study, ...). Every shared pool row that lists
the family room (an Opponent Cues, Player Cues or Stage Questions row whose Stage ID cell names it) must also list the
new stage. That is a rule, not content, so the importer derives it from the QA line "Cloned source rooms: NEW<-FAMILY".

Rows scoped to another bill (a Bill ID) or to a bill part (a Component ID) are never attached, and a row with a blank
Stage ID is a pool for no named room, so it is left alone. Pure functions: no files, no workbook object.
"""


def derive_stage_attaches(rows, stage_col, bill_col, component_col, sources):
    """rows: {rownum: {col: text}} (row 1 is the header and is skipped).
    sources: {new_stage: family_stage}. Returns ({rownum: new Stage cell text}, {new_stage: rows attached})."""
    edits = {}
    counts = {new: 0 for new in sources}
    for rownum, cells in rows.items():
        if rownum == 1:
            continue
        if (bill_col and cells.get(bill_col)) or (component_col and cells.get(component_col)):
            continue
        listed = [t.strip() for t in str(cells.get(stage_col, "")).split(";") if t.strip()]
        if not listed:
            continue
        add = [new for new, family in sources.items() if family in listed and new not in listed]
        if add:
            edits[rownum] = "; ".join(listed + add)
            for new in add:
                counts[new] += 1
    return edits, counts
