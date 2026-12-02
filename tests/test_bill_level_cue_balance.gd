extends GutTest
## Cameron's content-balance review (2026-12-02): in a bill level the shared lines used to crowd out the bill's own.
##   A. the bill's and the room's own player lines are tried before the shared reply template, at Balance
##      "Player Cues: Bill Before Reply Chance";
##   B. the shared demanding-ally opponent lines join an allied opponent's lines only at "Opponent Cues: Ally Line Chance"
##      (all there is when the bill has none of its own for the move);
##   and the player now has the opponents' no-repeat memory (GameState.player_lines_said).
## Fake rows, like test_player_cues.gd and test_opponent_cues.gd.

var _player_before: Array = []
var _opponent_before: Array = []
var _balance_before: Dictionary = {}
var _stance_before: Dictionary = {}

const CARD := "C01"
const BILL := "BI01"


func before_each() -> void:
	_player_before = DataDB.player_cues.duplicate(true)
	_opponent_before = DataDB.opponent_cues.duplicate(true)
	_balance_before = Levers.balance.duplicate(true)
	_stance_before = GameState.bill_stance.duplicate(true)


func after_each() -> void:
	DataDB.player_cues = _player_before.duplicate(true)
	DataDB.opponent_cues = _opponent_before.duplicate(true)
	GameState.bill_stance = _stance_before.duplicate(true)
	GameState.opponent_lines_said = {}
	# Restored in place: Levers.balance and DataDB.balance are the same dictionary, and other tests rely on that.
	Levers.balance.clear()
	Levers.balance.merge(_balance_before)
	DataDB._build_lookups()


func _suit() -> String:
	return str(DataDB.get_card(CARD).get("suit", ""))


func _reply(cue_id: String, kind: String, line: String) -> Dictionary:
	return {"cue_id": cue_id, "suit": _suit(), "verb": null, "stage_ids": null,
		"stance": null, "reply_kinds": [kind], "cue_1": line}


func _bill_row(cue_id: String, lines: Array) -> Dictionary:
	var row := {"cue_id": cue_id, "suit": _suit(), "verb": null, "stage_ids": null,
		"bill_ids": [BILL], "stance": null}
	for i in lines.size():
		row["cue_%d" % (i + 1)] = lines[i]
	return row


func _said_texts(chance: int, turns: int) -> Dictionary:
	Levers.balance["player_cues_bill_before_reply_chance"] = chance
	var heard := {}
	for turn in range(1, turns + 1):
		var cue := CardCues.for_card(CARD, "ST02", turn, {"gained": 2}, BILL, "", "Cost")
		heard[str(cue["text"])] = int(heard.get(str(cue["text"]), 0)) + 1
	return heard


# --- A: the bill's own lines before the shared reply ------------------------------------

func test_at_zero_the_reply_always_comes_first_as_before() -> void:
	DataDB.player_cues = [_reply("PL01", "Cost", "Shared reply."), _bill_row("PL02", ["Bill line."])]
	DataDB._build_lookups()
	var heard := _said_texts(0, 40)
	assert_eq(heard.keys(), ["Shared reply."])


func test_at_one_hundred_the_bills_own_line_always_comes_first() -> void:
	DataDB.player_cues = [_reply("PL01", "Cost", "Shared reply."), _bill_row("PL02", ["Bill line."])]
	DataDB._build_lookups()
	var heard := _said_texts(100, 40)
	assert_eq(heard.keys(), ["Bill line."])


func test_at_seventy_most_lines_are_the_bills_and_some_are_the_reply() -> void:
	DataDB.player_cues = [_reply("PL01", "Cost", "Shared reply."), _bill_row("PL02", ["Bill line."])]
	DataDB._build_lookups()
	var heard := _said_texts(70, 400)
	var bill_share := float(int(heard.get("Bill line.", 0))) / 400.0 * 100.0
	assert_almost_eq(bill_share, 70.0, 9.0, "about seventy percent are the bill's own")
	assert_gt(int(heard.get("Shared reply.", 0)), 0, "the reply still speaks")


func test_with_no_bill_line_the_reply_speaks_whatever_the_chance() -> void:
	DataDB.player_cues = [_reply("PL01", "Cost", "Shared reply.")]
	DataDB._build_lookups()
	assert_eq(_said_texts(100, 40).keys(), ["Shared reply."])


func test_a_moment_always_reads_the_same_with_no_memory() -> void:
	DataDB.player_cues = [_reply("PL01", "Cost", "Shared reply."), _bill_row("PL02", ["Bill line."])]
	DataDB._build_lookups()
	Levers.balance["player_cues_bill_before_reply_chance"] = 70
	for turn in range(1, 20):
		var first := CardCues.for_card(CARD, "ST02", turn, {"gained": 2}, BILL, "", "Cost")
		var second := CardCues.for_card(CARD, "ST02", turn, {"gained": 2}, BILL, "", "Cost")
		assert_eq(first["text"], second["text"], "turn %d" % turn)


# --- The player's no-repeat memory ------------------------------------------------------

func test_with_a_memory_five_lines_say_five_different_lines() -> void:
	DataDB.player_cues = [_bill_row("PL02", ["One.", "Two.", "Three.", "Four.", "Five."])]
	DataDB._build_lookups()
	var said := {}
	var heard := {}
	for turn in range(1, 6):
		heard[CardCues.for_card(CARD, "ST02", turn, {"gained": 2}, BILL, "", "", "", said)["text"]] = true
	assert_eq(heard.size(), 5, "no line twice while some are unsaid")


func test_once_all_are_said_the_one_said_longest_ago_returns() -> void:
	DataDB.player_cues = [_bill_row("PL02", ["One.", "Two.", "Three."])]
	DataDB._build_lookups()
	var said := {}
	var order: Array = []
	for turn in range(1, 4):
		order.append(CardCues.for_card(CARD, "ST02", turn, {"gained": 2}, BILL, "", "", "", said)["text"])
	assert_eq(CardCues.for_card(CARD, "ST02", 4, {"gained": 2}, BILL, "", "", "", said)["text"], order[0])
	assert_eq(CardCues.for_card(CARD, "ST02", 5, {"gained": 2}, BILL, "", "", "", said)["text"], order[1])


func test_a_new_level_forgets_what_the_player_said() -> void:
	GameState.player_lines_said = {"Old line.": 0}
	GameState.begin_level(LevelRunner.new({}))
	assert_true(GameState.player_lines_said.is_empty())
	GameState.end_level()


# --- B: the shared ally lines are a share of an ally's lines ----------------------------

func test_the_ally_lines_are_a_separate_lookup() -> void:
	DataDB.opponent_cues = [
		{"cue_id": "OC01", "suit": "Earnest", "verb": "attack", "opponent_ids": null,
			"cue_1": "General line.", "cue_2": "Ally line.", "cue_2_side": "Ally"},
		{"cue_id": "OC02", "suit": "Earnest", "verb": "attack", "opponent_ids": null,
			"bill_ids": ["BI99"], "cue_1": "Bill neutral line."},
	]
	DataDB._build_lookups()
	assert_eq(DataDB.get_ally_opponent_cue_lines("Earnest", "attack"), ["Ally line."] as Array[String])
	assert_true(DataDB.get_ally_opponent_cue_lines("Earnest", "gain").is_empty())
	assert_eq(DataDB.get_bill_opponent_cue_lines("BI99", "OP1", "Earnest", "attack", ["Neutral", "Ally"], false),
		["Bill neutral line."] as Array[String], "left out on request")
	assert_eq(DataDB.get_bill_opponent_cue_lines("BI99", "OP1", "Earnest", "attack", ["Neutral", "Ally"]),
		["Bill neutral line.", "Ally line."] as Array[String], "still there by default")


## An opponent and bill where the opponent argues the player's own side (so Ally lines are allowed), found in the real data.
func _allied_pair() -> Dictionary:
	for bill_id: String in DataDB.floor_votes.keys():
		if not bill_id.begins_with("BI"):
			continue
		var bill: Dictionary = DataDB.floor_votes[bill_id]
		for opp: Variant in DataDB.opponents:
			var opponent: Dictionary = opp
			var allowed := MemberStance.sides(opponent, bill, DataDB.parties,
				BillStance.sides(bill, DataDB.law_effects, GameState._party_tier_booster_ids()),
				Levers.whole("member_stance_split_party_abstain_percent"), "For")
			if allowed.has(MemberStance.ALLY):
				return {"bill_id": bill_id, "opponent": opponent}
	return {}


func _ally_share(pair: Dictionary, chance: int, bill_has_own_lines: bool) -> float:
	var opponent: Dictionary = pair["opponent"]
	var suit := str(opponent.get("suit_1", ""))
	var rows: Array = [{"cue_id": "OC01", "suit": suit, "verb": "attack", "opponent_ids": null,
		"cue_1": "General.", "cue_2": "Ally line.", "cue_2_side": "Ally"}]
	if bill_has_own_lines:
		rows.append({"cue_id": "OC02", "suit": suit, "verb": "attack", "opponent_ids": null,
			"bill_ids": [pair["bill_id"]], "cue_1": "Bill line."})
	DataDB.opponent_cues = rows
	DataDB._build_lookups()
	Levers.balance["opponent_cues_ally_line_chance"] = chance
	GameState.bill_stance = {"bill_id": pair["bill_id"], "lean": "Support", "cost": {}, "voted": false}
	var ally := 0
	var turns := 300
	for turn in range(1, turns + 1):
		GameState.opponent_lines_said = {}
		# suit_roll 0.0 pins the opponent's first suit; general_roll 1.0 keeps the shared style pool out.
		var cue := OpponentCues.for_move(opponent, "attack", "ST02", turn, 0.0, 0.0, str(pair["bill_id"]), 1.0)
		if str(cue["text"]) == "Ally line.":
			ally += 1
	return float(ally) / float(turns) * 100.0


func test_an_allys_shared_lines_are_only_their_chance_when_the_bill_has_its_own() -> void:
	var pair := _allied_pair()
	if pair.is_empty():
		pending("no allied opponent in the data")
		return
	assert_eq(_ally_share(pair, 0, true), 0.0, "chance 0: never")
	# Each turn forgets what was said, so the pick is the whole pool: a one-in-two choice between the bill line and the ally line
	# whenever the ally lines are in, never when they are out.
	var at_hundred := _ally_share(pair, 100, true)
	assert_gt(at_hundred, 25.0, "chance 100: the ally lines are always in the pool")
	var at_twenty_five := _ally_share(pair, 25, true)
	assert_lt(at_twenty_five, at_hundred, "a lower chance means fewer ally lines")


func test_with_no_bill_line_of_their_own_the_ally_lines_are_all_there_is() -> void:
	var pair := _allied_pair()
	if pair.is_empty():
		pending("no allied opponent in the data")
		return
	assert_eq(_ally_share(pair, 0, false), 100.0, "the old behavior when the bill wrote nothing for the move")
