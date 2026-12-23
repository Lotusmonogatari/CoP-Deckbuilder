extends Node
## A card that rises when touched still does its job (review of P9, finding 4): with real mouse input on
## the real battle screen in every style, a TAP on a card in the overlapped hand still opens the zoom, and
## a DRAG up still plays the card (the hand shrinks and the card's energy is spent). The card also rises
## while held and settles after the finger lifts.
##
##     xvfb-run .tools/godot --path . tests/interaction/hand_input_test.tscn

const BATTLE := "res://scenes/battle/BattleScreen.tscn"

var _failures: PackedStringArray = []


func _ready() -> void:
	if name != "Runner":
		var runner := Node.new()
		runner.name = "Runner"
		runner.set_script(get_script())
		get_tree().root.add_child.call_deferred(runner)
		return
	_run.call_deferred()


func _run() -> void:
	for style: String in UiStyles.ALL:
		await _one(style)
	if _failures.is_empty():
		print("HAND INPUT TEST: PASS")
		get_tree().quit(0)
	else:
		print("HAND INPUT TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)


func _playable(screen: Control) -> CardView:
	var hand: Control = screen.get_node("%HandRow")
	for child in hand.get_children():
		if child is CardView and not (child as CardView).disabled \
				and screen.engine.discard_required((child as CardView).card) == 0 \
				and (child as Control).get_global_rect().get_center().x < 1000:
			return child
	return null


func _one(style: String) -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC02")
	GameState.awaiting_new_game = false
	var package := UiStyles.package_for(style, DataDB.cosmetic_packages)
	if not package.is_empty():
		GameState.owned_cosmetic_packages.append(str(package["package_id"]))
		RunPurchases.equip_cosmetic(GameState, CosmeticPieces.UI_STYLE, str(package["package_id"]))
	UiStyle.forget()
	Layout.apply_ui_style()
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV04"))))
	get_tree().change_scene_to_file(BATTLE)
	await get_tree().process_frame
	await get_tree().create_timer(1.2).timeout
	var screen := get_tree().current_scene
	(screen.get("_banner") as CueBanner).set_suppressed(true)
	var zoom: Control = screen.get_node("%CardZoom")

	# A tap opens the zoom (in a question room the first tap previews, the second opens).
	var card := _playable(screen)
	if card == null:
		_failures.append("%s: no playable card on screen" % style)
		return
	var resting_y := card.get_global_rect().position.y
	await _tap(HandPoint.center(card))
	if not zoom.visible and card.selected:
		await _tap(HandPoint.center(card))
	if not zoom.visible:
		_failures.append("%s: a tap on a raised card did not open the zoom" % style)
	else:
		zoom.hide()
	await get_tree().process_frame
	await get_tree().create_timer(0.2).timeout
	card = _playable(screen)
	if card != null and absf(card.get_global_rect().position.y - resting_y) > 2.0:
		_failures.append("%s: the card did not settle after the tap" % style)

	# The held card follows the finger from the moment the lift begins: no jump as the drag takes over from
	# the press (it used to leap by the lift distance).
	card = _playable(screen)
	if card == null:
		return
	var from := HandPoint.center(card)
	Input.parse_input_event(_event(true, from))
	await get_tree().process_frame
	var before_y := card.global_position.y
	var transform := get_viewport().get_screen_transform()
	for up in [CardView.LIFT_START * 0.5, CardView.LIFT_START + 12.0]:
		var motion := InputEventMouseMotion.new()
		motion.position = transform * (from + Vector2(0, -up))
		motion.global_position = motion.position
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(motion)
		await get_tree().process_frame
	await get_tree().process_frame
	var jump := absf(card.global_position.y - before_y)
	if jump > 20.0:
		_failures.append("%s: the card jumped %.0f px as the drag began" % [style, jump])
	Input.parse_input_event(_event(false, from + Vector2(0, -(CardView.LIFT_START + 12.0))))
	await get_tree().create_timer(0.3).timeout

	# The party-colour halo (P9): none before the drag is halfway to a play, some after, none after letting go.
	card = _playable(screen)
	if card == null:
		return
	from = HandPoint.center(card)
	var need := card.pull_to_play()
	await _drag(from, from + Vector2(0, -(CardView.LIFT_START + need * 0.4)), 8, func() -> void:
		if card.halo_strength() > 0.0:
			_failures.append("%s: the halo shows before the drag is halfway" % style))
	await _drag(from, from + Vector2(0, -(CardView.LIFT_START + need * 0.8)), 10, func() -> void:
		var strength := card.halo_strength()
		if strength < CardView.HALO_MIN_ALPHA or strength >= 1.0:
			_failures.append("%s: the halo should be partway at 80%% of the pull (got %s)" % [style, strength]))
	await get_tree().create_timer(0.3).timeout
	if card.halo_strength() > 0.0:
		_failures.append("%s: the halo stays after letting go" % style)

	# Short of the bottom of the battle bar, letting go plays nothing.
	card = _playable(screen)
	if card == null:
		return
	var held_short: int = screen.engine.state.hand.size()
	from = HandPoint.center(card)
	need = card.pull_to_play()
	await _drag(from, from + Vector2(0, -(CardView.LIFT_START + need * 0.9)))
	await get_tree().create_timer(0.3).timeout
	if screen.engine.state.hand.size() != held_short:
		_failures.append("%s: a drag that left the card's middle below the bottom of the battle bar played it" % style)

	# A drag that takes the card's middle up to the bottom of the battle bar plays it (Cameron, 2026-11-19: the
	# card plays roughly where it crosses the bottom of the bar).
	await get_tree().create_timer(0.5).timeout   # the hand has stopped moving (a card still settling under load is aimed at the wrong place)
	card = _playable(screen)
	if card == null:
		return
	var held: int = screen.engine.state.hand.size()
	var energy: int = screen.engine.state.energy
	var start := HandPoint.center(card)
	need = card.pull_to_play()
	var guard := screen.get_node("%GuardLabel") as Control
	var gaffes := screen.get_node("%GaffeLabel") as Control
	var line: float = (screen.get("_support_bar") as SupportBar).bottom_y()
	_expect_line(card, line, style)
	await _drag(start, start + Vector2(0, -(CardView.LIFT_START + need + 20.0)), 12, func() -> void:
		# Mid-drag, the held card stays on top of its neighbours (it dropped beneath them once the drag began).
		for other in card.get_parent().get_children():
			if other is CardView and other != card and (other as CardView).z_index >= card.z_index:
				_failures.append("%s: a neighbouring card is drawn over the held card" % style)
				break
		# The card has followed the finger up until its middle is past the bottom of the battle bar.
		var middle := card.get_global_rect().get_center().y
		if middle > line + 4.0:
			_failures.append("%s: the card's middle is at %.0f, still below the bottom of the battle bar (%.0f)" % [style, middle, line])
		# The Guard and Gaffes boxes stay under the held card (Cameron, 2026-11-19): ordinary drawing order, the card above.
		for counter: Control in [guard, gaffes]:
			if not counter.z_as_relative or counter.z_index >= card.z_index:
				_failures.append("%s: the %s box is not under the held card" % [style, counter.name])
				break)
	# The play follows the drop after a short animation; a loaded machine needs longer than 0.4 s, so it is polled for up to six seconds.
	for _poll in 60:
		await get_tree().create_timer(0.1).timeout
		if screen.engine.state.hand.size() < held or screen.engine.state.energy < energy:
			break
	if screen.engine.state.hand.size() >= held and screen.engine.state.energy >= energy:
		_failures.append("%s: a drag up did not play the card" % style)
	# The boxes are ordinary after the drop too (they dim with the screen when a stage ends).
	for counter: Control in [guard, gaffes]:
		if not counter.z_as_relative or counter.z_index != 0:
			_failures.append("%s: the %s box is drawn above everything" % [style, counter.name])


## The pull is measured from the card's own middle to the bar's bottom line, and is never under the old minimum.
func _expect_line(card: CardView, line: float, style: String) -> void:
	var expected := maxf(CardView.PLAY_LIFT, card.get_global_rect().get_center().y - line)
	if absf(card.pull_to_play() - expected) > 1.0:
		_failures.append("%s: the pull is %.0f, the card's middle to the bar's bottom is %.0f" % [style, card.pull_to_play(), expected])


func _event(pressed: bool, at: Vector2) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.position = get_viewport().get_screen_transform() * at
	e.global_position = e.position
	return e


func _tap(at: Vector2) -> void:
	Input.parse_input_event(_event(true, at))
	await get_tree().process_frame
	Input.parse_input_event(_event(false, at))
	await get_tree().process_frame
	await get_tree().create_timer(0.15).timeout


func _drag(from: Vector2, to: Vector2, steps: int = 12, before_release: Callable = Callable()) -> void:
	var transform := get_viewport().get_screen_transform()
	Input.parse_input_event(_event(true, from))
	await get_tree().process_frame
	for step in range(1, steps + 1):
		var motion := InputEventMouseMotion.new()
		motion.position = transform * from.lerp(to, float(step) / steps)
		motion.global_position = motion.position
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(motion)
		await get_tree().process_frame
	await get_tree().process_frame
	if before_release.is_valid():
		before_release.call()
	Input.parse_input_event(_event(false, to))
	await get_tree().process_frame
	await get_tree().process_frame
