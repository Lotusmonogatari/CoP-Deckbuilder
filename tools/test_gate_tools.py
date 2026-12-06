#!/usr/bin/env python3
"""Checks for the gate's own helpers (2026-12-06): tools/gate_order.py and tools/affected.py.

    python3 tools/test_gate_tools.py

gate_order must put the slowest click test first, a test it has no time for before all the rest, and never use a failed
run's time; affected.py must pick the unit test that names a changed class, say "shared piece" for a class most
scripts use, and leave a change in nothing but a document with nothing to run.
"""
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
failures = []


def check(ok, what):
    print(("  ok  " if ok else "  X   ") + what)
    if not ok:
        failures.append(what)


def run(*args):
    return subprocess.run([sys.executable, *args], capture_output=True, text=True, cwd=ROOT).stdout


# gate_order: slowest first, unknown first of all, a FAILED run's time is not trusted.
with tempfile.NamedTemporaryFile("w", suffix=".tsv", delete=False) as handle:
    handle.write("d\tslow_test\tok\t90\nd\tquick_test\tok\t10\nd\tcut_short_test\tFAILED\t2\nd\tcut_short_test\tok\t50\n")
    history = handle.name
scenes = ["tests/interaction/%s.tscn" % n for n in ("quick_test", "slow_test", "new_test", "cut_short_test")]
order = [os.path.basename(s)[:-5] for s in run(os.path.join(HERE, "gate_order.py"), history, *scenes).split()]
check(order == ["new_test", "slow_test", "cut_short_test", "quick_test"], "click tests are ordered unknown, slowest, then quickest (%s)" % order)
check(run(os.path.join(HERE, "gate_order.py"), "/nonexistent/history.tsv", *scenes[:2]).split() == sorted(scenes[:2]), "with no history the order is by name")
os.unlink(history)

# affected: a rules class and its test; a hub class is wide; a document alone needs nothing.
picked = run(os.path.join(HERE, "affected.py"), "--files", "scripts/rules/Codex.gd")
check("tests/test_codex_rules.gd" in picked, "a change to Codex picks its unit test")
wide = run(os.path.join(HERE, "affected.py"), "--files", "scripts/autoload/GameState.gd")
check("shared piece" in wide.lower(), "a change to GameState is called a shared piece")
doc = run(os.path.join(HERE, "affected.py"), "--files", "design/CHANGELOG.md")
check("Unit tests picked (0 of" in doc and "Click tests picked (0 of" in doc, "a change in a document alone picks no tests")

print()
if failures:
    print("GATE TOOLS: FAIL (%d)" % len(failures))
    sys.exit(1)
print("GATE TOOLS: PASS")
