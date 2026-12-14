"""Imports a bill package (a workbook of new rows plus an Attach List) into design/Game_Workbook.xlsx.

Written for BI53 and BI54 (2026-12-14); a general version of archive/bi53_uni_import_2026-12-14.py.

  python3 tools/workbook/import_bill_package.py PACKAGE.xlsx [--drop-visitors VI04,VI20]
         [--mirror-opponents ST355=ST187] [--set "Stages:ST351:Stage (JP)=..."] [--dry-run]

* Every tab of the package except README, QA and Attach List is appended row by row (headers matched by text).
* Each new stage's Affinity column is copied from the room it clones; the QA tab's row
  "Cloned source rooms ... ST351<-ST101; ST352<-ST189 ..." names them.
* Opponent Cues, Player Cues and Stage Questions attach rows are DERIVED (attach_tools.py) from the cloned rooms when the
  Attach List has none for those tabs (or with --auto-attach): every generic pool row of the family room gains the new stage.
* Attach List rows (the visitors) append a stage id to an existing row's Stage cell (a stage already listed is skipped).
  --drop-visitors leaves those visitors out; --mirror-opponents NEW=SOURCE lists NEW for every opponent that
  lists SOURCE (the way to give a room the same people as the room it clones).
* --set "Tab:Key:Header=value" overwrites one cell after the import (for example a Japanese name).
Safe to run twice: a tab whose first new key already exists is skipped.
"""
import argparse
import re
import sys
sys.path.insert(0, "tools/workbook")
import openpyxl
from wbx import WB, n2col, col2n

ap = argparse.ArgumentParser()
ap.add_argument("package")
ap.add_argument("--drop-visitors", default="")
ap.add_argument("--mirror-opponents", action="append", default=[])
ap.add_argument("--set", action="append", default=[])
ap.add_argument("--skip-keys", default="", help="comma list of new-row keys left out of the import (for example TC517,TD3838)")
ap.add_argument("--auto-attach", action="store_true", help="derive the Opponent Cues / Player Cues / Stage Questions attach rows from the cloned rooms and ignore the package's own rows for those tabs (automatic when the Attach List has none)")
ap.add_argument("--affinity-from", default="", help="NEW=SOURCE,... overrides the QA tab's cloned-rooms line (use the generic family room)")
args = ap.parse_args()

SKIP_TABS = {"README", "QA", "Attach List", "Room Cast"}
DROP = {v.strip() for v in args.drop_visitors.split(",") if v.strip()}
SKIP = {v.strip() for v in args.skip_keys.split(",") if v.strip()}
w = WB("design/Game_Workbook.xlsx")
pk = openpyxl.load_workbook(args.package, data_only=True)


def hdr_letters(tab):
    return {v: k for k, v in w.rows(tab)[1].items()}


# 1. New rows, tab by tab.
for ws in pk:
    if ws.title in SKIP_TABS:
        continue
    hl = hdr_letters(ws.title)
    heads = [c.value for c in ws[1]]
    rows = [r for r in ws.iter_rows(min_row=2, values_only=True) if r[0] not in (None, "") and str(r[0]) not in SKIP]
    if not rows:
        continue
    try:
        w.find_row(ws.title, str(rows[0][0]))
        print("skip (already there):", ws.title)
        continue
    except KeyError:
        pass
    for r in rows:
        w.append_row(ws.title, {hl[h]: v for h, v in zip(heads, r) if v is not None and h in hl},
                     style_row=w.last_data_row(ws.title))
    print("added", len(rows), "to", ws.title)

# 2. Affinity columns, copied from the cloned rooms named in the QA tab.
sources = {}
for r in pk["QA"].iter_rows(values_only=True):
    if r[0] and str(r[0]).startswith("Cloned source rooms"):
        sources = dict(re.findall(r"(ST\d+)<-(ST\d+)", " ".join(str(c) for c in r if c)))   # the list may sit in any cell of the row
for pair in [p for p in args.affinity_from.split(",") if p.strip()]:
    new_stage, source_stage = pair.split("=")
    sources[new_stage.strip()] = source_stage.strip()
arows = w.rows("Affinity")
col_of = {v: k for k, v in arows[1].items()}
last = max(col2n(c) for c in arows[1])
for st, src in sources.items():
    if st in col_of:
        continue
    last += 1
    letter = n2col(last)
    for rn in arows:
        value = st if rn == 1 else w.typed_row("Affinity", rn).get(col_of[src])
        if isinstance(value, str) and value.startswith("="):
            raise SystemExit(f"Affinity {st} row {rn}: copied value {value!r} is a formula; clones must hold plain values (Cameron, 2026-12-14)")
        w.set_cell("Affinity", rn, letter, value, style=w.sty("Affinity", f"{col_of[src]}{rn}"))
    col_of[st] = letter
print("affinity columns added:", len(sources))


# 3. Attach List: append a stage id to existing rows' Stage cells.
def append_stage(tab, key, column, stages):
    row = w.find_row(tab, key)
    letter = hdr_letters(tab)[column]
    cur = w.typed_row(tab, row).get(letter)
    have = [s.strip() for s in ("" if cur is None else str(cur)).split(";") if s.strip()]
    add = [s for s in stages if s not in have]
    if add:
        w.set_cell(tab, row, letter, "; ".join(have + add))
        return 1
    return 0


POOL_TABS = ("Opponent Cues", "Player Cues", "Stage Questions")
attach_rows = [r for r in pk["Attach List"].iter_rows(min_row=2, values_only=True) if r[0]] if "Attach List" in pk.sheetnames else []
auto = args.auto_attach or not any(r[0] in POOL_TABS for r in attach_rows)
done = 0
for tab, key, column, _action, value, _why in attach_rows:
    if tab == "Visitors" and key in DROP:
        continue
    if auto and tab in POOL_TABS:
        continue          # derived below from the cloned rooms
    done += append_stage(tab, key, column, [s.strip() for s in value.split(";") if s.strip()])
print("attach edits (from the Attach List):", done)

# 3b. Derived attaches: every generic pool row of a cloned family room also lists the new stage.
if auto:
    from attach_tools import derive_stage_attaches
    print("auto-attach from the cloned rooms:", ", ".join(f"{new}<-{fam}" for new, fam in sources.items()))
    for tab in POOL_TABS:
        hl = hdr_letters(tab)
        edits, counts = derive_stage_attaches(w.rows(tab), hl["Stage ID"], hl.get("Bill ID"), hl.get("Component ID"), sources)
        w.set_cells(tab, [(row, hl["Stage ID"], text) for row, text in edits.items()])
        print(f"  {tab}: {len(edits)} rows;", ", ".join(f"{new} {n}" for new, n in counts.items() if n))

# 4. Mirror: NEW is listed by every opponent that lists SOURCE.
for spec in args.mirror_opponents:
    new, source = spec.split("=")
    letter = hdr_letters("Opponents")["Stage"]
    n = 0
    for row, cells in w.rows("Opponents").items():
        if row > 1 and source in [s.strip() for s in str(cells.get(letter, "")).split(";")]:
            n += append_stage("Opponents", cells["A"], "Stage", [new])
    print(f"mirrored {source} -> {new}: {n} opponents")

# 4b. A "Room Cast" tab (Stage ID, Opponent ID, Reason) sets each listed room's cast exactly.
if "Room Cast" in pk.sheetnames:
    from cast_tools import set_room_cast
    cast = {}
    for r in pk["Room Cast"].iter_rows(min_row=2, values_only=True):
        if r[0] and r[1]:
            cast.setdefault(str(r[0]), []).append(str(r[1]))
    for stage_id, ids in cast.items():
        print("room cast", stage_id, len(ids), "people (added, removed):", set_room_cast(w, stage_id, ids))

# 5. One-off cell overwrites.
for spec in args.set:
    head, value = spec.split("=", 1)
    tab, key, column = head.split(":", 2)
    w.set_cell(tab, w.find_row(tab, key), hdr_letters(tab)[column], value)
    print("set", tab, key, column)

w.save()
