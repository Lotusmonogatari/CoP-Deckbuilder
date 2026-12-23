extends GutTest
## RunParties.party_favorability()/apply_floor_vote_favorability(): the
## player's own party reads straight off "Party support" (no second number
## to keep in sync); every other party lives in party_standing, clamped the
## same way booster_standing already is. GameState is an autoload, so these
## tests put it back the way they found it.

var _meta_before: Dictionary = {}
var _standing_before: Dictionary = {}
var _change_before: Dictionary = {}
var _player_before: Dictionary = {}


func before_each() -> void:
	_meta_before = GameState.meta.duplicate(true)
	_standing_before = GameState.party_standing.duplicate(true)
	_change_before = GameState.last_party_change.duplicate(true)
	_player_before = DataDB.player.duplicate(true)
	DataDB.player["party"] = "Frontier Party"
	GameState.meta["Party support"] = 50
	GameState.party_standing = {"Keizaijiyuutou": 50, "Country Initiative": 50}


func after_each() -> void:
	GameState.meta = _meta_before.duplicate(true)
	GameState.party_standing = _standing_before.duplicate(true)
	GameState.last_party_change = _change_before.duplicate(true)
	DataDB.player = _player_before.duplicate(true)


func test_the_players_own_party_reads_party_support() -> void:
	GameState.meta["Party support"] = 63
	assert_eq(RunParties.party_favorability(GameState, "Frontier Party"), 63)


func test_another_party_reads_its_own_entry() -> void:
	assert_eq(RunParties.party_favorability(GameState, "Keizaijiyuutou"), 50)


func test_an_unknown_partys_favorability_falls_back_to_fifty() -> void:
	assert_eq(RunParties.party_favorability(GameState, "Five Point Independents"), 50)


func test_applying_favorability_moves_the_players_own_party_through_party_support() -> void:
	RunParties.apply_floor_vote_favorability(GameState, {"Frontier Party": 5})
	assert_eq(int(GameState.meta["Party support"]), 55)
	assert_false(GameState.party_standing.has("Frontier Party"))


func test_applying_favorability_moves_another_partys_own_entry() -> void:
	RunParties.apply_floor_vote_favorability(GameState, {"Keizaijiyuutou": -8})
	assert_eq(RunParties.party_favorability(GameState, "Keizaijiyuutou"), 42)
	assert_eq(int(GameState.last_party_change["Keizaijiyuutou"]), -8)


func test_a_zero_delta_touches_nothing() -> void:
	RunParties.apply_floor_vote_favorability(GameState, {"Country Initiative": 0})
	assert_false(GameState.last_party_change.has("Country Initiative"))


func test_several_parties_move_in_one_call() -> void:
	RunParties.apply_floor_vote_favorability(GameState, {
		"Frontier Party": 3, "Keizaijiyuutou": -2, "Country Initiative": 1,
	})
	assert_eq(int(GameState.meta["Party support"]), 53)
	assert_eq(RunParties.party_favorability(GameState, "Keizaijiyuutou"), 48)
	assert_eq(RunParties.party_favorability(GameState, "Country Initiative"), 51)


func test_influence_bonus_moves_both_reputation_and_party_support() -> void:
	var reputation_before := int(GameState.meta.get("Reputation", 0))
	RunParties.apply_floor_vote_influence_bonus(GameState, 4, 2)
	assert_eq(int(GameState.meta["Reputation"]), reputation_before + 4)
	assert_eq(int(GameState.meta["Party support"]), 52)


func test_influence_bonus_of_zero_is_a_no_op() -> void:
	var reputation_before := int(GameState.meta.get("Reputation", 0))
	RunParties.apply_floor_vote_influence_bonus(GameState, 0, 0)
	assert_eq(int(GameState.meta["Reputation"]), reputation_before)
	assert_eq(int(GameState.meta["Party support"]), 50)
