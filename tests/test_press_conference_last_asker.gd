extends GutTest
## Tester report 2026-12-19: the last reporter in a press conference should stay on the end screen, wearing the defeated
## face. OpponentPresenter keeps the last asker and shows them once no question is left.


func _make() -> Array:
	var art := PlaceholderArt.new()
	var name_label := Label.new()
	var intent := Label.new()
	var guard := Label.new()
	var oguard := Label.new()
	for node: Node in [art, name_label, intent, guard, oguard]:
		add_child_autofree(node)
	return [OpponentPresenter.new(art, name_label, intent, guard, oguard), art, name_label]


func _conference_engine() -> BattleEngine:
	var stage := TestFixtures.stage({"win_mode": "score", "questions_per_turn": 1, "player_start": 50,
		"questions": [{"id": "Q1", "text": "One?", "asked_by": DataDB.opponents[0]["opp_id"], "grades": {}}]})
	var engine := BattleEngine.new()
	engine.setup(TestFixtures.battle_config({"stage": stage}))
	return engine


func test_the_last_asker_stays_once_the_questions_are_done() -> void:
	var engine := _conference_engine()
	if not engine.is_press_conference():
		pending("the fixture did not make a press conference")
		return
	var parts := _make()
	var presenter: OpponentPresenter = parts[0]
	var art: PlaceholderArt = parts[1]
	var name_label: Label = parts[2]
	presenter.show_state(engine)
	assert_true(art.visible, "the asker is shown while asking")
	engine.state.question_index = 99   # every question answered
	engine.state.questions_answered_this_turn = 0
	presenter.show_state(engine)
	assert_true(art.visible, "the last asker stays")
	assert_false(name_label.text.is_empty())


func test_a_won_conference_shows_the_defeated_face() -> void:
	var engine := _conference_engine()
	if not engine.is_press_conference():
		pending("the fixture did not make a press conference")
		return
	var parts := _make()
	var presenter: OpponentPresenter = parts[0]
	var art: PlaceholderArt = parts[1]
	presenter.show_state(engine)
	engine.state.question_index = 99
	engine.state.questions_answered_this_turn = 0
	engine.state.outcome = "win"
	presenter.show_state(engine)
	assert_eq(art.expression, OpponentPresenter.DEFEATED)
