extends GutTest
## End of Week Payments (P9, 2026-11-17): the breakdown is the settlement, line for line,
## including raised pay and a shortfall. It is the same functions the week end calls.


func before_each() -> void:
	DataDB.clear_runtime()
	GameState.start_new_run("PC02")
	GameState.staff_recruitment_tier = 2
	GameState.calendar["week"] = 6
	GameState.week_funds_earned = 80000
	GameState.meta["Party support"] = 55
	GameState.meta["Funds"] = 5000000   # enough to hire at the workbook's staff prices
	for id: String in ["SF04", "SF08"]:
		RunStaffHire.hire_staff(GameState, id)


func test_the_total_is_dues_plus_every_wage() -> void:
	GameState.meta["Funds"] = 900000
	var pay: Dictionary = RunWeekEnd.week_end_preview(GameState)["payments"]
	var wages := 0
	for line: Dictionary in pay["wages"]:
		wages += int(line["wage"])
	assert_eq(int(pay["wages_total"]), wages)
	assert_eq(int(pay["total"]), int((pay["dues"] as Dictionary)["total"]) + wages)
	assert_eq(int(pay["short_by"]), 0, "nothing is short with 900,000")
	assert_true((pay["unpaid"] as Array).is_empty())


func test_raised_pay_shows_on_that_persons_line_and_is_charged() -> void:
	GameState.meta["Funds"] = 900000
	GameState.staff_raise_pay["SF04"] = true
	var pay: Dictionary = RunWeekEnd.week_end_preview(GameState)["payments"]
	var raised := 0
	for line: Dictionary in pay["wages"]:
		if str(line["staff_id"]) == "SF04":
			assert_true(bool(line["raised"]))
			assert_eq(int(line["wage"]), RunStaffPay.staff_wage_of(GameState, "SF04"))
			raised += 1
		else:
			assert_false(bool(line["raised"]))
	assert_eq(raised, 1)
	var before := int(GameState.meta["Funds"])
	GameState.go_home()
	assert_eq(before - int(GameState.meta["Funds"]),
		int((pay["dues"] as Dictionary)["paid"]) + int(pay["wages_paid"]), "the charge is the preview")


func test_a_shortfall_names_who_goes_unpaid_and_matches_the_settlement() -> void:
	GameState.staff_raise_pay["SF04"] = true
	var dues_total := int(RunWeekEnd.week_end_preview(GameState)["dues"]["total"])
	# Enough for the dues but not the (raised) wage.
	GameState.meta["Funds"] = dues_total + 500
	var pay: Dictionary = RunWeekEnd.week_end_preview(GameState)["payments"]
	assert_gt(int(pay["short_by"]), 0)
	var unpaid_names: Array = pay["unpaid"]
	assert_gt(unpaid_names.size(), 0, "somebody's wage will be missed")
	var expected_missed: Array[String] = []
	for line: Dictionary in pay["wages"]:
		if not bool(line["paid"]):
			expected_missed.append(str(line["staff_id"]))
	GameState.go_home()
	var report: Dictionary = GameState.staff_last_week
	assert_gt(expected_missed.size(), 0)
	for id: String in expected_missed:
		assert_false(bool((report.get(id, {}) as Dictionary).get("paid", true)), "%s: the preview said what the week end did" % id)
	assert_eq(int(GameState.meta["Funds"]), int((pay["funds"] as Dictionary)["after"]), "Funds after")


func test_unpaid_dues_are_flagged_and_wages_follow_pay_order() -> void:
	GameState.meta["Funds"] = 1000
	var pay: Dictionary = RunWeekEnd.week_end_preview(GameState)["payments"]
	assert_true(bool(pay["unpaid_dues"]))
	assert_eq((pay["unpaid"] as Array).size(), (pay["wages"] as Array).size(), "no Funds left for any wage")


func test_no_staff_means_the_total_is_the_dues() -> void:
	var pay := WeekPayments.build(50000, 0, 900000, 0, [])
	assert_eq(int(pay["total"]), 50000)
	assert_eq(int(pay["wages_total"]), 0)
	assert_eq((pay["wages"] as Array).size(), 0)


func test_the_pure_function_pays_primary_first_and_never_part_pays() -> void:
	var staff := [
		{"staff_id": "A", "name": "A", "primary": false, "loyalty": 10, "wage": 40000, "raised": false},
		{"staff_id": "B", "name": "B", "primary": true, "loyalty": 90, "wage": 40000, "raised": true},
	]
	var pay := WeekPayments.build(50000, 0, 95000, 0, staff)
	assert_eq(str((pay["wages"] as Array)[0]["staff_id"]), "B", "primary first")
	assert_true(bool((pay["wages"] as Array)[0]["paid"]))
	assert_false(bool((pay["wages"] as Array)[1]["paid"]), "45,000 left cannot cover 40,000 twice")
	assert_eq(pay["unpaid"], ["A"])
	assert_eq(int((pay["funds"] as Dictionary)["after"]), 5000)


# --- One way to say an amount (Cameron, 2026-11-29) --------------------------

func test_an_amount_reads_none_when_it_is_zero_and_the_yen_figure_when_it_is_not() -> void:
	assert_eq(WeekPaymentsView.amount_or_none(0), Text.say("office.week_payments_none"))
	assert_eq(WeekPaymentsView.amount_or_none(12000), "%s円" % Phrase.with_separators(12000))


func _box_line_for(dues_total: int, wages_total: int) -> String:
	return Text.say("office.week_payments_parts", {"dues": WeekPaymentsView.amount_or_none(dues_total),
		"wages": WeekPaymentsView.amount_or_none(wages_total)})


func test_the_box_line_says_none_for_both_parts_when_neither_costs_anything() -> void:
	var line := _box_line_for(0, 0)
	assert_eq(line.count(Text.say("office.week_payments_none")), 2, "both parts read None")
	assert_false(line.contains("0円"), "no 0円 beside a None")


func test_the_breakdown_of_a_week_with_no_staff_reads_none_for_wages_and_for_zero_dues() -> void:
	GameState.staff_hired = {}
	GameState.staff_extra = {}
	GameState.week_funds_earned = 0
	var preview := RunWeekEnd.week_end_preview(GameState)
	var texts := []
	for row: Control in WeekPaymentsView.rows(preview):
		for label: Node in row.find_children("*", "Label", true, false):
			texts.append((label as Label).text)
		if row is Label:
			texts.append((row as Label).text)
	var none: String = Text.say("office.week_payments_none")
	assert_true(texts.has(Text.say("week_end.breakdown_wages")), "a Staff wages line is still there")
	assert_gte(texts.count(none), 1, "the wages read None")
	if int((preview["payments"] as Dictionary)["wages_total"]) == 0 and int(((preview["payments"] as Dictionary)["dues"] as Dictionary)["total"]) == 0:
		assert_gte(texts.count(none), 2, "zero dues read None too")
