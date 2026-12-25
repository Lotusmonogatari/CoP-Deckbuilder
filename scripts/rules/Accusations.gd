class_name Accusations
extends RefCounted
## Rumor! and Scandal! (P21 phase D, 2026-11-29, Cameron). Pure and UI-free (CLAUDE.md section 12): who accuses the player, of what, in which paper;
## what answering costs, what an accusation that stands takes, and when a Rumor! grows. The pool is the Accusers, Claims and Outlets tabs; every number
## is a Balance row read through Levers; every draw takes the run's seed and a counter, so a reload gives the same result.
##
## An accusation is a plain Dictionary kept in the run:
##   { id, kind ("rumor" | "scandal"), target ("player" | "colleague"), colleague_id, org_id, accuser_id, claim_id, outlet_id,
##     lodged (day number), grow_at (day number a Rumor! grows, or -1), source ("blunder" | "hand" | "growth"), outcome ("" until answered) }

const RUMOR := "rumor"
const SCANDAL := "scandal"
const TARGET_PLAYER := "player"
const TARGET_COLLEAGUE := "colleague"

## The word each kind carries in the Claims tab's Kind column and the Outlets tab's Lodges column.
const KIND_WORD := {RUMOR: "Rumor!", SCANDAL: "Scandal!"}
const SOURCE_BLUNDER := "Blunder!"
const SOURCE_HAND := "Hand-made"
const REACH_NATIONAL := "National"
const LODGES_BOTH := "Both"
const FITS_ANY := "any"

## How an answered accusation ended.
const CLEARED := "cleared"
const HALF := "half"
const STOOD := "stood"
const LENT := "lent"
const STAYED_OUT := "stayed_out"

const DAYS_PER_WEEK := 7


## A number from 0 up to but not including 1 that depends only on the run's seed, a counter and a salt.
static func draw(run_seed: int, counter: int, salt: String) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(("%d|accusation|%s|%d" % [run_seed, salt, counter]).hash())
	return rng.randf()


## One of `items` chosen by `roll` (0 up to but not including 1); null when there are none.
static func choose(items: Array, roll: float) -> Variant:
	if items.is_empty():
		return null
	return items[clampi(int(floor(clampf(roll, 0.0, 0.999999) * items.size())), 0, items.size() - 1)]


# --- Who accuses ------------------------------------------------------------------------------------------------------------------------

## The accusers that may be drawn: those with everything the card shows (a name, a title, a group and an organization). The Accusers tab's
## Status column is gone (2026-12-12), so a complete row is a usable row.
static func approved_accusers(accusers: Array) -> Array:
	return accusers.filter(func(row: Variant) -> bool:
		if not (row is Dictionary):
			return false
		var accuser := row as Dictionary
		for field: String in ["accuser", "title", "group", "tracked_org"]:
			if accuser.get(field) == null or str(accuser.get(field)).is_empty():
				return false
		return true)


## The organizations that have at least one approved accuser, sorted.
static func organizations_with_accusers(accusers: Array) -> Array[String]:
	var found: Array[String] = []
	for row: Variant in approved_accusers(accusers):
		var org := str((row as Dictionary).get("tracked_org", ""))
		if not org.is_empty() and not found.has(org):
			found.append(org)
	found.sort()
	return found


## The organization that accuses: the one with the lowest standing (an organization under the low mark is simply the lowest), ties settled by `roll`.
## `candidates` are the organizations that have an approved accuser; "" when there are none.
static func organization(standing: Dictionary, candidates: Array, roll: float) -> String:
	if candidates.is_empty():
		return ""
	var lowest := 1000000
	for org: Variant in candidates:
		lowest = mini(lowest, int(standing.get(str(org), 0)))
	var tied: Array = candidates.filter(func(org: Variant) -> bool: return int(standing.get(str(org), 0)) == lowest)
	tied.sort()
	return str(choose(tied, roll))


## An approved accuser that speaks for `org_id`; {} when there is none.
static func pick_accuser(accusers: Array, org_id: String, roll: float) -> Dictionary:
	var pool: Array = approved_accusers(accusers).filter(func(row: Variant) -> bool: return str((row as Dictionary).get("tracked_org", "")) == org_id)
	var picked: Variant = choose(pool, roll)
	return picked as Dictionary if picked is Dictionary else {}


# --- What is claimed --------------------------------------------------------------------------------------------------------------------

## Whether a claim about `target` ("player" or "colleague") may be drawn for a Claims row whose Target column says `column`.
static func target_fits(column: String, target: String) -> bool:
	if column.is_empty() or column == "Either":
		return true
	return column == ("Player" if target == TARGET_PLAYER else "Colleague")


## The claim: a row with text, of the right Kind, Source and Target, not used in the last Balance claim_repeat_weeks. Among them, the rows whose Fits share a
## tag with what the organization likes (`likes`); else the rows that fit "any"; else any of them. `history` is {claim_id: day it was lodged}. {} when none.
static func pick_claim(claims: Array, kind: String, target: String, source: String, likes: Array, history: Dictionary, today: int, roll: float) -> Dictionary:
	var window := Levers.whole("claim_repeat_weeks") * DAYS_PER_WEEK
	var eligible: Array = claims.filter(func(row: Variant) -> bool:
		if not (row is Dictionary):
			return false
		var claim := row as Dictionary
		if str(claim.get("claim_en", "")).is_empty() or claim.get("claim_en") == null or str(claim.get("kind", "")) != str(KIND_WORD.get(kind, "")):
			return false
		if str(claim.get("source", "")) != source or not target_fits(str(claim.get("target", "")), target):
			return false
		return not (history.has(str(claim.get("claim_id", ""))) and int(history[str(claim.get("claim_id", ""))]) > today - window))
	var matching: Array = eligible.filter(func(row: Variant) -> bool:
		for tag: Variant in (row as Dictionary).get("fits", []) as Array:
			if likes.has(tag):
				return true
		return false)
	if matching.is_empty():
		matching = eligible.filter(func(row: Variant) -> bool: return ((row as Dictionary).get("fits", []) as Array).has(FITS_ANY))
	if matching.is_empty():
		matching = eligible
	var picked: Variant = choose(matching, roll)
	return picked as Dictionary if picked is Dictionary else {}


## The paper that prints it: a Scandal! only in a National outlet; either kind only where the outlet lodges that kind (a blank Lodges lodges both).
static func pick_outlet(outlets: Array, kind: String, roll: float) -> Dictionary:
	var word := str(KIND_WORD.get(kind, ""))
	var pool: Array = outlets.filter(func(row: Variant) -> bool:
		var outlet := row as Dictionary
		var lodges := str(outlet.get("lodges", "")) if outlet.get("lodges") != null else ""
		if not (lodges.is_empty() or lodges == LODGES_BOTH or lodges == word):
			return false
		return kind != SCANDAL or str(outlet.get("reach", "")) == REACH_NATIONAL)
	var picked: Variant = choose(pool, roll)
	return picked as Dictionary if picked is Dictionary else {}


## The accuser's pronoun slots, from the Text row that fits the Accusers tab's Gender ("Male", "Female", else neutral): {they}, {their}, {them}, {themself}, and the
## capitalized {They}, {Their}, {Them}. The words are Text rows ("he|his|him|himself"), so they can be changed in the workbook.
## `forms` is the Text row for that gender: four words split by "|" (they|their|them|themself).
static func pronoun_slots(forms: String) -> Dictionary:
	var words := forms.split("|")
	if words.size() < 4:
		return {}
	return {"they": words[0], "their": words[1], "them": words[2], "themself": words[3],
		"They": words[0].capitalize(), "Their": words[1].capitalize(), "Them": words[2].capitalize()}


## A claim's sentence with the slots filled ({player}, {accuser}, {accuser_title}, {group}, {accuser_full}, {outlet}, {colleague}).
static func fill(text: String, slots: Dictionary) -> String:
	var out := text
	for slot: Variant in slots.keys():
		out = out.replace("{%s}" % str(slot), str(slots[slot]))
	return out


# --- Answering: costs and penalties -----------------------------------------------------------------------------------------------------

## Credibility spent to answer in full (Balance rumor_answer_credibility, scandal_answer_credibility); lending to a colleague costs the same.
static func answer_credibility(kind: String) -> int:
	return Levers.whole("%s_answer_credibility" % kind)


## Political Capital a Media Spokesperson of `tier` takes to answer in full, before the difficulty's price change.
static func answer_pc(kind: String, tier: int) -> int:
	return Levers.whole("%s_answer_xp_tier_%d" % [kind, clampi(tier, 0, 2)])


## Half a price, rounded up.
static func half_price(cost: int) -> int:
	return (maxi(0, cost) + 1) / 2


## What an accusation that stands takes: {constituency, reputation, standing, staff_loyalty} as positive numbers (a Rumor! takes no
## Constituency support; staff_loyalty is what every hired person's Loyalty falls by, added 2026-12-17).
static func penalty(kind: String) -> Dictionary:
	if kind == SCANDAL:
		return {"constituency": Levers.whole("scandal_penalty_constituency"), "reputation": Levers.whole("scandal_penalty_reputation"),
			"standing": Levers.whole("scandal_penalty_standing"), "staff_loyalty": Levers.whole("scandal_penalty_staff_loyalty")}
	return {"constituency": 0, "reputation": Levers.whole("rumor_penalty_reputation"), "standing": Levers.whole("rumor_penalty_standing"),
		"staff_loyalty": Levers.whole("rumor_penalty_staff_loyalty")}


## Half a penalty, rounded toward the player (down).
static func half_penalty(full: Dictionary) -> Dictionary:
	return {"constituency": int(full.get("constituency", 0)) / 2, "reputation": int(full.get("reputation", 0)) / 2, "standing": int(full.get("standing", 0)) / 2,
		"staff_loyalty": int(full.get("staff_loyalty", 0)) / 2}


## Party Members favorability a colleague's lending earns (Balance colleague_lend_reward_rumor, _scandal).
static func lend_reward(kind: String) -> int:
	return Levers.whole("colleague_lend_reward_%s" % kind)


# --- Hand-made claims that fire by themselves (temporary, Cameron 2026-11-29) --------------------------------------------------------

## The Rules row accusation_triggers, "H01:Reputation<5; H06:Reputation<5", as [{claim_id, meter, below}]. A piece that does not read that way is skipped
## (the exporter rejects it).
static func parse_triggers(text: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for piece: String in text.split(";"):
		var clean := piece.strip_edges()
		if not clean.contains(":") or not clean.contains("<"):
			continue
		var claim_id := clean.get_slice(":", 0).strip_edges()
		var rest := clean.get_slice(":", 1)
		var meter := rest.get_slice("<", 0).strip_edges()
		var below := rest.get_slice("<", 1).strip_edges()
		if not claim_id.is_empty() and not meter.is_empty() and below.is_valid_int():
			out.append({"claim_id": claim_id, "meter": meter, "below": int(below)})
	return out


## The hand-made Scandal! a hand-made Rumor! grows into ("H01>H02" in the same Rules row), or "" when the pool is to pick one.
static func grows_into(text: String, claim_id: String) -> String:
	for piece: String in text.split(";"):
		var clean := piece.strip_edges()
		if clean.contains(">") and not claim_id.is_empty() and clean.get_slice(">", 0).strip_edges() == claim_id:
			return clean.get_slice(">", 1).strip_edges()
	return ""


## The claims whose meter is under its number now, and that were not lodged in the repeat window, in the order the triggers are written.
## `meta` is the run's meters; `history` is {claim_id: day lodged}.
static func due_triggers(triggers: Array, meta: Dictionary, history: Dictionary, today: int) -> Array[String]:
	var window := Levers.whole("claim_repeat_weeks") * DAYS_PER_WEEK
	var due: Array[String] = []
	for trigger: Variant in triggers:
		var entry := trigger as Dictionary
		var claim_id := str(entry.get("claim_id", ""))
		if int(meta.get(str(entry.get("meter", "")), 0)) >= int(entry.get("below", 0)) or due.has(claim_id):
			continue
		if history.has(claim_id) and int(history[claim_id]) > today - window:
			continue
		due.append(claim_id)
	return due


# --- Growth -----------------------------------------------------------------------------------------------------------------------------

## The day an unanswered Rumor! lodged on `lodged` grows into a Scandal! (Balance rumor_grow_weeks).
static func grow_day(lodged: int) -> int:
	return lodged + Levers.whole("rumor_grow_weeks") * DAYS_PER_WEEK


## Whether an open accusation has grown by `today`: a player's Rumor! still unanswered when its grow day comes.
static func grows(entry: Dictionary, today: int) -> bool:
	return str(entry.get("kind", "")) == RUMOR and str(entry.get("target", "")) == TARGET_PLAYER and str(entry.get("outcome", "")) in ["", STOOD] \
		and int(entry.get("grow_at", -1)) >= 0 and today >= int(entry["grow_at"])


## Whole days left before an open Rumor! grows (never below 0).
static func days_left(entry: Dictionary, today: int) -> int:
	return maxi(0, int(entry.get("grow_at", today)) - today)


## Forgets the claims lodged before the repeat window, so the history stays short: {claim_id: day} of those still inside it.
static func trimmed_history(history: Dictionary, today: int) -> Dictionary:
	var window := Levers.whole("claim_repeat_weeks") * DAYS_PER_WEEK
	var kept := {}
	for claim_id: Variant in history.keys():
		if int(history[claim_id]) > today - window:
			kept[claim_id] = history[claim_id]
	return kept
