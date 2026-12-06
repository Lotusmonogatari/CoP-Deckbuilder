#!/usr/bin/env bash
# Which real-click tests have failed, and how often (2026-12-06). Reads .tools/gate_history.tsv, which tools/verify.sh
# appends to after every full run: "date<TAB>name<TAB>status<TAB>seconds" (status ok, FAILED, or LOADFAIL = failed
# under load but passed alone with --rerun-failed).
#
#   tools/gate_history.sh            every test that has ever failed, with its runs, failures and slowest time
#   tools/gate_history.sh --slowest  the 15 slowest tests by their latest time
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
HISTORY=".tools/gate_history.tsv"
if [ ! -s "$HISTORY" ]; then
  echo "No history yet: it is written by every full tools/verify.sh run."
  exit 0
fi
if [ "${1:-}" = "--slowest" ]; then
  awk -F'\t' '{ last[$2] = $4 } END { for (n in last) print last[n], n }' "$HISTORY" | sort -rn | head -15
  exit 0
fi
printf '%-34s %5s %7s %9s %8s\n' test runs failed underload slowest
awk -F'\t' '
  { runs[$2]++; if ($3 == "FAILED") failed[$2]++; if ($3 == "LOADFAIL") load[$2]++; if ($4 + 0 > slow[$2]) slow[$2] = $4 + 0 }
  END { for (n in runs) if (failed[n] + load[n] > 0) printf "%-34s %5d %7d %9d %7ds\n", n, runs[n], failed[n] + 0, load[n] + 0, slow[n] }
' "$HISTORY" | sort -k3,3nr -k4,4nr
echo "(only tests that have failed are listed; --slowest shows the longest ones)"
