extends GutTest
## Coffee and tea for staff (Cameron, 2026-11-16): items dragged into a person's
## box add hours to their day; one item each; used up when the day is confirmed.

func before_each() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.meta["Funds"] = 2000000
	GameState.staff_recruitment_tier = 2
	GameState.calendar["week"] = 9   # past the ramp-up: tasks are delivered
	RunStaffHire.hire_staff(GameState, "SF04")
	RunStaffHire.hire_staff(GameState, "SF15")
	GameState.inventory = {"SH04": 2, "SH15": 1}
	RunStaffDay.staff_ensure_day(GameState)
	_fix_pool()


func test_the_shop_names_the_hours_each_item_adds() -> void:
	assert_eq(RunStaffDay.staff_item_hours(GameState, "SH04"), 1, "coffee")
	assert_eq(RunStaffDay.staff_item_hours(GameState, "SH05"), 1, "tea")
	assert_eq(RunStaffDay.staff_item_hours(GameState, "SH15"), 0, "the Kaiju-sized coffee is an Office item, not a person's")
	assert_eq(RunStaffDay.staff_item_hours(GameState, "SH17"), 0, "and so is the Kaiju-sized tea")
	assert_eq(RunStaffDay.staff_item_hours(GameState, "SH21"), 0, "anything else is not a staff item")


func test_only_held_staff_items_are_offered() -> void:
	var ids: Array = []
	for entry: Dictionary in RunStaffDay.staff_usable_items(GameState):
		ids.append(entry["item_id"])
	assert_eq(ids.size(), 2)
	assert_true(ids.has("SH04") and ids.has("SH15"))


func test_an_item_adds_hours_to_that_persons_day_only() -> void:
	assert_eq(RunStaffDay.staff_day_hours(GameState, "SF04"), 8)
	assert_eq(RunStaffDay.staff_assign_item(GameState, "SH04", "SF04"), "")
	assert_eq(RunStaffDay.staff_day_hours(GameState, "SF04"), 9)
	assert_eq(RunStaffDay.staff_day_hours(GameState, "SF15"), 8)


func test_a_kaiju_sized_item_in_the_office_box_adds_an_hour_for_everyone() -> void:
	assert_eq(RunStaffDay.staff_item_refusal(GameState, "SH15", "SF04"), StaffTasks.REFUSE_ITEM_SLOT, "not for a person")
	assert_eq(RunStaffDay.staff_assign_item(GameState, "SH15", GameState.OFFICE_BOX), "")
	assert_eq(RunStaffDay.staff_day_hours(GameState, "SF04"), 9)
	assert_eq(RunStaffDay.staff_day_hours(GameState, "SF15"), 9)
	RunStaffDay.staff_assign_item(GameState, "SH04", "SF04")
	assert_eq(RunStaffDay.staff_day_hours(GameState, "SF04"), 10, "stacks with a person's coffee")
	assert_eq(RunStaffDay.staff_day_hours(GameState, "SF15"), 9)


func test_the_office_hour_reaches_the_days_evaluation() -> void:
	RunStaffDay.staff_assign_item(GameState, "SH15", GameState.OFFICE_BOX)
	var info := RunStaffDay._staff_day_info(GameState)
	assert_eq(int(info["bonus"]["SF04"]), 1)
	assert_eq(int(info["bonus"]["SF15"]), 1)


func test_a_longer_day_fits_more_tasks() -> void:
	var pool := GameState.staff_day_pool
	GameState.staff_day_pool = [{"uid": "T0", "task_id": "TK06", "target_id": "", "target_name": "", "title": "", "context": ""},
		{"uid": "T1", "task_id": "TK06", "target_id": "", "target_name": "", "title": "", "context": ""},
		{"uid": "T2", "task_id": "TK01", "target_id": "", "target_name": "", "title": "", "context": ""}]
	assert_eq(RunStaffDay.staff_assign(GameState, "T0", "SF04"), "")
	assert_eq(RunStaffDay.staff_assign(GameState, "T1", "SF04"), "")
	assert_eq(RunStaffDay.staff_assign(GameState, "T2", "SF04"), StaffTasks.REFUSE_BLOCKS, "8 hours are used")
	RunStaffDay.staff_assign_item(GameState, "SH15", GameState.OFFICE_BOX)
	RunStaffDay.staff_assign_item(GameState, "SH04", "SF04")
	assert_eq(RunStaffDay.staff_assign(GameState, "T2", "SF04"), "", "two more hours fit now")
	GameState.staff_day_pool = pool


func test_one_item_each_a_second_replaces_the_first() -> void:
	RunStaffDay.staff_assign_item(GameState, "SH04", "SF04")
	assert_eq(RunStaffDay.staff_item_refusal(GameState, "SH04", "SF04"), StaffTasks.REFUSE_ITEM_HAVE, "the same item twice is refused")
	GameState.inventory["SH05"] = 1
	assert_eq(RunStaffDay.staff_assign_item(GameState, "SH05", "SF04"), "", "a different one replaces it")
	assert_eq(GameState.staff_day_items["SF04"], "SH05")


func test_you_cannot_give_more_than_you_hold() -> void:
	assert_eq(RunStaffDay.staff_assign_item(GameState, "SH15", GameState.OFFICE_BOX), "")
	assert_eq(RunStaffDay.staff_item_refusal(GameState, "SH15", GameState.OFFICE_BOX), StaffTasks.REFUSE_ITEM_NONE, "only one of it, so it cannot fill the second place")
	GameState.inventory["SH05"] = 1
	assert_eq(RunStaffDay.staff_assign_item(GameState, "SH05", "SF04"), "")
	assert_eq(RunStaffDay.staff_item_refusal(GameState, "SH05", "SF15"), StaffTasks.REFUSE_ITEM_NONE, "only one tea")
	assert_eq(RunStaffDay.staff_assign_item(GameState, "SH04", "SF15"), "")


func test_taking_an_item_back_costs_nothing() -> void:
	RunStaffDay.staff_assign_item(GameState, "SH04", "SF04")
	RunStaffDay.staff_unassign_item(GameState, "SF04")
	assert_false(GameState.staff_day_items.has("SF04"))
	assert_eq(RunInventory.item_count(GameState, "SH04"), 2)


func test_confirming_uses_the_items_up() -> void:
	RunStaffDay.staff_assign_item(GameState, "SH04", "SF04")
	RunStaffDay.staff_assign_item(GameState, "SH15", GameState.OFFICE_BOX)
	RunStaffDay.staff_assign(GameState, str(GameState.staff_day_pool[0]["uid"]), "SF04")
	assert_eq(RunStaffDay.staff_confirm_day(GameState), "")
	assert_eq(RunInventory.item_count(GameState, "SH04"), 1)
	assert_eq(RunInventory.item_count(GameState, "SH15"), 1, "a Kaiju-sized item has two uses: one is spent")
	assert_eq(RunInventory.item_uses_left(GameState, "SH15"), 1)
	assert_eq(RunStaffDay.staff_assign_item(GameState, "SH04", "SF15"), StaffTasks.REFUSE_LOCKED)


func test_a_long_day_still_counts_as_full_only_at_its_own_length() -> void:
	# Ten hours of work on a ten-hour day is a full day, not an eight-hour overrun.
	var tasks := DataDB.staff_tasks
	var pool := [{"uid": "T0", "task_id": "TK06", "target_id": ""}, {"uid": "T1", "task_id": "TK06", "target_id": ""},
		{"uid": "T2", "task_id": "TK01", "target_id": ""}]
	var members := [{"staff_id": "SF04", "role": "Policy Research Assistant", "tier": 0, "loyalty": 60}]
	var result := StaffTasks.evaluate(pool, tasks, {"SF04": ["T0", "T1", "T2"]}, members,
		{"blocks": 8, "delegated": {}, "full_days": {}, "bonus": {"SF04": 2}})
	assert_eq(int(result["used"]["SF04"]), 10)
	assert_eq(int(result["full_days"]["SF04"]), 1)


func test_the_screen_has_an_items_section_and_the_popup_offers_the_staff() -> void:
	var handlers := {"popup": func(_u: String) -> void: pass, "dropped": func(_u: String, _i: String) -> void: pass,
		"profile": func(_i: String) -> void: pass, "confirm": func() -> void: pass,
		"assign": func(_u: String, _i: String) -> void: pass, "unassign": func(_u: String) -> void: pass,
		"item_dropped": func(_i: String, _s: String) -> void: pass,
		"assign_item": func(_i: String, _s: String) -> void: pass, "unassign_item": func(_s: String) -> void: pass}
	var rows := StaffAssignmentsView.rows(handlers)
	var chips := 0
	for row: Control in rows:
		for chip in row.find_children("Item_*", "TaskChip", true, false):
			chips += 1
	assert_eq(chips, 2, "coffee and the kaiju-sized coffee")
	for row: Control in rows:
		row.free()
	var popup := StaffAssignmentsView.item_popup_rows("SH04", handlers)
	var tiles := 0
	for row: Control in popup:
		tiles += row.find_children("GiveTo_*", "Button", true, false).size()
	assert_eq(tiles, 2)
	for row: Control in popup:
		row.free()


## A fixed day for tests that need particular tasks: eight known tasks (TK17 is time off).
func _fix_pool() -> void:
	var ids := ["TK17", "TK11", "TK10", "TK04", "TK05", "TK14", "TK06", "TK01"]
	var pool: Array = []
	for i in ids.size():
		pool.append(StaffTasks._entry(StaffTasks.task_for(DataDB.staff_tasks, ids[i]), i, {}))
	GameState.staff_day_pool = pool


# --- the day's hours by rank (Cameron, 2026-11-16) -------------------------------

func test_a_persons_day_is_eight_nine_or_ten_hours_by_rank() -> void:
	RunStaffHire.hire_staff(GameState, "SF04")   # hired at Tier 0
	RunStaffDay.staff_ensure_day(GameState)
	assert_eq(RunStaffDay.staff_day_hours(GameState, "SF04"), 8, "Tier 0")
	GameState.staff_loyalty["SF04"] = 60
	assert_eq(RunStaffHire.upgrade_staff_member(GameState, "SF04"), "")
	assert_eq(RunStaffDay.staff_day_hours(GameState, "SF04"), 9, "Tier 1")
	assert_eq(RunStaffHire.upgrade_staff_member(GameState, "SF04"), "")
	assert_eq(RunStaffDay.staff_day_hours(GameState, "SF04"), 10, "Tier 2")


func test_a_person_hired_above_tier_zero_starts_with_the_longer_day() -> void:
	assert_eq(RunStaffHire.hire_staff(GameState, "SF12"), "")   # a media spokesperson who starts at Tier 1
	RunStaffDay.staff_ensure_day(GameState)
	assert_eq(RunStaffDay.staff_day_hours(GameState, "SF12"), 9)


func test_the_rank_hours_stack_with_an_item() -> void:
	RunStaffHire.hire_staff(GameState, "SF04")
	GameState.staff_loyalty["SF04"] = 60
	RunStaffHire.upgrade_staff_member(GameState, "SF04")
	GameState.inventory = {"SH04": 1, "SH15": 1}
	RunStaffDay.staff_ensure_day(GameState)
	RunStaffDay.staff_assign_item(GameState, "SH04", "SF04")
	RunStaffDay.staff_assign_item(GameState, "SH15", GameState.OFFICE_BOX)
	assert_eq(RunStaffDay.staff_day_hours(GameState, "SF04"), 11, "8 + 1 for Tier 1 + 1 for the coffee + 1 for the Kaiju-sized item in the Office box")


func test_a_longer_day_holds_a_longer_plan_and_counts_as_full_only_at_its_length() -> void:
	RunStaffHire.hire_staff(GameState, "SF04")
	GameState.staff_loyalty["SF04"] = 60
	RunStaffHire.upgrade_staff_member(GameState, "SF04")
	var info := RunStaffDay._staff_day_info(GameState)
	assert_eq(int(info["bonus"]["SF04"]), 1)


func test_a_weekend_day_has_no_rank_bonus() -> void:
	RunStaffHire.hire_staff(GameState, "SF04")
	GameState.staff_loyalty["SF04"] = 60
	RunStaffHire.upgrade_staff_member(GameState, "SF04")
	GameState.staff_day_blocks_total = 4   # a weekend day
	assert_eq(RunStaffDay.staff_day_hours(GameState, "SF04"), 4)


func test_a_gift_is_told_as_a_scene_with_the_person_and_the_gift() -> void:
	GameState.start_new_run("PC01")
	var member: Dictionary = DataDB.staff[0]
	GameState.staff_hired = {str(member["role"]): {"staff_id": str(member["staff_id"]), "tier": 0}}
	GameState.staff_gift_notes = []
	GameState.staff_gift_scenes = []
	RunStaffDay._give_gift(GameState, str(member["staff_id"]), "SH04")
	assert_eq(GameState.staff_gift_scenes.size(), 1)
	var scene: Dictionary = GameState.staff_gift_scenes[0]
	assert_eq(scene["staff_id"], str(member["staff_id"]))
	assert_eq(scene["item_id"], "SH04")
	assert_string_contains(str(scene["text"]), str(DataDB.get_shop_item("SH04").get("name", "")), "the words name the gift")
	assert_string_contains(str(scene["text"]), str(member["name"]), "and the person")
	assert_eq(GameState.staff_gift_notes, [scene["text"]])
