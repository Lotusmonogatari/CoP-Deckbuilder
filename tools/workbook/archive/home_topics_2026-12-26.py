"""Two home topics that move a country's bar, drafted by Claude for Cameron to edit (2026-12-26). Run once.
The words are in tools/topic_specs/home_patrols.py and home_reserves.py; the level and its stages are built by tools/topic_series.py."""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
for part in ("tools", "tools/topic_specs", "tools/workbook"):
    sys.path.insert(0, os.path.join(ROOT, part))
import home_patrols  # noqa: E402
import home_reserves  # noqa: E402
import topic_series as ts  # noqa: E402

ts.PLAYER, ts.OPPONENT = {}, {}          # these two topics bring their own lines, one set for each side
ts.LEVEL_TEMPLATE = {1: "LV191"}
NOTE = "Claude draft 2026-12-26"
BONUS = {"TP113": ("BO07", "2-3"), "TP114": ("BO24", "1-2")}

for spec in (home_patrols.SPEC, home_reserves.SPEC):
    topic = spec["topic"]
    if not ts.build(spec):
        continue
    w = ts.wbx.WB(ts.WB_PATH)
    row = w.find_row("Topics", topic)
    w.set_cells("Topics", [(row, c, v) for c, v in zip("JKLMNO", spec["positions"])] + [(row, "P", "New draft: every party's position is a guess")])
    # the level's bonus goes to an organization with a stake, not to the template's
    header = {v: c for c, v in w.rows("Levels")[1].items()}
    lv = w.find_row("Levels", spec["level"])
    w.set_cell("Levels", lv, header["Win ΔBO06"], None)
    w.set_cell("Levels", lv, header["Win Δ" + BONUS[topic][0]], BONUS[topic][1])
    last = [v for v in (w.rows("Levels")[lv].get(c) for c in "IJKLMNOPQR") if v and v.startswith("ST")][-1]
    st = w.find_row("Stages", last)
    w.set_cells("Stages", [(st, "BF", spec["effects"][0]), (st, "BG", spec["effects"][1])])

    pn, on = ts._next_num(w, "Player Cues", "A", "PL"), ts._next_num(w, "Opponent Cues", "A", "OC")
    rows = []
    for stance, side in (("Support", 0), ("Oppose", 1)):
        for suit, verbs in spec["player"].items():
            for verb, both in verbs.items():
                pn += 1
                rows.append({"A": f"PL{pn}", "B": suit, "C": verb, "J": topic, "K": stance, **dict(zip("EFG", both[side]))})
    w.append_rows("Player Cues", rows)
    rows, extra = [], []
    for suit, verbs in spec["opponent"].items():
        for verb, lines in verbs.items():
            on += 1
            rows.append({"A": f"OC{on}", "B": suit, "C": verb, "K": topic, **dict(zip("EFGHI", lines[:5])),
                         "M": "For", "N": "For", "O": "Against", "P": "Against", "Q": "Ally For"})
            extra.append({"B": suit, "C": verb, "K": topic, "E": lines[5], "M": "Ally Against"})
    for party, (side, *lines) in spec["party"].items():
        extra += [{"D": party, "C": verb, "K": topic, "E": line, "M": side} for verb, line in zip(("attack", "gain", "block"), lines)]
    for r in extra:
        on += 1
        rows.append({"A": f"OC{on}", **r})
    w.append_rows("Opponent Cues", rows)

    tk, vl = ts._next_num(w, "Office Ticker", "A", "TK"), ts._next_num(w, "Venue Lines", "A", "VL")
    tc = max(int(v["D"][2:]) for k, v in w.rows("Event Options").items() if k > 1 and str(v.get("D", "")).startswith("TC"))
    w.append_rows("Office Ticker", [{"A": f"TK{tk + i}", "B": "topic", "C": topic, "F": t} for i, t in enumerate(spec["ticker"], 1)])
    w.append_rows("Venue Lines", [{"A": f"VL{vl + i}", "B": "overheard", "C": "topic", "D": who, "E": t, "F": "topic", "G": topic, "O": 1, "P": "N",
                                   "U": f"On {topic}. {NOTE}", "V": where} for i, (who, where, t) in enumerate(spec["overheard"], 1)])
    w.append_rows("Event Options", [{"A": "HE01", "B": 3, "D": f"TC{tc + i}", "E": e, "F": tags, "G": flavor, "H": "Promise Hours 1 within 48",
                                     "I": kept, "J": topic} for i, (e, tags, flavor, kept) in enumerate(spec["tour"], 1)])
    w.save()
    print(topic, spec["level"], "last room", last)
