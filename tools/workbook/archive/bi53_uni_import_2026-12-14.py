"""BI53 Hokkaido Uni Promotion Act: imports Cameron's package (2026-12-14).

Appends the package's new rows tab by tab, copies each new stage's Affinity column from the room it
clones, then applies the Attach List edits (append a stage id to existing rows). Visitors are narrowed
by Cameron's choice: only six are attached to ST342 (see KEEP_VISITORS).
Safe to run twice: a tab whose first new key already exists is skipped, an append skips a stage already listed.
Usage: python3 tools/workbook/archive/bi53_uni_import_2026-12-14.py <package.xlsx>
"""
import sys
sys.path.insert(0, "tools/workbook")
import openpyxl
from wbx import WB, n2col, col2n

PKG = sys.argv[1]
SKIP_TABS = {"README", "QA", "Attach List"}
KEEP_VISITORS = {"VI02", "VI12", "VI13", "VI177", "VI182", "VI188"}   # 3 District + 3 Capitol, so the room mixes
AFFINITY_FROM = {"ST342": "ST07", "ST343": "ST16", "ST344": "ST13", "ST345": "ST05", "ST346": "ST21",
                 "ST347": "ST19", "ST348": "ST20", "ST349": "ST03", "ST350": "ST02"}

w = WB("design/Game_Workbook.xlsx")
pk = openpyxl.load_workbook(PKG, data_only=True)

def hdr_letters(tab):
    return {v: k for k, v in w.rows(tab)[1].items()}

for ws in pk:
    if ws.title in SKIP_TABS:
        continue
    hl = hdr_letters(ws.title)
    heads = [c.value for c in ws[1]]
    rows = [r for r in ws.iter_rows(min_row=2, values_only=True) if r[0] not in (None, "")]
    if not rows:
        continue
    try:
        w.find_row(ws.title, str(rows[0][0]))
        print("skip (already there):", ws.title); continue
    except KeyError:
        pass
    for r in rows:
        vals = {hl[h]: v for h, v in zip(heads, r) if v is not None and h in hl}
        w.append_row(ws.title, vals, style_row=w.last_data_row(ws.title))
    print("added", len(rows), "to", ws.title)

# Affinity: one column per new stage, copied from the room it clones.
arows = w.rows("Affinity")
hdr = arows[1]
col_of = {v: k for k, v in hdr.items()}
last = max((col2n(c) for c in hdr))
for st, src in AFFINITY_FROM.items():
    if st in col_of:
        continue
    last += 1
    letter = n2col(last)
    for rn, cells in arows.items():
        if rn == 1:
            w.set_cell("Affinity", 1, letter, st, style=w.sty("Affinity", f"{col_of[src]}1"))
        else:
            v = w.typed_row("Affinity", rn).get(col_of[src])
            w.set_cell("Affinity", rn, letter, v, style=w.sty("Affinity", f"{col_of[src]}{rn}"))
    col_of[st] = letter
print("affinity columns:", [col_of[s] for s in AFFINITY_FROM])

# Attach List: append a stage id to the Stage cell of existing rows.
al = [r for r in pk["Attach List"].iter_rows(min_row=2, values_only=True) if r[0]]
done = skipped = 0
for tab, key, column, action, append_value, _why in al:
    if tab == "Visitors" and key not in KEEP_VISITORS:
        skipped += 1; continue
    row = w.find_row(tab, key)
    letter = hdr_letters(tab)[column]
    cur = w.typed_row(tab, row).get(letter)
    cur = "" if cur is None else str(cur)
    new_ids = [s.strip() for s in append_value.split(";") if s.strip()]
    have = [s.strip() for s in cur.split(";") if s.strip()]
    add = [s for s in new_ids if s not in have]
    if not add:
        continue
    w.set_cell(tab, row, letter, "; ".join(have + add))
    done += 1
print("attach edits:", done, "visitor rows left out:", skipped)
w.save()
