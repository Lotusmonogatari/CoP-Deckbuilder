class_name AmendmentOfferCard
extends RefCounted
## The card on the offer to amend a bill (2026-12-23): what the amendment does, what tabling and carrying it lead to, and what losing it
## does to standing, with whom. Draws what RunAmendment.offer() hands it; it decides nothing.

const CHIP := 84.0


static func make(offer: Dictionary) -> PanelContainer:
	var look := OfficeFrameStyles.look()
	var card := OfficeFrameStyles.card(look, Text.say("amendment.heading"))
	card.name = "AmendmentCard"
	var column := card.get_node("Column") as VBoxContainer
	column.add_child(_words(str(offer.get("text", "")), "AmendmentText"))
	column.add_child(_words(Text.say("amendment.tabled", {"points": Levers.whole("amendment_tabled_organization_move"),
		"usual": Levers.whole("stance_vote_delta")}), "AmendmentTabled", &"SmallLabel"))
	column.add_child(_words(Text.say("amendment.win", {"vote": Levers.whole("amendment_carried_organization_move"),
		"law": Levers.whole("amendment_law_effect")}), "AmendmentWin", &"SmallLabel"))
	var loss: Dictionary = offer.get("loss", {})
	column.add_child(_words(Text.say("amendment.lose", {"points": Levers.whole("amendment_loss_standing")}), "AmendmentLose", &"SmallLabel"))
	column.add_child(OrgChip.row(StanceLines.chip_entries(loss.get("orgs", {})), true, CHIP))
	column.add_child(_words(CauseLines.join(StanceLines.party_changes(loss.get("parties", {}))), "AmendmentParties", &"SmallLabel"))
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
