class_name PartyGiftView
extends RefCounted
## The pop-up in which the whip, or a party's leader, gives the player a card (2027-01-01, Cameron): who it is, what they say (the Cards tab's
## Giver Line), and the card itself beside them. What is given is RunPartyCards' business; this only draws it.

const CARD_SCALE := 1.35


## The pop-up's contents, for Overlay.open_card.
static func config(gift: Dictionary) -> Dictionary:
	var card: Dictionary = gift["card"]
	var giver := DataDB.get_opponent(str(gift["giver"]))
	var is_whip := str(card.get("party_step", "")) == RunPartyCards.STEP_DIRECTIVE
	var title := str(giver.get("title", "")) if is_whip else Text.say("party_gift.leader_title", {"party": RunPartyCards.party_name(str(card["party"]))})
	var body: Array[Control] = [UiKit.line(title, "SmallLabel"), _giver_and_card(str(gift["giver"]), card), UiKit.line(str(card.get("giver_line", "")))]
	var where := {"card": str(card.get("name_en", ""))}
	body.append(UiKit.line(Text.say("party_gift.to_inventory", where) if BattleEngine.is_one_use(card) else Text.say("party_gift.to_collection", where), "SmallLabel"))
	return {"tag": Text.say("directive.cue_tag") if is_whip else Text.say("party_gift.tag"), "tag_kind": PopupCardStyles.ACCENT,
		"title": str(giver.get("name", "")), "body": body}


## The giver at full height with the card beside them.
static func _giver_and_card(giver_id: String, card: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.name = "GiftRow"
	row.add_theme_constant_override("separation", 24)
	var picture := PlaceholderArt.new()
	picture.name = "GiverPicture"
	picture.kind = PlaceholderArt.Kind.CHARACTER
	picture.art_id = giver_id
	picture.expression = "neutral"
	picture.show_label = false
	picture.custom_minimum_size = Vector2(0, 760)
	picture.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(picture)
	var face := CardView.new()
	face.name = "GiftCard"
	face.show_card(card)
	face.disabled = true
	face.scale = Vector2(CARD_SCALE, CARD_SCALE)
	var box := Control.new()
	box.custom_minimum_size = Vector2(CardView.WIDTH, CardView.HEIGHT) * CARD_SCALE
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_child(face)
	row.add_child(box)
	return row
