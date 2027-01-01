extends Node
## Pixel check of panel P4 item 4: party names reach 4.5 to 1 on the wash of their party's colour
## (the Parties page; PartyLabel, 2026-12-27), and the Scrutiny, Pleased and Annoyed organization icons in the stage
## Details can be made out against their light plate. Measured from the rendered picture.
##
## An icon is a colored picture with a dark outline, so a gold one is readable although its middle shade is close to the plate. What is asked
## is that enough of the drawing (LEGIBLE_SHARE) stands 3 to 1 against the plate. Every organization's icon is measured each time: the
## stage's own icons depend on which opponent is drawn, and the old check of the middle shade passed or failed with the draw (2026-12-30).
##
##     xvfb-run .tools/godot --path . tests/interaction/party_plate_test.tscn

## The part of an icon's drawing that has to reach 3 to 1. The palest icon today (BO02) has 0.13.
const LEGIBLE_SHARE := 0.1

var _failures: PackedStringArray = []
var _report: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _viewport() -> SubViewport:
	var vp := SubViewport.new()
	vp.size = Vector2i(1080, 2340)
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	return vp


## True when a scroll box above the label cuts it off (the label is not wholly inside the box's window), so its pixels
## cannot be measured: a party card further down a scrolling page is only on screen once the player scrolls to it.
func _clipped(label: Control) -> bool:
	var parent := label.get_parent()
	while parent != null:
		if parent is ScrollContainer and not (parent as ScrollContainer).get_global_rect().encloses(label.get_global_rect()):
			return true
		parent = parent.get_parent()
	return false


func _run() -> void:
	GameState.start_new_run("PC02")
	GameState.awaiting_new_game = false
	var vp := _viewport()
	var office: Control = (load("res://scenes/office_hours/OfficeScreen.tscn") as PackedScene).instantiate()
	vp.add_child(office)
	await get_tree().create_timer(0.8).timeout
	for child in office.get_children():
		if child is Overlay and (child as Overlay).visible:
			(child as Overlay).close()
	office.call("_show_parties")
	await get_tree().create_timer(0.7).timeout
	var image := vp.get_texture().get_image()
	var seen := 0
	for node in office.find_children("*", "Label", true, false):
		var label := node as Label
		if not label.is_visible_in_tree() or label.text.is_empty() or not _under_overlay(label) or _clipped(label):
			continue
		if label.has_meta(PartyLabel.META):
			seen += 1
			_check_party(label, label.get_theme_color("font_color"), image)
	_expect(seen >= 3, "the Parties page shows party names on their wash (saw %d)" % seen)
	vp.queue_free()
	await get_tree().process_frame

	# the stage Details icons. Measured in Yezo Office, the look they were drawn for (a dark tile under each icon); in Woodblock,
	# the default since 2026-11-21, the tile is light paper and some icons only reach about 2.8 to 1 (accepted as is by Cameron, 2026-11-23: design/CHANGELOG.md).
	GameState.start_new_run("PC02")
	GameState.awaiting_new_game = false
	UiStyle.trying = UiStyles.LIVING_OFFICE
	Layout.apply_ui_style()
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.get_level("LV04"))))
	var vp2 := _viewport()
	var battle: Control = (load("res://scenes/battle/BattleScreen.tscn") as PackedScene).instantiate()
	vp2.add_child(battle)
	await get_tree().create_timer(1.0).timeout
	# The cue (a paper bubble in Living Office) would lie over the Details while it is measured.
	(battle.get("_banner") as CueBanner).set_suppressed(true)
	battle.call("_toggle_details")
	await get_tree().create_timer(0.7).timeout
	var image2 := vp2.get_texture().get_image()
	var chips := 0
	for node in battle.find_children("OrgChip_*", "Button", true, false):
		var chip := node as Button
		if chip.is_visible_in_tree() and chip.get_parent().get_parent() is PanelContainer and chip.get_parent().get_parent().name == "IconPlate":
			chips += 1
			_check_icon(chip, image2)
	_expect(chips >= 1, "the Details show organization icons on a plate (saw %d)" % chips)
	vp2.queue_free()
	await _check_every_icon()
	print("")
	for line: String in _report:
		print("  " + line)
	if _failures.is_empty():
		print("PARTY PLATE TEST: PASS")
		get_tree().quit(0)
	else:
		print("PARTY PLATE TEST: FAIL")
		for line: String in _failures:
			print("  X " + line)
		get_tree().quit(1)


## Every organization's icon on the plate the Details use, whoever is drawn for the stage.
func _check_every_icon() -> void:
	var vp := _viewport()
	var flow := HFlowContainer.new()
	flow.custom_minimum_size.x = 1000.0
	for booster: Dictionary in DataDB.boosters:
		flow.add_child(OrgChip.make(str(booster["booster_id"]), 0, true, 104.0, false))
	for chip: Node in flow.get_children():
		if chip.has_node("Shade"):
			chip.get_node("Shade").free()   # measured without the fade, as in OrgChip.clear()
	vp.add_child(IconPlate.wrap(flow))
	await get_tree().create_timer(0.5).timeout
	var image := vp.get_texture().get_image()
	for chip: Node in flow.get_children():
		_check_icon(chip as Button, image)
	vp.queue_free()


## True when the label is on a panel that is open on top of the Office (not the Office's own title behind it).
func _under_overlay(node: Node) -> bool:
	var n := node.get_parent()
	while n != null:
		if n is Overlay:
			return (n as Overlay).visible
		n = n.get_parent()
	return false


func _lum(c: Color) -> float:
	return PartyDisplay.luminance(c)


func _check_party(label: Label, colour: Color, image: Image) -> void:
	var rect: Rect2 = label.get_global_transform() * Rect2(Vector2.ZERO, label.size)
	var area := Rect2i(rect.position.floor(), rect.size.ceil()).intersection(Rect2i(Vector2i.ZERO, image.get_size()))
	if area.size.x <= 0:
		return
	var lums: Array[float] = []
	var best := 99.0
	var ink_lum := -1.0
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var c := image.get_pixel(x, y)
			lums.append(_lum(c))
			var d := absf(c.r - colour.r) + absf(c.g - colour.g) + absf(c.b - colour.b)
			if d < best:
				best = d
				ink_lum = _lum(c)
	lums.sort()
	var plate_lum := lums[lums.size() / 2]
	var ratio := (maxf(plate_lum, ink_lum) + 0.05) / (minf(plate_lum, ink_lum) + 0.05)
	_report.append("%-34s %.1f : 1 (text colour found within %.2f)" % [label.text.strip_edges(), ratio, best])
	_expect(best < 0.35, "%s: no pixel near the letters' colour (closest %.2f)" % [label.text, best])
	_expect(ratio >= 4.5, "%s on its wash is %.1f : 1" % [label.text, ratio])


func _check_icon(chip: Button, image: Image) -> void:
	var rect: Rect2 = chip.get_global_transform() * Rect2(Vector2.ZERO, chip.size)
	var area := Rect2i(rect.position.floor(), rect.size.ceil()).intersection(Rect2i(Vector2i.ZERO, image.get_size()))
	if area.size.x <= 0:
		return
	var plate_lum := _lum(IconPlate.fill())
	var drawn := 0
	var legible := 0
	for y in range(area.position.y, area.end.y, 2):
		for x in range(area.position.x, area.end.x, 2):
			var c := image.get_pixel(x, y)
			var l := _lum(c)
			if absf(l - plate_lum) > 0.05:
				drawn += 1
				if (maxf(plate_lum, l) + 0.05) / (minf(plate_lum, l) + 0.05) >= 3.0:
					legible += 1
	if drawn == 0:
		_expect(false, "%s: nothing drawn" % chip.name)
		return
	var share := float(legible) / drawn
	_report.append("%-34s %.0f%% of the drawing at 3 : 1 or more" % [chip.name, share * 100.0])
	_expect(share >= LEGIBLE_SHARE, "%s icon: only %.0f%% of it stands out on its plate" % [chip.name, share * 100.0])


func _expect(ok: bool, message: String) -> void:
	if not ok:
		_failures.append(message)
