class_name AmendmentOfferCard
extends RefCounted
## The card on the offer to amend a bill (2026-12-23, worded by Cameron): feelings soften from here on, and how each organization and
## party reacts to the tabling. Draws what RunAmendment.offer() hands it; it decides nothing.

const CHIP := 84.0


static func make(offer: Dictionary) -> PanelContainer:
	var look := OfficeFrameStyles.look()
	var card := OfficeFrameStyles.card(look, Text.say("amendment.heading"))
	card.name = "AmendmentCard"
	var column := card.get_node("Column") as VBoxContainer
	var reaction: Dictionary = offer.get("reaction", {})
	column.add_child(_words(Text.say("amendment.reaction"), "AmendmentReaction"))
	column.add_child(OrgChip.row(StanceLines.chip_entries(reaction.get("orgs", {})), true, CHIP))
	var parties := StanceLines.chip_entries(reaction.get("parties", {}))
	if not parties.is_empty():
		column.add_child(_words(Text.say("amendment.parties"), "AmendmentPartiesHead"))
		var party_row := OrgChip.row(parties, true, CHIP)
		party_row.name = "AmendmentParties"
		column.add_child(party_row)
	var why := _refusal(offer)
	if not why.is_empty():
		var note := _words(why, "AmendmentRefusal")
		note.add_theme_color_override("font_color", look["down"])
		column.add_child(note)
	return card


## Why it cannot be tabled, "" when it can.
static func _refusal(offer: Dictionary) -> String:
	match str(offer.get("refusal", "")):
		Amendment.NO_HOURS:
			return Text.say("amendment.no_hours", {"hours": int(offer["hours"]), "left": int(offer["free_hours"])})
		Amendment.LOCKED:
			return Text.say("amendment.locked")
	return ""


static func _words(text: String, node: String, variation: StringName = &"") -> Label:
	var label := UiKit.line(text, variation)
	label.name = node
	label.custom_minimum_size.x = 0.0
	return label
