class_name RunHosted
extends RefCounted
## The walking tour and the dinner on the run (Hosted events, 2026-10-23, Cameron), moved out of GameState.gd on 2026-12-23
## (phase 2 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
##
## The pure rules are HostedEvent (scripts/rules/); this is the glue to the run. Every function takes `gs`, the GameState autoload,
## because the evening in progress (hosted_session) and the helpers it pays through (_apply_booster_delta, _under_cause, spend_hours,
## pay_commitments ...) still live there. GameState keeps one-line forwards with the same names for the functions screens call.


static func get_hosted_event(hosted_id: String) -> Dictionary:
	for row: Dictionary in DataDB.hosted_events:
		if str(row.get("hosted_id", "")) == hosted_id:
			return row
	return {}


## Every character who could be a guest, by organization: opponents by their
## Affiliation, visitors by the organizations their reward pleases. Party
## bodies are left out. { org_id: [{ id, name, title, org }] }.
static func people_by_org() -> Dictionary:
	var party_orgs := {}
	for booster: Dictionary in DataDB.boosters:
		if str(booster.get("tier", "")) == HostedEvent.PARTY_TIER:
			party_orgs[str(booster.get("booster_id", ""))] = true
	var found := {}
	for opponent: Dictionary in DataDB.opponents:
		var org := str(opponent.get("affiliation", "")) if opponent.get("affiliation") != null else ""
		if org.is_empty() or party_orgs.has(org):
			continue
		if not found.has(org):
			found[org] = []
		(found[org] as Array).append({"id": str(opponent.get("opp_id", "")),
			"name": str(opponent.get("name", "")), "title": OpponentDisplay.title_for(opponent), "org": org})
	for visitor: Dictionary in DataDB.visitors:
		var rewards: Variant = visitor.get("reward")
		if not (rewards is Array):
			continue
		var seen := {}
		for entry: Variant in (rewards as Array):
			var target := str((entry as Dictionary).get("target", ""))
			if not RewardTargets.is_booster(target) or party_orgs.has(target) or seen.has(target):
				continue
			seen[target] = true
			if not found.has(target):
				found[target] = []
			(found[target] as Array).append({"id": str(visitor.get("visitor_id", "")),
				"name": str(visitor.get("name_en", "")), "title": str(visitor.get("title", "")), "org": target})
	return found


## Starts the evening: picks the guests. `hours` is spent when it ends.
static func begin(gs: Node, hosted_id: String, org_id: String, hours: int = 0) -> Dictionary:
	var cfg := HostedEvent.settings(DataDB.balance)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var allies := HostedEvent.allies(org_id, DataDB.party_stakeholders, DataDB.boosters)
	var roster := HostedEvent.pick_roster(org_id, people_by_org(), allies, int(cfg["roster"]), rng)
	gs.hosted_session = {"hosted_id": hosted_id, "org": org_id, "roster": roster, "hours": hours,
		"results": {}, "tags": {}, "picked": {}}
	return gs.hosted_session


## The options a screen offers: step 1 to 3, and a slot ("Entree") where the step has them.
static func options(gs: Node, step: int, slot: String = "") -> Array:
	var session: Dictionary = gs.hosted_session
	return HostedEvent.options_for_slot(DataDB.event_options, str(session.get("hosted_id", "")), step, slot)


## The guests' reactions to what was picked on a step (`option_ids`), kept for
## the evening's total. Returns [{ guest, reaction, level, line }].
static func record_step(gs: Node, step: int, option_ids: Array) -> Array:
	var session: Dictionary = gs.hosted_session
	var tag_lists: Array = []
	for row: Dictionary in DataDB.event_options:
		if str(row.get("hosted_id", "")) == str(session.get("hosted_id", "")) \
				and option_ids.has(str(row.get("option_id", ""))):
			tag_lists.append(row.get("tags", []) if row.get("tags") != null else [])
	var scored := HostedEvent.score_step(session.get("roster", []) as Array,
		DataDB.organization_tastes, tag_lists)
	(session["results"] as Dictionary)[step] = scored
	(session["tags"] as Dictionary)[step] = tag_lists
	if not session.has("picked"):
		session["picked"] = {}
	(session["picked"] as Dictionary)[step] = option_ids.duplicate()
	var shown: Array = []
	var pick := 0
	for entry: Dictionary in scored:
		var guest: Dictionary = entry["guest"]
		var level := HostedEvent.level_of(int(entry["reaction"]))
		shown.append({"guest": guest, "reaction": int(entry["reaction"]), "level": level,
			"line": HostedEvent.line_for(DataDB.reaction_lines, level, str(guest.get("name", "")), step + pick)})
		pick += 1
	return shown


## The evening ends: standing moves with the guests, awareness and Reputation
## with the total, the hours pass, and a hidden bill may come up (the patron's
## Host Org). Returns { net, deltas, awareness, meter, reputation, revealed, hours, lines }.
static func finish(gs: Node) -> Dictionary:
	if (gs.hosted_session as Dictionary).is_empty():
		return {}
	var session: Dictionary = gs.hosted_session
	gs.hosted_session = {}
	var cfg := HostedEvent.settings(DataDB.balance)
	var results: Array = []
	for step: Variant in (session["results"] as Dictionary).keys():
		results.append((session["results"] as Dictionary)[step])
	var org := str(session["org"])
	var total := HostedEvent.totals(results, org, cfg)
	var cause := Text.say("record.cause_hosted")
	for guest_org: String in (total["org_deltas"] as Dictionary).keys():
		var change := int((total["org_deltas"] as Dictionary)[guest_org])
		if change != 0:
			gs._under_cause(cause, func() -> void: gs._apply_booster_delta(guest_org, change))
	var meter := str(get_hosted_event(str(session["hosted_id"])).get("meter", "District")).to_lower()
	RunAwareness.apply_delta(gs, meter, int(total["awareness"]))
	if int(total["reputation"]) != 0:
		gs._under_cause(cause, func() -> void: gs._apply_meta_reward("Reputation", int(total["reputation"])))
	var hours := int(session.get("hours", 0))
	gs.spend_hours(hours)
	# What the picks cost or owe (Event Options' Commitment, 2026-10-31): step
	# 3's promise is owed to the guest organization the evening pleased most.
	var lines: Array = RunInventory.pay_commitments(gs, commitments(session),
		str(get_hosted_event(str(session["hosted_id"])).get("title", "")),
		HostedEvent.most_pleased(total["org_deltas"], org), promise_terms(session))
	var revealed: Variant = RunInventory.reveal_by_hosting(gs, org)
	return {"net": int(total["net"]), "deltas": total["org_deltas"], "awareness": int(total["awareness"]),
		"meter": meter, "reputation": int(total["reputation"]), "revealed": revealed, "hours": hours,
		"lines": lines}


## The kept line of whichever picked option makes the evening's promise.
static func promise_terms(session: Dictionary) -> Dictionary:
	var picked: Dictionary = session.get("picked", {})
	for step: Variant in picked.keys():
		for row: Dictionary in DataDB.event_options:
			if str(row.get("hosted_id", "")) == str(session.get("hosted_id", "")) \
					and (picked[step] as Array).has(str(row.get("option_id", ""))):
				var terms := Promises.terms_of(row)
				if terms.has("kept_text"):
					return terms
	return {}


## Every commitment the picked options of a hosted evening carry, in step order.
static func commitments(session: Dictionary) -> Array:
	var picked: Dictionary = session.get("picked", {})
	var found: Array = []
	var steps := picked.keys()
	steps.sort()
	for step: Variant in steps:
		for row: Dictionary in DataDB.event_options:
			if str(row.get("hosted_id", "")) == str(session.get("hosted_id", "")) \
					and (picked[step] as Array).has(str(row.get("option_id", ""))):
				found.append_array(Commitments.of(row))
	return found
