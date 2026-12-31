extends "res://tools/room_trial.gd"
# scratch: the same fights played by different kinds of player
var who := "careful"
var deck_kind := "opening"
var tex := {"turns":0,"one_way":0,"close":0,"plan":0,"gaffe":0,"unspent":0,"all":0,"hand":0,"afford":0,"ways":0}
var _probe := ""
func _run() -> void:
	_protagonist = "PC01"
	Levers.balance["cool_off_per_clean_turn"] = 0
	if OS.get_environment("LAB_RULES") == "draft":
		Levers.balance["cool_off_per_clean_turn"] = 1
		for row: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://design/proposals/card_revision_2026-12-27/test_kit/draft_cards.json")):
			var card := DataDB.get_card(str(row["card_id"]))
			for k: String in row: card[k] = int(row[k]) if row[k] is float else row[k]
		DataDB.get_card("C03")["cost"] = 2
		DataDB.get_card("C11")["cost"] = 0
		if OS.get_environment("LAB_ANSFILE") != "":
			for row: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("LAB_ANSFILE"))):
				var card := DataDB.get_card(str(row["card_id"]))
				for k: String in row: card[k] = int(row[k]) if row[k] is float else row[k]
		for row: Dictionary in DataDB.opponents:
			if OS.get_environment("LAB_FLAT") == "0": break
			for key: String in ["intent_attack_range", "intent_gain_range"]:
				if row.get(key) is Dictionary and int(row[key].get("max", 0)) > 0:
					row[key] = {"min": int(row[key]["min"]) + 2, "max": int(row[key]["max"]) + 2}
	var hard := float(OS.get_environment("LAB_ATK")) if not OS.get_environment("LAB_ATK").is_empty() else 1.0
	for row: Dictionary in DataDB.opponents:
		if row.get("intent_attack_range") is Dictionary:
			var r: Dictionary = row["intent_attack_range"]
			row["intent_attack_range"] = {"min": roundi(int(r["min"]) * hard), "max": roundi(int(r["max"]) * hard)}
	var up := int(OS.get_environment("LAB_UP"))
	for c: Dictionary in DataDB.cards:
		if _i(c, "opp_minus") > 0: c["opp_minus"] = _i(c, "opp_minus") + up
	var mv := int(OS.get_environment("LAB_MV"))
	for row: Dictionary in DataDB.opponents:
		for key: String in ["intent_attack_range", "intent_gain_range"]:
			if row.get(key) is Dictionary and int(row[key].get("max", 0)) > 0:
				row[key] = {"min": int(row[key]["min"]) + mv, "max": int(row[key]["max"]) + mv + int(OS.get_environment("LAB_SW"))}
		var gd := int(OS.get_environment("LAB_GD"))
		if row.get("intent_block_range") is Dictionary and int(row["intent_block_range"].get("max", 0)) > 0:
			row["intent_block_range"] = {"min": int(row["intent_block_range"]["min"]) + gd, "max": int(row["intent_block_range"]["max"]) + gd}
	var tn := float(OS.get_environment("LAB_TN")) if not OS.get_environment("LAB_TN").is_empty() else 1.0
	for row: Dictionary in DataDB.stages:
		if row.get("opp_start") != null and int(row["opp_start"]) > 0 and (OS.get_environment("LAB_EASY").is_empty() or str(row.get("stage_type")) in ["Committee", "Lobbyist Meeting", "Policy Study"]): row["opp_start"] = int(row["opp_start"]) + int(OS.get_environment("LAB_ST"))
		if str(row.get("bar_model")) == "Shared_pool" and row.get("turn_limit") != null: row["turn_limit"] = roundi(int(row["turn_limit"]) * tn)
	var tier_top := int(OS.get_environment("LAB_TB"))
	for row: Dictionary in DataDB.opponents:
		for key: String in ["tier_1_attack_bonus", "tier_1_gain_bonus", "tier_2_attack_bonus", "tier_2_gain_bonus"]:
			if row.get(key) is Dictionary: row[key] = {"min": int(row[key]["min"]), "max": int(row[key]["max"]) + tier_top}
	var ans := OS.get_environment("LAB_ANS")
	if not ans.is_empty():
		for id: String in ["C27", "C05", "C35", "C13", "C17", "C21"]: _answer(id, "answer_attack", ans)
		for id: String in ["C01", "C32", "C37", "C15", "C45", "C54"]: _answer(id, "answer_gain", ans)
	var stages := OS.get_environment("DT_STAGES").split(";", false)
	var from := int(OS.get_environment("LAB_FROM"))
	var n := int(OS.get_environment("LAB_N"))
	for w: String in OS.get_environment("LAB_WHO").split(" ", false):
		var p := w.split("/")
		who = p[0]
		deck_kind = p[1] if p.size() > 1 else "opening"
		for k: String in tex: tex[k] = 0
		var won := 0
		var rec: Array = []
		var bits := ""
		var t0 := _turns_ended
		var c0 := _cards_played
		var ms := Time.get_ticks_msec()
		for i in range(from, from + n):
			var tb := _turns_ended
			_last_fight = ""
			var a := _fight(stages[i % stages.size()], deck_kind, i)
			rec.append([_turns_ended - tb, 0 if a else (2 if _filled_the_gaffe_meter() else 1)])
			won += int(a)
			bits += "1" if a else "0"
		print("LAB ", JSON.stringify({"who": w, "won": won, "n": n, "from": from, "turns": _turns_ended - t0, "cards": _cards_played - c0, "tex": tex, "rec": rec, "bits": bits, "ms": Time.get_ticks_msec() - ms}))
	get_tree().quit(0)

func _score_card(engine: BattleEngine, card: Dictionary) -> Dictionary:
	var mode := _probe if not _probe.is_empty() else who
	SpecialEffects.blind = mode == "noplan"
	var out := super(engine, card)
	var fx := engine.preview(card)
	SpecialEffects.blind = false
	var v := float(out["value"])
	var intent := engine.current_intent()
	var incoming := float(intent.get("value", 0)) if str(intent.get("verb", "")) == "attack" else 0.0
	var guard := float(fx.get("guard", 0)) if fx.get("guard_counts", true) else 0.0
	var useful := minf(guard, maxf(incoming - float(engine.state.block), 0.0))
	match mode:
		"noplan": v += 0.3 * guard - (useful + 0.3 * (guard - useful))
		"noguard": v -= useful + 0.3 * (guard - useful)
		"noattack":
			if fx.get("opp_minus_counts", true):
				v -= (OPPONENT_SMALL_WEIGHT if engine.state.bar != null and engine.state.bar.opponent <= OPPONENT_SMALL else 1.0) * float(fx.get("opp_minus", 0))
		"nogaffe":
			var room := maxi(engine.state.gaffe_limit - engine.state.gaffe, 1)
			var price := _gaffe_price * (1.0 + 3.0 / float(room))
			var g := int(fx.get("gaffe", 0))
			v += price * g if g > 0 else -price * float(mini(-g, engine.state.gaffe))
		"plainhalf", "half":
			if fx.get("opp_minus_counts", true) and engine.state.bar != null and engine.state.bar.opponent > OPPONENT_SMALL: v -= 0.5 * float(fx.get("opp_minus", 0))
	out["value"] = v
	return out

func _plain(engine: BattleEngine) -> Array:
	var a: Array = []
	for id: Variant in engine.state.hand.slice(0, 8):
		var c := DataDB.get_card(str(id))
		if not c.is_empty() and engine.discard_required(c) == 0: a.append(str(id))
	return a
func _scores(engine: BattleEngine, ids: Array) -> Dictionary:
	var d := {}
	for id: String in ids: d[id] = _score_card(engine, DataDB.get_card(id))
	return d
func _texture(engine: BattleEngine) -> void:
	var st := engine.state
	var ids := _plain(engine)
	var sc := _scores(engine, ids)
	tex["turns"] += 1
	tex["hand"] += st.hand.size()
	var values: Array = []
	for m in range(1, 1 << ids.size()):
		var cost := 0
		var v := 0.0
		for i in ids.size():
			if m & (1 << i):
				cost += int(sc[ids[i]]["cost"])
				v += float(sc[ids[i]]["value"])
		if cost > st.energy: continue
		var full := true
		for i in ids.size():
			if not (m & (1 << i)) and cost + int(sc[ids[i]]["cost"]) <= st.energy: full = false
		if full: values.append(v)
	for id: String in ids: tex["afford"] += int(int(sc[id]["cost"]) <= st.energy)
	tex["ways"] += values.size()
	values.sort()
	values.reverse()
	if values.size() <= 1: tex["one_way"] += 1
	elif values[0] > 0 and values[1] >= 0.85 * values[0]: tex["close"] += 1
	var best: Array = (_best_combo(ids, sc, st.energy, st.gaffe, st.gaffe_limit)["members"] as Array).duplicate()
	best.sort()
	for pr: Array in [["noplan", "plan"], ["nogaffe", "gaffe"]]:
		_probe = pr[0]
		var other: Array = (_best_combo(ids, _scores(engine, ids), st.energy, st.gaffe, st.gaffe_limit)["members"] as Array).duplicate()
		other.sort()
		if other != best: tex[pr[1]] += 1
	_probe = ""

func _answer(id: String, key: String, plus: String) -> void:
	var c := DataDB.get_card(id)
	c["special"] = key
	c["special_value"] = int(plus)
	c["self_plus"] = maxi(_i(c, "self_plus") - 1, 0)

func _play_best_cards(engine: BattleEngine, repro: String) -> void:
	if OS.get_environment("LAB_FADE") == "1": engine.state.block = 0
	if who == "random" or who == "bignum":
		for step in 20:
			if engine.state.is_over(): return
			var can: Array = []
			for id: String in engine.state.hand:
				var c := DataDB.get_card(id)
				if engine.discard_required(c) == 0 and engine.card_cost(c) <= engine.state.energy and engine.play_block(c).is_empty(): can.append(id)
			if can.is_empty(): return
			var pick: String = can[randi() % can.size()]
			if who == "bignum":
				var best := -1.0
				pick = ""
				for id: String in can:
					var c := DataDB.get_card(id)
					if engine.state.gaffe + _i(c, "gaffe") >= engine.state.gaffe_limit: continue
					var v := float(_i(c, "self_plus") + _i(c, "opp_minus")) + 0.01 * _i(c, "guard")
					if v > best:
						best = v
						pick = id
				if pick.is_empty(): return
			if not engine.play_card(pick, []).get("ok", false): return
			_cards_played += 1
		return
	if who == "careful": _texture(engine)
	super(engine, repro)
	tex["unspent"] += engine.state.energy
func _i(c: Dictionary, k: String) -> int: return 0 if c.get(k) == null else int(c[k])

var _avg := {}
func _suit_worth(suit: String) -> float:
	if not deck_kind.contains("avg"): return super(suit)
	if _avg.is_empty():
		var ids := OS.get_environment("DT_STAGES").split(";", false)
		for row: Dictionary in DataDB.affinity:
			var sum := 0.0
			for id: String in ids:
				var w: Variant = (row["multipliers"] as Dictionary).get(id)
				sum += 1.0 if w == null else float(w)
			_avg[str(row["element"])] = sum / ids.size()
	return float(_avg.get(suit, 1.0))
func _give_cards(kit: String) -> void:
	if kit == "guard3" or kit.begins_with("three"):
		return
	super(kit)
func _rebuild_deck() -> void:
	if deck_kind.begins_with("three"): return
	if deck_kind == "guard3":
		var add := ["C02", "C21", "C50"]
		for i in 3:
			if not GameState.deck.has(add[i]): GameState.deck[[2, 7, 12][i]] = add[i]
		return
	super()

func _deal_seeded_opening(deck_seed: int) -> void:
	super(deck_seed)
	if deck_kind.begins_with("three"):
		for slot in [2, 7, 12]:
			if slot < GameState.deck.size(): GameState.deck[slot] = deck_kind.trim_prefix("three")
func _card_strength(card: Dictionary) -> float:
	var out := super(card)
	if not deck_kind.contains("wise"): return out
	return out - 0.55 * float(_i(card, "opp_minus")) * _suit_worth(str(card.get("suit", "")))
