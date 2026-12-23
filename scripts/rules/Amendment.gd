class_name Amendment
extends RefCounted
## The Amendment Debate's rules (2026-12-23, Cameron): before a bill's floor debate the player may table the amendment written for the
## bill. Carry it and the chamber votes on the amended bill with no floor debate; lose it and the bill's supporters are annoyed, its opponents grateful, and the floor
## debate goes ahead on the bill as it was. This file answers the questions about a bill and a stage; RunAmendment does it on the run.
##
## The amendment is data: Floor Vote Bills holds its sentence and its room, Floor Vote Party Positions where each party then stands.
## Pure and UI-free (CLAUDE.md section 12).

## What became of a level's one offer. "" = not offered yet.
const DECLINED := "declined"
const TABLED := "tabled"
const CARRIED := "carried"
const FAILED := "failed"

## Why the amendment cannot be tabled ("" when it can).
const NO_HOURS := "hours"
const LOCKED := "locked"


## True when the bill has an amendment written: its sentence and the room it is argued in.
static func is_written(bill: Dictionary) -> bool:
	return not text_of(bill).is_empty() and not room_of(bill).is_empty()


static func text_of(bill: Dictionary) -> String:
	return _cell(bill, "amendment_text")


## The Stage ID of the bill's Amendment Debate, "" when it has none.
static func room_of(bill: Dictionary) -> String:
	return _cell(bill, "amendment_stage")


## True for the floor debate the offer comes before (and a carried amendment sets aside), never for the Amendment Debate itself.
static func is_floor_debate(stage: Dictionary, bill: Dictionary) -> bool:
	return _cell(stage, "stage_type") == "Floor Debate" and str(stage.get("stage_id", "")) != room_of(bill)


## Why the player cannot table it. `free_hours` is what the week has left once the rest of the level is paid for.
static func refusal(vote_is_locked: bool, hours: int, free_hours: int) -> String:
	if vote_is_locked:
		return LOCKED
	return NO_HOURS if hours > free_hours else ""


## The bill as the chamber votes on it once the amendment has carried: each party's amended votes, stance and line in place of the
## original ones. Its Law Effects keep their direction and shrink
## (StatuteBook.effects_for). The bill given is not changed.
static func amended(bill: Dictionary) -> Dictionary:
	var out := bill.duplicate(true)
	if not is_written(bill):
		return out
	out["amended"] = true
	for position: Dictionary in out.get("positions", []):
		for pair: Array in [["votes_yes", "amended_yes"], ["votes_no", "amended_no"], ["votes_abstain", "amended_abstain"],
				["disposition", "amended_disposition"], ["cue_text", "amended_cue_text"]]:
			if position.get(pair[1]) != null:
				position[pair[0]] = position[pair[1]]
	return out


## What a lost amendment does to standing, as { "orgs": {id: change}, "parties": {party id: change} } (Cameron, 2026-12-23): the bill's
## supporters (`sides`, from BillStance.sides(), and the Supportive parties) lose `points`, because the player held the bill up and might
## have spoiled it; its opponents gain them, because the player tried. A Neutral party has taken no side, so nothing moves.
static func loss(bill: Dictionary, sides: Dictionary, points: int) -> Dictionary:
	var orgs := {}
	var parties := {}
	for org_id: Variant in sides.get("supporters", []):
		orgs[str(org_id)] = -points
	for org_id: Variant in sides.get("opponents", []):
		orgs[str(org_id)] = points
	for position: Dictionary in bill.get("positions", []):
		match str(position.get("disposition", "")):
			"Supportive": parties[str(position.get("party_id", ""))] = -points
			"Opposed": parties[str(position.get("party_id", ""))] = points
	return {"orgs": orgs, "parties": parties}


## How far a won room or the player's vote moves an organization on the bill, given what became of the amendment: the usual amount until
## one is tabled, at most `tabled` once it has been (whether it is still being argued or has failed), at most `carried` once it carries.
static func org_move(state: String, usual: int, tabled: int, carried: int) -> int:
	match state:
		TABLED, FAILED: return mini(usual, tabled)
		CARRIED: return mini(usual, carried)
	return usual


## A text cell, "" when it is blank (a blank workbook cell is JSON null).
static func _cell(row: Dictionary, key: String) -> String:
	var raw: Variant = row.get(key)
	return "" if raw == null else str(raw).strip_edges()
