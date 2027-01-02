class_name LibraryController
extends Node
## The National Assembly Library's screen (P18, 2026-11-24): the Reference desk page, with Browse the Shelves opening the Codex (there is
## no separate Codex button or tab since 2026-12-07; the Codex has a way back to the desk), and the reader that unrolls a document. VenuesController hands the Library (a venue with a research or read activity) to this; the rules are Codex and
## GameState, the drawing is CodexViews. Every sentence is a Text row or a document's own text.

const TAB_DESK := "desk"
const TAB_CODEX := "codex"
## The desk tab's three views: the desk and the Library's other activities, the list of rooms to ask about, and the reading.
const MODE_DESK := "desk"
const MODE_PICK := "pick"
const MODE_RESULT := "result"

var _venues: Node
var _venue_panel: Overlay
var _reader_panel: Overlay
var _video_panel: Overlay
var _chips: Callable
var _venue_id := ""
var _tab := TAB_DESK
var _mode := MODE_DESK
var _result: Dictionary = {}
## The reader's list: every entry the Codex shows, in its order, as {"id", "category"} (Codex.reading_order); Previous and Next move along it.
var _reader_entries: Array[Dictionary] = []
## Whether the next reading is a rush request (P21 phase E).
var _rush := false


## `venues` is the VenuesController (it spends hours and redraws the Step out button); `chips` is its Callable for the top bar's chips.
func setup(office: Control, venues: Node, venue_panel: Overlay, chips: Callable) -> void:
	name = "LibraryController"
	office.add_child(self)
	_venues = venues
	_venue_panel = venue_panel
	_chips = chips
	_reader_panel = Overlay.new()
	_reader_panel.name = "CodexReaderPanel"
	_reader_panel.show_back = false   # the reader has its own Roll up
	office.add_child(_reader_panel)
	_reader_panel.closed.connect(_on_reader_closed)
	# The full-screen player for a document's video (CodexVideo); added after the reader so it draws over it.
	_video_panel = Overlay.new()
	_video_panel.name = "CodexVideoPanel"
	office.add_child(_video_panel)


## True for a venue this controller draws: one with a Codex or a reference desk.
static func draws(venue_id: String) -> bool:
	for activity: Dictionary in RunVenues.venue_activities_of(GameState, venue_id):
		if str(activity.get("kind", "")) in ["read", "research"]:
			return true
	return false


func close_all() -> void:
	if _reader_panel != null and _reader_panel.visible:
		_reader_panel.close()


## Shows the Library. `tab` picks the tab to start on.
func open(venue_id: String, tab: String = TAB_DESK) -> void:
	_venue_id = venue_id
	_tab = tab
	_mode = MODE_DESK
	_result = {}
	_draw()


func _draw() -> void:
	var venue := RunVenues.venue_row(GameState, _venue_id)
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = []
	var on_back := Callable()   # Back from the Codex, the list of arenas, or a reading leads to the desk; from the desk, to the map
	if _tab == TAB_CODEX:
		rows = _codex_rows(look)
		on_back = _on_tab.bind(TAB_DESK)
	else:
		match _mode:
			MODE_PICK:
				rows = _pick_rows(look)
				on_back = _on_pick_back
			MODE_RESULT:
				rows = _result_rows(look)
				on_back = _on_pick_back   # the reading's way back to the desk
			_:
				rows = _desk_rows(look)
	var frame := OfficeScreenFrame.new()
	frame.setup({
		"title": str(venue.get("name", _venue_id)), "subtitle": UiKit.jp(venue), "chips": _chips.call(),
		"active_tab": _tab, "rows": rows,
	})
	frame.on_back = on_back
	_venue_panel.open_frame(frame)
	if _tab == TAB_CODEX and _codex_search != null:
		_codex_search.bind([frame.body()])


func _on_tab(tab_id: String) -> void:
	_tab = tab_id
	_mode = MODE_DESK
	_result = {}
	_draw()


# --- The Reference desk tab ---------------------------------------------------------------------------------------------------------

func _desk_rows(look: Dictionary) -> Array[Control]:
	var rows: Array[Control] = [UiKit.line(Text.say("desk.intro"), "SmallLabel")]
	var activities := RunVenues.venue_activities_of(GameState, _venue_id)
	# The desk first, then Browse the Shelves, then the rest (Nap, Read about management practices) as they were.
	var ordered: Array = []
	for kind: String in ["research", "read"]:
		for activity: Dictionary in activities:
			if str(activity.get("kind", "")) == kind:
				ordered.append(activity)
	for activity: Dictionary in activities:
		if not ordered.has(activity):
			ordered.append(activity)
	var unread := RunCodex.codex_unread_count(GameState)
	for activity: Dictionary in ordered:
		var card := VenueActivityViews.card(look, activity, _on_card_do)
		# Browse the Shelves is the way into the Codex, so it carries the count of documents not opened yet (the Codex tab used to).
		if str(activity.get("kind", "")) == "read" and unread > 0:
			var fresh := UiKit.line(Text.say("codex.tab_codex_new", {"count": unread}), "SmallLabel")
			fresh.name = "ShelvesNew"
			fresh.custom_minimum_size.x = 0.0
			var column := card.get_node("Column") as VBoxContainer
			column.add_child(fresh)
			column.move_child(fresh, column.get_child_count() - 2)   # above the button
		rows.append(card)
	return rows


## What a card's button does: the desk opens the room list, Browse the Shelves opens the Codex tab, an act is done as before.
func _on_card_do(activity_id: String) -> void:
	match str(RunVenues.venue_activity(GameState, activity_id).get("kind", "")):
		"research":
			_mode = MODE_PICK
			_draw()
		"read":
			var gifts := RunVenues.browse_shelves(GameState, activity_id)
			_on_tab(TAB_CODEX)
			_tell_milestones(gifts)
		_:
			_venues.call("do_activity", activity_id)


## A milestone the visit reached, on its own card over the page; the top bar is drawn again for what it gave.
func _tell_milestones(gifts: Array) -> void:
	if not gifts.is_empty():
		_venues.call("show_milestones_over", gifts)
		_draw()


func _pick_rows(look: Dictionary) -> Array[Control]:
	var rows: Array[Control] = [UiKit.heading(Text.say("desk.pick_heading"))]
	# A rush request (P21 phase E): the reading without its hours, for Political Capital, once a day.
	var rush_why := RunCapital.rush_refusal(GameState)
	var rush_button := Button.new()
	rush_button.name = "RushRequest"
	rush_button.custom_minimum_size = Vector2(0, OfficeFrameStyles.touch_height())
	var rush_label := Text.say("venue.rush_on") if _rush else Text.say("venue.rush_request", {"price": RunCapital.rush_price(GameState)})
	rush_button.text = rush_label if rush_why.is_empty() else "%s · %s" % [rush_label, rush_why]
	rush_button.disabled = not rush_why.is_empty()
	OfficeFrameStyles.dress_card_button(rush_button, look, rush_why.is_empty())
	if rush_why.is_empty():
		rush_button.pressed.connect(_on_rush_toggled)
	rows.append(rush_button)
	rows.append(UiKit.line(Text.say("venue.rush_request_body"), "SmallLabel"))
	var rooms := RunVenues.desk_rooms(GameState)
	if rooms.is_empty():
		rows.append(UiKit.line(Text.say("desk.pick_none")))
	for room: Dictionary in rooms:
		var button := Button.new()
		button.name = "Room_%s_%s" % [str(room["stage_id"]), str(room["level_id"])]
		button.custom_minimum_size = Vector2(0, OfficeFrameStyles.touch_height())
		button.text = Text.say("desk.pick_row", {"stage": str(room["stage"]), "level": str(room["level"])})
		OfficeFrameStyles.dress_card_button(button, look, true)
		button.pressed.connect(_on_pick.bind(str(room["stage_id"]), str(room["level_id"])))
		rows.append(button)
	return rows


func _on_pick_back() -> void:
	_mode = MODE_DESK
	_draw()


func _on_rush_toggled() -> void:
	_rush = not _rush
	_draw()


func _on_pick(stage_id: String, level_id: String) -> void:
	var done := RunVenues.do_research(GameState, stage_id, level_id, _rush)
	_rush = false
	if not bool(done["ok"]):
		_mode = MODE_DESK
		_draw()
		return
	_venues.call("hours_spent")
	_result = done
	_mode = MODE_RESULT
	_draw()
	_tell_milestones(done["gifts"])


## The reading: one card with the tag, what it cost, the room and the six rows, then the tip box.
func _result_rows(look: Dictionary) -> Array[Control]:
	var rows: Array[Control] = []
	var card := OfficeFrameStyles.card(look)
	card.name = "DeskResult"
	var column := card.get_node("Column") as VBoxContainer
	var top := HBoxContainer.new()
	var tag := PanelContainer.new()
	var plate := StyleBoxFlat.new()
	plate.bg_color = look["accent"]
	plate.content_margin_left = ScrollStyle.len_px(9.0)
	plate.content_margin_right = ScrollStyle.len_px(9.0)
	plate.content_margin_top = ScrollStyle.len_px(3.0)
	plate.content_margin_bottom = ScrollStyle.len_px(3.0)
	tag.add_theme_stylebox_override("panel", plate)
	var tag_label := CodexViews.ink_label(Text.say("desk.tag").to_upper(), 11.0, look["on_accent"], true, "", true)
	tag.add_child(tag_label)
	top.add_child(tag)
	var spent := CodexViews.ink_label(Text.say("desk.spent", {"count": _desk_hours(), "limit": _desk_limit()}), 12.0, look["muted"])
	spent.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spent.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.add_child(spent)
	column.add_child(top)
	column.add_child(CodexViews.ink_label(str(_result.get("stage", "")), 19.0, look["ink"], true, "DeskStage"))
	column.add_child(CodexViews.ink_label(Text.say("desk.room_line", {"level": str(_result.get("level", "")),
		"number": int(_result.get("number", 1)), "total": int(_result.get("total", 1))}), 12.0, look["muted"], false, "DeskRoomLine"))
	column.add_child(CodexViews.reading_rows(_result.get("reading", []), look["ink"], look["muted"]))
	rows.append(card)
	rows.append(CodexViews.desk_tip_box(str(_result.get("stage", "")), str(_result.get("suit", "")), int(_result.get("days", 14)), look))
	return rows


func _desk_hours() -> int:
	return int(VenueRules.visit_cost(RunVenues.desk_activity(GameState))["hours"])


func _desk_limit() -> int:
	return int(RunVenues.desk_activity(GameState).get("per_day", 1))


# --- The Codex tab -------------------------------------------------------------------------------------------------------------------

func _codex_rows(look: Dictionary) -> Array[Control]:
	var rows: Array[Control] = [UiKit.line(Text.say("codex.intro"), "SmallLabel")]
	_codex_search = ListSearch.make(_codex_query)
	_codex_search.query_changed.connect(_on_codex_query)
	rows.append(_codex_search)
	var room_ids := RunCodex.room_file_ids(GameState)
	var categories := Codex.categories(RunCodex.documents(GameState), not room_ids.is_empty())
	if categories.is_empty():
		rows.append(UiKit.line(Text.say("codex.empty")))
		return rows
	for category: String in categories:
		if category == Codex.ROOM_FILES:
			rows.append(_search_heading(CodexViews.category_heading(_category_name(category), Text.say("codex.count_room_files", {"count": room_ids.size()}))))
			for stage_id: String in room_ids:
				var room_row := _room_file_row(stage_id)
				rows.append(_found_by(CodexViews.closed_scroll(room_row, _on_open_room_file), "%s %s" % [room_row["title"], _category_name(category)]))
			continue
		# Only what has been found is listed (Cameron, 2026-12-07); a category with nothing found yet is left out, and its heading counts
		# what is there, never how many are missing.
		var found_docs: Array = Codex.in_category(RunCodex.documents(GameState), category).filter(_is_found)
		if found_docs.is_empty():
			continue
		rows.append(_search_heading(CodexViews.category_heading(_category_name(category), Text.say("codex.count_found", {"found": found_docs.size()}))))
		for doc: Dictionary in found_docs:
			var doc_row := _doc_row(doc)
			rows.append(_found_by(CodexViews.closed_scroll(doc_row, _on_open_doc), "%s %s" % [doc_row["title"], _category_name(category)]))
	if rows.size() == 2:
		rows.append(UiKit.line(Text.say("codex.empty")))
	return rows


## What was typed in the documents' search box, kept while the list is drawn again (after reading one).
var _codex_query := ""
var _codex_search: ListSearch


func _on_codex_query(text: String) -> void:
	_codex_query = text


func _search_heading(heading: Control) -> Control:
	heading.set_meta(ListSearch.HEADING_META, true)
	return heading


## Marks a document row with the words the search box looks through (its title and its category).
func _found_by(row: Control, words: String) -> Control:
	row.set_meta(ListSearch.TEXT_META, words)
	return row


func _is_found(doc: Variant) -> bool:
	return RunCodex.codex_state(GameState, str(doc["doc_id"] if doc is Dictionary else doc)) != "sealed"


func _category_name(category: String) -> String:
	match category:
		"room_file": return Text.say("codex.category_room_file")
		"party_platform": return Text.say("codex.category_party_platform")
		"ne3": return Text.say("codex.category_ne3")
		"songs": return Text.say("codex.category_songs")
		"history": return Text.say("codex.category_history")
		"minister_profile": return Text.say("codex.category_minister_profile")
		"law": return Text.say("codex.category_law")
		"failed_bill": return Text.say("codex.category_failed_bill")
		"record": return Text.say("codex.category_record")
		"organization": return Text.say("codex.category_organization")
		"place": return Text.say("codex.category_place")
		"performer": return Text.say("codex.category_performer")
	return category


func _room_file_row(stage_id: String) -> Dictionary:
	var days := RunCodex.room_file_days_left(GameState, stage_id)
	var file := RunCodex.room_file(GameState, stage_id)
	return {"id": stage_id, "node": "RoomFile_" + stage_id, "title": str(DataDB.get_stage(stage_id).get("name_en", stage_id)),
		"line": Text.say("codex.from_desk_last") if days <= 1 else Text.say("codex.from_desk", {"days": days}),
		"state": "read" if bool(file.get("read", false)) else "new"}


func _doc_row(doc: Dictionary) -> Dictionary:
	var id := str(doc["doc_id"])
	var state := RunCodex.codex_state(GameState, id)
	var line := ""
	match str(doc.get("unlock", "")):
		"start": line = Text.say("codex.from_start")
		"own_party": line = Text.say("codex.from_party")
		"line": line = Text.say("codex.from_line")
		"law": line = Text.say("codex.from_law")
		Codex.PERFORMANCE: line = Text.say("codex.from_performance")
	return {"id": id, "node": "Doc_" + id, "title": str(doc.get("title", "")), "line": line, "state": state}


# --- The reader ----------------------------------------------------------------------------------------------------------------------

func _on_open_doc(doc_id: String) -> void:
	_reader_entries = Codex.reading_order(RunCodex.documents(GameState), RunCodex.room_file_ids(GameState), _is_found)
	_show_reader(doc_id)


func _on_open_room_file(stage_id: String) -> void:
	_on_open_doc(stage_id)


## Unrolls one document (reading it the first time pays the XP once) with Previous, Roll up and Next.
func _show_reader(id: String) -> void:
	var ids: Array = _reader_entries.map(func(entry: Dictionary) -> String: return str(entry["id"]))
	var at := ids.find(id)
	var category := str(_reader_entries[at]["category"]) if at >= 0 else ""
	var is_room := category == Codex.ROOM_FILES
	if is_room:
		RunCodex.room_file_read(GameState, id)
	elif RunCodex.codex_read(GameState, id) > 0:
		_venues.call("hours_spent")   # the XP shows in the chips
	var look := OfficeFrameStyles.look()
	# The scroll hangs on a dimmed copy of the style's ground; the line above it is light on a dark ground and dark on a light one.
	var ground: Color = (look["ground"] as Color).lerp(Color.BLACK, 0.5)
	var on_ground := Color(0.94, 0.94, 0.92, 0.85) if ground.get_luminance() < 0.5 else Color(0.1, 0.1, 0.1, 0.85)
	var doc := _room_file_doc(id, look) if is_room else _document_doc(id)
	var neighbours := Codex.neighbours(ids, id)
	# The top line says where the entry sits in its own category (3 of 22 found there), though the arrows go on into the next one.
	var in_category := _reader_entries.filter(func(entry: Dictionary) -> bool: return str(entry["category"]) == category)
	var number := in_category.map(func(entry: Dictionary) -> String: return str(entry["id"])).find(id) + 1
	var rows: Array[Control] = []
	var header := CodexViews.ink_label(Text.say("codex.reader_header", {"category": _category_name(category).to_upper(), "number": number,
		"total": in_category.size()}), 12.0, on_ground, false, "ReaderHeader")
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rows.append(header)
	rows.append(CodexViews.reader(doc))
	var videos: Array[String] = []   # a Room file has none
	if not is_room:
		videos = _videos_of(id)
	if videos.size() == 1:
		rows.append(_reader_button("ReaderWatch", Text.say("codex.watch"), true, true,
			CodexVideo.play.bind(_video_panel, videos[0], str(doc.get("title", "")))))
	elif videos.size() > 1:
		# One button for each clip, in a row under the page.
		var watch_row := HBoxContainer.new()
		watch_row.name = "ReaderWatchRow"
		watch_row.add_theme_constant_override("separation", int(ScrollStyle.len_px(8.0)))
		for index in videos.size():
			watch_row.add_child(_reader_button("ReaderWatch%d" % (index + 1), Text.say("codex.watch_dance", {"number": index + 1}), true, true,
				CodexVideo.play.bind(_video_panel, videos[index], str(doc.get("title", "")))))
		rows.append(watch_row)
	var buttons := HBoxContainer.new()
	buttons.name = "ReaderButtons"
	buttons.add_theme_constant_override("separation", int(ScrollStyle.len_px(8.0)))
	buttons.add_child(_reader_button("ReaderPrevious", Text.say("codex.previous"), false, not str(neighbours["previous"]).is_empty(),
		_show_reader.bind(str(neighbours["previous"]))))
	buttons.add_child(_reader_button("ReaderRollUp", Text.say("codex.roll_up"), true, true, _reader_panel.close))
	buttons.add_child(_reader_button("ReaderNext", Text.say("codex.next"), false, not str(neighbours["next"]).is_empty(),
		_show_reader.bind(str(neighbours["next"]))))
	rows.append(buttons)
	_reader_panel.open("", rows, "", "")
	_reader_panel.set_ground(ground)


func _reader_button(node_name: String, text: String, primary: bool, enabled: bool, action: Callable) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, OfficeFrameStyles.touch_height())
	button.disabled = not enabled
	LevelBriefingStyles.dress_button(button, OfficeFrameStyles.look(), primary, enabled)
	if enabled:
		button.pressed.connect(Haptics.confirm)
		button.pressed.connect(action)
	return button


func _document_doc(doc_id: String) -> Dictionary:
	var doc := RunCodex.codex_find_row(GameState, doc_id)
	var paragraphs: Array = []
	for paragraph: String in str(doc.get("body", "")).split("\n\n"):
		if not paragraph.strip_edges().is_empty():
			paragraphs.append(paragraph.strip_edges())
	var result := {"kicker": str(doc.get("kicker", "")), "title": str(doc.get("title", "")), "title_jp": UiKit.jp(doc, "title_jp"),
		"paragraphs": paragraphs, "footer": ""}
	var poster := CodexVideo.posters(_videos_of(doc_id))
	if poster != null:
		result["extra"] = poster
	# A law's page carries the record of its vote (2026-12-24); a page the Library makes itself sums the bill up above it.
	var law := LawRecord.record_for(doc, RunCodex.documents(GameState), GameState.statute_book)
	if not law.is_empty() and poster == null:
		var bill: Dictionary = DataDB.floor_votes.get(str(law["bill_id"]), {})
		if bool(law.get("amended", false)):
			bill = Amendment.amended(bill)
		if bool(doc.get("made", false)):
			result["kicker"] = _category_name(str(doc["category"]))
			result["paragraphs"] = LawRecordView.summary(bill)
		result["extra"] = LawRecordView.build(law, bill)
	return result


## The clips of a document's Video column the player may watch; one with no file yet is left out, and with none the reader shows no Watch button.
func _videos_of(doc_id: String) -> Array[String]:
	return Codex.open_clips(RunCodex.codex_find_row(GameState, doc_id), GameState.performances_watched).filter(CodexVideo.has_video)


func _room_file_doc(stage_id: String, look: Dictionary) -> Dictionary:
	var file := RunCodex.room_file(GameState, stage_id)
	var stage := DataDB.get_stage(stage_id)
	var jp := UiKit.jp(stage)
	var days := RunCodex.room_file_days_left(GameState, stage_id)
	var date := RunCodex.day_date_text(GameState, int(file.get("day", 0)))
	var level := str(DataDB.get_level(str(file.get("level_id", ""))).get("description", ""))
	return {"kicker": Text.say("codex.room_kicker", {"jp": jp}) if not jp.is_empty() else Text.say("codex.room_kicker_plain"),
		"title": str(stage.get("name_en", stage_id)), "title_jp": "",
		"subtitle": Text.say("desk.room_line", {"level": level, "number": int(file.get("number", 1)), "total": int(file.get("total", 1))}),
		"paragraphs": [Text.say("codex.room_intro")],
		"extra": CodexViews.reading_rows(file.get("reading", []), ScrollStyle.colour("ink"), ScrollStyle.colour("muted")),
		"footer": Text.say("codex.room_footer_last", {"date": date}) if days <= 1 else Text.say("codex.room_footer", {"date": date, "days": days})}


## Rolling up redraws the Codex under it, so NEW marks and the unread count are today's.
func _on_reader_closed() -> void:
	if _venue_panel.visible and _tab == TAB_CODEX:
		_draw()
