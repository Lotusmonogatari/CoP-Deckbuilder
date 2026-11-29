#!/usr/bin/env python3
"""Cleanup (Cameron, 2026-11-29: "Remove the cleanup candidates"): removes the Text rows nothing asks for any more (see
design/CLEANUP_CANDIDATES.md). Then: python3 tools/export_data.py --accept-wording"""
import sys
sys.path.insert(0, "tools/workbook")
from wbx import WB

KEYS = ["admin.chip_save", "election.c_experience", "event.delegate_who", "floor_vote.projection_label", "intro.title",
        "office.backup_now", "office.backup_made", "office.backup_failed", "office.backup_overwrite", "office.backup_overwrite_confirm",
        "office.organisations", "office.your_record", "rhetoric.coach_name", "rhetoric.coach_name_jp", "rhetoric.coach_title",
        "venue.overhear_lead", "assign.already_theirs", "assign.family_max", "assign.give_to", "assign.item_caption",
        "assign.item_caption_one", "assign.max_line", "assign.outcome_line", "assign.refuse_blocks", "assign.refuse_locked",
        "assign.take_back", "assign.tile_nothing", "assign.why_line", "office.week_payments_parts_none", "office.week_payments_no_staff"]

w = WB("design/Game_Workbook.xlsx")
removed = []
for key in KEYS:
    rows = w.rows("Text")
    found = [n for n, r in rows.items() if str(r.get("A")) == key]
    if not found:
        print("not found (already gone?):", key)
        continue
    w.delete_row("Text", found[0])
    removed.append(key)
w.save()
print("removed", len(removed), "rows")
