class_name LawGate
extends RefCounted
## A law's result as a condition (Version C, Cameron, 2026-12-15). An "After Law" cell holds `BI58 passed` or `BI58 failed`; a Decision!
## scene, an event or a level with one waits until the statute book says so. The same words the venue lines and the ticker already use.
##
## Pure and UI-free: `facts` is StatuteBook.law_facts(book), { bill_id: { "result": "passed" | "failed", "day": day number or -1 } }.

const PASSED := "passed"
const FAILED := "failed"


## { "bill": "BI58", "result": "passed" } for a well-formed cell; {} for a blank or malformed one.
static func parse(cell: Variant) -> Dictionary:
	if cell == null:
		return {}
	var parts := str(cell).strip_edges().split(" ", false)
	if parts.size() != 2 or not [PASSED, FAILED].has(parts[1].to_lower()):
		return {}
	return {"bill": parts[0], "result": parts[1].to_lower()}


## True when the cell asks for nothing, or the law has the result it names.
static func met(cell: Variant, facts: Dictionary) -> bool:
	var want := parse(cell)
	if want.is_empty():
		return true
	var fact: Variant = facts.get(str(want["bill"]))
	return fact is Dictionary and str((fact as Dictionary).get("result", "")) == str(want["result"])


## The day number the named law was decided; -1 when the cell is blank, the law has not been decided, or an older save did not note the day.
static func day(cell: Variant, facts: Dictionary) -> int:
	var want := parse(cell)
	var fact: Variant = facts.get(str(want.get("bill", "")))
	return int((fact as Dictionary).get("day", -1)) if fact is Dictionary else -1
