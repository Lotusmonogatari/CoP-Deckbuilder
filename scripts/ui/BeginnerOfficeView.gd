class_name BeginnerOfficeView
extends RefCounted
## The Office of a beginner's first weeks (2026-12-30, Cameron): the buttons that have not arrived are hidden, and one that has just
## arrived is told of on a card, which can open it. What arrives when is RunBeginner's; this only hides, shows, and tells.

var _office: Control
var _buttons := {}
var _admin: Button
var _panel: Overlay
## The button the card on screen offers to open ("" when it tells of several).
var _offered := ""


## `buttons`: the Office's own, by the names of BeginnerOffice.ALL.
func setup(office: Control, buttons: Dictionary, admin: Button) -> void:
	_office = office
	_buttons = buttons
	_admin = admin
	_panel = Overlay.new()
	_panel.name = "ArrivalPanel"
	office.add_child(_panel)
	_panel.confirmed.connect(_on_open)


## Hides what has not arrived. Called after the Office has decided what it shows, so an arrived button keeps the Office's own rules
## (Promises and Catch Up on Paperwork have some).
func refresh() -> void:
	if not RunBeginner.is_on(GameState):
		return
	RunBeginner.update(GameState)
	for key: String in _buttons:
		var button: Button = _buttons[key]
		if not RunBeginner.has_button(GameState, key):
			button.visible = false
		elif key != BeginnerOffice.PROMISES and key != BeginnerOffice.PAPERWORK:
			button.visible = true
	# Broadcast keeps Administration in one bar with Reputation: alone there, it takes the whole bar.
	var results: Button = _buttons[BeginnerOffice.RESULTS]
	if _admin.get_parent() == results.get_parent() and _admin.get_parent().name == OfficeLayouts.BAR_NAME:
		_admin.size_flags_horizontal = 0 if results.visible else Control.SIZE_EXPAND_FILL


## Tells of what has arrived, once nothing else is open. True when the card was shown.
func tell_if_any() -> bool:
	if not RunBeginner.has_news(GameState) or RunLevel.is_in_level(GameState):
		return false
	for child: Node in _office.get_children():
		if child is Overlay and (child as Overlay).visible:
			return false
	var news := RunBeginner.take_news(GameState)
	var rows: Array[Control] = []
	_offered = news[0] if news.size() == 1 else ""
	for key: String in news:
		if news.size() > 1:
			rows.append(UiKit.heading(title_of(key)))
		rows.append(UiKit.line(words_of(key)))
	var config := {"tag": Text.say("beginner.new_tag"), "tag_kind": PopupCardStyles.GOOD, "body": rows}
	if _offered.is_empty():
		config["bottom"] = true   # a long card sits at the foot, clear of the protagonist's face
		_panel.show_back = false
		_panel.open_card(config, Text.say("beginner.new_several"))
	else:
		config["title"] = title_of(_offered)
		_panel.show_back = true
		_panel.open_card(config, Text.say("beginner.new_open"), Text.say("beginner.new_later"))
	SaveManager.autosave()
	return true


func _on_open() -> void:
	_panel.close()
	var button: Button = _buttons.get(_offered)
	if button != null and button.is_visible_in_tree() and not button.disabled:
		button.pressed.emit()


## A button's own words, so the card never names it differently.
static func title_of(key: String) -> String:
	match key:
		BeginnerOffice.RESULTS: return Text.say("office.reputation_and_results")
		BeginnerOffice.STAFF: return Text.say("office.management")
		BeginnerOffice.MARKET: return Text.say("office.marketplace")
		BeginnerOffice.EVENTS: return Text.say("event.menu_button")
		BeginnerOffice.PROMISES: return Text.say("beginner.new_promises_title")
		BeginnerOffice.STEP_OUT: return Text.say("venue.step_out")
	return Text.say("beginner.new_paperwork_title")


static func words_of(key: String) -> String:
	match key:
		BeginnerOffice.RESULTS: return Text.say("beginner.new_results")
		BeginnerOffice.STAFF: return Text.say("beginner.new_staff")
		BeginnerOffice.MARKET: return Text.say("beginner.new_market_near" if RunBeginner.came_near_limit(GameState) else "beginner.new_market")
		BeginnerOffice.EVENTS: return Text.say("beginner.new_events")
		BeginnerOffice.PROMISES: return Text.say("beginner.new_promises")
		BeginnerOffice.STEP_OUT: return Text.say("beginner.new_step")
	return Text.say("beginner.new_paperwork")
