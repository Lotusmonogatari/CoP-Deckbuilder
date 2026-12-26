class_name ElectionOutcome
extends RefCounted
## What an Election Day does for a player the Candidate Selection Committee selected (The Count, 2026-12-26, Cameron; the stub of 2026-11-26 seated
## everybody). The player's total is campaign strength plus Momentum, measured against the five rivals:
##   - standing for the district: seated when the total is at least the strongest rival's;
##   - with the safety net, a lost district falls back to the list;
##   - on the list: seated when the player finishes in the top places (Balance count_list_places) of the six;
##   - a seat lost without the net ends the run.
## Pure and UI-free (CLAUDE.md section 12).

const DISTRICT := "district"
const LIST := "list"


## The Election Day record: {cycle_id, outcome (the selection outcome), strength, momentum, total, order, place, seated, seat ("district", "list" or
## "" for none), fell_back (the district was lost and the net was needed)}. `rivals`: [{id, strength, last}].
static func resolve(cycle_id: String, selection: Dictionary, strength: float, momentum: int, rivals: Array) -> Dictionary:
	var outcome := str(selection.get("outcome", ""))
	var total := strength + float(momentum)
	var ordered := RivalStrength.order(rivals, total)
	var place := RivalStrength.place(ordered)
	var seat := ""
	var fell_back := false
	if outcome == Selection.SMD or outcome == Selection.SMD_SAFETY_NET:
		if place == 1:
			seat = DISTRICT
		elif outcome == Selection.SMD_SAFETY_NET:
			fell_back = true
	if (outcome == Selection.LIST or fell_back) and place <= Levers.whole("count_list_places"):
		seat = LIST
	return {"cycle_id": cycle_id, "outcome": outcome, "strength": strength, "momentum": momentum, "total": total, "order": ordered,
		"place": place, "seated": not seat.is_empty(), "seat": seat, "fell_back": fell_back}
