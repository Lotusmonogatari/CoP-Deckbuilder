#!/usr/bin/env python3
"""Code shape report for the GDScript in scripts/ (a report only; it never edits or deletes).

Lists three things Cameron and the programmer need to see before a cleanup:
  1. the biggest files (the project rule is small files),
  2. the longest functions (hard to read, test and change),
  3. private functions (name starts with _) that nothing else mentions: candidates
     for removal. These are CANDIDATES: names can also be reached by string (a signal
     hooked up in a scene, a call by name). The report searches scripts, tools, tests
     and scenes for the bare name, so a hit anywhere keeps a function off the list.
     Nothing is deleted without Cameron's say-so (design/CLEANUP_CANDIDATES.md).

Usage: python3 tools/code_shape.py [output.md]     (default: print to the screen)
Limits come from the two constants below; they are review thresholds, not game rules.
"""
import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MAX_FILE_LINES = 1000      # gdlint's default; the project asks for "small files"
MAX_FUNC_LINES = 100       # past this a function is usually doing several jobs
# Names the engine calls by itself: never "unused".
ENGINE_HOOKS = re.compile(
    r"^_(ready|process|physics_process|input|unhandled_input|unhandled_key_input|draw|init|"
    r"enter_tree|exit_tree|notification|gui_input|get|set|get_property_list|to_string|"
    r"can_drop_data|drop_data|get_drag_data|get_minimum_size|make_custom_tooltip|"
    r"validate_property|property_can_revert|property_get_revert|shortcut_input|"
    r"has_point|get_configuration_warnings|iter_init|iter_next|iter_get)$")
FUNC = re.compile(r"^(?:static\s+)?func\s+(\w+)\s*\(")


def read(path: Path) -> list[str]:
    return path.read_text(encoding="utf-8", errors="replace").split("\n")


def analyse() -> tuple[list, list, list]:
    files = sorted((ROOT / "scripts").rglob("*.gd"))
    sizes, longest, defs = [], [], []
    for path in files:
        rel = str(path.relative_to(ROOT))
        lines = read(path)
        sizes.append((len(lines), rel))
        starts = [(i, FUNC.match(line).group(1)) for i, line in enumerate(lines) if FUNC.match(line)]
        for n, (i, name) in enumerate(starts):
            # The body is the indented (or blank) lines after the signature: constants and the next function's comments do not count.
            end = starts[n + 1][0] if n + 1 < len(starts) else len(lines)
            body = i + 1
            while body < end and (not lines[body].strip() or lines[body][0] in "\t )"):
                body += 1
            while not lines[body - 1].strip():
                body -= 1
            end = body
            longest.append((end - i, name, rel, i + 1))
            if name.startswith("_") and not ENGINE_HOOKS.match(name):
                defs.append((name, rel, i + 1))
    return sizes, longest, defs


def unreferenced(defs: list) -> list:
    """Private functions whose bare name appears nowhere except on its own def line."""
    uses: Counter = Counter()   # every word once, counted in one pass (searching per function took minutes)
    for folder in ("scripts", "scenes", "tools", "tests"):
        for path in (ROOT / folder).rglob("*"):
            if path.suffix in (".gd", ".tscn", ".tres"):
                uses.update(re.findall(r"\w+", path.read_text(encoding="utf-8", errors="replace")))
    found = []
    for name, rel, line in defs:
        if uses[name] <= 1:    # the one mention is the definition itself
            found.append((name, rel, line))
    return found


def table(head: list[str], rows: list[list]) -> str:
    out = ["| " + " | ".join(head) + " |", "|" + "---|" * len(head)]
    out += ["| " + " | ".join(str(c) for c in r) + " |" for r in rows]
    return "\n".join(out)


def main() -> None:
    sizes, longest, defs = analyse()
    big = sorted([s for s in sizes if s[0] > MAX_FILE_LINES], reverse=True)
    long_fn = sorted([f for f in longest if f[0] > MAX_FUNC_LINES], reverse=True)
    dead = unreferenced(defs)
    total = sum(n for n, _ in sizes)
    text = [
        "# Code shape report (draft, a report only: nothing was changed)",
        "",
        f"Made by `tools/code_shape.py`. {len(sizes)} scripts, {total:,} lines. "
        f"Files over {MAX_FILE_LINES} lines: {len(big)}. Functions over {MAX_FUNC_LINES} lines: "
        f"{len(long_fn)}. Private functions nothing else mentions: {len(dead)}.",
        "", "## Files over the size limit", "",
        table(["Lines", "File"], [[n, f] for n, f in big]),
        "", "## Longest functions", "",
        table(["Lines", "Function", "File", "At line"], [list(f) for f in long_fn[:40]]),
        "", "## Private functions nothing else mentions (candidates only)", "",
        "Check each by hand before it goes in `design/CLEANUP_CANDIDATES.md`: a name can be "
        "reached by a string that this search would only catch if the name is spelled out.", "",
        table(["Function", "File", "At line"], [list(d) for d in dead]),
    ]
    report = "\n".join(text) + "\n"
    if len(sys.argv) > 1:
        Path(sys.argv[1]).write_text(report, encoding="utf-8")
        print(f"wrote {sys.argv[1]}: {len(big)} big files, {len(long_fn)} long functions, "
              f"{len(dead)} unreferenced private functions")
    else:
        print(report)


if __name__ == "__main__":
    main()
