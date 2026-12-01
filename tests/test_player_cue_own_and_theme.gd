extends GutTest
## M13 and M14 (Cameron, 2026-12-01). M13: when a room has more than one Player Cues row for a suit and move, the rows that list the fewest
## rooms are the room's own rows and play at the Balance chance "Player Cues: Own Room Row Chance"; the other rows play the rest. M14: a Theme
## column answers a question's theme, at "Player Cues: Theme Line Chance", before the own and shared rows. Fake rows, like test_player_cues.gd.

var _cues_before: Array = []
var _balance_before: Dictionary = {}

const CARD := "C01"


func before_each() -> void:
	_cues_before = DataDB.player_cues.duplicate(true)
	_balance_before = Levers.balance.duplicate(true)


func after_each() -> void:
	DataDB.player_cues = _cues_before.duplicate(true)
	# Restored in place: Levers.balance and DataDB.balance are the same dictionary, and other tests rely on that.
	Levers.balance.clear()
	Levers.balance.merge(_balance_before)
	DataDB._build_lookups()


func _suit() -> String:
	return str(DataDB.get_card(CARD).get("suit", ""))


func _row(cue_id: String, verb: Variant, stages: Variant, line: String, themes: Variant = null) -> Dictionary:
	return {"cue_id": cue_id, "suit": _suit(), "verb": verb, "stage_ids": stages, "theme_ids": themes, "cue_1": line, "cue_2": null}


func _load(rows: Array) -> void:
	DataDB.player_cues = rows
	DataDB._build_lookups()


func test_the_row_listing_fewest_rooms_is_the_rooms_own() -> void:
	_load([_row("PL01", "attack", ["ST02", "ST03", "ST04"], "Shared."), _row("PL02", "attack", ["ST02"], "Own.")])
	var split := DataDB.get_player_cue_split(_suit(), "attack", "ST02")
	assert_eq(split["own"].map(func(l: Dictionary) -> String: return l["text"]), ["Own."])
	assert_eq(split["rest"].map(func(l: Dictionary) -> String: return l["text"]), ["Shared."])
	assert_true(DataDB.get_player_cue_split(_suit(), "attack", "ST03").is_empty(), "a room with one row is not split")


func test_rows_that_list_the_same_number_of_rooms_still_pool() -> void:
	_load([_row("PL01", "attack", ["ST02", "ST03"], "One."), _row("PL02", "attack", ["ST02", "ST04"], "Two.")])
	assert_true(DataDB.get_player_cue_split(_suit(), "attack", "ST02").is_empty())
	assert_eq(DataDB.get_player_cue_lines(_suit(), "attack", "ST02").size(), 2, "both rows' lines are in the pool")


func test_the_own_rows_play_at_the_lever_and_the_rest_otherwise() -> void:
	_load([_row("PL01", "attack", ["ST02", "ST03", "ST04"], "Shared."), _row("PL02", "attack", ["ST02"], "Own.")])
	Levers.balance["player_cues_own_room_row_chance"] = 100
	assert_eq(CardCues.for_card(CARD, "ST02", 1, {"opponent_lost": 1})["text"], "Own.")
	Levers.balance["player_cues_own_room_row_chance"] = 0
	assert_eq(CardCues.for_card(CARD, "ST02", 1, {"opponent_lost": 1})["text"], "Shared.")


func test_a_blank_verb_theme_row_answers_attack_gain_and_block() -> void:
	_load([_row("PL10", null, null, "Themed.", ["Credibility"])])
	for verb: String in ["attack", "gain", "block"]:
		assert_eq(DataDB.get_theme_player_cue_lines("Credibility", _suit(), verb, "ST02").size(), 1, verb)
	assert_true(DataDB.get_theme_player_cue_lines("Honesty", _suit(), "attack", "ST02").is_empty(), "another theme does not match")
	assert_true(DataDB.get_player_cue_lines(_suit(), "attack", "ST02").is_empty(), "a theme row is not an ordinary suit row")


func test_a_theme_row_can_name_several_themes_and_rooms() -> void:
	_load([_row("PL10", "attack", ["ST02"], "Themed.", ["Credibility", "Honesty"])])
	assert_eq(DataDB.get_theme_player_cue_lines("Honesty", _suit(), "attack", "ST02").size(), 1)
	assert_true(DataDB.get_theme_player_cue_lines("Honesty", _suit(), "attack", "ST09").is_empty(), "only in the rooms it lists")


func test_a_theme_line_comes_before_the_rooms_own_rows() -> void:
	_load([_row("PL01", "attack", ["ST02", "ST03", "ST04"], "Shared."), _row("PL02", "attack", ["ST02"], "Own."),
		_row("PL10", "attack", null, "Themed.", ["Credibility"])])
	Levers.balance["player_cues_theme_line_chance"] = 100
	Levers.balance["player_cues_own_room_row_chance"] = 100
	assert_eq(CardCues.for_card(CARD, "ST02", 1, {"opponent_lost": 1}, "", "", "", "Credibility")["text"], "Themed.")
	assert_eq(CardCues.for_card(CARD, "ST02", 1, {"opponent_lost": 1}, "", "", "", "Honesty")["text"], "Own.", "no matching theme falls to the own rows")
	Levers.balance["player_cues_theme_line_chance"] = 0
	assert_eq(CardCues.for_card(CARD, "ST02", 1, {"opponent_lost": 1}, "", "", "", "Credibility")["text"], "Own.", "a missed theme roll falls to the own rows")


func test_the_levers_are_in_the_workbook() -> void:
	assert_eq(int(_balance_before.get("player_cues_theme_line_chance", -1)), 40)
	assert_eq(int(_balance_before.get("player_cues_own_room_row_chance", -1)), 50)
