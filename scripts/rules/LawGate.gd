class_name LawGate
extends RefCounted
## A law's result as a condition (Version C, Cameron, 2026-12-15). An "After Law" cell holds `BI58 passed` or `BI58 failed`; a Decision!
## scene, an event or a level with one waits until the statute book says so. The same words the venue lines and the ticker already use.
##
## Pure and UI-free: `facts` is StatuteBook.law_facts(book), { bill_id: { "result": "passed" | "failed", "amended": bool, "vote": "Yes" | "No" | "Abstain", "day": day number or -1 } }.

const PASSED := "passed"
const FAILED := "failed"
## A law that passed with its amendment (2026-12-24, Cameron), and one that passed as it was written. "passed" means either.
const AMENDED := "amended"
const UNAMENDED := "unamended"
## An open bill with no result yet (2026-12-25, Cameron). Only the day's talk uses it (DailyTalk): ticker lines and hallway lines, never a
## scene, an event or a level, so it is not one of WORDS.
const PENDING := "pending"
const WORDS := [PASSED, FAILED, AMENDED, UNAMENDED]
## An optional third word: only when the player voted that way (2026-12-24, Cameron), as in `BI58 unamended aye`. Word -> the vote as the
## statute book keeps it. A player who abstained or missed the vote fits neither.
const VOTES := {"aye": "Yes", "nay": "No"}


## True when a law with this status (StatuteBook.status_map: "passed", "amended" or "failed"; "" while undecided) is what `word` asks for.
static func fits(word: String, status: String) -> bool:
	match word.strip_edges().to_lower():
		PASSED: return status == PASSED or status == AMENDED
		UNAMENDED: return status == PASSED
		AMENDED: return status == AMENDED
		FAILED: return status == FAILED
		PENDING: return status == PENDING
	return false


## { "bill": "BI58", "result": "passed" } for a well-formed cell, with "vote": "Yes" when it has a third word; {} for a blank or malformed one.
static func parse(cell: Variant) -> Dictionary:
	if cell == null:
		return {}
	var parts := str(cell).strip_edges().split(" ", false)
	if parts.size() < 2 or parts.size() > 3 or not WORDS.has(parts[1].to_lower()):
		return {}
	var want := {"bill": parts[0], "result": parts[1].to_lower()}
	if parts.size() == 3:
		if not VOTES.has(parts[2].to_lower()):
			return {}
		want["vote"] = VOTES[parts[2].to_lower()]
	return want


## True when the cell asks for nothing, or the law has the result it names.
static func met(cell: Variant, facts: Dictionary) -> bool:
	var want := parse(cell)
	if want.is_empty():
		return true
	var fact: Variant = facts.get(str(want["bill"]))
	if not (fact is Dictionary):
		return false
	if want.has("vote") and str((fact as Dictionary).get("vote", "")) != str(want["vote"]):
		return false
	var status := str((fact as Dictionary).get("result", ""))
	return fits(str(want["result"]), AMENDED if status == PASSED and bool((fact as Dictionary).get("amended", false)) else status)


## The day number the named law was decided; -1 when the cell is blank, the law has not been decided, or an older save did not note the day.
static func day(cell: Variant, facts: Dictionary) -> int:
	var want := parse(cell)
	var fact: Variant = facts.get(str(want.get("bill", "")))
	return int((fact as Dictionary).get("day", -1)) if fact is Dictionary else -1
