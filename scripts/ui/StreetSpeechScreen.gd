class_name StreetSpeechScreen
extends Control
## Streetside Speech on screen (2026-12-26): the header and Pack up, the strip with the question's number, the site's painting with the crowd in three
## rows, the question, and the hand. Lifting a card shows who would move; playing it moves them; then the front row may be given something from the box.
## StreetSpeech decides everything; RunStand carries it to the run. Emits `finished` with the game when the player packs up or the questions run out.

signal finished(game: StreetSpeech)

const HEADER := 170.0
const STRIP := 84.0
const SCENE_END := 1590.0
## Each row's feet (as a share of the scene) and the height of its people: FRONT, MIDDLE, BACK.
const FEET := [0.985, 0.775, 0.575]
const TALL := [600.0, 450.0, 340.0]
const CARD_GAP := 12.0

var _game: StreetSpeech
var _outing: Dictionary
var _look: Dictionary
var _top := 0.0
var _views: Dictionary = {}
var _crowd: Control
var _bubble: PanelContainer
var _who: Label
var _said: Label
var _says: Label
var _number: Label
var _tally: Label
var _tray: Control
var _action: Button
var _hold: Button
var _picked := ""
var _picked_item := ""
var _answered := false


func setup(game: StreetSpeech, outing: Dictionary) -> void:
	_game = game
	_outing = outing
	_look = OfficeFrameStyles.look()
	name = "StreetSpeechScreen"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = OfficeFrameStyles.frame_theme()
	_top = float(Layout.insets.get("top", 0))
	var ground := ColorRect.new()
	ground.name = "Ground"
	ground.color = _look["ground"]
	ground.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ground)
	_build_scene()
	_build_header()
	_build_foot()
	_ask()


func _site() -> Dictionary:
	return RunStreet.site(str(_outing["site"]))


func _build_header() -> void:
	var row := StreetParts.strip("Header", 0.0, _top + HEADER, _look["ground"])
	add_child(row.get_parent())
	row.get_parent().get_theme_stylebox("panel").content_margin_right = 28.0
	(row.get_parent() as PanelContainer).get_theme_stylebox("panel").content_margin_top = _top
	var names := VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(names)
	var title := StreetParts.wrapped(str(_site()["name"]), 16.0, _look["on_ground"], "SiteName")
	if _look.get("display_font") != null:
		title.add_theme_font_override("font", _look["display_font"])
	names.add_child(title)
	names.add_child(StreetParts.label(Text.say("street.sky", {"time": str(RunOuting.time_row(str(_outing["time"]))["name"]), "weather": str(_outing["weather"].get("name", ""))}),
		11.0, _look["on_ground_muted"], "SkyLine"))
	var pack := StreetParts.button(_look, "PackUp", Text.say("street.leave"), _on_pack_up, 240.0)
	pack.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(pack)
	var strip := StreetParts.strip("Strip", _top + HEADER, STRIP, _look["ink"] if not _look["broadcast"] else _look["card"])
	add_child(strip.get_parent())
	_number = StreetParts.label("", 12.5, Color(0.97, 0.86, 0.58), "QuestionNumber")
	_number.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip.add_child(_number)
	_tally = StreetParts.label("", 12.5, Color(0.97, 0.86, 0.58), "Tally")
	strip.add_child(_tally)


func _build_scene() -> void:
	var weather: Dictionary = _outing["weather"]
	var scene := StreetParts.backdrop(_site(), {} if RunOuting.sheltered(_site()) else weather, StreetWeather.is_dark(str(_outing["time"]), GameState.current_month()))
	add_child(scene)
	scene.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	scene.offset_top = _top + HEADER + STRIP
	scene.offset_bottom = SCENE_END
	_crowd = Control.new()
	_crowd.name = "Crowd"
	_crowd.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_crowd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene.add_child(_crowd)
	scene.move_child(_crowd, 1)
	_bubble = PanelContainer.new()
	_bubble.name = "Question"
	_bubble.add_theme_stylebox_override("panel", StreetParts.flat_box(_look["card"], _look["ink"], 2.0, 9.0))
	_bubble.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_bubble.offset_left = 28.0
	_bubble.offset_right = -28.0
	_bubble.offset_top = _top + HEADER + STRIP + 18.0
	add_child(_bubble)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	_bubble.add_child(column)
	_who = StreetParts.wrapped("", 11.0, _look["hot"], "Asker")
	_said = StreetParts.wrapped("", 14.5, _look["ink"], "QuestionText")
	column.add_child(_who)
	column.add_child(_said)


func _build_foot() -> void:
	var foot := VBoxContainer.new()
	foot.name = "Foot"
	foot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	foot.offset_top = SCENE_END + 16.0
	foot.offset_left = 28.0
	foot.offset_right = -28.0
	foot.offset_bottom = -28.0 - float(Layout.insets.get("bottom", 0))
	foot.add_theme_constant_override("separation", 14)
	add_child(foot)
	var plate := PanelContainer.new()
	plate.name = "Says"
	plate.add_theme_stylebox_override("panel", StreetParts.flat_box(_look["card"], _look["ink"], 1.5, 5.0))
	_says = StreetParts.wrapped("", 11.5, _look["ink"], "SaysText")
	_says.custom_minimum_size.y = 96.0
	_says.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plate.add_child(_says)
	foot.add_child(plate)
	_tray = Control.new()
	_tray.name = "Tray"
	_tray.size_flags_vertical = Control.SIZE_EXPAND_FILL
	foot.add_child(_tray)
	var buttons := HBoxContainer.new()
	buttons.name = "Buttons"
	buttons.add_theme_constant_override("separation", 20)
	foot.add_child(buttons)
	_hold = StreetParts.button(_look, "HoldBack", Text.say("street.speech.hold"), _on_hold)
	_hold.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(_hold)
	_action = StreetParts.button(_look, "Action", "", _on_action)
	_action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(_action)


# --- Asking and answering ---------------------------------------------------------------------------------------------------------------

func _ask() -> void:
	_answered = false
	_picked = ""
	_picked_item = ""
	var asker := _game.asker
	asker["known"] = true   # they have just said who they are
	_who.text = _describe(asker)
	_said.text = str(_game.question.get("text", ""))
	_place_people(false)
	_refresh()
	_draw_hand()
	_show_moves({})
	_say_hint()


## "Gen Tsukamoto, Fisherman · Fisheries Cooperative, prefers Earnest".
func _describe(person: Dictionary) -> String:
	var line := Text.say("street.person", {"name": str(person["name"]), "title": str(person["title"])})
	var org := str(person["org"])
	if not org.is_empty() and bool(person["known"]):
		line += "\n" + Text.say("street.prefers", {"organization": str(DataDB.get_booster(org).get("name_en", "")), "suit": str(person["suit"])})
	return line


func _refresh() -> void:
	_number.text = Text.say("street.speech.count", {"n": _game.number, "total": _game.total})
	_tally.text = Text.say("street.speech.tally", {"gaffes": _game.gaffes, "limit": _game.gaffe_limit, "warmth": StreetViews.signed(_game.warmth)})
	_hold.visible = not _answered and _game.can_hold_the_back()
	_action.disabled = not _answered and _picked.is_empty()
	OfficeFrameStyles.dress_card_button(_action, _look, not _action.disabled)
	if not _answered:
		_action.text = Text.say("street.speech.play") if not _picked.is_empty() else Text.say("street.speech.pick")
	else:
		_action.text = Text.say("street.speech.finish") if _game.over or _game.number >= _game.total else Text.say("street.speech.next")


## What the bottom line says before a card is lifted: the suit that will move nobody, or the Organizer's word on what comes next.
func _say_hint() -> void:
	if not _game.last_suit.is_empty():
		_says.text = Text.say("street.speech.repeat", {"suit": _game.last_suit})
	else:
		_says.text = Text.say("street.speech.hint")


func _draw_hand() -> void:
	_clear_tray()
	var count := maxi(5, _game.hand.size())
	var wide := (get_viewport_rect().size.x - 56.0 - CARD_GAP * (count - 1)) / count
	for i in _game.hand.size():
		var card := StreetCard.new()
		card.setup(DataDB.get_card(_game.hand[i]), wide)
		card.name = "StreetCard_%d" % i
		card.position = Vector2(i * (wide + CARD_GAP), 24.0)
		card.pressed.connect(_on_card.bind(card))
		_tray.add_child(card)


func _clear_tray() -> void:
	for child in _tray.get_children():
		_tray.remove_child(child)
		child.queue_free()


func _on_card(card: StreetCard) -> void:
	if _answered:
		return
	_picked = card.card_id
	for other in _tray.get_children():
		if other is StreetCard:
			(other as StreetCard).choose(other == card)
			(other as StreetCard).position.y = 0.0 if other == card else 24.0
	var plan := _game.preview(_picked)
	_show_moves(plan["moves"])
	var card_name := str(DataDB.get_card(_picked).get("name_en", ""))
	if bool(plan["repeat"]):
		_says.text = Text.say("street.speech.repeat", {"suit": _game.last_suit})
	else:
		_says.text = Text.say("street.speech.preview", {"card": card_name, "moves": _moves_text(plan)})
	_refresh()


## "4 come closer, 2 stay, 1 steps back", leaving out what is 0 and counting only the people whose group the player knows.
func _moves_text(plan: Dictionary) -> String:
	var counts := {StreetPersonView.CLOSER: 0, StreetPersonView.STAY: 0, StreetPersonView.AWAY: 0, StreetPersonView.NONE: 0}
	for person: Dictionary in _game.people():
		counts[int((plan["moves"] as Dictionary).get(str(person["id"]), 0)) if _is_known(person) else StreetPersonView.NONE] += 1
	var parts: Array[String] = []
	if counts[StreetPersonView.CLOSER] > 0:
		parts.append(Text.say("street.speech.closer", {"count": counts[StreetPersonView.CLOSER]}))
	if counts[StreetPersonView.STAY] > 0:
		parts.append(Text.say("street.speech.stay", {"count": counts[StreetPersonView.STAY]}))
	if counts[StreetPersonView.AWAY] > 0:
		parts.append(Text.say("street.speech.away", {"count": counts[StreetPersonView.AWAY]}))
	if counts[StreetPersonView.NONE] > 0:
		parts.append(Text.say("street.speech.unknown", {"count": counts[StreetPersonView.NONE]}))
	return ", ".join(parts)


## In fog a group is hidden until its person stands in the front row.
func _is_known(person: Dictionary) -> bool:
	return bool(person["known"]) and (not bool(_outing.get("fog", false)) or _game.row_of(str(person["id"])) == StreetSpeech.FRONT or person == _game.asker)


func _show_moves(moves: Dictionary) -> void:
	for id: String in _views.keys():
		var view: StreetPersonView = _views[id]
		view.show_move(int(moves.get(id, 0)) if not moves.is_empty() and _is_known(view.person) else StreetPersonView.NONE)


func _on_action() -> void:
	if _answered:
		_go_on()
		return
	if _picked.is_empty():
		return
	var asker := _game.asker
	var done := RunStand.answer(GameState, _game, _picked)
	if done.is_empty():
		return
	Haptics.confirm()
	_answered = true
	_show_moves({})
	_who.text = str(asker["name"])
	_said.text = _reply(asker, str(done["grade"]))
	_place_people(true)
	_says.text = _after_text(done)
	_picked = ""
	_draw_box()
	_refresh()


## Someone with no organization answers the suit itself; for the rest, what the answer was worth and what their group prefers.
func _reply(asker: Dictionary, grade: String) -> String:
	if str(asker["org"]).is_empty():
		return StreetWords.reply(_game.last_suit, grade != StreetSpeech.WEAK, _game.number)
	var words := {"organization": str(DataDB.get_booster(str(asker["org"])).get("name_en", "")), "suit": str(asker["suit"])}
	match grade:
		StreetSpeech.STRONG: return Text.say("street.speech.strong", words)
		StreetSpeech.WEAK: return Text.say("street.speech.weak", words)
	return Text.say("street.speech.fair", words)


func _after_text(done: Dictionary) -> String:
	if bool(done["moved_along"]):
		return Text.say("street.pavement.moved_along")
	var parts: Array[String] = [Text.say("street.speech.worth", {"warmth": StreetViews.signed(int(done["warmth"]))})]
	if bool(done["repeat"]):
		parts.append(Text.say("street.speech.nobody_moved", {"suit": _game.last_suit}))
	else:
		if not (done["closer"] as Array).is_empty():
			parts.append(Text.say("street.speech.came", {"count": (done["closer"] as Array).size()}))
		if not (done["left"] as Array).is_empty():
			parts.append(Text.say("street.speech.left", {"count": (done["left"] as Array).size()}))
	return " ".join(parts)


# --- The box ----------------------------------------------------------------------------------------------------------------------------

## The gifts, in the hand's place: tap one, then someone in the front row.
func _draw_box() -> void:
	_clear_tray()
	if _game.over and _game.moved_along:
		return
	var head := StreetParts.wrapped("", 11.0, _look["on_ground"], "BoxTitle")
	head.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_tray.add_child(head)
	var box: Dictionary = _outing["box"]
	var near := (_game.rows[StreetSpeech.FRONT] as Array).filter(func(p: Dictionary) -> bool: return _game.can_give(str(p["id"])))
	if box.is_empty():
		head.text = Text.say("street.box_empty")
	elif near.is_empty():
		head.text = Text.say("street.speech.no_gift_now")
	else:
		head.text = Text.say("street.speech.gifts", {"n": _game.gifts_left})
	var row := HFlowContainer.new()
	row.name = "Box"
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_top = 64.0
	row.add_theme_constant_override("h_separation", 14)
	row.add_theme_constant_override("v_separation", 14)
	_tray.add_child(row)
	for id: String in box.keys():
		var tile := StreetWords.item_tile(_look, id, int(box[id]), _picked_item == id, not near.is_empty())
		tile.pressed.connect(_on_item.bind(id))
		row.add_child(tile)
	_show_tastes()


func _on_item(item_id: String) -> void:
	_picked_item = "" if _picked_item == item_id else item_id
	if not _picked_item.is_empty():
		_says.text = Text.say("street.pavement.give", {"item": str(DataDB.get_shop_item(item_id)["name"])})
	_draw_box()


## With something in hand, each person who can be given it shows what they would make of it ("?" while their group is unknown).
func _show_tastes() -> void:
	for id: String in _views.keys():
		var view: StreetPersonView = _views[id]
		if _picked_item.is_empty() or not _game.can_give(id):
			view.show_word("", Color.WHITE)
			continue
		var would := RunOuting.reaction(GameState, _outing, view.person, _picked_item, RunOuting.sheltered(_site()))
		StreetWords.show_taste(view, str(would["reaction"]) if _is_known(view.person) else "")


func _on_person(view: StreetPersonView) -> void:
	if not _answered or _picked_item.is_empty():
		_says.text = _describe(view.person)
		return
	if not _game.can_give(str(view.person["id"])):
		_says.text = Text.say("street.speech.front_only")
		return
	view.person["known"] = true
	var done := RunStand.give(GameState, _game, _outing, view.person, _picked_item)
	if done.is_empty():
		return
	Haptics.confirm()
	_says.text = StreetWords.gift_line(view.person, _picked_item, done)
	_picked_item = ""
	_place_people(true)
	_draw_box()
	_refresh()


# --- The crowd --------------------------------------------------------------------------------------------------------------------------

## Puts everyone where the game says they stand; `moving` walks them there. Someone who has left walks off to the side.
func _place_people(moving: bool) -> void:
	var there := {}
	var wide := get_viewport_rect().size.x
	var tall := SCENE_END - _top - HEADER - STRIP
	for row: int in [StreetSpeech.BACK, StreetSpeech.MIDDLE, StreetSpeech.FRONT]:
		var people: Array = _game.rows[row]
		for i in people.size():
			var person: Dictionary = people[i]
			var id := str(person["id"])
			there[id] = true
			var slot := minf(wide / maxi(people.size(), 1), 360.0)
			# The middle row stands a little to one side, so its people are not straight in front of the ones behind.
			var left := (wide - slot * people.size()) / 2.0 + slot * i + (slot * 0.16 if row == StreetSpeech.MIDDLE else -slot * 0.10 if row == StreetSpeech.BACK else 0.0)
			var view: StreetPersonView = _views.get(id)
			var fresh := view == null
			if fresh:
				view = StreetPersonView.new()
				view.setup(person, _look)
				view.pressed.connect(_on_person.bind(view))
				_views[id] = view
				_crowd.add_child(view)
			view.z_index = 2 - row
			view.mark_asker(person == _game.asker)
			var spot := Vector2(left, tall * FEET[row] - TALL[row])
			view.stand(TALL[row], slot)
			if fresh and moving:
				view.position = Vector2(-slot if i % 2 == 0 else wide, spot.y)
			if moving and is_inside_tree():
				var walk := view.create_tween()
				walk.tween_property(view, "position", spot, 0.55).set_trans(Tween.TRANS_SINE)
			else:
				view.position = spot
	for id: String in _views.keys():
		if there.has(id):
			continue
		var gone: StreetPersonView = _views[id]
		_views.erase(id)
		gone.show_move(StreetPersonView.NONE)
		var off := gone.create_tween()
		off.tween_property(gone, "position:x", wide + 40.0 if gone.position.x > wide / 2.0 else -gone.size.x - 40.0, 0.7)
		off.tween_callback(gone.queue_free)


func _on_hold() -> void:
	_game.hold_the_back()
	_says.text = Text.say("street.speech.held")
	_refresh()


func _go_on() -> void:
	if _game.over:
		_finish()
		return
	var moved := _game.next()
	if _game.over:
		_finish()
		return
	_ask()
	_place_people(not (moved["came"] as Array).is_empty() or not (moved["left"] as Array).is_empty())


func _on_pack_up() -> void:
	_finish()


func _finish() -> void:
	StreetParts.forget_figures()
	finished.emit(_game)
