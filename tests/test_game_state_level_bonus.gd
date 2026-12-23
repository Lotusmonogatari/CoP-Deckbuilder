extends GutTest
## RunLevel._apply_level_bonus_win()'s booster loop: every booster in
## data/boosters.json gets a chance at its own win_delta_boNN column, not a
## hardcoded 16 (2026-09-27 simplification — see
## design/proposals/code_simplification_plan.md, item B2). GameState is an
## autoload, so these tests put it back the way they found it.

var _standing_before: Dictionary = {}
var _change_before: Dictionary = {}
var _boosters_before: Array = []


var _links_before: Array = []


func before_each() -> void:
	# Standing Links would move other organizations alongside the one under test.
	_links_before = DataDB.standing_links
	DataDB.standing_links = []
	_standing_before = GameState.booster_standing.duplicate(true)
	_change_before = GameState.last_booster_change.duplicate(true)
	_boosters_before = DataDB.boosters.duplicate(true)


func after_each() -> void:
	DataDB.standing_links = _links_before
	GameState.booster_standing = _standing_before.duplicate(true)
	GameState.last_booster_change = _change_before.duplicate(true)
	DataDB.boosters = _boosters_before.duplicate(true)


## A booster past the old hardcoded range(1, 17) — the actual point of this
## simplification (B2). Proves the loop reaches whatever DataDB.boosters
## holds, not a number baked into GameState.gd. BO99 rather than BO17:
## BO17/BO18 are real boosters since the 2026-09-26 pull (Member of
## Parliament / Constituency Voters), and appending a second, fake "BO17"
## alongside the real one made the loop apply this test's own win_delta_bo17
## twice — once per row sharing that ID.
func test_a_booster_past_the_old_hardcoded_sixteen_still_gets_its_column() -> void:
	DataDB.boosters.append({"booster_id": "BO99", "name_en": "Test Booster"})
	GameState.booster_standing["BO99"] = 50
	RunLevel._apply_level_bonus_win(GameState, {"win_delta_bo99": {"min": 4, "max": 4}})
	assert_eq(int(GameState.booster_standing["BO99"]), 54)


## A flat delta (not a range) for every real booster moves every real
## booster — proves the loop reaches all of DataDB.boosters, not a fixed
## count baked into the function.
func test_every_real_booster_gets_its_own_column_read() -> void:
	var level := {}
	for booster: Dictionary in DataDB.boosters:
		var booster_id := str(booster.get("booster_id", ""))
		level["win_delta_" + booster_id.to_lower()] = {"min": 3, "max": 3}
		GameState.booster_standing[booster_id] = 50

	RunLevel._apply_level_bonus_win(GameState, level)

	for booster: Dictionary in DataDB.boosters:
		var booster_id := str(booster.get("booster_id", ""))
		assert_eq(int(GameState.booster_standing[booster_id]), 53,
			"%s should have moved" % booster_id)


## A level that names no win_delta_bo* columns moves nothing — the loop
## reads real data, it does not invent a reward.
func test_a_level_with_no_booster_columns_moves_nothing() -> void:
	for booster: Dictionary in DataDB.boosters:
		GameState.booster_standing[str(booster.get("booster_id", ""))] = 50

	RunLevel._apply_level_bonus_win(GameState, {})

	for booster: Dictionary in DataDB.boosters:
		assert_eq(int(GameState.booster_standing[str(booster.get("booster_id", ""))]), 50)


## The workbook's Win ΔBO17 to BO32 columns (2026-10-23) reach the real
## levels: LV31's draft values move the two Ainu organizations, and a level
## with none of them leaves the rest alone.
func test_real_levels_carry_columns_for_the_newer_organizations() -> void:
	var lv31: Dictionary = DataDB.get_level("LV31")
	assert_true(lv31.has("win_delta_bo28"), "LV31 should carry a BO28 column")
	assert_eq(int((lv31["win_delta_bo28"] as Dictionary).get("max", 0)), 1)
	# Every newer-organization cell the workbook fills reads as a range, and a
	# blank one as nothing (which levels carry which is the workbook's, never
	# typed here: 2026-10-31).
	var filled := 0
	for level: Dictionary in DataDB.levels:
		for key: String in level.keys():
			if not (key.begins_with("win_delta_bo") and int(key.substr(12)) >= 17):
				continue
			var cell: Variant = level[key]
			assert_true(cell == null or cell is Dictionary, "%s %s is a range or blank" % [level.get("level_id"), key])
			if cell is Dictionary and int((cell as Dictionary).get("max", 0)) > 0:
				filled += 1
	assert_gt(filled, 0, "some level rewards a newer organization")
