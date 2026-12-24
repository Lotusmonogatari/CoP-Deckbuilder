class_name BarExtremesDriver
extends Node
## A bar at its extreme, with real clicks (2026-12-24): the folder opens by itself, taking it up opens the levels, the country's page says what
## waits, the vote on the bill says what it does before and after, the new week's report shows the donor group, and once the bar is back in the
## middle the emergency motion goes from the announcement to the vote. The country is made up (BarExtremeCountry).

const OFFICE_SCENE := "res://scenes/office_hours/OfficeScreen.tscn"

var _failures: PackedStringArray = []
## Set to a folder to save a picture of every step (never in the gate).
var pictures := OS.get_environment("COP_PICTURES")
var _pictures := 0


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
	GameState.awaiting_new_game = false
	GameState.office_location = Offices.CAPITOL
	BarExtremeCountry.keep()
	var made := BarExtremeCountry.build()
	var bar: String = made["bar"]
	var row: Dictionary = DataDB.bar_extremes[0]
	GameState.dated_events_done = Array(DataDB.events.map(func(e: Dictionary) -> String: return str(e["event_id"])), TYPE_STRING, "", null)
	var edge := int(RunExtremes.band_of(row)["max"])
	OS.unset_environment("COP_NO_RANDOM_EVENTS")

	RunBars.move(GameState, bar, edge + 2 - RunBars.value_of(GameState, bar), RunBars.WHY_TOPIC)
	var office := await _open_office()
	await _page(office, bar)
	_expect(_texts(office).contains(Text.say("bars.near_extreme", {"band": str(row["band"]), "count": 2})), "the page warns that the extreme is near")
	RunBars.move(GameState, bar, -2, RunBars.WHY_TOPIC)
	office = await _open_office()
	await _click(_visible(office, "EventChoice_A"), "the folder's first answer")
	_expect(RunExtremes.is_taken(GameState, row), "taking it up opens the levels")
	await _picture()
	await _click(_visible(office, "EventContinueButton"), "Continue")
	await _page(office, bar)
	_expect(_visible(office, "BarExtremes") != null, "the page lists the extremes")

	var vote := await _open_vote(str(made["bill"]))
	_expect(_texts(vote).contains(str(row["donor_group"])), "the vote screen names the donor group before the vote")
	await _click(vote.get_node("%VoteYes"), "Aye")
	await UiWait.pause(get_tree(), 0.8)
	await _picture()
	_expect(_texts(vote).contains(Text.say("extreme.drift_stopped", {"bar": RunExtremes.bar_name(row)})), "the result says what the vote did")
	GameState.level_runner = null

	RunBars.move(GameState, bar, 40 - RunBars.value_of(GameState, bar), RunBars.WHY_TOPIC)
	office = await _open_office()
	await _page(office, bar)
	_expect(_texts(office).contains(Text.say("bars.no_drift")), "the page says that the bar no longer drifts")
	var report := NewWeekReportView.frame({"bars": RunBars.settle_week(GameState)}, {}, [], Button.new())
	_expect(report.find_child("WeekDonors", true, false) != null, "the new week's report shows the donor group")
	report.free()

	RunBars.move(GameState, bar, 50 - RunBars.value_of(GameState, bar), RunBars.WHY_TOPIC)
	office = await _open_office()
	await _click(_visible(office, "EventChoice_A"), "the announcement")
	await _click(_visible(office, "EventContinueButton"), "Continue")
	_expect(GameState.decision_log.has("DS_T3"), "the motion is tabled")
	vote = await _open_vote(BarExtremeCountry.MOTION)
	await _click(vote.get_node("%VoteNo"), "Nay")
	await UiWait.pause(get_tree(), 0.8)
	await _picture()
	_expect(not BarExtremes.in_force(row, GameState.statute_book), "the motion carries against the player's Nay")
	_expect(_texts(vote).contains(Text.say("extreme.overturned", {"bill": RunExtremes.bill_name(row), "bar": RunExtremes.bar_name(row)})), "and the result says so")
	OS.set_environment("COP_NO_RANDOM_EVENTS", "1")
	SaveManager.delete_save()
	print("")
	print("BAR EXTREMES TEST: PASS" if _failures.is_empty() else "  FAILED: " + "\n  FAILED: ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)


func _open_office() -> Node:
	get_tree().change_scene_to_file(OFFICE_SCENE)
	await get_tree().process_frame
	await UiWait.pause(get_tree(), 0.9)
	return get_tree().current_scene


func _page(office: Node, bar: String) -> void:
	office.call("_show_reputation", "overview")
	await UiWait.pause(get_tree(), 0.4)
	office.call("_show_international", bar)
	await UiWait.pause(get_tree(), 0.6)
	var extremes := _visible(office, "BarExtremes")
	var parent: Node = extremes.get_parent() if extremes != null else null
	while parent != null:
		if parent is ScrollContainer:
			(parent as ScrollContainer).ensure_control_visible(extremes)
		parent = parent.get_parent()
	await UiWait.pause(get_tree(), 0.2)
	await _picture()


func _open_vote(bill_id: String) -> Node:
	DataDB.register_runtime_level(DecisionScenes.ad_hoc_level("vote", bill_id, "Vote", "Capitol"))
	var runner := LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("DSL_vote_" + bill_id)))
	RunLevel.begin_level(GameState, runner)
	get_tree().change_scene_to_file(StageRouting.scene_for(runner.current_stage()))
	await get_tree().process_frame
	await UiWait.pause(get_tree(), 0.9)
	await _picture()
	return get_tree().current_scene


func _picture() -> void:
	if pictures.is_empty():
		return
	_pictures += 1
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%02d.png" % [pictures, _pictures])


func _texts(node: Node) -> String:
	var out := ""
	for child: Node in node.find_children("*", "Label", true, false):
		out += (child as Label).text + "\n"
	return out


## The last visible control of this name: a page that replaced another may still be going away.
func _visible(root: Node, node_name: String) -> Control:
	var found: Control = null
	for node: Node in root.find_children(node_name, "Control", true, false):
		if (node as Control).is_visible_in_tree() and not node.is_queued_for_deletion():
			found = node
	return found


func _click(target: Control, what: String) -> void:
	if target == null:
		_expect(false, "could not find " + what)
		return
	await UiWait.settled(get_tree(), target)
	var at: Vector2 = get_viewport().get_screen_transform() * target.get_global_rect().get_center()
	for down: bool in [true, false]:
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = down
		press.position = at
		press.global_position = at
		Input.parse_input_event(press)
		await get_tree().process_frame
	await UiWait.pause(get_tree(), 0.6)


func _expect(ok: bool, what: String) -> void:
	print(("  ok  " if ok else "  X   ") + what)
	if not ok:
		_failures.append(what)
