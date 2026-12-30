class_name RunEvents
extends RefCounted
## Events the player buys or that arrive on their own, on the run (2026-10-23, Cameron): starting one, answering it, its links and delegation to staff, and what its choices cost in hours.
## Moved out of GameState.gd on 2026-12-23 (phase 6 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## The rules are in EventEngine (scripts/rules/); every function here takes `gs`, the GameState autoload, which still owns the run's fields.


## The office an event belongs to ("Capitol", "District", "Either"): its Decision Scenes row's Office when it is a scene, else
## its own Location cell.
static func event_office(gs: Node, event: Dictionary) -> String:
	var scene: Dictionary = RunScenes.decision_scene_of(gs, str(event.get("event_id", "")))
	return Offices.normalize(DecisionScenes.office(scene) if not scene.is_empty() else event.get("location"))


## The Buyable events, in workbook order.
static func buyable_events(gs: Node) -> Array:
	var found: Array = []
	var today := WeekCalendar.today_number(gs.calendar, RunCalendar.calendar_config(gs))
	for event: Dictionary in DataDB.events:
		if str(event.get("trigger", "")) == "Buyable" and gs.in_season(event) and DateWindow.open_on(event.get("activation_duration"), today) \
				and Offices.is_here(event.get("location"), gs.office_location) \
				and PlaceTokens.has_types(PlaceTokens.names_by_type(DataDB.places, gs.protagonist_id), event.get("needs_place")):
			found.append(event)
	return found


## Why this event cannot be arranged right now, as a sentence; "" when it can.
static func event_refusal(gs: Node, event: Dictionary) -> String:
	match EventEngine.refusal(event, gs.event_context()):
		EventEngine.REFUSE_WEEK_OVER: return Text.say("event.refuse_week_over")
		EventEngine.REFUSE_WEEKDAY: return Text.say("event.refuse_weekday")
		EventEngine.REFUSE_WEEKEND: return Text.say("event.refuse_weekend")
		EventEngine.REFUSE_HOURS: return Text.say("event.refuse_hours")
		EventEngine.REFUSE_COOLDOWN: return Text.say("event.refuse_cooldown")
		EventEngine.REFUSE_FUNDS: return Text.say("event.refuse_funds")
		EventEngine.REFUSE_XP: return Text.say("event.refuse_xp")
	return ""


## Arranges a bought event: its price is paid now. False (nothing paid) when it
## cannot be arranged.
static func start_event(gs: Node, event_id: String) -> bool:
	var event: Dictionary = RunScenes.get_event(gs, event_id)
	if event.is_empty() or not event_refusal(gs, event).is_empty():
		return false
	var cost_funds := int(event.get("cost_funds", 0)) if event.get("cost_funds") != null else 0
	var cost_xp := int(event.get("cost_xp", 0)) if event.get("cost_xp") != null else 0
	gs._links_suspended = true
	RunMeta._under_cause(gs, Text.say("record.cause_event"), func() -> void:
		if cost_funds > 0:
			RunMeta._apply_meta_reward(gs, "Funds", -cost_funds))
	gs._links_suspended = false
	if cost_xp > 0:
		RunMeta._move_xp(gs, -cost_xp)
	return true


## At the Office after a level or a week end: maybe an event arrives. Returns
## its id, or "" for a quiet day. Consumes the roll either way.
static func roll_random_event(gs: Node) -> String:
	if not gs.event_roll_due:
		return ""
	gs.event_roll_due = false
	# Real-click tests turn random events off (tools/verify.sh) so a chance
	# pop-up never lands on top of the button they are about to press.
	if OS.has_environment("COP_NO_RANDOM_EVENTS"):
		return ""
	if randf() * 100.0 >= Levers.num("event_random_chance_percent"):
		return ""
	var pool := EventEngine.eligible_random(DataDB.events, gs.event_context())
	return str(EventEngine.pick_weighted(pool, randf()).get("event_id", ""))


## The work hours an event itself takes with this choice, before what the choice adds: fewer when the job is handed to staff.
static func own_hours(gs: Node, event: Dictionary, choice: Dictionary) -> int:
	var hours := EventEngine.hours_of(event)
	return hours if gs.event_delegate_role(choice).is_empty() else StaffTasks.delegate_hours(hours)


## The player's choice: pays any choice price, rolls and applies every reward,
## reveals a level, spends the event's hours and starts its cooldown.
## Returns { ok, result_text, lines: [String], chips: [..], revealed: level name }.
## `lapse` is for an Optional Decision! scene whose window closed unopened: its reserved choice L is applied as the penalty, no
## hours pass, no price can refuse it and the player is not asked.
static func apply_event_choice(gs: Node, event_id: String, letter: String, delegate_id: String = "", lapse: bool = false) -> Dictionary:
	var event: Dictionary = RunScenes.get_event(gs, event_id)
	var chosen := _event_choice_row(event_id, letter, lapse)
	if event.is_empty() or chosen.is_empty():
		return {"ok": false}
	var price := int(chosen.get("funds_cost", 0)) if chosen.get("funds_cost") != null else 0
	if lapse:
		price = mini(price, maxi(0, int(gs.meta.get("Funds", 0))))   # a penalty takes what there is
	# A choice that hands the job to a role needs a named person (Cameron,
	# 2026-11-16): how well they do it decides the result.
	var delegate_role: String = gs.event_delegate_role(chosen)
	var fit := StaffTasks.STRONG
	var delegate_blocks := 0
	if not delegate_role.is_empty():
		var terms := _delegate_terms(gs, event, chosen, delegate_id, delegate_role)
		if terms.is_empty():
			return {"ok": false}
		delegate_blocks = int(terms["blocks"])
		fit = str(terms["fit"])
		if fit == StaffTasks.STRONG:
			price = 0   # the right person handles it without the spend
	if price > 0 and int(gs.meta.get("Funds", 0)) < price:
		return {"ok": false}
	var commitments := [] if lapse else RunBrokenPromises.commitments(gs, chosen)
	if not RunInventory.commitment_refusal(gs, commitments, own_hours(gs, event, chosen)).is_empty():
		return {"ok": false}

	var lines: Array[String] = []
	var cause := Text.say("record.cause_event")
	if price > 0:
		gs._links_suspended = true
		RunMeta._under_cause(gs, cause, func() -> void: RunMeta._apply_meta_reward(gs, "Funds", -price))
		gs._links_suspended = false
	lines.append_array(_apply_choice_numbers(gs, chosen, fit, cause))
	lines.append_array(_settle_choice_dues(gs, chosen))
	var chips := _apply_choice_rewards(gs, chosen, fit, cause, lines)
	var revealed := _reveal_choice_level(gs, chosen)

	# The event's own hours pass first, so a promise's deadline or a
	# follow-up's delay counts from when the event is over (2026-10-31).
	var pool_family: Variant = chosen.get("task_pool_family")
	if pool_family != null and not str(pool_family).is_empty():
		RunStaffDay.staff_add_pool_change(gs, str(pool_family), int(chosen.get("task_pool_change", 0)),
			int(chosen.get("task_pool_days", 1)) if chosen.get("task_pool_days") != null else 1, str(event.get("title", "")))
	var hours := 0 if lapse else EventEngine.hours_of(event)
	if not delegate_role.is_empty():
		hours = StaffTasks.delegate_hours(hours)
		lines.append_array(_apply_delegation(gs, delegate_id, delegate_blocks, fit))
	gs.spend_hours(hours)
	# A promise renewed in a broken promise's scene is owed to the same organization.
	var owed_to: String = str(gs.promise_scene.get("org", "")) if RunBrokenPromises.is_scene(event) else gs._first_pleased_org(chosen.get("rewards"))
	lines.append_array(RunInventory.pay_commitments(gs, commitments, str(event.get("title", "")), owed_to,
		Promises.terms_of(chosen), str(chosen.get("location", "")) if chosen.get("location") != null else ""))
	hours += Commitments.hours(commitments)
	_log_event_fired(gs, event, event_id)
	# A Decision! scene is remembered with the day it was answered and the choice made, so its follow-ups can count their Delay.
	var scene: Dictionary = RunScenes.decision_scene_of(gs, event_id)
	if not scene.is_empty() and not gs.decision_log.has(str(scene.get("scene_id", ""))):
		gs.decision_log[str(scene.get("scene_id", ""))] = {"day": WeekCalendar.today_number(gs.calendar, RunCalendar.calendar_config(gs)), "choice": letter}
		lines.append_array(RunScenes._start_scene_activations(gs, scene, letter))
	RunExtremes.scene_answered(gs, event_id)
	if not scene.is_empty():
		lines.append_array(RunCampaign._campaign_scene_answered(gs, scene, chosen, letter))
	chips.append_array(RunBars.on_event_choice(gs, chosen))
	lines.append_array(_apply_event_links(gs, chosen, delegate_id, str(gs.promise_scene.get("accuser_id", "")) if RunBrokenPromises.is_scene(event) else ""))
	RunCrisis.check_crisis_triggers(gs)
	return {"ok": true, "result_text": RunCampaign.fill_scene_text(gs, event_id, str(chosen.get("result_text", ""))), "lines": lines,
		"chips": chips, "revealed": revealed, "hours": hours,
		"starts_level": gs.event_choice_level(chosen)}


## The Event Choices row the player picked, or the scene's lapse row (choice L) when its window closed; {} when there is none.
static func _event_choice_row(event_id: String, letter: String, lapse: bool) -> Dictionary:
	var chosen := EventEngine.lapse_choice(DataDB.event_choices, event_id) if lapse else {}
	if not lapse:
		for row: Dictionary in EventEngine.choices_for(DataDB.event_choices, event_id):
			if str(row.get("choice", "")) == letter:
				chosen = row
	return chosen


## How the named person would do a choice handed to a role: { fit, blocks }. Empty when nobody was named, they are not on
## staff, or they have too few blocks left today. Opens today's staff day.
static func _delegate_terms(gs: Node, event: Dictionary, chosen: Dictionary, delegate_id: String, delegate_role: String) -> Dictionary:
	var found: Dictionary = RunStaffHire.hired_member(gs, delegate_id)
	if delegate_id.is_empty() or found.is_empty():
		return {}
	RunStaffDay.staff_ensure_day(gs)
	var delegate_blocks := event_delegate_blocks(gs, event, chosen)
	if RunStaffHire.staff_blocks_left(gs, delegate_id) < delegate_blocks:
		return {}
	return {"blocks": delegate_blocks,
		"fit": StaffTasks.delegate_fit(delegate_role, str(found["role"]), RunStaffPay.staff_loyalty_of(gs, delegate_id))}


## Rolls and applies a choice's four meta numbers, XP and awareness, in that order. Returns the lines that tell the player.
static func _apply_choice_numbers(gs: Node, chosen: Dictionary, fit: String, cause: String) -> Array[String]:
	var lines: Array[String] = []
	var meta_columns := {"funds_delta": "Funds", "constituency_delta": "Constituency support",
		"reputation_delta": "Reputation", "party_support_delta": "Party support"}
	for column: String in meta_columns.keys():
		var rolled := StaffTasks.delegate_gain(RunMeta._roll_range(gs, chosen.get(column)), fit)
		if rolled == 0:
			continue
		var variable: String = meta_columns[column]
		if variable == "Funds" and rolled > 0:
			lines.append_array(_give_funds(gs, rolled, cause))
			continue
		RunMeta._under_cause(gs, cause, func() -> void: RunMeta._apply_meta_reward(gs, variable, rolled))
		lines.append(Text.say("event.effect_line", {"name": variable,
			"change": Phrase.meta_amount(variable, rolled, true)}))
	var xp_rolled := StaffTasks.delegate_gain(RunMeta._roll_range(gs, chosen.get("xp_delta")), fit)
	if xp_rolled != 0:
		RunMeta._move_xp(gs, xp_rolled)
		lines.append(Text.say("event.effect_line", {"name": Text.say("pc.name"), "change": "%+d" % xp_rolled}))
	for meter: String in ["district", "national"]:
		var meter_rolled := StaffTasks.delegate_gain(RunMeta._roll_range(gs, chosen.get(meter + "_delta")), fit)
		if meter_rolled == 0:
			continue
		RunAwareness.apply_delta(gs, meter, meter_rolled)
		lines.append(Text.say("event.effect_line", {"change": "%+d" % meter_rolled,
			"name": Text.say("awareness.district") if meter == "district" else Text.say("awareness.national")}))
	return lines


## Funds a choice gives, told as they landed, with what the Funds limit turned away.
static func _give_funds(gs: Node, amount: int, cause: String) -> Array[String]:
	var given := {}
	RunMeta._under_cause(gs, cause, func() -> void: given.merge(RunMeta.give_funds(gs, amount)))
	var lines: Array[String] = []
	if int(given["landed"]) > 0:
		lines.append(Text.say("event.effect_line", {"name": "Funds", "change": Phrase.meta_amount("Funds", int(given["landed"]), true)}))
	if int(given["over"]) > 0:
		lines.append(RunMeta.funds_over_line(gs, int(given["over"])))
	return lines


## What a choice does to unpaid party dues. Returns the line that tells the player, if any.
static func _settle_choice_dues(gs: Node, chosen: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	# A negative Dues change writes down the balance carried over from an
	# unpaid week (never below nothing); a positive one is ignored.
	var dues_rolled: int = RunMeta._roll_range(gs, chosen.get("dues_delta"))
	if dues_rolled < 0 and gs.dues_balance > 0:
		var cleared := mini(-dues_rolled, gs.dues_balance)
		gs.dues_balance -= cleared
		lines.append(Text.say("event.dues_line", {"change": Phrase.meta_amount("Funds", -cleared, true)}))
	return lines


## Applies a choice's Rewards cell, scaled by how the delegate did. Returns the chips the result screen shows; an item
## (a plane ticket, 2026-12-25) is named in `lines`.
static func _apply_choice_rewards(gs: Node, chosen: Dictionary, fit: String, cause: String, lines: Array[String]) -> Array:
	var chips: Array = []
	var rewards := RunBrokenPromises.rewards(gs, chosen)
	if not rewards.is_empty():
		var before: Variant = gs._cause
		gs._cause = cause
		var given := RunMeta._apply_reward_entries(gs, _delegated_rewards(gs, rewards, fit))
		chips = RunMeta._effect_chips(gs, given)
		for entry: Dictionary in given:
			if str(entry["kind"]) == RewardTargets.SHOP_ITEM:
				lines.append(Text.say("shop.item_bought", {"name": str(DataDB.get_shop_item(str(entry["id"])).get("name", ""))}))
		gs._cause = before
	return chips


## Reveals the level a choice unlocks. Returns its description, or "" when it unlocks none.
static func _reveal_choice_level(gs: Node, chosen: Dictionary) -> String:
	var revealed := ""
	var unlock: Variant = chosen.get("unlocks_level")
	if unlock != null and not str(unlock).is_empty():
		var level_id := str(unlock)
		if not gs.discovered_levels.has(level_id):
			gs.discovered_levels.append(level_id)
		revealed = str(DataDB.get_level(level_id).get("description", level_id))
	return revealed


## Writes down that this event has happened: when, how often, and that a Dated one is done.
static func _log_event_fired(gs: Node, event: Dictionary, event_id: String) -> void:
	gs.event_last_at[event_id] = gs.time_units
	var fire_entry: Dictionary = gs.event_fire_log.get(event_id, {"count": 0, "last_day": -1})
	fire_entry["count"] = int(fire_entry.get("count", 0)) + 1
	fire_entry["last_day"] = WeekCalendar.today_number(gs.calendar, RunCalendar.calendar_config(gs))
	gs.event_fire_log[event_id] = fire_entry
	if str(event.get("trigger", "")) == "Dated" and not gs.dated_events_done.has(event_id):
		gs.dated_events_done.append(event_id)


## What an answered event choice does through its link columns (2026-12-17): lodges its hand-made Rumor! or Scandal!, moves every
## hired person's Loyalty (2026-12-17). Returns the lines that tell the player.
static func _apply_event_links(gs: Node, choice: Dictionary, delegate_id: String = "", accuser_id: String = "") -> Array[String]:
	var lines: Array[String] = []
	var claim_id := EventLinks.accusation_of(choice)
	if not claim_id.is_empty():
		RunAccusations.queue_hand_made_accusation(gs, claim_id, accuser_id)
	var loyalty := EventLinks.staff_loyalty_of(choice)
	if loyalty != 0:
		lines.append_array(_staff_loyalty_change(gs, EventLinks.staff_loyalty_who_of(choice), loyalty, delegate_id))
	return lines


## Moves the Loyalty of the people a Staff Loyalty cell names (everyone hired, one person, a role, or the person sent); the line that tells
## the player ("" lines when nobody is reached).
static func _staff_loyalty_change(gs: Node, who: String, change: int, delegate_id: String = "") -> Array[String]:
	var lines: Array[String] = []
	var reached := EventLinks.loyalty_targets(who, RunStaffPay.staff_members(gs), delegate_id)
	if reached.is_empty():
		return lines
	for id: String in reached:
		RunStaffPay.staff_loyalty_add(gs, id, change)
	var shown := ("+" if change > 0 else "") + str(change)
	if who.is_empty():
		lines.append(Text.say("event.link.staff_loyalty", {"change": shown}))
	else:
		var names: Array[String] = []
		for id: String in reached:
			names.append(str(DataDB.get_staff(id).get("name", id)))
		lines.append(Text.say("event.link.staff_loyalty_one", {"name": ", ".join(names), "change": shown}))
	return lines


## How many blocks of a person's day a delegated choice takes: its Delegate
## Blocks cell, else the event's own hours (at least one).
static func event_delegate_blocks(gs: Node, event: Dictionary, choice: Dictionary) -> int:
	var raw: Variant = choice.get("delegate_blocks")
	return maxi(1, int(raw) if raw != null else EventEngine.hours_of(event))


## Everyone who could take a delegated choice, each { staff_id, name, role, fit,
## left, refusal } (refusal "" when they can). Opens today's staff day first.
static func event_delegates(gs: Node, event: Dictionary, choice: Dictionary) -> Array[Dictionary]:
	RunStaffDay.staff_ensure_day(gs)
	var needed: String = gs.event_delegate_role(choice)
	var blocks := event_delegate_blocks(gs, event, choice)
	var out: Array[Dictionary] = []
	for member: Dictionary in RunStaffPay.staff_members(gs):
		var id := str(member["staff_id"])
		var left: int = RunStaffHire.staff_blocks_left(gs, id)
		out.append({"staff_id": id, "name": str(DataDB.get_staff(id).get("name", id)), "role": str(member["role"]),
			"fit": StaffTasks.delegate_fit(needed, str(member["role"]), RunStaffPay.staff_loyalty_of(gs, id)),
			"left": left, "blocks": blocks, "refusal": "" if left >= blocks else Text.say("event.delegate_person_no_time", {"name": str(DataDB.get_staff(id).get("name", id))})})
	return out


## Whether anyone on staff could take a delegated choice now: "" or the reason.
static func event_delegate_refusal(gs: Node, event: Dictionary, choice: Dictionary) -> String:
	if RunStaffPay.staff_members(gs).is_empty():
		return Text.say("event.refuse_no_staff")
	for candidate: Dictionary in event_delegates(gs, event, choice):
		if str(candidate["refusal"]).is_empty():
			return ""
	return Text.say("event.delegate_no_time")


## A choice's reward list with its gains scaled by how the delegate did.
static func _delegated_rewards(gs: Node, entries: Array, fit: String) -> Array:
	if fit == StaffTasks.STRONG:
		return entries
	var scaled: Array = []
	for raw: Variant in entries:
		if not (raw is Dictionary):
			scaled.append(raw)
			continue
		var entry: Dictionary = (raw as Dictionary).duplicate()
		var delta: Variant = entry.get("delta")
		if delta is Dictionary and (delta as Dictionary).has("min"):
			var range_copy: Dictionary = (delta as Dictionary).duplicate()
			range_copy["min"] = StaffTasks.delegate_gain(int(range_copy["min"]), fit)
			range_copy["max"] = StaffTasks.delegate_gain(int(range_copy["max"]), fit)
			entry["delta"] = range_copy
		elif delta != null and not (delta is String):
			entry["delta"] = StaffTasks.delegate_gain(int(delta), fit)
		scaled.append(entry)
	return scaled


## "Strong fit", "Fair fit" or "Poor fit", in words.
static func _fit_label(gs: Node, fit: String) -> String:
	match fit:
		StaffTasks.STRONG:
			return Text.say("assign.fit_strong")
		StaffTasks.POOR:
			return Text.say("assign.fit_poor")
	return Text.say("assign.fit_fair")


## Books a delegation: the person's blocks, a little Loyalty for the right (or
## wrong) hands, and the lines the result screen adds.
static func _apply_delegation(gs: Node, staff_id: String, blocks: int, fit: String) -> Array[String]:
	gs.staff_day_delegated[staff_id] = int(gs.staff_day_delegated.get(staff_id, 0)) + blocks
	var change := 0
	match fit:
		StaffTasks.STRONG:
			change = Levers.whole("staff_delegate_loyalty")
		StaffTasks.POOR:
			change = -Levers.whole("staff_delegate_loyalty")
	if change != 0:
		var cap := Levers.whole("staff_tasks_week_loyalty_cap")
		gs.staff_week_tasks[staff_id] = clampi(int(gs.staff_week_tasks.get(staff_id, 0)) + change, -cap, cap)
	var lines: Array[String] = [Text.say("event.delegate_line", {"name": str(DataDB.get_staff(staff_id).get("name", staff_id)),
		"fit": _fit_label(gs, fit)})]
	if fit == StaffTasks.FAIR:
		lines.append(Text.say("event.delegate_fair"))
	elif fit == StaffTasks.POOR:
		lines.append(Text.say("event.delegate_poor"))
	return lines


## How long a choice commits the player: the event's own hours, plus the
## whole level it starts, if any (2026-10-31).
static func event_choice_hours(gs: Node, event: Dictionary, choice: Dictionary) -> int:
	var hours := EventEngine.hours_of(event) + Commitments.hours(Commitments.of(choice))
	var level_id: String = gs.event_choice_level(choice)
	if not level_id.is_empty():
		hours += RunCalendar.level_hours(gs, DataDB.get_level(level_id))
	return hours


## The least and most an event can take, over its choices: [low, high].
static func event_hours_range(gs: Node, event: Dictionary) -> Array[int]:
	var low := -1
	var high := 0
	for choice: Dictionary in EventEngine.choices_for(DataDB.event_choices, str(event.get("event_id", ""))):
		var hours := event_choice_hours(gs, event, choice)
		low = hours if low < 0 else mini(low, hours)
		high = maxi(high, hours)
	if low < 0:
		low = EventEngine.hours_of(event)
		high = low
	return [low, high]


## "2" or "1–4", for an event's duration.
static func event_hours_text(gs: Node, event: Dictionary) -> String:
	var span := event_hours_range(gs, event)
	if span[0] == span[1]:
		return str(span[0])
	return Text.say("event.hours_range", {"low": span[0], "high": span[1]})


## Why a choice that starts a level cannot be taken now, or "": the event and
## its level must fit the hours left (Cameron, 2026-10-31: "Insufficient Work
## Hours"), and a weekend needs a level that allows the weekend.
static func event_choice_refusal(gs: Node, event: Dictionary, choice: Dictionary) -> String:
	var campaign_why: String = RunCampaign.campaign_choice_refusal(gs, choice)
	if not campaign_why.is_empty():
		return campaign_why
	var level_id: String = gs.event_choice_level(choice)
	if level_id.is_empty():
		return ""
	var level := DataDB.get_level(level_id)
	var cfg: Dictionary = RunCalendar.calendar_config(gs)
	if WeekCalendar.is_full(gs.calendar, cfg) or event_choice_hours(gs, event, choice) > WeekCalendar.hours_left(gs.calendar, cfg) \
			or not RunCalendar.level_calendar_refusal(gs, level).is_empty():
		return Text.say("event.refuse_work_hours")
	return ""
