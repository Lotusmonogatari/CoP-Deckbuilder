extends GutTest
## Local groups in text (2026-12-29, Cameron): "{group:BO06}" names a group from the protagonist's own district, or one from anywhere.

const ROWS := [
	{"organization": "BO06", "name": "Harbor Neighbors", "protagonist": "PC01"},
	{"organization": "BO06", "name": "Lantern Committee", "protagonist": null},
	{"organization": "BO07", "name": "Tuna Circle", "protagonist": "PC04"},
]


func after_each() -> void:
	DataDB.use_protagonist("PC04")


func test_a_district_gets_its_own_groups_and_the_ones_from_anywhere() -> void:
	assert_eq(LocalGroups.names_for(ROWS, "BO06", "PC01"), ["Harbor Neighbors", "Lantern Committee"] as Array[String])
	assert_eq(LocalGroups.names_for(ROWS, "BO06", "PC02"), ["Lantern Committee"] as Array[String])


func test_an_organization_with_no_group_here_keeps_its_national_name() -> void:
	assert_eq(LocalGroups.fill("the {group:BO07} calls", ROWS, {"BO07": "Fisheries Cooperative"}, "PC01", "EV1"), "the Fisheries Cooperative calls")
	assert_eq(LocalGroups.fill("the {group:BO07} calls", ROWS, {"BO07": "Fisheries Cooperative"}, "PC04", "EV1"), "the Tuna Circle calls")


func test_a_chain_starts_at_its_first_event_and_a_loop_ends() -> void:
	var choices := [{"event_id": "A", "commitment": [{"kind": "followup", "event_id": "B"}]}, {"event_id": "B", "commitment": [{"kind": "followup", "event_id": "C"}]},
		{"event_id": "C", "commitment": null}, {"event_id": "X", "commitment": [{"kind": "followup", "event_id": "X"}]}]
	var starts := LocalGroups.chain_starts(choices)
	assert_eq([starts["B"], starts["C"], starts["X"]], ["A", "A", "X"])


func test_every_chip_in_the_game_is_filled_for_every_protagonist() -> void:
	for pid: String in ["PC01", "PC02", "PC03", "PC04"]:
		DataDB.use_protagonist(pid)
		for row: Dictionary in DataDB.events + DataDB.event_choices + DataDB.claims + DataDB.levels:
			for field: String in ["title", "flavor", "choice_text", "result_text", "promise_kept_text", "story", "purpose"]:
				if str(row.get(field, "")).contains(LocalGroups.OPENS):
					fail_test("%s %s still holds a chip for %s" % [row.get("event_id", row.get("claim_id", "")), field, pid])
	pass_test("no chip left")


func test_an_event_its_results_and_its_follow_up_name_the_same_group() -> void:
	for pid: String in ["PC01", "PC02", "PC03", "PC04"]:
		DataDB.use_protagonist(pid)
		var group := DataDB.event_group("EV903", "BO06")
		assert_false(group.is_empty(), pid)
		assert_eq(DataDB.event_group("EV923", "BO06"), group, pid)
		assert_string_contains(str(RunScenes.get_event(GameState, "EV923").get("flavor")), group)
		for choice: Dictionary in EventEngine.choices_for(DataDB.event_choices, "EV903"):
			if str(choice["choice"]) == "B":
				assert_string_contains(str(choice["result_text"]), group)


func test_a_follow_up_names_the_same_place_as_the_event_before_it() -> void:
	DataDB.use_protagonist("PC04")   # Block 3 has several town halls
	var names := PlaceTokens.names_by_type(DataDB.places, "PC04")
	var starts := LocalGroups.chain_starts(DataDB.event_choices)
	var checked := 0
	for index in DataDB.events.size():
		var event: Dictionary = DataDB.events[index]
		var id := str(event.get("event_id", ""))
		var template := str(DataDB._place_templates.get("event_id|%d|flavor" % index, ""))
		if starts.has(id) and template.contains("{place:town_hall}"):
			assert_string_contains(str(event["flavor"]), PlaceTokens.fill("{place:town_hall}", names, "", str(starts[id])))
			checked += 1
	assert_gt(checked, 0, "some follow-up names a town hall")


func test_an_event_that_names_no_group_says_so() -> void:
	assert_eq(DataDB.event_group("EV38", "BO06"), "")
