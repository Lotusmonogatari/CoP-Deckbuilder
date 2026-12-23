class_name Amendment
extends RefCounted
## The Amendment Debate's rules (2026-12-23, Cameron): before a bill's floor debate the player may table the amendment written for the
## bill. Carry it and the chamber votes on the amended bill with no floor debate; lose it and the sides fall away a little and the floor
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
## original ones. Everything else about the bill, its Law Effects included, stays. The bill given is not changed.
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


## Every organization and party a lost amendment costs, as { "orgs": {id: -points}, "parties": {party id: -points} }: the
## organizations on either side of the bill (`sides`, from BillStance.sides()), and the parties that are for or against it. A Neutral
## party has taken no side, so it loses nothing.
static func loss(bill: Dictionary, sides: Dictionary, points: int) -> Dictionary:
	var orgs := {}
	var parties := {}
	for side: String in ["supporters", "opponents"]:
		for org_id: Variant in sides.get(side, []):
			orgs[str(org_id)] = -points
	for position: Dictionary in bill.get("positions", []):
		if str(position.get("disposition", "")) in ["Supportive", "Opposed"]:
			parties[str(position.get("party_id", ""))] = -points
	return {"orgs": orgs, "parties": parties}


## A text cell, "" when it is blank (a blank workbook cell is JSON null).
static func _cell(row: Dictionary, key: String) -> String:
	var raw: Variant = row.get(key)
	return "" if raw == null else str(raw).strip_edges()
