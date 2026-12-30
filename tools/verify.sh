#!/usr/bin/env bash
# Checks the whole project in one go. Run this before committing.
#
#   tools/verify.sh           everything: the gate before a merge (about 15 to 18 minutes on a 4-core machine, 2026-11-23)
#   tools/verify.sh --quick   data, boot and unit tests only (about 5 minutes; the unit tests are dealt over UNIT_JOBS processes)
#   tools/click_test.sh NAME  just the real-click tests you name (12 to 36 seconds each), for working on one area
#   JOBS=2 tools/verify.sh    how many real-click tests run at once (default: the number of cores, at most 4)
#   tools/verify.sh --rerun-failed   a click test that fails is run once more on its own, with nothing else running; if it
#                             passes alone it is reported as "failed under load" (a warning, and recorded), not as a failure
#   tools/gate_history.sh     which click tests have failed, and how often (reads .tools/gate_history.tsv)
#
# It does four things:
#   1. Re-exports the workbook and validates every cross-reference in it.
#   2. Boots the game and confirms the data, font and art loaders all work, and
#      that every script in scripts/, tools/ and tests/ compiles.
#   3. Runs the unit tests (tests/, every folder).
#   4. Clicks the buttons, for real, to prove no screen can trap the player.
#      Every tests/interaction/*_test.tscn is found and run by itself, so a new
#      click test needs no edit here. They run in parallel, each with its own
#      invisible screen and its own save folder so none can touch another's save.
#   5. (Full run only) The text sweep: every screen at 1080 x 2340 and 1080 x 1920 and at
#      Small, Normal and Large text, failing on letter-stacked or off-screen text.
#
# Exits non-zero if any of them fail, so it can be wired into a build server.
set -uo pipefail
# Random events are chance pop-ups; the real-click tests switch them off (GameState.roll_random_event).
export COP_NO_RANDOM_EVENTS=1
export COP_NO_CONTINUE_DELAY=1
export COP_NO_IMPACT=1   # a move lands at once; impact_test turns it back on
export COP_NO_END_TURN_CHECK=1   # the second press End turn asks for while energy is left (2026-12-28): only the end_turn_check click test turns it on
export COP_NO_DIRECTIVE_CARD=1   # the party whip's weekly Directive card (2026-11-29): only the directive_card click test turns it on
export COP_NO_ACCUSATION_CARD=1   # the Rumor! and Scandal! card (2026-11-29): only the accusation_card click test turns it on
export COP_NO_TRAVEL_FADE=1   # the trip card's fades (two offices, 2026-11-20): the trip is taken at once in click tests

# The Python packages the tools use (tools/requirements.txt: openpyxl for the export, fonttools for the font): fetched when a machine lacks them,
# so a fresh cloud session or build server does not depend on what someone installed by hand.
if ! python3 -c "import openpyxl, fontTools" >/dev/null 2>&1; then
  echo "Installing the Python packages in tools/requirements.txt ..."
  python3 -m pip install --quiet --disable-pip-version-check -r "$(dirname "${BASH_SOURCE[0]}")/requirements.txt" \
    || python3 -m pip install --quiet --disable-pip-version-check --break-system-packages -r "$(dirname "${BASH_SOURCE[0]}")/requirements.txt" \
    || echo "WARNING: could not install tools/requirements.txt; the export or the font check may fail (run tools/setup_tools.sh)."
fi

QUICK=0
RERUN=0
for arg in "$@"; do
  case "$arg" in
    --quick) QUICK=1 ;;
    --rerun-failed) RERUN=1 ;;
  esac
done
# One click test per core (each is an invisible screen plus a running game), but never more than four: the unit tests run beside them.
cores="$(nproc 2>/dev/null || echo 4)"
[ "$cores" -gt 4 ] && cores=4
[ "$cores" -lt 2 ] && cores=2
JOBS="${JOBS:-$cores}"
# What every click test did on every run: when, its name, ok or FAILED, and seconds (2026-12-06). The slowest start first next time, so the
# last test to start is not also the longest; tools/gate_history.sh counts the failures. Kept in .tools/ and never committed.
HISTORY=".tools/gate_history.tsv"
mkdir -p .tools

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# Use a locally downloaded Godot if there is one, otherwise whatever is on
# the PATH. tools/get_godot.sh puts one in .tools/.
GODOT="${GODOT:-}"
if [ -z "$GODOT" ]; then
  if [ -x ".tools/godot" ]; then GODOT=".tools/godot"
  elif command -v godot >/dev/null 2>&1; then GODOT="godot"
  else
    echo "Cannot find Godot. Run tools/get_godot.sh, or set GODOT=/path/to/godot" >&2
    exit 1
  fi
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
failures=0

step() {
  echo
  echo "--------------------------------------------------------------"
  echo "$1"
  echo "--------------------------------------------------------------"
}

fail() {
  echo ">> FAILED: $1"
  failures=$((failures + 1))
}

step "1/4  Exporting the workbook and checking the data"
python3 tools/export_data.py || fail "the workbook has errors in it."
python3 tools/test_venue_exporter.py > /dev/null || fail "the venue exporter checks (tools/test_venue_exporter.py) did not pass."
python3 tools/test_amendment_exporter.py > /dev/null || fail "the amendment exporter checks (tools/test_amendment_exporter.py) did not pass."
# The economy map (P19, 2026-11-25): the four outputs in design/economy/ must match a fresh run, so a change to Balance, the shop, events,
# staff or stage pay cannot leave the map stale. Fix: python3 tools/economy_map.py, then commit the result.
python3 tools/test_promise_exporter.py > /dev/null || fail "the promise exporter checks (tools/test_promise_exporter.py) did not pass."
python3 tools/test_campaign_exporter.py > /dev/null || fail "the campaign exporter checks (tools/test_campaign_exporter.py) did not pass."
python3 tools/test_accusation_exporter.py > /dev/null || fail "the accusation exporter checks (tools/test_accusation_exporter.py) did not pass."
python3 tools/test_gate_tools.py > /dev/null || fail "the gate-helper checks (tools/test_gate_tools.py) did not pass."
python3 tools/test_economy_map.py > /dev/null || fail "the economy map checks (tools/test_economy_map.py) did not pass."
python3 tools/economy_map.py --check || fail "design/economy/ is out of date: run python3 tools/economy_map.py and commit the result."
# Excel's "repair" prompt on opening the workbook comes from broken formula records.
python3 tools/workbook/check_formulas.py || fail "the workbook has formula records Excel would repair."
# No prompt text inside a picture, and the same creator on all of them (Cameron, 2026-12-30). On GitHub it only
# warns, so a fresh upload of Cameron's does not fail there; at the desk it must be fixed.
python3 tools/clean_images.py --selftest || fail "the picture cleaner's self-test failed."
if ! python3 tools/clean_images.py --check; then
  [ -n "${CI:-}" ] && echo ">> WARNING: some pictures hold hidden text: run python3 tools/clean_images.py" \
    || fail "some pictures hold hidden text: run python3 tools/clean_images.py and commit the result."
fi
# The helper that makes scripted edits refuse the mistakes that once corrupted a test file (2026-11-19).
python3 tools/safe_edit.py --selftest || fail "the safe-edit helper's self-test failed."
# Enough opponent bill lines for 30 turns without a repeat (a warning only: it
# is a random simulation, so an unrelated edit can shift it by a line).
python3 tools/cue_coverage.py --pct 85 --parts-pct 75 --runs 200 --check > /tmp/cue_coverage.txt \
  || { tail -3 /tmp/cue_coverage.txt; echo ">> WARNING: some opponent line pools would repeat; run tools/cue_coverage.py --list"; }

# A new class_name script is only known to the project once Godot has scanned it.
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true

step "2/4  Booting the game"
# The boot check scene is named explicitly: the main scene is the battle, and
# running that here would silently stop checking the data and the font.
"$GODOT" --headless --path . scenes/menus/BootCheck.tscn --quit-after 3 || fail "the game did not start cleanly."

# Every script under scripts/, tools/ and tests/ must compile, so a removed
# constant in a tool nobody runs daily still fails the build (2026-10-29).
"$GODOT" --headless --path . tools/compile_check.tscn || fail "a script does not compile (see DID NOT LOAD above)."

# The click tests need a screen (xvfb gives an invisible one). Start them now,
# in the background, so they overlap with the unit tests below.
click_pid=""
if [ "$QUICK" -eq 0 ]; then
  if command -v xvfb-run >/dev/null 2>&1; then
    (
      # One line per test: its name, and ok or FAILED. Each gets its own user
      # data folder (XDG_DATA_HOME), so parallel saves cannot collide.
      # Longest first: a test with no recorded time counts as long, so a new one never starts last.
      python3 tools/gate_order.py "$HISTORY" tests/interaction/*_test.tscn | xargs -P "$JOBS" -I{} bash -c '
        name=$(basename "$1" .tscn)
        dir="$2/$name"; mkdir -p "$dir"
        started=$(date +%s)
        if XDG_DATA_HOME="$dir" xvfb-run -a --server-args="-screen 0 1080x2340x24" \
              "$3" --path . "$1" > "$dir/log.txt" 2>&1; then
          status=ok
        else
          status=FAILED
        fi
        echo "$status $name" >> "$2/results.txt"
        echo "$name $status $(( $(date +%s) - started ))" >> "$2/times.txt"' _ {} "$WORK" "$GODOT"
    ) &
    click_pid=$!
  else
    echo ">> SKIPPED: xvfb-run is not installed, so buttons will not be clicked."
    echo "   On Debian or Ubuntu: sudo apt-get install xvfb"
  fi
fi

step "3/4  Running the unit tests"
# The test files are dealt over UNIT_JOBS processes (2026-12-23: one process took about ten minutes), each with its own user data folder so
# saves cannot collide. Every file still runs, and the count of files run is checked against the count on disk. UNIT_JOBS=1 is the old way.
UNIT_JOBS="${UNIT_JOBS:-3}"
find tests -name 'test_*.gd' | sort > "$WORK/unit_files.txt"
unit_pids=()
for ((shard = 0; shard < UNIT_JOBS; shard++)); do
  dir="$WORK/units_$shard"; mkdir -p "$dir"
  files="$(awk -v n="$UNIT_JOBS" -v s="$shard" 'NR % n == s {print "res://" $0}' "$WORK/unit_files.txt" | paste -sd, -)"
  [ -z "$files" ] && continue
  XDG_DATA_HOME="$dir" "$GODOT" --headless --path . -s addons/gut/gut_cmdln.gd -gtest="$files" -gexit > "$dir/log.txt" 2>&1 &
  unit_pids+=("$!")
done
unit_bad=0
for pid in "${unit_pids[@]}"; do wait "$pid" || unit_bad=1; done
sed -s 's/\x1b\[[0-9;]*m//g' "$WORK"/units_*/log.txt > "$WORK/units.txt"
grep -B0 -A3 '\[Failed\]' "$WORK/units.txt" | head -80
awk '/^Scripts +[0-9]/ {s += $2} /^Tests +[0-9]/ {t += $2} /^Passing Tests/ {p += $3} /^Failing Tests/ {f += $3}
     END {printf "  %d test files, %d tests, %d passed, %d failed\n", s, t, p, f}' "$WORK/units.txt"
unit_ran="$(awk '/^Scripts +[0-9]/ {s += $2} END {print s + 0}' "$WORK/units.txt")"
[ "$unit_ran" -eq "$(wc -l < "$WORK/unit_files.txt")" ] || fail "only $unit_ran of $(wc -l < "$WORK/unit_files.txt") unit test files ran."
[ "$unit_bad" -eq 0 ] || fail "one or more tests did not pass."

if [ -n "$click_pid" ]; then
  step "4/4  Clicking every button that has to be clickable"
  wait "$click_pid"
  # With --rerun-failed, a failed test gets one more run on its own now that nothing else is running. Passing alone is reported as
  # "failed under load" (it still counts in the history, and the gate prints a warning), failing alone is a real failure.
  if [ "$RERUN" -eq 1 ]; then
    for name in $(grep '^FAILED ' "$WORK/results.txt" 2>/dev/null | cut -d' ' -f2); do
      echo "  rerunning $name alone ..."
      dir="$WORK/${name}_alone"; mkdir -p "$dir"
      if XDG_DATA_HOME="$dir" xvfb-run -a --server-args="-screen 0 1080x2340x24" "$GODOT" --path . "tests/interaction/$name.tscn" > "$dir/log.txt" 2>&1; then
        sed -i "s/^FAILED $name\$/LOADFAIL $name/" "$WORK/results.txt"
      fi
    done
  fi
  while read -r status name; do
    case "$status" in
      LOADFAIL) echo "  ok (failed under load, passed alone)  $name" ;;
      *) echo "  $status  $name" ;;
    esac
    if [ "$status" = "FAILED" ]; then
      fail "$name did not work with real clicks. Its log:"
      tail -40 "$WORK/$name/log.txt"
    fi
  done < <(sort -k2 "$WORK/results.txt" 2>/dev/null)
  if grep -q '^LOADFAIL ' "$WORK/results.txt" 2>/dev/null; then
    echo ">> WARNING: $(grep -c '^LOADFAIL ' "$WORK/results.txt") click test(s) failed under load and passed alone. Each is a flake to fix: tools/gate_history.sh counts them."
  fi
  # Record this run: one line per click test (date, name, ok / FAILED / LOADFAIL, seconds).
  now="$(date +%Y-%m-%dT%H:%M:%S)"
  while read -r name status secs; do
    final="$(grep -E " $name\$" "$WORK/results.txt" | head -1 | cut -d' ' -f1)"
    [ "$final" = "LOADFAIL" ] && status="LOADFAIL"
    printf '%s\t%s\t%s\t%s\n' "$now" "$name" "$status" "$secs" >> "$HISTORY"
  done < "$WORK/times.txt"
fi

# Every screen at both phone shapes and every text size: no word stacked a letter to a
# line, nothing partly off screen (tools/text_sweep.gd; overlap and small buttons are
# reported in the CSV but do not fail). Runs after the click tests, in the full run only.
if [ "$QUICK" -eq 0 ] && command -v xvfb-run >/dev/null 2>&1; then
  # All three UI styles (P9): Living Office, then Broadcast and Woodblock.
  for sweep_style in "" broadcast woodblock; do
    step "Text sweep: every screen at every text size (${sweep_style:-living office})"
    if SWEEP_STYLE="$sweep_style" tools/text_sweep.sh "$WORK/text_sweep_${sweep_style:-living}.csv" > "$WORK/text_sweep.log" 2>&1; then
      cat "$WORK/text_sweep.log"
    else
      cat "$WORK/text_sweep.log"
      grep -E "letter_stacking|off_screen" "$WORK/text_sweep_${sweep_style:-living}.csv" | head -20
      fail "a screen has letter-stacked or off-screen text in ${sweep_style:-living office} (see tools/text_sweep.sh)."
    fi
  done
fi

echo
if [ "$failures" -eq 0 ]; then
  echo "=============================================================="
  echo "  All checks passed."
  echo "=============================================================="
  exit 0
fi

echo "=============================================================="
echo "  $failures check(s) failed. See the output above."
echo "=============================================================="
exit 1
