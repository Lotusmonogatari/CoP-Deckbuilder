extends GutTest
## Every yen amount the player reads has its commas (2026-12-30, Cameron): in the workbook's own text, and in the numbers the game fills in.

const AMOUNT := 1234567
const SHOWN := "1,234,567円"


func test_every_sentence_writes_its_yen_with_commas() -> void:
	var slot := RegEx.create_from_string("\\{(\\w+)\\}円")
	var checked := 0
	for key: String in DataDB.strings:
		var text := str(DataDB.strings[key])
		for found: RegExMatch in slot.search_all(text):
			var words := Text.phrase().fill_text(text, {found.get_string(1): AMOUNT})
			assert_string_contains(words, SHOWN)
			checked += 1
	assert_gt(checked, 0, "some sentences name an amount of yen")


func test_no_written_text_has_a_bare_yen_amount() -> void:
	var bare := RegEx.create_from_string("(^|[^0-9,.])[0-9]{4,}\\s*(円|yen\\b)")
	for name: String in DirAccess.get_files_at("res://data"):
		if not name.ends_with(".json"):
			continue
		var file := "res://data/" + name
		var text := FileAccess.get_file_as_string(file)
		for found: RegExMatch in bare.search_all(text):
			var near := text.substr(maxi(0, found.get_start() - 60), 110)
			assert_true(near.contains("\"note") or name == "law_effects.json", "%s: ...%s..." % [name, near])   # its one hit is a note no player sees


func test_a_staff_task_pays_yen() -> void:
	assert_eq(StaffAssignmentsView.effects_text([{"name": "Funds", "amount": 4000}]), Text.say("assign.effect_generic", {"name": "Funds", "amount": "+4,000円"}))
	assert_eq(StaffAssignmentsView.effects_text([{"name": "Funds", "amount": -5000}]), Text.say("assign.effect_generic", {"name": "Funds", "amount": "-5,000円"}))
	assert_eq(StaffAssignmentsView.effects_text([{"name": "Reputation", "amount": 2}]), Text.say("assign.effect_generic", {"name": "Reputation", "amount": "+2"}))
