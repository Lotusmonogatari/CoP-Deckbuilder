class_name RunRivals
extends RefCounted
## The rivals on the run (2026-12-26, Cameron): the five people who contest the player's seat, how strong each stands today, and their weekly move.
## `gs.rivals` keeps {strength: {id: value}, last: {id: this week's move}, laws_seen: how many laws have already pushed them}. The rules are
## RivalStrength; the names and usual strengths are the Rivals tab.


## The rows of the player's five rivals.
static func rows(gs: Node) -> Array:
	return DataDB.rivals.filter(func(r: Dictionary) -> bool: return str(r.get("protagonist", "")) == str(gs.protagonist_id))


static func row(rival_id: String) -> Dictionary:
	for rival: Dictionary in DataDB.rivals:
		if str(rival.get("rival_id", "")) == rival_id:
			return rival
	return {}


static func _week(gs: Node) -> int:
	return floori(float(RunCampaign.campaign_today(gs)) / 7.0)


## Fills in a rival with no strength yet (a new run, or a save from before the rivals): where their tide stands this week.
static func ensure(gs: Node) -> void:
	if not gs.rivals.has("strength"):
		gs.rivals = {"strength": {}, "last": {}, "laws_seen": gs.statute_book.size()}
	for rival: Dictionary in rows(gs):
		var id := str(rival["rival_id"])
		if not (gs.rivals["strength"] as Dictionary).has(id):
			gs.rivals["strength"][id] = RivalStrength.tide(rival, _week(gs), gs.run_seed)
			gs.rivals["last"][id] = 0.0


## [{id, strength, last}] for the five.
static func standing(gs: Node) -> Array:
	ensure(gs)
	return rows(gs).map(func(r: Dictionary) -> Dictionary: return {"id": str(r["rival_id"]),
		"strength": float(gs.rivals["strength"][str(r["rival_id"])]), "last": float((gs.rivals["last"] as Dictionary).get(str(r["rival_id"]), 0.0))})


## The week's end: every rival moves once, pushed by the laws decided since the last time.
static func step_week(gs: Node) -> void:
	ensure(gs)
	var late := str(gs.election_phase()["phase"]) != ElectionCycle.BUILDING
	var decided: Array = gs.statute_book.slice(int(gs.rivals["laws_seen"]))
	gs.rivals["laws_seen"] = gs.statute_book.size()
	for rival: Dictionary in rows(gs):
		var id := str(rival["rival_id"])
		var push := 0.0
		for law: Dictionary in decided:
			if rival.get("party_id") != null:
				var bill: Dictionary = DataDB.floor_votes.get(str(law.get("bill_id", "")), {})
				push += RivalStrength.law_push(str(PartyAlignment._position_of(bill, str(rival["party_id"])).get("disposition", "")), bool(law.get("passed", false)))
		var before := float(gs.rivals["strength"][id])
		var after := RivalStrength.step(rival, before, _week(gs), gs.run_seed, push, late)
		gs.rivals["strength"][id] = after
		gs.rivals["last"][id] = after - before


## Moves one rival outside the weekly step (the debate).
static func shift(gs: Node, rival_id: String, delta: float) -> void:
	ensure(gs)
	var rival := row(rival_id)
	if rival.is_empty() or not (gs.rivals["strength"] as Dictionary).has(rival_id):
		return
	gs.rivals["strength"][rival_id] = clampf(float(gs.rivals["strength"][rival_id]) + delta, float(rival["lowest"]), float(rival["highest"]))
