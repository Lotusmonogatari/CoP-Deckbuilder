class_name RunMeta
extends RefCounted
## The four meta numbers, Political Capital and organization standing on the run: every reward, penalty, link and cap passes through here.
## Moved out of GameState.gd on 2026-12-23 (core step of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## Every function takes `gs`, the GameState autoload, which still owns the run's fields and the saved-field list.


## A stage or level reward to one meta-variable: clamped, and filed under
## what the last stage was worth.
static func _apply_meta_reward(gs: Node, name: String, amount: int) -> void:
	if amount == 0:
		return
	var before := int(gs.meta.get(name, 0))
	var after := MetaRules.clamp_meta(before, amount, _sanban_row(gs, name))
	gs.meta[name] = after
	_record_meta_change(gs, {name: after - before}, {name: amount})


## Gives Funds and says what became of them: { "landed": what the player has more of, "over": what the Funds limit turned away }.
## A giver tells the player these two, never the amount it asked for (2026-12-30).
static func give_funds(gs: Node, amount: int) -> Dictionary:
	var before := int(gs.meta.get("Funds", 0))
	_apply_meta_reward(gs, "Funds", amount)
	var landed := int(gs.meta.get("Funds", 0)) - before
	return {"landed": landed, "over": maxi(amount - landed, 0) if amount > 0 else 0}


## The sentence for Funds the limit turned away, and where they go.
static func funds_over_line(gs: Node, over: int) -> String:
	return Text.say("outcome.funds_over", {"yen_over": over, "yen_limit": funds_limit(gs)})


## A level's range columns are {"min": x, "max": y} or null ("this level
## carries no such bonus"). Rolled inclusively; null or a malformed value
## rolls nothing, same as an unset flat reward pays nothing.
static func _roll_range(gs: Node, range_value: Variant) -> int:
	if not (range_value is Dictionary) or not (range_value as Dictionary).has("min"):
		return 0
	var low := int((range_value as Dictionary)["min"])
	var high := int((range_value as Dictionary)["max"])
	if high <= low:
		return low
	return randi_range(low, high)


## True while Party support has the Funding Freeze (M32) on.
static func funds_frozen(gs: Node) -> bool:
	return "M32" in MetaRules.party_support_modifiers(RunParties.party_support_effective(gs), DataDB.balance)


## A stage or level reward amount, or 0 when it is Funds income during the
## Funding Freeze (Cameron, 2026-10-31: the freeze covers stage and level
## rewards; events, visitors and laws still pay). Costs still land.
static func _unless_frozen(gs: Node, name: String, amount: int) -> int:
	return 0 if name == "Funds" and amount > 0 and funds_frozen(gs) else amount


static func _sanban_row(gs: Node, name: String) -> Dictionary:
	for row: Dictionary in DataDB.sanban:
		if row.get("name_en") == name:
			if name == "Funds":
				var with_cap := row.duplicate()
				var starting_cap := int(DataDB.rules.get("funds_starting_cap", 100000))
				var hard_max := int(row.get("max", 0))
				# The hard ceiling (sanban.json's own Funds "max") is the one
				# number nothing — not the starting cap, not any number of
				# Fund Limit purchases — is ever allowed to push past.
				with_cap["max"] = mini(starting_cap + gs.funds_cap_bonus, hard_max)
				return with_cap
			return row
	return {"min": 0, "max": 999, "start": 0}


## The Funds row's own real ceiling: sanban.json's "max" cell, untouched by
## funds_starting_cap or funds_cap_bonus. Used wherever something needs to
## know the absolute number rather than the player's own current cap — e.g.
## buy_funds_cap()'s own "nothing left to buy" refusal.
static func _funds_hard_max(gs: Node) -> int:
	return int(DataDB.get_sanban("Funds").get("max", 0))


## The most Funds the player can hold right now: the starting cap plus every
## Funds-cap increase bought, never past the hard ceiling. Shown at the top of
## the Marketplace, so it follows a purchase automatically.
static func funds_limit(gs: Node) -> int:
	return int(_sanban_row(gs, "Funds").get("max", 0))


## DataDB.sanban, with Funds' own "max" replaced by _sanban_row()'s own
## already-correct current-cap version — the same adjustment _sanban_row()
## already makes for a single lookup, but MetaRules.apply_win_deltas()/
## apply_loss_deltas()/apply_score_effects() each take the whole array, not
## one row at a time, so DataDB.sanban was being passed to them raw. A stage
## reward's own Funds delta was clamping against the workbook's flat max
## even after the player paid to raise it — bug found 2026-09-30, Cameron:
## "the yen/funds cap is not working." Always overridden for Funds now
## (2026-10-04), not just when funds_cap_bonus != 0 — the DEFAULT cap
## (funds_starting_cap) is lower than the raw sanban max too, not only the
## bonus-adjusted one.
static func sanban_rows_with_bonuses(gs: Node) -> Array:
	var rows: Array = []
	for row: Dictionary in DataDB.sanban:
		rows.append(_sanban_row(gs, str(row.get("name_en", ""))))
	return rows


static func _meta_start(gs: Node, name: String) -> int:
	return int(BattleSetup.starting_meta_for(DataDB.player).get(name, 0))


## Earns or spends XP, and says so.
##
## Every change to the total goes through here so that nothing can move it
## quietly. The shop screens want to know the moment it changes, and so will
## anything that wants to make a sound about it.
static func _move_xp(gs: Node, delta: int) -> void:
	if delta == 0:
		return
	gs.xp += delta
	if delta > 0:
		gs.xp_earned_total += delta
	EventBus.xp_changed.emit(gs.xp, delta)


## Moves one meta-variable outside a stage, and says so.
##
## The sibling of _move_xp, and separate from _record_meta_change on purpose:
## that one also files the change under "what the last stage was worth", and
## money spent in the Office is not a stage reward. Both announce.
## Clamped like every other meta write, and announced with what ACTUALLY
## moved rather than what was asked for — a ceiling that swallows half a
## payment should not be reported as a full one.
static func _move_meta(gs: Node, name: String, delta: int) -> void:
	if delta == 0:
		return

	var before := int(gs.meta.get(name, 0))
	var after := MetaRules.clamp_meta(before, delta, _sanban_row(gs, name))
	if after == before:
		return

	gs.meta[name] = after
	EventBus.meta_changed.emit(name, after, after - before)


## The source moved by `points`: every link from it moves its target by
## weight x points, a rivalry (negative weight) the other way.
static func _follow_links(gs: Node, source: String, points: float) -> void:
	if gs._links_suspended or points == 0.0:
		return
	for row: Dictionary in StandingLinks.from_source(DataDB.standing_links, source):
		var target := str(row.get("target", ""))
		var weight := float(row.get("weight", 0.0))
		var settled := StandingLinks.settle(points * weight, float(gs._link_carry.get(target, 0.0)))
		gs._link_carry[target] = settled["carry"]
		var whole: int = settled["whole"]
		if whole == 0:
			continue
		var source_name := source if not source.begins_with("BO") else str(DataDB.get_booster(source).get("name_en", source))
		var cause := Text.say("record.cause_link_rival" if weight < 0.0 else "record.cause_link_follow",
			{"source": source_name})
		gs._links_suspended = true
		_under_cause(gs, cause, func() -> void: _apply_booster_delta(gs, target, whole))
		gs._links_suspended = false


## Files `amount` under the current cause for `key`, summing with an earlier
## entry for the same cause so a reason appears once with its total.
static func _note_cause(gs: Node, store: Dictionary, key: String, amount: int) -> void:
	if amount == 0:
		return
	var cause: Variant = gs._cause if not gs._cause.is_empty() else Text.say("record.cause_other")
	var entries: Array = store.get(key, [])
	for entry: Dictionary in entries:
		if entry["cause"] == cause:
			entry["amount"] = int(entry["amount"]) + amount
			store[key] = entries
			return
	entries.append({"cause": cause, "amount": amount})
	store[key] = entries


## Runs a block of booster changes under a named cause, then puts the
## previous cause back.
static func _under_cause(gs: Node, cause: String, change: Callable) -> void:
	var before: Variant = gs._cause
	gs._cause = cause
	change.call()
	gs._cause = before


## Folds one lot of changes into what the screen will report.
##
## A stage can move the same variable twice — a flat reward for winning and
## again for the score it closed on — and the player should be told the
## total, not shown the second overwriting the first.
static func _record_meta_change(gs: Node, applied: Dictionary, requested: Dictionary = {}) -> void:
	for name: String in applied.keys():
		gs.last_meta_change[name] = int(gs.last_meta_change.get(name, 0)) + int(applied[name])
		# Funds earned on a weekday add to that week's dues (PartyDues.gd), counted as EARNED: what the win was worth before the
		# Funds limit clamped it (P17, 2026-11-24), so a player sitting at the limit still owes the share. What is banked is unchanged.
		if name == "Funds" and not RunCalendar.in_weekend(gs):
			var earned := int(requested[name]) if requested.has(name) else int(applied[name])
			if earned > 0:
				gs.week_funds_earned += earned
		if int(applied[name]) != 0 and not gs._cause.is_empty():
			_note_cause(gs, gs.last_meta_cause, name, int(applied[name]))
		if int(applied[name]) != 0 and not DataDB.standing_links.is_empty():
			_follow_links(gs, name, StandingLinks.points_for_meta(name, int(applied[name]),
				_sanban_row(gs, name), Levers.whole("standing_links_yen_per_point")))
		# Announced as well as recorded. The recording is for the result
		# screen, which asks afterwards; the announcement is for anything that
		# wants to react as it happens — a sound, or the Office lighting up a
		# number that just moved.
		if int(applied[name]) != 0:
			EventBus.meta_changed.emit(name, int(gs.meta.get(name, 0)), int(applied[name]))


## Moves the player's standing with everyone a stage's question answers
## touched — pleased organisations up, annoyed ones down (2026-09-28,
## Cameron: a weak answer costs the organisation it would have pleased
## `per_displease`, currently 1).
##
## Standing is what survives the level; the pleased list is also what the
## floor debate draws on inside it (LevelRunner.carried_buffs()) — the
## displeased list is never used for that, only for the penalty here.
##
## Net, not additive: an organisation both pleased and annoyed in the same
## stage (two different questions) settles to one number, clamped to
## `question_swing_cap` either way — the hard ceiling on how far a single
## stage's question-answering can move any one organisation, whatever the
## please/displease amounts happen to be tuned to.
static func _apply_question_boosters(gs: Node, pleased: Array, displeased: Array, opposed: Array = [], tally: Dictionary = {}) -> void:
	if pleased.is_empty() and displeased.is_empty() and opposed.is_empty() and tally.is_empty():
		return
	# One shared piece of arithmetic (BoosterStanding) with the outcome panel,
	# read against where each organisation stands right now.
	for entry: Dictionary in BoosterChange.compute(pleased, displeased, [],
			DataDB.booster_standing, opposed, RunStance.stance_adjust_tally(gs, tally), gs.booster_standing):
		_under_cause(gs, Text.say("record.cause_answers"),
			func() -> void: _apply_booster_delta(gs, str(entry["booster_id"]), int(entry["net"])))


## An opponent argued all the way down to zero support (§7.2's instant-win
## rule, BattleEngine.crushed_opponent_boosters()) costs their own
## organisation standing — a flat, one-time hit per organisation touched
## this stage, regardless of how many of their own people went down the
## same way. Separate from _apply_question_boosters() above: this is never
## about a question's own grade, so it is never netted or capped alongside
## please/displease.
static func _apply_instant_win_penalties(gs: Node, crushed_boosters: Array) -> void:
	if crushed_boosters.is_empty():
		return
	var penalty := int(DataDB.booster_standing.get("instant_win_penalty", 2))
	for booster_id: String in crushed_boosters:
		_under_cause(gs, Text.say("record.cause_crush"),
			func() -> void: _apply_booster_delta(gs, booster_id, -penalty))


## Office Hours (design/proposals/office_hours.md): applies one visitor's
## Reward column (on a correct answer) or Penalty column (on a wrong one) —
## OfficeHoursEngine.answer() hands back the raw, unresolved list exactly as
## stored on the visitor (it has no DataDB access, same as every other rules
## class), so resolving each target's real kind and record, and rolling any
## range delta, both happen here, once, at the moment the reward is actually
## applied — not shown to the player as a range and not rolled earlier at
## setup (open point 5 in the proposal).
static func apply_visitor_reward_entries(gs: Node, entries: Array) -> String:
	var before: Variant = gs._cause
	gs._cause = Text.say("record.cause_visitor")
	var applied := _apply_reward_entries(gs, entries)
	gs._cause = before
	gs.last_visitor_effects = _effect_chips(gs, applied)
	return _describe_grant_outcomes(gs, applied)


## The one place a target_delta_list entry becomes a real effect — a
## visitor's Reward/Penalty, or a shop item's own Grants when it is used.
##
## A pooled entry ("BO01|BO02 +1") or a tier ("TIER:Party +1") picks one of
## its targets first, then applies like any other — UNLESS `chosen_target`
## is given, in which case that target is used instead of picking (an item
## marked Player Choice, design/proposals/inventory.md; the player already
## chose in the UI, so there is nothing left to roll). `extra_delta` is a
## flat amount added to every booster/segment entry's own delta — an item's
## staff bonus (Items.staff_bonus_rows()), already totalled by the caller,
## layered on top of the base effect wherever it lands.
##
## A shop item (SHxx) named here goes INTO THE INVENTORY, the same as
## buying one — Cameron, 2026-09-25: one consistent place for items to land
## — so there is nothing to recurse into and no way for two items to loop on
## each other. A stage effect (ENERGY, GUARD, ...) named here, outside an
## item being used, waits for the next stage.
##
## Returns every entry actually applied — {"kind","id","delta"} — so a
## caller whose grant was a random pick (a Commission item's "TIER:Party",
## say) can tell the player which organisation it actually landed on
## (2026-09-29, Cameron: a random outcome has to show up on screen, not
## only be inferable later from Important Stakeholders' own "(+1)" line).
## A BOOSTER_TIER pick is recorded as a plain BOOSTER, since by the time it
## is applied it IS one. STAGE_EFFECT is left out — it never names an
## organisation, and the caller reads it from split["stage"] separately.
static func _apply_reward_entries(gs: Node, entries: Array, chosen_target: String = "", extra_delta: int = 0) -> Array[Dictionary]:
	var applied: Array[Dictionary] = []
	for raw: Variant in entries:
		if not (raw is Dictionary):
			continue
		var entry := _choose_target(gs, raw, chosen_target)
		var resolved := DataDB.resolve_reward_target(entry)
		var kind: String = resolved.get("kind", "")
		var target_id: String = resolved.get("id", "")
		match kind:
			RewardTargets.BOOSTER:
				var delta := RunStance._resolve_delta(gs, resolved.get("delta")) + extra_delta
				_apply_booster_delta(gs, target_id, delta)
				applied.append({"kind": kind, "id": target_id, "delta": delta})
			RewardTargets.BOOSTER_TIER:
				# Only reached when nothing was chosen — a chosen target
				# already replaced this with a plain BOOSTER above.
				var pool: Array = (resolved.get("record", {}) as Dictionary).get("boosters", [])
				if not pool.is_empty():
					var picked: Dictionary = pool[randi() % pool.size()]
					var picked_id := str(picked.get("booster_id", ""))
					var delta := RunStance._resolve_delta(gs, resolved.get("delta")) + extra_delta
					_apply_booster_delta(gs, picked_id, delta)
					applied.append({"kind": RewardTargets.BOOSTER, "id": picked_id, "delta": delta})
			RewardTargets.MODIFIER:
				RunPatron._grant_backing_for(gs, target_id, ModifierEffects.duration_units(DataDB.get_modifier(target_id)))
				applied.append({"kind": kind, "id": target_id, "delta": 0})
			RewardTargets.SEGMENT:
				var delta := RunStance._resolve_delta(gs, resolved.get("delta")) + extra_delta
				RunStance._apply_segment_delta(gs, target_id, delta)
				applied.append({"kind": kind, "id": target_id, "delta": delta})
			RewardTargets.SHOP_ITEM:
				# A delta, when given, is how many; a bare "SH04" is one.
				var count := maxi(RunStance._resolve_delta(gs, resolved.get("delta")), 1)
				RunInventory.add_item(gs, target_id, count)
				applied.append({"kind": kind, "id": target_id, "delta": count})
			RewardTargets.STAGE_EFFECT:
				RunInventory._add_bonus(gs, gs.pending_stage_bonuses, target_id, RunInventory._stage_effect_amount(gs, resolved.get("delta")))
			_:
				push_warning("GameState: reward/penalty target '%s' did not resolve to anything." % target_id)
	return applied


## A grant's outcome in plain English — "Chamber of Commerce +1" — for
## whichever entries named an organisation or a segment. Only those two
## kinds are ever picked at random (a modifier or a shop item's own name
## already says exactly what was granted), so this is deliberately narrow:
## it answers "which one did the roll land on," not "what did I get."
## The standing changes in `applied` as chip entries ({ "id", "delta" }):
## organizations and audience groups only.
static func _effect_chips(gs: Node, applied: Array) -> Array:
	var out: Array = []
	for entry: Dictionary in applied:
		if str(entry.get("kind", "")) in [RewardTargets.BOOSTER, RewardTargets.SEGMENT]:
			out.append({"id": str(entry.get("id", "")), "delta": int(entry.get("delta", 0))})
	return out


static func _describe_grant_outcomes(gs: Node, applied: Array) -> String:
	var parts: Array[String] = []
	for entry: Dictionary in applied:
		var id: String = str(entry.get("id", ""))
		var delta := int(entry.get("delta", 0))
		match str(entry.get("kind", "")):
			RewardTargets.BOOSTER:
				parts.append("%s %+d" % [DataDB.get_booster(id).get("name_en", id), delta])
			RewardTargets.SEGMENT:
				parts.append("%s %+d" % [DataDB.get_segment(id).get("name_en", id), delta])
	return ", ".join(parts)


## A pool-shaped entry ("BO01|BO02 +1" or "TIER:Party +1"), decided:
## `chosen_target` wins when given (the player already picked it in the
## UI); otherwise a pool is randomly narrowed to one plain target here —
## unseeded, like every other roll here — and a tier is left for
## resolve_reward_target()/_apply_reward_entries() to pick from, since only
## DataDB knows which boosters currently belong to it. A plain entry
## (neither) comes back unchanged either way.
static func _choose_target(gs: Node, entry: Dictionary, chosen_target: String) -> Dictionary:
	if not chosen_target.is_empty() and RewardTargets.is_pool_shaped(entry):
		return {"target": chosen_target, "delta": entry.get("delta")}

	var pool: Variant = entry.get("target_pool")
	if not (pool is Array) or (pool as Array).is_empty():
		return entry
	var picked := entry.duplicate()
	picked.erase("target_pool")
	picked["target"] = str((pool as Array)[randi() % (pool as Array).size()])
	return picked


## Every booster standing change goes through here: clamped to
## booster_standing.json's range, and added to what the last level did.
static func _apply_booster_delta(gs: Node, booster_id: String, delta: int) -> void:
	if delta == 0:
		return
	var low := int(DataDB.booster_standing.get("min", 0))
	var high := int(DataDB.booster_standing.get("max", 100))
	var before := int(gs.booster_standing.get(booster_id, 50))
	var after := clampi(before + delta, low, high)
	gs.booster_standing[booster_id] = after
	if after != before:
		if not gs._decaying:
			gs.booster_moved_in_period[booster_id] = true
		gs.last_booster_change[booster_id] = int(gs.last_booster_change.get(booster_id, 0)) + (after - before)
		_note_cause(gs, gs.last_booster_cause, booster_id, after - before)
		_follow_links(gs, booster_id, float(after - before))


## Decay now runs on the game clock (2026-10-18): once for every Decay Interval
## units (Balance tab; 0 = off) that have passed since it last ran. Organizations
## nobody dealt with since then drift toward their starting standing, every
## organization settles by its own Decay Percent, and meta values with a Decay
## Percent settle. It used to run once at the end of every level.
static func _apply_time_decays(gs: Node) -> void:
	var interval := Levers.whole("decay_interval")
	if interval <= 0:
		gs.last_decay_at = gs.time_units
		return
	while gs.time_units - gs.last_decay_at >= interval:
		gs.last_decay_at += interval
		gs._decaying = true
		RunWeekEnd._apply_neglect_decay(gs)
		RunWeekEnd._apply_standing_decay(gs)
		RunWeekEnd._apply_meta_decay(gs)
		gs._decaying = false
		gs.booster_moved_in_period = {}
