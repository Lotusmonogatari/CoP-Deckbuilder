extends "res://tools/room_trial.gd"
# scratch: one card at a time, three copies in the same opening decks, same rooms and dice
var _x := ""
var _cool := false
func _run() -> void:
	_protagonist = "PC01"
	if OS.get_environment("CT_OLD") != "": _old(OS.get_environment("CT_OLD"))
	_draft(OS.get_environment("CT_DRAFT"))
	_moves(int(OS.get_environment("CT_MOVE_MIN")), int(OS.get_environment("CT_MOVE_MAX")))
	var stages := OS.get_environment("DT_STAGES").split(";", false)
	var n := int(OS.get_environment("CT_N"))
	for job: String in OS.get_environment("CT_JOBS").split(" ", false):
		var p := job.split("/")
		_x = p[0]
		_cool = p[2] == "1"
		var card := {}
		var was := {}
		if _x != "none" and not _x.begins_with("deck") and not _x.begins_with("lean"):
			card = DataDB.get_card(_x)
			was = card.duplicate(true)
			if p[1] != "-":
				for kv: String in p[1].split(","):
					var k := kv.split(":")
					card[k[0]] = (k[1] if k[0] == "special" else int(k[1]))
		var won := 0
		var bits := ""
		var left := 0
		for i in range(int(OS.get_environment("CT_FROM")), int(OS.get_environment("CT_FROM")) + n):
			_last_fight = ""
			var w := _fight(stages[i % stages.size()], "opening", i)
			won += int(w)
			left += _left_gaffe
			bits += "1" if w else "0"
		for k: String in was: card[k] = was[k]
		print("CT ", job, " ", won, " ", bits, " ", left)
	get_tree().quit(0)
func _deal_seeded_opening(deck_seed: int) -> void:
	super(deck_seed)
	if _x == "none": return
	if _x.begins_with("lean"):
		var r := RandomNumberGenerator.new()
		r.seed = 99 + deck_seed
		var suit := _x.trim_prefix("lean").replace("_", " ")
		var own: Array = []
		var rest: Array = []
		for c: Dictionary in DataDB.cards:
			if c.get("tier") != null and str(c["tier"]) != "3": (own if str(c["suit"]) == suit else rest).append(str(c["card_id"]))
		var built: Array[String] = []
		while built.size() < 7: built.append(own.pop_at(r.randi_range(0, own.size() - 1)))
		while built.size() < 15: built.append(rest.pop_at(r.randi_range(0, rest.size() - 1)))
		GameState.deck = built
		return
	if _x.begins_with("deck"):
		var want := {"deckDD": ["Divisive", "Duplicitous"], "deckEA": ["Earnest", "Appeal"], "deckDat": ["Data Driven", "Divisive"], "deckEm": ["Emotional", "Duplicitous"], "deckT1": ["1"], "deckT2": ["2"]}[_x] as Array
		var rng := RandomNumberGenerator.new()
		rng.seed = 77 + deck_seed
		var pool: Array = []
		for c: Dictionary in DataDB.cards:
			if c.get("tier") != null and str(c["tier"]) != "3" and (want.has(str(c["suit"])) or want.has(str(c["tier"]))): pool.append(str(c["card_id"]))
		var deck: Array[String] = []
		while deck.size() < 15 and not pool.is_empty(): deck.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
		GameState.deck = deck
		return
	for slot in [2, 7, 12]:
		if slot < GameState.deck.size(): GameState.deck[slot] = _x
func _play_best_cards(engine: BattleEngine, repro: String) -> void:
	var before := engine.state.gaffe
	var cards := _cards_played
	super(engine, repro)
	if _cool and _cards_played > cards and engine.state.gaffe <= before and not engine.state.is_over() and engine.state.gaffe > 0:
		engine.state.gaffe -= 1
var _left_gaffe := 0
func _fight(stage_id: String, kit: String, i: int) -> bool:
	_left_gaffe = 0
	var w := super(stage_id, kit, i)
	_left_gaffe = GameState.gaffe_total
	return w
func _score_card(engine: BattleEngine, card: Dictionary) -> Dictionary:
	var out := super(engine, card)
	if OS.get_environment("CT_HALF") == "1":
		var fx := engine.preview(card)
		if fx.get("opp_minus_counts", true) and engine.state.bar != null and engine.state.bar.opponent > OPPONENT_SMALL:
			out["value"] = float(out["value"]) - 0.5 * float(fx.get("opp_minus", 0))
	return out

func _pack(which: String) -> void:
	if which.is_empty(): return
	var panel := {"C01": {"self_plus": 5}, "C03": {"cost": 2}, "C11": {"cost": 0}, "C12": {"self_plus": 1}, "C18": {"opp_minus": 4}, "C20": {"gaffe": 1},
		"C31": {"gaffe": 1}, "C47": {"gaffe": 2}, "C49": {"gaffe": 2}, "C51": {"opp_minus": 5}, "C52": {"gaffe": 0}, "C54": {"gaffe": 0}, "C29": {"opp_minus": 1},
		"C37": {"opp_minus": 1}, "C39": {"self_plus": 8}, "C63": {"opp_minus": 5}, "C64": {"opp_minus": 8}, "C67": {"self_plus": 7}, "C68": {"self_plus": 10}}
	var mine := {"C01": {"self_plus": 5}, "C03": {"cost": 2}, "C11": {"cost": 0}, "C12": {"self_plus": 1}, "C20": {"gaffe": 1}, "C31": {"gaffe": 1}, "C47": {"gaffe": 2},
		"C49": {"gaffe": 2}, "C52": {"gaffe": 0}, "C54": {"gaffe": 0, "self_plus": 4}}
	var set_to: Dictionary = panel if which == "panel" else mine
	for id: String in set_to:
		for key: String in set_to[id]: DataDB.get_card(id)[key] = set_to[id][key]
	for id: String in ["C09", "C18", "C30", "C38", "C47", "C48", "C51"]: DataDB.get_card(id)["special"] = "bonus_if_target_segment_ge_30"
	if which == "mine":
		for c: Dictionary in DataDB.cards:
			if c.get("tier") != null and c.get("opp_minus") != null and int(c["opp_minus"]) >= 3:
				var up := int(int(c["opp_minus"]) / 3)
				c["self_plus"] = (0 if c.get("self_plus") == null else int(c["self_plus"])) + up
				DataDB.get_card(str(c["card_id"]))["self_plus"] = c["self_plus"]

func _moves(lo: int, hi: int) -> void:
	for row: Dictionary in DataDB.opponents:
		for key: String in ["intent_attack_range", "intent_gain_range"]:
			if row.get(key) is Dictionary:
				row[key] = {"min": int(row[key]["min"]) + lo, "max": int(row[key]["max"]) + hi}
func _play_battle_stage(stage: Dictionary) -> void:
	if str(stage.get("bar_model", "")) == "Shared_pool" and stage.get("opp_start") != null:
		stage["opp_start"] = int(stage["opp_start"]) + int(OS.get_environment("CT_START"))
	if str(stage.get("bar_model", "")) == "Shared_pool" and stage.get("player_start") != null:
		stage["player_start"] = maxi(int(stage["player_start"]) - int(OS.get_environment("CT_BACK")), 1)
	if stage.get("turn_limit") != null:
		stage["turn_limit"] = int(stage["turn_limit"]) - int(OS.get_environment("CT_TURNS"))
	super(stage)

func _old(path: String) -> void:
	Levers.balance["cool_off_per_clean_turn"] = 0
	Levers.balance["opponent_move_bonus"] = 0
	for row: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(path)):
		var card := DataDB.get_card(str(row["card_id"]))
		for k: String in row: card[k] = row[k]

func _n(c: Dictionary, k: String) -> int: return 0 if c.get(k) == null else int(c[k])
func _map(which: String) -> void:
	if which.is_empty(): return
	var up := 1.5 if which == "big" else 1.0
	for row: Dictionary in DataDB.cards:
		if row.get("tier") == null: continue
		var c := DataDB.get_card(str(row["card_id"]))
		var g := _n(c, "self_plus")
		var a := _n(c, "opp_minus")
		match str(c["suit"]):
			"Earnest", "Duplicitous":
				c["self_plus"] = a
				c["opp_minus"] = roundi(g * up)
			"Divisive":
				c["self_plus"] = a
				c["opp_minus"] = g
				if ["C57", "C58"].has(str(c["card_id"])): c["gaffe"] = -1
			"Data Driven":
				c["self_plus"] = roundi((g + a) * 0.35)
				c["opp_minus"] = roundi((g + a) * 0.35)
				c["draw"] = _n(c, "draw") + 1
				if _n(c, "cost") >= 2 and _n(c, "gaffe") == 0: c["gaffe"] = -1

func _draft(path: String) -> void:
	if path.is_empty(): return
	for row: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(path)):
		var card := DataDB.get_card(str(row["card_id"]))
		for k: String in row: card[k] = int(row[k]) if row[k] is float else row[k]
