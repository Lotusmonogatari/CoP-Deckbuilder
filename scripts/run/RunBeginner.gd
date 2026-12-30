class_name RunBeginner
extends RefCounted
## The beginner start of a run (2026-12-30, Cameron): the story, the guided first arena, the small cards that explain something the
## first time it matters, and the Office buttons that arrive one at a time. `gs.beginner` holds where the run stands with all of it,
## and is empty in a run that did not ask for it, which then has every button from the first day (every older save too).
##
## It changes no cost, reward, or date. Every function takes the GameState autoload first.

const GAFFE := "gaffe"
const PRESS := "press"


static func begin(gs: Node) -> void:
	gs.beginner = {"story": true, "lesson": true, "arrived": [], "news": [], "notes": []}


static func is_on(gs: Node) -> bool:
	return not gs.beginner.is_empty()


# --- The story and the lesson ------------------------------------------------------------------------------------------------------

static func story_due(gs: Node) -> bool:
	return is_on(gs) and bool(gs.beginner.get("story", false)) and not RunLevel.is_in_level(gs)


static func story_told(gs: Node) -> void:
	gs.beginner["story"] = false


static func lesson_due(gs: Node) -> bool:
	return is_on(gs) and bool(gs.beginner.get("lesson", false))


static func lesson_done(gs: Node) -> void:
	if is_on(gs):
		gs.beginner["lesson"] = false


## The gauntlet the story leads into (Rules: first_gauntlet).
static func first_gauntlet() -> Dictionary:
	return DataDB.get_level(str(DataDB.get_rule("first_gauntlet", "")))


## Starts it, as choosing it in the Office would. False when it cannot be started from here: the Office opens instead.
static func start_first_gauntlet(gs: Node) -> bool:
	var level := first_gauntlet()
	if level.is_empty() or not RunOffices.level_office_refusal(gs, level).is_empty():
		return false
	var runner := LevelRunner.new(BattleSetup.expand_level(level))
	if not runner.is_valid():
		return false
	RunLevel.begin_level(gs, runner)
	return true


# --- The small cards ---------------------------------------------------------------------------------------------------------------

## True the first time `note` (GAFFE or PRESS) comes up in a beginner's run.
static func note_due(gs: Node, note: String) -> bool:
	return is_on(gs) and not (gs.beginner.get("notes", []) as Array).has(note)


static func note_read(gs: Node, note: String) -> void:
	if note_due(gs, note):
		(gs.beginner["notes"] as Array).append(note)


# --- The Office's buttons ----------------------------------------------------------------------------------------------------------

## Whether the Office shows the button `key` (one of BeginnerOffice.ALL).
static func has_button(gs: Node, key: String) -> bool:
	return not is_on(gs) or (gs.beginner.get("arrived", []) as Array).has(key)


## Lets in every button that has been earned since the last look, and keeps its name for the card that tells of it.
static func update(gs: Node) -> void:
	if not is_on(gs):
		return
	var facts := _facts(gs)
	var numbers := _numbers()
	for key: String in BeginnerOffice.earned(facts, numbers):
		if has_button(gs, key):
			continue
		(gs.beginner["arrived"] as Array).append(key)
		if key != BeginnerOffice.PROMISES or bool(facts["promise"]):   # with nothing promised, its button simply joins the others
			(gs.beginner["news"] as Array).append(key)
		if key == BeginnerOffice.MARKET:
			gs.beginner["near"] = BeginnerOffice.near_limit(facts, numbers)


## The buttons that have arrived and not been told of yet. Reading them is the telling.
static func take_news(gs: Node) -> Array[String]:
	var out: Array[String] = []
	if is_on(gs):
		out.assign(gs.beginner.get("news", []))
		gs.beginner["news"] = []
	return out


static func has_news(gs: Node) -> bool:
	return is_on(gs) and not (gs.beginner.get("news", []) as Array).is_empty()


## The Market came because the Funds are near their limit.
static func came_near_limit(gs: Node) -> bool:
	return bool(gs.beginner.get("near", false))


static func _facts(gs: Node) -> Dictionary:
	return {
		"gauntlets": gs.levels_completed_count, "week": int(gs.calendar.get("week", 0)), "weekend": RunCalendar.in_weekend(gs),
		"funds": int(gs.meta.get("Funds", 0)), "funds_limit": RunMeta.funds_limit(gs),
		"event": not gs.event_last_at.is_empty() or not gs.decision_log.is_empty() or not EventsModel.coming().is_empty() or not EventsModel.optional_rows().is_empty(),
		"promise": not gs.promises.is_empty(), "request": not gs.patron_requests.is_empty(), "hired": not gs.staff_hired.is_empty(),
	}


static func _numbers() -> Dictionary:
	return {
		"results_after": Levers.whole("beginner_reputation_after_gauntlets"), "staff_after": Levers.whole("beginner_office_management_after_gauntlets"),
		"market_after": Levers.whole("beginner_market_after_gauntlets"), "market_share": Levers.num("beginner_market_funds_share"),
		"whole_week": Levers.whole("beginner_whole_office_week"),
	}
