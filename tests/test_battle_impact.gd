extends GutTest
## A move as it lands (BattleImpact, 2026-12-30): the picture of a move never changes the fight, a tap ends it in the state a watched
## one ends in, and the switch turns it off.

var _saved: Dictionary
var _screen: Control
var _impact: BattleImpact
var _setting: String
var _warns: bool


func before_each() -> void:
	_saved = GameState.to_save()
	_setting = Layout.impact_setting
	_warns = Layout.energy_warning_enabled
	Layout.energy_warning_enabled = false   # one press ends the turn
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV04"))))
	_screen = preload("res://scenes/battle/BattleScreen.tscn").instantiate()
	add_child_autofree(_screen)
	await wait_process_frames(2)
	_impact = _screen.get("_impact")
	_impact.always = true


func after_each() -> void:
	Layout.impact_setting = _setting
	Layout.energy_warning_enabled = _warns
	RunLevel.end_level(GameState)
	GameState.load_save(_saved)


func _state() -> BattleState:
	return (_screen.get("engine") as BattleEngine).state


## The strongest card against the opponent that can be played now, put in the hand.
func _strike_card() -> String:
	var best := ""
	var most := 0
	for card: Dictionary in DataDB.cards:
		var effect: Dictionary = _screen.engine.preview(card)
		if int(effect["opp_minus"]) > most and int(effect["cost"]) <= _state().energy and _screen.engine.discard_required(card) == 0:
			most = int(effect["opp_minus"])
			best = str(card["card_id"])
	_state().hand[0] = best
	_screen._refresh()
	return best


func _assert_at_rest(note: String) -> void:
	var bar: SupportBar = _screen.get("_support_bar")
	assert_false(_impact.playing, note + ": over")
	assert_eq(_impact.mouse_filter, Control.MOUSE_FILTER_IGNORE, note + ": the buttons are free")
	assert_eq(bar.player, _state().bar.player, note + ": the bar reads the player's share")
	assert_eq(bar.opponent, _state().bar.opponent, note + ": and the opponent's")
	assert_eq(bar.opponent_name, OpponentPresenter.display_name(_screen.engine), note + ": under the right name")
	assert_false((_screen.get("_banner") as CueBanner).is_suppressed(), note + ": the line is spoken")
	assert_eq(_screen.position, Vector2.ZERO, note + ": the screen stands still")
	assert_eq((_screen.get_node("%OutcomePanel") as Control).modulate.a, 1.0, note)
	await wait_process_frames(2)
	assert_null(_screen.find_child("LeftBehind", true, false), note + ": no figure left behind")


func test_the_card_strikes_before_it_counts_and_a_tap_ends_it() -> void:
	var card := _strike_card()
	var before := _state().bar.opponent
	_screen._send_card(card, [])
	assert_true(_impact.playing)
	assert_eq(_state().bar.opponent, before, "the card is still in the air")
	assert_eq(_impact.mouse_filter, Control.MOUSE_FILTER_STOP, "no button can be pressed meanwhile")
	_impact.skip()
	assert_lt(_state().bar.opponent, before, "it has landed")
	await _assert_at_rest("a card")


func test_an_opponent_argued_down_and_the_next() -> void:
	var card := _strike_card()
	_state().bar.opponent = 1
	_screen._refresh()
	_screen._send_card(card, [])
	_impact.skip()
	assert_eq(_state().opponent_index, 1)
	await _assert_at_rest("argued down")
	assert_eq((_screen.get_node("%Portrait") as Control).modulate, Color.WHITE, "the next one is in sight")


func test_a_won_arena_and_a_lost_one_show_their_card() -> void:
	var card := _strike_card()
	_state().opponent_index = _state().opponent_count - 1
	_state().bar.opponent = 1
	_screen._refresh()
	_screen._send_card(card, [])
	_impact.skip()
	assert_eq(_state().outcome, "win")
	assert_true((_screen.get_node("%OutcomePanel") as Control).visible)
	await _assert_at_rest("won")


func test_the_end_of_a_turn_leaves_the_same_state() -> void:
	var turn := _state().turn
	_screen._impact.opponent_moves("attack", _screen._finish_turn)
	assert_eq(_state().turn, turn, "the opponent is still stepping forward")
	_impact.skip()
	assert_eq(_state().turn, turn + 1)
	await _assert_at_rest("a turn")


func _face(node: String) -> String:
	return (_screen.get_node(node) as PlaceholderArt).expression


## Makes the opponent's next move this one.
func _will(verb: String, value: int) -> void:
	_screen.engine._intents = IntentRunner.new([[verb, value]], func(low: int, _high: int) -> int: return low)
	_screen._refresh()


func _words_on_screen() -> Array:
	return _impact._pieces.filter(func(piece: Node) -> bool: return piece is Label).map(func(piece: Label) -> String: return piece.text)


func _guard_words(amount: String) -> String:
	return Text.say("battle.guard_change", {"amount": amount})


## Steps the script of the move (never the things it starts), so what has landed can be read while the move still plays.
func _until_it_lands() -> void:
	(_impact._live[0] as Tween).custom_step(10.0)


func test_both_wear_the_attack_as_it_happens() -> void:
	_will("attack", 3)
	_screen._on_end_turn()
	assert_eq(_face("%Portrait"), ArtLoader.ATTACKING, "before the step forward")
	_until_it_lands()
	assert_eq(_face("%Portrait"), ArtLoader.ATTACKING)
	assert_eq(_face("%PlayerPortrait"), ArtLoader.DAMAGED, "at the same moment")
	_impact.skip()
	_screen._banner.clear()
	_state().block = _state().guard_cap
	_will("attack", 2)
	_screen._on_end_turn()
	_until_it_lands()
	assert_eq(_face("%PlayerPortrait"), ArtLoader.GUARDING, "guard stopped it all")
	assert_has(_words_on_screen(), _guard_words("-2"))
	_impact.skip()


func test_guard_is_written_on_whoever_puts_it_up() -> void:
	_will("block", 2)
	_screen._on_end_turn()
	assert_eq(_face("%Portrait"), ArtLoader.GUARDING)
	_until_it_lands()
	assert_has(_words_on_screen(), _guard_words("+2"))
	_impact.skip()
	var card := _strike_card()
	_state().opponent_block = 99
	_screen._send_card(card, [])
	assert_eq(_face("%PlayerPortrait"), ArtLoader.ATTACKING, "while the card flies")
	_until_it_lands()
	assert_eq(_face("%Portrait"), ArtLoader.GUARDING, "their guard stopped it all")
	_impact.skip()


func test_the_next_opponent_arrives_with_a_face_of_their_own() -> void:
	var card := _strike_card()
	_screen.engine._opponents[0] = DataDB.get_opponent("OP03")   # somebody who is drawn
	_state().bar.opponent = 1
	_screen._refresh()
	var beaten := ArtLoader.character("OP03", ArtLoader.DEFEATED, "")
	_screen._send_card(card, [])
	_until_it_lands()
	assert_eq(_face("%Portrait"), ArtLoader.NEUTRAL, "nobody hit the one who steps up")
	var shown: Array = _screen.find_child("LeftBehind", true, false).get_children().filter(func(part: Node) -> bool: return part is TextureRect)
	assert_eq((shown[0] as TextureRect).texture, beaten, "the one who leaves was argued down")
	_impact.skip()


func test_a_refused_card_is_simply_put_back() -> void:
	_impact.play_card(null, null, true, func() -> Dictionary: return {})
	_impact.skip()
	await _assert_at_rest("refused")


func test_off_plays_the_card_at_once() -> void:
	_impact.always = false
	Layout.impact_setting = BattleImpact.OFF
	var card := _strike_card()
	var before := _state().bar.opponent
	_screen._send_card(card, [])
	assert_false(_impact.playing)
	assert_lt(_state().bar.opponent, before)


func test_the_setting_goes_round_and_short_is_quicker() -> void:
	Layout.impact_setting = BattleImpact.FULL
	var full := BattleImpact.speed()
	Layout.impact_setting = BattleImpact.SHORT
	assert_gt(BattleImpact.speed(), full)


func test_every_look_has_its_colors_and_a_stamp_can_be_read() -> void:
	for look: String in ["living_office", "broadcast", "woodblock", "city_tokyo", "city_rome", "city_washington", "city_lima", "city_beijing", "city_singapore"]:
		for token: String in ["impact_gain", "impact_loss", "impact_edge", "impact_flash", "impact_wound"]:
			assert_ne(UiStyle.colour(token, Color.MAGENTA, look), Color.MAGENTA, look + " " + token)
		for kind: String in [ImpactMarks.DOWN, ImpactMarks.WIN, ImpactMarks.LOSS]:
			assert_gte(IntentPill.contrast(UiStyle.colour("stamp_ink", Color.MAGENTA, look), UiStyle.colour("stamp_" + kind, Color.MAGENTA, look)), 7.0, look + " " + kind)


func test_the_longest_stamp_fits_the_screen() -> void:
	for words: String in [Text.say("outcome.carried"), Text.say("outcome.conference_over"), Text.say("outcome.defeated"), Text.say("battle.stamp_down")]:
		var plate := ImpactMarks.stamp(words, ImpactMarks.WIN, Vector2(540, 700), 1020.0)
		_impact.add_child(plate)
		ImpactMarks.settle_stamp(plate)
		await wait_process_frames(2)
		assert_lte(plate.size.x, 1021.0, words)
		assert_gte(plate.position.x, 0.0, words)
		plate.free()
