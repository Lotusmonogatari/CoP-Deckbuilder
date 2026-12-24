class_name LawGate
extends RefCounted
## A law's result as a condition (Version C, Cameron, 2026-12-15). An "After Law" cell holds `BI58 passed` or `BI58 failed`; a Decision!
## scene, an event or a level with one waits until the statute book says so. The same words the venue lines and the ticker already use.
##
## Pure and UI-free: `facts` is StatuteBook.law_facts(book), { bill_id: { "result": "passed" | "failed", "amended": bool, "day": day number or -1 } }.

const PASSED := "passed"
const FAILED := "failed"
## A law that passed with its amendment (2026-12-24, Cameron), and one that passed as it was written. "passed" means either.
const AMENDED := "amended"
const UNAMENDED := "unamended"
const WORDS := [PASSED, FAILED, AMENDED, UNAMENDED]


## True when a law with this status (StatuteBook.status_map: "passed", "amended" or "failed"; "" while undecided) is what `word` asks for.
static func fits(word: String, status: String) -> bool:
	match word.strip_edges().to_lower():
		PASSED: return status == PASSED or status == AMENDED
		UNAMENDED: return status == PASSED
		AMENDED: return status == AMENDED
		FAILED: return status == FAILED
	return false


## { "bill": "BI58", "result": "passed" } for a well-formed cell; {} for a blank or malformed one.
static func parse(cell: Variant) -> Dictionary:
	if cell == null:
		return {}
	var parts := str(cell).strip_edges().split(" ", false)
	if parts.size() != 2 or not WORDS.has(parts[1].to_lower()):
		return {}
	return {"bill": parts[0], "result": parts[1].to_lower()}


## True when the cell asks for nothing, or the law has the result it names.
static func met(cell: Variant, facts: Dictionary) -> bool:
	var want := parse(cell)
	if want.is_empty():
		return true
	var fact: Variant = facts.get(str(want["bill"]))
	if not (fact is Dictionary):
		return false
	var status := str((fact as Dictionary).get("result", ""))
	return fits(str(want["result"]), AMENDED if status == PASSED and bool((fact as Dictionary).get("amended", false)) else status)


## The day number the named law was decided; -1 when the cell is blank, the law has not been decided, or an older save did not note the day.
static func day(cell: Variant, facts: Dictionary) -> int:
	var want := parse(cell)
	var fact: Variant = facts.get(str(want.get("bill", "")))
	return int((fact as Dictionary).get("day", -1)) if fact is Dictionary else -1
