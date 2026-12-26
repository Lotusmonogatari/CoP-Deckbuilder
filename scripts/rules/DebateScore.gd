class_name DebateScore
extends RefCounted
## The campaign's TV debate against the strongest rival (2026-12-26, Cameron): the suits its moderator names, how hard the rival argues, and what the
## result is worth in Momentum. The naming itself happens in BattleEngine. Pure: no UI, no files.


## A suit for each turn, from the suits in the player's deck, never the same twice running (unless the deck has only one).
static func suits(deck_suits: Array, turns: int, dice_seed: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = dice_seed
	var out: Array = []
	for turn in turns:
		var choices := deck_suits.filter(func(s: String) -> bool: return out.is_empty() or s != out[-1])
		if choices.is_empty():
			choices = deck_suits
		if choices.is_empty():
			break
		out.append(choices[rng.randi_range(0, choices.size() - 1)])
	return out


## The rival's moves: the stronger they stand, the harder they press.
static func moves(strength: float) -> Array:
	var step := maxi(0, floori((strength - Levers.num("debate_rival_weakest")) / maxf(1.0, Levers.num("debate_rival_strength_step"))))
	return [["attack", Levers.whole("debate_rival_attack_low") + step, Levers.whole("debate_rival_attack_high") + step],
		["gain", Levers.whole("debate_rival_gain_low") + step, Levers.whole("debate_rival_gain_high") + step],
		["block", Levers.whole("debate_rival_guard_low"), Levers.whole("debate_rival_guard_high")]]


## The Momentum a debate gives, from -3 to +3: a win counts by how far above the line it ended, a loss by how early it came (`turns_left` when it did).
static func momentum(won: bool, margin: int, turns_left: int) -> int:
	if won:
		return 3 if margin >= Levers.whole("debate_big_margin") else (2 if margin >= Levers.whole("debate_clear_margin") else 1)
	return -3 if turns_left >= 3 else (-2 if turns_left == 2 else -1)
