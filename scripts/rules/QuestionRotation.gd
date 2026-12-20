class_name QuestionRotation
extends RefCounted
## Which of a visitor's applicable questions to ask next (Cameron, 2026-12-20):
## a visitor who comes back is never asked the same question until every
## question that applies to them in this room has been asked once. A visitor
## with five applicable questions asks all five, in a random order, before the
## first one can come round again.
##
## Pure and UI-free (CLAUDE.md section 12): the caller supplies the random
## generator and the list of question IDs this visitor has already asked
## (GameState.visitor_questions_asked); this returns the pick and the new list.


## From `pool` (question rows, each with "question_id") picks one the visitor
## has not asked yet. `asked` is the visitor's question IDs so far. When every
## question in the pool has been asked, those IDs are forgotten (the cycle
## starts again) and the pick is made from the whole pool. Returns
## {"question": Dictionary, "asked": Array}; an empty pool gives an empty
## question and `asked` unchanged. IDs of questions outside the pool (asked in
## another bill's level) are kept as they were.
static func pick(pool: Array, asked: Array, rng: RandomNumberGenerator) -> Dictionary:
	if pool.is_empty():
		return {"question": {}, "asked": asked.duplicate()}
	var pool_ids: Array = []
	for question: Variant in pool:
		pool_ids.append(str((question as Dictionary).get("question_id", "")))
	var history: Array = asked.duplicate()
	var fresh: Array = pool.filter(func(question: Variant) -> bool:
		return not history.has(str((question as Dictionary).get("question_id", ""))))
	if fresh.is_empty():
		# Every applicable question has had its turn: begin a new round.
		history = history.filter(func(id: Variant) -> bool: return not pool_ids.has(id))
		fresh = pool
	var chosen: Dictionary = fresh[rng.randi() % fresh.size()]
	history.append(str(chosen.get("question_id", "")))
	return {"question": chosen, "asked": history}
