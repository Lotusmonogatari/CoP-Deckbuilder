class_name StreetDrivePage
extends RefCounted
## The page before a drive (2026-12-26): how long it is, today's stops in order with what the Announcer knows about their noise, and who may be out.


static func rows(look: Dictionary, gs: Node, area_id: String) -> Array[Control]:
	var out: Array[Control] = []
	var route := RunDrive.route(gs, area_id)
	var hours := RunDrive.hours_of(area_id)
	out.append(StreetParts.wrapped(Text.say("drive.page.length_one", {"sites": route.size()}) if hours == 1 else Text.say("drive.page.length", {"hours": hours, "sites": route.size()}),
		12.5, look["on_ground"], "DriveLength"))
	var card := OfficeFrameStyles.card(look, Text.say("drive.page.route"))
	card.name = "RouteCard"
	var column := card.get_node("Column")
	var knows := RunDrive.noise_knowledge(gs)
	var quiet := 0
	for i in route.size():
		var site := RunStreet.site(str(route[i]))
		quiet += 1 if RunDrive.quiet(site) else 0
		column.add_child(_stop_row(look, gs, i + 1, site, knows))
	if knows == "count":
		column.add_child(StreetParts.wrapped(Text.say("drive.page.quiet_count", {"count": quiet}), 11.0, look["muted"], "QuietCount"))
	elif knows.is_empty():
		column.add_child(StreetParts.wrapped(Text.say("drive.page.quiet_unknown"), 11.0, look["muted"], "QuietUnknown"))
	out.append(card)
	var who := OfficeFrameStyles.card(look, Text.say("drive.page.who"))
	who.name = "WhoCard"
	var names: Array[String] = []
	for org: String in RunOuting.known_orgs(gs, area_id):
		names.append(str(DataDB.get_booster(org).get("name_en", "")))
	who.get_node("Column").add_child(StreetParts.wrapped(", ".join(names) + "." if not names.is_empty() else Text.say("drive.page.who_unknown"), 11.5, look["ink"], "WhoNames"))
	out.append(who)
	return out


static func _stop_row(look: Dictionary, gs: Node, n: int, site: Dictionary, knows: String) -> Control:
	var row := HBoxContainer.new()
	row.name = "Stop_%d" % n
	row.add_theme_constant_override("separation", 18)
	var picture := TextureRect.new()
	picture.texture = load(StreetScenes.path_for(site, gs.protagonist_id, gs.current_month()))
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.clip_contents = true
	picture.custom_minimum_size = Vector2(220, 130)
	row.add_child(picture)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(words)
	words.add_child(StreetParts.wrapped(Text.say("drive.page.stop", {"n": n, "site": str(site["name"])}), 12.5, look["ink"]))
	var note := ""
	if knows == "limits":
		note = Text.say("drive.page.limit", {"limit": int(site["noise_limit"])})
	elif knows == "which" and RunDrive.quiet(site):
		note = Text.say("drive.page.quiet")
	if not note.is_empty():
		words.add_child(StreetParts.wrapped(note, 11.0, look["muted"], "NoiseNote"))
	return row


## After the drive: one line for each stop.
static func stops_card(look: Dictionary, record: Dictionary) -> Control:
	var card := OfficeFrameStyles.card(look, Text.say("drive.end.stops"))
	card.name = "StopsCard"
	for stop: Dictionary in record["stops"]:
		var column := card.get_node("Column")
		var worth := int(stop["warmth"])
		column.add_child(StreetParts.wrapped(Text.say("drive.end.stop", {"site": str(RunStreet.site(str(stop["site"]))["name"]), "warmth": StreetViews.signed(worth)}), 12.0,
			look["up"] if worth > 0 else (look["down"] if worth < 0 else look["ink"])))
		column.add_child(StreetParts.wrapped(Text.say("drive.end.tally", {"liked": int(stop["liked"]), "fine": int(stop["fine"]), "disliked": int(stop["disliked"]),
			"nothing": unserved(stop), "heard": int(stop["heard"])}), 10.5, look["muted"]))
	return card


static func unserved(stop: Dictionary) -> int:
	return int(stop["people"]) - int(stop["liked"]) - int(stop["fine"]) - int(stop["disliked"])


## What to try next time: a street that got too loud with people still waiting, gifts they disliked, an empty box, or a better mix.
static func next_time(record: Dictionary) -> String:
	for stop: Dictionary in record["stops"]:
		if bool(stop["limit_reached"]) and unserved(stop) > 0:
			return Text.say("drive.end.tip_loud", {"site": str(RunStreet.site(str(stop["site"]))["name"])})
	var gifts: Array = record.get("gifts", [])
	if gifts.any(func(g: Dictionary) -> bool: return str(g["reaction"]) == StreetGifts.DISLIKED):
		return Text.say("drive.end.tip_dislike")
	if (record.get("box", {}) as Dictionary).is_empty():
		return Text.say("drive.end.tip_box")
	if not gifts.any(func(g: Dictionary) -> bool: return StreetGifts.is_gift(DataDB.get_shop_item(str(g["item"])))):
		return Text.say("street.end.tip_gifts")
	return Text.say("drive.end.tip_variety")
