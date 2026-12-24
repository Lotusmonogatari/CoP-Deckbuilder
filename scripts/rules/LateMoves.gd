class_name LateMoves
## Stronger opponents in higher-tier levels (2026-12-24, Cameron). Pure: no UI, no files.
##
## The Opponents tab writes it for each person. Two sets of columns:
##
##   Tier 1 / Tier 2  Attack, Gain and Guard Bonus   a range ADDED to that person's own range for the move. Own Attack 1-3 with a
##                                                   Tier 2 Attack Bonus of 3-5 attacks for 4 to 8 in a Tier 2 level.
##   Attack, Gain and Guard Rate                     how often each move comes up, against the others. 3, 2 and 1.5 means six Attacks and
##                                                   four Gains to every three Guards, spread evenly through the cycle.
##
## A Tier 0 level uses neither. An opponent still makes one move a turn, and a move the person never makes (their own range is blank or 0)
## stays never. Some rooms take only a share of the bonus (Balance: Late Level Moves), because they are tight already; a share of 0 leaves the
## room exactly as it is in a Tier 0 level, rates included.

## The engine's word for each move, and the word its columns use.
const MOVES := [["attack", "attack"], ["gain", "gain"], ["block", "guard"]]


## `person`'s list of moves in a level of `tier`, from their usual `pattern` ([verb, low, high] each).
static func pattern(usual: Array, person: Dictionary, tier: int, share_percent: int) -> Array:
	if tier <= 0 or share_percent <= 0:
		return usual
	var moves: Array = []
	var rates: Array[float] = []
	for move: Array in usual:
		var bonus := bonus_of(person, tier, _column_word(str(move[0])), share_percent)
		moves.append([move[0], int(move[1]) + bonus.x, int(move[-1]) + bonus.y])
		rates.append(rate_of(person, _column_word(str(move[0]))))
	return _spread(moves, rates)


## The bonus range for one move as (low, high). A share rounds the low end down and the high end up, so its middle stays true.
static func bonus_of(person: Dictionary, tier: int, word: String, share_percent: int = 100) -> Vector2i:
	var raw: Variant = person.get("tier_%d_%s_bonus" % [tier, word])
	if not (raw is Dictionary):
		return Vector2i.ZERO
	var share := float(share_percent) / 100.0
	return Vector2i(floori(float(raw["min"]) * share), ceili(float(raw["max"]) * share))


## How often a move comes up against the others. A blank cell is 1.
static func rate_of(person: Dictionary, word: String) -> float:
	var raw: Variant = person.get("%s_rate" % word)
	return 1.0 if raw == null else maxf(float(raw), 0.0)


## What the level briefing says about `stages` (a level's rooms, their people seated): the most each move can gain in any of them, and
## whether these people attack more often than usual. {} when every opponent makes their usual moves.
static func brief(stages: Array, balance: Dictionary) -> Dictionary:
	var out := {"attack": 0, "gain": 0, "guard": 0, "attacks_more": false}
	for stage: Dictionary in stages:
		var tier := SafeNum.to_int(stage.get("moves_tier"), 0)
		var share := share_of(stage, balance)
		if tier <= 0 or share <= 0:
			continue
		for person: Dictionary in (stage.get("opponents", []) as Array):
			for word: String in ["attack", "gain", "guard"]:
				out[word] = maxi(int(out[word]), bonus_of(person, tier, word, share).y)
			if rate_of(person, "attack") > maxf(rate_of(person, "gain"), rate_of(person, "guard")):
				out["attacks_more"] = true
	return {} if out["attack"] + out["gain"] + out["guard"] == 0 and not out["attacks_more"] else out


## The share of the bonus a room takes, from its row and the Balance numbers.
static func share_of(stage: Dictionary, balance: Dictionary) -> int:
	if str(stage.get("bar_model", "")) == "Survival":
		return int(balance["late_level_moves_survival_room_percent"])
	if str(stage.get("bar_model", "")) == "Single":
		return int(balance["late_level_moves_press_room_percent"])
	if str(stage.get("stage_type", "")) == "Caucus":
		return int(balance["late_level_moves_caucus_percent"])
	return 100


static func _column_word(verb: String) -> String:
	for move: Array in MOVES:
		if move[0] == verb:
			return move[1]
	return verb


## One full cycle in which each move appears in proportion to its rate, spread out rather than bunched: each step every move earns its rate,
## and the one that has earned most is taken and pays the total back. A move with a rate of 0 is never made.
static func _spread(moves: Array, rates: Array[float]) -> Array:
	var whole: Array[int] = []
	var common := 0
	for rate: float in rates:
		whole.append(roundi(rate * 100.0))   # rates are written to two decimals at most
		common = _common_divisor(common, whole[-1])
	if common == 0:
		return moves
	var total := 0
	for i in whole.size():
		whole[i] = int(whole[i] / float(common))
		total += whole[i]
	var earned: Array[int] = []
	earned.resize(whole.size())
	earned.fill(0)
	var cycle: Array = []
	for step in total:
		var next := 0
		for i in whole.size():
			earned[i] += whole[i]
			if earned[i] > earned[next]:
				next = i
		earned[next] -= total
		cycle.append((moves[next] as Array).duplicate())
	return cycle


static func _common_divisor(a: int, b: int) -> int:
	while b != 0:
		var rest := a % b
		a = b
		b = rest
	return a
