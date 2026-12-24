extends GutTest
## The counts over the vote meter never print on each other, even when nearly every member votes the same way (2026-12-24).


func test_the_counts_stay_apart_and_inside_the_bar() -> void:
	var width := 900.0
	for seats: Array in [[101, 0, 0], [100, 0, 1], [0, 0, 101], [0, 101, 0], [46, 8, 47], [1, 1, 99]]:
		var centres: Array[float] = []
		var x := 0.0
		for count: int in seats:
			centres.append(x + count * width / 202.0)
			x += count * width / 101.0
		var spread := VoteMeter.spread(centres, width)
		assert_gte(spread[0], VoteMeter.MIN_GAP / 2.0 - 0.01, str(seats))
		assert_lte(spread[2], width - VoteMeter.MIN_GAP / 2.0 + 0.01, str(seats))
		for i in 2:
			assert_gte(spread[i + 1] - spread[i], VoteMeter.MIN_GAP - 0.01, str(seats))
