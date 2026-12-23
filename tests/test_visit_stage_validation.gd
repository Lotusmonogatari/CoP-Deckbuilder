extends GutTest
## A level that uses the member-visit pair draws its colleagues from its own
## Visit Members column; the data check must follow that, not the opponent pool.

var _levels_before: Array = []
var _errors_before: PackedStringArray = []
var _warnings_before: PackedStringArray = []


func before_each() -> void:
	DataDB.ensure_heavy()
	_levels_before = DataDB.levels.duplicate(true)
	_errors_before = DataDB.errors.duplicate()
	_warnings_before = DataDB.warnings.duplicate()
	DataDB.errors = PackedStringArray()
	DataDB.warnings = PackedStringArray()


func after_each() -> void:
	DataDB.levels = _levels_before
	DataDB.errors = _errors_before
	DataDB.warnings = _warnings_before


func _a_visit_level() -> Dictionary:
	for level: Dictionary in DataDB.levels:
		var members: Variant = level.get("visit_members")
		if members is Array and not members.is_empty():
			return level
	return {}


func test_named_members_raise_no_opponent_pool_warning() -> void:
	DataDB._validate()
	for line: String in DataDB.warnings:
		assert_false(line.contains("'%s'" % MpVisit.VISIT_STAGE) and line.contains("no eligible opponent"), line)


func test_a_visit_level_without_members_is_a_warning_not_an_error() -> void:
	var level := _a_visit_level()
	assert_false(level.is_empty(), "the workbook has a level with Visit Members")
	level["visit_members"] = null
	DataDB._validate()
	var found := false
	for line: String in DataDB.warnings:
		if line.contains(str(level.get("level_id"))) and line.contains("names no Visit Members"):
			found = true
	assert_true(found, "a visit stage with nobody named is flagged")
	assert_true(DataDB.errors.is_empty(), "but it is not an error: any seated member will visit")


func test_the_fallback_picks_a_seated_member_not_already_named() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var named: Array = []
	for _i in range(20):
		var pick := MpVisit.fallback_member(DataDB.opponents, named, rng)
		assert_false(pick.is_empty(), "a member is found")
		assert_false(str(pick.get("party", "")).is_empty(), "the pick belongs to a party")
		assert_false(named.has(str(pick.get("opp_id", ""))), "not one already named")
		named.append(str(pick.get("opp_id", "")))
	assert_true(MpVisit.fallback_member([], [], rng).is_empty(), "nobody to pick gives {}")


func test_a_member_who_does_not_exist_is_an_error() -> void:
	var level := _a_visit_level()
	level["visit_members"] = ["OP_NOBODY"]
	DataDB._validate()
	var found := false
	for line: String in DataDB.errors:
		if line.contains("OP_NOBODY"):
			found = true
	assert_true(found, "an unknown member is reported")


func test_a_bills_own_visit_pair_is_not_checked_against_the_opponent_pool() -> void:
	# ST392 and ST393 (a bill's own copy of the pair) are found by Mode, like ST260 and ST261.
	DataDB._validate()
	var checked := 0
	for level: Dictionary in DataDB.levels:
		for slot in range(1, 11):
			var stage_id := str(level.get("stage_%d" % slot, ""))
			if stage_id.is_empty() or not DataDB._is_member_visit_slot(level, slot, stage_id):
				continue
			checked += 1
			for line: String in DataDB.warnings:
				assert_false(line.contains(str(level.get("level_id"))) and line.contains("'%s'" % stage_id)
					and line.contains("no eligible opponent"), line)
	assert_gt(checked, 0, "the workbook has member-visit stages to check")
