extends GutTest
## Library pages that grow with each performance watched (2027-01-02, Cameron): Watch the Performance at the Sapporo Stage while the page's
## person is the one on stage finds the page with its first clip; each later day adds the next one.

const VENUE := "VN05"
const ACTIVITY := "VA20"


func before_each() -> void:
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))


func _pages() -> Array:
	return DataDB.library_documents.filter(func(doc: Dictionary) -> bool: return str(doc.get("unlock", "")) == Codex.PERFORMANCE and not Codex.is_draft(doc))


func _next_day() -> void:
	GameState.calendar = {"week": int(GameState.calendar["week"]) + 1, "phase": WeekCalendar.WORK, "hours": 0}


func _open(doc: Dictionary) -> int:
	return Codex.open_clips(doc, GameState.performances_watched).size()


func test_a_page_opens_one_clip_for_each_day_watched() -> void:
	assert_false(_pages().is_empty())
	for doc: Dictionary in _pages():
		var id := str(doc["doc_id"])
		var who := str(doc["unlock_value"])
		assert_false(GameState.codex_found.has(id), "not in the Library before")
		assert_eq(_open(doc), 0)
		assert_eq(RunCodex.performance_watched(GameState, who), str(doc["title"]), "the page is told when it is found")
		assert_true(GameState.codex_found.has(id))
		assert_eq(_open(doc), 1)
		assert_eq(RunCodex.performance_watched(GameState, who), "", "once a day")
		assert_eq(_open(doc), 1)
		for number in range(2, Codex.clips(doc).size() + 1):
			_next_day()
			assert_eq(RunCodex.performance_watched(GameState, who), Text.say("codex.added_dance", {"title": str(doc["title"]), "number": number}))
			assert_eq(_open(doc), number)
		_next_day()
		assert_eq(RunCodex.performance_watched(GameState, who), "", "nothing is left to add")
		assert_eq(_open(doc), Codex.clips(doc).size())


func test_someone_else_on_stage_opens_nothing() -> void:
	assert_eq(RunCodex.performance_watched(GameState, "VEN04"), "")
	assert_eq(RunCodex.performance_watched(GameState, ""), "")
	for doc: Dictionary in _pages():
		assert_eq(_open(doc), 0)


func test_the_days_watched_are_saved_and_a_new_game_starts_with_none() -> void:
	var doc: Dictionary = _pages()[0]
	RunCodex.performance_watched(GameState, str(doc["unlock_value"]))
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
	assert_eq(_open(doc), 0)
	GameState.load_save(saved)
	assert_eq(_open(doc), 1)
	assert_eq(RunCodex.performance_watched(GameState, str(doc["unlock_value"])), "", "the same day after a reload counts once")
	assert_eq(_open(doc), 1)


func test_watching_at_the_stage_tells_and_opens_the_page_of_the_person_watched() -> void:
	var doc: Dictionary = _pages()[0]
	var who := str(doc["unlock_value"])
	# The first day this person is on stage, and draws of who is watched until it is them (another musician can share the day).
	while not RunVenues.stage_performers(GameState, VENUE).any(func(p: Dictionary) -> bool: return str(p["character_id"]) == who):
		GameState.calendar = {"week": int(GameState.calendar["week"]), "phase": WeekCalendar.WORK, "hours": int(GameState.calendar["hours"]) + 8}
		if int(GameState.calendar["hours"]) >= 40:
			_next_day()
		if int(GameState.calendar["week"]) > 60:
			fail_test("never on stage in the first year")
			return
	for draw in 40:
		var seen := RunVenues._stage_perform(GameState, VENUE, ACTIVITY, draw)
		assert_eq(_open(doc), 1 if GameState.performances_watched.has(who) else 0)
		if str(seen["performer"]) == who:
			assert_string_contains(str(seen["unlocked"]), str(doc["title"]))
			return
		assert_eq(str(seen["unlocked"]).find(str(doc["title"])), -1)
	fail_test("never the one watched")


func test_a_page_with_another_unlock_shows_every_clip() -> void:
	assert_eq(Codex.open_clips({"unlock": "start", "video": "a; b"}, {}), ["a", "b"] as Array[String])
	assert_eq(Codex.open_clips({"unlock": "start", "video": null}, {}), [] as Array[String])
