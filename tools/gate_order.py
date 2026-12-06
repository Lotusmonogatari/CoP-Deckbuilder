#!/usr/bin/env python3
"""Prints the click-test scenes it is given, slowest first (2026-12-06).

    python3 tools/gate_order.py .tools/gate_history.tsv tests/interaction/*_test.tscn

tools/verify.sh starts its click tests in this order, so the longest one is never the last to start (which
would leave three cores idle while it finishes). The times come from the gate's own history file: one line per
run per test, "date<TAB>name<TAB>status<TAB>seconds". A test with no recorded time is treated as the longest of
all, so a new test starts early. A scene is printed once per line, as xargs expects.
"""
import os
import sys


def latest_seconds(history_path):
    """The most recent recorded time for each test name (a failed run's time is skipped: it may have been cut short)."""
    seconds = {}
    if not os.path.exists(history_path):
        return seconds
    with open(history_path, encoding="utf-8") as handle:
        for line in handle:
            parts = line.rstrip("\n").split("\t")
            if len(parts) != 4 or parts[2] == "FAILED":
                continue
            try:
                seconds[parts[1]] = int(parts[3])
            except ValueError:
                continue
    return seconds


def main(argv):
    if len(argv) < 2:
        print("usage: gate_order.py HISTORY SCENE...", file=sys.stderr)
        return 2
    seconds = latest_seconds(argv[0])
    scenes = argv[1:]

    def key(scene):
        name = os.path.basename(scene)[: -len(".tscn")]
        # Unknown first (infinite), then slowest, then by name so the order is the same every time.
        return (-seconds.get(name, 10 ** 9), name)

    for scene in sorted(scenes, key=key):
        print(scene)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
