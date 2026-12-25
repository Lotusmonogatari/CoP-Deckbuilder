extends GutTest
## Every row of the Bar Extremes tab, played through with its own content (2026-12-25, Cameron): the folder, taking it up, the law, the bar's
## way back, the announcement, the whip, the vote that ends the law. test_bar_extremes.gd holds the rules, on a made-up country.


func after_all() -> void:
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))


func _to(bar: String, value: int) -> void:
	RunBars.move(GameState, bar, value - RunBars.value_of(GameState, bar), RunBars.WHY_TOPIC)


func _make_law(bill_id: String) -> void:
	var bill := DataDB.get_bill(bill_id)
	GameState.statute_book.append(StatuteBook.entry(bill, {"passed": true, "totals": {}}, "Yes", "", 0))
	RunExtremes.on_law_decided(GameState, bill_id, true)


## The scene that follows `scene_id` and holds `column`.
func _next(scene_id: String, column: String) -> Dictionary:
	for scene: Dictionary in DataDB.decision_scenes:
		if str(scene.get("follows", "")) == scene_id and scene.get(column) != null:
			return scene
	return {}


func test_every_extreme_can_be_played_from_folder_to_motion() -> void:
	var rows := RunExtremes.rows()
	assert_eq(rows.size(), DataDB.bar_extremes.size(), "every extreme is in the game")
	for row: Dictionary in rows:
		var name := BarExtremes.key_of(row)
		var bar := str(row["bar_id"])
		GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
		GameState.office_location = Offices.CAPITOL
		var band := RunExtremes.band_of(row)
		_to(bar, int(band["max"]) if int(band["max"]) < int(row["overturned_at"]) else int(band["min"]))
		assert_eq(RunExtremes.due_event(GameState), str(row["folder_event_id"]), "%s: its folder comes" % name)
		RunEvents.apply_event_choice(GameState, str(row["folder_event_id"]), "A")
		for level_id: String in RunExtremes.levels_of(row):
			assert_has(GameState.discovered_levels, level_id, "%s: taking it up opens %s" % [name, level_id])
		_make_law(str(row["bill_id"]))
		assert_true(BarExtremes.in_force(row, GameState.statute_book), "%s: the law stands" % name)
		_to(bar, int(row["overturned_at"]))
		var announcement := str(row["overturn_event_id"])
		assert_eq(RunExtremes.due_event(GameState), announcement, "%s: the motion is announced" % name)
		RunEvents.apply_event_choice(GameState, announcement, "A")
		var whip := _next(str(RunScenes.decision_scene_of(GameState, announcement)["scene_id"]), "whip_bill")
		var vote := _next(str(whip.get("scene_id", "")), "vote_bill")
		assert_eq(str(whip.get("whip_bill", "")), str(row["overturn_bill_id"]), "%s: the whip asks about it" % name)
		assert_eq(str(vote.get("vote_bill", "")), str(row["overturn_bill_id"]), "%s: and the Assembly votes on it" % name)
		_make_law(str(row["overturn_bill_id"]))
		assert_false(BarExtremes.in_force(row, GameState.statute_book), "%s: the law has ended" % name)
