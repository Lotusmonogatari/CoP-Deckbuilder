extends GutTest
## The Office tiles at Large text (a tester's report, 2026-11-28): "Marketplace" and "Office Management" were wider than a third of the
## page and were cut off at the letter. A tile's font shrinks until its longest word fits, and not below 70%.


func test_a_word_that_fits_keeps_the_size() -> void:
	assert_eq(OfficeLayouts.fit_font_size(40, 200.0, 296.0), 40)
	assert_eq(OfficeLayouts.fit_font_size(40, 296.0, 296.0), 40)


func test_a_word_that_is_too_wide_shrinks_the_font_in_proportion() -> void:
	assert_eq(OfficeLayouts.fit_font_size(40, 370.0, 296.0), 32, "296 / 370 of 40 is 32")


func test_it_never_goes_below_seventy_percent() -> void:
	assert_eq(OfficeLayouts.fit_font_size(40, 1000.0, 296.0), 28)


func test_nothing_to_measure_changes_nothing() -> void:
	assert_eq(OfficeLayouts.fit_font_size(40, 0.0, 296.0), 40)
	assert_eq(OfficeLayouts.fit_font_size(40, 300.0, 0.0), 40)
