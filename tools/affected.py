#!/usr/bin/env python3
"""Which checks does my change need? (2026-12-06)

    python3 tools/affected.py              show the plan for everything changed since main (committed, staged, unstaged, new files)
    python3 tools/affected.py --run        show it, then run the unit tests and click tests it picked
    python3 tools/affected.py --base REF   compare with REF instead of origin/main (or main)
    python3 tools/affected.py --files A B  name the changed files yourself

While working, the full gate is slow because it checks everything, and most edits touch a small corner. This reads
the changed files, follows who uses them (the scripts that mention a changed class), and picks:

  * the unit test scripts (tests/test_*.gd) that mention any of those classes or files,
  * the click tests (tests/interaction/*_test.tscn) whose test or driver scripts mention them,
  * whether the text sweep is worth running (anything that draws: scripts/ui, scenes, themes, pictures, Text rows).

It is a guide for working, never the merge gate: a change to the data, the autoloads, the project settings or a
shared test helper cannot be followed this way, so the plan then says "run the whole quick gate" and picks nothing.
tools/verify.sh stays the check that must pass before a merge.
"""
import glob
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)

# A change to any of these touches the whole game: no short list is trustworthy, so say so.
WIDE = ("scripts/autoload/", "data/", "project.godot", "design/Game_Workbook.xlsx", "tests/interaction/ui_wait.gd",
        "tests/interaction/hand_point.gd", "tools/export_data.py", "addons/")
# A change to any of these can alter what is drawn, so the text sweep is worth running.
DRAWS = ("scripts/ui/", "scenes/", "assets/ui_styles/", "assets/fonts/", "assets/backgrounds/", "assets/icons/", "assets/characters/",
         "assets/cards/", "assets/campaign/", "design/Game_Workbook.xlsx")
# A class mentioned by more than this share of the scripts counts as a hub.
HUB_SHARE = 0.12
# A word in more than this share of the click tests does not help choose between them.
CLICK_COMMON = 0.3
# Words in file names that say nothing about the area, and the clicks that walk the main screens.
GENERIC = {"rules", "views", "view", "controller", "screen", "parts", "panel", "card", "text", "data", "list", "popup"}
# A word in a file name whose click test is named differently.
ALIASES = {"station": ("travel_test",), "tracks": ("travel_test",), "trip": ("travel_test",)}
SMOKE = ("click_test", "office_menus_test", "loop_test")


def git(*args):
    return subprocess.run(["git", *args], capture_output=True, text=True, cwd=ROOT).stdout


def changed_files(base):
    names = set(git("diff", "--name-only", base + "...HEAD").split())
    names |= set(git("diff", "--name-only", "HEAD").split())
    names |= set(git("ls-files", "--others", "--exclude-standard").split())
    return sorted(n for n in names if os.path.exists(n) or True)


def read(path):
    try:
        with open(path, encoding="utf-8") as handle:
            return handle.read()
    except (OSError, UnicodeDecodeError):
        return ""


def class_of(path):
    """The name other scripts use for this file: its class_name, else the file's own name."""
    found = re.search(r"^class_name\s+(\w+)", read(path), re.M)
    return found.group(1) if found else os.path.splitext(os.path.basename(path))[0]


def main(argv):
    base = "origin/main" if subprocess.run(["git", "rev-parse", "--verify", "-q", "origin/main"], capture_output=True, cwd=ROOT).returncode == 0 else "main"
    if "--base" in argv:
        base = argv[argv.index("--base") + 1]
    if "--files" in argv:
        # Name the changed files yourself (also how the picking is tried out): --files scripts/rules/Codex.gd tests/test_x.gd
        changed = [a for a in argv[argv.index("--files") + 1:] if not a.startswith("--")]
    else:
        changed = changed_files(base)
    if not changed:
        print("Nothing has changed since %s: nothing to check." % base)
        return 0

    wide = [c for c in changed if c.startswith(WIDE) or c in WIDE]
    draws = any(c.startswith(DRAWS) or c in DRAWS for c in changed)
    sources = sorted(glob.glob("scripts/**/*.gd", recursive=True))
    tests = sorted(t for t in glob.glob("tests/**/*.gd", recursive=True) if not t.startswith("tests/interaction/") and os.path.basename(t).startswith("test_"))
    click_scenes = sorted(glob.glob("tests/interaction/*_test.tscn"))
    click_files = {}
    for scene in click_scenes:
        name = os.path.basename(scene)[: -len(".tscn")]
        base_name = name[: -len("_test")]
        click_files[name] = [p for p in (f"tests/interaction/{name}.gd", f"tests/interaction/{base_name}_driver.gd") if os.path.exists(p)]

    # The words that stand for each changed script, then each script that mentions one of them (one step: following the
    # users of the users reaches half the game). A class that most scripts mention (GameState, Text, ...) is a hub:
    # a change to one is "wide", and a hub is never followed on the way to something else.
    texts = {s: read(s) for s in sources}
    names = {s: class_of(s) for s in sources}
    word_re = {n: re.compile(r"\b%s\b" % re.escape(n)) for n in set(names.values()) if len(n) > 2}
    users = {n: {s for s, t in texts.items() if names[s] != n and rx.search(t)} for n, rx in word_re.items()}
    hubs = {n for n, u in users.items() if len(u) > HUB_SHARE * len(sources)}
    words = {names[c] for c in changed if c in names}
    for hub in sorted(words & hubs):
        wide.append("%s (used by %d scripts)" % (hub, len(users[hub])))
    seen = set(words)
    for w in words - hubs:
        seen |= {names[u] for u in users.get(w, ())} - hubs
    # Changed non-script files: pictures and scenes are found by file name in the tests and drivers.
    stems = {os.path.splitext(os.path.basename(c))[0] for c in changed if c.lower().endswith((".png", ".tscn", ".tres", ".ttf", ".otf", ".svg"))}
    needles = seen | stems
    # A click test reaches a rule through the screen that uses it, so for clicks the search goes one step further.
    far = set(seen)
    for w in seen - hubs:
        far |= {names[u] for u in users.get(w, ())} - hubs
    click_needles = far | stems

    def mentions(text, wanted=None):
        return any(re.search(r"\b%s\b" % re.escape(n), text) for n in (needles if wanted is None else wanted) if len(n) > 2)

    # A word that most click tests mention (OfficeScreen, BattleScreen) tells nothing about which of them a change reaches.
    click_text = {n: "\n".join(read(f) for f in files) for n, files in click_files.items()}
    common = {w for w in click_needles if len(w) > 2 and sum(1 for t in click_text.values() if re.search(r"\b%s\b" % re.escape(w), t)) > CLICK_COMMON * len(click_text)}
    click_needles = {w for w in click_needles if w not in common or w in words or w in stems}

    picked_unit = sorted({t for t in tests if t in changed or mentions(read(t))})
    picked_click = sorted({n for n, files in click_files.items() if any(f in changed for f in files) or any(mentions(read(f), click_needles) for f in files)})

    # Click tests are also found by name: Venue* files point at venue_test and venue_gift_test. Anything that draws (scripts/ui,
    # scenes) also gets the smoke clicks, since the whole game is reached through the Office.
    stem_words = set()
    for c in changed:
        if c.endswith(".gd") and c.startswith("scripts/"):
            for w in re.findall(r"[A-Z][a-z]+|[a-z]+", os.path.splitext(os.path.basename(c))[0]):
                if w.lower() not in GENERIC and len(w) > 3:
                    stem_words.add(w.lower())
    for n in click_files:
        if any(w in n.split("_") for w in stem_words):
            picked_click.append(n)
    for w in stem_words:
        picked_click.extend(n for n in ALIASES.get(w, ()) if n in click_files)
    if any(c.startswith(("scripts/ui/", "scenes/")) for c in changed):
        picked_click.extend(n for n in SMOKE if n in click_files)
    picked_click = sorted(set(picked_click))

    print("Changed since %s: %d file(s)." % (base, len(changed)))
    if wide:
        print("\nA shared piece changed (%s)." % ", ".join(wide[:4] + (["..."] if len(wide) > 4 else [])))
        print("The short list below may miss something; run the whole quick gate:  tools/verify.sh --quick")
    print("\nUnit tests picked (%d of %d):" % (len(picked_unit), len(tests)))
    for t in picked_unit:
        print("  " + t)
    print("\nClick tests picked (%d of %d):" % (len(picked_click), len(click_files)))
    for n in picked_click:
        print("  " + n)
    print("\nText sweep: %s" % ("worth running (something that draws changed): tools/text_sweep.sh" if draws else "not needed (nothing that draws changed)"))
    print("\nThe full tools/verify.sh is still the check before a merge.")

    if "--run" not in argv:
        return 0
    status = 0
    if picked_unit:
        select = ",".join("res://" + t for t in picked_unit)
        print("\n== unit tests ==")
        status |= subprocess.run([".tools/godot", "--headless", "--path", ".", "-s", "addons/gut/gut_cmdln.gd", "-gtest=" + select, "-gexit"], cwd=ROOT).returncode
    if picked_click:
        print("\n== click tests ==")
        status |= subprocess.run(["tools/click_test.sh", *picked_click], cwd=ROOT).returncode
    return 1 if status else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
