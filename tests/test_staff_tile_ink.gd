extends GutTest
## The name and role on a staff picture tile can be read in every style (a tester's report, 2026-12-03: Woodblock's pale
## tiles had light words on them). The words must contrast with the tile: dark ink on Woodblock's paper, light on the dark
## tiles of the other two styles.

var _before := ""


func before_each() -> void:
	_before = UiStyle.trying


func after_each() -> void:
	UiStyle.trying = _before
	UiStyle.sync()


func _ink(style: String) -> Color:
	UiStyle.trying = style
	UiStyle.sync()
	return StaffAssignmentsView.staff_tile_theme().get_color("font_color", "Label")


func test_woodblock_tiles_use_dark_words() -> void:
	assert_lt(_ink(UiStyles.WOODBLOCK).get_luminance(), 0.4, "dark ink on pale paper")


func test_the_other_styles_keep_light_words_on_dark_tiles() -> void:
	assert_gt(_ink(UiStyles.LIVING_OFFICE).get_luminance(), 0.6)
	assert_gt(_ink(UiStyles.BROADCAST).get_luminance(), 0.6)


func test_task_chips_keep_light_words_in_every_style() -> void:
	for style: String in [UiStyles.WOODBLOCK, UiStyles.LIVING_OFFICE, UiStyles.BROADCAST]:
		UiStyle.trying = style
		UiStyle.sync()
		assert_gt(StaffAssignmentsView.card_theme().get_color("font_color", "Label").get_luminance(), 0.6, style)
