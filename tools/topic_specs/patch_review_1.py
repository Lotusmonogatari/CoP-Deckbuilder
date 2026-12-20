"""Cameron's review of the first two series (2026-12-20): line changes, bear committees, and affiliated guests. Run once."""
import os, sys, json
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "workbook"))
import topic_series as T
import wbx

w = wbx.WB(T.WB_PATH)
# ---- questions
def swap(sheet, col, old, new):
    n = 0
    for k, v in w.rows(sheet).items():
        if k > 1 and v.get(col) == old:
            w.set_cell(sheet, k, col, new); n += 1
    print(n, "x", old[:40])
swap("Stage Questions", "C", "How many bears live in the district, and who counted them?", "How many bears roam the area, and who counted them?")
swap("Stage Questions", "C", "Is the prefecture ready to fund patrols in every town?", "Will the national government fund patrols in every town?")
swap("Stage Questions", "C", "Is a permit that can be paid for still a permit?", "Who is the authority doing the permitting? The civil service or the private company paying for special treatment?")
# ---- cues
T._override_cue(w, "TP01", "player", "Divisive", "block", ["These replies are not answers, you deny and delay answers and action!"])
T._override_cue(w, "TP06", "player", "Divisive", "block", ["That is the kind of answer that pushes out planning beyond the next building season."])
T._override_cue(w, "TP06", "player", "Earnest", "attack", ["Applicants deserve transparency about the fast-track permit idea."])
T._override_cue(w, "TP06", "opp", "Emotional", "gain", ["I have heard from applicants, and they are angry about a two-tier scheme."])
# ---- bear committees: Environment and Agriculture members only for the study session and the hearing
opps = json.load(open(os.path.join(T.ROOT, "data", "opponents.json")))
prot = T._protagonist_names()
committee = {o["opp_id"] for o in opps if o["name"] not in prot and any(c in (o.get("role") or "") for c in ("Committee on the Environment", "Committee on Agriculture"))}
for k, v in w.rows("Opponents").items():
    if k <= 1: continue
    cells = [c for c in (v.get("I") or "").split("; ") if c]
    new = [c for c in cells if c not in ("ST444", "ST445")]
    if v.get("A") in committee:
        new += ["ST444", "ST445"]
    if new != cells:
        w.set_cell("Opponents", k, "I", "; ".join(new))
# the study session's cast must be people who now sit there
elig = sorted(committee)
cands = [c for c in T._cast_candidates(elig)]
cast_rows = [k for k, v in w.rows("Transition Cast").items() if k > 1 and v.get("B") == "ST444"]
for k, who in zip(cast_rows, cands):
    w.set_cell("Transition Cast", k, "C", who)
w.save()
# ---- guests for both series
w = wbx.WB(T.WB_PATH)
print("bear guests", T.add_guests(w, {"sides": "BO30+; BO10+; BO04+; BO06+; BO12+; BO11-; BO27-; BO26-"}, ["ST443", "ST444", "ST445", "ST446"], "A"))
print("minister guests", T.add_guests(w, {"sides": "BO04+; BO05+; BO16+; BO17+; BO08-; BO26-; BO27-; BO06-"}, ["ST447", "ST448", "ST449", "ST450"], "B"))
w.save()
