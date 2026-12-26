class_name StreetPavement
extends RefCounted
## Hitting the Pavement (2026-12-26, from the content team's rules): people stream past the player's crate, four can stop at once, and each waits only so
## long. Hand them something and they walk on; one with a question stops the clock, and the player answers with one of three cards. The stand ends with
## the clock, or sooner when too many have walked off. Pure and UI-free; the numbers are Balance rows and the Times of Day tab's.
##
## A place holds {} or {person, left, patience, question ({} when they ask nothing), waited}.

const STRONG := "S"
const WEAK := "W"

var places: Array = [{}, {}, {}, {}]
var seconds_left := 0.0
var warmth := 0
var walked_off := 0
var limit := 0
var over := false
var moved_along := false
var stopped := 0
## The question being answered: {place, person, question, cards: [card IDs]}, or {} while the street moves.
var asking: Dictionary = {}
var answers: Array = []
var met: Dictionary = {}

var _coming: Array = []
var _arrival := 1.0
var _patience := 1.0
var _one_in := 0
var _since := 0.0
var _staff := 0
var _staff_clock := 0.0
var _staff_every := 1.0
var _redeal := false
var _ask: Callable
var _cards: Dictionary = {}
var _deck: Array = []
var _rng := RandomNumberGenerator.new()


## `cfg`: people (in the order they come), seconds, arrival, patience, one_in (one person in this many asks), limit (how many may walk off), staff,
## announcer (bool), ask (Callable(person) -> question), deck (card IDs), cards ({id: row}), slower (2 = everything takes twice as long), seed.
func setup(cfg: Dictionary) -> void:
	_rng.seed = int(cfg.get("seed", 0))
	var slower := maxf(1.0, float(cfg.get("slower", 1.0)))
	_coming = (cfg.get("people", []) as Array).duplicate()
	seconds_left = float(cfg["seconds"]) * slower
	_arrival = float(cfg["arrival"]) * slower
	_patience = float(cfg["patience"]) * slower
	_one_in = int(cfg.get("one_in", 0))
	limit = int(cfg.get("limit", 0))
	_staff = int(cfg.get("staff", 0))
	_staff_every = Levers.num("pavement_staff_seconds") * slower / maxi(1, _staff)
	_redeal = bool(cfg.get("announcer", false))
	_ask = cfg["ask"]
	_cards = cfg.get("cards", {})
	_deck = (cfg.get("deck", []) as Array).duplicate()
	_since = _arrival   # someone stops at once


## Time passes. Returns what happened, in order: [{kind: "came" | "walked_off" | "staff", place}]. "staff" means a helper reaches for a tissue for
## whoever has waited longest; the caller hands it over (give()) if there is one in the box.
func tick(delta: float) -> Array:
	var out: Array = []
	if over or not asking.is_empty():
		return out
	seconds_left = maxf(0.0, seconds_left - delta)
	for i in places.size():
		var place: Dictionary = places[i]
		if place.is_empty():
			continue
		place["left"] = float(place["left"]) - delta
		if float(place["left"]) <= 0.0:
			out.append({"kind": "walked_off", "place": i, "person": place["person"]})
			places[i] = {}
			walked_off += 1
	_since += delta
	var free := range(places.size()).filter(func(i: int) -> bool: return (places[i] as Dictionary).is_empty())
	if _since >= _arrival and not free.is_empty() and not _coming.is_empty() and seconds_left > 0.0:
		_since = 0.0
		var at := int(free[_rng.randi_range(0, free.size() - 1)])
		_stop_at(at, _coming.pop_front())
		out.append({"kind": "came", "place": at})
	if _staff > 0:
		_staff_clock += delta
		if _staff_clock >= _staff_every:
			var who := _longest_waiting()
			if who >= 0:
				_staff_clock = 0.0
				out.append({"kind": "staff", "place": who})
	if walked_off > limit:
		moved_along = true
	if seconds_left <= 0.0 or moved_along:
		over = true
	return out


func _stop_at(at: int, person: Dictionary) -> void:
	var asks := _one_in > 0 and not _deck.is_empty() and _rng.randi_range(1, _one_in) == 1
	stopped += 1
	met[str(person["id"])] = person
	places[at] = {"person": person, "left": _patience, "patience": _patience, "question": _ask.call(person) if asks else {}}


## The place of whoever is closest to walking off and only wants something in their hand, or -1.
func _longest_waiting() -> int:
	var found := -1
	for i in places.size():
		var place: Dictionary = places[i]
		if not place.is_empty() and (place["question"] as Dictionary).is_empty() and (found < 0 or float(place["left"]) < float(places[found]["left"])):
			found = i
	return found


func has_question(at: int) -> bool:
	return not (places[at] as Dictionary).is_empty() and not (places[at]["question"] as Dictionary).is_empty()


## Something goes in a person's hand, and they walk on. Not for someone who came to ask.
func give(at: int, item_warmth: int) -> bool:
	if over or not asking.is_empty() or (places[at] as Dictionary).is_empty() or has_question(at):
		return false
	warmth += item_warmth
	places[at] = {}
	return true


## Stops the street for a question and deals three cards.
func hear(at: int) -> bool:
	if over or not asking.is_empty() or not has_question(at):
		return false
	asking = {"place": at, "person": places[at]["person"], "question": places[at]["question"], "cards": _deal()}
	return true


func _deal() -> Array:
	var pile := _deck.duplicate()
	for i in range(pile.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var kept: Variant = pile[i]
		pile[i] = pile[j]
		pile[j] = kept
	return pile.slice(0, Levers.whole("pavement_cards"))


func can_redeal() -> bool:
	return _redeal and not asking.is_empty()


## The Announcer's one trick a stand: three new cards.
func redeal() -> bool:
	if not can_redeal():
		return false
	_redeal = false
	asking["cards"] = _deal()
	return true


func suit_of(card_id: String) -> String:
	return str((_cards.get(card_id, {}) as Dictionary).get("suit", ""))


## What an answer is worth: the question's grade for the suit, and more when the person's group prefers it (or its kin).
func worth(card_id: String) -> Dictionary:
	var suit := suit_of(card_id)
	var person: Dictionary = asking["person"]
	var grade := str((asking["question"] as Dictionary).get("grades", {}).get(suit, "M"))
	var points := Levers.whole("street_grade_strong") if grade == STRONG else (Levers.whole("street_grade_weak") if grade == WEAK else Levers.whole("street_grade_medium"))
	var group := 0
	if not str(person.get("suit", "")).is_empty():
		if str(person["suit"]) == suit:
			group = Levers.whole("pavement_group_match")
		elif str(person.get("kin", "")) == suit:
			group = Levers.whole("pavement_group_kin")
	return {"grade": grade, "question": points, "group": group, "warmth": points + group}


## Answers with one of the dealt cards: worth()'s Dictionary, and the street moves again.
func answer(card_id: String) -> Dictionary:
	if asking.is_empty() or not (asking["cards"] as Array).has(card_id):
		return {}
	var out := worth(card_id)
	warmth += int(out["warmth"])
	answers.append({"question": asking["question"], "asker": asking["person"], "card": card_id, "suit": suit_of(card_id), "grade": out["grade"], "warmth": out["warmth"]})
	places[int(asking["place"])] = {}
	asking = {}
	return out


func finish() -> int:
	over = true
	return warmth
