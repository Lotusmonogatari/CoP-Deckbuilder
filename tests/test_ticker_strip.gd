extends GutTest
## The Office's news strip stands still and only its words move (Cameron, 2026-12-26): in every look the moving label carries no block of its
## own, and the strip behind it is filled.


func after_each() -> void:
	UiStyle.trying = ""
	Layout.apply_ui_style()


func test_only_the_words_of_the_news_strip_move() -> void:
	GameState.start_new_run("PC01")
	for style: String in [UiStyles.LIVING_OFFICE, UiStyles.BROADCAST, UiStyles.WOODBLOCK]:
		UiStyle.trying = style
		Layout.apply_ui_style()
		var office: Control = (load("res://scenes/office_hours/OfficeScreen.tscn") as PackedScene).instantiate()
		add_child_autofree(office)
		await wait_frames(2)
		var band := office.get_node("Ticker/TickerBackground") as ColorRect
		var line := office.get_node("Ticker/TickerLabel") as Label
		assert_true(line.get_theme_stylebox("normal") is StyleBoxEmpty, "%s: no block travels with the words" % style)
		assert_gt(band.color.a, 0.5, "%s: the strip is filled" % style)
		var words := line.get_theme_color("font_color")
		assert_gt(absf(words.get_luminance() - band.color.get_luminance()), 0.3, "%s: the words stand out from the strip" % style)
