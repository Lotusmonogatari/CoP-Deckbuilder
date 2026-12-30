extends GutTest
## The end-of-stage Outcome panel: what it says a stage was worth.
##
## 2026-09-28, Cameron: a lost stage's own pleased/displeased organisations
## never reached this panel — _body_for() returned early on the loss branch,
## before the code that prints them, which only ever ran on a win. The
## standing change itself was always applied correctly (GameState.
## finish_stage() doesn't care about outcome for that); only the panel that
## explains WHY stayed silent, and only on the bad news. Fixed by moving the
## pleased/displeased lines ahead of the win/loss branch.

var _panel: PanelContainer
var _title: Label
var _headline: Label
var _body: Label
var _button: Button
var _presenter: OutcomePresenter


func before_each() -> void:
	_panel = PanelContainer.new()
	_title = Label.new()
	_headline = Label.new()
	_body = Label.new()
	_button = Button.new()
	_presenter = OutcomePresenter.new(_panel, _title, _headline, _body, _button)
	RunLevel.begin_level(GameState, LevelRunner.new(DataDB.playtest_level))


func after_each() -> void:
	RunLevel.end_level(GameState)
	_panel.free()
	_title.free()
	_headline.free()
	_body.free()
	_button.free()


## A question-asking stage where a weak answer displeases BO01 (a real
## organisation, "Party Headquarters"), then the stage is lost.
func _lost_stage_with_a_displeased_booster() -> Dictionary:
	var stage := TestFixtures.stage({
		"win_mode": "score", "questions_per_turn": 1, "player_start": 50,
		"loss_delta_jiban": -5,
		"questions": [{
			"id": "Q01", "text": "Where do you stand?",
			"grades": {"Earnest": "S", "Emotional": "M", "Appeal": "W",
				"Data Driven": "M", "Divisive": "M", "Duplicitous": "M"},
			"pleases_boosters": ["BO01"],
		}],
	})
	return stage


func test_a_lost_stages_displeased_organisation_reaches_the_panel() -> void:
	var stage := _lost_stage_with_a_displeased_booster()
	var config := TestFixtures.battle_config({"stage": stage})
	config["cards"] = {
		"WEAK": TestFixtures.card({"card_id": "WEAK", "suit": "Appeal", "cost": 1}),
	}
	config["deck"] = ["WEAK"]

	var engine := BattleEngine.new()
	engine.setup(config)
	engine.play_card("WEAK")
	engine.state.outcome = "loss"

	var body := _presenter.call("_body_for", engine, stage) as String

	assert_string_contains(body, "Party Headquarters",
		"a weak answer's own annoyed organisation should reach the panel on a loss, not only a win")


func test_a_lost_stages_pleased_organisation_also_reaches_the_panel() -> void:
	# The mirror check: a Strong answer earlier the same turn, then the room
	# is still lost overall (a caucus that opened strong but closed short).
	var stage := _lost_stage_with_a_displeased_booster()
	var config := TestFixtures.battle_config({"stage": stage})
	config["cards"] = {
		"STRONG": TestFixtures.card({"card_id": "STRONG", "suit": "Earnest", "cost": 1}),
	}
	config["deck"] = ["STRONG"]

	var engine := BattleEngine.new()
	engine.setup(config)
	engine.play_card("STRONG")
	engine.state.outcome = "loss"

	var body := _presenter.call("_body_for", engine, stage) as String

	assert_string_contains(body, "Party Headquarters",
		"a pleased organisation should still reach the panel even when the stage was lost overall")


func test_a_crushed_opponents_organisation_reaches_the_panel() -> void:
	# 2026-09-29, Cameron: an opponent argued down to zero costs their own
	# organisation — shown the same way pleased/displeased already are, so
	# the connection to a real standing hit isn't lost by the time the
	# player reaches the Office.
	var stage := TestFixtures.stage()
	var config := TestFixtures.battle_config({"stage": stage})
	var engine := BattleEngine.new()
	engine.setup(config)
	engine.state.crushed_opponent_boosters = ["BO01"]
	engine.state.outcome = "win"

	var body := _presenter.call("_body_for", engine, stage) as String

	assert_string_contains(body, "Party Headquarters",
		"a crushed opponent's organisation should reach the panel")


func test_the_losses_own_cost_still_shows_alongside_the_organisation_line() -> void:
	var stage := _lost_stage_with_a_displeased_booster()
	var config := TestFixtures.battle_config({"stage": stage})
	config["cards"] = {
		"WEAK": TestFixtures.card({"card_id": "WEAK", "suit": "Appeal", "cost": 1}),
	}
	config["deck"] = ["WEAK"]

	var engine := BattleEngine.new()
	engine.setup(config)
	engine.play_card("WEAK")
	engine.state.outcome = "loss"

	var body := _presenter.call("_body_for", engine, stage) as String

	assert_string_contains(body, "Party Headquarters", "the organisation line is still there")
	assert_string_contains(body, "Constituency support", "and the loss's own cost line is untouched by the fix")


## The icon row's numbers: one net change per organisation, pleased and
## annoyed settling together, a crush on top.
func test_booster_change_nets_pleased_annoyed_and_crushed() -> void:
	var standing := {"per_please": 5, "per_displease": 1,
		"question_swing_cap": 5, "instant_win_penalty": 2}
	var got := BoosterChange.compute(["BO01", "BO02"], ["BO02", "BO03"], ["BO03"], standing)
	assert_eq(got.size(), 3)
	assert_eq(got[0], {"booster_id": "BO01", "net": 5})
	assert_eq(got[1], {"booster_id": "BO02", "net": 4})
	assert_eq(got[2], {"booster_id": "BO03", "net": -3})


## A strong answer's opposed organisations lose per_opposed, netted with the rest.
func test_booster_change_includes_opposed_organisations() -> void:
	var standing := {"per_please": 5, "per_displease": 1, "per_opposed": 3,
		"question_swing_cap": 5, "instant_win_penalty": 2}
	var got := BoosterChange.compute(["BO28"], [], [], standing, ["BO15", "BO28"])
	assert_eq(got[0], {"booster_id": "BO28", "net": 2})
	assert_eq(got[1], {"booster_id": "BO15", "net": -3})


## With an icon container the panel shows one tappable icon per organisation,
## and a tap names it with its net change.
func test_icons_show_and_a_tap_names_the_organisation_with_its_net_change() -> void:
	var stage := TestFixtures.stage()
	var engine := BattleEngine.new()
	engine.setup(TestFixtures.battle_config({"stage": stage}))
	engine.state.crushed_opponent_boosters = ["BO01"]
	engine.state.outcome = "win"

	var box := VBoxContainer.new()
	add_child_autofree(box)
	var presenter := OutcomePresenter.new(_panel, _title, _headline, _body, _button, box)
	presenter.call("_build_booster_icons", engine)
	assert_true(box.visible)
	var icon := box.find_child("BoosterIcon_BO01", true, false) as Button
	assert_not_null(icon)
	assert_eq((icon.find_child("Mark", true, false) as Label).text, "-2", "the number sits in the fade")
	icon.pressed.emit()
	var overlay := get_tree().root.get_node_or_null("OrgNameOverlay")
	assert_not_null(overlay, "a tap opens the name overlay")
	assert_eq((overlay.find_child("NameLabel", true, false) as Label).text, "Party Headquarters")
	overlay.free()
	var body := presenter.call("_body_for", engine, stage) as String
	assert_false(body.contains("Argued out"), "names move from the body to the icons")


func test_organization_icons_run_from_biggest_gain_to_biggest_loss() -> void:
	var changes: Array[Dictionary] = [
		{"booster_id": "BO01", "name": "A", "net": -2},
		{"booster_id": "BO02", "name": "B", "net": 3},
		{"booster_id": "BO03", "name": "C", "net": 0},
		{"booster_id": "BO04", "name": "D", "net": 3},
		{"booster_id": "BO05", "name": "E", "net": -5}]
	var sorted := OutcomePresenter._sorted_by_net(changes)
	var order: Array = []
	for entry: Dictionary in sorted:
		order.append(entry["booster_id"])
	assert_eq(order, ["BO02", "BO04", "BO03", "BO01", "BO05"], "gains first, ties keep their order, losses last")


## A tester's screenshot (2026-12-07): the stage name, turn counter and the opponent's lines stayed at full brightness above the
## Stage Won card, because the scrim behind it still faded out along its top edge (SoftEdge). The scrim dims the whole screen evenly.
func test_the_stage_end_scrim_dims_the_whole_screen_with_no_faded_edge() -> void:
	var screen: Control = preload("res://scenes/battle/BattleScreen.tscn").instantiate()
	add_child_autofree(screen)
	await wait_frames(2)
	var panel := screen.get_node("%OutcomePanel") as Control
	assert_null(panel.material, "no soft-edge shader on the outcome scrim")


## A tester's report (2026-12-06): a long stage title ("Committee on Government Administration: Specified Skilled Worker Visa") took five
## lines beside the Japanese name and the turn counter. It is now one line across the screen a step smaller, with the Japanese accent and
## the turn counter on the row under it, and the whole name is the first line of the Details panel.
func test_a_long_stage_title_is_one_smaller_line_and_details_holds_the_full_name() -> void:
	var screen: Control = preload("res://scenes/battle/BattleScreen.tscn").instantiate()
	add_child_autofree(screen)
	await wait_frames(2)
	var title := screen.get_node("%StageName") as Label
	var long_name := "Committee on Government Administration: Specified Skilled Worker Visa"
	title.text = long_name
	screen._fit_stage_name()
	await wait_frames(2)
	assert_eq(title.text_overrun_behavior, TextServer.OVERRUN_TRIM_ELLIPSIS, "a long name is cut with an ellipsis")
	var scroll := TitleScroll.attach(title)
	assert_true(scroll.clip_contents, "a longer name scrolls inside its plate (2026-12-26)")
	assert_eq(title.autowrap_mode, TextServer.AUTOWRAP_OFF, "never wraps")
	title.remove_theme_font_size_override("font_size")
	var heading_size := title.get_theme_font_size("font_size")
	screen._fit_stage_name()
	assert_lt(title.get_theme_font_size("font_size"), heading_size, "a step smaller than a heading")
	assert_lt(title.get_combined_minimum_size().y, 1.6 * title.get_theme_font_size("font_size") * 1.6, "one line tall")
	assert_eq(title.get_parent(), screen.get_node("%StageNameJP").get_parent().get_parent(), "the title sits above the row of Japanese name and turn counter")
	assert_eq(screen.get_node("%TurnLabel").get_parent(), screen.get_node("%StageNameJP").get_parent(), "turn counter shares the row under it")


## A won room about another country shows that country's chip beside the organizations' (2026-12-26).
func test_a_won_topic_room_shows_the_country_it_moved() -> void:
	for level: Dictionary in DataDB.levels:
		for stage: Dictionary in BattleSetup.expand_level(level).get("stages", []):
			var moves := AlignmentBars.stage_effects(stage, "Support")
			if moves.is_empty():
				continue
			GameState.bar_rooms_counted.clear()
			GameState.bill_stance = {"bill_id": str(level.get("topic", "")), "lean": "Support"}
			assert_eq(OutcomePresenter.country_changes(stage), moves)
			GameState.bill_stance = {}
			return
	fail_test("no room moves a country")


## The result card and the Funds limit (2026-12-30): what the limit turned away is said, and the amounts are the ones that land.
func _won_body(yen: int, room: int) -> String:
	var kept: Dictionary = GameState.meta.duplicate()
	GameState.meta["Funds"] = RunMeta.funds_limit(GameState) - room
	var stage := TestFixtures.stage({"win_delta_yen": yen})
	var engine := BattleEngine.new()
	engine.setup(TestFixtures.battle_config({"stage": stage}))
	engine.state.outcome = "win"
	var body := _presenter.call("_body_for", engine, stage) as String
	GameState.meta = kept
	return body


func _over(yen: int) -> String:
	return Text.say("outcome.funds_over", {"yen_over": yen, "yen_limit": RunMeta.funds_limit(GameState)})


func test_funds_the_limit_turns_away_are_said() -> void:
	assert_string_contains(_won_body(30000, 0), _over(30000), "at the limit, none of it fits")
	var part := _won_body(30000, 10000)
	assert_string_contains(part, _over(20000), "close to the limit, only the part that did not fit is named")
	assert_string_contains(part, Phrase.meta_amount("Funds", 10000, true), "and the part that landed is still a reward")


func test_funds_that_fit_say_nothing_of_the_limit() -> void:
	assert_false(_won_body(30000, 30000).contains(Text.say("outcome.funds_over", {"yen_over": 0, "yen_limit": RunMeta.funds_limit(GameState)}).get_slice("円", 1)))


func test_the_card_names_the_pay_of_this_runs_difficulty() -> void:
	var before := GameState.difficulty
	for level: String in Difficulty.TIERS:
		GameState.difficulty = level
		var pay := Difficulty.payout(20000, DataDB.balance_base, level)
		assert_string_contains(_won_body(20000, 90000), Phrase.meta_amount("Funds", pay, true), level)
	GameState.difficulty = before


func test_frozen_funds_are_not_promised_or_called_over_the_limit() -> void:
	var meta: Dictionary = GameState.meta.duplicate()
	var standing: Dictionary = GameState.booster_standing.duplicate()
	GameState.meta["Party support"] = 0
	# What the party thinks also follows the organizations it cares about, for or against.
	for row: Dictionary in PartyOpinion.rows_for(DataDB.party_stakeholders, RunParties.own_party_id(GameState), RunParties.own_party_id(GameState)):
		GameState.booster_standing[str(row["booster_id"])] = 0 if float(row["weight"]) > 0.0 else 100
	assert_true(RunMeta.funds_frozen(GameState), "party support is low enough to freeze Funds")
	assert_false(_won_body(30000, 0).contains(Phrase.with_separators(30000)), "a frozen reward is neither paid nor turned away")
	GameState.meta = meta
	GameState.booster_standing = standing
