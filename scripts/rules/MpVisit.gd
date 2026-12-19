class_name MpVisit
extends RefCounted
## The member visit (influence building, 2026-10-19, Cameron). In a patron
## Flagship the player may receive a member of parliament from a party that
## still has seats outside the player's side. A short exchange of questions
## (answered in rhetorical styles) sets a rapport score, the rapport changes
## the starting support of a one-on-one fight, and winning the fight wins the
## member over: one seat for the player's pick, for that vote only (BillAssist).
##
## Every member in the Opponents tab is one seat (a party's members add up to
## its seats), so a member won over is literally one seat.
##
## Pure and UI-free (CLAUDE.md section 12): the caller supplies the people,
## the question pool and the random generator.

const VISIT_STAGE := "ST260"
const FIGHT_STAGE := "ST261"
## The six suits, in suits.json order.
static func styles() -> Array[String]:
	return Levers.suit_names


const STRONG := "S"
const MEDIUM := "M"
const WEAK := "W"


## A party from `visit_parties` that has at least one seat outside `pick`, i.e.
## is not already entirely on the player's side. With an `rng` it is drawn at
## random from every such party (so visits are not always the same party); with
## none it is the first in the list (priority order). "" when every listed party
## is maxed out (no visit is offered).
static func pick_party(visit_parties: Array, positions: Array, pick: String = "Yes",
		rng: RandomNumberGenerator = null) -> String:
	var open: Array[String] = []
	var weights: Array[int] = []
	for party_id: Variant in visit_parties:
		for position: Dictionary in positions:
			if str(position.get("party_id", "")) != str(party_id):
				continue
			var outside := 0
			for bucket: String in FloorVoteEngine.BUCKETS:
				if bucket != pick:
					outside += int(position.get("votes_%s" % bucket.to_lower(), 0))
			if outside > 0:
				open.append(str(party_id))
				weights.append(outside)
	if open.is_empty():
		return ""
	if rng == null:
		return open[0]
	# Weighted by the seats a sway could still win there (component plan 4.7,
	# 2026-11-03), so a party with 20 open seats is visited more than one with 5.
	var total := 0
	for weight in weights:
		total += weight
	var roll := rng.randi_range(1, total)
	for index in open.size():
		roll -= weights[index]
		if roll <= 0:
			return open[index]
	return open[open.size() - 1]


## Members of `party_name`: opponents with that party (MPs sit on committees).
static func members_of(opponents: Array, party_name: String) -> Array:
	return opponents.filter(func(opponent: Dictionary) -> bool:
		return str(opponent.get("party", "")).strip_edges() == party_name)


## One member to visit: from the party's members on the bill's hearing
## committee when at least `min_committee_pool` of them sit there, otherwise from
## the whole party (a pool of one or two would send the same person every time);
## leaning toward people the player has met the fewest times (PeopleDraw).
## `committee_name` is the committee's name, the same text an MP's Role holds.
static func pick_member(opponents: Array, party_name: String, committee_name: String,
		faced: Dictionary, rng: RandomNumberGenerator, min_committee_pool: int = 3,
		committee_percent: int = 100) -> Dictionary:
	var pool := members_of(opponents, party_name)
	var on_committee: Array = pool.filter(func(opponent: Dictionary) -> bool:
		return str(opponent.get("role", "")).strip_edges() == committee_name)
	# A committee member only `committee_percent` of the time (Balance: MP Visit:
	# Committee Member Percent, component plan 4.6, 2026-11-03), for variety.
	var use_committee := committee_percent >= 100 or (committee_percent > 0 and rng.randi_range(1, 100) <= committee_percent)
	if use_committee and on_committee.size() >= min_committee_pool:
		pool = on_committee
	var drawn := PeopleDraw.pick(pool, "opp_id", faced, 1, [], rng)
	return drawn[0] if not drawn.is_empty() else {}


## The visit for a member a workbook level names (2026-12-15, Cameron): the same
## shape PatronLevel draws for a sponsored bill, but the member is fixed and the
## questions are asked about `topic` (a verb phrase, such as "repeal the rules").
## {} when the member has no party row or the question pool is empty.
static func build_named_visit(member: Dictionary, party: Dictionary, stems: Array, answers: Array,
		count: int, topic: String, rng: RandomNumberGenerator) -> Dictionary:
	if member.is_empty() or party.is_empty():
		return {}
	var questions := build_questions(member, stems, answers, count, topic, rng)
	if questions.is_empty():
		return {}
	return {
		"party_id": str(party.get("party_id", "")), "party_name": str(party.get("name", "")),
		"opp_id": str(member.get("opp_id", "")), "member_name": str(member.get("name", "")),
		"questions": questions, "rapport": 0, "taken": false, "won": false,
	}


## A level that names no Visit Members still gets a visit: any seated member
## (an opponent who belongs to a party) not already named, picked at random
## (2026-12-18, Cameron's "any seated member" fallback). {} when none exist.
static func fallback_member(opponents: Array, excluded_ids: Array, rng: RandomNumberGenerator) -> Dictionary:
	var pool: Array = []
	for row: Variant in opponents:
		if not (row is Dictionary):
			continue
		var member := row as Dictionary
		var party: Variant = member.get("party")
		if party == null or str(party).is_empty():
			continue
		if excluded_ids.has(str(member.get("opp_id", ""))):
			continue
		pool.append(member)
	if pool.is_empty():
		return {}
	return pool[rng.randi_range(0, pool.size() - 1)]


## How a style lands with this member: Strong for either of their first two
## styles, Medium for their third, Weak for any other.
static func grade(member: Dictionary, style: String) -> String:
	if style == str(member.get("suit_1", "")) or style == str(member.get("suit_2", "")):
		return STRONG
	if style == str(member.get("suit_3", "")):
		return MEDIUM
	return WEAK


## Rapport points for a grade (levers: strong, medium, weak).
static func points(grade_letter: String, strong: int, medium: int, weak: int) -> int:
	match grade_letter:
		STRONG: return strong
		MEDIUM: return medium
		_: return weak


## Four distinct styles for one question, at least one of them a style the
## member favors, so every question has a good answer. Order is shuffled.
static func choose_styles(member: Dictionary, rng: RandomNumberGenerator) -> Array:
	var favored: Array = []
	for key: String in ["suit_1", "suit_2"]:
		var style := str(member.get(key, ""))
		if styles().has(style) and not favored.has(style):
			favored.append(style)
	var pool: Array = styles().duplicate()
	_shuffle(pool, rng)
	var chosen: Array = []
	if not favored.is_empty():
		chosen.append(favored[rng.randi_range(0, favored.size() - 1)])
	for style: Variant in pool:
		if chosen.size() >= 4:
			break
		if not chosen.has(style):
			chosen.append(style)
	_shuffle(chosen, rng)
	return chosen


## The answer lines for one style and question kind: the lines written for that
## kind first, then the generic lines (blank kind), then any line in the style.
static func answer_lines(answers: Array, style: String, kind: String) -> Array:
	var of_kind: Array = []
	var generic: Array = []
	var any_kind: Array = []
	for row: Dictionary in answers:
		if str(row.get("style", "")) != style:
			continue
		any_kind.append(row)
		var row_kind: Variant = row.get("reply_kind")
		if row_kind == null or str(row_kind).is_empty():
			generic.append(row)
		elif not kind.is_empty() and str(row_kind) == kind:
			of_kind.append(row)
	if not of_kind.is_empty():
		return of_kind
	return generic if not generic.is_empty() else any_kind


## `count` questions: [{"text", "choices": [{"letter", "style", "text", "grade"}]}].
## `stems` are Visit Questions rows (text_en with {component}); `answers` are
## Visit Answers rows (style, reply_kind, line_en). A stem is not repeated in one
## visit. `component_phrase` is one phrase or a list of them: with a list the
## questions take the parts in turn, so a bill of three parts is asked about all
## three (2026-11-03). An answer is chosen to fit the question's Reply Kind.
static func build_questions(member: Dictionary, stems: Array, answers: Array, count: int,
		component_phrase: Variant, rng: RandomNumberGenerator) -> Array:
	var phrases: Array = component_phrase if component_phrase is Array else [str(component_phrase)]
	if phrases.is_empty():
		phrases = [""]
	var out: Array = []
	var pool := stems.duplicate()
	_shuffle(pool, rng)
	for index in range(mini(count, pool.size())):
		var phrase := str(phrases[index % phrases.size()])
		var kind_cell: Variant = (pool[index] as Dictionary).get("reply_kind")
		var kind := "" if kind_cell == null else str(kind_cell)
		var styles := choose_styles(member, rng)
		var choices: Array = []
		for slot in range(styles.size()):
			var style: String = styles[slot]
			var lines := answer_lines(answers, style, kind)
			var line := ""
			if not lines.is_empty():
				line = str((lines[rng.randi_range(0, lines.size() - 1)] as Dictionary).get("line_en", ""))
			choices.append({
				"letter": "ABCD"[slot], "style": style,
				"text": line.replace("{component}", phrase),
				"grade": grade(member, style),
			})
		out.append({
			"text": str((pool[index] as Dictionary).get("text_en", "")).replace("{component}", phrase),
			"choices": choices,
		})
	return out


## The member's styles in order of preference, without repeats (some members
## list the same style twice).
static func favored_styles(member: Dictionary) -> Array:
	var out: Array = []
	for key: String in ["suit_1", "suit_2", "suit_3"]:
		var style := str(member.get(key, ""))
		if styles().has(style) and not out.has(style):
			out.append(style)
	return out


## Whether the hired person in the briefing role (the Staff Roles tab names it) is senior enough to brief the
## player (staff rank = the tier stored for the hire).
static func briefing_available(staff_hired: Dictionary, min_rank: int, briefing_role: String) -> bool:
	var hired: Variant = staff_hired.get(briefing_role)
	return hired is Dictionary and int((hired as Dictionary).get("tier", 0)) >= min_rank


## Starting support the player gets in the fight (negative for bad rapport).
static func start_bonus(rapport: int, per_point: int) -> int:
	return rapport * per_point


static func _shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for index in range(items.size() - 1, 0, -1):
		var swap := rng.randi_range(0, index)
		var held: Variant = items[index]
		items[index] = items[swap]
		items[swap] = held
