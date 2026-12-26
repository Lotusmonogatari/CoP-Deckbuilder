class_name StreetPavementScreen
extends Control
## Hitting the Pavement on screen (2026-12-26): the site's painting with four places in front of the player's crate, people walking in from both sides
## with a patience bar each, the box below, and, when someone asks, the street standing still while three cards wait. StreetPavement decides everything.
## Emits `finished` with the game.

signal finished(game: StreetPavement)

const HEADER := 170.0
const STRIP := 104.0
const SCENE_END := 1590.0
const TALL := 640.0

var _game: StreetPavement
var _outing: Dictionary
var _look: Dictionary
var _top := 0.0
var _scene: Control
var _views: Array = [null, null, null, null]
var _clock: Label
var _walked: Label
var _warmth: Label
var _bar: ColorRect
var _bubble: PanelContainer
var _who: Label
var _said: Label
var _says: Label
var _tray: HFlowContainer
var _redeal: Button
var _action: Button
var _picked := ""
var _card := ""
var _away := false
var _done := false


func setup(game: StreetPavement, outing: Dictionary) -> void:
	_game = game
	_outing = outing
	_look = OfficeFrameStyles.look()
	name = "StreetPavementScreen"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = OfficeFrameStyles.frame_theme()
	_top = float(Layout.insets.get("top", 0))
	var ground := ColorRect.new()
	ground.color = _look["ground"]
	ground.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ground)
	_scene = StreetParts.backdrop(_site(), {} if RunOuting.sheltered(_site()) else outing["weather"], StreetWeather.is_dark(str(outing["time"]), GameState.current_month()))
	add_child(_scene)
	_scene.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_scene.offset_top = _top + HEADER + STRIP
	_scene.offset_bottom = SCENE_END
	_build_header()
	_build_bubble()
	_build_foot()
	_draw_box()
	_refresh()
	_says.text = Text.say("drive.hint")


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_away = true
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_APPLICATION_RESUMED:
		_away = false


func _site() -> Dictionary:
	return RunStreet.site(str(_outing["site"]))


func _build_header() -> void:
	var row := StreetParts.strip("Header", 0.0, _top + HEADER, _look["ground"])
	add_child(row.get_parent())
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
	var pack := StreetParts.button(_look, "PackUp", Text.say("street.leave"), _finish, 240.0)
	pack.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(pack)
	var strip := StreetParts.strip("Strip", _top + HEADER, STRIP, _look["ink"] if not _look["broadcast"] else _look["card"])
	add_child(strip.get_parent())
	var gold := Color(0.97, 0.86, 0.58)
	_clock = StreetParts.label("", 12.5, gold, "Clock")
	_clock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip.add_child(_clock)
	_walked = StreetParts.label("", 12.5, gold, "WalkedOff")
	strip.add_child(_walked)
	_warmth = StreetParts.label("", 12.5, gold, "Warmth")
	strip.add_child(_warmth)
	_bar = ColorRect.new()
	_bar.name = "ClockBar"
	_bar.color = Color(0.30, 0.62, 0.34)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.position = Vector2(0, _top + HEADER + STRIP - 12.0)
	_bar.size = Vector2(1080, 12)
	add_child(_bar)


func _build_bubble() -> void:
	_bubble = PanelContainer.new()
	_bubble.name = "Question"
	_bubble.add_theme_stylebox_override("panel", StreetParts.flat_box(_look["card"], _look["ink"], 2.0, 9.0))
	_bubble.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_bubble.offset_left = 28.0
	_bubble.offset_right = -28.0
	_bubble.offset_top = _top + HEADER + STRIP + 18.0
	add_child(_bubble)
	var column := VBoxContainer.new()
	_bubble.add_child(column)
	_who = StreetParts.wrapped("", 11.0, _look["hot"], "Asker")
	_said = StreetParts.wrapped("", 14.5, _look["ink"], "QuestionText")
	column.add_child(_who)
	column.add_child(_said)
	_bubble.hide()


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
	_tray = HFlowContainer.new()
	_tray.name = "Tray"
	_tray.add_theme_constant_override("h_separation", 14)
	_tray.add_theme_constant_override("v_separation", 14)
	_tray.size_flags_vertical = Control.SIZE_EXPAND_FILL
	foot.add_child(_tray)
	var buttons := HBoxContainer.new()
	buttons.name = "Buttons"
	buttons.add_theme_constant_override("separation", 20)
	foot.add_child(buttons)
	_redeal = StreetParts.button(_look, "Redeal", Text.say("pavement.redeal"), _on_redeal)
	_redeal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(_redeal)
	_action = StreetParts.button(_look, "Action", Text.say("street.speech.play"), _on_answer)
	_action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(_action)


# --- The street moves -------------------------------------------------------------------------------------------------------------------

func _process(delta: float) -> void:
	if _game == null or _done or _away:
		return
	if _game.asking.is_empty() and not _game.over:
		for event: Dictionary in _game.tick(delta):
			_show(event)
		_refresh()
	if _game.over and not _done:
		_done = true
		_says.text = Text.say("street.pavement.moved_along") if _game.moved_along else Text.say("pavement.time_up")
		_clear_tray()
		get_tree().create_timer(1.4).timeout.connect(_finish)


func _show(event: Dictionary) -> void:
	var at := int(event["place"])
	match str(event["kind"]):
		"came": _walk_in(at)
		"walked_off": _walk_out(at, Text.say("pavement.word_gone"), Color(0.62, 0.14, 0.11))
		"staff": _helper_gives(at)


func _slot() -> float:
	return get_viewport_rect().size.x / _game.places.size()


func _walk_in(at: int) -> void:
	var place: Dictionary = _game.places[at]
	var view := StreetPersonView.new()
	var who: Dictionary = place["person"]
	if bool(_outing.get("fog", false)):
		who["known"] = who["known"] and str(who["org"]).is_empty()   # in fog you cannot tell who is who
	view.setup(who, _look)
	view.show_move(StreetPersonView.NONE)
	view.pressed.connect(_on_person.bind(view, at))
	_scene.add_child(view)
	_scene.move_child(view, 1)
	var height := TALL if at % 2 == 0 else TALL * 0.94
	view.stand(height, _slot())
	var scene_tall := SCENE_END - _top - HEADER - STRIP
	var spot := Vector2(_slot() * at, scene_tall * (0.97 if at % 2 == 0 else 0.90) - height)
	view.position = Vector2(-_slot() if at < 2 else get_viewport_rect().size.x, spot.y)
	view.create_tween().tween_property(view, "position", spot, 0.45).set_trans(Tween.TRANS_SINE)
	if _game.has_question(at):
		view.show_asks()
	_views[at] = view
	_show_tastes()


func _walk_out(at: int, word: String, colour: Color) -> void:
	var view: StreetPersonView = _views[at]
	_views[at] = null
	if view == null:
		return
	view.disabled = true
	view.show_word(word, colour)
	var out := view.create_tween()
	out.tween_interval(0.35)
	out.tween_property(view, "position:x", -view.size.x - 40.0 if at < 2 else get_viewport_rect().size.x + 40.0, 0.6)
	out.tween_callback(view.queue_free)


## A helper hands a tissue to whoever has waited longest, when there is one in the box.
func _helper_gives(at: int) -> void:
	for id: String in (_outing["box"] as Dictionary).keys():
		if StreetGifts.use_of(DataDB.get_shop_item(id)) in [StreetGifts.TISSUES, StreetGifts.WARMERS]:
			var done := RunStand.give_at(GameState, _game, _outing, at, id)
			if not done.is_empty():
				_walk_out(at, Text.say("pavement.word_helper", {"warmth": StreetViews.signed(int(done["warmth"]))}), Color(0.45, 0.40, 0.30))
				_draw_box()
			return


func _refresh() -> void:
	var left := ceili(_game.seconds_left)
	_clock.text = Text.say("drive.clock", {"seconds": left})
	_walked.text = Text.say("street.pavement.walked", {"n": _game.walked_off, "limit": _game.limit})
	_warmth.text = Text.say("street.warmth", {"n": StreetViews.signed(_game.warmth)})
	var row := RunOuting.time_row(str(_outing["time"]))
	_bar.size.x = get_viewport_rect().size.x * _game.seconds_left / (float(row["pavement_seconds"]) * Layout.street_slower())
	for i in _game.places.size():
		var place: Dictionary = _game.places[i]
		if not place.is_empty() and _views[i] != null:
			(_views[i] as StreetPersonView).show_patience(float(place["left"]) / float(place["patience"]))
	_redeal.visible = _game.can_redeal()
	_action.visible = not _game.asking.is_empty()
	_action.disabled = _card.is_empty()
	OfficeFrameStyles.dress_card_button(_action, _look, not _card.is_empty())


# --- Handing out ------------------------------------------------------------------------------------------------------------------------

func _clear_tray() -> void:
	for child in _tray.get_children():
		_tray.remove_child(child)
		child.queue_free()


func _draw_box() -> void:
	_clear_tray()
	for id: String in (_outing["box"] as Dictionary).keys():
		var tile := StreetWords.item_tile(_look, id, int(_outing["box"][id]), _picked == id, true)
		tile.pressed.connect(_on_item.bind(id))
		_tray.add_child(tile)
	if (_outing["box"] as Dictionary).is_empty():
		_tray.add_child(StreetParts.label(Text.say("street.box_empty"), 11.5, _look["on_ground"], "BoxEmpty"))
	_show_tastes()


func _show_tastes() -> void:
	for i in _views.size():
		var view: StreetPersonView = _views[i]
		if view == null:
			continue
		if _picked.is_empty() or _game.has_question(i):
			view.show_word("", Color.WHITE)
			continue
		var would := RunOuting.reaction(GameState, _outing, view.person, _picked, RunOuting.sheltered(_site()))
		StreetWords.show_taste(view, str(would["reaction"]) if bool(view.person["known"]) else "")


func _on_item(item_id: String) -> void:
	_picked = "" if _picked == item_id else item_id
	if not _picked.is_empty():
		_says.text = Text.say("street.pavement.give", {"item": str(DataDB.get_shop_item(item_id)["name"])})
	_draw_box()


func _on_person(view: StreetPersonView, at: int) -> void:
	if _done or not _game.asking.is_empty() or _views[at] != view:
		return
	if _game.has_question(at):
		_open_question(at)
		return
	if _picked.is_empty():
		_says.text = StreetWords.about(view.person)
		return
	view.person["known"] = true
	var done := RunStand.give_at(GameState, _game, _outing, at, _picked)
	if done.is_empty():
		return
	Haptics.confirm()
	_says.text = StreetWords.gift_line(view.person, _picked, done)
	if not (_outing["box"] as Dictionary).has(_picked):
		_picked = ""
	var liked := str(done["reaction"])
	_walk_out(at, "%s %s" % [StreetWords.reaction_name(liked), StreetViews.signed(int(done["warmth"]))],
		Color(0.16, 0.42, 0.20) if liked == StreetGifts.LIKED else (Color(0.62, 0.14, 0.11) if liked == StreetGifts.DISLIKED else Color(0.45, 0.40, 0.30)))
	_draw_box()
	_refresh()


# --- A question -------------------------------------------------------------------------------------------------------------------------

func _open_question(at: int) -> void:
	if not _game.hear(at):
		return
	var who: Dictionary = _game.asking["person"]
	who["known"] = true
	_who.text = StreetWords.about(who)
	_said.text = str((_game.asking["question"] as Dictionary).get("text", ""))
	_bubble.show()
	(_views[at] as StreetPersonView).mark_asker(true)
	_says.text = Text.say("street.pavement.answer")
	_deal_cards()


func _deal_cards() -> void:
	_card = ""
	_clear_tray()
	var cards: Array = _game.asking["cards"]
	for id: String in cards:
		var card := StreetCard.new()
		card.setup(DataDB.get_card(id), 240.0, false)
		card.name = "StreetCard_%d" % cards.find(id)
		card.pressed.connect(_on_card.bind(card))
		_tray.add_child(card)
	_refresh()


func _on_card(card: StreetCard) -> void:
	_card = card.card_id
	for other in _tray.get_children():
		if other is StreetCard:
			(other as StreetCard).choose(other == card)
	_says.text = Text.say("pavement.pick", {"card": str(DataDB.get_card(_card).get("name_en", "")), "suit": _game.suit_of(_card)})
	_refresh()


func _on_redeal() -> void:
	if _game.redeal():
		_deal_cards()


func _on_answer() -> void:
	if _card.is_empty() or _game.asking.is_empty():
		return
	var at := int(_game.asking["place"])
	var who: Dictionary = _game.asking["person"]
	var done := RunStand.answer_at(GameState, _game, _card)
	if done.is_empty():
		return
	Haptics.confirm()
	_bubble.hide()
	var worth := int(done["warmth"])
	if str(who["org"]).is_empty():
		_says.text = StreetWords.reply(_game.suit_of(_card), str(done["grade"]) != StreetPavement.WEAK, _game.answers.size())
	else:
		_says.text = Text.say("pavement.worth", {"question": StreetViews.signed(int(done["question"])), "group": StreetViews.signed(int(done["group"])), "warmth": StreetViews.signed(worth)})
	_card = ""
	_walk_out(at, StreetViews.signed(worth), Color(0.16, 0.42, 0.20) if worth > 0 else Color(0.62, 0.14, 0.11))
	_draw_box()
	_refresh()


func _finish() -> void:
	if _game == null:
		return
	var game := _game
	_game = null
	_done = true
	StreetParts.forget_figures()
	finished.emit(game)
