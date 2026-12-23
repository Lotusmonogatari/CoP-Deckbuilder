class_name AccusationCardDriver
extends Node
## A Rumor! reaches the player as a card (P21 phase D, 2026-11-29, Cameron): who says it, what it costs, every answer with its price. A real tap on
## "Answer it with credibility" clears it and spends the credibility; letting a Rumor! stand takes its penalty, leaves it open on the Events screen, and
## a tap there puts it back on a card.

var _failures: PackedStringArray = []
var _saved := {}


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	OS.unset_environment("COP_NO_ACCUSATION_CARD")
	_saved = {"accusers": DataDB.accusers, "claims": DataDB.claims, "outlets": DataDB.outlets}
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	GameState.calendar = {"week": 2, "phase": "work", "hours": 0}
	GameState.office_location = Offices.CAPITOL
	DataDB.accusers = [{"accuser_id": "AC01", "accuser": "Rep A", "title": "Chair", "group": "Fisheries Cooperative", "tracked_org": "BO07"}]
	DataDB.claims = [{"claim_id": "R01", "kind": "Rumor!", "claim_en": "{accuser_full} says {player} slipped.", "fits": ["any"], "target": "Player",
		"source": "Blunder!"}]
	DataDB.outlets = [{"outlet_id": "PR01", "outlet": "The Daily", "reach": "National", "lodges": "Both"}]
	for booster: Dictionary in DataDB.boosters:
		GameState.booster_standing[str(booster["booster_id"])] = 60
	GameState.booster_standing["BO07"] = 10
	GameState.suit_plays = {"2": {"Divisive": 20, "Appeal": 20, "Earnest": 20, "Emotional": 20, "Data Driven": 20}}
	GameState.accusations_pending = [{"kind": "rumor", "target": "player", "source": "blunder", "day": RunCampaign.campaign_today(GameState)}]
	get_tree().change_scene_to_file("res://scenes/office_hours/OfficeScreen.tscn")
	await get_tree().process_frame
	await get_tree().create_timer(0.9).timeout
	var office := get_tree().current_scene
	var panel := office.get("_accusation_panel") as Overlay
	_expect(panel != null and panel.visible, "the Rumor! card is up when the Office opens")
	var credibility := office.find_child("Accusation_credibility", true, false) as Button
	_expect(credibility != null and not credibility.disabled, "the credibility answer is a real button with its price")
	_expect(office.find_child("Accusation_stand", true, false) != null, "and Let it stand is there")
	_expect(_card_text(panel).contains(Text.say("accusation.accuser_full", {"accuser": "Rep A", "accuser_title": "Chair", "group": "Fisheries Cooperative"})), "the card says who is accusing")
	_expect(_card_text(panel).contains("The Daily"), "and in which paper")

	# First, let it stand: the penalty lands and the Rumor! stays open.
	var reputation := int(GameState.meta["Reputation"])
	await _click(office.find_child("Accusation_stand", true, false))
	await get_tree().create_timer(0.5).timeout
	_expect(GameState.accusations_open.size() == 1, "a Rumor! let stand stays open")
	_expect(int(GameState.meta["Reputation"]) < reputation or reputation == 0, "its penalty landed")
	await _click(office.get("_accusation_panel").find_child("Confirm", true, false))
	await get_tree().create_timer(0.8).timeout
	_expect(not panel.visible, "the card closes after the result is read")

	# Then answer it from the Events screen.
	office.call("_show_events_list")
	await get_tree().create_timer(0.6).timeout
	var open_button := office.find_child("OpenRumorButton", true, false)
	_expect(open_button != null, "the open Rumor! is on the Events screen")
	await _click(open_button)
	await get_tree().create_timer(0.6).timeout
	_expect(panel.visible and RunAccusations.accusation_view(GameState).get("reopened", false), "a tap puts it back on a card")
	var before := RunCapital.credibility_now(GameState)
	await _click(office.find_child("Accusation_credibility", true, false))
	await get_tree().create_timer(0.5).timeout
	_expect(RunCapital.credibility_now(GameState) < before, "answering spent credibility")
	_expect(GameState.accusations_open.is_empty(), "and the Rumor! no longer grows")
	_finish()


func _card_text(root: Node) -> String:
	var out := ""
	for label in root.find_children("*", "Label", true, false):
		out += (label as Label).text + "\n"
	return out


func _click(control: Variant) -> void:
	if not (control is Control):
		_failures.append("a control this test needed does not exist")
		return
	await get_tree().process_frame
	await UiWait.settled(get_tree(), control)   # let the target come to rest before pressing it (UiWait, 2026-12-06)
	var where: Vector2 = get_viewport().get_screen_transform() * (control as Control).get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = where
		event.global_position = where
		Input.parse_input_event(event)
		await get_tree().process_frame
	await get_tree().create_timer(0.1).timeout


func _expect(ok: bool, what: String) -> void:
	print(("  ok  " if ok else "  X   ") + what)
	if not ok:
		_failures.append(what)


func _finish() -> void:
	OS.set_environment("COP_NO_ACCUSATION_CARD", "1")
	DataDB.accusers = _saved["accusers"]
	DataDB.claims = _saved["claims"]
	DataDB.outlets = _saved["outlets"]
	SaveManager.delete_save()
	print("")
	if _failures.is_empty():
		print("ACCUSATION CARD TEST: PASS")
		get_tree().quit(0)
	else:
		print("ACCUSATION CARD TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)
