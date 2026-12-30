class_name AmendmentDriver
extends Node
## Walks the Amendment Debate (2026-12-23) with real data and real clicks: the offer before a floor debate, tabling it, the debate, a
## carried amendment's vote, a failed one, declining, and an offer that cannot be taken up because the week is full.
##
## Set AMENDMENT_SHOTS to a folder to keep a picture of each step.

const TRANSITION := "StageTransitionScreen"
const BATTLE := "BattleScreen"
const VOTE := "FloorVoteScreen"

var _failures: PackedStringArray = []
var _level_id := ""
var _bill: Dictionary = {}


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	for level: Dictionary in DataDB.levels:
		var bill := DataDB.get_floor_vote(str(level.get("level_id", "")))
		if Amendment.is_written(bill):
			_level_id = str(level["level_id"])
			_bill = bill
			break
	if _level_id.is_empty():
		print("AMENDMENT TEST: SKIP (no bill has an amendment written)")
		get_tree().quit(0)
		return
	await _check_carried()
	await _check_failed()
	await _check_declined()
	await _check_full_week()
	for line: String in _failures:
		print("  X " + line)
	print("AMENDMENT TEST: %s" % ("PASS" if _failures.is_empty() else "FAIL"))
	get_tree().quit(0 if _failures.is_empty() else 1)


func _check_carried() -> void:
	if not await _open_offer(false, false):
		return
	var screen := get_tree().current_scene
	var card := screen.find_child("AmendmentCard", true, false) as Control
	var shown := (screen.find_child("AmendmentShifts", true, false) as Control).get_children().map(func(chip: Node) -> String: return str(chip.get_meta("target_id")))
	for party_id: String in RunAmendment.reaction(GameState)["parties"]:
		_expect(shown.has(party_id), "the card does not say how %s reacts" % party_id)
	var table := screen.find_child("TableAmendment", true, false) as Button
	_expect(card.get_global_rect().end.y <= table.get_global_rect().position.y, "the card covers the buttons")
	_expect(card.get_global_rect().position.y > get_viewport().get_visible_rect().size.y * 0.5, "the card climbs over the characters")
	_expect(screen._banner != null, "nobody presents the offer")
	_expect(not JSON.stringify(screen._speakers).contains("<null>"), "a blank cell is spoken aloud")
	await _shot("1_offer_spoken")
	await _quiet(screen)
	await _shot("2_offer_card")
	await _click(table)
	if not await _reach(TRANSITION, "tabling it should play the debate's own transition"):
		return
	_expect(RunAmendment.is_debate(GameState.level_runner.current_stage()), "the debate is not the next stage")
	await _click(get_tree().current_scene.get_node("%ContinueButton"))
	if not await _reach(BATTLE, "the debate did not open"):
		return
	await _settle(1.5)
	await _shot("3_debate")
	await _finish("win")
	await _shot("4_carried")
	_expect(_outcome_text().contains(Text.say("amendment.carried")), "the result does not say the amendment carried")
	await _click(get_tree().current_scene.get_node("%OutcomeClose"))
	await _through_transition()
	if not await _reach(VOTE, "a carried amendment should lead to the vote"):
		return
	await _settle(1.0)
	var banner := get_tree().current_scene.find_child("AmendedBanner", true, false)
	_expect(banner != null, "the vote does not say the bill is amended")
	var floor_card: Control = get_tree().current_scene.get_node("Safe/Column/ScrollArea")
	for party: Control in get_tree().current_scene.get_node("%PartyRow").get_children():
		_expect(party.get_global_rect().end.y <= floor_card.get_global_rect().position.y, "%s's line runs under the bill card" % party.name)
	await _shot("5_amended_vote")
	RunLevel.end_level(GameState)


func _check_failed() -> void:
	if not await _open_offer():
		return
	await _click(get_tree().current_scene.find_child("TableAmendment", true, false))
	await _reach(TRANSITION, "no transition into the debate")
	await _click(get_tree().current_scene.get_node("%ContinueButton"))
	if not await _reach(BATTLE, "the debate did not open"):
		return
	await _finish("loss")
	await _shot("6_failed")
	_expect(_outcome_text().contains(Text.say("amendment.failed")), "the result does not say the amendment failed")
	await _click(get_tree().current_scene.get_node("%OutcomeClose"))
	await _through_transition()
	await _reach(BATTLE, "a failed amendment should lead to the floor debate")
	_expect(Amendment.is_floor_debate(GameState.level_runner.current_stage(), _bill), "the floor debate is not next")
	RunLevel.end_level(GameState)


func _check_declined() -> void:
	if not await _open_offer():
		return
	await _click(get_tree().current_scene.get_node("%ContinueButton"))
	await _through_transition()
	await _reach(BATTLE, "declining should lead to the floor debate")
	_expect(Amendment.is_floor_debate(GameState.level_runner.current_stage(), _bill), "declining did not go to the floor debate")
	RunLevel.end_level(GameState)


func _check_full_week() -> void:
	if not await _open_offer(true):
		return
	var screen := get_tree().current_scene
	_expect((screen.find_child("TableAmendment", true, false) as Button).disabled, "it can be tabled with no hours left")
	_expect(screen.find_child("AmendmentRefusal", true, false) != null, "the greyed button does not say why")
	await _quiet(screen)
	await _shot("7_no_hours")
	RunLevel.end_level(GameState)


## A fresh run at the door of the floor debate, with the offer on screen.
func _open_offer(full_week: bool = false, wait_for_quiet: bool = true) -> bool:
	GameState.start_new_run("PC01")
	var assistant := DataDB.staff_role_for(DataDB.JOB_BRIEFS)
	for person: Dictionary in DataDB.staff:
		if str(person.get("role", "")) == assistant:
			GameState.staff_hired[assistant] = {"staff_id": str(person["staff_id"]), "tier": 0}
	var runner := LevelRunner.new(BattleSetup.expand_level(DataDB.get_level(_level_id)))
	RunLevel.begin_level(GameState, runner)
	RunStance.set_bill_lean(GameState, str(_bill["bill_id"]), BillStance.SUPPORT)
	while not Amendment.is_floor_debate(runner.current_stage(), _bill):
		runner.skip_current()
	if full_week:
		GameState.calendar = WeekCalendar.advance(GameState.calendar, RunCalendar.work_hours_left(GameState), RunCalendar.calendar_config(GameState))
	StageRouting.go_to_next_stage(get_tree(), "res://nothing.tscn")
	await _settle(0.8)
	var ready := await UiWait.until(get_tree(), func() -> bool:
		var scene := get_tree().current_scene
		return scene != null and scene.find_child("AmendmentCard", true, false) != null)
	_expect(ready, "the offer did not open")
	if ready and wait_for_quiet:
		await _quiet(get_tree().current_scene)   # a cue takes the first tap while it speaks
	return ready


## Ends the battle on screen as won or lost.
func _finish(outcome: String) -> void:
	var screen := get_tree().current_scene
	if outcome == "loss":
		screen.engine.forfeit()
	else:
		screen.engine.state.outcome = outcome
	screen._refresh()
	await _settle(0.8)


func _outcome_text() -> String:
	return (get_tree().current_scene.get_node("%OutcomeReason") as Label).text


## Clicks past the ordinary transition when one plays. The offer is made on the same screen, so its card has to be gone first.
func _through_transition() -> void:
	await UiWait.until(get_tree(), func() -> bool:
		var scene := get_tree().current_scene
		return scene != null and scene.find_child("AmendmentCard", true, false) == null)
	await _settle(0.8)
	if get_tree().current_scene != null and get_tree().current_scene.name == TRANSITION:
		await _click(get_tree().current_scene.get_node("%ContinueButton"))


func _reach(scene_name: String, otherwise: String) -> bool:
	var arrived := await UiWait.until(get_tree(), func() -> bool:
		var scene := get_tree().current_scene
		return scene != null and scene.name == scene_name and scene.find_child("AmendmentCard", true, false) == null)
	_expect(arrived, otherwise)
	await _settle(0.6)
	return arrived


## Waits for the presenter's cue to finish. A line of 140 characters or more is held for as long as it takes to read (about 13 seconds for
## the longest offer; CueBanner, 2026-12-29), so the wait is longer than that.
func _quiet(screen: Node) -> void:
	await UiWait.until(get_tree(), func() -> bool: return screen._banner == null or not screen._banner.visible, 25.0)
	await _settle(0.3)


func _settle(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _expect(fact: bool, otherwise: String) -> void:
	if not fact:
		_failures.append(otherwise)


func _click(control: Control) -> void:
	await UiWait.settled(get_tree(), control)
	var where: Vector2 = get_viewport().get_screen_transform() * control.get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = where
		event.global_position = where
		Input.parse_input_event(event)
		await get_tree().process_frame
	await get_tree().process_frame


func _shot(step: String) -> void:
	var folder := OS.get_environment("AMENDMENT_SHOTS")
	if folder.is_empty():
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [folder, step])
