extends "res://tools/playtest_optimal.gd"
# scratch: when do new cards reach the player over a whole campaign?
var _homes := 0
func _choose_level() -> String:
	if RunCalendar.work_week_is_full(GameState): _homes += 1
	return super()
func _log(_m: String) -> void: pass
func _play_level(level_id: String) -> void:
	var w0 := _wins
	var l0 := _losses
	super(level_id)
	print("PACE ", JSON.stringify({"p": _protagonist, "s": OS.get_environment("PLAYTEST_SEED"), "n": _level_attempts, "lv": level_id, "tier": str(DataDB.get_level(level_id).get("tier")), "owned": GameState.owned_cards.size(), "xp": GameState.xp, "earned": GameState.xp_earned_total, "clock": GameState.time_units, "date": RunCalendar.calendar_date_text(GameState), "home": _homes, "w": _wins - w0, "l": _losses - l0, "stages": _stages_played, "played": _cards_played, "tally": _card_tally.size()}))
