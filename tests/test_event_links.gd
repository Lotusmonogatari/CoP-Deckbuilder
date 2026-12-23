extends GutTest
## Event Choices link columns (2026-12-17): Accusation, Staff Loyalty and Wage Hold Weeks. The rules are pure (EventLinks); GameState applies them.

var _pending_before: Array = []


func before_each() -> void:
	_pending_before = GameState.accusations_pending.duplicate(true)


func after_each() -> void:
	GameState.accusations_pending.assign(_pending_before)


func test_reads_blank_cells_safely() -> void:
	assert_eq(EventLinks.accusation_of({}), "")
	assert_eq(EventLinks.staff_loyalty_of({"staff_loyalty": null}), 0)
	assert_false(EventLinks.has_links({"accusation": null}))


func test_reads_filled_cells() -> void:
	var choice := {"accusation": " H09 ", "staff_loyalty": -4}
	assert_eq(EventLinks.accusation_of(choice), "H09")
	assert_eq(EventLinks.staff_loyalty_of(choice), -4)
	assert_true(EventLinks.has_links(choice))


func test_a_choice_with_an_accusation_queues_that_claim() -> void:
	var claim_id := ""
	for claim: Dictionary in DataDB.claims:
		if str(claim.get("source", "")) == "Hand-made":
			claim_id = str(claim.get("claim_id", ""))
			break
	assert_false(claim_id.is_empty(), "the data holds a hand-made claim")
	var before := GameState.accusations_pending.size()
	RunEvents._apply_event_links(GameState, {"accusation": claim_id})
	assert_eq(GameState.accusations_pending.size(), before + 1)
	assert_eq(str(GameState.accusations_pending[before].get("claim_id", "")), claim_id)


func test_the_office_staff_needs_word() -> void:
	assert_true(CampaignMoments.needs_met(["office_staff_hired"], {"office_staff": true}))
	assert_false(CampaignMoments.needs_met(["office_staff_hired"], {"office_staff": false}))
	assert_false(CampaignMoments.needs_met(["office_staff_hired"], {}))


func test_an_accusation_that_stands_costs_the_staff_loyalty() -> void:
	assert_eq(int(Accusations.penalty(Accusations.SCANDAL)["staff_loyalty"]), Levers.whole("scandal_penalty_staff_loyalty"))
	assert_eq(int(Accusations.penalty(Accusations.RUMOR)["staff_loyalty"]), Levers.whole("rumor_penalty_staff_loyalty"))
	var full := Accusations.penalty(Accusations.SCANDAL)
	assert_eq(int(Accusations.half_penalty(full)["staff_loyalty"]), int(full["staff_loyalty"]) / 2)


func test_a_law_row_reads_its_staff_loyalty() -> void:
	assert_eq(StatuteBook.staff_loyalty_delta({"staff_loyalty": -3}), -3)
	assert_eq(StatuteBook.staff_loyalty_delta({"staff_loyalty": null}), 0)
	assert_eq(StatuteBook.staff_loyalty_delta({}), 0)


func _members() -> Array:
	return [{"staff_id": "SF01", "role": "Policy Research Assistant"}, {"staff_id": "SF05", "role": "Media Spokesperson"},
		{"staff_id": "SF09", "role": "Media Spokesperson"}]


func test_a_blank_who_reaches_everyone_hired() -> void:
	assert_eq(EventLinks.loyalty_targets("", _members()), ["SF01", "SF05", "SF09"])
	assert_eq(EventLinks.loyalty_targets("", []), [])


func test_a_staff_id_reaches_only_that_person_and_only_when_hired() -> void:
	assert_eq(EventLinks.loyalty_targets("SF05", _members()), ["SF05"])
	assert_eq(EventLinks.loyalty_targets("SF20", _members()), [], "not hired")


func test_a_role_reaches_everyone_in_that_role() -> void:
	assert_eq(EventLinks.loyalty_targets("Media Spokesperson", _members()), ["SF05", "SF09"])


func test_delegate_reaches_the_person_who_was_sent() -> void:
	assert_eq(EventLinks.loyalty_targets("delegate", _members(), "SF09"), ["SF09"])
	assert_eq(EventLinks.loyalty_targets("delegate", _members(), ""), [], "nobody was sent")


func test_a_row_reads_its_who_cell() -> void:
	assert_eq(EventLinks.staff_loyalty_who_of({"staff_loyalty_who": " SF03 "}), "SF03")
	assert_eq(StatuteBook.staff_loyalty_who({}), "")


# EV150 choice C (Aomori coastal bill): the staff member picked to draft it is
# the only one whose Loyalty falls (Cameron, 2026-12-17).
func test_ev150_choice_c_sends_one_person_and_hits_only_them() -> void:
	var row: Dictionary = {}
	for choice in DataDB.event_choices:
		if str(choice.get("event_id")) == "EV150" and str(choice.get("choice")) == "C":
			row = choice
	assert_false(row.is_empty(), "EV150 C exists")
	assert_false(str(row.get("delegate_role", "")).is_empty(), "C asks the player to pick a staff member")
	assert_eq(EventLinks.staff_loyalty_who_of(row), "delegate")
	assert_lt(int(row.get("staff_loyalty", 0)), 0, "the pick loses Loyalty")
	assert_eq(EventLinks.loyalty_targets("delegate", _members(), "SF09"), ["SF09"])
