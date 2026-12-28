extends GutTest
## The End of Week Payments box is never measured as a column of single letters (a tester's report, 2026-12-07: after starting a new
## week it stood about a thousand pixels tall over the Office, because the red "Funds are short by" line, shown for the first time,
## had never been laid out and was measured at no width).


func test_a_short_funds_warning_shown_for_the_first_time_does_not_make_the_box_tall() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.meta["Funds"] = 900000
	GameState.staff_recruitment_tier = 2
	for id: String in ["SF04", "SF08", "SF18"]:
		RunStaffHire.hire_staff(GameState, id)
	var holder := Control.new()
	holder.size = Vector2(1080, 2098)
	add_child_autofree(holder)
	var box := DuesBox.make()
	holder.add_child(box)
	GameState.meta["Funds"] = 0
	DuesBox.refresh(box)   # the warning line turns visible here, before any layout pass
	assert_true((box.find_child("ShortLine", true, false) as Label).visible, "the box is warning that Funds are short")
	# About a thousand pixels was the fault. A quarter of the space is a few rows, at any text size the design settles on.
	assert_lt(box.get_combined_minimum_size().y, holder.size.y * 0.25, "and the box still needs only a few rows of height")
