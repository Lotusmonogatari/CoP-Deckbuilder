#!/usr/bin/env bash
# Content checks for workbook edits (2026-12-16): the unit tests that read bill, level, cue, question,
# transition, visit and wording data, and nothing else (about 4 minutes; the whole quick gate is longer).
#
#   tools/content_tests.sh            run them; skip at once if nothing changed since the last pass
#   tools/content_tests.sh --force    run even if nothing changed
#
# It exports the workbook first (must say "No errors"), runs the tests without piping through anything that
# could cut them off, writes the full log to .tools/content_tests.log and prints only failures and totals.
# The "last pass" fingerprint covers the workbook, data/*.json and tests/*.gd, so a repeat run costs nothing.
set -u
cd "$(dirname "$0")/.."
mkdir -p .tools
export COP_NO_RANDOM_EVENTS=1 COP_NO_CONTINUE_DELAY=1 COP_NO_IMPACT=1 COP_NO_TRAVEL_FADE=1 COP_NO_DIRECTIVE_CARD=1 COP_NO_END_TURN_CHECK=1 COP_NO_ACCUSATION_CARD=1

python3 tools/export_data.py | grep -E "No errors|ERROR|rror" || { echo "export did not say No errors"; exit 1; }

STAMP=$(cat design/Game_Workbook.xlsx data/*.json tests/test_*.gd | sha1sum | cut -d' ' -f1)
if [ "${1:-}" != "--force" ] && [ -f .tools/content_tests.pass ] && [ "$(cat .tools/content_tests.pass)" = "$STAMP" ]; then
  echo "Nothing changed since the last pass: content tests skipped (use --force to run anyway)."
  exit 0
fi

PATTERN="party|bill|level|stage|cue|transition|visit|opponent|question|floor|vote|affinity|decision|battle|setup|intro|content|workbook|data|rival|people|committee|lean|whip|wording|balance|spoken|genderless|font|assist|ticker|law|library|player|visitor|room|cast|import|gated|canon|office_hours"
TESTS=$(ls tests/test_*.gd | grep -E "$PATTERN" | sed 's#^#res://#' | paste -sd,)
.tools/godot --headless --path . -s addons/gut/gut_cmdln.gd -gtest="$TESTS" -gexit > .tools/content_tests.log 2>&1
grep -E "^\S*\s*\[Failed\]|Failed\]|^res://tests/.*\.gd$" .tools/content_tests.log | grep -B1 "Failed\]" | grep -vE "^--$" | head -40
grep -E "Passing Tests|Failing Tests|Risky" .tools/content_tests.log | sed 's/\x1b\[[0-9;]*m//g'
if grep -q "Failing Tests" .tools/content_tests.log; then echo "FAILED: see .tools/content_tests.log"; exit 1; fi
echo "$STAMP" > .tools/content_tests.pass
echo "Content tests passed."
