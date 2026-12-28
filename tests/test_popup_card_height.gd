extends GutTest
## A pop-up card never cuts a line in half (2026-12-28, Cameron): its body follows words that wrap again after the card has measured itself, and a
## text longer than the screen shows that it goes on (EdgeFade).


func _card(words: String) -> PopupCard:
	var host := MarginContainer.new()
	host.size = Vector2(1080, 2340)
	add_child_autofree(host)
	var label := UiKit.line(words)
	label.name = "Words"
	var card := PopupCard.new()
	card.setup({"title": "T", "body": [label] as Array[Control]})
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	host.add_child(card)
	return card


func test_the_body_follows_words_that_grow_after_the_card_settled() -> void:
	var card := _card("Short.")
	await wait_process_frames(20)
	(card.find_child("Words", true, false) as Label).text = "A longer line of words. ".repeat(20)
	await wait_process_frames(6)
	var scroll := card.find_child("CardScroll", true, false) as ScrollContainer
	assert_almost_eq(scroll.size.y, card.body().get_combined_minimum_size().y, 1.0, "every line is shown whole")
	assert_false((card.find_child("EdgeFade", true, false) as EdgeFade).has_more())


func test_a_text_longer_than_the_screen_says_it_goes_on_until_its_end() -> void:
	var card := _card("A longer line of words. ".repeat(600))
	await wait_process_frames(20)
	var scroll := card.find_child("CardScroll", true, false) as ScrollContainer
	var fade := card.find_child("EdgeFade", true, false) as EdgeFade
	assert_true(fade.has_more())
	assert_eq(fade.mouse_filter, Control.MOUSE_FILTER_IGNORE, "a finger scrolls through it")
	scroll.scroll_vertical = 1000000
	await wait_process_frames(3)
	assert_false(fade.has_more())
