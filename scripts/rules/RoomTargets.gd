class_name RoomTargets
extends RefCounted
## Which rooms a bonus covers (2026-12-24, Cameron: a new room must not need adding to every bonus's list by hand).
## A bonus's target cell is a semicolon list, and each entry is one of:
##   TYPE:Town Hall      every room whose Stage Type (Stages tab) is Town Hall
##   COMMITTEE:Finance   every room whose Committee (Stages tab) is Finance
##   ST05                that one room
## Read by the backings (ModifierEffects) and the name-awareness effects (AwarenessEffects). Pure and UI-free.

const TYPE_PREFIX := "TYPE:"
const COMMITTEE_PREFIX := "COMMITTEE:"


## True when any of `targets` names this stage (a Stages row).
static func covers(targets: Array[String], stage: Dictionary) -> bool:
	for target: String in targets:
		if target.begins_with(TYPE_PREFIX):
			if _same(target.trim_prefix(TYPE_PREFIX), stage.get("stage_type")):
				return true
		elif target.begins_with(COMMITTEE_PREFIX):
			if _same(target.trim_prefix(COMMITTEE_PREFIX), stage.get("committee")):
				return true
		elif not target.is_empty() and target == str(stage.get("stage_id", "")):
			return true
	return false


## A blank cell matches nothing, whatever the target says.
static func _same(wanted: String, cell: Variant) -> bool:
	return cell != null and not str(cell).strip_edges().is_empty() and wanted.strip_edges() == str(cell).strip_edges()
