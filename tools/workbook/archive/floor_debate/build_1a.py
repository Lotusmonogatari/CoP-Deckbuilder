"""Slice 1a of the vote-reading work (2026-12-07, Cameron): a Stage Type column, a Floor Debate for every Act.

Run from the repo root:  python3 tools/workbook/archive/floor_debate/build_1a.py
Safe to run twice (it skips what already exists), and it says what it did. Then run tools/export_data.py.

1. Stages tab: a new "Stage Type" column (Committee, Caucus, Floor Debate or blank), filled from the room's name.
2. Stages tab: ST291 (a generic 2-hour Floor Debate for patron and drafted bills) and one "Floor Debate on {Topic}"
   per Act (ST292 on), each a copy of ST02 with 2 hours, a loss that lets the level go on, and half the pay.
3. Affinity tab: a column for each new stage (the same suit multipliers as ST02).
4. Every cell that lists ST02 among a room family (Opponents, Opponent Cues, Player Cues, Stage Questions, Modifiers)
   also lists the new stages.
5. Levels tab: each Act gets its Floor Debate just before the vote.
6. Bill Level Templates tab: a FLOOR_DEBATE step just before VOTE.
"""
import json, re, sys
sys.path.insert(0, "tools/workbook")
from wbx import WB, n2col, col2n

PATH = "design/Game_Workbook.xlsx"
w = WB(PATH)
log = []

# ---- 1. Stage Type column -------------------------------------------------
stages = w.rows("Stages")
header = stages[1]
type_col = next((c for c, v in header.items() if v == "Stage Type"), None)
if type_col is None:
    type_col = n2col(max(col2n(c) for c in header) + 1)
    w.set_cell("Stages", 1, type_col, "Stage Type", style=w.sty("Stages", "BA1"))
    log.append(f"Stages: header 'Stage Type' at {type_col}")
name_col = next(c for c, v in header.items() if v == "Stage (EN)")
STYLE_BODY = w.sty("Stages", "BA2")
counts = {}
for r, row in stages.items():
    if r == 1:
        continue
    name = str(row.get(name_col, ""))
    kind = ""
    if name.startswith(("Committee on", "Special Committee", "Hearing")):
        kind = "Committee"
    elif name.startswith("Party Caucus"):
        kind = "Caucus"
    elif name == "Floor Debate" or name.startswith("Floor Debate on"):
        kind = "Floor Debate"
    if kind and row.get(type_col) != kind:
        w.set_cell("Stages", r, type_col, kind, style=STYLE_BODY)
        counts[kind] = counts.get(kind, 0) + 1
log.append(f"Stages: Stage Type filled {counts}")

# ---- 2. The new stages ----------------------------------------------------
stages = w.rows("Stages")
existing_ids = {row.get("A"): r for r, row in stages.items() if r != 1}
next_num = max(int(i[2:]) for i in existing_ids if re.fullmatch(r"ST\d+", str(i))) + 1

levels = w.rows("Levels")
lh = levels[1]
part_cols = [c for c, v in lh.items() if str(v).startswith("Stage ID for Part")]
part_cols.sort(key=col2n)
cool_col = next(c for c, v in lh.items() if str(v).startswith("Cooldown"))
acts = []  # (level row, level id, vote slot index, topic)
for r, row in levels.items():
    if r == 1 or str(row.get(cool_col, "")).split(".")[0] not in ("1248", "7488"):
        continue
    parts = [row.get(c, "") for c in part_cols]
    vote_at = next(i for i, p in enumerate(parts) if str(p).startswith("BI"))
    caucus_id = parts[vote_at - 1]
    caucus_name = str(stages[existing_ids[caucus_id]].get(name_col, ""))
    assert caucus_name.startswith("Party Caucus on "), (row.get("A"), caucus_name)
    acts.append((r, row.get("A"), vote_at, caucus_name[len("Party Caucus on "):]))
log.append(f"Levels: {len(acts)} Acts found")

known_names = {str(row.get(name_col, "")): row.get("A") for r, row in stages.items() if r != 1 and row.get("A") != "ST02"}
OVERRIDES = {"Time Units": 2, "Loss Ends Level": "No", "Win ΔYen": 16000, "Win ΔXP": 40, "Background ID": "ST02",
             "Stage Type": "Floor Debate"}
new_ids = {}  # key -> stage id; "generic" or the level id
def add_stage(key, title):
    global next_num
    found = known_names.get(title)
    if found:
        new_ids[key] = found
        return
    sid = f"ST{next_num}"
    next_num += 1
    w.copy_row("Stages", "ST02", dict(OVERRIDES, **{"A": sid, "Stage (EN)": title}))
    new_ids[key] = sid
    known_names[title] = sid

add_stage("generic", "Floor Debate")
for _r, level_id, _v, topic in acts:
    add_stage(level_id, f"Floor Debate on {topic}")
w.save()
w = WB(PATH)  # reload so the rows below see the new ones
log.append(f"Stages: {len(set(new_ids.values()))} Floor Debate rows ({new_ids['generic']} generic, {min(v for k, v in new_ids.items() if k != 'generic')} to {max(v for k, v in new_ids.items() if k != 'generic')})")
all_new = sorted(set(new_ids.values()), key=lambda s: int(s[2:]))

# ---- 3. Affinity columns --------------------------------------------------
aff = w.rows("Affinity")
aff_head = aff[1]
have = set(aff_head.values())
last = max(col2n(c) for c in aff_head)
template_col = next(c for c, v in aff_head.items() if v == "ST02")
titles = {}
stg = w.rows("Stages")
for r, row in stg.items():
    if row.get("A") in all_new:
        titles[row["A"]] = row.get(name_col, "")
for sid in all_new:
    if sid in have:
        continue
    last += 1
    col = n2col(last)
    w.set_cell("Affinity", 1, col, sid, style=w.sty("Affinity", "V1"))
    for j in range(2, 8):
        w.set_cell("Affinity", j, col, float(aff[j][template_col]), style=w.sty("Affinity", f"V{j}"))
    w.set_cell("Affinity", 9, col, titles[sid], style=w.sty("Affinity", "V9"))
    w.set_cell("Affinity", 10, col, 1, formula=f"AVERAGE({col}2:{col}7)", style=w.sty("Affinity", "V10"))
log.append(f"Affinity: columns added up to {n2col(last)}")

# ---- 4. Memberships -------------------------------------------------------
def extend(sheet, header_name):
    rows = w.rows(sheet)
    col = next(c for c, v in rows[1].items() if v == header_name)
    touched = 0
    for r, row in rows.items():
        if r == 1:
            continue
        cell = str(row.get(col, ""))
        items = [p.strip() for p in cell.split(";") if p.strip()]
        if "ST02" not in items:
            continue
        add = [s for s in all_new if s not in items]
        if not add:
            continue
        w.set_cell(sheet, r, col, "; ".join(items + add), style=w.sty(sheet, f"{col}{r}"))
        touched += 1
    log.append(f"{sheet}.{header_name}: {touched} cells now also list the new Floor Debates")

extend("Opponents", "Stage")
extend("Opponent Cues", "Stage ID")
extend("Player Cues", "Stage ID")
extend("Stage Questions", "Stage ID")
extend("Modifiers", "Effect Target")

# ---- 5. Levels ------------------------------------------------------------
levels = w.rows("Levels")
for r, level_id, vote_at, _topic in acts:
    parts = [levels[r].get(c, "") for c in part_cols]
    fd = new_ids[level_id]
    if fd in parts:
        continue
    assert vote_at + 1 < len(part_cols), f"{level_id} has no free slot"
    assert str(parts[vote_at + 1]) in ("", "None", "N/A"), f"{level_id} slot after the vote is used"
    vote_id = parts[vote_at]
    w.set_cell("Levels", r, part_cols[vote_at], fd, style=w.sty("Levels", f"{part_cols[vote_at]}{r}"))
    w.set_cell("Levels", r, part_cols[vote_at + 1], vote_id, style=w.sty("Levels", f"{part_cols[vote_at]}{r}"))
log.append("Levels: Floor Debate placed before the vote in every Act")

# ---- 6. Templates ---------------------------------------------------------
tpl = w.rows("Bill Level Templates")
th = tpl[1]
slot_cols = sorted([c for c, v in th.items() if re.fullmatch(r"Stage\s*\d+|Stage \d+.*", str(v))], key=col2n)
for r, row in tpl.items():
    if r == 1:
        continue
    toks = [row.get(c, "") for c in slot_cols]
    if "VOTE" not in toks or "FLOOR_DEBATE" in toks:
        continue
    i = toks.index("VOTE")
    assert i + 1 < len(slot_cols) and not toks[i + 1], f"{row.get('A')} has no free slot"
    w.set_cell("Bill Level Templates", r, slot_cols[i], "FLOOR_DEBATE", style=w.sty("Bill Level Templates", f"{slot_cols[i]}{r}"))
    w.set_cell("Bill Level Templates", r, slot_cols[i + 1], "VOTE", style=w.sty("Bill Level Templates", f"{slot_cols[i]}{r}"))
log.append("Bill Level Templates: FLOOR_DEBATE step added before VOTE")

w.save()
json.dump(new_ids, open("/tmp/claude-0/floor_debate_ids.json", "w"), ensure_ascii=False, indent=1)
print("\n".join(log))
