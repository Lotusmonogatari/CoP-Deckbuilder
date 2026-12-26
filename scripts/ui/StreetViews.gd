class_name StreetViews
extends RefCounted
## The pieces of the race and the areas (2026-12-26, Cameron): the six candidates in order, the forecast, an area's card, and election night's
## count. They draw what RunRivals and RunStreet tell them and decide nothing. Every sentence is a Text row.


static func _line(text: String, node_name: String = "", small: bool = true) -> Label:
	var label := UiKit.line(text, "SmallLabel" if small else "")
	if not node_name.is_empty():
		label.name = node_name
	label.custom_minimum_size.x = 0.0
	return label


## "+2", "-1" or "0".
static func signed(value: int) -> String:
	return "%+d" % value if value != 0 else "0"


## A plain 0 to 100 bar in one color, on a faint track.
static func bar(look: Dictionary, value: float, fill_color: Color, node_name: String = "StreetBar") -> Control:
	var track := ColorRect.new()
	track.name = node_name
	var ink: Color = look["ink"]
	track.color = look.get("skin_bar_track", Color(ink.r, ink.g, ink.b, 0.14))
	track.custom_minimum_size = Vector2(0, OfficeFrameStyles.len_px(6.0))
	track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var fill := ColorRect.new()
	fill.name = "Fill"
	fill.color = fill_color
	fill.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	fill.anchor_right = clampf(value / 100.0, 0.0, 1.0)
	fill.offset_right = 0.0
	track.add_child(fill)
	return track


static func band_name(band: String) -> String:
	match band:
		AreaWarmth.HOT: return Text.say("areas.band.hot")
		AreaWarmth.WARM: return Text.say("areas.band.warm")
		AreaWarmth.COOL: return Text.say("areas.band.cool")
	return Text.say("areas.band.cold")


## A band's color, from cold blue to hot red: never the only clue, the word is always beside it.
static func band_color(band: String) -> Color:
	match band:
		AreaWarmth.HOT: return Color(0.80, 0.24, 0.16)
		AreaWarmth.WARM: return Color(0.86, 0.56, 0.18)
		AreaWarmth.COOL: return Color(0.36, 0.60, 0.70)
	return Color(0.36, 0.45, 0.66)


## The player's party color, or a rival's: gray for a party that holds no seats.
static func _party_color(party_name: String) -> Color:
	var party := DataDB.get_party(party_name) if not party_name.is_empty() else {}
	return PartyDisplay.color_for(party) if not party.is_empty() else Color(0.55, 0.55, 0.55)


static func _move_text(value: float, last: float) -> String:
	if last >= 0.5:
		return Text.say("race.up", {"value": roundi(value)})
	if last <= -0.5:
		return Text.say("race.down", {"value": roundi(value)})
	return Text.say("race.same", {"value": roundi(value)})


## The color of a candidate's party: the player's for a blank id.
static func _candidate_color(rival_id: String) -> Color:
	if rival_id.is_empty():
		return _party_color(str(DataDB.player.get("party", "")))
	var rival := RunRivals.row(rival_id)
	return _party_color("" if rival.get("party_id") == null else str(rival["party"]))


## The six candidates in order, strongest first, each with a bar in their party's color, and what the player needs on the night.
static func race_card(look: Dictionary) -> PanelContainer:
	var card := OfficeFrameStyles.card(look, Text.say("race.title"))
	card.name = "RaceCard"
	var column := card.get_node("Column") as VBoxContainer
	column.add_child(_line(Text.say("race.intro")))
	var ordered := RivalStrength.order(RunRivals.standing(GameState), GameState.election_strength)
	for i in ordered.size():
		var entry: Dictionary = ordered[i]
		var id := str(entry["id"])
		if id.is_empty():
			column.add_child(_line(Text.say("race.you", {"place": i + 1, "name": str(DataDB.player.get("name_en", ""))}), "RaceYou", false))
			column.add_child(_line(str(roundi(float(entry["strength"])))))
			column.add_child(bar(look, float(entry["strength"]), _candidate_color(""), "RaceBar_you"))
			continue
		var rival := RunRivals.row(id)
		column.add_child(_line(Text.say("race.row", {"place": i + 1, "name": str(rival["name"]), "party": str(rival["party"])}), "Race_" + id, false))
		column.add_child(_line(_move_text(float(entry["strength"]), float(entry["last"]))))
		column.add_child(bar(look, float(entry["strength"]), _candidate_color(id), "RaceBar_" + id))
	column.add_child(_line(_need_text(), "RaceNeed"))
	return card


## What the player needs on the night, by what the committee has decided so far.
static func _need_text() -> String:
	var places := {"places": Levers.whole("count_list_places")}
	match str(RunCampaign.selection_of(GameState, str(GameState.election_phase()["cycle_id"])).get("outcome", "")):
		Selection.LIST: return Text.say("race.need_list", places)
		Selection.SMD: return Text.say("race.need_district")
		Selection.SMD_SAFETY_NET: return Text.say("race.need_net", places)
	return Text.say("race.need_unknown", places)


# --- The areas -------------------------------------------------------------------------------------------------------------------------

## What Election Day would bring if it were today. Only during the campaign, once the committee has decided.
static func forecast_card(look: Dictionary) -> PanelContainer:
	var cycle := ElectionCycle.cycle_ahead(RunCampaign.campaign_today(GameState), DataDB.election_cycles)
	if cycle.is_empty() or not RunStreet.campaigning(GameState):
		return null
	var record := RunStreet.count(GameState, cycle)
	var card := OfficeFrameStyles.card(look, Text.say("areas.forecast_title"))
	card.name = "ForecastCard"
	var column := card.get_node("Column") as VBoxContainer
	column.add_child(_line(Text.say("areas.forecast_sum", _sum_values(record)), "ForecastSum"))
	var result := Text.say("areas.forecast_lost", {"name": _ahead_of_player(record)})
	if str(record["seat"]) == ElectionOutcome.DISTRICT:
		result = Text.say("areas.forecast_district")
	elif str(record["seat"]) == ElectionOutcome.LIST:
		result = Text.say("areas.forecast_list", {"place": int(record["place"])})
	column.add_child(_line(result, "ForecastResult", false))
	return card


static func _sum_values(record: Dictionary) -> Dictionary:
	return {"strength": roundi(float(record["strength"])), "momentum": signed(int(record["momentum"])), "total": roundi(float(record["total"]))}


## The name of whoever finished right ahead of the player, or of the winner.
static func _ahead_of_player(record: Dictionary) -> String:
	var ordered: Array = record["order"]
	var at := maxi(0, int(record["place"]) - 2)
	return str(RunRivals.row(str((ordered[at] as Dictionary)["id"])).get("name", ""))


static func area_name(area_id: String) -> String:
	return str(RunStreet.area(area_id).get("name", area_id))


## One area: its name, its warmth in words and on a bar.
static func area_card(look: Dictionary, area: Dictionary, on_stand: Callable = Callable(), on_drive: Callable = Callable()) -> PanelContainer:
	var id := str(area["area_id"])
	var warmth := RunStreet.warmth(GameState, id)
	var band := AreaWarmth.band(warmth)
	var card := OfficeFrameStyles.card(look, str(area["name"]))
	card.name = "Area_" + id
	var column := card.get_node("Column") as VBoxContainer
	column.add_child(_line(Text.say("areas.row", {"band": band_name(band), "warmth": roundi(warmth)}), "AreaWarmth"))
	column.add_child(bar(look, warmth, band_color(band), "AreaBar"))
	if on_stand.is_valid():
		var why := RunOuting.refusal(GameState, RunOuting.STAND)
		var stand := StreetParts.button(look, "Stand_" + id, Text.say("street.stand_button") if why.is_empty() else why, on_stand.bind(id))
		stand.disabled = not why.is_empty()
		OfficeFrameStyles.dress_card_button(stand, look, why.is_empty())
		column.add_child(stand)
	if on_drive.is_valid():
		var no := RunDrive.refusal(GameState, id)
		var hours := RunDrive.hours_of(id)
		var words := {"hours": hours, "sites": RunDrive.route(GameState, id).size()}
		var drive := StreetParts.button(look, "Drive_" + id, (Text.say("drive.button_one", words) if hours == 1 else Text.say("drive.button", words)) if no.is_empty() else no, on_drive.bind(id))
		drive.disabled = not no.is_empty()
		OfficeFrameStyles.dress_card_button(drive, look, no.is_empty())
		column.add_child(drive)
	return card


## The Areas tab: the forecast (during the campaign), then the six areas.
static func area_rows(look: Dictionary, on_stand: Callable = Callable(), on_drive: Callable = Callable()) -> Array[Control]:
	var campaigning := RunStreet.campaigning(GameState)
	var rows: Array[Control] = [UiKit.heading(Text.say("areas.title")), _line(Text.say("areas.intro_campaign") if campaigning else Text.say("areas.intro_quiet"))]
	var forecast := forecast_card(look)
	if forecast != null:
		rows.append(forecast)
	rows.append(_line(Text.say("street.intro")))
	if campaigning:
		rows.append(_line(Text.say("drive.intro")))
	rows.append(race_card(look))
	for area: Dictionary in RunStreet.areas(GameState):
		rows.insert(rows.size() - 1, area_card(look, area, on_stand, on_drive if campaigning else Callable()))   # the race comes last
	return rows


## A button for each area, to choose which one something is for.
static func area_picker(look: Dictionary, on_pick: Callable) -> Array[Control]:
	var rows: Array[Control] = [UiKit.heading(Text.say("areas.pick_title"))]
	for area: Dictionary in RunStreet.areas(GameState):
		var id := str(area["area_id"])
		var warmth := RunStreet.warmth(GameState, id)
		var button := Button.new()
		button.name = "AreaPick_" + id
		button.custom_minimum_size = Vector2(0, OfficeFrameStyles.touch_height())
		button.text = Text.say("areas.pick_row", {"area": str(area["name"]), "band": band_name(AreaWarmth.band(warmth)), "warmth": roundi(warmth)})
		OfficeFrameStyles.dress_card_button(button, look, true)
		button.pressed.connect(on_pick.bind(id))
		rows.append(button)
	return rows


# --- Election night ---------------------------------------------------------------------------------------------------------------------

static func _times_text(times: int) -> String:
	if times == 1:
		return Text.say("count.times_once")
	if times == 2:
		return Text.say("count.times_twice")
	return Text.say("count.times_many", {"n": times})


static func _cause_text(cause: String, times: int) -> String:
	match cause:
		RunStreet.CAUSE_DRIVE: return Text.say("count.cause.drive", {"times": _times_text(times)})
		RunStreet.CAUSE_STAND: return Text.say("count.cause.stand", {"times": _times_text(times)})
		RunStreet.CAUSE_ACTION: return Text.say("count.cause.action", {"times": _times_text(times)})
		RunStreet.CAUSE_HALL: return Text.say("count.cause.hall")
		RunStreet.CAUSE_PLEDGE: return Text.say("count.cause.pledge")
	return Text.say("count.cause.none")


static func result_text(record: Dictionary) -> String:
	if str(record["seat"]) == ElectionOutcome.DISTRICT:
		return Text.say("count.result.district")
	if str(record["seat"]) == ElectionOutcome.LIST:
		if bool(record["fell_back"]):
			return Text.say("count.result.fell_back", {"place": int(record["place"])})
		return Text.say("count.result.list", {"place": int(record["place"])})
	return Text.say("count.result.lost")


## Election night's card: the six areas with their reasons, the sum, the six candidates in order, the result, and a word from the strongest rival.
## The rows marked "count_step" are shown one by one by reveal().
static func count_config(look: Dictionary, record: Dictionary) -> Dictionary:
	var body: Array[Control] = [_line(Text.say("count.intro"))]
	for entry: Dictionary in record["areas"]:
		var box := UiKit.tight_column()
		box.name = "Count_" + str(entry["id"])
		box.set_meta("count_step", true)
		var head := _line(Text.say("count.area", {"area": area_name(str(entry["id"])), "band": band_name(str(entry["band"])), "points": signed(int(entry["points"]))}), "", false)
		box.add_child(head)
		box.add_child(_line(_cause_text(str(entry["cause"]), int(entry["times"]))))
		var mark := ColorRect.new()
		mark.color = band_color(str(entry["band"]))
		mark.custom_minimum_size = Vector2(0, OfficeFrameStyles.len_px(3.0))
		box.add_child(mark)
		body.append(box)
	var sum := UiKit.tight_column()
	sum.name = "CountSum"
	sum.set_meta("count_step", true)
	if int(record.get("extra", 0)) != 0:
		sum.add_child(_line(Text.say("count.extra", {"points": signed(int(record["extra"]))})))
	if int(record.get("no_show", 0)) != 0:
		sum.add_child(_line(Text.say("count.no_show", {"points": signed(int(record["no_show"]))})))
	sum.add_child(_line(Text.say("count.sum", _sum_values(record))))
	var ordered: Array = record["order"]
	for i in ordered.size():
		var id := str((ordered[i] as Dictionary)["id"])
		var rival := RunRivals.row(id)
		var who := Text.say("race.you", {"place": i + 1, "name": str(DataDB.player.get("name_en", ""))}) if id.is_empty() \
			else Text.say("race.row", {"place": i + 1, "name": str(rival.get("name", "")), "party": str(rival.get("party", ""))})
		sum.add_child(_line(who))
		sum.add_child(bar(look, float((ordered[i] as Dictionary)["strength"]), _candidate_color(id), "CountBar"))
	body.append(sum)
	var result := UiKit.heading(result_text(record))
	result.name = "CountResult"
	result.set_meta("count_step", true)
	body.append(result)
	var leader := RivalStrength.strongest(ordered.filter(func(o: Dictionary) -> bool: return not str(o["id"]).is_empty()))
	if not leader.is_empty():
		var speaker := RunRivals.row(str(leader["id"]))
		var words := _line(Text.say("count.rival_says", {"name": str(speaker["name"]),
			"line": str(speaker["concedes"]) if int(record["place"]) == 1 else str(speaker["wins"])}), "CountRival")
		words.set_meta("count_step", true)
		body.append(words)
	return {"tag": Text.say("count.tag"), "tag_kind": PopupCardStyles.GOOD if bool(record["seated"]) else PopupCardStyles.ALARM,
		"title": Text.say("count.title"), "body": body, "meta": WeekCalendar.date_label(RunCampaign.campaign_today(GameState))}


## Fades in the rows marked "count_step" one after another, so the areas report in turn. The card stays readable and closable throughout.
static func reveal(config: Dictionary, owner: Node) -> void:
	var step := 0
	for row: Control in config["body"]:
		if not row.has_meta("count_step"):
			continue
		row.modulate.a = 0.0
		var tween := owner.create_tween()
		tween.tween_interval(0.35 + 0.55 * float(step))
		tween.tween_property(row, "modulate:a", 1.0, 0.35)
		step += 1
