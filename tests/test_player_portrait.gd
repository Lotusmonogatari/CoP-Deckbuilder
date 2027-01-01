extends GutTest
## PlayerPortraitPresenter's pure face-selection: which face a just-played
## card, or the opponent's just-resolved move, earns the player. No Control,
## no timers — see test_art_scheme.gd for the Control-facing pieces this
## sits on top of (ArtLoader, PlaceholderArt's draw order).


func test_arguing_the_room_away_wins_over_everything_else() -> void:
	assert_eq(PlayerPortraitPresenter.face_for_card(
		{"opponent_lost": 3, "gained": 2, "guard": 1}), PlayerPortraitPresenter.ATTACKING)


func test_a_card_that_does_several_things_shows_each_in_order() -> void:
	assert_eq(PlayerPortraitPresenter.faces_for_card(
		{"opponent_lost": 3, "gained": 2, "guard": 1}),
		[PlayerPortraitPresenter.ATTACKING, PlayerPortraitPresenter.GAINING,
		PlayerPortraitPresenter.GUARDING])
	assert_eq(PlayerPortraitPresenter.faces_for_card({"opponent_lost": 3, "gained": 2}),
		[PlayerPortraitPresenter.ATTACKING, PlayerPortraitPresenter.GAINING])
	assert_eq(PlayerPortraitPresenter.faces_for_card({"gained": 2, "guard": 1}),
		[PlayerPortraitPresenter.GAINING, PlayerPortraitPresenter.GUARDING])


func test_a_card_that_does_one_thing_shows_one_face() -> void:
	assert_eq(PlayerPortraitPresenter.faces_for_card({"guard": 3}),
		[PlayerPortraitPresenter.GUARDING])
	assert_eq(PlayerPortraitPresenter.faces_for_card({"gaffe": 1}), [])


func test_each_face_of_a_combo_shows_for_its_own_1_4_seconds() -> void:
	assert_eq(PlayerPortraitPresenter.COMBO_SECONDS, 1.4)
	var art := PlaceholderArt.new()
	add_child_autofree(art)
	var presenter := PlayerPortraitPresenter.new(art)
	presenter.show_state("ST02")
	presenter.react_to_card({"opponent_lost": 3, "gained": 2, "guard": 1})
	assert_eq(art.expression, PlayerPortraitPresenter.ATTACKING)
	await wait_seconds(PlayerPortraitPresenter.COMBO_SECONDS + 0.3)
	assert_eq(art.expression, PlayerPortraitPresenter.GAINING)
	await wait_seconds(PlayerPortraitPresenter.COMBO_SECONDS)
	assert_eq(art.expression, PlayerPortraitPresenter.GUARDING)
	await wait_seconds(PlayerPortraitPresenter.COMBO_SECONDS)
	assert_eq(art.expression, PlayerPortraitPresenter.NEUTRAL, "then back to rest")


func test_a_new_stage_cuts_a_combo_short() -> void:
	var art := PlaceholderArt.new()
	add_child_autofree(art)
	var presenter := PlayerPortraitPresenter.new(art)
	presenter.show_state("ST02")
	presenter.react_to_card({"opponent_lost": 3, "gained": 2})
	presenter.show_state("ST03")
	await wait_seconds(PlayerPortraitPresenter.COMBO_SECONDS + 0.3)
	assert_eq(art.expression, PlayerPortraitPresenter.NEUTRAL, "the old combo does not carry on")


func test_support_is_the_first_face_when_there_is_no_attack() -> void:
	assert_eq(PlayerPortraitPresenter.face_for_card(
		{"gained": 2, "guard": 1}), PlayerPortraitPresenter.GAINING)


func test_guard_alone_is_still_worth_a_face() -> void:
	assert_eq(PlayerPortraitPresenter.face_for_card({"guard": 3}), PlayerPortraitPresenter.GUARDING)


func test_a_card_that_did_none_of_these_is_neutral() -> void:
	assert_eq(PlayerPortraitPresenter.face_for_card({"gaffe": 1, "drawn": 2}),
		PlayerPortraitPresenter.NEUTRAL)
	assert_eq(PlayerPortraitPresenter.face_for_card({}), PlayerPortraitPresenter.NEUTRAL)


func test_a_hit_that_gets_through_is_damaged() -> void:
	assert_eq(PlayerPortraitPresenter.face_for_opponent_move(
		{"verb": "attack", "damage": 4}), PlayerPortraitPresenter.DAMAGED)


func test_an_attack_guard_stopped_whole_is_the_guarding_face() -> void:
	# 2027-01-01, Cameron: whoever is attacked looks damaged or guarding.
	assert_eq(PlayerPortraitPresenter.face_for_opponent_move(
		{"verb": "attack", "absorbed": 5, "damage": 0}), PlayerPortraitPresenter.GUARDING)
	assert_eq(PlayerPortraitPresenter.face_for_opponent_move(
		{"verb": "attack", "absorbed": 2, "damage": 3}), PlayerPortraitPresenter.DAMAGED, "some of it got through")
	assert_eq(PlayerPortraitPresenter.faces_for_card({"guard_stopped": 3}), [PlayerPortraitPresenter.ATTACKING],
		"an attack their guard stopped was still an attack")


func test_the_face_of_a_card_is_worn_before_it_lands() -> void:
	var art := PlaceholderArt.new()
	add_child_autofree(art)
	var presenter := PlayerPortraitPresenter.new(art)
	presenter.show_state("ST02")
	presenter.ready_to(PlayerPortraitPresenter.ATTACKING)
	assert_eq(art.expression, PlayerPortraitPresenter.ATTACKING)
	presenter.react_to_card({})
	assert_eq(art.expression, PlayerPortraitPresenter.NEUTRAL, "a card that did nothing leaves no face behind")


func test_the_opponent_gaining_or_blocking_is_not_a_hit_on_the_player() -> void:
	assert_eq(PlayerPortraitPresenter.face_for_opponent_move(
		{"verb": "gain", "gained": 5}), PlayerPortraitPresenter.NEUTRAL)
	assert_eq(PlayerPortraitPresenter.face_for_opponent_move(
		{"verb": "block", "guard": 3}), PlayerPortraitPresenter.NEUTRAL)


func test_the_victory_pose_survives_the_winning_card_s_own_reaction() -> void:
	# Cameron's playtest (2026-10-31): the winning card's "gaining" flash came
	# after show_victory() and faded the pose back to neutral.
	var art := PlaceholderArt.new()
	add_child_autofree(art)
	var presenter := PlayerPortraitPresenter.new(art)
	presenter.show_state("ST02")
	presenter.show_victory()
	presenter.react_to_card({"gained": 5})
	presenter.react_to_opponent({"verb": "attack", "damage": 3})
	assert_eq(art.expression, PlayerPortraitPresenter.VICTORY)
	presenter.show_state("ST03")
	assert_eq(art.expression, PlayerPortraitPresenter.NEUTRAL, "a new stage starts at rest again")
