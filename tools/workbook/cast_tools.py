"""Room casts: who can be drawn for a stage (the Opponents tab's Stage cell), set from a short list instead of
copied from another bill's room (2026-12-14, Cameron: rooms must be customized to the bill, not duplicated).

`set_room_cast(w, stage_id, opponent_ids)` makes exactly those people list the stage (everyone else drops it).
`pick_members(...)` drafts a cast from the people already in the workbook: members of parliament whose Role is a
committee the bill touches, spread across the parties. Drafts for Cameron to change."""
import json

PROTAGONISTS = {"OP06", "OP22", "OP35", "OP40"}      # never seated (a test enforces it)


def _tokens(cell):
    return [s.strip() for s in str(cell or "").split(";") if s.strip()]


def set_room_cast(w, stage_id, opponent_ids):
    """Exactly `opponent_ids` list `stage_id` afterwards. Returns (added, removed)."""
    head = {v: k for k, v in w.rows("Opponents")[1].items()}["Stage"]
    wanted = set(opponent_ids)
    added = removed = 0
    for row, cells in w.rows("Opponents").items():
        if row == 1:
            continue
        oid = cells.get("A")
        tokens = _tokens(w.typed_row("Opponents", row).get(head))
        has = stage_id in tokens
        if oid in wanted and not has:
            w.set_cell("Opponents", row, head, "; ".join(tokens + [stage_id])); added += 1
        elif oid not in wanted and has:
            w.set_cell("Opponents", row, head, "; ".join(t for t in tokens if t != stage_id)); removed += 1
    return added, removed


def pick_members(committees, per_party=2, leaders=False, data_path="data/opponents.json"):
    """Members of parliament (Role is a committee) whose Role is in `committees`, at most `per_party` from each
    party, lowest ID first; with `leaders` every party leader and the Prime Minister is added too."""
    people = json.load(open(data_path, encoding="utf-8"))
    chosen, count = [], {}
    for o in sorted(people, key=lambda o: o["opp_id"]):
        if o["opp_id"] in PROTAGONISTS or not str(o.get("role") or "").startswith("Committee"):
            continue
        party = o.get("party")
        is_leader = leaders and ("Leader of" in str(o.get("title") or "") or "Prime Minister" in str(o.get("title") or ""))
        if is_leader or (o.get("role") in committees and count.get(party, 0) < per_party):
            if o["opp_id"] not in chosen:
                chosen.append(o["opp_id"])
                count[party] = count.get(party, 0) + 1
    return chosen
