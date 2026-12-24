class_name LawRecordView
extends RefCounted
## Draws a decided bill's record on the Library's scroll (LawRecord, 2026-12-24, Cameron): the result, the final vote as three bars locked as
## they stood, how the player voted, and how both sides took it. Everything is in the scroll's own ink.


## What a page made by the Library says above the record: what the bill does and the points on each side, as [heading, text] pairs.
static func summary(bill: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for part: Array in [["dossier.what", "bill_description"], ["dossier.case_for", "case_for"], ["dossier.case_against", "case_against"]]:
		var words: Variant = bill.get(part[1])
		if words != null and not str(words).strip_edges().is_empty():
			out.append("%s: %s" % [Text.say(str(part[0])), str(words)])
	return out


static func build(law: Dictionary, bill: Dictionary) -> Control:
	var column := VBoxContainer.new()
	column.name = "LawRecord"
	column.add_theme_constant_override("separation", int(ScrollStyle.len_px(8.0)))
	var passed := bool(law.get("passed", false))
	_line(column, Text.say("record.law_marker_passed" if passed else "record.law_marker_failed"), 20.0, "ink", "Result", true)
	if int(law.get("enacted_day", -1)) >= 0:
		_line(column, Text.say("law_record.decided", {"date": RunCodex.day_date_text(GameState, int(law["enacted_day"]))}), 12.0, "muted", "Decided")
	if StatuteBook.is_overturned(law):
		_line(column, Text.say("law_record.overturned", {"date": RunCodex.day_date_text(GameState, int(law["overturned_day"]))}), 14.0, "ink", "Overturned", true)
	var totals := [int(law.get("yes", 0)), int(law.get("no", 0)), int(law.get("abstain", 0))]
	if int(law.get("yes_needed", 0)) > 0:
		_line(column, Text.say("floor_vote.req_line", {"requirement": VoteWords.requirement_label(str(law.get("requirement", ""))),
			"needed": int(law["yes_needed"]), "house": totals[0] + totals[1] + totals[2]}), 12.0, "muted", "Needed")
	if bool(law.get("amended", false)) and bill.get("amendment_text") != null:
		_line(column, Text.say("law_record.amended", {"text": str(bill["amendment_text"])}), 14.0, "ink", "Amended")
	_line(column, Text.say("law_record.vote_heading"), 16.0, "ink", "VoteHeading", true)
	var labels := [Text.say("law_record.aye", {"votes": totals[0]}), Text.say("law_record.nay", {"votes": totals[1]}),
		Text.say("law_record.abstain", {"votes": totals[2]})]
	for bucket in 3:
		_add_bar(column, law, bucket, labels[bucket], totals[bucket])
	_line(column, _player_line(law), 14.0, "ink", "PlayerVote")
	if bool(law.get("flipped_by_influence", false)):
		_line(column, Text.say("record.law_flipped"), 14.0, "ink", "Flipped")
	var reactions := reaction_lines(law, bill)
	if not reactions.is_empty():
		_line(column, Text.say("law_record.reaction_heading"), 16.0, "ink", "ReactionHeading", true)
		for line: String in reactions:
			_line(column, line, 14.0, "ink", "Reaction")
	return column


static func _player_line(law: Dictionary) -> String:
	if bool(law.get("absent", false)):
		return Text.say("law_record.absent")
	return Text.say("record.law_voted", {"vote": VoteWords.vote_word(str(law.get("player_vote", "")))})


## One bucket: its name and count, the bar by party, and the parties in words. A result saved before the parties were kept draws one plain bar.
static func _add_bar(column: VBoxContainer, law: Dictionary, bucket: int, label: String, total: int) -> void:
	_line(column, label, 14.0, "ink", "BarLabel%d" % bucket, true)
	var segments: Array[Dictionary] = []
	var names: Array[String] = []
	var parties: Dictionary = law.get("parties", {})
	for party_id: String in parties.keys():
		var votes := int((parties[party_id] as Array)[bucket])
		if votes <= 0:
			continue
		var party := DataDB.get_party_by_id(party_id)
		segments.append({"color": PartyDisplay.color_for(party), "votes": votes, "label": ""})
		names.append(Text.say("law_record.party_votes", {"party": str(party.get("name", party_id)), "votes": votes}))
	if parties.is_empty() and total > 0:
		segments.append({"color": [VoteProjectionBars.AYE, VoteProjectionBars.NAY, VoteProjectionBars.ABSTAIN][bucket], "votes": total, "label": ""})
	var bar := PartyVoteBar.new()
	bar.name = "Bar%d" % bucket
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.show_segments(segments)
	column.add_child(bar)
	if not names.is_empty():
		_line(column, " · ".join(PackedStringArray(names)), 12.0, "muted", "BarParties%d" % bucket)


## How the bill's friends and its critics took the result, one line each; a side with nobody to name says nothing.
static func reaction_lines(law: Dictionary, bill: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var voices := LawRecord.voices(bill, BillStance.sides(bill, DataDB.law_effects, RunStance._party_tier_booster_ids(GameState)))
	var pick := LawRecord.wording(str(law.get("bill_id", "")))
	for side: String in ["for", "against"]:
		var party := DataDB.get_party_by_id(str(voices[side]["party"]))
		var organization := DataDB.get_booster(str(voices[side]["organization"]))
		var passed := bool(law.get("passed", false))
		if party.is_empty() and organization.is_empty():
			continue
		if organization.is_empty():
			out.append(_party_alone(passed, side == "for", {"party": str(party.get("name", ""))}))
			continue
		if party.is_empty():   # a bill no party opposes still has its critics
			var critic := {"organization": str(organization.get("name_en", ""))}
			out.append(Text.say("law_record.passed_against_org", critic) if passed else Text.say("law_record.failed_against_org", critic))
			continue
		out.append(_reaction(passed, side == "for", pick,
			{"party": str(party.get("name", "")), "organization": str(organization.get("name_en", ""))}))
	return out


static func _party_alone(passed: bool, supporter: bool, words: Dictionary) -> String:
	if supporter:
		return Text.say("law_record.passed_for_party", words) if passed else Text.say("law_record.failed_for_party", words)
	return Text.say("law_record.passed_against_party", words) if passed else Text.say("law_record.failed_against_party", words)


static func _reaction(passed: bool, supporter: bool, pick: int, words: Dictionary) -> String:
	if passed and supporter:
		match pick:
			1: return Text.say("law_record.passed_for_1", words)
			2: return Text.say("law_record.passed_for_2", words)
		return Text.say("law_record.passed_for_3", words)
	if passed:
		match pick:
			1: return Text.say("law_record.passed_against_1", words)
			2: return Text.say("law_record.passed_against_2", words)
		return Text.say("law_record.passed_against_3", words)
	if supporter:
		match pick:
			1: return Text.say("law_record.failed_for_1", words)
			2: return Text.say("law_record.failed_for_2", words)
		return Text.say("law_record.failed_for_3", words)
	match pick:
		1: return Text.say("law_record.failed_against_1", words)
		2: return Text.say("law_record.failed_against_2", words)
	return Text.say("law_record.failed_against_3", words)


static func _line(column: VBoxContainer, text: String, size: float, colour: String, node_name: String, display: bool = false) -> void:
	column.add_child(CodexViews.ink_label(text, size, ScrollStyle.colour(colour), display, node_name))
