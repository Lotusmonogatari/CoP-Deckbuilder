class_name StreetSpeech
extends RefCounted
## Streetside Speech (2026-12-26, from the content team's rules): one crowd in three rows, a few questions, and a hand of cards from the player's
## deck. Every card answers one person and moves the whole crowd: people whose organization prefers the suit step closer, others stay or step back
## when the answer is weak. After each answer the front row can be given something. Pure and UI-free; the numbers are Balance rows.
##
## A person: {id, name, title, org ("" for none), suit (what the org prefers, "" for none), kin (that suit's kin), known (the player can see the
## group)}. A question: {id, text, grades: {suit: "S" | "M" | "W"}}.

const FRONT := 0
const MIDDLE := 1
const BACK := 2
const STRONG := "S"
const MEDIUM := "M"
const WEAK := "W"

var rows: Array = [[], [], []]
var hand: Array[String] = []
var question: Dictionary = {}
var asker: Dictionary = {}
var number := 0
var total := 0
var warmth := 0
var gaffes := 0
var gaffe_limit := 0
var gifts_left := 0
var over := false
var moved_along := false
var last_suit := ""
## [{question, asker, card, suit, grade, warmth}] and [{person, item, reaction, warmth}], for the end screen.
var answers: Array = []
var given: Array = []
var heard: Dictionary = {}
var hold_back_used := false
var left_count := 0

var _cards: Dictionary = {}
var _draw_pile: Array[String] = []
var _waiting: Array = []
var _ask: Callable
var _staff := 0
var _announcer := false
var _new_people := 0
var _leave_back := 0
var _rng := RandomNumberGenerator.new()


## `cfg`: crowd (people, the first `start` stand there at once and the rest drift in), start, new_people, questions, deck (card IDs), cards ({id: row}),
## ask (Callable(person) -> question), gaffe_limit, staff (how many came along), announcer (bool), leave_back (people the weather sends home), seed.
func setup(cfg: Dictionary) -> void:
	_rng.seed = int(cfg.get("seed", 0))
	_cards = cfg.get("cards", {})
	_ask = cfg["ask"]
	_staff = int(cfg.get("staff", 0))
	_announcer = bool(cfg.get("announcer", false))
	_new_people = int(cfg.get("new_people", 0))
	_leave_back = int(cfg.get("leave_back", 0))
	total = int(cfg.get("questions", 0))
	gaffe_limit = int(cfg.get("gaffe_limit", 0))
	_draw_pile.assign(cfg.get("deck", []))
	_shuffle(_draw_pile)
	_fill_hand()
	var crowd: Array = cfg.get("crowd", [])
	var start := mini(int(cfg.get("start", 0)), crowd.size())
	for i in start:
		_seat(crowd[i], MIDDLE if i % 2 == 0 else BACK)
	_waiting = crowd.slice(start)
	_next_question()


func places(row: int) -> int:
	return Levers.whole("speech_front_places") + _staff if row == FRONT else Levers.whole("speech_row_places")


func people() -> Array:
	return rows[FRONT] + rows[MIDDLE] + rows[BACK]


func row_of(person_id: String) -> int:
	for row in 3:
		for person: Dictionary in rows[row]:
			if str(person["id"]) == person_id:
				return row
	return -1


func _shuffle(pile: Array) -> void:
	for i in range(pile.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var kept: Variant = pile[i]
		pile[i] = pile[j]
		pile[j] = kept


func _fill_hand() -> void:
	while hand.size() < Levers.whole("speech_hand") and not _draw_pile.is_empty():
		hand.append(_draw_pile.pop_back())


## Seats a person in a row, or the next one back with room. False when the street is full.
func _seat(person: Dictionary, row: int) -> bool:
	for at in range(row, 3):
		if (rows[at] as Array).size() < places(at):
			(rows[at] as Array).append(person)
			heard[str(person["id"])] = person
			return true
	return false


func _next_question() -> void:
	if number >= total or people().is_empty():
		over = true
		return
	number += 1
	# Whoever asks is someone who has not asked yet, from the front backward, so stepping closer earns a voice.
	var asked := answers.map(func(a: Dictionary) -> String: return str((a["asker"] as Dictionary)["id"]))
	var free: Array = people().filter(func(p: Dictionary) -> bool: return not asked.has(str(p["id"])))
	asker = (free if not free.is_empty() else people())[_rng.randi_range(0, mini(3, (free if not free.is_empty() else people()).size() - 1))]
	question = _ask.call(asker)


func suit_of(card_id: String) -> String:
	return str((_cards.get(card_id, {}) as Dictionary).get("suit", ""))


func grade_of(suit: String) -> String:
	return str((question.get("grades", {}) as Dictionary).get(suit, MEDIUM))


## Which way one person would move for a suit and grade: 1 closer, 0 stay, -1 back.
static func step_for(person: Dictionary, suit: String, grade: String) -> int:
	var likes := str(person.get("suit", ""))
	if str(person.get("org", "")).is_empty() or likes.is_empty():
		return 1 if grade == STRONG else (-1 if grade == WEAK else 0)
	if likes == suit:
		return 1
	if str(person.get("kin", "")) == suit:
		return 0
	return -1 if grade == WEAK else 0


## Warmth from the answer itself. Early in the speech a strong answer is worth a little more (people are still deciding whether to stay).
func answer_warmth(grade: String) -> int:
	match grade:
		STRONG: return Levers.whole("street_grade_strong") + (Levers.whole("speech_early_bonus") if number * 2 <= total else 0)
		WEAK: return Levers.whole("street_grade_weak")
	return Levers.whole("street_grade_medium")


## What a card would do, before it is played: {repeat, grade, warmth, moves: {person_id: 1 | 0 | -1}, closer, stay, back}. Nobody moves for the same
## suit twice running.
func preview(card_id: String) -> Dictionary:
	var suit := suit_of(card_id)
	var grade := grade_of(suit)
	var out := {"repeat": suit == last_suit, "grade": grade, "warmth": answer_warmth(grade), "moves": {}, "closer": 0, "stay": 0, "back": 0}
	for row in 3:
		for person: Dictionary in rows[row]:
			var step := 0 if bool(out["repeat"]) else step_for(person, suit, grade)
			if step > 0 and row == FRONT:
				step = 0   # already as close as they can be
			out["moves"][str(person["id"])] = step
			out["closer" if step > 0 else ("back" if step < 0 else "stay")] += 1
	return out


## The Announcer's one trick a stand: for the next answer the Back row stays, whatever is said.
func hold_the_back() -> bool:
	if not _announcer or hold_back_used:
		return false
	hold_back_used = true
	_holding = true
	return true

var _holding := false


func can_hold_the_back() -> bool:
	return _announcer and not hold_back_used


## Plays a card as the answer. Returns {grade, warmth, closer: [ids], back: [ids], left: [people], repeat, moved_along}.
func answer(card_id: String) -> Dictionary:
	if over or not hand.has(card_id):
		return {}
	var plan := preview(card_id)
	var suit := suit_of(card_id)
	hand.erase(card_id)
	_draw_pile.insert(0, card_id)
	warmth += int(plan["warmth"])
	gaffes += maxi(0, int((_cards.get(card_id, {}) as Dictionary).get("gaffe", 0) if (_cards.get(card_id, {}) as Dictionary).get("gaffe") != null else 0))
	answers.append({"question": question, "asker": asker, "card": card_id, "suit": suit, "grade": plan["grade"], "warmth": plan["warmth"]})
	var out := {"grade": plan["grade"], "warmth": int(plan["warmth"]), "closer": [], "back": [], "left": [], "repeat": plan["repeat"], "moved_along": false}
	_move_crowd(plan["moves"], out)
	_holding = false
	last_suit = suit
	# Late in the speech a crowd on the move warms the street by itself.
	if number * 2 > total:
		warmth += (out["closer"] as Array).size() / maxi(1, Levers.whole("speech_late_closer_for_one"))
	gifts_left = Levers.whole("speech_gifts") + _staff
	if gaffe_limit > 0 and gaffes >= gaffe_limit:
		moved_along = true
		over = true
		out["moved_along"] = true
	return out


func _move_crowd(moves: Dictionary, out: Dictionary) -> void:
	# Closer first, from the front backward, so a place freed in front is taken at once; then back, from the back forward.
	for row in [MIDDLE, BACK]:
		for person: Dictionary in (rows[row] as Array).duplicate():
			if int(moves.get(str(person["id"]), 0)) > 0 and (rows[row - 1] as Array).size() < places(row - 1):
				(rows[row] as Array).erase(person)
				(rows[row - 1] as Array).append(person)
				(out["closer"] as Array).append(str(person["id"]))
	for row in [BACK, MIDDLE, FRONT]:
		for person: Dictionary in (rows[row] as Array).duplicate():
			if int(moves.get(str(person["id"]), 0)) >= 0:
				continue
			if row == BACK:
				if _holding:
					continue
				_go_home(person, out["left"])
			elif (rows[row + 1] as Array).size() < places(row + 1):
				(rows[row] as Array).erase(person)
				(rows[row + 1] as Array).append(person)
				(out["back"] as Array).append(str(person["id"]))


func _go_home(person: Dictionary, left: Array) -> void:
	(rows[BACK] as Array).erase(person)
	left.append(person)
	left_count += 1
	warmth += Levers.whole("speech_leave_warmth")


## True while this person can be given something: in the front row, nothing given yet, and a gift left this turn.
func can_give(person_id: String) -> bool:
	return gifts_left > 0 and row_of(person_id) == FRONT and not given.any(func(g: Dictionary) -> bool: return str((g["person"] as Dictionary)["id"]) == person_id)


## Gives an item to someone in the front row. `reaction` is StreetGifts.reaction's word, `item_warmth` its worth. A liked gift wins the person: they
## leave happy and make room. Returns true when it was given.
func give(person_id: String, item_id: String, reaction: String, item_warmth: int) -> bool:
	if not can_give(person_id):
		return false
	for person: Dictionary in rows[FRONT]:
		if str(person["id"]) != person_id:
			continue
		gifts_left -= 1
		warmth += item_warmth
		given.append({"person": person, "item": item_id, "reaction": reaction, "warmth": item_warmth})
		if reaction == StreetGifts.LIKED:
			(rows[FRONT] as Array).erase(person)
		return true
	return false


## Moves on: the weather sends someone home, new people drift in, a card is drawn and the next question comes. Returns {left: [people], came: [people]}.
func next() -> Dictionary:
	var out := {"left": [], "came": []}
	if over:
		return out
	gifts_left = 0
	for i in _leave_back:
		if not (rows[BACK] as Array).is_empty():
			_go_home((rows[BACK] as Array).back(), out["left"])
	if number < total:
		for i in _new_people:
			if not _waiting.is_empty() and _seat(_waiting[0], BACK):
				(out["came"] as Array).append(_waiting.pop_front())
	_fill_hand()
	_next_question()
	return out


## The speech is over (or packed up early): the people still standing close add their Warmth, unless the site asked the player to move along.
func finish() -> int:
	over = true
	if not moved_along:
		warmth += (rows[FRONT] as Array).size() * Levers.whole("speech_end_front") + (rows[MIDDLE] as Array).size() * Levers.whole("speech_end_middle")
	return warmth
