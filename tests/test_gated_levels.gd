extends GutTest
## Gating half of the bill levels behind events and hosting (2026-10-23).

var _discovered_before: Array = []
var _calendar_before: Dictionary = {}
var _inventory_before: Dictionary = {}
var _units_before := 0


func before_each() -> void:
	_discovered_before = GameState.discovered_levels.duplicate()
	_calendar_before = GameState.calendar.duplicate()
	_inventory_before = GameState.inventory.duplicate()
	_units_before = GameState.time_units
	GameState.discovered_levels = []
	GameState.calendar = WeekCalendar.fresh()


func after_each() -> void:
	GameState.discovered_levels.assign(_discovered_before)
	GameState.calendar = _calendar_before
	GameState.inventory = _inventory_before
	GameState.time_units = _units_before


const TIER_ZERO_GATED_ON_PURPOSE := ["LV127"]


func _bill_levels_by_tier() -> Dictionary:
	var by_tier := {}
	# The laws of a bar's extremes are opened by their folder, so they are not part of the half (2026-12-25).
	var of_extremes := DataDB.bar_extremes.map(func(row: Dictionary) -> String: return str(row["bill_id"]))
	for level: Dictionary in DataDB.levels:
		var has_bill := false
		for slot in range(1, 11):
			var cell := str(level.get("stage_%d" % slot, ""))
			if cell.begins_with("BI") and not of_extremes.has(cell):
				has_bill = true
		if has_bill:
			var tier := int(level.get("tier", 0))
			if not by_tier.has(tier):
				by_tier[tier] = []
			by_tier[tier].append(level)
	return by_tier


func test_half_of_each_tiers_bill_levels_are_gated() -> void:
	var by_tier := _bill_levels_by_tier()
	for tier: int in by_tier.keys():
		var all: Array = by_tier[tier]
		var gated := 0
		for level: Dictionary in all:
			if str(level.get("needs_discovery", "")) == "Yes":
				gated += 1
		# Tier 0 is shown in full (Cameron, 2026-10-23); the other tiers gate half.
		# Cameron kept LV127 (BI55) gated on purpose (2026-12-15), so it is the one allowed tier 0 exception.
		var expected := TIER_ZERO_GATED_ON_PURPOSE.size() if tier == 0 else all.size() / 2
		assert_eq(gated, expected, "tier %d gates %d of %d" % [tier, expected, all.size()])


func test_every_gated_level_can_be_reached() -> void:
	var by_event := {}
	for row: Dictionary in DataDB.event_choices:
		if row.get("unlocks_level") != null:
			by_event[str(row["unlocks_level"])] = true
	for scene: Dictionary in DataDB.decision_scenes:   # an invitation or a folder opens several (Activates unlock:LVxx)
		for entry: Dictionary in DecisionScenes.parse_activates(scene.get("activates")):
			if str(entry["kind"]) == DecisionScenes.KIND_UNLOCK:
				by_event[str(entry["id"])] = true
	for level: Dictionary in DataDB.levels:
		if str(level.get("needs_discovery", "")) != "Yes":
			continue
		var id := str(level["level_id"])
		var hosted: Variant = level.get("host_org")
		assert_true(by_event.has(id) or (hosted != null and str(hosted) != ""), "%s has a way in" % id)


func test_hosting_reveals_one_hidden_level_at_a_time() -> void:
	var first := RunInventory.reveal_by_hosting(GameState, "BO05")
	var second := RunInventory.reveal_by_hosting(GameState, "BO05")
	assert_ne(first, "")
	assert_ne(second, "")
	assert_ne(first, second)
	assert_eq(RunInventory.reveal_by_hosting(GameState, "BO05"), "", "nothing left to reveal for BO05")
	assert_eq(RunInventory.reveal_by_hosting(GameState, "BO08"), "", "an organization with none")


func _host_to_the_end(item_id: String, org: String) -> Dictionary:
	GameState.inventory[item_id] = 1
	# The dinner is the Capitol's and the walking tour the District's (Hosted Events' Location, 2026-11-21).
	GameState.office_location = Offices.CAPITOL if item_id == "SH19" else Offices.DISTRICT
	var started := RunInventory.use_item_in_office(GameState, item_id, org)
	assert_true(started["ok"])
	for step in [1, 2, 3]:
		var picks: Array = []
		var hosted_id := str(GameState.hosted_session["hosted_id"])
		for slot: String in HostedEvent.slots_for(DataDB.event_options, hosted_id, step):
			picks.append(str(RunHosted.options(GameState, step, slot)[0]["option_id"]))
		RunHosted.record_step(GameState, step, picks)
	return RunHosted.finish(GameState)


func test_the_dinner_takes_four_hours_and_can_reveal_a_bill() -> void:
	var result := _host_to_the_end("SH19", "BO16")
	assert_eq(int(GameState.calendar["hours"]), 4)
	assert_ne(str(result["revealed"]), "")
	assert_eq(GameState.discovered_levels.size(), 1)


func test_a_gathering_is_refused_when_the_week_is_full() -> void:
	GameState.calendar = {"week": 0, "phase": "work", "hours": 40}
	GameState.inventory["SH20"] = 1
	GameState.office_location = Offices.DISTRICT   # the walking tour is the District's (2026-11-21)
	assert_false(RunInventory.use_item_in_office(GameState, "SH20", "BO07")["ok"])
	assert_eq(int(GameState.inventory["SH20"]), 1, "nothing used")


func test_a_gathering_must_fit_the_weekend_hours_left() -> void:
	GameState.calendar = {"week": 0, "phase": "weekend", "hours": 6}
	GameState.inventory["SH20"] = 1
	GameState.office_location = Offices.DISTRICT   # the walking tour is the District's (2026-11-21)
	assert_false(RunInventory.use_item_in_office(GameState, "SH20", "BO07")["ok"])
	GameState.calendar = {"week": 0, "phase": "weekend", "hours": 4}
	assert_true(RunInventory.use_item_in_office(GameState, "SH20", "BO07")["ok"])
	GameState.hosted_session = {}


func test_the_new_short_levels_fit_a_weekend_day() -> void:
	for level_id: String in ["LV88", "LV89", "LV90", "LV91", "LV92", "LV93"]:
		var level := DataDB.get_level(level_id)
		assert_eq(str(level["weekend_ok"]), "Yes", level_id)
		assert_lte(RunCalendar.level_hours(GameState, level), 4, level_id)


func test_every_festival_variant_seats_ten_distinct_constituents() -> void:
	for level_id: String in ["LV87", "LV92", "LV93"]:
		var expanded := BattleSetup.expand_level(DataDB.get_level(level_id))
		var visitors: Array = ((expanded["stages"] as Array)[0] as Dictionary).get("visitors", [])
		assert_eq(visitors.size(), 10, level_id)
		var seen := {}
		for visitor: Dictionary in visitors:
			seen[str(visitor["visitor_id"])] = true
			assert_false((visitor.get("question", {}) as Dictionary).is_empty())
		assert_eq(seen.size(), 10, level_id)
