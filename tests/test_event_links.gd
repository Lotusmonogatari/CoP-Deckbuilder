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
	assert_eq(EventLinks.wage_hold_weeks_of({}), 0)
	assert_false(EventLinks.has_links({"accusation": null}))


func test_reads_filled_cells() -> void:
	var choice := {"accusation": " H09 ", "staff_loyalty": -4, "wage_hold_weeks": 2}
	assert_eq(EventLinks.accusation_of(choice), "H09")
	assert_eq(EventLinks.staff_loyalty_of(choice), -4)
	assert_eq(EventLinks.wage_hold_weeks_of(choice), 2)
	assert_true(EventLinks.has_links(choice))


func test_a_held_week_pays_nobody() -> void:
	var held := EventLinks.held_settlement([{"staff_id": "SF01"}, {"staff_id": "SF02"}])
	assert_eq(held["spent"], 0)
	assert_eq(held["paid"], [])
	assert_eq(held["missed"], ["SF01", "SF02"])


func test_a_choice_with_an_accusation_queues_that_claim() -> void:
	var claim_id := ""
	for claim: Dictionary in DataDB.claims:
		if str(claim.get("source", "")) == "Hand-made":
			claim_id = str(claim.get("claim_id", ""))
			break
	assert_false(claim_id.is_empty(), "the data holds a hand-made claim")
	var before := GameState.accusations_pending.size()
	GameState._apply_event_links({"accusation": claim_id})
	assert_eq(GameState.accusations_pending.size(), before + 1)
	assert_eq(str(GameState.accusations_pending[before].get("claim_id", "")), claim_id)


func test_the_office_staff_needs_word() -> void:
	assert_true(CampaignMoments.needs_met(["office_staff_hired"], {"office_staff": true}))
	assert_false(CampaignMoments.needs_met(["office_staff_hired"], {"office_staff": false}))
	assert_false(CampaignMoments.needs_met(["office_staff_hired"], {}))
