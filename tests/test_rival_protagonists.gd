extends GutTest
## In a level locked to a protagonist, the other protagonists join the pools of the battle rooms that seat
## members of parliament (Cameron, 2026-12-16). Real data; the player is set to each protagonist in turn.

var _saved_player: Dictionary = {}


func before_each() -> void:
	_saved_player = DataDB.player


func after_each() -> void:
	DataDB.player = _saved_player


func _play_as(player_id: String) -> void:
	for protagonist: Dictionary in DataDB.protagonists:
		if str(protagonist.get("player_id")) == player_id:
			DataDB.player = protagonist


func _names(pool: Array) -> Array:
	return pool.map(func(o: Dictionary) -> String: return str(o.get("name", "")))


func _locked_level_for(player_id: String) -> String:
	for level: Dictionary in DataDB.levels:
		if level.get("protagonist") is Array and (level["protagonist"] as Array).has(player_id):
			return str(level.get("level_id", ""))
	return ""


func test_the_other_protagonists_join_a_locked_levels_member_rooms() -> void:
	_play_as("PC01")
	var level_id := _locked_level_for("PC01")
	assert_ne(level_id, "")
	var others: Array = []
	for protagonist: Dictionary in DataDB.protagonists:
		if str(protagonist.get("player_id")) != "PC01":
			others.append(str(protagonist.get("name_en")))
	var checked := false
	for slot in range(1, 11):
		var stage_id := str(DataDB.get_level(level_id).get("stage_%d" % slot, ""))
		if stage_id.is_empty() or not BattleSetup._seats_members(BattleSetup.eligible_opponents(stage_id)) \
				or str(DataDB.get_stage(stage_id).get("mode", "")) != "Combat":
			continue
		var names := _names(BattleSetup.eligible_opponents(stage_id, level_id))
		for other: String in others:
			assert_has(names, other, "%s seats %s" % [stage_id, other])
		assert_does_not_have(names, str(DataDB.player.get("name_en")), "never the player's own row")
		checked = true
	assert_true(checked)


func test_an_open_level_and_a_level_less_call_add_nobody() -> void:
	_play_as("PC01")
	var plain := _names(BattleSetup.eligible_opponents("ST21"))
	assert_eq(_names(BattleSetup.eligible_opponents("ST21", "LV06")), plain, "an open level has no rivals")
	assert_eq(_names(BattleSetup.eligible_opponents("ST21", "")), plain)


func test_a_press_room_stays_all_reporters() -> void:
	_play_as("PC01")
	var level_id := _locked_level_for("PC01")
	for stage_id in ["ST04"]:
		var reporters_only := not BattleSetup._seats_members(BattleSetup.eligible_opponents(stage_id))
		if reporters_only:
			assert_eq(BattleSetup.eligible_opponents(stage_id, level_id).size(), BattleSetup.eligible_opponents(stage_id).size())


func test_a_level_locked_to_someone_else_adds_nobody() -> void:
	_play_as("PC02")
	assert_eq(BattleSetup.rival_protagonists("LV115").size(), 0, "LV115 is locked to PC01")
