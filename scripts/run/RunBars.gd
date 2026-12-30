class_name RunBars
extends RefCounted
## The run's side of the alignment bars (2026-12-24, Cameron): holds each bar and what moved it, notes the first visit to a country,
## settles them at a week's end and moves them when the player wins a room on a topic. The rules are in AlignmentBars.
## Every function takes `gs`, the GameState autoload, which owns the two saved fields:
##   alignment_bars:   { bar_id: { "value", "opened" (the week of the first visit, NOT_VISITED before it), "history": [ { "week", "value",
##                       "change", "why", "id" } ] } }; a bar nothing has moved yet has no entry and stands at its Start
##   bar_moments_seen: { moment_id: the week it last happened }
##   bar_rooms_counted: [ stage ids ] of the rooms on a home topic that have moved a bar; none of them does it twice

const WHY_DRIFT := "drift"
const WHY_MOMENT := "moment"
const WHY_TOPIC := "topic"
const WHY_VENUE := "venue"
const WHY_EVENT := "event"
const WHY_LAW := "law"


const NOT_VISITED := -1


## True for a bar that is in the game. It moves from the first day of the run (Cameron, 2026-12-24).
static func is_running(bar_id: String) -> bool:
	return AlignmentBars.is_active(AlignmentBars.find(DataDB.bars, bar_id))


## True once the player has landed somewhere that feeds this bar. Only then does it pay.
static func is_visited(gs: Node, bar_id: String) -> bool:
	return gs.alignment_bars.has(bar_id) and int(gs.alignment_bars[bar_id]["opened"]) != NOT_VISITED


## The bars in the game, in the workbook's order.
static func running_ids() -> Array[String]:
	var ids: Array[String] = []
	for bar: Dictionary in DataDB.bars:
		if AlignmentBars.is_active(bar):
			ids.append(str(bar["bar_id"]))
	return ids


## The bar's saved entry, made the first time something has to be noted on it.
static func _entry(gs: Node, bar_id: String) -> Dictionary:
	if not gs.alignment_bars.has(bar_id):
		gs.alignment_bars[bar_id] = {"value": value_of(gs, bar_id), "opened": NOT_VISITED, "history": []}
	return gs.alignment_bars[bar_id]


## The city whose first visit makes this bar pay ("" when no region feeds it).
static func city_of(bar_id: String) -> String:
	for link: Dictionary in DataDB.region_bars:
		if str(link["bar_id"]) == bar_id:
			for region: Dictionary in DataDB.regions:
				if str(region["region_id"]) == str(link["region_id"]):
					return str(region["city"])
	return ""


## Where the bar stands.
static func value_of(gs: Node, bar_id: String) -> int:
	if gs.alignment_bars.has(bar_id):
		return int(gs.alignment_bars[bar_id]["value"])
	return AlignmentBars.start_of(AlignmentBars.find(DataDB.bars, bar_id))


static func band_of(gs: Node, bar_id: String) -> String:
	return AlignmentBars.band_at(DataDB.bar_bands, AlignmentBars.find(DataDB.bars, bar_id), value_of(gs, bar_id))


## What moved the bar, latest first.
static func history_of(gs: Node, bar_id: String) -> Array:
	var kept: Array = (gs.alignment_bars[bar_id]["history"] as Array).duplicate() if gs.alignment_bars.has(bar_id) else []
	kept.reverse()
	return kept


## The player has landed in `region_id`: from now on the bars it feeds pay. Returns the ids visited for the first time.
static func visit_region(gs: Node, region_id: String) -> Array[String]:
	var first: Array[String] = []
	for bar_id: String in AlignmentBars.bars_of_region(DataDB.region_bars, DataDB.bars, region_id):
		if not is_visited(gs, bar_id):
			_entry(gs, bar_id)["opened"] = _week(gs)
			first.append(bar_id)
	return first


## Moves a bar and notes why. Returns the points it really moved (less at either end of the bar).
static func move(gs: Node, bar_id: String, delta: int, why: String, id: String = "") -> int:
	if not is_running(bar_id) or delta == 0:
		return 0
	var before := value_of(gs, bar_id)
	var after := AlignmentBars.moved(AlignmentBars.find(DataDB.bars, bar_id), before, delta)
	var held := _entry(gs, bar_id)
	held["value"] = after
	if after != before:
		var history: Array = held["history"]
		history.append({"week": _week(gs), "value": after, "change": after - before, "why": why, "id": id})
		while history.size() > Levers.whole("bar_history_kept"):
			history.pop_front()
		RunExtremes.on_moved(gs, bar_id, before, after)
		RunPurchases.earn_city_look(gs, bar_id, after)
	return after - before


## A week ends. Each bar pays for where it stood all week if the player has been there, then drifts; every few weeks one country, in turn,
## has news. Returns one report for each bar, for the new week's cards:
##   { "bar_id", "visited", "before", "after", "drift", "moment" (its id or ""), "moment_change", "party" (points), "funds", "organizations" [ids],
##     "drift_stopped" (a law holds it), "donors" (RunExtremes.pay_donors) }
static func settle_week(gs: Node) -> Array[Dictionary]:
	var reports: Array[Dictionary] = []
	var news := AlignmentBars.news_turn(running_ids(), _week(gs), Levers.whole("bar_moment_every_weeks"), gs.run_seed)
	for bar_id: String in running_ids():
		var bar := AlignmentBars.find(DataDB.bars, bar_id)
		var report := {"bar_id": bar_id, "visited": is_visited(gs, bar_id), "before": value_of(gs, bar_id)}
		report.merge(_pay(gs, bar))
		report["donors"] = RunExtremes.pay_donors(gs, bar_id)
		report["drift_stopped"] = RunExtremes.drift_stopped(gs, bar_id)
		report["drift"] = 0 if report["drift_stopped"] else move(gs, bar_id, AlignmentBars.drift(bar, gs.run_seed, _week(gs)), WHY_DRIFT)
		report.merge(_play_moment(gs, bar) if bar_id == news else {"moment": "", "moment_change": 0})
		report["after"] = value_of(gs, bar_id)
		reports.append(report)
	RunExtremes.catch_up(gs)
	return reports


## What the bar pays each week it stands at `value` for this player (nothing before the first visit): { "party", "funds", "organizations": { id: points } }.
static func weekly_pay(gs: Node, bar_id: String, value: int) -> Dictionary:
	var pay := {"party": 0, "funds": 0, "organizations": {}}
	if not is_visited(gs, bar_id):
		return pay
	for goal: Dictionary in AlignmentBars.paid_goals(DataDB.bar_goals, bar_id, RunParties.own_party_id(gs), value):
		pay["party"] += SafeNum.to_int(goal.get("party_support"))
		pay["funds"] += SafeNum.to_int(goal.get("funds"))
		for reward: Variant in (goal["rewards"] if goal.get("rewards") is Array else []):
			var id := str((reward as Dictionary).get("target", ""))
			pay["organizations"][id] = int((pay["organizations"] as Dictionary).get(id, 0)) + SafeNum.to_int((reward as Dictionary).get("delta"))
	return pay


## The player won a room about a topic: the bar moves to the side they argued (Stages tab, Bar Effects). { bar_id: points moved }.
static func on_stage_won(gs: Node, stage: Dictionary) -> Dictionary:
	var moved := {}
	var effects := stage_effects(gs, stage)
	for bar_id: String in effects:
		moved[bar_id] = move(gs, bar_id, int(effects[bar_id]), WHY_TOPIC, str(gs.bill_stance.get("bill_id", "")))
	if not effects.is_empty() and gs.level_runner != null and is_home_topic(gs.level_runner.level):
		gs.bar_rooms_counted.append(str(stage.get("stage_id", "")))
	return moved


## True for a level about a topic argued at home. Its rooms move a bar once a game, or it could be repeated to push one country (2026-12-26,
## Cameron). The levels in the cities abroad, and the two at each bar's extremes, move it every time.
static func is_home_topic(level: Dictionary) -> bool:
	var topic := str(level.get("topic", "")) if level.get("topic") != null else ""
	return not topic.is_empty() and not Offices.is_abroad(level.get("location")) and BarExtremes.by_cell(DataDB.bar_extremes, "topic_id", topic).is_empty()


## The bars a home topic has already moved, and will not move again: what its counted rooms name.
static func counted_bars(gs: Node, level: Dictionary) -> Array[String]:
	var ids: Array[String] = []
	for stage: Dictionary in level.get("stages", []):
		if gs.bar_rooms_counted.has(str(stage.get("stage_id", ""))):
			for bar_id: String in AlignmentBars.stage_effects(stage, "Support"):
				if not ids.has(bar_id):
					ids.append(bar_id)
	return ids


## What winning `stage` would do to the bars now, for the side the player holds: {} when it moves none.
static func stage_effects(gs: Node, stage: Dictionary) -> Dictionary:
	return {} if gs.bar_rooms_counted.has(str(stage.get("stage_id", ""))) else AlignmentBars.stage_effects(stage, RunStance.stance_lean(gs))


## What winning every room of `level` would do to the bars for a player on `side`: { bar_id: points }.
static func level_effects(gs: Node, level: Dictionary, side: String) -> Dictionary:
	var sum := {}
	for stage: Dictionary in level.get("stages", []):
		var effects := {} if gs.bar_rooms_counted.has(str(stage.get("stage_id", ""))) else AlignmentBars.stage_effects(stage, side)
		for bar_id: String in effects:
			if is_running(bar_id):
				sum[bar_id] = int(sum.get(bar_id, 0)) + int(effects[bar_id])
	return sum


## A choice's Bar Effects cell (Event Choices, 2026-12-24) moves the bars. Returns what really moved, as chip entries.
static func on_event_choice(gs: Node, choice: Dictionary) -> Array:
	var chips: Array = []
	for entry: Dictionary in (choice["bar_effects"] if choice.get("bar_effects") is Array else []):
		var moved := move(gs, str(entry["target"]), int(entry["delta"]), WHY_EVENT, str(choice.get("event_id", "")))
		if moved != 0:
			chips.append({"id": str(entry["target"]), "delta": moved})
	return chips


## "Peru–Yezo Alignment +2".
static func change_line(bar_id: String, points: int) -> String:
	return Text.say("venue.effect_standing", {"name": str(AlignmentBars.find(DataDB.bars, bar_id).get("name", bar_id)), "delta": "%+d" % points})


static func _pay(gs: Node, bar: Dictionary) -> Dictionary:
	var bar_id := str(bar["bar_id"])
	var pay := weekly_pay(gs, bar_id, value_of(gs, bar_id))
	RunMeta._under_cause(gs, Text.say("record.cause_bar", {"bar": str(bar.get("name", ""))}), func() -> void:
		RunMeta._apply_meta_reward(gs, "Party support", int(pay["party"]))
		var given := RunMeta.give_funds(gs, int(pay["funds"]))
		pay["funds"] = int(given["landed"])
		pay["funds_over"] = int(given["over"])
		for id: String in pay["organizations"]:
			RunMeta._apply_booster_delta(gs, id, int(pay["organizations"][id])))
	return pay


static func _play_moment(gs: Node, bar: Dictionary) -> Dictionary:
	var bar_id := str(bar["bar_id"])
	var week := _week(gs)
	var pool := AlignmentBars.eligible_moments(DataDB.bar_moments, bar_id, band_of(gs, bar_id), week, gs.bar_moments_seen,
		gs.current_month(), DataDB.rules.get("seasons", {}))
	var moment := AlignmentBars.pick_moment(pool, gs.run_seed, bar_id, week)
	if moment.is_empty():
		return {"moment": "", "moment_change": 0}
	var id := str(moment["moment_id"])
	gs.bar_moments_seen[id] = week
	gs.record_news(id)
	return {"moment": id, "moment_change": move(gs, bar_id, int(moment["delta"]), WHY_MOMENT, id)}


static func _week(gs: Node) -> int:
	return int(gs.calendar.get("week", 0))
