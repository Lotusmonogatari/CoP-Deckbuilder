class_name CampaignPledges
extends Node
## The pledges page (2026-12-26): the campaign's three pledges, the bills that can still be pledged with the warmth each would give, and the area to
## announce one in. CampaignController owns it; the rules are RunPledges.

var _office: Control
var _page: Overlay
var _chips: Callable
var _changed: Callable
## The bill being announced, while its area is chosen.
var _bill := ""


func setup(office: Control, chips: Callable, changed: Callable) -> void:
	name = "CampaignPledges"
	_office = office
	_chips = chips
	_changed = changed
	_page = Overlay.new()
	_page.name = "PledgePanel"
	_page.dismissable = true
	_page.show_back = true
	office.add_child(_page)


## True while there is something to do on the page.
static func has_work() -> bool:
	return RunStreet.campaigning(GameState) and (RunPledges.left(GameState) > 0 or not RunPledges.unplaced(GameState).is_empty())


## The way in, for the level list and the Campaign Office; null outside the campaign or with nothing left to pledge.
func button() -> Button:
	if not has_work():
		return null
	var out := UiKit.action_button(Text.say("pledge.button", {"n": RunPledges.now(GameState).size(), "limit": Levers.whole("pledges_by_player") + 1}), "", open, 110.0)
	out.name = "PledgeButton"
	return out


func open() -> void:
	_bill = ""
	_draw()


func _draw() -> void:
	CampaignLook.begin()
	var look := CampaignViews.look()
	var rows: Array[Control] = []
	if _bill.is_empty():
		rows = _pledge_rows(look)
	else:
		rows.append(UiKit.line(Text.say("pledge.where", {"bill": _bill_name(_bill), "n": RunPledges.warmth_of(GameState, _bill)}), "HeaderLabel"))
		rows.append_array(StreetViews.area_picker(look, _on_area))
		var back := UiKit.action_button(Text.say("ui.back"), "", open, 100.0)
		back.name = "PledgeAreaBack"
		OfficeFrameStyles.dress_card_button(back, look, true)
		rows.append(back)
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": Text.say("pledge.title"), "subtitle": "", "chips": _chips.call(), "rows": rows})
	_page.open_frame(frame, Text.say("ui.back"))
	_office.move_child(_page, _office.get_child_count() - 1)
	CampaignLook.end()


func _bill_name(id: String) -> String:
	return str(DataDB.get_bill(id).get("bill_name", id))


func _pledge_rows(look: Dictionary) -> Array[Control]:
	var how := OfficeFrameStyles.card(look, Text.say("pledge.how_title"))
	for line: String in [Text.say("pledge.how_1"), Text.say("pledge.how_2"),
			Text.say("pledge.how_3", {"kept": StreetViews.signed(Pledges.momentum(1, 0)), "broken": StreetViews.signed(Pledges.momentum(0, 1))})]:
		how.get_node("Column").add_child(UiKit.line(line, "SmallLabel"))
	var rows: Array[Control] = [how]
	var made := OfficeFrameStyles.card(look, Text.say("pledge.made_title"))
	made.name = "PledgesMade"
	var column := made.get_node("Column") as VBoxContainer
	for pledge: Dictionary in RunPledges.now(GameState):
		var id := str(pledge["bill_id"])
		var words := {"bill": _bill_name(id), "area": StreetViews.area_name(str(pledge["area"])) if not str(pledge["area"]).is_empty() else "", "n": int(pledge["warmth"])}
		if str(pledge["area"]).is_empty():
			column.add_child(UiKit.line(Text.say("pledge.party_waits", words), "SmallLabel"))
			column.add_child(_button(look, "Place_" + id, Text.say("pledge.place", {"n": RunPledges.warmth_of(GameState, id)}), id))
		else:
			column.add_child(UiKit.line(Text.say("pledge.party_made" if str(pledge["by"]) == Pledges.BY_PARTY else "pledge.own_made", words), "SmallLabel"))
	if RunPledges.now(GameState).is_empty():
		column.add_child(UiKit.line(Text.say("pledge.none"), "SmallLabel"))
	rows.append(made)
	var left := RunPledges.left(GameState)
	rows.append(UiKit.line(Text.say("pledge.left", {"n": left}) if left > 0 else Text.say("pledge.full"), "HeaderLabel"))
	if left > 0:
		for bill: Dictionary in RunPledges.choices(GameState):
			rows.append(_bill_card(look, bill))
	return rows


func _bill_card(look: Dictionary, bill: Dictionary) -> PanelContainer:
	var id := str(bill["bill_id"])
	var card := OfficeFrameStyles.card(look, _bill_name(id))
	card.name = "PledgeBill_" + id
	card.get_node("Column").add_child(UiKit.line(Text.say("lastcall.bill_left", {"rooms": bill["rooms"], "hours": bill["hours"],
		"place": TravelText.level_badge((bill["level"] as Dictionary).get("location"))}), "SmallLabel"))
	card.get_node("Column").add_child(_button(look, "Pledge_" + id, Text.say("pledge.make", {"n": Pledges.warmth(int(bill["rooms"]))}), id))
	return card


func _button(look: Dictionary, node_name: String, words: String, bill_id: String) -> Button:
	var out := UiKit.action_button(words, "", func() -> void:
		_bill = bill_id
		_draw(), 100.0)
	out.name = node_name
	OfficeFrameStyles.dress_card_button(out, look, true)
	return out


func _on_area(area_id: String) -> void:
	var given := RunPledges.announce(GameState, _bill, area_id)
	_bill = ""
	if given > 0:
		Haptics.confirm()
		SaveManager.autosave()
		_changed.call()
	_draw()


## The lines about the pledges still open, for the Promises panel.
static func open_lines() -> Array[String]:
	var lines: Array[String] = []
	for pledge: Dictionary in RunPledges.still_open(GameState):
		lines.append(Text.say("pledge.promise_row", {"bill": str(DataDB.get_bill(str(pledge["bill_id"])).get("bill_name", ""))}))
	return lines


## What became of pledges, a line for each: at the start of a campaign and at the end of the run.
static func verdict_lines(kept: Array, broken: Array, with_momentum: bool = true) -> Array[String]:
	var lines: Array[String] = []
	for id: String in kept:
		lines.append(Text.say("pledge.kept", {"bill": str(DataDB.get_bill(id).get("bill_name", id))}))
	for id: String in broken:
		lines.append(Text.say("pledge.broken", {"bill": str(DataDB.get_bill(id).get("bill_name", id))}))
	if with_momentum and not lines.is_empty():
		lines.append(Text.say("pledge.start_momentum", {"n": StreetViews.signed(Pledges.momentum(kept.size(), broken.size()))}))
	return lines
