extends GutTest
## The Office's headline label ("The office is in order." and, from Wednesday, "23 Political Capital will fade at week's end") must wrap.
## It did not, and the fade line made the whole Office column wider than the screen, so the right side of every Office screen was cut off
## (tester report 2026-11-29, a Samsung S23 window of 1080 x 2098).


func test_the_headline_label_wraps_its_text() -> void:
	var office: Node = (load("res://scenes/office_hours/OfficeScreen.tscn") as PackedScene).instantiate()
	var label := office.get_node("Safe/Scroll/Column/TextBackdropMargin/TextBackdrop/TextColumn/Resources") as Label
	assert_ne(label.autowrap_mode, TextServer.AUTOWRAP_OFF, "the headline wraps, so a long line cannot widen the Office")
	office.free()
