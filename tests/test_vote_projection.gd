extends GutTest
## The hidden share of a projected vote keeps the house size and never
## takes more from a bucket than it holds.


func test_split_keeps_the_house_size() -> void:
	var out := VoteProjection.split_seats({"Yes": 46, "No": 47, "Abstain": 8}, 15)
	assert_eq(int(out["Yes"]) + int(out["No"]) + int(out["Abstain"]) + int(out["Unknown"]), 101)
	assert_eq(out["Unknown"], 15)


func test_split_takes_in_proportion() -> void:
	var out := VoteProjection.split_seats({"Yes": 50, "No": 40, "Abstain": 10}, 20)
	assert_eq(out["Unknown"], 20)
	assert_eq(out["Yes"], 40)
	assert_eq(out["No"], 32)
	assert_eq(out["Abstain"], 8)


func test_no_hidden_seats_hides_nothing() -> void:
	var out := VoteProjection.split_seats({"Yes": 51, "No": 50, "Abstain": 0}, 0)
	assert_eq(out["Unknown"], 0)
	assert_eq(out["Yes"], 51)


func test_empty_house_is_safe() -> void:
	var out := VoteProjection.split_seats({}, 15)
	assert_eq(out["Unknown"], 0)
