class_name StageTransition
extends RefCounted
## The Stage Transition screen's own logic (2026-10-01, §7.9): a short beat
## between two stages of the same level, where one or more characters from
## data/transition_cast.json speak in front of a transition_backgrounds.json
## pick, each paired with the player's own reply from
## transition_dialogue.json. Every pool is read through PoolPicker.gd.
##
## Entirely opt-in per stage (stages.json's own `show_transition`, blank =
## off) and silent when there is nothing eligible to show — the same
## "nothing written, nothing shown" bargain the Level Intro screen already
## keeps. Pure and UI-free (CLAUDE.md §12): StageTransitionScreen.gd is the
## one place this touches DataDB or the scene tree.


## Whether `stage`'s own `show_transition` column turns this on. Blank (the
## default for every existing stage) means No — nothing changes until
## Cameron writes "Yes" on a stage.
static func should_show(stage: Dictionary) -> bool:
	var declared: Variant = stage.get("show_transition")
	if declared == null:
		return false
	return str(declared).strip_edges().to_lower() == "yes"


## How many distinct characters speak, from `stage`'s own
## `transition_speaker_count` column. Blank or non-positive means 1.
static func speaker_count(stage: Dictionary) -> int:
	var declared: Variant = stage.get("transition_speaker_count")
	if declared == null:
		return 1
	return maxi(1, int(declared))


## The Character ID of a Transition Dialogue row that any opponent may say (2026-12-02, Cameron's content-balance review): a row about a
## bill with this ID plays for whichever opponent speaks, so a bill level hears the bill from every opponent, not only from the few
## who have rows of their own. It is never a cast member.
const ANY_OPPONENT := "OPPONENT"


## The Character IDs of the two kinds of line the vote projection briefing uses (2026-12-07): what the hired Policy Research Assistant says, and what a
## party whip says. They are never cast members, so the ordinary transitions never draw them.
const BRIEFING_STAFF := "BRIEFING_STAFF"
const BRIEFING_WHIP := "BRIEFING_WHIP"
## The same kind of line for the offer to table a bill's amendment (2026-12-23), said by whoever presents it.
const AMENDMENT := "AMENDMENT"


## One exchange for the briefing: a row of `kind` (BRIEFING_STAFF or BRIEFING_WHIP) that suits the level's bill and the player's lean, drawn at
## random. {} when none is written. `heard` = lines already said this level (keyed by line_key), preferred against but never required.
static func briefing_exchange(rows: Array, kind: String, bill_id: String, lean: String, rng: RandomNumberGenerator,
		heard: Dictionary = {}) -> Dictionary:
	var mine := scope_dialogue(rows, bill_id, lean).filter(func(row: Dictionary) -> bool:
		return str(row.get("character_id", "")) == kind)
	if mine.is_empty():
		return {}
	var fresh := mine.filter(func(row: Dictionary) -> bool:
		return not heard.has(line_key(kind, str(row.get("character_line_en", "")))))
	var choices: Array = fresh if not fresh.is_empty() else mine
	var row: Dictionary = choices[rng.randi_range(0, choices.size() - 1)]
	return {"character_line": str(row.get("character_line_en", "")), "player_reply": _reply(row),
		"line_key": line_key(kind, str(row.get("character_line_en", "")))}


## Whose turn it is when line `line` (from 0) is on the banner: each speaker has their own line and then the player's reply, if one is
## written. -1 once everyone has spoken.
static func speaker_at_line(speakers: Array, line: int) -> int:
	for index in speakers.size():
		line -= 1 if str((speakers[index] as Dictionary).get("player_reply", "")).is_empty() else 2
		if line < 0:
			return index
	return -1


## The player's reply in a Transition Dialogue row, "" when its cell is blank (JSON null): the other person has the last word. Read as text a
## null is "<null>", which a player saw on screen (problem report, 2026-12-28).
static func _reply(row: Dictionary) -> String:
	var reply: Variant = row.get("player_reply_en")
	return "" if reply == null else str(reply)


## "opponent" for an OPxx Character ID, "staff" for an SFxx one, "" for
## anything else — the same prefix-tells-you-the-kind trick
## BattleSetup._is_bill_id() already uses for a BIxx vs. an STxx.
## The cast without one character: a protagonist's own Opponents row never speaks to the player who is that
## protagonist (Cameron, 2026-12-16). An empty id leaves the cast as it is.
static func without_character(cast_rows: Array, character_id: String) -> Array:
	if character_id.is_empty():
		return cast_rows
	return cast_rows.filter(func(row: Dictionary) -> bool: return str(row.get("character_id", "")) != character_id)


static func character_kind(character_id: String) -> String:
	if character_id == ANY_OPPONENT:
		return ""
	if character_id.begins_with("OP"):
		return "opponent"
	if character_id.begins_with("SF"):
		return "staff"
	return ""


## Up to `count` distinct characters for `stage_id`'s transition, each only
## counted once it actually has an eligible dialogue exchange — a cast
## candidate with nothing written for them here simply doesn't speak,
## rather than appearing silent. Sampled without replacement from the
## eligible cast pool, so the same transition never repeats a speaker.
##
## `staff_chance` (2026-11-02, Balance "Transition: Staff Speaker Chance"): when
## both a hired staff member and a cast opponent could speak, the percent
## chance it is the staff member. -1 (the default, older callers and tests)
## leaves the draw flat over everyone eligible. `avoid` is what this level has
## already heard, so the same person and the same words do not come back at
## once: {"speaker": last speaker's id, "lines": {"SF01|the line": true}}. Both
## are only preferences: with nobody else to pick, a repeat is allowed.
##
## `lock` (2026-11-02) ties the opponents who speak to the stage that follows:
## {"drawn": [opp_ids already seated in the stage], "eligible": [opp_ids who may
## be seated in it], "seats": how many opponents it has}. An opponent speaks only
## if eligible for that stage, never more of them than it has seats, and one
## already drawn is preferred to one who would have to be swapped in
## (lock_opponents()). "lead" (2026-12-24) is the person pinned to the room's
## first seat: no other opponent speaks before them. Empty (the default) leaves the draw as it was.
static func pick_speakers(cast_rows: Array, dialogue_rows: Array, stage_id: String,
		count: int, rng: RandomNumberGenerator, hired_staff_ids: Variant = null,
		bill_id: String = "", lean: String = "", component_ids: Array = [],
		staff_chance: int = -1, avoid: Dictionary = {}, lock: Dictionary = {}) -> Array[Dictionary]:
	var remaining := PoolPicker.eligible(cast_rows, "stage_id", stage_id)
	var locking := not lock.is_empty()
	var drawn: Array = lock.get("drawn", [])
	var opponent_seats := int(lock.get("seats", 0))
	var opponents_chosen := 0
	if locking:
		var may_sit: Array = lock.get("eligible", [])
		remaining = remaining.filter(func(row: Dictionary) -> bool:
			var cid := str(row.get("character_id", ""))
			return character_kind(cid) != "opponent" or cid in may_sit)
	# Staff are the player's own team: an SFxx cast member only speaks once
	# hired. `hired_staff_ids` null means "no filter" (older callers, tests).
	if hired_staff_ids is Array:
		remaining = remaining.filter(func(row: Dictionary) -> bool:
			var cid := str(row.get("character_id", ""))
			return character_kind(cid) != "staff" or cid in hired_staff_ids)
	var dialogue_here := PoolPicker.eligible(scope_dialogue(dialogue_rows, bill_id, lean, component_ids), "stage_id", stage_id)
	# Lines about this level's bill are preferred to the general ones.
	var about_bill := dialogue_here.filter(func(row: Dictionary) -> bool:
		return is_about_a_bill(row))
	var speakers: Array[Dictionary] = []

	var heard: Dictionary = avoid.get("lines", {})
	var last_speaker := str(avoid.get("speaker", ""))

	while speakers.size() < count and not remaining.is_empty():
		var candidates := remaining
		# The stage has only so many seats for opponents.
		if locking and opponents_chosen >= opponent_seats:
			candidates = candidates.filter(func(row: Dictionary) -> bool:
				return character_kind(str(row.get("character_id", ""))) != "opponent")
			if candidates.is_empty():
				break
		var pool := _kind_pool(candidates, staff_chance, rng)
		# An opponent already drawn for the stage is preferred to a swap-in.
		if locking:
			var already := pool.filter(func(row: Dictionary) -> bool:
				return character_kind(str(row.get("character_id", ""))) != "opponent" \
					or str(row.get("character_id", "")) in drawn)
			var has_drawn_opponent := already.any(func(row: Dictionary) -> bool:
				return character_kind(str(row.get("character_id", ""))) == "opponent")
			if has_drawn_opponent:
				pool = already
			# The room's lead (a pinned opponent) speaks before any other opponent, so they are also the first one met in the room.
			var lead := pool.filter(func(row: Dictionary) -> bool:
				return character_kind(str(row.get("character_id", ""))) != "opponent" \
					or str(row.get("character_id", "")) == str(lock.get("lead", "")))
			if lead.any(func(row: Dictionary) -> bool: return character_kind(str(row.get("character_id", ""))) == "opponent"):
				pool = lead
		# Not the person who spoke last time, if anybody else will do.
		var fresh := pool.filter(func(row: Dictionary) -> bool:
			return str(row.get("character_id", "")) != last_speaker)
		if not fresh.is_empty():
			pool = fresh
		var candidate: Dictionary = pool[rng.randi_range(0, pool.size() - 1)]
		remaining.erase(candidate)
		var character_id := str(candidate.get("character_id", ""))
		if character_id.is_empty():
			continue
		# About the bill and unheard first, then anything unheard, and only
		# then a repeat (about the bill first).
		var exchange := _fresh_exchange(about_bill, character_id, heard, rng, false)
		if exchange.is_empty():
			exchange = _fresh_exchange(dialogue_here, character_id, heard, rng, false)
		if exchange.is_empty():
			exchange = _fresh_exchange(about_bill, character_id, heard, rng, true)
		if exchange.is_empty():
			exchange = _fresh_exchange(dialogue_here, character_id, heard, rng, true)
		if exchange.is_empty():
			continue
		if character_kind(character_id) == "opponent":
			opponents_chosen += 1
		speakers.append({
			"character_id": character_id,
			"character_line": str(exchange.get("character_line_en", "")),
			"player_reply": _reply(exchange),
			"line_key": line_key(_heard_id(exchange, character_id), str(exchange.get("character_line_en", ""))),
		})

	return speakers


## The opponents the next stage fights once the transition has spoken: the
## opponents who spoke come first, in the order they spoke, then whoever was
## already drawn, so the stage keeps the same number of seats (2026-11-02). An
## opponent who spoke is therefore the opponent in the next stage, never just
## somebody from its eligible pool. `table` maps opp_id to the opponent row.
static func lock_opponents(drawn: Array, spoke_ids: Array, table: Dictionary) -> Array:
	if spoke_ids.is_empty():
		return drawn
	var locked: Array = []
	var seen: Array[String] = []
	for id: Variant in spoke_ids:
		if table.has(id) and not seen.has(str(id)):
			locked.append(table[id])
			seen.append(str(id))
	for opponent: Variant in drawn:
		if locked.size() >= maxi(drawn.size(), 1):
			break
		var id := str((opponent as Dictionary).get("opp_id", ""))
		if not seen.has(id):
			locked.append(opponent)
			seen.append(id)
	return locked


## The ids of the opponents (not staff) among a transition's speakers.
static func opponent_speakers(speakers: Array) -> Array[String]:
	var ids: Array[String] = []
	for speaker: Variant in speakers:
		var id := str((speaker as Dictionary).get("character_id", ""))
		if character_kind(id) == "opponent":
			ids.append(id)
	return ids


## The key a heard line is remembered under: who said it, and what.
static func line_key(character_id: String, line: String) -> String:
	return "%s|%s" % [character_id, line]


## Which kind of candidate to draw from: with a staff chance set and both
## kinds still eligible, a roll decides staff or opponent first, so a roster
## of three staff does not drown out the opponent in the room.
static func _kind_pool(candidates: Array, staff_chance: int, rng: RandomNumberGenerator) -> Array:
	if staff_chance < 0:
		return candidates
	var staff := candidates.filter(func(row: Dictionary) -> bool:
		return character_kind(str(row.get("character_id", ""))) == "staff")
	var others := candidates.filter(func(row: Dictionary) -> bool:
		return character_kind(str(row.get("character_id", ""))) != "staff")
	if staff.is_empty() or others.is_empty():
		return candidates
	return staff if rng.randi_range(1, 100) <= staff_chance else others


## The name a heard line is remembered under: the speaker's own, or "OPPONENT" for a line any opponent may say, so a line that one
## opponent has said is not said again by another.
static func _heard_id(row: Dictionary, character_id: String) -> String:
	return ANY_OPPONENT if str(row.get("character_id", "")) == ANY_OPPONENT else character_id


## One of `character_id`'s exchanges in `rows` that has not been heard yet; with
## `allow_repeat`, any of them when every one has. {} when there is none. An
## opponent also has the rows any opponent may say (ANY_OPPONENT).
static func _fresh_exchange(rows: Array, character_id: String, heard: Dictionary,
		rng: RandomNumberGenerator, allow_repeat: bool) -> Dictionary:
	var own := PoolPicker.eligible(rows, "character_id", character_id)
	if character_kind(character_id) == "opponent":
		# `rows` is already narrowed to this stage and bill.
		for row: Dictionary in rows:
			if str(row.get("character_id", "")) == ANY_OPPONENT:
				own.append(row)
	var choices: Array = own.filter(func(row: Dictionary) -> bool:
		return not heard.has(line_key(_heard_id(row, character_id), str(row.get("character_line_en", "")))))
	if choices.is_empty() and allow_repeat:
		choices = own
	if choices.is_empty():
		return {}
	return choices[rng.randi_range(0, choices.size() - 1)]


## Everything the screen needs for `stage`'s transition — `{"speakers":
## [...], "background_id": "..."}` — or `{}` when the stage doesn't show
## one, or shows one but nobody eligible has anything written.
static func resolve(stage: Dictionary, cast_rows: Array, background_rows: Array,
		dialogue_rows: Array, rng: RandomNumberGenerator, hired_staff_ids: Variant = null,
		thought_chance: int = 0, bill_id: String = "", lean: String = "",
		component_ids: Array = [], staff_chance: int = -1, avoid: Dictionary = {},
		lock: Dictionary = {}) -> Dictionary:
	if not should_show(stage):
		return {}

	var stage_id := str(stage.get("stage_id", ""))
	var speakers := pick_speakers(cast_rows, dialogue_rows, stage_id, speaker_count(stage), rng,
		hired_staff_ids, bill_id, lean, component_ids, staff_chance, avoid, lock)
	var thought := ""
	if speakers.is_empty():
		# Nobody is available to speak (no staff hired, no opponent cast):
		# the player alone has a private thought, if one is written.
		thought = player_thought(scope_dialogue(dialogue_rows, bill_id, lean, component_ids), stage_id, rng,
			avoid.get("lines", {}))
		if thought.is_empty():
			return {}
	elif thought_chance > 0 and rng.randi_range(1, 100) <= thought_chance:
		# Speakers are available, but the player sometimes opens with a
		# private thought first (2026-10-15).
		thought = player_thought(scope_dialogue(dialogue_rows, bill_id, lean, component_ids), stage_id, rng,
			avoid.get("lines", {}))

	var background := PoolPicker.pick(background_rows, "stage_id", stage_id, rng)
	return {
		"thought": thought,
		"speakers": speakers,
		"background_id": str(background.get("background_id", "")),
	}


## One internal-thought line for the player (Character ID "PLAYER" rows in
## Transition Dialogue), scoped by Stage ID like any other row. "" if none.
static func player_thought(dialogue_rows: Array, stage_id: String, rng: RandomNumberGenerator,
		heard: Dictionary = {}) -> String:
	var mine := dialogue_rows.filter(func(row: Dictionary) -> bool:
		return str(row.get("character_id", "")) == "PLAYER")
	# Only thoughts that suit this stage count. A thought about this level's bill
	# (already scoped by the caller) is preferred to a general one, but only among
	# those that suit the stage: a bill thought pinned to another stage must not
	# hide the general ones here (tester report, 2026-12-19: ST369 had none, so the
	# whole transition was skipped).
	var here := PoolPicker.eligible(mine, "stage_id", stage_id)
	var about_bill := here.filter(func(row: Dictionary) -> bool: return is_about_a_bill(row))
	var eligible: Array = about_bill if not about_bill.is_empty() else here
	var unheard := eligible.filter(func(row: Dictionary) -> bool:
		return not heard.has(line_key("PLAYER", str(row.get("character_line_en", "")))))
	var choices: Array = unheard if not unheard.is_empty() else eligible
	if choices.is_empty():
		return ""
	return str(choices[rng.randi_range(0, choices.size() - 1)].get("character_line_en", ""))


## Rows that suit this level: the general ones (no Bill ID), plus rows about
## `bill_id` whose Stance is blank or matches the player's `lean`. A level
## without a bill (or a row about another bill) never sees bill rows.
static func scope_dialogue(rows: Array, bill_id: String, lean: String,
		component_ids: Array = []) -> Array:
	return rows.filter(func(row: Dictionary) -> bool:
		var row_components: Variant = row.get("component_ids")
		if row_components is Array and not (row_components as Array).is_empty():
			# A row about bill components: only a level whose bill uses one.
			var uses_one := false
			for id: Variant in row_components:
				if component_ids.has(id):
					uses_one = true
			if not uses_one:
				return false
			return _blank(row.get("stance")) or str(row.get("stance")) == lean
		if _blank(row.get("bill_id")):
			return true
		if str(row.get("bill_id")) != bill_id:
			return false
		return _blank(row.get("stance")) or str(row.get("stance")) == lean)


## True for a row written about a bill or about bill components.
static func is_about_a_bill(row: Dictionary) -> bool:
	var row_components: Variant = row.get("component_ids")
	return not _blank(row.get("bill_id")) or (row_components is Array and not (row_components as Array).is_empty())


static func _blank(value: Variant) -> bool:
	return value == null or str(value).strip_edges().is_empty()
