class_name StanceLines
extends RefCounted
## The words for a bill level's stance (BillStance, 2026-10-18): whose bill it
## is, where the player's party stands, who is with and against the player, and
## what a vote would do. Every sentence is a Text-tab row; this only picks and
## fills them. Lives in the UI folder because it reads Text and DataDB.


## The lean as the player knows it: "Support" or "Oppose".
static func lean_name(lean: String) -> String:
	return Text.say("stance.support" if lean == BillStance.SUPPORT else "stance.oppose")


## The two lines the Level Intro screen shows before the lean choice: whose
## bill it is, and where the player's own party stands on it.
static func intro_lines(bill: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	var proponent := DataDB.get_party_by_id(str(bill.get("proponent_party", "")))
	if not proponent.is_empty():
		lines.append(Text.say("level_intro.bill_proponent", {
			"bill": str(bill.get("bill_name", "")), "party": str(proponent.get("name", ""))}))
	var own := RunParties.own_party_id(GameState)
	for position: Dictionary in bill.get("positions", []):
		if str(position.get("party_id", "")) != own:
			continue
		var key := "level_intro.party_neutral"
		match str(position.get("disposition", "")):
			"Supportive": key = "level_intro.party_supports"
			"Opposed": key = "level_intro.party_opposes"
		lines.append(Text.say(key, {"party": str(DataDB.player.get("party", ""))}))
	return lines


## "Your stance: Oppose. With you: ... Against you: ..." for the bill in the
## run's current stance.
static func stance_line() -> String:
	var lean := RunStance.stance_lean(GameState)
	if lean.is_empty():
		return ""
	var sides := RunStance.stance_sides(GameState)
	var mine := BillStance.my_side(sides, lean)
	var theirs := BillStance.other_side(sides, lean)
	if mine.is_empty() and theirs.is_empty():
		return Text.say("level_intro.stance_alone", {"lean": lean_name(lean)})
	return Text.say("level_intro.stance_head", {"lean": lean_name(lean)})


## The chip rows under the stance sentence: who is with the player and who is
## against, each under a short heading. Empty with no stance or nobody on a side.
static func stance_chip_rows(centered: bool = false) -> Array[Control]:
	var rows: Array[Control] = []
	var lean := RunStance.stance_lean(GameState)
	if lean.is_empty():
		return rows
	var sides := RunStance.stance_sides(GameState)
	for group: Array in [[BillStance.my_side(sides, lean), true, "stance.with_you"],
			[BillStance.other_side(sides, lean), false, "stance.against_you"]]:
		var ids: Array = group[0]
		if ids.is_empty():
			continue
		var heading := UiKit.line(Text.say(str(group[2])), "SmallLabel")
		heading.custom_minimum_size = Vector2.ZERO
		var chips := OrgChip.side_row(ids, bool(group[1]))
		if centered:
			# The bill start screen centers both lines and their icons (2026-11-02).
			heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			chips.alignment = FlowContainer.ALIGNMENT_CENTER
		rows.append(heading)
		rows.append(chips)
	return rows


## A heading and a green or red row of organizations, for a list of ids.
static func org_group(heading_key: String, ids: Array, supports: bool) -> Array[Control]:
	var rows: Array[Control] = []
	if ids.is_empty():
		return rows
	var heading := UiKit.line(Text.say(heading_key), "SmallLabel")
	heading.custom_minimum_size = Vector2.ZERO
	rows.append(heading)
	rows.append(OrgChip.side_row(ids, supports, 80.0))
	return rows



## "Ainu Community Council +5, Chamber of Commerce -5, Party support -3".
static func describe_changes(deltas: Dictionary, party_delta: int) -> String:
	var names := BattleSetup.booster_names()
	var parts: Array[String] = []
	var ids := deltas.keys()
	ids.sort()
	for id: Variant in ids:
		var delta := int(deltas[id])
		if delta != 0:
			parts.append("%s %+d" % [str(names.get(str(id), str(id))), delta])
	if party_delta != 0:
		parts.append("%s %+d" % ["Party support", party_delta])
	return CauseLines.join(parts) if not parts.is_empty() else Text.say("floor_vote.stance_none")


## What a lost amendment does to standing (Amendment.loss()) in words: the organizations, then the parties, the player's own as Party support.
static func describe_loss(loss: Dictionary) -> String:
	var parts: Array[String] = []
	var names := BattleSetup.booster_names()
	var orgs: Dictionary = loss.get("orgs", {})
	for org_id: String in orgs:
		parts.append("%s %+d" % [str(names.get(org_id, org_id)), int(orgs[org_id])])
	parts.append_array(party_changes(loss.get("parties", {})))
	return CauseLines.join(parts)


## "Butsutou -3" for each party in { party_id: delta }; the player's own party reads as Party support.
static func party_changes(parties: Dictionary) -> Array[String]:
	var parts: Array[String] = []
	for party_id: String in parties:
		var name := str(DataDB.get_party_by_id(party_id).get("name", party_id))
		parts.append("%s %+d" % ["Party support" if party_id == RunParties.own_party_id(GameState) else name, int(parties[party_id])])
	return parts


## Organization changes ({ org_id: delta }) as chip entries, zero changes dropped.
static func chip_entries(deltas: Dictionary) -> Array:
	var out: Array = []
	for id: Variant in deltas.keys():
		if int(deltas[id]) != 0:
			out.append({"id": str(id), "delta": int(deltas[id])})
	return out
