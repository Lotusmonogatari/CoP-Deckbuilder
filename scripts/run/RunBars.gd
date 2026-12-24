class_name RunBars
extends RefCounted
## The run's side of the alignment bars (2026-12-24, Cameron): holds each bar and what moved it, opens one on the first landing,
## settles them at a week's end and moves them when the player wins a room on a topic. The rules are in AlignmentBars.
## Every function takes `gs`, the GameState autoload, which owns the two saved fields:
##   alignment_bars:   { bar_id: { "value", "opened" (week number), "history": [ { "week", "value", "change", "why", "id" } ] } }
##   bar_moments_seen: { moment_id: the week it last happened }

const WHY_DRIFT := "drift"
const WHY_MOMENT := "moment"
const WHY_TOPIC := "topic"
const WHY_VENUE := "venue"
const WHY_EVENT := "event"


## True once the player has landed somewhere that feeds this bar.
static func is_open(gs: Node, bar_id: String) -> bool:
	return gs.alignment_bars.has(bar_id)


## Where the bar stands. Before the first landing it rests at its Start.
static func value_of(gs: Node, bar_id: String) -> int:
	if is_open(gs, bar_id):
		return int(gs.alignment_bars[bar_id]["value"])
	return AlignmentBars.start_of(AlignmentBars.find(DataDB.bars, bar_id))


static func band_of(gs: Node, bar_id: String) -> String:
	return AlignmentBars.band_at(DataDB.bar_bands, AlignmentBars.find(DataDB.bars, bar_id), value_of(gs, bar_id))


## What moved the bar, latest first.
static func history_of(gs: Node, bar_id: String) -> Array:
	var kept: Array = (gs.alignment_bars[bar_id]["history"] as Array).duplicate() if is_open(gs, bar_id) else []
	kept.reverse()
	return kept


## The player has landed in `region_id`: the bars it feeds start to move and to pay. Returns the ids opened for the first time.
static func open_for_region(gs: Node, region_id: String) -> Array[String]:
	var opened: Array[String] = []
	for bar_id: String in AlignmentBars.bars_of_region(DataDB.region_bars, DataDB.bars, region_id):
		if not is_open(gs, bar_id):
			gs.alignment_bars[bar_id] = {"value": value_of(gs, bar_id), "opened": _week(gs), "history": []}
			opened.append(bar_id)
	return opened


## Moves an open bar and notes why. Returns the points it really moved (less at either end of the bar).
static func move(gs: Node, bar_id: String, delta: int, why: String, id: String = "") -> int:
	if not is_open(gs, bar_id) or delta == 0:
		return 0
	var before := value_of(gs, bar_id)
	var after := AlignmentBars.moved(AlignmentBars.find(DataDB.bars, bar_id), before, delta)
	var held: Dictionary = gs.alignment_bars[bar_id]
	held["value"] = after
	if after != before:
		var history: Array = held["history"]
		history.append({"week": _week(gs), "value": after, "change": after - before, "why": why, "id": id})
		while history.size() > Levers.whole("bar_history_kept"):
			history.pop_front()
	return after - before


## A week ends. Each open bar pays for where it stood all week, then drifts, then plays a moment when one is due. Returns one
## report for each open bar, for the new week's card:
##   { "bar_id", "before", "after", "drift", "moment" (its id or ""), "moment_change", "party" (points), "funds", "organizations" [ids] }
static func settle_week(gs: Node) -> Array[Dictionary]:
	var reports: Array[Dictionary] = []
	for bar_id: String in gs.alignment_bars.keys():
		var bar := AlignmentBars.find(DataDB.bars, bar_id)
		if bar.is_empty():
			continue
		var report := {"bar_id": bar_id, "before": value_of(gs, bar_id)}
		report.merge(_pay(gs, bar))
		report["drift"] = move(gs, bar_id, AlignmentBars.drift(bar, gs.run_seed, _week(gs)), WHY_DRIFT)
		report.merge(_play_moment(gs, bar))
		report["after"] = value_of(gs, bar_id)
		reports.append(report)
	return reports


## What the bar pays each week it stands at `value` for this player: { "party", "funds", "organizations": { id: points } }.
static func weekly_pay(gs: Node, bar_id: String, value: int) -> Dictionary:
	var pay := {"party": 0, "funds": 0, "organizations": {}}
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
	return moved


## What winning `stage` would do to the bars now, for the side the player holds: {} when it moves none.
static func stage_effects(gs: Node, stage: Dictionary) -> Dictionary:
	return AlignmentBars.stage_effects(stage, RunStance.stance_lean(gs))


## What winning every room of `level` would do to the open bars for a player on `side`: { bar_id: points }.
static func level_effects(gs: Node, level: Dictionary, side: String) -> Dictionary:
	var sum := {}
	for stage: Dictionary in level.get("stages", []):
		var effects := AlignmentBars.stage_effects(stage, side)
		for bar_id: String in effects:
			if is_open(gs, bar_id):
				sum[bar_id] = int(sum.get(bar_id, 0)) + int(effects[bar_id])
	return sum


## A choice's Bar Effects cell (Event Choices, 2026-12-24) moves the open bars. Returns what really moved, as lines.
static func on_event_choice(gs: Node, choice: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	for entry: Dictionary in (choice["bar_effects"] if choice.get("bar_effects") is Array else []):
		var moved := move(gs, str(entry["target"]), int(entry["delta"]), WHY_EVENT, str(choice.get("event_id", "")))
		if moved != 0:
			lines.append(change_line(str(entry["target"]), moved))
	return lines


## "Peru–Yezo Alignment +2".
static func change_line(bar_id: String, points: int) -> String:
	return Text.say("venue.effect_standing", {"name": str(AlignmentBars.find(DataDB.bars, bar_id).get("name", bar_id)), "delta": "%+d" % points})


static func _pay(gs: Node, bar: Dictionary) -> Dictionary:
	var bar_id := str(bar["bar_id"])
	var pay := weekly_pay(gs, bar_id, value_of(gs, bar_id))
	RunMeta._under_cause(gs, Text.say("record.cause_bar", {"bar": str(bar.get("name", ""))}), func() -> void:
		RunMeta._apply_meta_reward(gs, "Party support", int(pay["party"]))
		RunMeta._apply_meta_reward(gs, "Funds", int(pay["funds"]))
		for id: String in pay["organizations"]:
			RunMeta._apply_booster_delta(gs, id, int(pay["organizations"][id])))
	return pay


static func _play_moment(gs: Node, bar: Dictionary) -> Dictionary:
	var bar_id := str(bar["bar_id"])
	var week := _week(gs)
	if not AlignmentBars.moment_due(week + 1 - int(gs.alignment_bars[bar_id]["opened"]), Levers.whole("bar_moment_every_weeks")):
		return {"moment": "", "moment_change": 0}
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
