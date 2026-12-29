extends GutTest
## A very long speaker name (2026-11-12, Cameron's phone screenshot: "Ainu
## Language and Culture Foundation Representative" in Office Hours) wraps
## inside its tag instead of making the band wider than the screen.

const LONG_NAME := "Ainu Language and Culture Foundation Representative"


## A portrait phone-sized viewport of its own, because the banner measures the
## viewport it sits in and the test runner's own is not a phone's.
func _phone_banner() -> CueBanner:
	var phone := SubViewport.new()
	phone.size = Vector2i(1080, 2340)
	add_child_autofree(phone)
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	phone.add_child(holder)
	var banner := CueBanner.new()
	holder.add_child(banner)
	return banner


func test_a_long_speaker_name_does_not_push_the_band_off_the_screen() -> void:
	var banner := _phone_banner()
	await wait_frames(2)

	banner.say(CueBanner.OPPONENT, LONG_NAME, "Training is the root.", "Nods.")
	await wait_frames(4)

	var screen := banner.get_viewport_rect().size.x
	var band: PanelContainer = banner.get_node("Band")
	assert_lte(band.get_combined_minimum_size().x, screen, "the band can fit the screen")
	assert_lte(band.size.x, screen, "and it is no wider than the screen")


func test_a_short_name_keeps_its_own_width() -> void:
	var banner := _phone_banner()
	await wait_frames(2)

	banner.say(CueBanner.OPPONENT, "Visitor A", "Hello.", "")
	await wait_frames(3)

	var speaker: Label = banner._speaker
	var natural := speaker.get_theme_font("font").get_string_size(
		"Visitor A", HORIZONTAL_ALIGNMENT_LEFT, -1.0, speaker.get_theme_font_size("font_size")).x
	assert_lte(speaker.custom_minimum_size.x, natural + 5.0, "no wider than the name needs")


## The longest answer a visitor gives (2026-12-29: a 45-word answer ran off the bottom of the screen) is set smaller until its band fits,
## and the next short line is back to its own size.
func test_the_longest_visitor_answer_fits_and_the_next_line_is_normal_size() -> void:
	DataDB.ensure_heavy()
	var longest := ""
	for question: Dictionary in DataDB.visitor_questions:
		for letter: String in ["a", "b", "c", "d"]:
			var reply := str(question.get("response_" + letter, ""))
			if reply.length() > longest.length():
				longest = reply
	var banner := _phone_banner()
	await wait_frames(2)
	var line: Label = banner.get_node("Band").find_child("Line", true, false)
	var normal := line.get_theme_font_size("font_size")
	banner.say(CueBanner.OPPONENT, "Visitor A", longest, "Nods.")
	await wait_frames(4)
	var band: PanelContainer = banner.get_node("Band")
	assert_lte(line.size.y, 2340.0 * Levers.num("cue_largest_text_height_share"), "the words keep to their share of the screen")
	assert_lte(band.position.y + band.size.y, 2340.0, "and the band ends on the screen")
	assert_lt(line.get_theme_font_size("font_size"), normal, "in smaller type")
	assert_gte(line.get_theme_font_size("font_size"), banner.get_theme_font_size("font_size", "Label"), "but never smaller than ordinary text")
	banner.clear()
	banner.say(CueBanner.OPPONENT, "Visitor A", "Hello.", "")
	await wait_frames(4)
	assert_eq(line.get_theme_font_size("font_size"), normal)
