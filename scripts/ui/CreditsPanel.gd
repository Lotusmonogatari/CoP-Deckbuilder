class_name CreditsPanel
extends RefCounted
## Credits and Legal in Administration (2026-12-30, Cameron): who made the game, how, that it is fiction, privacy, the fonts, and the engine.
## Every sentence is a Text row. The engine lists its own components and licenses (`Engine.get_copyright_info`), so that part is right for
## whatever version of Godot the game was built with. What the page has to hold, and why, is in design/LEGAL_AND_CREDITS.md.

const VERSION_SETTING := "application/config/version"
## The name the engine files the fonts' license under.
const OFL := "OFL-1.1"
## The two sizes of type: what everybody should read, and the notices of other people's work.
const READING := ""
const NOTICE := "SmallLabel"
## A line of a license at least this long was broken only because it was full.
const LONG_LINE := 52

var _panel: Overlay
var _parts_panel: Overlay


func _init(panel: Overlay, parts_panel: Overlay) -> void:
	_panel = panel
	_parts_panel = parts_panel


func open() -> void:
	var look := OfficeFrameStyles.look()
	var rows: Array[Control] = [
		_card(look, "Game", Text.say("credits.game_title"), [Text.say("credits.made_by"), Text.say("credits.copyright"), Text.say("credits.contact"),
			Text.say("credits.version", {"version": str(ProjectSettings.get_setting(VERSION_SETTING, ""))})], READING),
		_card(look, "Tools", Text.say("credits.tools_title"), [Text.say("credits.tools_body"), Text.say("credits.tools_ai")], READING),
		_card(look, "Fiction", Text.say("credits.fiction_title"), [Text.say("credits.fiction_body")], READING),
		_card(look, "Privacy", Text.say("credits.privacy_title"),
			[Text.say("credits.privacy_play"), Text.say("credits.privacy_report"), Text.say("credits.privacy_delete")], READING),
		_fonts_card(look), _engine_card(look)]
	_show(_panel, Text.say("credits.title"), rows)


## The components of the engine, then the full text of every license they name.
func open_parts() -> void:
	var look := OfficeFrameStyles.look()
	var blurb := _line(Text.say("credits.parts_blurb"))
	blurb.add_theme_color_override("font_color", look["on_ground_muted"])
	var rows: Array[Control] = [blurb]
	for part: Dictionary in Engine.get_copyright_info():
		rows.append(_card(look, "Part", str(part["name"]), part_lines(part)))
	var licenses := _card(look, "Licenses", Text.say("credits.licenses_title"), [])
	var texts := Engine.get_license_info()
	for name: String in texts:
		_add_license(licenses, "License_" + name.validate_node_name(), name, str(texts[name]))
	rows.append(licenses)
	_show(_parts_panel, Text.say("credits.parts_title"), rows)


## The notices of one component: each copyright line and the license of each of its parts, said once.
static func part_lines(part: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for piece: Dictionary in part["parts"]:
		for owner: String in piece["copyright"]:
			if not out.has("© " + owner):
				out.append("© " + owner)
	for piece: Dictionary in part["parts"]:
		var license := Text.say("credits.part_license", {"name": str(piece["license"])})
		if not out.has(license):
			out.append(license)
	return out


## The fonts under the SIL Open Font License. A new font in assets/fonts needs a line here (tests/test_credits.gd says so).
static func ofl_fonts() -> Array[String]:
	return [Text.say("credits.font_antaka_display"), Text.say("credits.font_barlow"), Text.say("credits.font_noto_sans"),
		Text.say("credits.font_noto_serif"), Text.say("credits.font_shippori"), Text.say("credits.font_zen_kaku"),
		Text.say("credits.font_zen_maru"), Text.say("credits.font_tilt"), Text.say("credits.font_cinzel"),
		Text.say("credits.font_bungee"), Text.say("credits.font_engraved"), Text.say("credits.font_shophouse")]


static func gfl_fonts() -> Array[String]:
	return [Text.say("credits.font_antaka_text")]


func _fonts_card(look: Dictionary) -> PanelContainer:
	var card := _card(look, "Fonts", Text.say("credits.fonts_title"), [Text.say("credits.fonts_ofl")] + ofl_fonts())
	_add_license(card, "ReadOfl", Text.say("credits.read_ofl"), str(Engine.get_license_info().get(OFL, "")))
	for text: String in [Text.say("credits.fonts_gfl")] + gfl_fonts():
		card.get_node("Column").add_child(_line(text))
	_add_license(card, "ReadGfl", Text.say("credits.read_gfl"), Text.say("credits.gfl_text"))
	return card


func _engine_card(look: Dictionary) -> PanelContainer:
	var card := _card(look, "Engine", Text.say("credits.engine_title"),
		[Text.say("credits.engine_body"), reflowed(Engine.get_license_text()), Text.say("credits.engine_parts")])
	var button := UiKit.action_button(Text.say("credits.engine_button"), "", _open_parts_over, 100.0)
	button.name = "EnginePartsButton"
	card.get_node("Column").add_child(button)
	return card


func _open_parts_over() -> void:
	open_parts()
	_parts_panel.move_to_front()


static func _show(panel: Overlay, title: String, rows: Array[Control]) -> void:
	var frame := OfficeScreenFrame.new()
	frame.setup({"title": title, "subtitle": "", "chips": [], "rows": rows})
	panel.open_frame(frame)


static func _card(look: Dictionary, id: String, title: String, lines: Array, style: String = NOTICE) -> PanelContainer:
	var card := OfficeFrameStyles.card(look, title)
	card.name = "Credits" + id
	for text: String in lines:
		card.get_node("Column").add_child(_line(text, style))
	return card


static func _line(text: String, style: String = NOTICE) -> Label:
	var label := UiKit.line(text, style)
	label.custom_minimum_size.x = 0.0
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


## A license as paragraphs. The texts come broken into lines of about 75 letters, which a phone would break again in odd places: a line as long
## as that runs on into the next one, and a short line, an empty one, or the start of a list entry stays where it is. No word changes.
static func reflowed(text: String) -> String:
	var out := ""
	var before := ""
	for raw: String in text.strip_edges().split("\n"):
		var said := raw.strip_edges()
		var runs_on := before.length() >= LONG_LINE and not said.is_empty() and not _starts_an_entry(said)
		out += (" " if runs_on else "\n") + said
		before = said
	return out.strip_edges()


## "(a) ...", "1. ...", "1.4. ...", "* ...", "- ...": a list entry; "---" and "===" are rules under a heading.
static func _starts_an_entry(said: String) -> bool:
	var first := said.get_slice(" ", 0)
	return first in ["*", "-", "o"] or said.begins_with("---") or said.begins_with("===") or (first.length() <= 6 and (first.ends_with(".") or first.ends_with(")")) and (first[0] == "(" or first[0].is_valid_int()))


## A button that shows a license under itself, and hides it again. The text is only made on the first tap: some run to many pages.
static func _add_license(card: PanelContainer, node: String, title: String, text: String) -> void:
	var column := card.get_node("Column")
	var holder := VBoxContainer.new()
	holder.name = node + "Text"
	holder.add_theme_constant_override("separation", int(OfficeFrameStyles.len_px(8.0)))
	holder.visible = false
	var flip := func() -> void:
		if holder.get_child_count() == 0:
			# One label for each paragraph: TextFit shrinks a whole label for its widest word, and some licenses hold very long web addresses.
			for paragraph: String in reflowed(text).split("\n\n", false):
				holder.add_child(_line(paragraph.strip_edges()))
		holder.visible = not holder.visible
		if holder.visible:
			_bring_up.call_deferred(column.get_child(holder.get_index() - 1))
	var button := UiKit.action_button(title, "", flip, 100.0)
	button.name = node
	column.add_child(button)
	column.add_child(holder)


## Scrolls the page until `button` is near the top, so the text it opened is on the screen below it.
static func _bring_up(button: Control) -> void:
	await button.get_tree().process_frame
	var up: Node = button.get_parent()
	while up != null and not up is ScrollContainer:
		up = up.get_parent()
	if up != null:
		(up as ScrollContainer).scroll_vertical += int(button.global_position.y - (up as ScrollContainer).global_position.y - OfficeFrameStyles.len_px(12.0))
