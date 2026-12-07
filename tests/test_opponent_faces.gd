extends GutTest
## OpponentPresenter's pure face choices (Cameron, 2026-12-03): the opponent rests on neutral and takes the face of the
## move they have just MADE, instead of the move they will make next; being hurt no longer sticks.


func _engine(opponent_start: int = 25) -> BattleEngine:
	var stage := TestFixtures.stage({"stage_id": "ST06", "name_en": "TV Debate", "bar_max": 100, "win_threshold": 65,
		"turn_limit": 5, "player_start": 70, "opp_start": opponent_start})
	var engine := BattleEngine.new()
	assert_true(engine.setup(TestFixtures.battle_config({"stage": stage,
		"opponent": TestFixtures.opponent([["attack", 3], ["gain", 3], ["block", 1]])})))
	return engine


func test_each_move_has_its_own_face() -> void:
	assert_eq(OpponentPresenter.face_for_move({"verb": "attack"}), ArtLoader.ATTACKING)
	assert_eq(OpponentPresenter.face_for_move({"verb": "block"}), ArtLoader.GUARDING)
	assert_eq(OpponentPresenter.face_for_move({"verb": "gain"}), ArtLoader.GAINING)
	assert_eq(OpponentPresenter.face_for_move({"verb": "none"}), ArtLoader.NEUTRAL)
	assert_eq(OpponentPresenter.face_for_move({}), ArtLoader.NEUTRAL)


func test_before_their_turn_the_opponent_is_neutral_whatever_they_will_do_next() -> void:
	var engine := _engine()
	assert_eq(str(engine.current_intent().get("verb")), "attack", "their next move is an attack")
	assert_eq(OpponentPresenter.resting_face(engine), ArtLoader.NEUTRAL)


func test_losing_seats_does_not_make_the_resting_face_stick() -> void:
	var engine := _engine()
	engine.state.bar.opponent = 5   # far below a quarter of the 25 they opened on
	assert_eq(OpponentPresenter.resting_face(engine), ArtLoader.NEUTRAL)


func test_a_won_stage_shows_the_defeated_face() -> void:
	var engine := _engine()
	engine.state.outcome = "win"
	assert_eq(OpponentPresenter.resting_face(engine), ArtLoader.DEFEATED)


func test_a_gain_that_wins_people_off_their_side_is_a_hit() -> void:
	# Cameron, 2026-12-07: a gain move that eats into the opponent's bar shows their damaged face too.
	var from_them := {"applied": {"opponent_lost": 0, "gain_split": {"from_undecided": 1, "from_other_side": 2}}, "effect": {"opp_minus": 0}}
	var from_undecided := {"applied": {"opponent_lost": 0, "gain_split": {"from_undecided": 3, "from_other_side": 0}}, "effect": {"opp_minus": 0}}
	assert_true(OpponentPresenter.is_hit(from_them, false), "people taken off their side hurt")
	assert_false(OpponentPresenter.is_hit(from_undecided, false), "people won from the undecided do not")


func test_an_attack_in_a_press_conference_is_always_a_hit() -> void:
	# Cameron, 2026-12-07: a press conference has no bar to lower, but every attack still makes the reporter flinch.
	var attack := {"applied": {"opponent_lost": 0, "gain_split": {}}, "effect": {"opp_minus": 3}}
	var no_attack := {"applied": {"opponent_lost": 0, "gain_split": {}}, "effect": {"opp_minus": 0}}
	assert_true(OpponentPresenter.is_hit(attack, true), "an attack hurts in a press conference")
	assert_false(OpponentPresenter.is_hit(attack, false), "an attack that moved nothing is not a hit elsewhere")
	assert_false(OpponentPresenter.is_hit(no_attack, true), "a card that does not attack is not a hit")
	var lowered := {"applied": {"opponent_lost": 2}, "effect": {"opp_minus": 2}}
	assert_true(OpponentPresenter.is_hit(lowered, false), "arguing them down hurts, as before")
