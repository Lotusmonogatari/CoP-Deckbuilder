extends GutTest
## Laws and topics at home that move a country's bar (2026-12-26, Cameron): a law may move several, a home topic moves its bars once a game.

var _saved: Dictionary = {}


func before_each() -> void:
	_saved = GameState.to_save()
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))


func after_each() -> void:
	GameState.load_save(_saved)


## The first live home level, or city level, with a room that moves a bar: { "level", "stage" }.
func _level_that_moves(at_home: bool) -> Dictionary:
	for row: Dictionary in DataDB.levels:
		if row.get("topic") == null or RunBars.is_home_topic(row) != at_home or Offices.is_abroad(row.get("location")) == at_home:
			continue
		var level := BattleSetup.expand_level(row)
		for stage: Dictionary in level["stages"]:
			if not AlignmentBars.stage_effects(stage, "Support").is_empty():
				return {"level": level, "stage": stage}
	return {}


func _win(found: Dictionary, side: String) -> Dictionary:
	GameState.level_runner = LevelRunner.new(found["level"])
	GameState.bill_stance = {"bill_id": str(found["level"]["topic"]), "lean": side}
	return RunBars.on_stage_won(GameState, found["stage"])


func test_a_home_topic_moves_its_bars_once_a_game() -> void:
	var found := _level_that_moves(true)
	assert_false(found.is_empty(), "the workbook has a home topic that moves a bar")
	var wanted := AlignmentBars.stage_effects(found["stage"], "Support")
	assert_eq(RunBars.level_effects(GameState, found["level"], "Support"), wanted)
	assert_eq(_win(found, "Support"), wanted)
	var written: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
	assert_eq(GameState.bar_rooms_counted.size(), 0, "a new game starts afresh")
	GameState.load_save(written)
	assert_eq(_win(found, "Oppose"), {}, "neither side counts again, after a save too")
	assert_eq(RunBars.level_effects(GameState, found["level"], "Oppose"), {})
	var bar_id: String = wanted.keys()[0]
	assert_has(InternationalModel.briefing_lines(found["level"]), Text.say("briefing.bar_counted", {"bar": str(AlignmentBars.find(DataDB.bars, bar_id)["name"])}))


func test_a_city_level_moves_its_bar_every_time() -> void:
	var found := _level_that_moves(false)
	var first := _win(found, "Support")
	assert_false(first.is_empty())
	assert_eq(_win(found, "Support"), first)


func test_the_levels_at_the_extremes_are_not_home_topics() -> void:
	for row: Dictionary in DataDB.bar_extremes:
		assert_false(RunBars.is_home_topic({"topic": row["topic_id"], "location": Offices.EITHER}), str(row["topic_id"]))


func test_a_law_that_moves_two_countries_shows_both_and_moves_both() -> void:
	var seen := 0
	for row: Dictionary in DataDB.law_effects:
		var changes: Array = row["bar_effects"] if row.get("bar_effects") is Array else []
		if changes.size() < 2 or str(row["outcome"]) != "Passed":
			continue
		seen += 1
		var shown := StatuteBook.effect_chips(DataDB.law_effects, str(row["bill_id"]), true, StatuteBook.ONCE)
		var briefed: Array[Dictionary] = []
		for level: Dictionary in DataDB.levels:
			if str(DataDB.get_floor_vote(str(level["level_id"])).get("bill_id", "")) == str(row["bill_id"]):
				briefed = InternationalModel.briefing_countries(BattleSetup.expand_level(level))
				break
		for change: Dictionary in changes:
			assert_has(shown, {"id": str(change["target"]), "delta": int(change["delta"])}, "the vote's result")
			if not briefed.is_empty():   # an emergency motion has no level of its own
				var entry: Array = briefed.filter(func(country: Dictionary) -> bool: return country["id"] == change["target"])
				assert_eq(entry.size(), 1, "%s: the briefing" % row["bill_id"])
				assert_has(entry[0]["values"], [Text.say("extreme.if_passed"), int(change["delta"])])
		GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
		RunStance._apply_law_effect_rows(GameState, [row])
		for change: Dictionary in changes:
			var bar := AlignmentBars.find(DataDB.bars, str(change["target"]))
			assert_eq(RunBars.value_of(GameState, str(change["target"])), AlignmentBars.start_of(bar) + int(change["delta"]), str(row["law_id"]))
	assert_gt(seen, 0)


## A bar moves at the vote; an "Each level" row would move it after every level.
func test_every_law_that_moves_a_bar_does_it_once() -> void:
	for row: Dictionary in DataDB.law_effects:
		if row.get("bar_effects") is Array:
			assert_eq(StatuteBook.timing_of(row), StatuteBook.ONCE, str(row["law_id"]))


## An emergency motion turns back every country the law it ends had moved.
func test_a_motion_turns_back_each_country() -> void:
	for extreme: Dictionary in DataDB.bar_extremes:
		var back := {}
		for change: Dictionary in StatuteBook.bar_effects(DataDB.law_effects, str(extreme["overturn_bill_id"]), true):
			back[change["target"]] = int(change["delta"])
		for change: Dictionary in StatuteBook.bar_effects(DataDB.law_effects, str(extreme["bill_id"]), true):
			assert_eq(signi(int(back.get(change["target"], 0))), -signi(int(change["delta"])), "%s %s" % [extreme["bill_id"], change["target"]])
