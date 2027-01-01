class_name RunDirective
extends RefCounted
## The party whip's weekly Directive on the run (2026-11-29, Cameron): drawing it, showing it, and settling it at the week's end.
## Moved out of GameState.gd on 2026-12-23 (phase 5 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## The rules are in PartyWeeklyTarget (scripts/rules/); every function here takes `gs`, the GameState autoload, which still owns the run's fields.


## Rolls this week's Directive if the week has none: one row of the player's own party whose range holds the organization's standing now.
## A week with nothing to give is remembered as such, so the roll is not repeated every time the Office draws.
static func ensure_weekly_directive(gs: Node) -> void:
	var week := int(gs.calendar.get("week", 0))
	if not gs.weekly_directive.is_empty() and int(gs.weekly_directive.get("week", -1)) == week:
		return
	gs.weekly_directive = {"week": week, "none": true}
	if not _has_begun(gs):
		return
	var party_id: String = RunVenues._player_party_id(gs)
	if party_id.is_empty():
		return
	var row := PartyWeeklyTarget.pick(PartyWeeklyTarget.eligible(DataDB.party_weekly_targets, party_id, gs.booster_standing), randf())
	if row.is_empty():
		return
	gs.weekly_directive = PartyWeeklyTarget.make(row, week, int(gs.booster_standing.get(str(row["booster_id"]), 0)))


## The whip waits for the vote the Rules tab names (`directive_after_scene`, a Decision Scene) and then for Balance `directive_wait_days`, counted
## at the week's start. A blank rule means from the first week.
static func _has_begun(gs: Node) -> bool:
	var scene_id := str(DataDB.get_rule("directive_after_scene", ""))
	if scene_id.is_empty():
		return true
	var voted: Dictionary = gs.decision_log.get(scene_id, {})
	var monday := WeekCalendar.today_number({"week": int(gs.calendar.get("week", 0)), "phase": WeekCalendar.WORK, "hours": 0}, RunCalendar.calendar_config(gs))
	return PartyWeeklyTarget.has_begun(int(voted.get("day", -1)), monday, Levers.whole("directive_wait_days"))


static func weekly_directive_active(gs: Node) -> bool:
	return gs.weekly_directive.has("booster_id")


## True while the whip's Directive for the week has not been read yet (the Office shows it as a card).
static func weekly_directive_unseen(gs: Node) -> bool:
	return weekly_directive_active(gs) and not bool(gs.weekly_directive.get("seen", false))


static func mark_weekly_directive_seen(gs: Node) -> void:
	if weekly_directive_active(gs):
		gs.weekly_directive["seen"] = true


## True while the whip has not yet said the cue (step one: the whip's picture and the cue card; step two is the information card).
static func weekly_directive_cue_unseen(gs: Node) -> bool:
	return weekly_directive_unseen(gs) and not bool(gs.weekly_directive.get("cue_seen", false))


static func mark_weekly_directive_cue_seen(gs: Node) -> void:
	if weekly_directive_active(gs):
		gs.weekly_directive["cue_seen"] = true


## What the screens show of this week's Directive, or {} when there is none: { whip, whip_title, cue, booster, target, moved, on_track,
## reward, penalty } (reward and penalty are the target/delta lists, for the screen to word).
static func weekly_directive_view(gs: Node) -> Dictionary:
	if not weekly_directive_active(gs):
		return {}
	var party := DataDB.get_party_by_id(str(gs.weekly_directive.get("party_id", "")))
	var whip := DataDB.get_opponent(str(party.get("chief_whip_opp_id", "")))
	var leader := DataDB.get_opponent(str(party.get("leader_opp_id", "")))
	var booster_id := str(gs.weekly_directive["booster_id"])
	var booster_name := str(DataDB.get_booster(booster_id).get("name_en", booster_id))
	var now := int(gs.booster_standing.get(booster_id, 0))
	return {
		"whip": str(whip.get("name", "")), "whip_title": str(whip.get("title", "")), "whip_id": str(party.get("chief_whip_opp_id", "")),
		"cue": PartyWeeklyTarget.cue_text(gs.weekly_directive, booster_name, str(leader.get("name", ""))),
		"booster": booster_name, "booster_id": booster_id, "target": int(gs.weekly_directive["target"]),
		"moved": PartyWeeklyTarget.moved(gs.weekly_directive, now), "on_track": PartyWeeklyTarget.is_met(gs.weekly_directive, now),
		"reward": gs.weekly_directive["reward"], "penalty": gs.weekly_directive["penalty"],
	}


## "Party Headquarters +3, Party Faction -1" for a reward or penalty list ({ target, delta } entries), for the card that shows what is at stake.
static func weekly_directive_effects_text(gs: Node, entries: Array) -> String:
	var parts: Array[String] = []
	for entry: Variant in entries:
		if entry is Dictionary:
			var id := str((entry as Dictionary).get("target", ""))
			parts.append("%s %+d" % [DataDB.get_booster(id).get("name_en", id), int((entry as Dictionary).get("delta", 0))])
	return ", ".join(PackedStringArray(parts))


## What meeting this Directive does toward the party's own card, for the card that asks for it; "" for a party with no such card.
static func card_progress_text(gs: Node) -> String:
	var item := RunPartyCards.item_of(str(RunPartyCards.card_of(RunParties.own_party_id(gs), RunPartyCards.STEP_DIRECTIVE).get("card_id", "")))
	if item.is_empty():
		return ""
	return Text.say("party_card.directive_line", {"met": RunPartyCards.directives_toward_next(gs),
		"count": Levers.whole("party_card_directives_needed"), "item": str(item.get("name", ""))})


## The week ends: the Directive is met or missed, its reward or penalty is applied, and the lines for the week's report come back.
static func settle_weekly_directive(gs: Node) -> Array[String]:
	var lines: Array[String] = []
	if not weekly_directive_active(gs):
		gs.weekly_directive = {}
		return lines
	var view := weekly_directive_view(gs)
	var directive: Dictionary = gs.weekly_directive
	gs.weekly_directive = {}
	var met := PartyWeeklyTarget.is_met(directive, int(gs.booster_standing.get(str(directive["booster_id"]), 0)))
	var before: Variant = gs._cause
	gs._cause = Text.say("record.cause_directive")
	var applied: Array[Dictionary] = RunMeta._apply_reward_entries(gs, (directive["reward"] if met else directive["penalty"]) as Array)
	gs._cause = before
	lines.append(Text.say("directive.result_met" if met else "directive.result_missed",
		{"whip": str(view["whip"]), "booster": str(view["booster"]), "moved": "%+d" % int(view["moved"]), "target": "%+d" % int(view["target"]),
		"effects": RunMeta._describe_grant_outcomes(gs, applied)}))
	if met:
		lines.append_array(RunPartyCards.directive_met(gs))
	return lines
