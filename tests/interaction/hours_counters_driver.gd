class_name HoursCountersDriver
extends Node
## The Office's hour counters move together (tester reports, 2026-11-28): the calendar square's "N Work Hours" (today), the docket's "N hours
## left this week" and the Step out buttons all read the same clock. Spending hours anywhere (a venue activity, the paperwork, an item, a
## purchase) ends in the Office's _refresh_resources, which used to leave the square and the docket on the old number.

var _failures: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	GameState.calendar = {"week": 2, "phase": "work", "hours": 12}   # Tuesday, 4 hours left today, 28 left this week
	GameState.office_location = Offices.CAPITOL
	get_tree().change_scene_to_file("res://scenes/office_hours/OfficeScreen.tscn")
	await get_tree().process_frame
	await get_tree().create_timer(0.8).timeout
	var office := get_tree().current_scene
	_expect(_text(office, "CalendarHours") == _work(4), "the square starts at 4 work hours (%s)" % _text(office, "CalendarHours"))
	_expect(_text(office, "DocketHours") == Text.say("office.docket_hours", {"count": 28}), "the docket starts at 28 hours left (%s)" % _text(office, "DocketHours"))

	GameState.spend_hours(1)   # what a venue activity or the paperwork does
	office._refresh_resources()   # what they all call afterwards
	_expect(_text(office, "CalendarHours") == _work(3), "one hour later the square says 3 (%s)" % _text(office, "CalendarHours"))
	_expect(_text(office, "DocketHours") == Text.say("office.docket_hours", {"count": 27}), "and the docket 27 (%s)" % _text(office, "DocketHours"))

	GameState.spend_hours(2)
	office._refresh_resources()
	_expect(_text(office, "CalendarHours") == _work(1), "three hours later: 1 (%s)" % _text(office, "CalendarHours"))

	GameState.calendar = {"week": 2, "phase": "weekend", "hours": 7}   # the last weekend hour
	office._refresh_resources()
	_expect(_text(office, "CalendarHours") == Text.say("calendar.hours_weekend", {"hours": 1, "count": 1}), "the weekend square says 1 (%s)" % _text(office, "CalendarHours"))
	_expect(_text(office, "DocketHours") == Text.say("office.docket_hours_weekend", {"count": 1}), "and the docket says so in the weekend's words (%s)" % _text(office, "DocketHours"))
	_finish()


func _work(hours: int) -> String:
	return Text.say("calendar.hours_work", {"hours": hours, "count": hours})


func _text(office: Node, label_name: String) -> String:
	var label := office.find_child(label_name, true, false) as Label
	return label.text if label != null else "(missing)"


func _expect(ok: bool, what: String) -> void:
	print(("  ok  " if ok else "  X   ") + what)
	if not ok:
		_failures.append(what)


func _finish() -> void:
	SaveManager.delete_save()
	print("")
	if _failures.is_empty():
		print("HOURS COUNTERS TEST: PASS")
		get_tree().quit(0)
	else:
		print("HOURS COUNTERS TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)
