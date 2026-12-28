extends GutTest
## The new week's report (Cameron, 2026-12-28): party changes and dues in one block, organizations' drift in another, countries as icons.

const AUTO := preload("res://scripts/ui/NewWeekReportView.gd")


func before_each() -> void:
	GameState.start_new_run("PC02")


func after_all() -> void:
	GameState.start_new_run("PC01")


func _frame(result: Dictionary) -> Control:
	return autofree(AUTO.frame(result, {}, [], autofree(Button.new())))


func _marks(root: Node, row: String) -> Array:
	var out: Array = []
	for cell: Node in root.find_child(row, true, false).get_children():
		out.append([cell.get_meta("target_id"), (cell.get_node("Change") as Label).text])
	return out


func test_parties_that_moved_show_with_their_change_and_the_dues_line() -> void:
	var view := _frame({"dues": {"total": 0}, "parties": [{"id": "PT02", "change": 3, "now": 53}, {"id": "PT04", "change": -2, "now": 40}]})
	var card := view.find_child("WeekParties", true, false)
	assert_eq(_marks(card, "PartyIcons"), [["PT02", "+3"], ["PT04", "-2"]])
	var words := card.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_has(words, Text.say("newweek.party_heading"))
	assert_has(words, Text.say("dues.none_line"))


func test_an_organization_moved_twice_shows_once_with_the_sum() -> void:
	var view := _frame({"awareness_standing": [{"amount": -5, "ids": ["BO04", "BO05"], "line": "x"}, {"amount": -2, "ids": ["BO04"], "line": "y"}], "awareness": ["x", "y"]})
	assert_eq(_marks(view.find_child("WeekDrift", true, false), "StandingIcons"), [["BO04", "-7"], ["BO05", "-5"]])
	assert_null(view.find_child("WeekChanged", true, false), "nothing else changed, so no empty card")


func test_countries_are_icons_with_the_change_alone() -> void:
	var bars := RunBars.settle_week(GameState)
	for bar: Dictionary in bars:
		bar["visited"] = false
		bar["moment_change"] = 0
		bar["before"] = 50
		bar["after"] = 48
	var marks := _marks(_frame({"bars": bars}).find_child("WeekBarsElsewhere", true, false), "CountryIcons")
	assert_eq(marks.size(), bars.size())
	assert_eq(marks[0][1], "-2", "the change, as for parties and organizations")


func test_a_tapped_icon_says_its_name_and_where_it_stands() -> void:
	var cell: Control = autofree(OrgChip.clear("BO04", -5, 132.0, OfficeFrameStyles.look(), 31))
	add_child(cell)
	var chip := cell.get_child(0) as Button
	chip.pressed.emit()
	await wait_frames(2)
	var words := ""
	for label: Label in get_tree().root.find_children("*", "Label", true, false):
		words += label.text + "|"
	assert_string_contains(words, OrgChip.name_of("BO04") + "\n" + Text.say("chip.now_at", {"value": 31}))


func test_the_week_counts_party_changes_from_its_start() -> void:
	assert_eq(GameState.party_opinion_week, RunParties.opinions(GameState))
	assert_eq(RunParties.settle_week(GameState), [])
	for party: String in GameState.party_standing:
		GameState.party_standing[party] = 90
	assert_gt(RunParties.settle_week(GameState).size(), 0)
	assert_eq(RunParties.settle_week(GameState), [], "the next week starts from here")
