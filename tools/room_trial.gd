extends "res://tools/playtest_optimal.gd"
## Compares ROOMS fairly (2026-12-23, for the Amendment Debate numbers): the same bot, but every room meets the same decks, the same
## opponents and the same dice. The older sweep carried standing, items and Political Capital from one fight into the next, so its rooms were
## never fighting under the same conditions and its results swung by twenty points. Here each fight starts a fresh run from its own seed.
##
##   ROOM_TRIAL_STAGE=ST668  ROOM_TRIAL_ROOMS="25/40/2;20/45/2;20/45/3"  ROOM_TRIAL_N=40  PLAYTEST_PROTAGONIST=PC01 \
##     .tools/godot --headless --path . tools/room_trial.tscn | grep ROOM
##
## A room is player start / opponent start / number of opponents, with an optional fourth number for the turn limit. Nothing is saved: the
## stage is changed in memory only. Kits: "opening" (the deck a run is dealt), "middle" (half the other cards also owned, best deck from
## them) and "strong" (every card owned, best deck on paper). Those last two pick a deck blind to the room and full of gaffes, so they play far
## WORSE than a person would: for what a grown collection can do, use "middle_fitted" and "fitted", the same cards with a deck chosen for
## the room; "plus8_fitted" is the opening cards and eight more. ROOM_TRIAL_KITS="opening;fitted" runs only the ones named. The bot is a plain player: read the gaps between rooms, not the win rate itself.

## AS WRITTEN: ROOM_TRIAL_STAGES="ST05;ST21;ST02" plays each room with its own numbers instead, and says why fights were lost: the gaffe
## meter filled, or time (or the room's own line) ran out. Leave ROOM_TRIAL_STAGE and ROOM_TRIAL_ROOMS out.
##
## ROOM_TRIAL_COMPOSURE=1 plays as someone who has taken the Speech Coach's composure lesson (Cool Off); blank has not.
##
## ROOM_TRIAL_TIER=2 plays every fight as in a Tier 2 level (the Opponents tab's bonuses and move rates); blank is Tier 0.

const KITS := ["opening", "middle", "strong"]


func _run() -> void:
	if not OS.get_environment("PLAYTEST_PROTAGONIST").is_empty():
		_protagonist = OS.get_environment("PLAYTEST_PROTAGONIST")
	var stage_id := OS.get_environment("ROOM_TRIAL_STAGE")
	var trials := maxi(int(OS.get_environment("ROOM_TRIAL_N")), 1)
	if not OS.get_environment("ROOM_TRIAL_STAGES").is_empty():
		for id: String in OS.get_environment("ROOM_TRIAL_STAGES").split(";", false):
			_play_as_written(id, trials)
		get_tree().quit(0)
		return
	var row: Dictionary = {}
	for stage: Dictionary in DataDB.stages:
		if str(stage.get("stage_id", "")) == stage_id:
			row = stage
	if row.is_empty():
		print("ROOM no such stage: ", stage_id)
		get_tree().quit(1)
		return
	var own_turns: Variant = row.get("turn_limit")
	for spec: String in OS.get_environment("ROOM_TRIAL_ROOMS").split(";", false):
		var part := spec.split("/")
		row["player_start"] = int(part[0])
		row["opp_start"] = int(part[1])
		row["opponent_count"] = {"min": int(part[2]), "max": int(part[2])}
		row["turn_limit"] = int(part[3]) if part.size() > 3 else own_turns
		var cells: Array[String] = []
		for kit: String in _kits():
			var won := 0
			var turns_before := _turns_ended
			for i in trials:
				if _fight(stage_id, kit, i):
					won += 1
			cells.append("%s=%d/%d turns=%.1f" % [kit, won, trials, float(_turns_ended - turns_before) / trials])
		print("ROOM %s %s %s" % [_protagonist, spec, " ".join(cells)])
	get_tree().quit(0)


## One line per kit for a room exactly as the workbook has it.
func _play_as_written(stage_id: String, trials: int) -> void:
	for kit: String in _kits():
		var won := 0
		var gaffes := 0
		var turns_before := _turns_ended
		for i in trials:
			_last_fight = ""
			if _fight(stage_id, kit, i):
				won += 1
			elif _filled_the_gaffe_meter():
				gaffes += 1
		print("ASWRITTEN %s %s won=%d gaffe_losses=%d other_losses=%d of=%d turns=%.1f" % [stage_id, kit, won, gaffes,
			trials - won - gaffes, trials, float(_turns_ended - turns_before) / trials])


## The kits asked for, all of them by default.
func _kits() -> Array:
	var asked := OS.get_environment("ROOM_TRIAL_KITS")
	return KITS if asked.is_empty() else Array(asked.split(";"))


## Reads "gaffe=5/5" from the bot's line about the fight just played.
func _filled_the_gaffe_meter() -> bool:
	var found := RegEx.create_from_string("gaffe=(\\d+)/(\\d+)").search(_last_fight)
	return found != null and int(found.get_string(1)) >= int(found.get_string(2))


## One fight from its own fresh run: trial `i` has the same deck, people and dice in every room.
func _fight(stage_id: String, kit: String, i: int) -> bool:
	seed(hash("room:%d" % i))
	GameState.start_new_run(_protagonist)
	_deal_seeded_opening(i)
	if not OS.get_environment("ROOM_TRIAL_COMPOSURE").is_empty():
		for activity: Dictionary in DataDB.venue_activities.filter(RunVenues.is_cool_off_lesson):
			GameState.venue_activity_totals[str(activity["activity_id"])] = 1
	GameState.inventory = {}   # no items: the bot drinks PC03's starting sake (gaffes doubled) every fight and talks itself out in two turns
	if kit != "opening":
		_give_cards(kit)
		_fitting = stage_id if kit.ends_with("fitted") else ""
		_rebuild_deck()
	seed(hash("room-fight:%d" % i))
	BattleSetup.seed_people_draws(1000 + i)
	var runner := LevelRunner.new(BattleSetup.expand_level({"level_id": "LVTRIAL", "stage_1": stage_id}))
	RunLevel.begin_level(GameState, runner)
	var before := _wins
	var stage := runner.current_stage()
	stage["moves_tier"] = int(OS.get_environment("ROOM_TRIAL_TIER"))   # blank is 0: the opponents' usual moves
	_play_battle_stage(stage)
	if RunLevel.is_in_level(GameState):
		RunLevel.end_level(GameState)
	return _wins > before


## The cards a kit adds to the opening ones: "plus8_fitted" is eight more at random, "middle" about half of the rest, any other kit all of them.
func _give_cards(kit: String) -> void:
	var missing: Array = DataDB.cards.map(func(card: Dictionary) -> String: return str(card.get("card_id", ""))).filter(
		func(id: String) -> bool: return not GameState.owned_cards.has(id))
	if kit.begins_with("plus"):
		missing.shuffle()
		missing = missing.slice(0, kit.trim_prefix("plus").to_int())
	elif kit.begins_with("middle"):
		missing = missing.filter(func(_id: String) -> bool: return randi() % 2 == 0)
	GameState.owned_cards.append_array(missing)


## The room the "fitted" kit is building for; "" for the kits that pick cards on paper strength alone, whatever the room.
var _fitting := ""

## What one point of gaffe costs a card when a fitted deck is picked: a deck of risky cards fills the meter and then has nothing safe to play.
const FITTED_GAFFE_PRICE := 2.0

## A fitted deck counts a card at what its suit is worth in THIS room, and counts gaffes and the cards it throws away as costs.
func _card_strength(card: Dictionary) -> float:
	var paper := super(card)
	if _fitting.is_empty():
		return paper
	var thrown := float(int(card.get("discard_to_play") if card.get("discard_to_play") != null else 0)
		+ int(card.get("discard_for_draw") if card.get("discard_for_draw") != null else 0))
	return paper * _suit_worth(str(card.get("suit", ""))) - _draw_value * thrown - FITTED_GAFFE_PRICE * float(card.get("gaffe", 0))


func _suit_worth(suit: String) -> float:
	for row: Dictionary in DataDB.affinity:
		if str(row.get("element", "")) == suit:
			var worth: Variant = (row["multipliers"] as Dictionary).get(_fitting)
			return 1.0 if worth == null else float(worth)
	return 1.0


## Quiet: a line per fight would bury the table. The last one is kept, for why it was lost.
var _last_fight := ""

func _log(message: String) -> void:
	_last_fight = message
