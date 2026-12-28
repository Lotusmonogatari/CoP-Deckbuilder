class_name AmendmentOfferCard
extends RefCounted
## The card on the offer to amend a bill: one line, and how each organization and then each party reacts to the tabling (2026-12-28, Cameron:
## no other words, and icons large and uncovered enough to recognize). Draws what RunAmendment.offer() hands it; it decides nothing.

const CHIP := 144.0
const GAP := 12


static func make(offer: Dictionary) -> PanelContainer:
	var look := OfficeFrameStyles.look()
	var card := OfficeFrameStyles.card(look)
	card.name = "AmendmentCard"
	var column := card.get_node("Column") as VBoxContainer
	var reaction: Dictionary = offer.get("reaction", {})
	column.add_child(_words(Text.say("amendment.reaction"), "AmendmentReaction"))
	var shifts := HFlowContainer.new()
	shifts.name = "AmendmentShifts"
	shifts.add_theme_constant_override("h_separation", GAP)
	shifts.add_theme_constant_override("v_separation", GAP)
	for group: String in ["orgs", "parties"]:
		for entry: Dictionary in OrgChip.sorted(StanceLines.chip_entries(reaction.get(group, {}))):
			shifts.add_child(OrgChip.clear(str(entry["id"]), int(entry["delta"]), CHIP, look))
	column.add_child(shifts)
	# Only when it cannot be tabled: a button that cannot be pressed says why (Information Standard 2).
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


static func _words(text: String, node: String) -> Label:
	var label := UiKit.line(text)
	label.name = node
	label.custom_minimum_size.x = 0.0
	return label
