# Editing the design workbook safely

The workbook (`design/Game_Workbook.xlsx`) is the source of truth for all content. **Never save it with openpyxl**: a load/save round trip silently corrupts cached values (it wiped the Stages tab's formula results and altered Sanban numbers). openpyxl is fine for *reading*.

`wbx.py` edits the raw XML instead, so only the cells you touch change:

```python
import sys; sys.path.insert(0, "tools/workbook")
from wbx import WB
w = WB("design/Game_Workbook.xlsx")
w.rows("Modifiers")                                   # {row: {column letter: text}}
w.find_row("Boosters", "BO19")                        # row number of a key
w.set_cell("Boosters", w.find_row("Boosters", "BO19"), "F", "M33", style_from=4)
w.append_row("Modifiers", {"A": "M99", "B": "Name", "M": 1}, style_row=w.last_data_row("Modifiers"))
w.save()
w.delete_row("Text", w.find_row("Text", "some.key"))   # removes the row and moves the rows below it up; plain data tabs only
```

Text goes in as inline strings; `sharedStrings.xml` is never touched. Numbers go in as numbers (not text).

## Copying a row

```python
new_row = w.copy_row("Stages", "ST05", {"A": "ST272", "Stage (EN)": "Town Hall on Harbor Dredging", "Background ID": "ST05"})
w.save()
```

`copy_row(name, from_key, overrides)` appends a copy of the row whose key is `from_key` and returns its row number. Numbers stay numbers (`w.rows()` gives text, so a hand copy would turn them into text), formula cells become their plain values (the Stages tab's Segment check and Favored suit are formulas on older rows, and hand-copied shared formulas make Excel ask to repair the file), `overrides` takes a column letter or the header text from row 1 (None blanks a cell), and a new key is required. `append_rows(name, rows)` adds many rows in one pass (each a dictionary by column letter or header text): use it for a package, where thousands of `append_row` calls take many minutes. `typed_row(name, row)` reads a row with real types. `python3 tools/workbook/selftest.py` covers both. A new Combat stage still needs its Affinity column; `design/CONTENT_GUIDE.md` section 4.4 has the full recipe.

## After every edit

1. `python3 tools/export_data.py` must end with "No errors". **Read the last lines of its own output, not a filtered view**: if the exporter itself crashes (a Python traceback), a `grep` for "No errors" prints nothing and looks like silence, not failure (this hid a crash on 2026-11-29). Check the exit code too (`echo $?` is 0).
2. Confirm only the sheets you meant changed (compare the zip members byte for byte; `selftest.py` shows the idea).
3. `tools/verify.sh`, then commit the workbook **and** the regenerated `data/*.json` together.
4. Keep a copy before a big edit (`cp ... /tmp/...`), because the workbook is binary and a bad edit is hard to diff.

`python3 tools/workbook/selftest.py` checks the helper against a throwaway copy.

Adding a whole new sheet: `wbx.add_sheet(path, name, headers, rows, widths)` (a function of the module, not of `WB`; plain inline strings, numbers stay numbers) appends it at the end; then give the tab a spec in `tools/export_data.py` (`SHEETS`, with `"optional_sheet": True` so older copies still export) and its checks. `archive/pool_draft_2026-11-29.py` is a worked example (the Accusers, Claims and Outlets tabs). `WB.set_cell` writes one cell, `WB.append_row` adds a row, `WB.delete_row` removes one; always `w.save()` last. Header comments (notes) and the other bigger operations were done with hand-built XML parts; the batch scripts in `archive/` show how. A batch script should be safe to run twice (skip what already exists) and say what it did.

## `archive/`: the scripts that built the content batches

Historical record, **not runnable as they stand** (they hard-code scratch paths such as `/tmp/claude-0/...` and read draft workbooks). Kept so a future session can see how each batch was generated and reuse the techniques:

| Folder | What it built |
|---|---|
| `b1/` | Batch 1: transition pools, eight topic rooms, committee questions, cues |
| `b2/` | Batch 2: twenty bills BI31-BI50, party-position model, law effects, reports |
| `b3/` | Batch 3: 69 rooms and 20 levels for the new bills, topic cues |
| `b4/` | Visitors per bill, Level Intro cues |
| `b5/` | Opponent-specific cues |
| `b6/` | Gap-filling batch: questions, transitions, ticker |
| `b7/` | Opponent line expansion: frames filled into short pools, shared Ally lines (2026-11-04) |
| `audits/` | Read-only audit scripts (content gaps, tone, depth, consistency) |

Guides for writing the content itself: `design/CONTENT_GUIDE.md`, `design/EDITING_TEXT.md`.

## Excel's "repair" message

**Never write a value over a formula cell** (the Stages tab's Win % and Segment check are shared formulas): `set_cell` now refuses to overwrite a shared formula's master, and `w.set_cached_value("Stages", row, "J", 0.35)` refreshes just the stored number. On 2026-11-30 a Win % edit overwrote J89, the master of a shared formula, and Excel said "Removed Records: Shared formula from /xl/worksheets/sheet6.xml part"; `check_formulas.py` now also reports a shared formula whose master is missing.

`python3 tools/workbook/check_formulas.py` finds what makes Excel say "Removed Records: Shared formula ..." or "Formula from /xl/calcChain.xml": a shared formula whose range does not contain its own cells, or a calcChain entry for a cell that no longer holds a formula. `WB.save()` now drops `calcChain.xml` on every save (Excel rebuilds it silently); `tools/verify.sh` runs the check.
