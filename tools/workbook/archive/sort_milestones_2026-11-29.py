#!/usr/bin/env python3
"""Sorts each activity's Venue Milestones rows by Count (Cameron, 2026-11-29: the order may be resorted). Each row keeps its own
Milestone ID, so no ID is renamed; milestones fire when a count is crossed, so the order only matters to the reader. Then:
python3 tools/export_data.py"""
import sys
sys.path.insert(0, "tools/workbook")
from wbx import WB

w = WB("design/Game_Workbook.xlsx")
rows = w.rows("Venue Milestones")
numbers = sorted(n for n in rows if n != min(rows))
typed = {n: w.typed_row("Venue Milestones", n) for n in numbers}
numbers = [n for n in numbers if "C" in typed[n] and "D" in typed[n]]   # real milestone rows only
# Runs of consecutive rows of the same activity (column C) are sorted by Count (column D).
changed = 0
start = 0
while start < len(numbers):
    end = start
    while end + 1 < len(numbers) and typed[numbers[end + 1]].get("C") == typed[numbers[start]].get("C"):
        end += 1
    block = [typed[n] for n in numbers[start:end + 1]]
    ordered = sorted(block, key=lambda r: int(r["D"]))
    if ordered != block:
        for n, row in zip(numbers[start:end + 1], ordered):
            for col in "ABCDEFGH":
                w.set_cell("Venue Milestones", n, col, row.get(col))
        changed += 1
        print("sorted", typed[numbers[start]].get("C"), [int(r["D"]) for r in ordered])
    start = end + 1
w.save()
print("blocks sorted:", changed)
