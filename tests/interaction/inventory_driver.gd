class_name InventoryDriver
extends Node
## Walks the inventory with real clicks (design/proposals/inventory.md):
##
##   Office → Marketplace → buy two Coffees (Supplies moved in here, 2026-09-28)
##   Office → Marketplace → Coffee → Use    (queued for the next stage)
##   Office → Marketplace → Host National Booster Dinner → Use → pick a booster
##                                                     (lands on that one only)
##   Start a level → the first stage starts with +1 energy per turn
##   Battle → Inventory → Coffee → Use     (lands now, +1 energy)
##
## Every press goes through the input system, the same as loop_driver.gd, so
## a button that is hidden, off-screen or under another panel fails here the
## way it would fail a player. Lives outside the current scene for the same
## reason loop_driver.gd does: it has to survive the scene change into battle.

const OFFICE_SCENE := "res://scenes/office_hours/OfficeScreen.tscn"
const COFFEE := "SH04"
const DINNER := "SH19"   # Player Choice, "TIER:National +2"

var _failures: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.xp = 10000
	GameState.meta["Funds"] = 900000
	GameState.inventory = {}
	GameState.pending_stage_bonuses = {}

	get_tree().change_scene_to_file(OFFICE_SCENE)
	await get_tree().process_frame
	await _wait(0.6)

	await _walk()

	print("")
	if _failures.is_empty():
		print("INVENTORY TEST: PASS")
		get_tree().quit(0)
	else:
		print("INVENTORY TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)


func _walk() -> void:
	var office := get_tree().current_scene

	# --- Marketplace: buy two Coffees (Supplies moved in here, 2026-09-28) ---
	await _click(office.find_child("InventoryButton", true, false) as Control)
	var supplies := office.get_node("InventoryPanel") as InventoryPanel
	if not supplies.visible:
		_failures.append("the Marketplace button did not open")
		return
	for _i in 2:
		var buy := supplies.find_child("Supply_" + COFFEE, true, false)
		if buy == null:
			_failures.append("the Marketplace does not list Coffee for sale")
			return
		var buy_button := buy.find_child("Buy", true, false) as Button
		await _click(buy_button)
	if RunInventory.item_count(GameState, COFFEE) != 2:
		_failures.append("two Buy presses left %d Coffees, not 2" % RunInventory.item_count(GameState, COFFEE))
		return
	print("  bought two Coffees in the Marketplace")

	# A long list is dragged, not hunted through: a drag that starts on a Buy
	# button scrolls the shop and buys nothing.
	# The Marketplace's list scrolls inside the Office frame (P13, 2026-11-20), not the panel's own scroll area.
	var scroll := supplies.find_child("FrameScroll", true, false) as ScrollContainer
	if scroll == null:
		scroll = supplies.get_node("Margin/Scroll") as ScrollContainer
	var funds_before := int(GameState.meta.get("Funds", 0))
	scroll.scroll_vertical = 0
	await get_tree().process_frame
	# A Buy button that is on screen (taller buttons push Coffee further down
	# than the first screenful, 2026-11-06): the first one inside the list's own
	# visible area.
	var start := scroll.get_global_rect().get_center()
	for candidate: Node in supplies.find_children("Buy", "Button", true, false):
		var spot := (candidate as Control).get_global_rect().get_center()
		if (candidate as Control).is_visible_in_tree() and scroll.get_global_rect().has_point(spot):
			start = spot
			break
	# Drag down to bring what is further down the list into view — the
	# scroll position now moves WITH the finger, not against it.
	await _drag(start, start + Vector2(0, 700))
	await _wait(0.5)
	if scroll.scroll_vertical <= 0:
		_failures.append("dragging the Marketplace list did not scroll it")
		return
	if RunInventory.item_count(GameState, COFFEE) != 2 or int(GameState.meta.get("Funds", 0)) != funds_before:
		_failures.append("dragging the Marketplace list also bought something")
		return
	print("  dragging the Marketplace list scrolls it and buys nothing")
	supplies.close()
	await _wait(0.2)

	# --- Inventory in the Office: use one, for the next stage ----------------
	await _click(office.find_child("InventoryButton", true, false) as Control)
	var inventory := office.get_node("InventoryPanel") as InventoryPanel
	if not await _use_from(inventory, "the Office"):
		return
	if int(GameState.pending_stage_bonuses.get("ENERGY", 0)) != 1:
		_failures.append("using Coffee in the Office did not queue +1 energy for the next stage")
		return
	print("  used a Coffee in the Office; it waits for the next stage")
	inventory.close()
	await _wait(0.2)

	# --- Player Choice item: pick a booster from the picker -------------------
	if not await _walk_choice_picker(office):
		return

	# --- Player Choice item with a bigger pool: every choice fits on screen ---
	if not await _walk_choice_picker_stays_visible_with_more_choices(office):
		return

	# --- Into the first level ------------------------------------------------
	await _click(office.get_node("%StartButton"))
	var levels := office.get_node("%LevelsPanel") as Overlay
	var look := _first_combat_look(levels)
	if look == null:
		_failures.append("no level could be chosen")
		return
	await _click(look)
	await _click(office.get_node("%BriefingPanel").find_child("Confirm", true, false) as Control)
	await _wait(0.6)
	# Every level opens on its purpose now (2026-11-04): press Let's go.
	if get_tree().current_scene.name == "LevelIntroScreen":
		await _click(get_tree().current_scene.get_node("%ContinueButton"))
		await _wait(0.6)

	var battle := get_tree().current_scene
	if battle.name != "BattleScreen":
		_failures.append("the briefing did not open a stage")
		return
	var stage_energy := int(GameState.level_runner.current_stage().get("energy_per_turn", 3))
	if battle.engine.state.energy_per_turn != stage_energy + 1:
		_failures.append("the first stage has %d energy per turn, not the stage's %d plus the Coffee"
			% [battle.engine.state.energy_per_turn, stage_energy])
		return
	print("  the first stage opened with +1 energy per turn from the Coffee")

	# LV01's own stage is ST05 Town Hall, which now opens by announcing its
	# drawn question on the CueBanner (BattleScreen._announce_question(),
	# 2026-09-26) — the same band a card cue or the opponent's own turn
	# sweeps across, and, like both of those, it sits in front of
	# everything else on screen for a few seconds. Skipped here the way a
	# player taps past it, so the click meant for InventoryButton actually
	# reaches it instead of dismissing the band.
	var banner: Node = battle.get_node("CueBanner")
	if bool(banner.call("is_showing")):
		banner.call("skip")
		await _wait(0.1)

	# --- Inventory mid-stage: use the second one now -------------------------
	var energy_before: int = battle.engine.state.energy
	await _click(battle.find_child("InventoryButton", true, false) as Control)
	var battle_inventory := battle.get_node("InventoryPanel") as InventoryPanel
	if not await _use_from(battle_inventory, "the stage"):
		return
	if battle.engine.state.energy != energy_before + 1:
		_failures.append("using Coffee mid-stage did not add 1 energy now")
		return
	if RunInventory.item_count(GameState, COFFEE) != 0:
		_failures.append("both Coffees used, but %d still held" % RunInventory.item_count(GameState, COFFEE))
		return
	print("  used the second Coffee mid-stage; +1 energy now")
	battle_inventory.close()
	RunLevel.end_level(GameState)


## Gives the player a Host National Booster Dinner, opens it from the Office
## inventory, presses Use (which — Items.is_player_choice() — opens the
## picker instead of using it right away), picks one specific National
## booster, and confirms only that booster moved.
func _walk_choice_picker(office: Node) -> bool:
	GameState.inventory[DINNER] = 1
	var national := DataDB.boosters_for_tier("National")
	if national.size() < 2:
		_failures.append("National needs at least 2 boosters for this test to mean anything")
		return false
	var chosen_id := str(national[0].get("booster_id"))
	var other_id := str(national[1].get("booster_id"))
	GameState.booster_standing[chosen_id] = 50
	GameState.booster_standing[other_id] = 50

	await _click(office.find_child("InventoryButton", true, false) as Control)
	var inventory := office.get_node("InventoryPanel") as InventoryPanel
	if not inventory.visible:
		_failures.append("the Inventory button did not reopen the inventory")
		return false
	var icon := inventory.find_child("Item_" + DINNER, true, false) as Control
	if icon == null:
		_failures.append("the inventory does not show the Booster Dinner")
		return false
	await _click(icon)
	var use := inventory.find_child("Confirm", true, false) as Button
	if use == null or not use.visible:
		_failures.append("the Booster Dinner pop-up has no Use button")
		return false
	await _click(use)

	var choice := inventory.find_child("Choice_" + chosen_id, true, false) as Button
	if choice == null:
		_failures.append("pressing Use did not open a picker with the chosen booster in it")
		return false
	# A real bug (2026-09-26): autowrap on a button with no real width wraps
	# every word onto its own line, shrinking to a few px wide and hundreds
	# tall — present enough for _click()'s "size > 0" guard to miss, but
	# nothing a player could see or tap. _click() would still (just barely)
	# succeed below, so the size itself has to be checked here.
	var choice_rect := choice.get_global_rect()
	if choice_rect.size.x < 100.0 or choice_rect.size.y > 300.0:
		_failures.append("Choice_%s has a degenerate size %s — a player could not see or tap it"
			% [chosen_id, choice_rect.size])
		return false
	if RunInventory.item_count(GameState, DINNER) != 1:
		_failures.append("opening the picker already consumed the item, before a choice was made")
		return false
	await _click(choice)

	if RunInventory.item_count(GameState, DINNER) != 0:
		_failures.append("choosing a booster did not use the Booster Dinner")
		return false
	# The dinner now starts a hosted event (2026-10-23): the choice moves nothing
	# by itself, and the evening opens on its own panel.
	if int(GameState.booster_standing[chosen_id]) != 50 or int(GameState.booster_standing[other_id]) != 50:
		_failures.append("choosing a booster moved standing before the guests had reacted")
		return false
	if GameState.hosted_session.is_empty():
		_failures.append("using the Booster Dinner did not start the evening")
		return false
	print("  used the Booster Dinner; it opened the hosted evening, with no automatic bonus")
	var hosted := office.get_node("HostedEventPanel") as Overlay
	hosted.close()
	GameState.hosted_session = {}
	inventory.close()
	await _wait(0.2)
	return true


## SH20 (Constituency tier) has several boosters to pick from, same as
## SH19's National tier — the real report this guards was a District
## Walking Tour picker that opened to an entirely blank panel because every
## one of its choices had collapsed to a sliver, not just the first. Checks
## every button, not one.
const WALKING_TOUR := "SH20"

func _walk_choice_picker_stays_visible_with_more_choices(office: Node) -> bool:
	GameState.inventory[WALKING_TOUR] = 1
	# The walking tour is the District's (Hosted Events' Location, 2026-11-21): host it from there.
	GameState.office_location = Offices.DISTRICT
	var constituency := DataDB.boosters_for_tier("Constituency")

	await _click(office.find_child("InventoryButton", true, false) as Control)
	var inventory := office.get_node("InventoryPanel") as InventoryPanel
	var icon := inventory.find_child("Item_" + WALKING_TOUR, true, false) as Control
	if icon == null:
		_failures.append("the inventory does not show the Walking Tour")
		return false
	await _click(icon)
	var use := inventory.find_child("Confirm", true, false) as Button
	await _click(use)

	for booster: Dictionary in constituency:
		var booster_id := str(booster.get("booster_id"))
		var choice := inventory.find_child("Choice_" + booster_id, true, false) as Button
		if choice == null:
			_failures.append("the Walking Tour picker is missing %s" % booster_id)
			return false
		var rect := choice.get_global_rect()
		if rect.size.x < 100.0 or rect.size.y > 300.0:
			_failures.append("Choice_%s has a degenerate size %s in a %d-choice picker"
				% [booster_id, rect.size, constituency.size()])
			return false

	print("  a %d-choice picker (Walking Tour) shows every choice at a real size"
		% constituency.size())
	inventory.close()
	await _wait(0.2)
	return true


## Opens Coffee's pop-up from an open inventory and presses Use.
func _use_from(inventory: InventoryPanel, where: String) -> bool:
	await _wait(0.2)
	if not inventory.visible:
		_failures.append("the Inventory button in %s did not open the inventory" % where)
		return false
	var icon := inventory.find_child("Item_" + COFFEE, true, false) as Control
	if icon == null:
		_failures.append("the inventory in %s does not show the Coffee" % where)
		return false
	var held := RunInventory.item_count(GameState, COFFEE)
	await _click(icon)
	var use := inventory.find_child("Confirm", true, false) as Button
	if use == null or not use.visible:
		_failures.append("the Coffee pop-up in %s has no Use button" % where)
		return false
	await _click(use)
	if RunInventory.item_count(GameState, COFFEE) != held - 1:
		_failures.append("pressing Use in %s did not take a Coffee" % where)
		return false
	return true


func _drag(from: Vector2, to: Vector2, steps: int = 12) -> void:
	var transform := get_viewport().get_screen_transform()
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = transform * from
	press.global_position = press.position
	Input.parse_input_event(press)
	await get_tree().process_frame
	for step in range(1, steps + 1):
		var motion := InputEventMouseMotion.new()
		motion.position = transform * from.lerp(to, float(step) / steps)
		motion.global_position = motion.position
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(motion)
		await get_tree().process_frame
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = transform * to
	release.global_position = release.position
	Input.parse_input_event(release)
	await get_tree().process_frame
	await get_tree().process_frame


## The first combat level's "Look it over" button: non-combat levels are
## listed first in each tier (2026-11-09), so the first button is not always a battle.
func _first_combat_look(levels: Node) -> Control:
	var stages := {}
	for stage: Dictionary in DataDB.stages:
		stages[str(stage["stage_id"])] = stage
	for node in levels.find_children("*", "Button", true, false):
		var row := node.get_parent()
		if (node as Button).text == Text.say("office.look_it_over") and row != null \
				and str(row.name).begins_with("Level_"):
			var level := DataDB.get_level(str(row.name).substr(6))
			if not level.is_empty() and not Ledger.level_is_non_combat(level, stages):
				return node as Control
	return null


func _button_with_text(root: Node, text: String) -> Control:
	for node in root.find_children("", "Button", true, false):
		if (node as Button).text == text:
			return node as Control
	return null


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _click(control: Control) -> void:
	if control == null:
		_failures.append("a button this test needed does not exist")
		return
	await get_tree().process_frame
	await UiWait.settled(get_tree(), control)   # let the target come to rest before pressing it (UiWait, 2026-12-06)
	# Overlay content scrolls; bring the target into view the way a player
	# would by scrolling, or a click aimed at it lands somewhere else.
	# Every scroller on the way up (the item strip scrolls sideways inside
	# the panel, which scrolls down), not just the nearest.
	var parent := control.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			(parent as ScrollContainer).ensure_control_visible(control)
			await get_tree().process_frame
			await get_tree().process_frame
		parent = parent.get_parent()

	var rect := control.get_global_rect()
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		_failures.append("%s has no size, so nothing could click it" % control.name)
		return
	var where: Vector2 = get_viewport().get_screen_transform() * rect.get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = where
		event.global_position = where
		Input.parse_input_event(event)
		await get_tree().process_frame
	await get_tree().process_frame
	await _wait(0.1)
