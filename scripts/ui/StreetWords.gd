class_name StreetWords
extends RefCounted
## The spoken lines and small labels the street games share (2026-12-26). Every sentence is a Text row asked for by its own key.


## What someone with no organization says to a suit; `n` picks which of the three.
static func reply(suit: String, liked: bool, n: int) -> String:
	var lines: Array[String] = []
	match suit:
		"Earnest":
			if liked:
				lines = [Text.say("street.reply.earnest.liked_1"), Text.say("street.reply.earnest.liked_2"), Text.say("street.reply.earnest.liked_3")]
			else:
				lines = [Text.say("street.reply.earnest.not_liked_1"), Text.say("street.reply.earnest.not_liked_2"), Text.say("street.reply.earnest.not_liked_3")]
		"Emotional":
			if liked:
				lines = [Text.say("street.reply.emotional.liked_1"), Text.say("street.reply.emotional.liked_2"), Text.say("street.reply.emotional.liked_3")]
			else:
				lines = [Text.say("street.reply.emotional.not_liked_1"), Text.say("street.reply.emotional.not_liked_2"), Text.say("street.reply.emotional.not_liked_3")]
		"Appeal":
			if liked:
				lines = [Text.say("street.reply.appeal.liked_1"), Text.say("street.reply.appeal.liked_2"), Text.say("street.reply.appeal.liked_3")]
			else:
				lines = [Text.say("street.reply.appeal.not_liked_1"), Text.say("street.reply.appeal.not_liked_2"), Text.say("street.reply.appeal.not_liked_3")]
		"Data Driven":
			if liked:
				lines = [Text.say("street.reply.data_driven.liked_1"), Text.say("street.reply.data_driven.liked_2"), Text.say("street.reply.data_driven.liked_3")]
			else:
				lines = [Text.say("street.reply.data_driven.not_liked_1"), Text.say("street.reply.data_driven.not_liked_2"), Text.say("street.reply.data_driven.not_liked_3")]
		"Divisive":
			if liked:
				lines = [Text.say("street.reply.divisive.liked_1"), Text.say("street.reply.divisive.liked_2"), Text.say("street.reply.divisive.liked_3")]
			else:
				lines = [Text.say("street.reply.divisive.not_liked_1"), Text.say("street.reply.divisive.not_liked_2"), Text.say("street.reply.divisive.not_liked_3")]
		"Duplicitous":
			if liked:
				lines = [Text.say("street.reply.duplicitous.liked_1"), Text.say("street.reply.duplicitous.liked_2"), Text.say("street.reply.duplicitous.liked_3")]
			else:
				lines = [Text.say("street.reply.duplicitous.not_liked_1"), Text.say("street.reply.duplicitous.not_liked_2"), Text.say("street.reply.duplicitous.not_liked_3")]
	return lines[absi(n) % lines.size()] if not lines.is_empty() else ""


## "Gen Tsukamoto, Fisherman", and under it "Fisheries Cooperative · prefers Earnest" once the player knows the group.
static func about(person: Dictionary) -> String:
	var line := Text.say("street.person", {"name": str(person["name"]), "title": str(person["title"])})
	var org := str(person["org"])
	if not org.is_empty() and bool(person["known"]):
		line += "\n" + Text.say("street.prefers", {"organization": str(DataDB.get_booster(org).get("name_en", "")), "suit": str(person["suit"])})
	return line


## The megaphone's tile: like an item's, with nothing to run out.
static func tool_tile(look: Dictionary, node_name: String, icon_id: String, enabled: bool) -> Button:
	var tile := _tile(look, icon_id, false, enabled)
	tile.name = node_name
	return tile


## A tile of the box: the item's icon and how many are left.
static func item_tile(look: Dictionary, item_id: String, count: int, chosen: bool, enabled: bool) -> Button:
	var item := DataDB.get_shop_item(item_id)
	var tile := _tile(look, str(item.get("icon", "")), chosen, enabled)
	tile.name = "Item_" + item_id
	if not ResourceLoader.exists("%s%s.png" % [ArtLoader.folder("icon"), str(item.get("icon", ""))]):
		# Its picture is not drawn yet, so the tile says what it is.
		var words := StreetParts.wrapped(str(item.get("name", "")), 7.0, Color.WHITE, "ItemWords")
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 14)
		tile.add_child(words)
	tile.tooltip_text = str(item.get("name", ""))
	var left := StreetParts.label(str(count), 11.0, Color.WHITE, "Count")
	left.add_theme_stylebox_override("normal", StreetParts.flat_box(look["hot"], look["hot"], 1.0, 2.0))
	left.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	left.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	left.grow_vertical = Control.GROW_DIRECTION_BEGIN
	tile.add_child(left)
	return tile


static func _tile(look: Dictionary, icon_id: String, chosen: bool, enabled: bool) -> Button:
	var tile := Button.new()
	tile.custom_minimum_size = Vector2(156, 156)
	tile.focus_mode = Control.FOCUS_NONE
	tile.disabled = not enabled
	var box := StreetParts.flat_box(look["accent"] if chosen else look["card"], look["hot"] if chosen else look["ink"], 2.5 if chosen else 1.5, 3.0)
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		tile.add_theme_stylebox_override(state, box)
	var icon := PlaceholderArt.new()
	icon.name = "Icon"
	icon.kind = PlaceholderArt.Kind.ICON
	icon.art_id = icon_id
	icon.show_label = false
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	icon.modulate.a = 1.0 if enabled else 0.55
	tile.add_child(icon)
	return tile


static func reaction_name(reaction: String) -> String:
	match reaction:
		StreetGifts.LIKED: return Text.say("street.taste.likes")
		StreetGifts.DISLIKED: return Text.say("street.taste.dislikes")
	return Text.say("street.taste.fine")


## The word over a person's head for what is in the player's hand: "?" when the player cannot tell ("" given).
static func show_taste(view: StreetPersonView, reaction: String) -> void:
	match reaction:
		"": view.show_word("?", Color(0.35, 0.33, 0.30))
		StreetGifts.LIKED: view.show_word(reaction_name(reaction), Color(0.16, 0.42, 0.20))
		StreetGifts.DISLIKED: view.show_word(reaction_name(reaction), Color(0.62, 0.14, 0.11))
		_: view.show_word(reaction_name(reaction), Color(0.45, 0.40, 0.30))


## After something was given: the word and what it was worth, "Likes +3".
static func show_verdict(view: StreetPersonView, reaction: String, warmth: int) -> void:
	show_taste(view, reaction)
	view.show_word("%s %s" % [reaction_name(reaction), StreetViews.signed(warmth)], Color(0.16, 0.42, 0.20) if reaction == StreetGifts.LIKED
		else (Color(0.62, 0.14, 0.11) if reaction == StreetGifts.DISLIKED else Color(0.45, 0.40, 0.30)))


## "Tsukamoto likes the Moka Pot: Warmth +3. Fisheries Cooperative +2."
static func gift_line(person: Dictionary, item_id: String, done: Dictionary) -> String:
	var words := {"name": str(person["name"]), "item": str(DataDB.get_shop_item(item_id)["name"]), "warmth": StreetViews.signed(int(done["warmth"]))}
	var line := ""
	match str(done["reaction"]):
		StreetGifts.LIKED: line = Text.say("street.gave.liked", words)
		StreetGifts.DISLIKED: line = Text.say("street.gave.disliked", words)
		_: line = Text.say("street.gave.fine", words)
	for org: String in done["standing"]:
		line += " " + Text.say("street.gave.standing", {"organization": str(DataDB.get_booster(org).get("name_en", org)), "delta": StreetViews.signed(int(done["standing"][org]))})
	return line
