extends GutTest
## A person, place or room with no Japanese name shows no Japanese (Cameron, 2026-12-18): a blank workbook cell is JSON null,
## and printing null gives the word "<null>", so every screen asks UiKit.jp() instead.


func test_a_missing_japanese_name_is_empty_not_the_word_null() -> void:
	assert_eq(UiKit.jp({"name_jp": null}), "")
	assert_eq(UiKit.jp({}), "")
	assert_eq(UiKit.jp({"name_jp": "加藤"}), "加藤")
	assert_eq(UiKit.jp({"heading_jp": null}, "heading_jp"), "")


func test_the_speech_coach_card_hides_the_kanji_when_the_workbook_has_none() -> void:
	var coach := DataDB.get_area_character("VEN01")
	var label := UiKit.line(UiKit.jp(coach), "SmallLabel")
	assert_ne(label.text, "<null>")
	label.free()
