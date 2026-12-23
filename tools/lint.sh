#!/usr/bin/env bash
# Report-only lint (never fails the build, never edits a file). Needs: pip install -r tools/requirements-lint.txt
# Prints counts per rule so a trend can be watched; details: run gdlint scripts, or ruff check tools --exclude tools/workbook/archive
# Rules that are style opinions (line length, member order) are listed apart from rules that point at likely mistakes.
cd "$(dirname "$0")/.."
echo "== GDScript (gdlint on scripts/) =="
gdlint scripts 2>&1 | grep -oE "\(([a-z-]+)\)$" | sort | uniq -c | sort -rn
echo "  likely mistakes: unused-argument, unused-variable, no-elif-return; size: max-file-lines, max-returns"
echo "== Python (ruff: real-bug rules only, old one-off audits in tools/workbook/archive left out) =="
ruff check tools tests --exclude tools/workbook/archive --select F,E9,B --statistics 2>&1 | tail -12
exit 0
