class_name RunTestStart
extends RefCounted
## Test starts (Cameron, 2026-12-26): begin a run on a later date, with a pretend player's numbers, to try a late part of the game without
## playing three years to reach it. The rows are data/test_starts.json (hand-written). Only test builds offer them (New Game screen);
## `apply` is called right after GameState.start_new_run, so everything it does not set is as on day one.

const FILE := "res://data/test_starts.json"


## True in a test build (the Godot editor or a debug export), never in a build for players.
static func offered() -> bool:
	return OS.is_debug_build()


## The rows, or [] when the file is missing or is not what it should be.
static func rows() -> Array:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE)) if FileAccess.file_exists(FILE) else null
	return (raw as Dictionary).get("starts", []) if raw is Dictionary else []


static func row(start_id: String) -> Dictionary:
	for entry: Variant in rows():
		if str((entry as Dictionary).get("id", "")) == start_id:
			return entry as Dictionary
	return {}


## Moves the run just started to `start`: false (and nothing changed) when the row's date is not a workday after day one.
static func apply(gs: Node, start: Dictionary) -> bool:
	var cfg := RunCalendar.calendar_config(gs)
	var days := WeekCalendar.parse_date(str(start.get("date", ""))) - WeekCalendar.today_number(WeekCalendar.fresh(), cfg)
	if days <= 0 or days % 7 >= int(cfg["work_days"]):
		return false
	# The votes first: each applies its law's effects, and the row's own numbers then have the last word.
	_cast_votes(gs, int(start.get("votes", 0)), days)
	# Then the new Assembly, if an election changed it: laws already voted on keep the count they passed with.
	var seats: Dictionary = start.get("seats", {})
	if DataDB.seat_the_assembly(seats):
		gs.assembly_seats = seats.duplicate()
	else:
		push_error("Test start %s: its seats do not add up to the House" % start.get("id", ""))
	gs.calendar = {"week": days / 7, "phase": WeekCalendar.WORK, "hours": days % 7 * int(cfg["workday_hours"])}
	var week_hours := WeekCalendar.pool_hours(WeekCalendar.WORK, cfg) + WeekCalendar.pool_hours(WeekCalendar.WEEKEND, cfg)
	gs.time_units = days / 7 * week_hours + int(gs.calendar["hours"])
	gs.office_location = str(start.get("office", gs.office_location))
	_set_numbers(gs, start)
	_set_campaign(gs, start)
	_close_the_past(gs)
	return true


static func _set_numbers(gs: Node, start: Dictionary) -> void:
	for name: String in (start.get("meta", {}) as Dictionary).keys():
		gs.meta[name] = int(start["meta"][name])
	gs.xp = int(start.get("pc", gs.xp))
	for kind: String in (start.get("awareness", {}) as Dictionary).keys():
		gs.awareness[kind] = int(start["awareness"][kind])
	var exceptions: Dictionary = start.get("standing_with", {})
	for booster: Dictionary in DataDB.boosters:
		var id := str(booster.get("booster_id", ""))
		gs.booster_standing[id] = int(exceptions.get(id, start.get("standing", 0)))
	for item_id: String in (start.get("items", {}) as Dictionary).keys():
		gs.inventory[item_id] = int(start["items"][item_id])
	var cards: Array = DataDB.cards.duplicate()
	cards.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("tier", 0)) < int(b.get("tier", 0)))
	for card: Dictionary in cards:
		if gs.owned_cards.size() >= int(start.get("cards", 0)):
			break
		if not gs.owned_cards.has(str(card.get("card_id", ""))):
			gs.owned_cards.append(str(card.get("card_id", "")))


static func _set_campaign(gs: Node, start: Dictionary) -> void:
	RunPurchases.open_venue(gs, gs.CAMPAIGN_VENUE)
	gs.campaign_office_opened_on = WeekCalendar.parse_date(str(DataDB.get_rule("campaign_office_open_date", "")))
	gs.campaign_howto_seen = true
	gs.election_strength = float(start.get("strength", 0))
	gs.campaign_fund = int(start.get("fund", 0))
	gs.campaign_capital = int(start.get("capital", 0))
	gs.campaign_van_tier = int(start.get("van", -1))
	for staff_id: String in (start.get("campaign_staff", {}) as Dictionary).keys():
		var staff_row := RunCampaign._campaign_row(gs, staff_id)
		if staff_row.is_empty():
			continue
		var member := CampaignStaff.hire(staff_row)
		for step in int(start["campaign_staff"][staff_id]):
			member = CampaignStaff.upgraded(member, staff_row)
		gs.campaign_staff_hired.append(member)
		gs.campaign_staff_weeks[staff_id] = 0
		if str(staff_row.get("available", "")) == CampaignStaff.AVAILABLE_CHAIN:
			gs.campaign_staff_unlocked.append(staff_id)


## The first `count` bills the player's party takes a side on, each voted on the party's way, spread evenly over the days played.
static func _cast_votes(gs: Node, count: int, days: int) -> void:
	var own_party := RunParties.own_party_id(gs)
	var cast := 0
	for bill_id: String in DataDB.floor_votes.keys():
		if cast >= count:
			return
		var source: Dictionary = DataDB.floor_votes[bill_id]
		var side := str(PartyAlignment._position_of(source, own_party).get("disposition", PartyAlignment.NEUTRAL))
		if side == PartyAlignment.NEUTRAL or RunExtremes.is_motion(bill_id):
			continue
		var bill := BattleSetup.enriched_floor_vote(source)
		var vote := FloorVoteEngine.new()
		if not vote.setup({"bill": bill, "player_party": str(DataDB.player.get("party", "")), "meta": RunParties.effective_meta(gs),
				"booster_standing": gs.booster_standing, "triggers": DataDB.vote_influence_triggers,
				"default_threshold": Levers.whole("vote_influence_default_threshold"), "default_resistance": Levers.whole("vote_swing_resistance_default"),
				"supermajority_percent": Levers.whole("supermajority_percent_of_house"), "assist": {}}):
			continue
		var choice := "Yes" if side == PartyAlignment.SUPPORTIVE else "No"
		RunParties.record_floor_vote(gs, bill, vote.choose(choice), choice)
		cast += 1
		if not gs.statute_book.is_empty():
			gs.statute_book.back()["enacted_day"] = int(gs.statute_book.back().get("enacted_day", 0)) + days * cast / (count + 1)


## What the skipped years would have settled: dated events before today and the scenes that follow the laws voted on are done, and only
## today's phase banner is still to come.
static func _close_the_past(gs: Node) -> void:
	var today := RunCampaign.campaign_today(gs)
	for event: Dictionary in DataDB.events:
		if str(event.get("trigger", "")) != "Dated":
			continue
		var when := WeekCalendar.parse_date(str(event.get("on_date", "")))
		if when >= 0 and when < today and not gs.dated_events_done.has(str(event.get("event_id", ""))):
			gs.dated_events_done.append(str(event.get("event_id", "")))
	# The scenes whose window closed (they would show as missed decisions), then those that follow a law.
	var behind := DecisionScenes.lapsed(RunScenes.scenes(gs), gs.decision_log, today)
	behind.append_array(DecisionScenes.due_follow_ups(RunScenes.scenes(gs), gs.decision_log, today, RunCampaign.challenge_outcomes(gs), RunStance.law_facts(gs)))
	for scene: Dictionary in behind:
		gs.decision_log[str(scene.get("scene_id", ""))] = {"day": today, "choice": gs.WHIP_SKIPPED_LETTER}
	# An election already behind the start was held and won, or the Office would hold it now.
	for cycle: Dictionary in ElectionCycle.normalized(DataDB.election_cycles):
		if int(cycle["day"]) < today:
			gs.selection_results.append({"cycle_id": cycle["id"], "outcome": Selection.SMD})
			gs.election_results.append({"cycle_id": cycle["id"], "kind": "seated", "seated": true})
	var info: Dictionary = gs.election_phase()
	if str(info["phase"]) == ElectionCycle.CAMPAIGN:
		RunCampaign.campaign_banner_shown(gs, "%s:%s" % [info["cycle_id"], ElectionCycle.ANNOUNCEMENT])
