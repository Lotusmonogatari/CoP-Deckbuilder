class_name StageBrief
extends RefCounted
## How a room works, in plain sentences.
##
## Nine kinds of stage now differ in how they hand out energy, how many
## questions they ask, how hard a gaffe hits and what winning even means —
## and until a playtest caught it, the details panel explained only the two
## cases that were unusual and said nothing about the rest.
##
## THE POINT IS THAT IT STATES THE DEFAULT. A policy study refills energy at
## the end of the turn, like almost every stage, and asks two questions a
## turn rather than one. Neither was written down anywhere, so energy looked
## finite to the player: they spent it, saw it not come back, and had no way
## to learn that ending the turn is what refills it.
##
## Built from the stage the battle was set up with, so every number here is
## the number the battle is actually running on.
##
## Static and given everything it needs, so the details panel and the
## briefing screen can print the same sentences rather than drifting apart.


## The two lines that always show: the key numbers on one row, then what
## winning means in this room. Short by design (2026-10-21): rules every room
## shares (guard, the usual energy and hand) are in How to Play, and a number
## is printed only when this room differs from the standard one.
static func headline(stage: Dictionary, state: BattleState = null) -> Array[String]:
	var lines: Array[String] = [" · ".join(_stats(stage, state))]
	lines.append(_winning(stage))
	return lines


## The rest of the room's rules, shown behind the Room rules toggle: how many
## questions it asks and what skipping one costs, and any cooling of interest.
static func details(stage: Dictionary, state: BattleState = null) -> Array[String]:
	var lines: Array[String] = []
	var questions: Array = stage.get("questions", [])
	if not questions.is_empty():
		lines.append(_questions(stage, questions.size()))
	# Nothing on the bar carries over from one opponent to the next (Cameron, 2026-11-30): a tester read the reset after arguing an opponent down as
	# a backfire, so a room with more than one opponent says so.
	if has_several_opponents(stage, state):
		lines.append(Text.say("brief.opponents_reset"))
	var decay := int(stage.get("affinity_decay", 0))
	if decay > 0:
		lines.append(Text.say("brief.decay", {"count": decay}))
	# Anything unusual about how a loss is treated is said here, not left for
	# the player to find out: a few rooms (the press conference, the media
	# ambush) cost you but do not end the level.
	if str(stage.get("mode", "")) == "Combat" and not LevelRunner.loss_ends_level(stage):
		lines.append(Text.say("briefing.loss_continues"))
	return lines


## True for a room that sets more than one opponent against the player, in play (the opponents it dealt) or before it (the most its row allows).
static func has_several_opponents(stage: Dictionary, state: BattleState = null) -> bool:
	if state != null:
		return state.opponent_count > 1
	var count: Variant = stage.get("opponent_count", 1)
	if count is Dictionary:
		return int((count as Dictionary).get("max", 1)) > 1
	return int(count) > 1


## "Turns 7 · Gaffes 5 = loss", plus Energy and Hand only where this room
## differs from the standard (Balance: Brief: Standard Energy / Hand).
static func _stats(stage: Dictionary, state: BattleState) -> Array[String]:
	var stats: Array[String] = []
	var limit := int(stage.get("turn_limit", 0))
	stats.append(Text.say("brief.stat.turns", {"count": limit}) if limit > 0
		else Text.say("brief.stat.turns_none"))

	# In a stage the live numbers are used, so an item that raises the gaffe
	# limit or the energy shows here (Cameron's playtest, 2026-10-31).
	var gaffe_limit := state.gaffe_limit if state != null else int(stage.get("gaffe_limit", 5))
	var multiplier := maxi(int(stage.get("gaffe_multiplier", 1)), 1)
	stats.append(Text.say("brief.stat.gaffes_multiplied",
		{"count": gaffe_limit, "multiplier": multiplier}) if multiplier > 1
		else Text.say("brief.stat.gaffes", {"count": gaffe_limit}))

	if str(stage.get("energy_mode", "per_turn")) == "pool":
		var left := ("" if state == null
			else Text.say("brief.energy.left", {"count": state.energy}))
		stats.append(Text.say("brief.stat.energy_pool",
			{"count": int(stage.get("energy_pool", 0)), "left": left}))
	else:
		var energy := state.energy_per_turn if state != null else int(stage.get("energy_per_turn", 3))
		if state != null or energy != Levers.whole("brief_standard_energy"):
			stats.append(Text.say("brief.stat.energy", {"count": energy}))

	if str(stage.get("draw_mode", "refill")) == "none":
		stats.append(Text.say("brief.stat.hand_none", {"count": int(stage.get("opening_hand", 8))}))
	else:
		var hand := int(stage.get("hand_size", 5))
		if hand != Levers.whole("brief_standard_hand"):
			stats.append(Text.say("brief.stat.hand", {"count": hand}))
	return stats


static func _questions(stage: Dictionary, total: int) -> String:
	var per_turn := maxi(int(stage.get("questions_per_turn", 1)), 1)
	var sentence := (Text.say("brief.q.one_a_turn", {"total": total}) if per_turn == 1
		else Text.say("brief.q.several", {"per_turn": per_turn, "total": total}))
	if bool(stage.get("decline_ends_stage", false)):
		return sentence + " " + Text.say("brief.q.skip_ends")
	var cost := int(stage.get("decline_tone_cost", 3))
	if cost > 0:
		return sentence + " " + Text.say("brief.q.skip_costs", {"count": cost})
	return sentence + " " + Text.say("brief.q.skip_free")


static func _winning(stage: Dictionary) -> String:
	if str(stage.get("win_mode", "threshold")) == "score":
		return Text.say("brief.winning.score")

	var threshold := int(stage.get("win_threshold", 0))
	var unit := str(stage.get("bar_unit", "support")).to_lower()
	if threshold <= 0:
		return Text.say("brief.winning.hold")
	# A room read as a share names the line as a share ("reach 70% consensus"), whatever its size in points.
	var line: Variant = threshold
	if BarModel.stage_is_percent(stage):
		line = "%d%%" % BarModel.stage_share(stage, threshold)

	# A TV debate whose line rises each turn says by how much.
	if (str(stage.get("bar_model", "")) == "Survival"
			and stage.get("threshold_rise_min") != null
			and stage.get("threshold_rise_max") != null
			and int(stage.get("threshold_rise_max")) > 0):
		return Text.say("brief.winning.survival_rising", {"count": line, "unit": unit,
			"min": int(stage.get("threshold_rise_min")), "max": int(stage.get("threshold_rise_max"))})

	match str(stage.get("sequence_mode", "single")):
		"reset":
			return Text.say("brief.winning.reset", {"count": line, "unit": unit})
		"continuous":
			return Text.say("brief.winning.continuous",
				{"count": line, "unit": unit})
		"stream":
			return Text.say("brief.winning.stream", {"count": line, "unit": unit})
		_:
			return Text.say("brief.winning.single",
				{"count": line, "unit": unit})
