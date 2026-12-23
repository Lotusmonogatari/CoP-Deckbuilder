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
## them) and "strong" (every card owned, best deck on paper, which is often NOT better in a given room); ROOM_TRIAL_KITS="opening" runs
## only some of them. The bot is a plain player: read the gaps between rooms, not the win rate itself.

const KITS := ["opening", "middle", "strong"]


func _run() -> void:
	if not OS.get_environment("PLAYTEST_PROTAGONIST").is_empty():
		_protagonist = OS.get_environment("PLAYTEST_PROTAGONIST")
	var stage_id := OS.get_environment("ROOM_TRIAL_STAGE")
	var trials := maxi(int(OS.get_environment("ROOM_TRIAL_N")), 1)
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
		for kit: String in (KITS if OS.get_environment("ROOM_TRIAL_KITS").is_empty() else Array(OS.get_environment("ROOM_TRIAL_KITS").split(";"))):
			var won := 0
			var turns_before := _turns_ended
			for i in trials:
				if _fight(stage_id, kit, i):
					won += 1
			cells.append("%s=%d/%d turns=%.1f" % [kit, won, trials, float(_turns_ended - turns_before) / trials])
		print("ROOM %s %s %s" % [_protagonist, spec, " ".join(cells)])
	get_tree().quit(0)


## One fight from its own fresh run: trial `i` has the same deck, people and dice in every room.
func _fight(stage_id: String, kit: String, i: int) -> bool:
	seed(hash("room:%d" % i))
	GameState.start_new_run(_protagonist)
	_deal_seeded_opening(i)
	GameState.inventory = {}   # no items: the bot drinks PC03's starting sake (gaffes doubled) every fight and talks itself out in two turns
	if kit != "opening":
		for card: Dictionary in DataDB.cards:
			var id := str(card.get("card_id", ""))
			if not GameState.owned_cards.has(id) and (kit == "strong" or randi() % 2 == 0):
				GameState.owned_cards.append(id)
		_rebuild_deck()
	seed(hash("room-fight:%d" % i))
	BattleSetup.seed_people_draws(1000 + i)
	var runner := LevelRunner.new(BattleSetup.expand_level({"level_id": "LVTRIAL", "stage_1": stage_id}))
	RunLevel.begin_level(GameState, runner)
	var before := _wins
	_play_battle_stage(runner.current_stage())
	if RunLevel.is_in_level(GameState):
		RunLevel.end_level(GameState)
	return _wins > before


## Quiet: a line per fight would bury the table.
func _log(_message: String) -> void:
	pass
