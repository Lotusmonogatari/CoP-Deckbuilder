class_name InternationalView
extends RefCounted
## The International page (2026-12-24, from Cameron's mock-up): how close Yezo stands to other countries, what the player's party gains
## from it, who else wants what, and what moved it. Draws InternationalModel; decides nothing.


## The first tab: what the party gains this week, one card for each country, and the latest news. `open_bar` is called with a bar's id.
static func overview_cards(look: Dictionary, open_bar: Callable) -> Array[Control]:
	var rows: Array[Control] = [_payout_card(look)]
	for bar_id: String in InternationalModel.bar_ids():
		var bar := InternationalModel.bar(bar_id)
		var card := bar_card(look, bar)
		card.get_node("Column").add_child(_button(look, "Open_" + bar_id, Text.say("bars.open"), open_bar.bind(bar_id)))
		rows.append(card)
	return rows


## One country's own tab: the bar, what each range is called, who wants what, and what moved it.
## `flights` is called with `look` and draws the card that plans a trip there.
static func detail_cards(look: Dictionary, bar_id: String, flights: Callable = Callable()) -> Array[Control]:
	var bar := InternationalModel.bar(bar_id)
	var rows: Array[Control] = [bar_card(look, bar)]
	if flights.is_valid() and not RunTrips.is_abroad(GameState):
		rows.append(flights.call(look))
	rows.append(_bands_card(look, bar))
	var extremes := InternationalModel.extremes(bar_id)
	if not extremes.is_empty():
		rows.append(_extremes_card(look, extremes))
	var reward := RunPurchases.city_look_package(bar_id)
	if not reward.is_empty():
		var card := OfficeFrameStyles.card(look, Text.say("bars.look_heading"))
		card.name = "BarLook"
		var owned: bool = GameState.owned_cosmetic_packages.has(str(reward["package_id"]))
		_add_line(card, Text.say("bars.look_owned" if owned else "bars.look_waits", {"name": CosmeticPieces.field(reward, "name_en"),
			"count": Levers.whole("city_look_alignment_needed")}))
		rows.append(card)
	rows.append(_wishes_card(look, "BarParties", Text.say("bars.parties_heading"), InternationalModel.wishes(bar_id, AlignmentBars.PARTY)))
	rows.append(_wishes_card(look, "BarOrganizations", Text.say("bars.organizations_heading"), InternationalModel.wishes(bar_id, AlignmentBars.ORGANIZATION)))
	var latest := InternationalModel.latest_moment(bar_id)
	if not latest.is_empty():
		var news := OfficeFrameStyles.card(look, Text.say("bars.news_heading"))
		news.name = "BarNews"
		_add_line(news, str(latest["text"]))
		_add_line(news, Text.say("bars.news_change", {"country": str(bar["country"]), "change": "%+d" % int(latest["change"])}), true)
		rows.append(news)
	rows.append(_history_card(look, bar))
	return rows


## The bar itself: name, city, number and band, the meter, and what the player's party wants of it.
static func bar_card(look: Dictionary, bar: Dictionary) -> Control:
	var card := OfficeFrameStyles.card(look, str(bar["name"]))
	card.name = "Bar_" + str(bar["bar_id"])
	var column := card.get_node("Column") as VBoxContainer
	var goal: Dictionary = bar["goal"]
	var stopped := RunExtremes.drift_stopped(GameState, str(bar["bar_id"]))
	var badge := "bars.not_visited"
	if bool(bar["visited"]):
		badge = "bars.in_range" if bool(bar["in_range"]) else "bars.out_of_range"
	if not bool(bar["visited"]) or not goal.is_empty():
		var chip := _chip(look, Text.say(badge))
		chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		column.add_child(chip)
	var numbers := HBoxContainer.new()
	numbers.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(10.0)))
	var value := _label(str(int(bar["value"])), "HeaderLabel")
	value.name = "BarValue"
	_one_line(value)
	value.add_theme_font_size_override("font_size", OfficeFrameStyles.px(LevelBriefingStyles.SIZE_BIG + 6.0))
	numbers.add_child(OrgChip.picture(str(bar["bar_id"]), 84.0))
	numbers.add_child(value)
	var band := _label(str(bar["band"]))
	band.name = "BarBand"
	band.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	band.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	numbers.add_child(band)
	column.add_child(numbers)
	column.add_child(AlignmentMeter.make(look, bar))
	if not goal.is_empty():
		_add_line(card, Text.say("bars.party_wants", {"min": int(goal["min"]), "max": int(goal["max"])}))
		if int(bar["need"]) != 0:
			_add_line(card, Text.say("bars.need_rise" if int(bar["need"]) > 0 else "bars.need_fall", {"count": absi(int(bar["need"]))}))
	if not bool(bar["visited"]):
		_add_line(card, Text.say("bars.visit_pays" if stopped else "bars.at_rest", {"city": str(bar["city"])}), true)
	if stopped:
		_add_line(card, Text.say("bars.no_drift"), true)
	var near := InternationalModel.near_extreme(str(bar["bar_id"]))
	if not near.is_empty():
		_add_line(card, Text.say("bars.near_extreme", {"band": str(near["band"]), "count": int(near["points"])}))
	return card


## What waits at each end of the bar: the question and the bill it brings, whether they are open, or what the law passed there does.
static func _extremes_card(look: Dictionary, extremes: Array[Dictionary]) -> Control:
	var card := OfficeFrameStyles.card(look, Text.say("bars.extremes_heading"))
	card.name = "BarExtremes"
	for extreme: Dictionary in extremes:
		card.get_node("Column").add_child(_pair(str(extreme["band"]), Text.say("bars.range", {"min": int(extreme["min"]), "max": int(extreme["max"])}), look, false))
		for line: String in extreme["lines"]:
			_add_line(card, line, true)
	return card


## What the player's party gains from each country in its range, and how many are in range now.
static func _payout_card(look: Dictionary) -> Control:
	var card := OfficeFrameStyles.card(look, Text.say("bars.payout_heading"))
	card.name = "BarPayout"
	var in_range := 0
	var total := {"party": 0, "funds": 0, "organizations": {}}
	for bar_id: String in InternationalModel.bar_ids():
		var bar := InternationalModel.bar(bar_id)
		if not bool(bar["visited"]) or not bool(bar["in_range"]):
			continue
		in_range += 1
		total["party"] += int(bar["pay"]["party"])
		total["funds"] += int(bar["pay"]["funds"])
		for id: String in bar["pay"]["organizations"]:
			total["organizations"][id] = int((total["organizations"] as Dictionary).get(id, 0)) + int(bar["pay"]["organizations"][id])
	_add_line(card, Text.say("bars.payout_hint"))
	if in_range == 0:
		_add_line(card, Text.say("bars.payout_none"), true)
		return card
	var chips := HFlowContainer.new()
	chips.name = "PayoutChips"
	chips.add_theme_constant_override("h_separation", int(OfficeFrameStyles.len_px(6.0)))
	chips.add_theme_constant_override("v_separation", int(OfficeFrameStyles.len_px(6.0)))
	for part: String in pay_parts(total):
		chips.add_child(_chip(look, part))
	card.get_node("Column").add_child(chips)
	return card


## What a week pays, as short pieces: "Party support +5", "Funds +5,000円", "Party Headquarters +5".
static func pay_parts(pay: Dictionary) -> Array[String]:
	var parts: Array[String] = []
	for named: Array in [["Party support", int(pay["party"])], ["Funds", int(pay["funds"])]]:
		if int(named[1]) != 0:
			parts.append(Text.say("bars.pay_part", {"name": str(named[0]), "change": Phrase.meta_amount(str(named[0]), int(named[1]), true)}))
	for id: String in pay["organizations"]:
		parts.append(Text.say("bars.pay_part", {"name": str(DataDB.get_booster(id).get("name_en", id)), "change": "%+d" % int(pay["organizations"][id])}))
	return parts


static func _bands_card(look: Dictionary, bar: Dictionary) -> Control:
	var card := OfficeFrameStyles.card(look, Text.say("bars.bands_heading"))
	card.name = "BarBands"
	for band: Dictionary in bar["bands"]:
		card.get_node("Column").add_child(_pair(str(band["band"]), Text.say("bars.range", {"min": int(band["min"]), "max": int(band["max"])}),
			look, str(band["band"]) == str(bar["band"])))
	return card


## The parties or the organizations with the range each wants; the ones satisfied now are marked in the style's rise colour.
static func _wishes_card(look: Dictionary, node: String, heading: String, wishes: Array[Dictionary]) -> Control:
	var card := OfficeFrameStyles.card(look, heading)
	card.name = node
	_add_line(card, Text.say("bars.parties_hint" if node == "BarParties" else "bars.organizations_hint"), true)
	for wish: Dictionary in wishes:
		var row := _pair(str(wish["name"]), Text.say("bars.range", {"min": int(wish["min"]), "max": int(wish["max"])}), look, bool(wish["in_range"]))
		row.name = "Wish_" + str(wish["id"])
		card.get_node("Column").add_child(row)
	return card


static func _history_card(look: Dictionary, bar: Dictionary) -> Control:
	var card := OfficeFrameStyles.card(look, Text.say("bars.history_heading"))
	card.name = "BarHistory"
	var shown := (bar["history"] as Array).slice(0, Levers.whole("bar_history_shown"))
	if shown.is_empty():
		_add_line(card, Text.say("bars.history_none"), true)
	for entry: Dictionary in shown:
		var line := InternationalModel.history_line(entry)
		var row := _pair(str(line["text"]), "%+d" % int(line["change"]), look, false)
		(row.get_child(1) as Label).add_theme_color_override("font_color", look["up"] if int(line["change"]) > 0 else look["down"])
		card.get_node("Column").add_child(row)
	return card


## A name on the left and a short value on the right; `strong` marks a row that holds now.
static func _pair(left: String, right: String, look: Dictionary, strong: bool) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(10.0)))
	var name := _label(left)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name)
	var value := _label(right)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_one_line(value)
	row.add_child(value)
	if strong:
		for label: Label in [name, value]:
			label.add_theme_color_override("font_color", look["up"])
		name.text = Text.say("bars.now", {"name": left})
	return row


## A badge that stays on one line (the frame wraps every label that is not marked).
static func _chip(look: Dictionary, text: String) -> Control:
	var chip := OfficeFrameStyles.chip(look, text)
	_one_line(chip.find_child("ChipText", true, false) as Label)
	return chip


static func _one_line(label: Label) -> void:
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.set_meta(UiKit.ONE_LINE_META, true)


static func _add_line(card: Control, text: String, small: bool = false) -> void:
	card.get_node("Column").add_child(_label(text, "SmallLabel" if small else ""))


static func _label(text: String, variation: String = "") -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.theme_type_variation = variation
	return label


static func _button(look: Dictionary, node: String, text: String, on_press: Callable) -> Button:
	var button := Button.new()
	button.name = node
	button.text = text
	OfficeFrameStyles.dress_card_button(button, look)
	button.custom_minimum_size = Vector2(OfficeFrameStyles.len_px(120.0), OfficeFrameStyles.touch_height())
	button.size_flags_horizontal = Control.SIZE_SHRINK_END
	button.pressed.connect(Haptics.confirm)
	button.pressed.connect(on_press)
	return button


## The card on Reputation's Overview tab that leads here.
static func link_card(look: Dictionary, on_press: Callable) -> Control:
	var ids := InternationalModel.bar_ids()
	var card := OfficeFrameStyles.card(look, Text.say("bars.title"))
	card.name = "OverviewInternational"
	for bar_id: String in ids:
		var bar := InternationalModel.bar(bar_id)
		var row := _pair(str(bar["name"]), Text.say("bars.value_band", {"value": int(bar["value"]), "band": str(bar["band"])}), look, false)
		row.name = "Country_" + bar_id
		row.add_child(OrgChip.picture(bar_id, OfficeFrameStyles.len_px(22.0)))   # beside its name, like the parties above it (2026-12-27)
		row.move_child(row.get_child(-1), 0)
		card.get_node("Column").add_child(row)
	card.get_node("Column").add_child(_button(look, "OpenInternational", Text.say("bars.open"), on_press))
	return card
