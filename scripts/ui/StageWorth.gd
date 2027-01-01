class_name StageWorth
extends RefCounted
## What a stage that just ended is worth, in words, before GameState applies it: its own rewards, the bonus for finishing the
## gauntlet when this was its last stop, and what the Funds limit turned away.
##
## Every result card asks here (the arena's, Office Hours', the floor vote's), so a reward cannot be told on one and be silent on
## another (2026-12-30). GameState applies the same numbers when the card is closed (RunLevel.finish_stage).


## { "lines": the sentences, in order; "over": the Funds the limit turned away; "orgs": { organization: points } of the gauntlet's bonus }
static func of(stage: Dictionary, score: int, outcome: String) -> Dictionary:
	var side := "loss" if outcome == LevelRunner.LOST else "win"
	# The rows as the run stands now, a raised Funds limit included, and the stage as this run pays it.
	var rows := RunMeta.sanban_rows_with_bonuses(GameState)
	var paid := RunLevel.paid_stage_of(GameState, stage, side)
	var flat := (MetaRules.apply_win_deltas(GameState.meta, paid, rows) if side == "win"
		else MetaRules.apply_loss_deltas(GameState.meta, paid, rows))
	var scored := MetaRules.apply_score_effects(flat["meta"], stage, score, rows)
	var purse := {"meta": scored["meta"], "over": 0}
	for half: Dictionary in [flat, scored]:
		var asked := int((half["requested"] as Dictionary).get("Funds", 0))
		if asked > 0:
			purse["over"] += asked - int((half["applied"] as Dictionary).get("Funds", 0))

	var lines: Array[String] = []
	var parts := _parts(_added(flat["applied"], scored["applied"]), MetaRules.stage_delta(paid, side + "_delta_xp"))
	if not parts.is_empty():
		lines.append(CauseLines.join(parts) + ".")
	var orgs := {}
	if RunLevelPay.is_won_by(GameState, outcome):
		var bonus := RunLevelPay.planned(GameState)
		_put(purse, "Funds", RunLevelPay.law_funds(GameState), rows)
		var landed := {}
		for name: String in bonus["meta"]:
			landed[name] = _put(purse, name, int(bonus["meta"][name]), rows)
		var more := _parts(landed, int(bonus["xp"]))
		if not more.is_empty():
			lines.append(Text.say("outcome.gauntlet_bonus", {"rewards": CauseLines.join(more)}))
		orgs = bonus["orgs"]
	return {"lines": lines, "over": int(purse["over"]), "orgs": orgs}


## Adds it to a meeting's or a vote's result card, under `body`: the sentences, then the organizations the gauntlet's bonus moves.
## These cannot be lost, so they are always worth their win.
static func add_to(body: Label, stage: Dictionary) -> void:
	if not RunLevel.is_in_level(GameState):
		return
	var worth := of(stage, 0, LevelRunner.WON)
	var lines: Array = (worth["lines"] as Array).duplicate()
	if int(worth["over"]) > 0:
		lines.append(RunMeta.funds_over_line(GameState, int(worth["over"])))
	for line: String in lines:
		body.text += "\n\n" + line
	var column := body.get_parent()
	var old := column.get_node_or_null("BonusChips")
	if old != null:
		column.remove_child(old)
		old.queue_free()
	var chips: Array = StanceLines.chip_entries(worth["orgs"])
	if not chips.is_empty():
		# Under a heading of its own: without one it read as part of the list above it, one organization up and down at once (2027-01-01).
		var box := VBoxContainer.new()
		box.name = "BonusChips"
		box.add_child(UiKit.heading(Text.say("outcome.gauntlet_orgs")))
		box.add_child(OrgChip.row(OrgChip.merged(chips)))
		column.add_child(box)
		column.move_child(box, body.get_index() + 1)


## Puts `amount` into the purse as the run would, and returns what landed.
static func _put(purse: Dictionary, name: String, amount: int, rows: Array) -> int:
	var row := {}
	for candidate: Dictionary in rows:
		if str(candidate.get("name_en", "")) == name:
			row = candidate
	var before := int((purse["meta"] as Dictionary).get(name, 0))
	var after := before if amount == 0 or row.is_empty() else MetaRules.clamp_meta(before, amount, row)
	purse["meta"][name] = after
	if name == "Funds" and amount > 0:
		purse["over"] += amount - (after - before)
	return after - before


static func _added(first: Dictionary, second: Dictionary) -> Dictionary:
	var out := first.duplicate()
	for name: String in second:
		out[name] = int(out.get(name, 0)) + int(second[name])
	return out


## "Funds +30,000円", "Reputation +2", "10 PC".
static func _parts(moved: Dictionary, xp: int) -> Array[String]:
	var parts: Array[String] = []
	for name: String in moved:
		if int(moved[name]) != 0:
			parts.append(Text.say("reward.delta", {"name": name, "amount": Phrase.meta_amount(name, int(moved[name]), true)}))
	if xp > 0:
		parts.append(Text.say("outcome.xp", {"count": xp}))
	return parts
