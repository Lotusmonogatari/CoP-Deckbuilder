extends GutTest
## Costed venue activities in the run (2026-11-24): the shrine, the shotengai and the Library. Costs, rewards, daily limits that start
## again tomorrow, the shrine's cumulative gifts, the Library's staff hours and the 50-use bonus, and why an activity is refused.

func before_each() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	GameState.office_location = Offices.DISTRICT
	GameState.calendar = {"week": 2, "phase": "work", "hours": 0}
	GameState.meta["Funds"] = 50000


func after_each() -> void:
	GameState.office_location = Offices.CAPITOL


func _standing(booster_id: String) -> int:
	return int(GameState.booster_standing.get(booster_id, 0))


func _next_day() -> void:
	GameState.calendar = {"week": 2, "phase": "work", "hours": 0}
	GameState.spend_hours(8)   # a workday is 8 hours: the next one begins


func test_cleaning_the_shrine_costs_two_hours_gives_standing_and_is_limited_to_twice_a_day() -> void:
	var before := [_standing("BO20"), _standing("BO19"), _standing("BO15")]
	var done := RunVenues.do_activity(GameState, "VA08")
	assert_true(bool(done["ok"]))
	assert_eq(RunCalendar.work_hours_left(GameState), 38, "two hours spent")
	assert_eq([_standing("BO20"), _standing("BO19"), _standing("BO15")], [before[0] + 2, before[1] + 2, before[2] + 2])
	assert_eq((done["effects"] as Array).size(), 3, "the result says what each organization got")
	assert_true(bool(RunVenues.do_activity(GameState, "VA08")["ok"]), "the second time today")
	assert_false(bool(RunVenues.do_activity(GameState, "VA08")["ok"]), "a third time today is refused")
	assert_eq(RunVenues.activity_refusal(GameState, "VA08"), Text.say("venue.refuse_limit"))
	assert_eq(RunCalendar.work_hours_left(GameState), 36, "the refused one cost nothing")


func test_a_daily_limit_starts_again_the_next_day() -> void:
	RunVenues.do_activity(GameState, "VA10")
	assert_eq(RunVenues.activity_left_today(GameState, "VA10"), 0, "the saisenbako is once a day")
	_next_day()
	assert_eq(RunVenues.activity_left_today(GameState, "VA10"), 1, "tomorrow it is open again")


func test_the_saisenbako_costs_1000_yen_and_refuses_with_too_little_funds() -> void:
	GameState.meta["Funds"] = 999
	assert_eq(RunVenues.activity_refusal(GameState, "VA10"), Text.say("venue.refuse_funds"))
	GameState.meta["Funds"] = 5000
	assert_true(bool(RunVenues.do_activity(GameState, "VA10")["ok"]))
	assert_eq(int(GameState.meta["Funds"]), 4000)
	assert_eq(RunCalendar.work_hours_left(GameState), 40, "it takes no hours")


## The shrine's gifts come from the Venue Milestones tab, so these tests read the rows instead of remembering them: whatever the workbook
## says is at the Nth respect is what the Nth respect must give (Funds, standing, district awareness, an item, and the sentence).
func _shrine_milestones() -> Array:
	var rows: Array = []
	for row: Dictionary in DataDB.venue_milestones:
		if str(row.get("activity_id", "")) == "VA11":
			rows.append(row)
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["count"]) < int(b["count"]))
	return rows


func test_paying_respects_counts_and_gives_each_gift_once_at_its_count() -> void:
	var rows := _shrine_milestones()
	assert_gt(rows.size(), 0, "the shrine has milestones in the workbook")
	var row: Dictionary = rows[0]
	var count := int(row["count"])
	var funds := int(row["funds_delta"]) if row.get("funds_delta") != null else 0
	GameState.meta["Funds"] = 0
	GameState.venue_activity_totals["VA11"] = count - 1
	var reached := RunVenues.do_activity(GameState, "VA11")
	assert_eq((reached["gifts"] as Array).size(), 1, "the respect that reaches a milestone brings its gift")
	assert_eq(str(reached["gifts"][0]["text"]), str(row["result_text"]))
	assert_eq(int(GameState.meta["Funds"]), funds)
	_next_day()
	assert_eq(RunVenues.activity_times_done(GameState, "VA11"), count)
	var next_count := int(rows[1]["count"]) if rows.size() > 1 else count + 2
	if next_count > count + 1:
		assert_eq((RunVenues.do_activity(GameState, "VA11")["gifts"] as Array).size(), 0, "the respect after it gives nothing more")
		assert_eq(RunVenues.activity_times_done(GameState, "VA11"), count + 1)


func test_every_shrine_milestone_gives_exactly_what_the_workbook_says() -> void:
	for row: Dictionary in _shrine_milestones():
		before_each()
		var count := int(row["count"])
		var funds := int(row["funds_delta"]) if row.get("funds_delta") != null else 0
		var district := int(row["district_delta"]) if row.get("district_delta") != null else 0
		var rewards: Array = row["rewards"] if row.get("rewards") is Array else []
		var item_before := {}
		for entry: Dictionary in rewards:
			var target := str(entry["target"])
			if target.begins_with("BO"):
				GameState.booster_standing[target] = 20   # well inside 0 to 100, so no clamp hides the change
			elif target.begins_with("SH"):
				item_before[target] = RunInventory.item_count(GameState, target)
		GameState.meta["Funds"] = 0
		GameState.venue_activity_totals["VA11"] = count - 1
		var aware := int(GameState.awareness["district"])
		var done := RunVenues.do_activity(GameState, "VA11")
		var where := "%s (the %dth respect)" % [row["milestone_id"], count]
		assert_true(bool(done["ok"]), where)
		assert_eq((done["gifts"] as Array).size(), 1, where)
		assert_eq(str(done["gifts"][0]["text"]), str(row["result_text"]), where)
		assert_eq(int(GameState.meta["Funds"]), funds, "%s: Funds" % where)
		if district != 0:
			assert_eq(int(GameState.awareness["district"]), mini(aware + district, RunAwareness.maximum()), "%s: district awareness" % where)
		for entry: Dictionary in rewards:
			var target := str(entry["target"])
			if target.begins_with("BO") and entry.get("delta") != null:
				assert_eq(_standing(target), 20 + int(entry["delta"]), "%s: %s" % [where, target])
			elif target.begins_with("SH"):
				assert_eq(RunInventory.item_count(GameState, target), int(item_before[target]) + 1, "%s: the item %s" % [where, target])


func test_the_shotengai_activities_cost_and_give_what_they_say() -> void:
	var aware := int(GameState.awareness["district"])
	RunVenues.do_activity(GameState, "VA09")   # flyers
	assert_eq(int(GameState.awareness["district"]), aware + 1)
	assert_eq(RunCalendar.work_hours_left(GameState), 38)
	var voters := _standing("BO18")
	var koenkai := _standing("BO03")
	RunVenues.do_activity(GameState, "VA12")   # megaphone
	assert_eq(int(GameState.awareness["district"]), aware + 4)
	assert_eq([_standing("BO18"), _standing("BO03")], [voters - 1, koenkai - 1])
	assert_eq(RunCalendar.work_hours_left(GameState), 35)
	var meal := RunVenues.do_activity(GameState, "VA13")
	assert_true(bool(meal["ok"]))
	assert_eq(int(GameState.meta["Funds"]), 35000, "15,000円 for the meal")
	assert_eq(_standing("BO03"), koenkai - 1 + 3)
	assert_eq(RunVenues.activity_left_today(GameState, "VA13"), 1, "twice a day")


func test_a_nap_gives_energy_for_the_next_stage_and_reading_gives_staff_hours() -> void:
	GameState.office_location = Offices.CAPITOL
	RunVenues.do_activity(GameState, "VA14")
	assert_eq(int(GameState.pending_stage_bonuses.get("ENERGY", 0)), 1, "+1 energy next stage")
	assert_eq(RunStaffDay.staff_activity_hours_today(GameState), 0)
	RunVenues.do_activity(GameState, "VA15")
	assert_eq(RunStaffDay.staff_activity_hours_today(GameState), 1, "+1 work hour for all staff today")
	assert_eq(RunStaffDay.staff_office_hours(GameState), 1, "the staff day reads it")
	_next_day()
	assert_eq(RunStaffDay.staff_activity_hours_today(GameState), 0, "it lasts only today")


func test_reading_gives_a_flat_extra_hour_from_the_51st_use() -> void:
	GameState.office_location = Offices.CAPITOL
	GameState.venue_activity_totals["VA15"] = 49
	RunVenues.do_activity(GameState, "VA15")   # the 50th
	assert_eq(RunStaffDay.staff_activity_hours_today(GameState), 1)
	_next_day()
	RunVenues.do_activity(GameState, "VA15")   # the 51st
	assert_eq(RunStaffDay.staff_activity_hours_today(GameState), 2, "the bonus begins after 50")


func test_an_activity_is_refused_away_from_its_office_in_a_level_and_when_the_week_is_full() -> void:
	assert_eq(RunVenues.activity_refusal(GameState, "VA14"), Text.say("venue.refuse_elsewhere"), "the Library is at the Capitol")
	GameState.office_location = Offices.CAPITOL
	assert_eq(RunVenues.activity_refusal(GameState, "VA08"), Text.say("venue.refuse_elsewhere"), "the shrine is at the District office")
	assert_eq(RunVenues.activity_refusal(GameState, "VA02"), "", "Browse the Shelves is built now (the Codex)")
	GameState.calendar = {"week": 2, "phase": "work", "hours": 40}
	GameState.office_location = Offices.DISTRICT
	assert_eq(RunVenues.activity_refusal(GameState, "VA08"), Text.say("venue.refuse_week_full"))
	GameState.calendar = {"week": 2, "phase": "work", "hours": 39}
	assert_eq(RunVenues.activity_refusal(GameState, "VA08"), Text.say("venue.refuse_hours"), "one hour left, two needed")


func test_the_use_counts_are_part_of_the_save() -> void:
	for field: String in ["venue_activity_log", "venue_activity_totals", "staff_activity_hours"]:
		assert_true(GameState._SAVED_FIELDS.has(field), field + " is saved with the run")


func test_the_speech_coach_lists_training_two_practice_activities_and_three_lessons() -> void:
	GameState.office_location = Offices.CAPITOL
	var names: Array = RunVenues.venue_activities_of(GameState, "VN04").map(func(a: Dictionary) -> String: return str(a["name"]))
	assert_eq(names, ["Rhetoric Training", "Practice your talking points", "Work on your speech timing",
		"Learn to hear a slip coming", "Learn to feel a slip at the edge", str(RunVenues.venue_activity(GameState, "VA56")["name"])])


func test_the_gaffe_lessons_go_in_order_and_once() -> void:
	GameState.office_location = Offices.CAPITOL
	GameState.meta["Funds"] = 200000
	assert_eq(RunVenues.gaffe_sense_tier(GameState), 0)
	assert_eq(RunVenues.activity_refusal(GameState, "VA22"), Text.say("venue.refuse_learn_first"), "lesson 2 needs lesson 1")
	assert_true(bool(RunVenues.do_activity(GameState, "VA21")["ok"]))
	assert_eq(RunVenues.gaffe_sense_tier(GameState), 1)
	assert_eq(RunVenues.activity_refusal(GameState, "VA21"), Text.say("venue.refuse_learned"))
	assert_true(bool(RunVenues.do_activity(GameState, "VA22")["ok"]))
	assert_eq(RunVenues.gaffe_sense_tier(GameState), 2)
	assert_eq(int(GameState.meta["Funds"]), 200000 - 30000 - 60000, "each lesson charged its Funds")


func test_practising_talking_points_costs_an_hour_and_10000_yen_and_adds_to_the_next_stages_gaffe_limit() -> void:
	GameState.office_location = Offices.CAPITOL
	GameState.pending_stage_bonuses = {}
	var done := RunVenues.do_activity(GameState, "VA16")
	assert_true(bool(done["ok"]))
	assert_eq(RunCalendar.work_hours_left(GameState), 39)
	assert_eq(int(GameState.meta["Funds"]), 40000, "10,000円 spent")
	assert_eq(int(GameState.pending_stage_bonuses.get("GAFFE_CAP", 0)), 1, "+1 to the gaffe limit for the next stage")
	assert_eq(done["effects"], [Text.say("venue.effect_gaffe_limit", {"delta": "+1"})])
	assert_false(bool(RunVenues.do_activity(GameState, "VA16")["ok"]), "once a day")


func test_working_on_speech_timing_costs_20000_yen_and_an_hour_and_adds_a_turn_to_the_next_stage() -> void:
	GameState.office_location = Offices.CAPITOL
	GameState.pending_stage_bonuses = {}
	var done := RunVenues.do_activity(GameState, "VA17")
	assert_true(bool(done["ok"]))
	assert_eq(RunCalendar.work_hours_left(GameState), 39)
	assert_eq(int(GameState.meta["Funds"]), 30000, "20,000円 spent")
	assert_eq(int(GameState.pending_stage_bonuses.get("TURNS", 0)), 1, "+1 turn for the next stage")
	assert_eq(done["effects"], [Text.say("venue.effect_turns", {"delta": "+1"})])
	GameState.meta["Funds"] = 19999
	_next_day()
	assert_eq(RunVenues.activity_refusal(GameState, "VA17"), Text.say("venue.refuse_funds"), "too little Funds is refused with the reason")
