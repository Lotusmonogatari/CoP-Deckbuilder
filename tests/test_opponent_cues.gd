extends GutTest
## OpponentCues.gd — the opponent's own twin of CardCues.gd, plus the
## suit-weighting it does before picking a line (CardCues never has to,
## since the player only ever has the one card in hand). Uses fake
## opponent_cues.json rows throughout, the same way test_visitor_selection.gd
## proves multi-ID sharing against fake visitor_questions.json rows rather
## than real data. The real workbook has 18 rows now (2026-09-26 pull), all
## in the general pool (a blank "Opponent ID" column) — see
## test_a_blank_opponent_ids_column_reads_as_the_general_pool_not_a_crash
## below for the one real bug that data actually found.
##
## Every for_move() call below passes suit_roll/other_suit_roll explicitly,
## so which suit gets drawn from is pinned rather than left to randf() — the
## same reason IntentRunner's own tests never let a real die decide.

var _chance_before: Variant = 0
var _cues_before: Array = []


func before_each() -> void:
	_cues_before = DataDB.opponent_cues.duplicate(true)
	_chance_before = DataDB.balance.get("opponent_cues_general_pool_chance", 0)
	DataDB.balance["opponent_cues_general_pool_chance"] = 0
	GameState.opponent_lines_said = {}


func after_each() -> void:
	DataDB.balance["opponent_cues_general_pool_chance"] = _chance_before
	DataDB.opponent_cues = _cues_before.duplicate(true)
	DataDB._build_lookups()


func test_falls_back_to_empty_when_nothing_is_written() -> void:
	DataDB.opponent_cues = []
	DataDB._build_lookups()
	var cue := OpponentCues.for_move(
		{"opp_id": "OP_NONE", "suit_1": "Earnest"}, "attack", "ST02", 1, 0.0)
	assert_eq(cue["text"], "")
	assert_eq(cue["line_id"], "")


## Real workbook export puts a JSON null in a blank list column, not [] —
## the exact shape every "Opponent ID" cell has today (DataDB._build_lookups()
## crashed on the game's own real data the first time this ever loaded,
## "Trying to assign value of type 'Nil' to a variable of type 'Array'").
func test_a_blank_opponent_ids_column_reads_as_the_general_pool_not_a_crash() -> void:
	DataDB.opponent_cues = [
		{"cue_id": "OC01", "suit": "Earnest", "verb": "attack", "opponent_ids": null,
			"cue_1": "General Earnest attack line."},
	]
	DataDB._build_lookups()
	var cue := OpponentCues.for_move(
		{"opp_id": "OP_ANY", "suit_1": "Earnest"}, "attack", "ST02", 1, 0.0)
	assert_eq(cue["text"], "General Earnest attack line.")


func test_draws_from_the_general_pool_by_suit_when_no_bespoke_line_exists() -> void:
	DataDB.opponent_cues = [
		{"cue_id": "OC01", "suit": "Earnest", "verb": "attack", "opponent_ids": [],
			"cue_1": "General Earnest attack line."},
	]
	DataDB._build_lookups()
	# 0.0 lands in the suit_1 bucket (below PRIMARY_THRESHOLD).
	var cue := OpponentCues.for_move(
		{"opp_id": "OP_ANY", "suit_1": "Earnest"}, "attack", "ST02", 1, 0.0)
	assert_eq(cue["text"], "General Earnest attack line.")


func test_a_bespoke_line_wins_over_the_general_pool_for_the_opponent_it_names() -> void:
	DataDB.opponent_cues = [
		{"cue_id": "OC01", "suit": "Earnest", "verb": "attack", "opponent_ids": [],
			"cue_1": "General Earnest attack line."},
		{"cue_id": "OC02", "suit": "Earnest", "verb": "attack", "opponent_ids": ["OP03"],
			"cue_1": "OP03's own line."},
	]
	DataDB._build_lookups()

	var named := OpponentCues.for_move({"opp_id": "OP03", "suit_1": "Earnest"}, "attack", "ST02", 1, 0.0)
	assert_eq(named["text"], "OP03's own line.")

	# Someone else with the same suit still draws from the general pool —
	# the bespoke row is never blended in for them. A bespoke hit skips the
	# suit roll entirely, so this only needs to prove the fallback still
	# reaches the general pool.
	var other := OpponentCues.for_move({"opp_id": "OP99", "suit_1": "Earnest"}, "attack", "ST02", 1, 0.0)
	assert_eq(other["text"], "General Earnest attack line.")


func test_a_bespoke_row_can_name_several_opponents_at_once() -> void:
	DataDB.opponent_cues = [
		{"cue_id": "OC01", "suit": "Earnest", "verb": "gain", "opponent_ids": ["OP01", "OP02"],
			"cue_1": "Shared line for OP01 and OP02."},
	]
	DataDB._build_lookups()

	var first := OpponentCues.for_move({"opp_id": "OP01", "suit_1": "Divisive"}, "gain", "ST02", 1, 0.0)
	var second := OpponentCues.for_move({"opp_id": "OP02", "suit_1": "Divisive"}, "gain", "ST02", 1, 0.0)
	assert_eq(first["text"], "Shared line for OP01 and OP02.")
	assert_eq(second["text"], "Shared line for OP01 and OP02.")


func test_the_verb_picks_a_different_pool_than_the_suit_alone() -> void:
	DataDB.opponent_cues = [
		{"cue_id": "OC01", "suit": "Earnest", "verb": "attack", "opponent_ids": [],
			"cue_1": "Attack line."},
		{"cue_id": "OC02", "suit": "Earnest", "verb": "gain", "opponent_ids": [],
			"cue_1": "Gain line."},
	]
	DataDB._build_lookups()

	var opponent := {"opp_id": "OP_ANY", "suit_1": "Earnest"}
	assert_eq(OpponentCues.for_move(opponent, "attack", "ST02", 1, 0.0)["text"], "Attack line.")
	assert_eq(OpponentCues.for_move(opponent, "gain", "ST02", 1, 0.0)["text"], "Gain line.")


## On a fresh level (nothing said yet), the same moment picks the same line.
func test_the_same_moment_on_a_fresh_level_picks_the_same_line() -> void:
	DataDB.opponent_cues = [
		{"cue_id": "OC01", "suit": "Earnest", "verb": "attack", "opponent_ids": [],
			"cue_1": "Line one.", "cue_2": "Line two.", "cue_3": "Line three.",
			"cue_4": "Line four.", "cue_5": "Line five."},
	]
	DataDB._build_lookups()

	var opponent := {"opp_id": "OP_ANY", "suit_1": "Earnest"}
	var first := OpponentCues.for_move(opponent, "attack", "ST02", 3, 0.0)
	GameState.opponent_lines_said = {}
	var second := OpponentCues.for_move(opponent, "attack", "ST02", 3, 0.0)
	assert_eq(first["text"], second["text"])
	assert_eq(first["line_id"], second["line_id"])


## No repeats within a level while lines last (2026-11-04, Cameron): 30 draws
## from a 30-line pool say all 30 lines, even when every draw is the same moment.
func test_thirty_draws_from_thirty_lines_never_repeat() -> void:
	var lines: Array = []
	for i in 30:
		lines.append("Line %d." % i)
	var said := {}
	var heard := {}
	for turn in 30:
		heard[lines[OpponentCues.pick_unused(lines, said, 7)]] = true
	assert_eq(heard.size(), 30)


## When every line has been said, the one said longest ago comes back.
func test_a_used_up_pool_reuses_the_line_said_longest_ago() -> void:
	var lines: Array = ["A.", "B.", "C."]
	var said := {}
	var order: Array = []
	for _i in 3:
		order.append(lines[OpponentCues.pick_unused(lines, said, 1)])
	assert_eq(lines[OpponentCues.pick_unused(lines, said, 1)], order[0])
	assert_eq(lines[OpponentCues.pick_unused(lines, said, 1)], order[1])


## A row's Ally lines with no Bill ID are shared by every bill, said only by a
## speaker on the player's own side, and never join the general pools.
func test_shared_ally_lines_reach_same_side_speakers_only() -> void:
	DataDB.opponent_cues = [
		{"cue_id": "OC01", "suit": "Earnest", "verb": "attack", "opponent_ids": null,
			"cue_1": "General line.", "cue_2": "Ally line.", "cue_2_side": "Ally"},
		{"cue_id": "OC02", "suit": "Earnest", "verb": "attack", "opponent_ids": null,
			"bill_ids": ["BI99"], "cue_1": "Bill neutral line."},
	]
	DataDB._build_lookups()
	assert_eq(DataDB.get_bill_opponent_cue_lines("BI99", "OP1", "Earnest", "attack", ["Neutral", "Ally"]),
		["Bill neutral line.", "Ally line."] as Array[String])
	assert_eq(DataDB.get_bill_opponent_cue_lines("BI99", "OP1", "Earnest", "attack", ["Neutral", "For"]),
		["Bill neutral line."] as Array[String])
	assert_eq(DataDB.get_general_opponent_cue_lines("Earnest", "attack", "ST02"),
		["General line."] as Array[String])


## Through for_move itself: five turns of a five-line pool say five lines, and
## starting a level forgets them.
func test_for_move_does_not_repeat_and_a_new_level_forgets() -> void:
	DataDB.opponent_cues = [
		{"cue_id": "OC01", "suit": "Earnest", "verb": "attack", "opponent_ids": [],
			"cue_1": "Line one.", "cue_2": "Line two.", "cue_3": "Line three.",
			"cue_4": "Line four.", "cue_5": "Line five."},
	]
	DataDB._build_lookups()
	var opponent := {"opp_id": "OP_ANY", "suit_1": "Earnest"}
	var heard := {}
	for turn in 5:
		heard[OpponentCues.for_move(opponent, "attack", "ST02", 1, 0.0)["text"]] = true
	assert_eq(heard.size(), 5)
	RunLevel.begin_level(GameState, LevelRunner.new({}))
	assert_true(GameState.opponent_lines_said.is_empty())
	RunLevel.end_level(GameState)


func test_blank_cue_cells_are_dropped_not_counted_as_lines() -> void:
	DataDB.opponent_cues = [
		{"cue_id": "OC01", "suit": "Earnest", "verb": "block", "opponent_ids": [],
			"cue_1": "Only one line written.", "cue_2": "", "cue_3": ""},
	]
	DataDB._build_lookups()

	var opponent := {"opp_id": "OP_ANY", "suit_1": "Earnest"}
	for turn in range(1, 10):
		var cue := OpponentCues.for_move(opponent, "block", "ST02", turn, 0.0)
		assert_eq(cue["text"], "Only one line written.")


# ---------------------------------------------------------------------------
# Suit weighting: 55% suit_1, 30% suit_2, 10% suit_3, 5% some other suit
# ---------------------------------------------------------------------------

func test_a_low_roll_picks_the_opponents_primary_suit() -> void:
	var opponent := {"suit_1": "Earnest", "suit_2": "Emotional", "suit_3": "Appeal"}
	assert_eq(OpponentCues._suit_for_move(opponent, 0.0, 0.0), "Earnest")
	assert_eq(OpponentCues._suit_for_move(opponent, 0.54, 0.0), "Earnest")


func test_the_next_band_picks_the_secondary_suit() -> void:
	var opponent := {"suit_1": "Earnest", "suit_2": "Emotional", "suit_3": "Appeal"}
	assert_eq(OpponentCues._suit_for_move(opponent, 0.55, 0.0), "Emotional")
	assert_eq(OpponentCues._suit_for_move(opponent, 0.84, 0.0), "Emotional")


func test_the_next_band_after_that_picks_the_tertiary_suit() -> void:
	var opponent := {"suit_1": "Earnest", "suit_2": "Emotional", "suit_3": "Appeal"}
	assert_eq(OpponentCues._suit_for_move(opponent, 0.85, 0.0), "Appeal")
	assert_eq(OpponentCues._suit_for_move(opponent, 0.94, 0.0), "Appeal")


func test_the_top_five_percent_picks_a_suit_outside_the_opponents_own_three() -> void:
	var opponent := {"suit_1": "Earnest", "suit_2": "Emotional", "suit_3": "Appeal"}
	var picked := OpponentCues._suit_for_move(opponent, 0.95, 0.0)
	assert_true(["Data Driven", "Divisive", "Duplicitous"].has(picked),
		"should be one of the three suits not tagged to this opponent")
	picked = OpponentCues._suit_for_move(opponent, 0.999, 0.0)
	assert_true(["Data Driven", "Divisive", "Duplicitous"].has(picked))


func test_the_other_suit_roll_picks_uniformly_among_the_three_outsiders() -> void:
	var opponent := {"suit_1": "Earnest", "suit_2": "Emotional", "suit_3": "Appeal"}
	assert_eq(OpponentCues._other_suit(opponent, 0.0), "Data Driven")
	assert_eq(OpponentCues._other_suit(opponent, 0.4), "Divisive")
	assert_eq(OpponentCues._other_suit(opponent, 0.9), "Duplicitous")


func test_for_move_actually_uses_the_weighted_suit_not_just_suit_1() -> void:
	DataDB.opponent_cues = [
		{"cue_id": "OC01", "suit": "Emotional", "verb": "attack", "opponent_ids": [],
			"cue_1": "Emotional attack line."},
	]
	DataDB._build_lookups()
	var opponent := {"opp_id": "OP_ANY", "suit_1": "Earnest", "suit_2": "Emotional", "suit_3": "Appeal"}
	# 0.6 lands in the suit_2 band, which is Emotional for this opponent.
	var cue := OpponentCues.for_move(opponent, "attack", "ST02", 1, 0.6)
	assert_eq(cue["text"], "Emotional attack line.")


# ---------------------------------------------------------------------------
# Stage-specific rows (2026-10-12)
# ---------------------------------------------------------------------------

func test_a_stage_row_wins_in_its_own_stage_and_nowhere_else() -> void:
	DataDB.opponent_cues = [
		{"cue_id": "OC01", "suit": "Earnest", "verb": "attack", "opponent_ids": null,
			"stage_ids": null, "cue_1": "Anywhere line."},
		{"cue_id": "OC02", "suit": "Earnest", "verb": "attack", "opponent_ids": null,
			"stage_ids": ["ST16"], "cue_1": "Finance committee line."},
	]
	DataDB._build_lookups()
	var opponent := {"opp_id": "OP_ANY", "suit_1": "Earnest"}
	assert_eq(OpponentCues.for_move(opponent, "attack", "ST16", 1, 0.0)["text"],
		"Finance committee line.")
	assert_eq(OpponentCues.for_move(opponent, "attack", "ST02", 1, 0.0)["text"],
		"Anywhere line.")


func test_a_bespoke_stage_row_beats_the_bespoke_anywhere_row() -> void:
	DataDB.opponent_cues = [
		{"cue_id": "OC01", "suit": "Earnest", "verb": "gain", "opponent_ids": ["OP07"],
			"stage_ids": null, "cue_1": "OP07 anywhere."},
		{"cue_id": "OC02", "suit": "Earnest", "verb": "gain", "opponent_ids": ["OP07"],
			"stage_ids": ["ST04"], "cue_1": "OP07 at the press conference."},
	]
	DataDB._build_lookups()
	var opponent := {"opp_id": "OP07", "suit_1": "Earnest"}
	assert_eq(OpponentCues.for_move(opponent, "gain", "ST04", 1, 0.0)["text"],
		"OP07 at the press conference.")
	assert_eq(OpponentCues.for_move(opponent, "gain", "ST05", 1, 0.0)["text"],
		"OP07 anywhere.")


func test_a_cue_row_with_blank_cells_never_yields_null_text() -> void:
	var lines := DataDB._cue_lines({"cue_1": "One.", "cue_2": "Two.", "cue_3": "Three.",
		"cue_4": null, "cue_5": null})
	assert_eq(lines.size(), 3)
	for line in lines:
		assert_ne(line, "<null>")


func test_a_personal_line_for_the_style_rolled_wins_over_their_any_style_lines() -> void:
	DataDB.opponent_cues = [
		{"cue_id": "OC01", "suit": "Earnest", "verb": "attack", "opponent_ids": ["OP03"],
			"cue_1": "OP03 earnest."},
		{"cue_id": "OC02", "suit": "Divisive", "verb": "attack", "opponent_ids": ["OP03"],
			"cue_1": "OP03 divisive."},
	]
	DataDB._build_lookups()
	var opp := {"opp_id": "OP03", "suit_1": "Earnest", "suit_2": "Divisive", "suit_3": "Appeal"}
	# 0.0 lands on suit_1, 0.6 on suit_2.
	assert_eq(OpponentCues.for_move(opp, "attack", "ST02", 1, 0.0)["text"], "OP03 earnest.")
	assert_eq(OpponentCues.for_move(opp, "attack", "ST02", 1, 0.6)["text"], "OP03 divisive.")
	# A style with no row falls back to everything written for them.
	var lines: String = OpponentCues.for_move(opp, "attack", "ST02", 1, 0.9)["text"]
	assert_true(lines in ["OP03 earnest.", "OP03 divisive."])


func test_the_shared_pool_speaks_now_and_then_when_the_lever_is_set() -> void:
	DataDB.opponent_cues = [
		{"cue_id": "OC01", "suit": "Earnest", "verb": "attack", "opponent_ids": [],
			"cue_1": "Shared earnest line."},
		{"cue_id": "OC02", "suit": "Earnest", "verb": "attack", "opponent_ids": ["OP03"],
			"cue_1": "OP03's own line."},
	]
	DataDB._build_lookups()
	DataDB.balance["opponent_cues_general_pool_chance"] = 25
	var opp := {"opp_id": "OP03", "suit_1": "Earnest"}
	assert_eq(OpponentCues.for_move(opp, "attack", "ST02", 1, 0.0, -1.0, "", 0.1)["text"], "Shared earnest line.")
	assert_eq(OpponentCues.for_move(opp, "attack", "ST02", 1, 0.0, -1.0, "", 0.5)["text"], "OP03's own line.")
