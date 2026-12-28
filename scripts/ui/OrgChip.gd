class_name OrgChip
extends RefCounted
## "An organization's standing moved by N", drawn as a picture instead of a
## sentence (2026-10-20): the organization's icon with a soft green (gain),
## red (loss) or grey (no change) fade over it and the signed number in the
## fade. Tapping the chip opens a small overlay with the organization's name,
## so the name is one tap away without being printed beside every number.
##
## A target can be an organization (BOxx), an audience group (SGxx), a country
## (its alignment bar, BRxx) or a party (PTxx) (2026-12-26); all have a name in
## the data, and one that is not drawn yet shows a labelled square. A preview (what a choice WOULD do)
## wears a white outline, so it never reads as something that already
## happened. Names come from the data, never from a script.

const CHIP_SIZE := 120.0
const NAME_LAYER := 80

## Shared with the battle Outcome panel and the listening strip.
const GAIN := ListeningStrip.GAIN
const LOSS := ListeningStrip.LOSS
const NEUTRAL := ListeningStrip.NEUTRAL


## The display name of a target, "" when the data has none.
static func name_of(target_id: String) -> String:
	var found: Dictionary = DataDB.get_booster(target_id)
	if found.is_empty():
		found = DataDB.get_segment(target_id)
	if found.is_empty():
		return str(_country_or_party(target_id).get("name", ""))
	return str(found.get("name_en", ""))


static func _country_or_party(target_id: String) -> Dictionary:
	var bar := AlignmentBars.find(DataDB.bars, target_id)
	if not bar.is_empty():
		return bar
	# Only a party's own ID is looked up as a party: asking with an organization's fills the log with warnings.
	return DataDB.get_party_by_id(target_id) if target_id.begins_with("PT") else {}


## A target's icon on its own, with no number (the Parties tab, the International page).
static func picture(target_id: String, wanted: float) -> TextureRect:
	var size := IconSize.px(wanted)
	var icon := TextureRect.new()
	icon.name = "Icon_" + target_id
	icon.texture = _texture(target_id)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(size, size)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_stand_in(icon, target_id, size, VERTICAL_ALIGNMENT_CENTER)
	return icon


## The drawn icon; until a party's is drawn, a square of its color, and a plain blue one for a country.
static func _texture(target_id: String) -> Texture2D:
	var found := _country_or_party(target_id)
	if found.is_empty() or ArtLoader.icon_is_drawn(target_id):
		return ArtLoader.icon(target_id)
	return ArtLoader.flat_square(PartyDisplay.color_for(found) if found.has("party_id") else ArtLoader.ITEM_ICON_FALLBACK)


## The words on a stand-in square: the country's name or the party's short name, sized to fit. Nothing once the icon is drawn.
static func _add_stand_in(icon: Control, target_id: String, size: float, place: VerticalAlignment) -> void:
	var found := _country_or_party(target_id)
	if found.is_empty() or ArtLoader.icon_is_drawn(target_id):
		return
	var words := str(found.get("country", found.get("short_name", "")))
	var label := Label.new()
	label.name = "StandIn"
	label.text = words
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = place
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	var letters := int(minf(size / 3.0, size * 1.35 / maxf(words.length(), 1.0)))
	label.add_theme_font_size_override("font_size", letters)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", maxi(2, letters / 7))   # a thick outline would fill small letters in
	icon.add_child(label)


## One chip. `delta` is the signed change; `preview` marks a pending one. `label` (2026-11-19) replaces
## the number with other text, in a smaller font so it fits: the level briefing's range ("0-3").
static func make(target_id: String, delta: int, preview: bool = false, wanted: float = CHIP_SIZE,
		numbered: bool = true, detail: String = "", label: String = "") -> Button:
	var size := IconSize.px(wanted)
	var chip := Button.new()
	chip.name = "OrgChip_%s" % target_id
	chip.icon = _texture(target_id)
	chip.expand_icon = true
	chip.custom_minimum_size = Vector2(size, size)
	chip.focus_mode = Control.FOCUS_NONE
	chip.set_meta("target_id", target_id)
	chip.set_meta("delta", delta)
	chip.set_meta("preview", preview)
	chip.tooltip_text = name_of(target_id)
	_dress(chip, delta, preview, size, numbered, label)
	# With a number in the middle, a stand-in's name goes under it.
	_add_stand_in(chip, target_id, size, VERTICAL_ALIGNMENT_BOTTOM if numbered else VERTICAL_ALIGNMENT_CENTER)
	# `detail` (2026-11-02) is a second paragraph for the name pop-up: the
	# styles this organization likes and dislikes, on the stage's Details screen.
	var shown := name_of(target_id) if detail.is_empty() else "%s\n%s" % [name_of(target_id), detail]
	chip.pressed.connect(show_name.bind(chip, shown))
	return chip


## A chip whose picture nothing covers (2026-12-28, Cameron): no fade over the icon, and the change under it in the look's own green or red.
## Tapping it still names the organization or party.
## With `value`, the pop-up also says where it now stands.
static func clear(target_id: String, delta: int, size: float, look: Dictionary, value: int = -1) -> VBoxContainer:
	var cell := VBoxContainer.new()
	cell.name = "Clear_%s" % target_id
	cell.set_meta("target_id", target_id)
	cell.add_theme_constant_override("separation", 0)
	var chip := make(target_id, delta, true, size, false, "" if value < 0 else Text.say("chip.now_at", {"value": value}))
	chip.get_node("Shade").free()
	cell.add_child(chip)
	var mark := Label.new()
	mark.name = "Change"
	mark.text = "%+d" % delta if delta != 0 else "0"
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if delta != 0:
		mark.add_theme_color_override("font_color", look["up"] if delta > 0 else look["down"])
	cell.add_child(mark)
	return cell


## A row of side chips: no numbers, green for "with" and red for "against".
static func side_row(ids: Array, supports: bool, size: float = 90.0) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.name = "OrgSideRow"
	flow.add_theme_constant_override("h_separation", 12)
	for id: Variant in ids:
		if not name_of(str(id)).is_empty():
			flow.add_child(make(str(id), 1 if supports else -1, false, size, false))
	return flow


## A wrapping row of chips from [{ "id" or "target": String, "delta": int, "label": String (optional) }],
## biggest gain first, biggest loss last (ties keep their order). Entries with
## no icon or name in the data are skipped, like every other missing-data case.
static func row(entries: Array, preview: bool = false, size: float = CHIP_SIZE) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.name = "OrgChipRow"
	flow.add_theme_constant_override("h_separation", 12)
	flow.add_theme_constant_override("v_separation", 12)
	for entry: Dictionary in sorted(entries):
		var id := str(entry.get("id", entry.get("target", "")))
		if name_of(id).is_empty():
			continue
		flow.add_child(make(id, int(entry.get("delta", 0)), preview, size, true, "", str(entry.get("label", ""))))
	return flow


## The same entries, highest delta first; stable for ties.
static func sorted(entries: Array) -> Array:
	var indexed: Array = []
	for i in entries.size():
		indexed.append([i, entries[i]])
	indexed.sort_custom(func(a: Array, b: Array) -> bool:
		var da := int((a[1] as Dictionary).get("delta", 0))
		var db := int((b[1] as Dictionary).get("delta", 0))
		return da > db or (da == db and int(a[0]) < int(b[0])))
	var out: Array = []
	for pair: Array in indexed:
		out.append(pair[1])
	return out


## Folds repeated targets together (two effects on one organization read as
## one chip) and drops anything the data has no name for.
static func merged(entries: Array) -> Array:
	var order: Array[String] = []
	var totals: Dictionary = {}
	for entry: Dictionary in entries:
		var id := str(entry.get("id", entry.get("target", "")))
		if name_of(id).is_empty():
			continue
		if not totals.has(id):
			order.append(id)
			totals[id] = 0
		totals[id] = int(totals[id]) + int(entry.get("delta", 0))
	var out: Array = []
	for id: String in order:
		out.append({"id": id, "delta": int(totals[id])})
	return out


## The fade and the number, over the icon.
static func _dress(chip: Button, delta: int, preview: bool, size: float, numbered: bool,
		label: String = "") -> void:
	var shade := TextureRect.new()
	shade.name = "Shade"
	shade.texture = ListeningStrip.soft_disc()
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.modulate = GAIN if delta > 0 else (LOSS if delta < 0 else NEUTRAL)
	chip.add_child(shade)
	var mark := Label.new()
	mark.name = "Mark"
	mark.set_anchors_preset(Control.PRESET_FULL_RECT)
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.text = label if not label.is_empty() else ("" if not numbered else ("%+d" % delta if delta != 0 else "0"))
	# The mark lies over the icon; a style's paper plaque (Woodblock) would hide the icon.
	mark.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	mark.add_theme_font_size_override("font_size", int(size / (4.0 if not label.is_empty() else 3.0)))
	mark.add_theme_color_override("font_color", Color.WHITE)
	mark.add_theme_color_override("font_outline_color", Color.BLACK)
	mark.add_theme_constant_override("outline_size", 8)
	chip.add_child(mark)
	# With no number and no change to show, nothing lies over the picture (2026-12-28).
	shade.visible = numbered or delta != 0
	if not preview:
		# The theme's button margins squeezed the icon to half its size (2026-12-28; in a city, to nothing).
		var plain := StyleBoxFlat.new()
		plain.bg_color = Color(0, 0, 0, 0)
		plain.set_content_margin_all(4.0)
		for state in ["normal", "hover", "pressed", "focus"]:
			chip.add_theme_stylebox_override(state, plain)
	if preview:
		var border := StyleBoxFlat.new()
		border.bg_color = Color(0, 0, 0, 0)
		border.set_border_width_all(3)
		border.border_color = Color(1, 1, 1, 0.9)
		border.set_corner_radius_all(10)
		for state in ["normal", "hover", "pressed", "focus"]:
			chip.add_theme_stylebox_override(state, border)


## Opens the name overlay above everything; any tap closes it. Only one at a
## time: opening another replaces it.
static func show_name(chip: Control, display_name: String) -> void:
	if chip == null or not chip.is_inside_tree() or display_name.is_empty():
		return
	var root := chip.get_tree().root
	var old := root.get_node_or_null("OrgNameOverlay")
	if old != null:
		old.free()
	var layer := CanvasLayer.new()
	layer.name = "OrgNameOverlay"
	layer.layer = NAME_LAYER
	var catcher := Control.new()
	catcher.name = "Catcher"
	catcher.set_anchors_preset(Control.PRESET_FULL_RECT)
	catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	catcher.gui_input.connect(func(event: InputEvent) -> void:
		if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
			layer.queue_free())
	layer.add_child(catcher)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	catcher.add_child(center)
	var panel := PanelContainer.new()
	panel.name = "NamePanel"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.06, 0.05, 0.04, 0.92)
	box.set_corner_radius_all(18)
	box.set_content_margin_all(28)
	panel.add_theme_stylebox_override("panel", box)
	var label := Label.new()
	label.name = "NameLabel"
	label.text = display_name
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(520, 0)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(label)
	center.add_child(panel)
	root.add_child(layer)
