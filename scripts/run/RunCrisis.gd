class_name RunCrisis
extends RefCounted
## The crisis triggers on the run: the Town Hall, the Steering Committee and the funding freeze, and the special levels they put on the calendar.
## Moved out of GameState.gd on 2026-12-23 (core step of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## Every function takes `gs`, the GameState autoload, which still owns the run's fields and the saved-field list.


## The three crisis triggers (Funding Freeze, Town Hall, Steering Committee),
## checked whenever the values they watch can have moved: after a stage, and
## (Cameron, 2026-10-31) straight after Office time, an event, a kept promise
## or the week's end, so a line crossed outside a stage starts its freeze or
## countdown at once. Each check only acts on an edge, so repeats are harmless.
static func check_crisis_triggers(gs: Node) -> void:
	_check_funding_freeze(gs)
	_check_town_hall(gs)
	_check_steering_committee(gs)
	RunPartyCards.check_opinions(gs)   # not a crisis: a party's opinion may have earned its card, or put one to rest (2027-01-01)


## Funding freeze inserts nothing, so both edges always fire — there is no
## "nowhere to put it" case the way there is for a forced-in stage.
static func _check_funding_freeze(gs: Node) -> void:
	var frozen := MetaRules.funding_frozen(RunParties.party_support_effective(gs), DataDB.balance)
	if frozen and not gs.funding_frozen_active:
		gs.funding_frozen_active = true
		gs.pending_trigger_alerts.append({"kind": "funding_freeze", "edge": "entered"})
	elif not frozen and gs.funding_frozen_active:
		gs.funding_frozen_active = false
		gs.pending_trigger_alerts.append({"kind": "funding_freeze", "edge": "left"})


## Starts the Town Hall countdown the moment Constituency support first
## crosses its threshold (2026-10-18, Cameron: it used to insert a Town Hall
## into the level being played). The special level appears Special Level Delay
## units of the game clock later (due_special_levels()). Says nothing further
## until support has climbed back out again -- losing the Town Hall while
## support is still low must not immediately start a second countdown
## (Cameron, 2026-09-25).
static func _check_town_hall(gs: Node) -> void:
	var jiban := int(gs.meta.get("Constituency support", 0))
	var triggered := MetaRules.town_hall_triggered(jiban, DataDB.balance)
	if triggered and not gs.town_hall_active:
		gs.town_hall_active = true
		_arm_special(gs, SpecialLevels.TOWN_HALL)
		gs.pending_trigger_alerts.append({"kind": "town_hall", "edge": "entered", "count": jiban})
	elif not triggered and gs.town_hall_active:
		gs.town_hall_active = false
		_cancel_special(gs, SpecialLevels.TOWN_HALL)
		gs.pending_trigger_alerts.append({"kind": "town_hall", "edge": "left"})


## Same shape, for the Party Steering Committee Check-In, started when party
## support falls below its own threshold.
static func _check_steering_committee(gs: Node) -> void:
	var party_support: int = RunParties.party_support_effective(gs)
	var triggered := MetaRules.steering_committee_triggered(party_support, DataDB.balance)
	if triggered and not gs.steering_committee_active:
		gs.steering_committee_active = true
		_arm_special(gs, SpecialLevels.STEERING_COMMITTEE)
		gs.pending_trigger_alerts.append({"kind": "steering_committee", "edge": "entered", "count": party_support})
	elif not triggered and gs.steering_committee_active:
		gs.steering_committee_active = false
		_cancel_special(gs, SpecialLevels.STEERING_COMMITTEE)
		gs.pending_trigger_alerts.append({"kind": "steering_committee", "edge": "left"})


## Begins a special level's countdown on the game clock, unless one is
## already running or waiting.
static func _arm_special(gs: Node, trigger: String) -> void:
	if not gs.special_levels.has(trigger):
		gs.special_levels[trigger] = {"armed_at": gs.time_units}


## The meter that queued a special level has climbed back out (2026-11-19,
## Cameron): the level is no longer needed, so a countdown still running, or a
## level already due, is dropped and the Office does not force it in. The
## player has been told ("... has recovered"). If the crisis crosses in again
## it starts a fresh countdown. A level the player is already playing is
## untouched: its own end clears it. Nothing is forced when nothing is due.
static func _cancel_special(gs: Node, trigger: String) -> void:
	gs.special_levels.erase(trigger)
	if due_special_levels(gs).is_empty():
		gs.special_forced = false


## The special levels whose countdown has run out, in the order they come due.
static func due_special_levels(gs: Node) -> Array[String]:
	return SpecialLevels.due(gs.special_levels, gs.time_units,
		Levers.whole("special_level_delay"))


## The due special level rows, for the top of the level list.
static func due_special_level_rows(gs: Node) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for trigger: String in due_special_levels(gs):
		var level := SpecialLevels.level_for(trigger, DataDB.levels)
		# A crisis level waits at its own office (two offices, 2026-11-20): it is neither listed nor forced
		# until the player is there, and it never moves them.
		if not level.is_empty() and RunOffices.level_at_this_office(gs, level):
			rows.append(level)
	return rows


## If an ordinary level just ended with a special level due, the one to start
## now (and forget the order); {} otherwise. The Office calls this when it opens.
static func take_forced_special(gs: Node) -> Dictionary:
	if not gs.special_forced:
		return {}
	var rows := due_special_level_rows(gs)
	if rows.is_empty():
		return {}   # still waiting at the other office: the order stays until the player arrives there
	gs.special_forced = false
	return rows[0]
