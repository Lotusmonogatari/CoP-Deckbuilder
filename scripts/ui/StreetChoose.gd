class_name StreetChoose
extends RefCounted
## The rows of the two pages before a street game (2026-12-26): where, when and who; and what goes in the box. They draw what RunOuting tells them and
## report presses through the callables they are given.


static func _tag(look: Dictionary, text: String) -> Label:
	var out := StreetParts.label(text, 12.0, look["on_accent"], "Heading")
	out.add_theme_stylebox_override("normal", StreetParts.flat_box(look["accent"], look["accent"], 1.0, 4.0))
	out.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return out


## A pressable box with a column inside; red when chosen.
static func _tile(look: Dictionary, node_name: String, chosen: bool, enabled: bool, on_press: Callable) -> Button:
	var tile := Button.new()
	tile.name = node_name
	tile.disabled = not enabled
	tile.focus_mode = Control.FOCUS_NONE
	tile.clip_contents = true
	var box := StreetParts.flat_box(look["accent"] if chosen else look["card"], look["hot"] if chosen else look["ink"], 3.0 if chosen else 1.5, 4.0)
	if not enabled:
		box.bg_color = (look["card"] as Color).lerp(look["ground"], 0.6)
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		tile.add_theme_stylebox_override(state, box)
	tile.pressed.connect(on_press)
	return tile


static func ink_on(look: Dictionary, chosen: bool) -> Color:
	return look["on_accent"] if chosen else look["ink"]


## Which of the two games to play at the stand, side by side, each with what it is in a line.
static func game_rows(look: Dictionary, picked: String, on_pick: Callable) -> Array[Control]:
	var row := HBoxContainer.new()
	row.name = "Games"
	row.add_theme_constant_override("separation", 16)
	for game: Array in [["speech", Text.say("street.speech.name"), Text.say("street.speech.about")], ["pavement", Text.say("street.pavement.name"), Text.say("street.pavement.about")]]:
		var chosen := str(game[0]) == picked
		var tile := _tile(look, "Game_" + str(game[0]), chosen, true, on_pick.bind(str(game[0])))
		tile.custom_minimum_size = Vector2(0, 236)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(tile)
		var column := VBoxContainer.new()
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		tile.add_child(column)
		column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 16)
		column.add_child(StreetParts.wrapped(str(game[1]), 13.5, ink_on(look, chosen), "GameName"))
		column.add_child(StreetParts.wrapped(str(game[2]), 10.5, ink_on(look, chosen), "GameAbout"))
	return [row]


## How big a crowd to expect, in a word.
static func crowd_word(gs: Node, site: Dictionary, time_id: String) -> String:
	if RunOuting.crowd_percent(gs, site, time_id) <= 0:
		return Text.say("street.closed")
	var draws := RunStand.crowd(gs, site, time_id)
	var most := 0
	for row: Dictionary in DataDB.times_of_day:
		most = maxi(most, int(row["speech_start"]))
	var share := float(draws["start"]) / maxf(1.0, most)
	if share >= 0.95:
		return Text.say("street.crowd.largest")
	if share >= 0.7:
		return Text.say("street.crowd.large")
	return Text.say("street.crowd.medium") if share >= 0.45 else Text.say("street.crowd.small")


## Where: the area's six sites, two to a row, each with its painting.
static func where_rows(look: Dictionary, area: Dictionary, picked: String, on_pick: Callable) -> Array[Control]:
	var grid := GridContainer.new()
	grid.name = "Sites"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	for id: String in area["sites"]:
		var site := RunStreet.site(id)
		var chosen := id == picked
		var tile := _tile(look, "Site_" + id, chosen, true, on_pick.bind(id))
		tile.custom_minimum_size = Vector2(0, 270)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var picture := TextureRect.new()
		picture.texture = load(StreetScenes.path_for(site, GameState.protagonist_id, GameState.current_month()))
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		picture.clip_contents = true
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(picture)
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
		picture.offset_bottom = -96.0
		var words := StreetParts.wrapped(str(site["name"]), 10.5, ink_on(look, chosen), "SiteName")
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tile.add_child(words)
		words.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		words.offset_top = -94.0
		words.offset_left = 6.0
		words.offset_right = -6.0
		grid.add_child(tile)
	return [_tag(look, Text.say("street.choose.where")), grid]


## Who tends to stand at a site, and whether it has a roof.
static func site_note(gs: Node, site: Dictionary) -> String:
	var known := RunOuting.known_orgs(gs, str(site["area_id"]))
	var names: Array[String] = []
	for org: String in site.get("regulars", []):
		if known.has(org):
			names.append(str(DataDB.get_booster(org).get("name_en", "")))
	var roof := Text.say("street.site.sheltered") if RunOuting.sheltered(site) else Text.say("street.site.open")
	return "%s %s" % [roof, Text.say("street.site.regulars", {"names": ", ".join(names)}) if not names.is_empty() else Text.say("street.site.regulars_unknown")]


## When: the four hours with their weather, the crowd and what they cost.
static func when_rows(look: Dictionary, gs: Node, site: Dictionary, picked: String, on_pick: Callable) -> Array[Control]:
	var rows: Array[Control] = [_tag(look, Text.say("street.choose.when"))]
	for time: Dictionary in DataDB.times_of_day:
		var id := str(time["time_id"])
		var chosen := id == picked
		var closed := RunOuting.crowd_percent(gs, site, id) <= 0
		var why := RunOuting.refusal(gs, "", int(time["hours"]))
		var tile := _tile(look, "Time_" + id, chosen, not closed and why.is_empty(), on_pick.bind(id))
		tile.custom_minimum_size = Vector2(0, 148)
		var line := HBoxContainer.new()
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 16)
		tile.add_child(line)
		var left := VBoxContainer.new()
		left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		left.alignment = BoxContainer.ALIGNMENT_CENTER
		left.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(left)
		left.add_child(StreetParts.label(str(time["name"]), 13.5, ink_on(look, chosen), "TimeName"))
		var weather := str(RunOuting.weather(gs, id).get("name", ""))
		if StreetWeather.is_dark(id, gs.current_month()):
			weather = Text.say("street.weather_dark", {"weather": weather})
		left.add_child(StreetParts.label(Text.say("street.time_line", {"clock": str(time["clock"]), "weather": weather}), 11.0, ink_on(look, chosen), "TimeLine"))
		var right := VBoxContainer.new()
		right.alignment = BoxContainer.ALIGNMENT_CENTER
		right.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(right)
		var hours := int(time["hours"])
		for text: String in [crowd_word(gs, site, id) if why.is_empty() else why, Text.say("street.hours_one") if hours == 1 else Text.say("street.hours", {"hours": hours})]:
			var word := StreetParts.label(text, 11.0, ink_on(look, chosen))
			word.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			right.add_child(word)
		rows.append(tile)
	return rows


## Who comes along: every campaign staff member, with why not when they cannot. Those who can are picked already; a tap leaves one behind.
static func who_rows(look: Dictionary, gs: Node, time_id: String, picked: Array[String], on_pick: Callable) -> Array[Control]:
	var rows: Array[Control] = [_tag(look, Text.say("street.choose.who"))]
	var team := RunOuting.team(gs)
	if team.is_empty():
		rows.append(StreetParts.wrapped(Text.say("street.staff.nobody"), 11.5, look["on_ground"], "NobodyHired"))
		return rows
	for entry: Dictionary in team:
		var id := str(entry["member"]["staff_id"])
		var why := RunOuting.staff_refusal(entry, time_id)
		var chosen := picked.has(id)
		var tile := _tile(look, "Staff_" + id, chosen, why.is_empty(), on_pick.bind(id))
		tile.custom_minimum_size = Vector2(0, 148)
		var column := VBoxContainer.new()
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 16)
		tile.add_child(column)
		column.add_child(StreetParts.label(Text.say("street.person", {"name": str(entry["row"]["name"]), "title": str(entry["row"]["role"])}), 12.5, ink_on(look, chosen), "StaffName"))
		column.add_child(StreetParts.label(why if not why.is_empty() else role_help(str(entry["row"]["role"])), 10.5, ink_on(look, chosen), "StaffHelp"))
		rows.append(tile)
	return rows


static func role_help(role: String) -> String:
	match role:
		RunOuting.ROLE_ORGANIZER: return Text.say("street.help.organizer")
		RunOuting.ROLE_FUNDRAISER: return Text.say("street.help.fundraiser")
	return Text.say("street.help.announcer")


# --- The box ----------------------------------------------------------------------------------------------------------------------------

## The packing page: what the box can hold, everything the player holds that could go in it with less and more buttons, and the supplies the campaign
## fund buys. `had` is what the area has had before; `tastes` the known groups' likes for an item, in words.
static func pack_rows(look: Dictionary, gs: Node, area_id: String, box: Dictionary, on_change: Callable, on_buy: Callable) -> Array[Control]:
	var limits := RunOuting.load_limits(gs)
	var rows: Array[Control] = [StreetParts.wrapped(Text.say("street.pack.limits", {"gifts": limits["gifts"], "kinds": limits["kinds"], "tissues": limits["tissues"],
		"posters": limits["posters"]}), 11.5, look["on_ground"], "PackLimits")]
	var supplies := RunOuting.supplies()
	var items := RunOuting.packable(gs)
	for supply: Dictionary in supplies:
		if not items.has(supply):
			items.push_front(supply)
	items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return supplies.has(a) and not supplies.has(b))
	for item: Dictionary in items:
		rows.append(_pack_card(look, gs, area_id, box, item, on_change, on_buy))
	if items.size() == supplies.size():
		rows.append(StreetParts.wrapped(Text.say("street.pack.no_gifts"), 11.0, look["on_ground"], "NoGifts"))
	return rows


static func _pack_card(look: Dictionary, gs: Node, area_id: String, box: Dictionary, item: Dictionary, on_change: Callable, on_buy: Callable) -> Control:
	var id := str(item["item_id"])
	var card := OfficeFrameStyles.card(look)
	card.name = "Pack_" + id
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 18)
	card.get_node("Column").add_child(line)
	var icon := PlaceholderArt.new()
	icon.kind = PlaceholderArt.Kind.ICON
	icon.art_id = str(item.get("icon", ""))
	icon.show_label = false
	icon.custom_minimum_size = Vector2(130, 130)
	line.add_child(icon)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(words)
	words.add_child(StreetParts.wrapped(str(item["name"]), 12.5, look["ink"], "ItemName"))
	var held := RunInventory.item_count(gs, id)
	words.add_child(StreetParts.wrapped(Text.say("street.pack.held", {"held": held}), 10.5, look["muted"], "Held"))
	words.add_child(StreetParts.wrapped(_taste_line(gs, area_id, item), 10.5, look["muted"], "Tastes"))
	var count := int(box.get(id, 0))
	line.add_child(_step_button(look, "Less_" + id, "−", count > 0, on_change.bind(id, -1)))
	var shown := StreetParts.label(str(count), 17.0, look["ink"], "InBox")
	shown.custom_minimum_size.x = 60.0
	shown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shown.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(shown)
	line.add_child(_step_button(look, "More_" + id, "+", RunOuting.room_for(gs, id, box) > 0, on_change.bind(id, 1)))
	if not StreetGifts.use_of(item).is_empty():
		var why := RunOuting.supply_refusal(gs, item)
		var buy := StreetParts.button(look, "Buy_" + id, Text.say("street.pack.buy", {"count": int(item["pack_size"]), "yen": int(item["campaign_price"])}) if why.is_empty() else why, on_buy.bind(id))
		buy.disabled = not why.is_empty()
		OfficeFrameStyles.dress_card_button(buy, look, why.is_empty())
		card.get_node("Column").add_child(buy)
	return card


static func _step_button(look: Dictionary, node_name: String, sign: String, enabled: bool, on_press: Callable) -> Button:
	var out := StreetParts.button(look, node_name, sign, on_press, 100.0)
	out.disabled = not enabled
	out.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	OfficeFrameStyles.dress_card_button(out, look, enabled)
	return out


## Who in the area would like it, among the groups the player knows; or that the area has had it.
static func _taste_line(gs: Node, area_id: String, item: Dictionary) -> String:
	match StreetGifts.use_of(item):
		StreetGifts.TISSUES: return Text.say("street.pack.tissues")
		StreetGifts.WARMERS: return Text.say("street.pack.warmers")
		StreetGifts.POSTERS: return Text.say("street.pack.posters")
	if ((gs.street.get("gifts", {}) as Dictionary).get(area_id, []) as Array).has(str(item["item_id"])):
		return Text.say("street.pack.had")
	var likes: Array[String] = []
	for org: String in RunOuting.known_orgs(gs, area_id):
		for row: Dictionary in DataDB.organization_tastes:
			if str(row["booster_id"]) == org and StreetGifts.reaction(item, row, 0, false) == StreetGifts.LIKED:
				likes.append(str(DataDB.get_booster(org).get("name_en", "")))
	return Text.say("street.pack.liked_by", {"names": ", ".join(likes.slice(0, 3))}) if not likes.is_empty() else Text.say("street.pack.liked_unknown")
