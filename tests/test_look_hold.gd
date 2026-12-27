extends GutTest
## The two-finger hold that changes the look (2026-12-04, Cameron): the order the looks come in, the exact-count hold that leaves three
## fingers to the problem report, and the Office changing its equipped look.

const LO := UiStyles.LIVING_OFFICE
const BC := UiStyles.BROADCAST
const WB := UiStyles.WOODBLOCK


func test_the_looks_come_round_in_order_skipping_what_is_not_owned() -> void:
	var all := [LO, BC, WB]
	assert_eq(UiStyles.next_style(LO, all), BC)
	assert_eq(UiStyles.next_style(BC, all), WB)
	assert_eq(UiStyles.next_style(WB, all), LO, "and back round")
	assert_eq(UiStyles.next_style(LO, [LO, WB]), WB, "Broadcast is skipped when it is not owned")
	assert_eq(UiStyles.next_style(WB, [BC, WB]), BC, "round the end to the next owned one")
	assert_eq(UiStyles.next_style(BC, [LO, BC]), LO)


func test_with_one_look_there_is_nowhere_to_go() -> void:
	assert_eq(UiStyles.next_style(WB, []), "", "the look in use counts as owned")
	assert_eq(UiStyles.next_style(WB, [WB]), "")
	assert_eq(UiStyles.next_style("nonsense", [LO]), LO, "an unknown look goes to the first owned one")


func test_an_exact_hold_is_not_met_by_one_more_finger() -> void:
	var hold := HoldGesture.new(2, 2.0, true)
	hold.press(0)
	hold.press(1)
	assert_false(hold.tick(1.0))
	hold.press(2)
	assert_eq(hold.progress(), 0.0, "three fingers are not a two-finger hold")
	assert_false(hold.tick(5.0), "and they never fire it")
	hold.release(2)
	assert_false(hold.tick(1.9), "the hold starts again from nothing when it is back to two")
	assert_true(hold.tick(0.2), "and fires after two seconds")
	assert_false(hold.tick(1.0), "once per hold")


func test_the_report_gesture_keeps_counting_three_or_more() -> void:
	var hold := HoldGesture.new(3, 2.0)
	for finger in range(4):
		hold.press(finger)
	assert_true(hold.tick(2.0), "four fingers still open the report")


func test_the_office_changes_to_the_next_owned_look() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	UiStyle.trying = ""
	GameState.owned_cosmetic_packages.assign(["CP09", "CP07", "CP08"])
	RunPurchases.equip_cosmetic(GameState, CosmeticPieces.UI_STYLE, "CP09")
	var office: Control = (load("res://scenes/office_hours/OfficeScreen.tscn") as PackedScene).instantiate()
	add_child_autofree(office)
	await get_tree().process_frame
	assert_eq(UiStyle.current(), LO)
	var said: String = office.cycle_look()
	assert_eq(UiStyle.current(), BC, "Living Office goes to Broadcast")
	assert_eq(said, Text.say("look.changed", {"name": str(DataDB.get_cosmetic_package("CP07").get("name_en", ""))}))
	RunPurchases.equip_cosmetic(GameState, CosmeticPieces.UI_STYLE, "CP08")
	office.cycle_look()
	assert_eq(UiStyle.current(), LO, "Woodblock goes round to Living Office")


func test_with_one_look_the_office_says_so_and_changes_nothing() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	UiStyle.trying = ""
	GameState.owned_cosmetic_packages.assign(["CP08"])
	RunPurchases.equip_cosmetic(GameState, CosmeticPieces.UI_STYLE, "CP08")
	var office: Control = (load("res://scenes/office_hours/OfficeScreen.tscn") as PackedScene).instantiate()
	add_child_autofree(office)
	await get_tree().process_frame
	assert_eq(office.cycle_look(), Text.say("look.only_one"))
	assert_eq(UiStyle.current(), WB)
