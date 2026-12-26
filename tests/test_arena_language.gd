extends GutTest
## Arena, meeting, gauntlet and expedition (2026-12-26, Cameron): what is counted as which, the words that change abroad, and what a line
## written for a crowd becomes in a small room.

func test_a_crowd_line_becomes_a_private_one() -> void:
	var rows := [{"public": "Look at this crowd!", "private": "Look at me!"}, {"public": "arena", "private": "room"}]
	assert_eq(PrivateWording.fit("Look at this crowd! The arena is full.", rows), "Look at me! The room is full.")
	assert_eq(PrivateWording.fit("Arena or not.", rows), "Room or not.")
	assert_eq(PrivateWording.fit("Nothing to change.", rows), "Nothing to change.")


func test_only_a_listed_stage_type_is_private() -> void:
	assert_true(PrivateWording.is_private({"stage_type": "Lobbyist Meeting"}, "Whip Meeting;Lobbyist Meeting"))
	assert_false(PrivateWording.is_private({"stage_type": "Town Hall"}, "Whip Meeting;Lobbyist Meeting"))
	assert_false(PrivateWording.is_private({"stage_type": null}, "Whip Meeting"))


func test_every_listed_type_exists() -> void:
	var known := {}
	for stage: Dictionary in DataDB.stages:
		known[str(stage.get("stage_type"))] = true
	var types := str(DataDB.get_rule("private_room_types", "")).split(";", false)
	assert_gt(types.size(), 0)
	for type: String in types:
		assert_true(known.has(type), type)


## No line an opponent can say in a small room still names the arena or this crowd.
func test_no_opponent_speaks_of_a_crowd_in_a_small_room() -> void:
	var types := str(DataDB.get_rule("private_room_types", ""))
	var left := RegEx.create_from_string("(?i)\\b(arenas?|(this|that|whole) crowd|back row)\\b")
	for row: Dictionary in DataDB.opponent_cues:
		var ids: Array = row.get("stage_ids") if row.get("stage_ids") is Array else []
		if not ids.is_empty() and not ids.any(func(id: Variant) -> bool: return PrivateWording.is_private(DataDB.get_stage(str(id)), types)):
			continue
		for n: int in range(1, 6):
			var line := PrivateWording.fit(str(row.get("cue_%d" % n, "")), DataDB.private_wordings)
			if left.search(line) != null and not line.contains("discreet back row"):
				fail_test("%s: %s" % [row.get("cue_id"), line])
	pass_test("read")


func test_meetings_are_not_counted_as_arenas() -> void:
	var stops := LevelBriefing.stops_of([{"kind": LevelBriefing.KIND_CONVERSATION}, {"kind": LevelBriefing.KIND_DEBATE},
		{"kind": LevelBriefing.KIND_VISIT}, {"kind": LevelBriefing.KIND_DEBATE}, {"kind": LevelBriefing.KIND_VOTE}])
	assert_eq(stops, {"arenas": 2, "meetings": 2, "votes": 1})
	assert_eq(LevelBriefingView.stops_line({"arenas": 0, "meetings": 1, "votes": 0}), Text.say("briefing.count_meetings", {"count": 1}))


func test_a_level_that_opens_with_a_meeting_says_so() -> void:
	for level: Dictionary in DataDB.levels:
		var whole := BattleSetup.expand_level(level)
		var stages: Array = whole.get("stages", [])
		if not stages.is_empty():
			var opens := bool(LevelBriefing.build(whole, "", DataDB.balance_base, {}).get("opens_with_arena"))
			assert_eq(opens, str((stages[0] as Dictionary).get("mode", "")) == "Combat", str(level.get("level_id")))


func test_a_gauntlet_abroad_is_an_expedition() -> void:
	var words := Phrase.new({"a": "Pick a gauntlet. Gauntlets wait.", "home.a": "Gauntlets cleared",
		"grammar.abroad_words": "a gauntlet=an expedition;Gauntlet=Expedition;gauntlet=expedition", "grammar.abroad_keep": "home.*"})
	assert_eq(words.say("a"), "Pick a gauntlet. Gauntlets wait.")
	words.is_abroad = func() -> bool: return true
	assert_eq(words.say("a"), "Pick an expedition. Expeditions wait.")
	assert_eq(words.say("home.a"), "Gauntlets cleared", "a line about home keeps its words")
