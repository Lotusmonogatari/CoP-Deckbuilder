class_name StatuteBook
extends RefCounted
## The statute book (2026-10-12, Cameron, Phase 2 of the legislation plan):
## a permanent record of every bill that came to a Floor Vote, and which
## Law Effects rows apply because of how it went.
##
## Pure and UI-free (CLAUDE.md §12): GameState keeps the book and applies
## the effects; everything here takes plain data and returns plain data.

const PASSED := "passed"
const FAILED := "failed"

## A Law Effects row's Timing. Blank reads as ONCE.
const ONCE := "once"
const EACH_LEVEL := "each level"

## An `org_size` meaning "as the row says": the bill was not amended.
const FULL_SIZE := -1

## The four meta-variables a Law Effects row can move, by their own column
## key in data/law_effects.json. The names are the Sanban lookup keys (§6).
const META_COLUMNS := {
	"constituency_support": "Constituency support",
	"reputation": "Reputation",
	"funds": "Funds",
	"party_support": "Party support",
}


## One entry for the book, from a bill and FloorVoteEngine.choose()'s own
## result. `enacted_at` is how many levels had been completed when the vote
## happened (GameState.levels_completed_count), so an "each level" effect
## can start counting from the NEXT level rather than the one that passed it.
##
## `absent` marks a bill that came to a vote while the player was away (a
## lost Act, or one abandoned; 2026-11-12, Cameron): the player abstained, the
## book keeps only a limited entry, and a real vote later replaces it.
static func entry(bill: Dictionary, result: Dictionary, choice: String,
		level_id: String, enacted_at: int, absent: bool = false, enacted_day: int = -1) -> Dictionary:
	var totals: Dictionary = result.get("totals", {})
	var law := {
		"bill_id": str(bill.get("bill_id", "")),
		"passed": bool(result.get("passed", false)),
		"yes": int(totals.get("Yes", 0)),
		"no": int(totals.get("No", 0)),
		"abstain": int(totals.get("Abstain", 0)),
		"player_vote": choice.strip_edges().capitalize(),
		"flipped_by_influence": bool(result.get("outcome_flipped_by_influence", false)),
		"requirement": str(result.get("requirement", "Majority")),
		"yes_needed": int(result.get("yes_needed", 0)),
		"level_id": level_id,
		"enacted_at": enacted_at,
		"enacted_day": enacted_day,
		"absent": absent,
		"parties": LawRecord.party_votes(result.get("positions", [])),   # the Library's record draws the vote as it stood (2026-12-24)
	}
	if bool(bill.get("amended", false)):
		law["amended"] = true   # its Law Effects on organizations are smaller, for as long as they last
	return law


## bill_id -> PASSED / LawGate.AMENDED / FAILED, for every bill in the book (read it with LawGate.fits). What Office
## Notices and the Ticker's "law" condition reads.
static func status_map(book: Array) -> Dictionary:
	var statuses := {}
	for law: Dictionary in book:
		var passed := LawGate.AMENDED if bool(law.get("amended", false)) else PASSED
		statuses[str(law.get("bill_id", ""))] = passed if bool(law.get("passed", false)) else FAILED
	return statuses


## { bill_id: { "result": "passed" | "failed", "day": the calendar day it was decided, or -1 } } for LawGate (2026-12-15).
static func law_facts(book: Array) -> Dictionary:
	var facts := {}
	for law: Dictionary in book:
		facts[str(law.get("bill_id", ""))] = {"result": PASSED if bool(law.get("passed", false)) else FAILED,
			"amended": bool(law.get("amended", false)), "vote": str(law.get("player_vote", "")), "day": int(law.get("enacted_day", -1))}
	return facts


## Whether the book's entry for a bill is the limited "absent" kind.
static func is_absent(book: Array, bill_id: String) -> bool:
	for law: Dictionary in book:
		if str(law.get("bill_id", "")) == bill_id:
			return bool(law.get("absent", false))
	return false


## True when the player voted Aye or Nay on the bill (an absent entry, or an
## abstention, does not count). Party alignment reads this; whether a bill comes
## back no longer does (see is_closed, 2026-12-07).
static func player_took_a_side(book: Array, bill_id: String) -> bool:
	for law: Dictionary in book:
		if str(law.get("bill_id", "")) == bill_id:
			return not bool(law.get("absent", false)) and str(law.get("player_vote", "")) in ["Yes", "No"]
	return false


## True when a bill's vote closed the matter for good (Cameron, 2026-12-07): it
## passed and is law, or 51 or more members (a majority of the whole house)
## voted Nay, so the house has rejected it outright. How the player voted does
## not matter. A bill that failed with fewer Nays is not closed: it comes back
## once its replay timer (the level's Cooldown, 1,248 hours) has run.
static func is_closed(book: Array, bill_id: String) -> bool:
	for law: Dictionary in book:
		if str(law.get("bill_id", "")) == bill_id:
			return (bool(law.get("passed", false)) and not is_overturned(law)) or _rejected_outright(law)
	return false


## True for a law that passed and was overturned by a later vote (2026-12-24, Cameron). It stays in the book as history, but no longer
## has any effect, and its bill may be put to the house again.
static func is_overturned(law: Dictionary) -> bool:
	return law.has("overturned_day")


## The laws in force: passed, and not overturned since.
static func in_force(book: Array) -> Array:
	return book.filter(func(law: Dictionary) -> bool: return bool(law.get("passed", false)) and not is_overturned(law))


## The book as conditions read it: every decided bill, less the laws overturned since.
static func standing(book: Array) -> Array:
	return book.filter(func(law: Dictionary) -> bool: return not is_overturned(law))


static func overturn(book: Array, bill_id: String, day: int) -> void:
	for law: Dictionary in book:
		if str(law.get("bill_id", "")) == bill_id and bool(law.get("passed", false)):
			law["overturned_day"] = day


## True when the Nay votes alone reach a majority of the whole house (51 of 101).
static func _rejected_outright(law: Dictionary) -> bool:
	var house := int(law.get("yes", 0)) + int(law.get("no", 0)) + int(law.get("abstain", 0))
	return house > 0 and int(law.get("no", 0)) >= house / 2 + 1


## True when the book's entry for a bill may be replaced by a later vote: the
## bill failed without 51 Nays, so it came back after its timer.
static func is_replaceable(book: Array, bill_id: String) -> bool:
	return has_bill(book, bill_id) and not is_closed(book, bill_id)


## Takes a bill's entry out of the book (an absent entry about to be replaced).
static func remove_bill(book: Array, bill_id: String) -> void:
	for index in range(book.size() - 1, -1, -1):
		if str((book[index] as Dictionary).get("bill_id", "")) == bill_id:
			book.remove_at(index)


## Whether a bill is already in the book (a bill is only ever voted once).
static func has_bill(book: Array, bill_id: String) -> bool:
	for law: Dictionary in book:
		if str(law.get("bill_id", "")) == bill_id:
			return true
	return false


## The organization moves a bill's Law Effects rows carry for this outcome and
## timing, as OrgChip entries ({id, delta}). Shared by the vote result screen
## and Your Record's law panel (2026-11-04, Cameron).
static func effect_chips(law_effects: Array, bill_id: String, passed: bool, timing: String, org_size: int = FULL_SIZE) -> Array:
	var chips: Array = []
	for row: Dictionary in effects_for(law_effects, bill_id, passed, timing, org_size):
		var entries: Variant = row.get("effects")
		if entries is Array:
			for entry: Variant in entries:
				if entry is Dictionary and RewardTargets.is_booster(str((entry as Dictionary).get("target", ""))):
					chips.append({"id": str(entry.get("target", "")), "delta": SafeNum.to_int(entry.get("delta"))})
	return chips + (bar_chips(law_effects, bill_id, passed, org_size) if timing == ONCE else [])


## The countries a vote moves, as OrgChip entries (2026-12-26).
static func bar_chips(law_effects: Array, bill_id: String, passed: bool, org_size: int = FULL_SIZE) -> Array:
	return bar_effects(law_effects, bill_id, passed, org_size).map(func(entry: Dictionary) -> Dictionary:
		return {"id": str(entry["target"]), "delta": SafeNum.to_int(entry.get("delta"))})


## The Law Effects rows for this bill and outcome, with this timing. `org_size` is for a bill that was amended (2026-12-23, Cameron): each
## organization then moves the same way as the row says, by at most that much. FULL_SIZE leaves the rows as written.
static func effects_for(law_effects: Array, bill_id: String, passed: bool,
		timing: String, org_size: int = FULL_SIZE) -> Array:
	var wanted_outcome := PASSED if passed else FAILED
	var found: Array = []
	for row: Dictionary in law_effects:
		if str(row.get("bill_id", "")) != bill_id:
			continue
		if _word(row.get("outcome")) != wanted_outcome:
			continue
		if timing_of(row) != timing:
			continue
		found.append(row if org_size == FULL_SIZE else _shrunk(row, org_size))
	return found


## What a bill's result does to the alignment bars (the Bar Effects column, 2026-12-24): [ { "target", "delta" } ].
static func bar_effects(law_effects: Array, bill_id: String, passed: bool, org_size: int = FULL_SIZE) -> Array:
	var found: Array = []
	for row: Dictionary in effects_for(law_effects, bill_id, passed, ONCE, org_size):
		if row.get("bar_effects") is Array:
			found.append_array(row["bar_effects"])
	return found


## A copy of a row whose organizations and alignment bars move by at most `org_size`, in the same direction.
static func _shrunk(row: Dictionary, org_size: int) -> Dictionary:
	var out := row.duplicate(true)
	var entries: Variant = out.get("effects")
	if entries is Array:
		for entry: Variant in entries:
			if not (entry is Dictionary) or not RewardTargets.is_booster(str((entry as Dictionary).get("target", ""))):
				continue
			var delta: Variant = entry.get("delta")
			if delta is Dictionary:
				for end: String in ["min", "max"]:
					delta[end] = clampi(int(delta.get(end, 0)), -org_size, org_size)
			elif delta != null:
				entry["delta"] = clampi(int(delta), -org_size, org_size)
	for entry: Dictionary in (out["bar_effects"] if out.get("bar_effects") is Array else []):
		entry["delta"] = clampi(SafeNum.to_int(entry.get("delta")), -org_size, org_size)
	return out


## The Law Effects rows that apply at the end of a level, for every law in
## the book enacted before that level began (`completed_now` is the level
## count after this one has been counted). `amended_size` is the org_size of a law that was amended.
static func ongoing_effects(book: Array, law_effects: Array, completed_now: int, amended_size: int = FULL_SIZE) -> Array:
	var found: Array = []
	for law: Dictionary in book:
		if completed_now <= int(law.get("enacted_at", 0)) + 1:
			continue   # the level that passed it does not also pay it out
		found.append_array(effects_for(law_effects, str(law.get("bill_id", "")),
			bool(law.get("passed", false)), EACH_LEVEL, amended_size if bool(law.get("amended", false)) else FULL_SIZE))
	return found


## A row's Timing, normalised: "Each level" or blank (= once).
static func timing_of(row: Dictionary) -> String:
	return EACH_LEVEL if _word(row.get("timing")) == EACH_LEVEL else ONCE


## The meta changes one row carries: {Sanban name: delta}, zeros left out.
static func meta_deltas(row: Dictionary) -> Dictionary:
	var deltas := {}
	for column: String in META_COLUMNS:
		var raw: Variant = row.get(column)
		if raw == null:
			continue
		var amount := int(raw)
		if amount != 0:
			deltas[META_COLUMNS[column]] = amount
	return deltas


## A row's XP change (blank = 0).
static func xp_delta(row: Dictionary) -> int:
	var raw: Variant = row.get("xp")
	return 0 if raw == null else int(raw)


## A row's campaign fund change in 円 (blank = 0). Positive money goes into the
## fund up to its limit; negative money comes out, never below zero.
static func campaign_fund_delta(row: Dictionary) -> int:
	var raw: Variant = row.get("campaign_fund")
	return 0 if raw == null else int(raw)


## A row's change to every hired person's Loyalty (blank = 0; a cost is negative; added 2026-12-17).
static func staff_loyalty_delta(row: Dictionary) -> int:
	var raw: Variant = row.get("staff_loyalty")
	return 0 if raw == null else int(raw)


## Who a row's Staff Loyalty change is for (a staff ID or a role; blank = every hired person; 2026-12-17).
static func staff_loyalty_who(row: Dictionary) -> String:
	return EventLinks.staff_loyalty_who_of(row)


## How a party-tier organisation (Party Headquarters, Party Faction: the
## Boosters tab's tier "Party") reacts to a law, from where the PLAYER'S OWN
## party stood on the bill (2026-10-13, Cameron): it follows the party's lean,
## so the same bill pleases one protagonist's headquarters and annoys
## another's. `disposition` is the bill's Party Positions disposition for the
## player's party (Supportive / Opposed / Neutral). A Neutral party has no
## stance, so nothing moves. Passing a bill the party backs (or failing one
## it opposed) pleases; the reverse annoys. A failed bill moves it by the
## smaller `fail_delta`, the same 3-to-1 shape Law Effects rows use.
static func party_tier_delta(disposition: String, passed: bool,
		pass_delta: int, fail_delta: int) -> int:
	var word := _word(disposition)
	if word != "supportive" and word != "opposed":
		return 0
	var backed := word == "supportive"
	var size := pass_delta if passed else fail_delta
	return size if backed == passed else -size


## A cell read past the <null> trap, lower-cased and trimmed.
static func _word(value: Variant) -> String:
	return "" if value == null else str(value).strip_edges().to_lower()
