class_name RunAwareness
extends RefCounted
## Name awareness on the run (2026-10-23, Cameron): the two meters, district and national, and what gaffes and Blunder! cards do to them.
## Moved out of GameState.gd on 2026-12-23 (phase 2 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game
## plays changed. The pure rules are Blunders and Accusations (scripts/rules/); every function here takes `gs`, the GameState autoload,
## because the meters and counters (awareness, gaffe_total, blunder_cards ...) and helpers like _move_xp and staff_blocks_left still live there.
## GameState keeps one-line forwards with the same names.


## Both meters back to their starting values (Balance), for a fresh run.
static func reset(gs: Node) -> void:
	gs.gaffe_total = 0
	gs.blunder_count = 0
	gs.blunder_cards = []
	gs.accusations_pending = []
	gs.blunder_rolls = 0
	gs.accusation_card = {}
	gs.accusations_open = []
	gs.claim_history = {}
	gs.accusation_counter = 0
	gs.awareness = {
		"district": clampi(Levers.whole("awareness_start_district"), 0, maximum()),
		"national": clampi(Levers.whole("awareness_start_national"), 0, maximum()),
	}
	gs.last_awareness_change = {}
	gs.awareness_streaks = {}


static func maximum() -> int:
	return maxi(1, Levers.whole("awareness_maximum"))


## Moves one meter ("district" or "national"), clamped to 0 to the maximum.
static func apply_delta(gs: Node, meter: String, delta: int) -> void:
	var awareness: Dictionary = gs.awareness
	if delta == 0 or not awareness.has(meter):
		return
	var before := int(awareness[meter])
	var after := clampi(before + delta, 0, maximum())
	awareness[meter] = after
	if after != before:
		var change: Dictionary = gs.last_awareness_change
		change[meter] = int(change.get(meter, 0)) + (after - before)


## Gaffes still on the counter when a stage ends count against BOTH meters, one
## point each. A player who clears them before the end loses nothing; a stage
## lost to gaffes costs the stage's whole gaffe limit.
static func apply_gaffes(gs: Node, gaffes: int, stage_lost: bool = false) -> void:
	gaffes = Difficulty.awareness_gaffes(gaffes, DataDB.balance_base, gs.difficulty)
	if gaffes > 0:
		# Leftover gaffes add up across the whole run (Cameron, 2026-11-02) and, since P21 phase B, every threshold the total passes is a roll (Blunders):
		# an awareness check every 30, a Blunder! check every 25.
		var before: int = gs.gaffe_total
		gs.gaffe_total += gaffes
		for step in Blunders.crossed(before, gs.gaffe_total, Levers.whole("awareness_gaffes_per_roll")):
			if blunder_roll(gs, Levers.num("awareness_gaffe_roll_chance")):
				for meter: String in ["district", "national"]:
					apply_delta(gs, meter, -Levers.whole("awareness_gaffe_roll_delta"))
		for step in Blunders.crossed(before, gs.gaffe_total, Levers.whole("blunder_gaffes_per_roll")):
			if blunder_roll(gs, Levers.num("blunder_chance")):
				queue_blunder(gs)
	# A stage lost to gaffes is a Blunder! check of its own.
	if stage_lost and blunder_roll(gs, Levers.num("blunder_chance")):
		queue_blunder(gs)


## One seeded roll against `chance` (the run's seed and a counter that goes up each time, so a reload gives the same results).
static func blunder_roll(gs: Node, chance: float) -> bool:
	gs.blunder_rolls += 1
	return Blunders.draw(gs.run_seed, gs.blunder_rolls) < chance


static func queue_blunder(gs: Node) -> void:
	gs.blunder_count += 1
	(gs.blunder_cards as Array).append({"id": gs.blunder_count})


## The Media Spokesperson who could cancel a Blunder! now: the highest tier among those hired with time in their day (not away on delegated work), as
## {staff_id, name, tier, price} (the price follows the difficulty); {} when there is none.
static func spokesperson(gs: Node) -> Dictionary:
	RunStaffDay.staff_ensure_day(gs)
	var best := {}
	for member: Dictionary in RunStaffPay.staff_members(gs):
		if str(member["role"]) != DataDB.staff_role_for(DataDB.JOB_BLUNDERS) or gs.staff_blocks_left(str(member["staff_id"])) <= 0:
			continue
		if best.is_empty() or int(member["tier"]) > int(best["tier"]):
			best = member
	if best.is_empty():
		return {}
	return {"staff_id": str(best["staff_id"]), "name": str(DataDB.get_staff(str(best["staff_id"])).get("name", "")), "tier": int(best["tier"]),
		"price": gs.pc_price(Blunders.cancel_price(int(best["tier"])))}


## What the first waiting Blunder! would cost in each meter now, with the floor applied: {district, national}.
static func loss_preview(gs: Node) -> Dictionary:
	var awareness: Dictionary = gs.awareness
	return {"district": Blunders.loss(int(awareness.get("district", 0))), "national": Blunders.loss(int(awareness.get("national", 0)))}


## Why the spokesperson cannot be asked, or "".
static func cancel_refusal(gs: Node) -> String:
	var who := spokesperson(gs)
	if who.is_empty():
		return Text.say("blunder.no_spokesperson")
	if int(gs.xp) < int(who["price"]):
		return Text.say("blunder.refuse_pc")
	return ""


## Settles the first waiting Blunder!: cancelled (the spokesperson's price in Political Capital, no awareness lost) or taken (District and National awareness
## fall, never below the floor). Then the accusation roll: a Scandal! or Rumor! is recorded as pending (phase D shows it). Returns {ok, cancelled, spokesperson,
## lost_district, lost_national, accusation}.
static func resolve_blunder(gs: Node, cancel: bool) -> Dictionary:
	if (gs.blunder_cards as Array).is_empty():
		return {"ok": false}
	var who := spokesperson(gs)
	if cancel and (not cancel_refusal(gs).is_empty()):
		return {"ok": false}
	(gs.blunder_cards as Array).remove_at(0)
	var lost := {"district": 0, "national": 0}
	if cancel:
		gs._move_xp(-int(who["price"]))
	else:
		lost = loss_preview(gs)
		apply_delta(gs, "district", -int(lost["district"]))
		apply_delta(gs, "national", -int(lost["national"]))
	var kind := Blunders.accusation(cancel, Blunders.draw(gs.run_seed, gs.blunder_rolls + 1), Blunders.draw(gs.run_seed, gs.blunder_rolls + 2))
	gs.blunder_rolls += 2
	if not kind.is_empty():
		(gs.accusations_pending as Array).append({"kind": kind, "target": "player", "source": "blunder", "cancelled": cancel, "day": RunCampaign.campaign_today(gs)})
	return {"ok": true, "cancelled": cancel, "spokesperson": str(who.get("name", "")), "lost_district": int(lost["district"]),
		"lost_national": int(lost["national"]), "accusation": kind}


## How far the gaffe total is toward its next awareness check and Blunder! check, for the Office: {total, awareness_at, blunder_at, count}.
static func progress(gs: Node) -> Dictionary:
	var awareness_per := maxi(1, Levers.whole("awareness_gaffes_per_roll"))
	var blunder_per := maxi(1, Levers.whole("blunder_gaffes_per_roll"))
	var total: int = gs.gaffe_total
	return {"total": total, "awareness_at": (total / awareness_per + 1) * awareness_per, "blunder_at": (total / blunder_per + 1) * blunder_per,
		"count": gs.blunder_count}
