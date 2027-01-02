class_name BattleFigures
extends RefCounted
## How the two people in a battle are shown (2026-12-27, Cameron): CLOSE_UP, large and cut off at the waist by the panels, or FULL, the whole
## figure. The player flips it in Administration, Display; it holds for every battle in every look. Until they do, a city's look shows what
## the Rules tab's city_battle_figures says (close up) and the other looks full figures, as they always have.
##
## CityBattle places the figures itself, in both views. `frame_close_up` is for the other looks, whose scene already stands them full.

const CLOSE_UP := "chest_up"
const FULL := "full"
const RULE := "city_battle_figures"

## A close-up figure is this many times as tall as the room it is seen in, and this wide a share of it; each stands this far from its side.
const TALL := 2.0
const WIDE := 0.8
const MIDDLE := 0.24


static func view() -> String:
	if not Layout.battle_view.is_empty():
		return Layout.battle_view
	return str(DataDB.get_rule(RULE, CLOSE_UP)) if CityLook.active() else FULL


## Enlarges the player and the opponent inside `room`, whose edges cut them off. They keep their heads at its top on every phone.
static func frame_close_up(room: Control, player: Control, opponent: Control) -> void:
	var window := Control.new()
	window.name = "CloseUp"
	window.clip_contents = true
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	room.add_child(window)
	room.move_child(window, player.get_index())
	window.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for figure: Control in [player, opponent]:
		figure.reparent(window, false)
		figure.set_anchors_preset(Control.PRESET_TOP_LEFT)
		(figure as PlaceholderArt).keep_head = true
	var place := func() -> void:
		var size := Vector2(window.size.x * WIDE, window.size.y * TALL)
		for figure: Control in [player, opponent]:
			figure.size = size
			figure.position = Vector2(window.size.x * (MIDDLE if figure == player else 1.0 - MIDDLE) - size.x / 2.0, 0.0)
	window.resized.connect(place)
	place.call_deferred()
