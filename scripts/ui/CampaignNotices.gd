class_name CampaignNotices
extends Node
## What the campaign asks and tells between levels (2026-12-26): the Last Call page and its warning, a level the campaign set aside, and the halls the
## organizations host, with their terms before and what came of them after. CampaignController owns it; the rules are RunLastCall and RunHall.

var _office: Control
var _page: Overlay
var _card: Overlay
var _chips: Callable
var _on_begin_hall: Callable
var pledges: CampaignPledges
var _all_bills := false
var _after := Callable()


## `on_begin_hall` takes the hall's level row to its briefing.
func setup(office: Control, chips: Callable, on_begin_hall: Callable) -> void:
	name = "CampaignNotices"
	_office = office
	_chips = chips
	_on_begin_hall = on_begin_hall
	_page = _panel("LastCallPanel")
	_card = _panel("CampaignNoticePanel")
	pledges = CampaignPledges.new()
	add_child(pledges)
	pledges.setup(office, chips, func() -> void: pass)
	_card.confirmed.connect(func() -> void:
		var then := _after
		_after = Callable()
		_card.close()
		if then.is_valid():
			then.call())


func _panel(panel_name: String) -> Overlay:
	var panel := Overlay.new()
	panel.name = panel_name
	panel.dismissable = true
	panel.show_back = true
	_office.add_child(panel)
	return panel


# --- What is due when the Office opens -----------------------------------------------------------------------------------------------

## Shows the one notice that is due, if any and nothing else is up. True when a card went up.
func show_due() -> bool:
	RunHall.tick(GameState)
	if RunLevel.is_in_level(GameState) or _something_is_open():
		return false
	var put_away := str(GameState.street.get("aside_told", ""))
	if not put_away.is_empty():
		GameState.street.erase("aside_told")
		_tell(Text.say("lastcall.title"), Text.say("lastcall.aside_title"), [Text.say("lastcall.aside_body", {"level": _aside_name(put_away)})])
		return true
	var held := RunHall.take_result(GameState)
	if not held.is_empty():
		_tell_result(held)
		return true
	var debated := RunDebate.take_result(GameState)
	if not debated.is_empty():
		_tell_debate(debated)
		return true
	var news := RunPledges.take_news(GameState)
	if not news.is_empty():
		_show_pledge_news(news)
		return true
	if RunDebate.is_on(GameState) and not bool(RunStreet._part(GameState, "debate")["told"]):
		RunStreet._part(GameState, "debate")["told"] = true
		show_debate()
		return true
	if RunLastCall.warning_due(GameState):
		RunLastCall.warned(GameState)
		_show_warning()
		return true
	var hall := RunStreet._part(GameState, "hall")
	if not RunHall.invitation(GameState).is_empty() and not bool(hall.get("told", false)) and OS.get_environment("COP_NO_RANDOM_EVENTS").is_empty():
		hall["told"] = true
		show_hall()
		return true
	return false


func _something_is_open() -> bool:
	return _office.get_children().any(func(child: Node) -> bool: return child is Overlay and (child as Overlay).visible)


func _aside_name(level_id: String) -> String:
	var kept: Dictionary = RunLastCall.aside(GameState).get(level_id, {})
	return str(((kept.get("runner", {}) as Dictionary).get("level", {}) as Dictionary).get("description", "")) if not kept.is_empty() else ""


func _tell(tag: String, title: String, lines: Array) -> void:
	var body: Array[Control] = []
	for line: String in lines:
		body.append(UiKit.line(line))
	CampaignLook.begin()
	_card.open_card({"tag": tag, "title": title, "body": body}, "", Text.say("event.continue"))
	CampaignLook.end()


# --- Last Call --------------------------------------------------------------------------------------------------------------------------

## The way in, at the top of the level list, while there is something to choose. Null at any other time.
func last_call_button() -> Button:
	if not RunLastCall.season(GameState):
		return null
	var button := UiKit.action_button(Text.say("lastcall.button", {"date": WeekCalendar.date_label(RunLastCall.open_day(GameState))}), "", open_last_call, 110.0)
	button.name = "LastCallButton"
	return button


func open_last_call() -> void:
	_all_bills = false
	_draw_last_call()


func _draw_last_call() -> void:
	CampaignLook.begin()
	var look := CampaignViews.look()
	var rows: Array[Control] = []
	var what := OfficeFrameStyles.card(look, Text.say("lastcall.how_title"))
	for line: String in [Text.say("lastcall.how_1", {"date": WeekCalendar.date_label(RunLastCall.open_day(GameState))}),
			Text.say("lastcall.how_2", {"count": Levers.whole("last_call_bills")}), Text.say("lastcall.how_3")]:
		what.get_node("Column").add_child(UiKit.line(line, "SmallLabel"))
	rows.append(what)
	var bills := RunLastCall.bills(GameState)
	rows.append(UiKit.line(Text.say("lastcall.count", {"n": RunLastCall.picks(GameState).size(), "limit": Levers.whole("last_call_bills"), "days": RunLastCall.days_to_open(GameState)}), "HeaderLabel"))
	var shown := bills if _all_bills else bills.filter(func(b: Dictionary) -> bool:
		return RunLastCall.picks(GameState).has(b["bill_id"]) or bool(b["begun"]) or bool(b["promised"]) or bills.find(b) < Levers.whole("last_call_bills_shown"))
	for bill: Dictionary in shown:
		rows.append(_bill_card(look, bill))
	if bills.is_empty():
		rows.append(UiKit.line(Text.say("lastcall.none")))
	if shown.size() < bills.size():
		var more := UiKit.action_button(Text.say("lastcall.show_all", {"count": bills.size()}), "", func() -> void:
			_all_bills = true
			_draw_last_call(), 100.0)
		more.name = "ShowAllBills"
		OfficeFrameStyles.dress_card_button(more, look, true)
		rows.append(more)
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": Text.say("lastcall.title"), "subtitle": "", "chips": _chips.call(), "rows": rows})
	_page.open_frame(frame, Text.say("ui.back"))
	_office.move_child(_page, _office.get_child_count() - 1)
	CampaignLook.end()


func _bill_card(look: Dictionary, bill: Dictionary) -> PanelContainer:
	var id := str(bill["bill_id"])
	var card := OfficeFrameStyles.card(look, str(DataDB.get_bill(id).get("bill_name", id)))
	card.name = "Bill_" + id
	var column := card.get_node("Column") as VBoxContainer
	column.add_child(UiKit.line(Text.say("lastcall.bill_left", {"rooms": bill["rooms"], "hours": bill["hours"],
		"place": TravelText.level_badge((bill["level"] as Dictionary).get("location"))}), "SmallLabel"))
	if bool(bill["begun"]):
		column.add_child(UiKit.line(Text.say("lastcall.bill_begun"), "SmallLabel"))
	if bool(bill["promised"]):
		column.add_child(UiKit.line(Text.say("lastcall.bill_promised"), "SmallLabel"))
	var pushed := RunLastCall.picks(GameState).has(id)
	var button := UiKit.action_button(Text.say("lastcall.pushed") if pushed else Text.say("lastcall.push"), RunLastCall.pick_refusal(GameState, id), func() -> void:
		RunLastCall.toggle(GameState, id)
		SaveManager.autosave()
		_draw_last_call(), 100.0)
	button.name = "Push_" + id
	OfficeFrameStyles.dress_card_button(button, look, not button.disabled)
	if pushed:
		OfficeFrameStyles.dress_tab(button, look, true)
	column.add_child(button)
	return card


## Two weeks before the campaign: each pushed bill that is not law yet, by name.
func _show_warning() -> void:
	var lines: Array = [Text.say("lastcall.warn_body", {"date": WeekCalendar.date_label(RunLastCall.open_day(GameState)), "days": RunLastCall.days_to_open(GameState)})]
	for id: String in RunLastCall.unfinished(GameState):
		lines.append(Text.say("lastcall.warn_bill", {"bill": str(DataDB.get_bill(id).get("bill_name", id))}))
	if lines.size() == 1:
		lines.append(Text.say("lastcall.warn_none"))
	_tell(Text.say("lastcall.title"), Text.say("lastcall.warn_title"), lines)


## The levels the campaign set aside, each with its way back in, for the top of the level list.
func aside_rows(on_resumed: Callable) -> Array[Control]:
	var rows: Array[Control] = []
	for level_id: String in RunLastCall.aside(GameState):
		var kept: Dictionary = RunLastCall.aside(GameState)[level_id]
		var box := UiKit.tight_column()
		box.add_child(UiKit.line(_aside_name(level_id)))
		box.add_child(UiKit.line(Text.say("lastcall.aside_row", {"kept": RunLastCall.kept_rooms(kept), "of": int(kept["of"]), "hours": RunLastCall.hours_left(GameState, kept)}), "SmallLabel"))
		var button := UiKit.action_button(Text.say("lastcall.take_up"), RunLastCall.resume_refusal(GameState, level_id), func() -> void:
			if RunLastCall.resume(GameState, level_id):
				on_resumed.call(), 90.0)
		button.name = "TakeUp_" + level_id
		box.add_child(button)
		rows.append(box)
	return rows


# --- Pledges and the debate ---------------------------------------------------------------------------------------------------------

## The campaign has opened: what became of the last pledges, and the one the party has just made.
func _show_pledge_news(news: Dictionary) -> void:
	var body: Array[Control] = []
	for line: String in CampaignPledges.verdict_lines(news["kept"], news["broken"]):
		body.append(UiKit.line(line))
	if not str(news["party_bill"]).is_empty():
		body.append(UiKit.line(Text.say("pledge.news_party", {"bill": str(DataDB.get_bill(str(news["party_bill"])).get("bill_name", ""))})))
	if RunPledges.left(GameState) > 0:
		body.append(UiKit.line(Text.say("pledge.news_more", {"count": RunPledges.left(GameState)}), "SmallLabel"))
	_after = pledges.open
	CampaignLook.begin()
	_card.open_card({"tag": Text.say("pledge.tag"), "title": Text.say("pledge.title"), "body": body}, Text.say("pledge.news_go"), Text.say("hall.later"))
	CampaignLook.end()


## The way into the debate, for the level list and the Campaign Office, while it can be held.
func debate_button() -> Button:
	if not RunDebate.is_on(GameState):
		return null
	var button := UiKit.action_button(Text.say("debate.button", {"name": _rival_name(str(RunStreet._part(GameState, "debate")["rival"]))}), "", show_debate, 110.0)
	button.name = "DebateButton"
	return button


func _rival_name(id: String) -> String:
	return str(RunRivals.row(id).get("name", id))


## The invitation to the debate: who, how it works, and what the rival will bring up.
func show_debate() -> void:
	if not RunDebate.is_on(GameState):
		return
	var rival := str(RunStreet._part(GameState, "debate")["rival"])
	var words := {"name": _rival_name(rival), "party": str(RunRivals.row(rival).get("party", ""))}
	var body: Array[Control] = [UiKit.line(Text.say("debate.invite", words))]
	for line: String in debate_lines():
		body.append(UiKit.line(line, "SmallLabel"))
	var found := RunDebate.material(GameState)
	if str(found["kind"]) != "none":
		body.append(UiKit.line(_material_text(found), "SmallLabel"))
	body.append(UiKit.line(Text.say("debate.terms_result", {"count": Levers.whole("debate_no_show_momentum")}), "SmallLabel"))
	_after = func() -> void: _on_begin_hall.call(RunDebate.level(GameState))
	CampaignLook.begin()
	_card.open_card({"tag": Text.say("debate.tag"), "title": Text.say("debate.level_name", words), "body": body}, Text.say("debate.go"), Text.say("hall.later"))
	CampaignLook.end()
	_office.move_child(_card, _office.get_child_count() - 1)


## How the debate is played, for the invitation and the briefing.
static func debate_lines() -> Array[String]:
	return [Text.say("debate.terms_suit", {"bonus": Levers.whole("debate_suit_bonus"), "rise": Levers.whole("debate_ignored_rise")}), Text.say("debate.terms_turns", {"turns": Levers.whole("debate_turns"),
		"hours": TimeClock.units_for_stage(DataDB.get_stage(RunDebate.STAGE))})]


static func _material_text(found: Dictionary) -> String:
	var words := {"bill": str(DataDB.get_bill(str(found["bill_id"])).get("bill_name", "")) if not str(found["bill_id"]).is_empty() else "",
		"org": str(DataDB.get_booster(str(found["org"])).get("name_en", "")) if not str(found["org"]).is_empty() else ""}
	match str(found["kind"]):
		"pledge": return Text.say("debate.material_pledge", words)
		"promise": return Text.say("debate.material_promise", words)
	return Text.say("debate.material_law", words)


func _tell_debate(result: Dictionary) -> void:
	var points := int(result["points"])
	var words := {"name": _rival_name(str(result["rival"])), "n": StreetViews.signed(points)}
	var lines: Array = [Text.say("debate.result_big", words) if bool(result["big"]) else (Text.say("debate.result_won", words) if points > 0 else Text.say("debate.result_lost", words)),
		Text.say("debate.result_momentum", words)]
	if bool(result["big"]):
		lines.append(Text.say("debate.result_rival", {"name": words["name"], "count": Levers.whole("debate_rival_loss")}))
	_tell(Text.say("debate.tag"), Text.say("debate.level_name", words), lines)


# --- The hosted halls -------------------------------------------------------------------------------------------------------------------

## The open invitation as a button for the level list, or null.
func hall_button() -> Button:
	var host := RunHall.invitation(GameState)
	if host.is_empty():
		return null
	var button := UiKit.action_button(Text.say("hall.button", {"org": _org(host), "date": WeekCalendar.date_label(int(RunStreet._part(GameState, "hall")["until"]))}), "", show_hall, 110.0)
	button.name = "HallButton"
	return button


func _org(id: String) -> String:
	return str(DataDB.get_booster(id).get("name_en", id))


## The invitation, with its terms and what caused each of them.
func show_hall() -> void:
	var host := RunHall.invitation(GameState)
	if host.is_empty():
		return
	var body: Array[Control] = [UiKit.line(Text.say("hall.invite", {"org": _org(host), "date": WeekCalendar.date_label(int(RunStreet._part(GameState, "hall")["until"]))}))]
	for line: String in terms_lines(RunHall.terms(GameState, host)):
		body.append(UiKit.line(line, "SmallLabel"))
	body.append(UiKit.line(Text.say("hall.terms_room", {"turns": Levers.whole("hall_turns"), "hours": RunCalendar.level_hours(GameState, RunHall.level(GameState))}), "SmallLabel"))
	body.append(UiKit.line(Text.say("hall.terms_win", {"area": StreetViews.area_name(RunHall.home_area(GameState, host)), "n": Levers.whole("hall_area_warmth")}), "SmallLabel"))
	_after = func() -> void: _on_begin_hall.call(RunHall.level(GameState))
	CampaignLook.begin()
	_card.open_card({"tag": Text.say("hall.tag"), "title": _org(host), "body": body}, Text.say("hall.go"), Text.say("hall.later"))
	CampaignLook.end()
	_office.move_child(_card, _office.get_child_count() - 1)


## Each law the host recalls with what it does, then where the hall opens.
static func terms_lines(record: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	for law: Dictionary in record["laws"]:
		var words := {"bill": str(DataDB.get_bill(str(law["bill_id"])).get("bill_name", "")), "n": absi(int(law["points"]))}
		lines.append(Text.say("hall.law_liked", words) if bool(law["liked"]) else Text.say("hall.law_disliked", words))
	if lines.is_empty():
		lines.append(Text.say("hall.law_none"))
	elif (record["laws"] as Array).size() > 1:
		var start := int(record["start"])
		lines.append(Text.say("hall.start_higher", {"n": start}) if start > 0 else (Text.say("hall.start_lower", {"n": -start}) if start < 0 else Text.say("hall.start_even")))
	if bool(record["hostile"]):
		lines.append(Text.say("hall.hostile"))
	return lines


func _tell_result(held: Dictionary) -> void:
	var words := {"org": _org(str(held["host"])), "area": StreetViews.area_name(str(held["area"])) if not str(held["area"]).is_empty() else "", "n": Levers.whole("hall_area_warmth")}
	var lines: Array = [Text.say("hall.won", words) if bool(held["won"]) else Text.say("hall.lost", words)]
	if bool(held["won"]) and bool(held["hostile"]):
		lines.append(Text.say("hall.won_hostile", words))
	_tell(Text.say("hall.tag"), str(words["org"]), lines)
