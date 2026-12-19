class_name LobbyistFlip
extends RefCounted
## A lobbyist room that keeps playing after it is won (Cameron, 2026-12-19).
##
## A stage with a number in the Stages tab's "Flip Vote At (% of bar)" column is
## won the usual way, at its threshold, but the meeting carries on until the
## turns run out or the player chooses to finish it. If the bar then stands at
## or above that percentage of its MAXIMUM, one vote on the level's bill flips to
## the player's side (a won-over seat, the same kind a member visit gives).
## Running out of Gaffe room still loses the stage, threshold or not.
##
## Pure rules: no UI, no autoloads, no files.


## True for a stage that carries a Flip Vote At number.
static func is_flip_stage(stage: Dictionary) -> bool:
	return SafeNum.to_int(stage.get("flip_vote_pct"), 0) > 0


## Has the bar reached `percent` of its maximum? Whole-number arithmetic, so 75
## of 100 is exactly 75 and nothing is lost to rounding.
static func reached(bar_value: int, bar_maximum: int, percent: int) -> bool:
	if percent <= 0 or bar_maximum <= 0:
		return false
	return bar_value * 100 >= percent * bar_maximum


## The party that gives up the vote: the one with the most seats outside the
## player's pick (Yes when the lean is Support or nothing is chosen, No for
## Oppose). `positions` are a bill's party rows ({party_id, votes_yes, votes_no,
## votes_abstain}). "" when every party is already entirely on the player's side.
## A tie goes to the party listed first.
static func party_for_flip(positions: Array, pick: String = "Yes") -> String:
	var best := ""
	var most := 0
	for position: Variant in positions:
		if not (position is Dictionary):
			continue
		var seats := 0
		for bucket: String in FloorVoteEngine.BUCKETS:
			if bucket != pick:
				seats += SafeNum.to_int((position as Dictionary).get("votes_%s" % bucket.to_lower()), 0)
		if seats > most:
			most = seats
			best = str((position as Dictionary).get("party_id", ""))
	return best


## The vote bucket the player's lean points at: Oppose is No, anything else Yes.
static func pick_for_lean(lean: String) -> String:
	return "No" if lean == BillStance.OPPOSE else "Yes"
