class_name RunLevelPay
extends RefCounted
## What finishing a whole gauntlet pays: the backings that pay for a won level, and the level's own bonus columns (LevelBonus).
##
## The bonus is a roll, and it lands after the last result card is closed. So it is rolled once, before that card is drawn, and kept
## on the run (`level_pay_plan`): the card says the numbers, and closing it pays exactly those (2026-12-30). A gauntlet that ends
## without a card is rolled as it is paid.
##
## A pay is { "meta": { Sanban name: amount }, "xp": points, "orgs": { organization id: points } }.


static func empty() -> Dictionary:
	return {"meta": {}, "xp": 0, "orgs": {}}


## True when ending the stage in play with `outcome` finishes its level as a win: the last stop, won, or lost in a room that does
## not end a level (a press conference).
static func is_won_by(gs: Node, outcome: String) -> bool:
	if gs.level_runner == null or gs.level_runner.is_finished():
		return false
	if gs.level_runner.index + 1 < gs.level_runner.stage_count():
		return false
	return outcome == LevelRunner.WON or (outcome == LevelRunner.LOST and not gs.level_runner.abandoned
		and not LevelRunner.loss_ends_level(gs.level_runner.current_stage()))


## The pay of the level in play, rolled the first time it is asked for.
static func planned(gs: Node) -> Dictionary:
	if gs.level_runner == null:
		return empty()
	var level: Dictionary = gs.level_runner.level
	if (gs.level_pay_plan as Dictionary).is_empty():
		gs.level_pay_plan = _sum(backing_pay(gs), roll_bonus(gs, level))
	return gs.level_pay_plan


## What the organizations backing the player pay for winning a level.
static func backing_pay(gs: Node) -> Dictionary:
	var pay := empty()
	# An organisation-triggered backing only pays while that organisation's standing is at or above its number (Cameron, 2026-10-12).
	var owned: Array = RunPurchases._effectively_owned_modifiers(gs).filter(func(m: Dictionary) -> bool:
		return m.get("trigger_booster_ids", []).is_empty() or MetaRules.booster_trigger_met(m, gs.booster_standing))
	if owned.is_empty():
		return pay
	pay["xp"] = ModifierEffects.level_win_resource_bonus(owned, "XP")
	for name: String in ["Funds", "Constituency support", "Party support"]:
		_add(pay["meta"], name, RunMeta._unless_frozen(gs, name, ModifierEffects.level_win_resource_bonus(owned, name)))
	return pay


## The level's own bonus columns, rolled. Which columns those are is LevelBonus's to say, so the briefing's preview reads the same.
## Every range is rolled on every win of the level that carries it [DEFAULT].
static func roll_bonus(gs: Node, level: Dictionary) -> Dictionary:
	var pay := empty()
	for key: String in LevelBonus.META_COLUMNS.keys():
		var name: String = LevelBonus.META_COLUMNS[key]
		var rolled: int = RunMeta._roll_range(gs, level.get(key))
		if name == "Funds":
			rolled = Difficulty.payout(rolled, DataDB.balance_base, gs.difficulty)
		_add(pay["meta"], name, RunMeta._unless_frozen(gs, name, rolled))
	pay["xp"] = Difficulty.payout(RunMeta._roll_range(gs, level.get(LevelBonus.XP_COLUMN)), DataDB.balance_base, gs.difficulty)
	for org: Dictionary in DataDB.boosters:
		var id := str(org.get("booster_id", ""))
		_add(pay["orgs"], id, RunMeta._roll_range(gs, level.get(LevelBonus.column_for(id))))
	return pay


## Hands a pay to the player.
static func pay_out(gs: Node, pay: Dictionary) -> void:
	for name: String in pay["meta"]:
		RunMeta._apply_meta_reward(gs, name, int(pay["meta"][name]))
	if int(pay["xp"]) != 0:
		RunMeta._move_xp(gs, int(pay["xp"]))
		gs.last_xp_gained += int(pay["xp"])
	var ids: Array = (pay["orgs"] as Dictionary).keys()
	ids.sort()
	for id: String in ids:
		RunMeta._under_cause(gs, Text.say("record.cause_level_win"),
			func() -> void: RunMeta._apply_booster_delta(gs, id, int(pay["orgs"][id])))


## The Funds that laws the player passed pay at the end of this level. They land before the bonus, so they use up the room under the
## Funds limit first.
static func law_funds(gs: Node) -> int:
	var total := 0
	var id := str(gs.level_runner.level.get("level_id", "")) if gs.level_runner != null else ""
	var done: int = gs.levels_completed_count + (0 if id.is_empty() or DataDB.is_runtime_level(id) else 1)
	for row: Dictionary in StatuteBook.ongoing_effects(StatuteBook.standing(gs.statute_book), DataDB.law_effects, done, RunAmendment.law_size(true)):
		total += int(StatuteBook.meta_deltas(row).get("Funds", 0))
	return total


static func _sum(first: Dictionary, second: Dictionary) -> Dictionary:
	var out := first.duplicate(true)
	out["xp"] = int(first["xp"]) + int(second["xp"])
	for part: String in ["meta", "orgs"]:
		for key: String in second[part]:
			_add(out[part], key, int(second[part][key]))
	return out


static func _add(into: Dictionary, key: String, amount: int) -> void:
	if amount != 0:
		into[key] = int(into.get(key, 0)) + amount
