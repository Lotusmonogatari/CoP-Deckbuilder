extends GutTest
## Rumor! and Scandal! in a run (P21 phase D, 2026-11-29, Cameron): drawing the card, answering it every way, letting it stand, the Rumor! left open and
## its growth, colleagues, and saving. The pool is a small approved fixture; every price and penalty is read from the Balance tab.

var _saved := {}


func before_each() -> void:
	_saved = {"accusers": DataDB.accusers, "claims": DataDB.claims, "outlets": DataDB.outlets}
	DataDB.clear_runtime()
	GameState.start_new_run("PC01")
	GameState.awaiting_new_game = false
	GameState.calendar = {"week": 10, "phase": "work", "hours": 0}
	DataDB.accusers = [
		{"accuser_id": "AC01", "accuser": "Rep A", "title": "Chair", "group": "Fisheries Cooperative", "tracked_org": "BO07"},
		{"accuser_id": "AC02", "accuser": "Rep B", "title": "Chair", "group": "Student Union", "tracked_org": "BO11"},
	]
	DataDB.claims = [
		{"claim_id": "R01", "kind": "Rumor!", "claim_en": "{accuser_full} says {player} slipped.", "fits": ["any"], "target": "Player", "source": "Blunder!"},
		{"claim_id": "R02", "kind": "Rumor!", "claim_en": "{accuser_full} says {colleague} slipped.", "fits": ["any"], "target": "Colleague", "source": "Blunder!"},
		{"claim_id": "S01", "kind": "Scandal!", "claim_en": "{accuser_full} alleges {player} lied, in {outlet}.", "fits": ["any"], "target": "Player", "source": "Blunder!"},
		{"claim_id": "S02", "kind": "Scandal!", "claim_en": "{accuser_full} alleges {colleague} lied.", "fits": ["any"], "target": "Colleague", "source": "Blunder!"},
		{"claim_id": "H01", "kind": "Scandal!", "claim_en": "{accuser_full} has a letter.", "fits": ["any"], "target": "Player", "source": "Hand-made"},
		{"claim_id": "H02", "kind": "Rumor!", "claim_en": "{accuser_full} heard about {colleague}.", "fits": ["any"], "target": "Colleague", "source": "Hand-made"},
	]
	DataDB.outlets = [{"outlet_id": "PR01", "outlet": "The Daily", "reach": "National", "lodges": "Both"}]
	for booster: Dictionary in DataDB.boosters:
		GameState.booster_standing[str(booster["booster_id"])] = 60
	GameState.booster_standing["BO07"] = 10   # the Fisheries Cooperative is the coolest
	GameState.suit_plays = {"10": {"Divisive": 20, "Appeal": 20, "Earnest": 20, "Emotional": 20, "Data Driven": 20}}
	GameState.segment_debits = {}
	GameState.accusations_pending = []
	GameState.accusation_card = {}
	GameState.accusations_open = []
	GameState.claim_history = {}


func after_each() -> void:
	DataDB.accusers = _saved["accusers"]
	DataDB.claims = _saved["claims"]
	DataDB.outlets = _saved["outlets"]


func _queue(kind: String, target: String = "player") -> Dictionary:
	GameState.accusations_pending.append({"kind": kind, "target": target, "source": "blunder", "day": RunCampaign.campaign_today(GameState)})
	return RunAccusations.accusation_next(GameState)


func _option(view: Dictionary, id: String) -> Dictionary:
	for option: Dictionary in view["options"]:
		if str(option["id"]) == id:
			return option
	return {}


# --- Drawing -----------------------------------------------------------------------------------------------------------

func test_the_accuser_speaks_for_the_organization_with_the_lowest_standing() -> void:
	var card := _queue("rumor")
	assert_eq(str(card["org_id"]), "BO07")
	assert_eq(str(card["accuser_id"]), "AC01")
	assert_eq(str(card["claim_id"]), "R01")
	assert_eq(int(card["grow_at"]), Accusations.grow_day(RunCampaign.campaign_today(GameState)), "a player's Rumor! has a day to grow")
	var view := RunAccusations.accusation_view(GameState)
	assert_true(str(view["text"]).contains(Text.say("accusation.accuser_full", {"accuser": "Rep A", "accuser_title": "Chair", "group": "Fisheries Cooperative"})), "the slot is filled: " + str(view["text"]))
	assert_true(str(view["text"]).contains(str(DataDB.player.get("name_en", "x"))))


func test_a_scandal_lists_the_paper_and_has_no_growth_day() -> void:
	var card := _queue("scandal")
	assert_eq(str(card["claim_id"]), "S01")
	assert_eq(int(card["grow_at"]), -1)
	assert_true(str(RunAccusations.accusation_view(GameState)["text"]).contains("The Daily"))


func test_a_pool_with_nothing_approved_makes_no_card_and_the_accusation_is_dropped() -> void:
	DataDB.accusers = []
	assert_true(_queue("rumor").is_empty())
	assert_true(GameState.accusations_pending.is_empty(), "the unusable accusation is gone")
	assert_true(GameState.accusation_card.is_empty())


func test_the_card_is_drawn_once_so_a_reload_shows_the_same_one() -> void:
	var card := _queue("rumor")
	assert_eq(RunAccusations.accusation_next(GameState)["id"], card["id"], "asked again, the same card")
	var saved: Dictionary = GameState.to_save()
	GameState.accusation_card = {}
	GameState.load_save(saved)
	assert_eq(str(GameState.accusation_card.get("claim_id", "")), "R01")


func test_a_hand_made_claim_names_its_kind_and_target() -> void:
	assert_true(RunAccusations.queue_hand_made_accusation(GameState, "H01"))
	assert_eq(str(GameState.accusations_pending[0]["kind"]), "scandal")
	assert_true(RunAccusations.queue_hand_made_accusation(GameState, "H02"))
	assert_eq(str(GameState.accusations_pending[1]["target"]), "colleague")
	assert_false(RunAccusations.queue_hand_made_accusation(GameState, "R01"), "a Blunder! claim is not hand-made")
	assert_false(RunAccusations.queue_hand_made_accusation(GameState, "H99"))
	var card := RunAccusations.accusation_next(GameState)
	assert_eq(str(card["claim_id"]), "H01")


func test_a_hand_made_claim_with_an_accuser_is_always_spoken_by_that_person() -> void:
	DataDB.claims.append({"claim_id": "H07", "kind": "Scandal!", "claim_en": "{accuser_full} says the vote was a betrayal.", "fits": ["any"], "target": "Player", "source": "Hand-made", "accuser": "AC02"})
	for _i in 6:
		GameState.accusation_card = {}
		GameState.accusations_pending.clear()
		assert_true(RunAccusations.queue_hand_made_accusation(GameState, "H07"))
		var card := RunAccusations.accusation_next(GameState)
		assert_eq(str(card["accuser_id"]), "AC02", "the named accuser, whatever the draw would have picked")
		assert_eq(str(card["org_id"]), "BO11", "and that person's organization")


# --- Answering a player's accusation ------------------------------------------------------------------------------------------

func test_answering_with_credibility_clears_it_and_spends_exactly_the_price() -> void:
	_queue("rumor")
	var before := RunCapital.credibility_now(GameState)
	var rep := int(GameState.meta["Reputation"])
	var done := RunAccusations.resolve_accusation(GameState, "credibility")
	assert_true(bool(done["ok"]))
	assert_eq(str(done["outcome"]), "cleared")
	assert_eq(before - RunCapital.credibility_now(GameState), Levers.whole("rumor_answer_credibility"))
	assert_eq(int(GameState.meta["Reputation"]), rep, "cleared: no penalty")
	assert_true(GameState.accusation_card.is_empty())
	assert_true(GameState.accusations_open.is_empty())


func test_a_refused_answer_charges_nothing_and_keeps_the_card() -> void:
	_queue("scandal")
	GameState.suit_plays = {}   # no credibility at all
	var done := RunAccusations.resolve_accusation(GameState, "credibility")
	assert_false(bool(done["ok"]))
	assert_false(str(done["reason"]).is_empty())
	assert_false(GameState.accusation_card.is_empty(), "still waiting")
	assert_false(str(_option(RunAccusations.accusation_view(GameState), "credibility")["refusal"]).is_empty(), "the button says why")


func test_a_half_answer_pays_half_rounded_up_and_takes_half_the_penalty() -> void:
	_queue("scandal")
	var before := RunCapital.credibility_now(GameState)
	var rep := int(GameState.meta["Reputation"])
	var constituency := int(GameState.meta["Constituency support"])
	var standing := int(GameState.booster_standing["BO07"])
	var done := RunAccusations.resolve_accusation(GameState, "half_credibility")
	assert_eq(str(done["outcome"]), "half")
	assert_eq(before - RunCapital.credibility_now(GameState), Accusations.half_price(Levers.whole("scandal_answer_credibility")))
	var full := Accusations.penalty("scandal")
	var half := Accusations.half_penalty(full)
	assert_eq(rep - int(GameState.meta["Reputation"]), mini(rep, int(half["reputation"])))
	assert_eq(constituency - int(GameState.meta["Constituency support"]), mini(constituency, int(half["constituency"])))
	assert_eq(standing - int(GameState.booster_standing["BO07"]), int(half["standing"]))


func test_letting_a_scandal_stand_takes_the_full_penalty_from_all_three() -> void:
	_queue("scandal")
	GameState.meta["Reputation"] = 50
	GameState.meta["Constituency support"] = 50
	var done := RunAccusations.resolve_accusation(GameState, "stand")
	assert_eq(str(done["outcome"]), "stood")
	var full := Accusations.penalty("scandal")
	assert_eq(int(GameState.meta["Reputation"]), 50 - int(full["reputation"]))
	assert_eq(int(GameState.meta["Constituency support"]), 50 - int(full["constituency"]))
	assert_eq(int(GameState.booster_standing["BO07"]), 10 - int(full["standing"]) if 10 >= int(full["standing"]) else 0)
	assert_true(GameState.accusations_open.is_empty(), "a Scandal! does not stay open")
	assert_eq((done["lines"] as Array).size(), 3, "each loss is told")


func test_a_rumor_let_stand_takes_its_penalty_and_stays_open_with_a_countdown() -> void:
	_queue("rumor")
	GameState.meta["Reputation"] = 40
	RunAccusations.resolve_accusation(GameState, "stand")
	assert_eq(int(GameState.meta["Reputation"]), 40 - Levers.whole("rumor_penalty_reputation"))
	assert_eq(GameState.accusations_open.size(), 1)
	var status := RunAccusations.open_rumor_status(GameState)
	assert_eq(int(status["count"]), 1)
	assert_eq(int(status["days"]), Levers.whole("rumor_grow_weeks") * 7)


func test_an_open_rumor_can_still_be_answered_but_the_penalty_is_not_refunded_or_charged_twice() -> void:
	_queue("rumor")
	GameState.meta["Reputation"] = 40
	RunAccusations.resolve_accusation(GameState, "stand")
	var after_penalty := int(GameState.meta["Reputation"])
	assert_true(RunAccusations.reopen_rumor(GameState))
	var view := RunAccusations.accusation_view(GameState)
	assert_true(bool(view["reopened"]))
	assert_true(_option(view, "half_credibility").is_empty(), "a late answer is whole or not at all")
	var done := RunAccusations.resolve_accusation(GameState, "credibility")
	assert_eq(str(done["outcome"]), "cleared")
	assert_eq(int(GameState.meta["Reputation"]), after_penalty, "no refund, no second penalty")
	assert_true(GameState.accusations_open.is_empty(), "answered: it will not grow")


func test_letting_a_reopened_rumor_stand_again_changes_nothing() -> void:
	_queue("rumor")
	GameState.meta["Reputation"] = 40
	RunAccusations.resolve_accusation(GameState, "stand")
	var after_penalty := int(GameState.meta["Reputation"])
	RunAccusations.reopen_rumor(GameState)
	RunAccusations.resolve_accusation(GameState, "stand")
	assert_eq(int(GameState.meta["Reputation"]), after_penalty)
	assert_eq(GameState.accusations_open.size(), 1, "still open, still counting")


func test_an_unanswered_rumor_grows_into_a_scandal_with_the_same_accuser() -> void:
	_queue("rumor")
	var accuser := str(GameState.accusation_card["accuser_id"])
	RunAccusations.resolve_accusation(GameState, "stand")
	GameState.calendar["week"] = int(GameState.calendar["week"]) + Levers.whole("rumor_grow_weeks")
	RunAccusations._grow_open_rumors(GameState)
	assert_true(GameState.accusations_open.is_empty(), "the Rumor! is gone")
	var card := RunAccusations.accusation_next(GameState)
	assert_eq(str(card["kind"]), "scandal")
	assert_eq(str(card["accuser_id"]), accuser, "the same accuser")
	assert_true(bool(card["grew"]))


func test_a_hand_made_rumor_grows_into_the_scandal_the_rule_names() -> void:
	assert_eq(Accusations.grows_into("H01:Reputation<5; H01>H02", "H01"), "H02")
	assert_eq(Accusations.grows_into("H01:Reputation<5; H01>H02", "H06"), "")
	assert_eq(Accusations.grows_into("", ""), "")
	var next := Accusations.grows_into(str(DataDB.get_rule("accusation_triggers", "")), "H01")
	assert_eq(next, "H02", "the workbook's own rule")
	GameState.accusations_open = [{"id": "AQ1", "kind": Accusations.RUMOR, "target": Accusations.TARGET_PLAYER, "claim_id": "H01", "accuser_id": "", "org_id": "",
		"outcome": Accusations.STOOD, "grow_at": RunCampaign.campaign_today(GameState)}]
	RunAccusations._grow_open_rumors(GameState)
	assert_eq(str(GameState.accusations_pending[0]["claim_id"]), next)
	assert_true(GameState.accusations_open.is_empty())


func test_every_hand_made_claim_is_fired_by_something() -> void:
	var fired := str(DataDB.get_rule("accusation_triggers", ""))
	for choice: Dictionary in DataDB.event_choices:
		fired += " " + EventLinks.accusation_of(choice)
	for scene: Dictionary in DataDB.decision_scenes:
		fired += " " + str(scene.get("activates", ""))
	for claim: Dictionary in _saved["claims"]:
		if str(claim.get("source", "")) == Accusations.SOURCE_HAND:
			assert_true(fired.contains(str(claim["claim_id"])), "%s has a trigger" % claim["claim_id"])


func test_low_constituency_support_queues_the_empty_sign_in_book() -> void:
	var triggers := Accusations.parse_triggers(str(DataDB.get_rule("accusation_triggers", ""))).filter(func(t: Dictionary) -> bool: return t["claim_id"] == "H05")
	assert_eq(triggers.size(), 1)
	assert_true(GameState.meta.has(str(triggers[0]["meter"])), "the meter is one the run keeps")
	assert_eq(Accusations.due_triggers(triggers, {str(triggers[0]["meter"]): int(triggers[0]["below"]) - 1}, {}, 100), ["H05"] as Array[String])


func test_an_answered_rumor_never_grows() -> void:
	_queue("rumor")
	RunAccusations.resolve_accusation(GameState, "stand")
	RunAccusations.reopen_rumor(GameState)
	RunAccusations.resolve_accusation(GameState, "credibility")
	GameState.calendar["week"] = int(GameState.calendar["week"]) + 9
	RunAccusations._grow_open_rumors(GameState)
	assert_true(GameState.accusations_pending.is_empty())


func test_a_rumor_not_yet_due_does_not_grow() -> void:
	_queue("rumor")
	RunAccusations.resolve_accusation(GameState, "stand")
	GameState.calendar["week"] = int(GameState.calendar["week"]) + 1
	RunAccusations._grow_open_rumors(GameState)
	assert_eq(GameState.accusations_open.size(), 1)
	assert_true(GameState.accusations_pending.is_empty())


# --- Political Capital and favors ---------------------------------------------------------------------------------------------

func _hire_spokesperson() -> void:
	var row := {}
	for staff_row: Dictionary in DataDB.staff:
		if str(staff_row["role"]) == "Media Spokesperson":
			row = staff_row
	GameState.xp = 2000
	GameState.meta["Funds"] = 1000000
	GameState.staff_recruitment_tier = 5
	assert_eq(RunStaffHire.hire_staff(GameState, str(row["staff_id"])), "")


func test_without_a_media_spokesperson_there_is_no_political_capital_answer() -> void:
	_queue("rumor")
	assert_true(_option(RunAccusations.accusation_view(GameState), "pc").is_empty())
	var done := RunAccusations.resolve_accusation(GameState, "pc")
	assert_false(bool(done["ok"]))
	assert_false(GameState.accusation_card.is_empty())


func test_a_spokesperson_answers_for_political_capital_by_their_tier() -> void:
	_hire_spokesperson()
	_queue("scandal")
	var spokesperson := RunAccusations.accusation_spokesperson(GameState, "scandal")
	assert_eq(int(spokesperson["price"]), RunCapital.pc_price(GameState, Accusations.answer_pc("scandal", int(spokesperson["tier"]))))
	var before := GameState.xp
	var done := RunAccusations.resolve_accusation(GameState, "pc")
	assert_eq(str(done["outcome"]), "cleared")
	assert_eq(before - GameState.xp, int(spokesperson["price"]))


func test_a_half_political_capital_answer_pays_half_the_price_and_takes_half_the_penalty() -> void:
	_hire_spokesperson()
	_queue("rumor")
	var price := int(RunAccusations.accusation_spokesperson(GameState, "rumor")["price"])
	var before := GameState.xp
	GameState.meta["Reputation"] = 40
	var done := RunAccusations.resolve_accusation(GameState, "half_pc")
	assert_eq(str(done["outcome"]), "half")
	assert_eq(before - GameState.xp, Accusations.half_price(price))
	assert_eq(int(GameState.meta["Reputation"]), 40 - int(Accusations.half_penalty(Accusations.penalty("rumor"))["reputation"]))


func test_a_favor_clears_a_rumor_and_halves_a_scandal() -> void:
	GameState.campaign_favors = [{"colleague_id": "OP09", "scene_id": "DS15", "date": 1}]
	_queue("rumor")
	assert_false(_option(RunAccusations.accusation_view(GameState), "favor").is_empty())
	assert_eq(str(RunAccusations.resolve_accusation(GameState, "favor")["outcome"]), "cleared")
	assert_true(GameState.campaign_favors.is_empty(), "the favor is used")
	GameState.campaign_favors = [{"colleague_id": "OP09", "scene_id": "DS15", "date": 1}]
	_queue("scandal")
	assert_eq(str(RunAccusations.resolve_accusation(GameState, "favor")["outcome"]), "half")
	assert_true(GameState.campaign_favors.is_empty())


func test_with_no_favor_owed_there_is_no_favor_button() -> void:
	GameState.campaign_favors = []
	_queue("rumor")
	assert_true(_option(RunAccusations.accusation_view(GameState), "favor").is_empty())


# --- A colleague's accusation -------------------------------------------------------------------------------------------------

func test_a_colleagues_card_offers_lending_or_staying_out() -> void:
	_queue("rumor", "colleague")
	var view := RunAccusations.accusation_view(GameState)
	assert_eq(str(view["target"]), "colleague")
	assert_false(str(view["colleague"]).is_empty())
	assert_false(_option(view, "lend").is_empty())
	assert_false(_option(view, "stay_out").is_empty())
	assert_true(_option(view, "credibility").is_empty())


func test_lending_costs_credibility_adds_a_favor_and_lifts_the_party_members_segment() -> void:
	_queue("scandal", "colleague")
	GameState.segment_debits = {str(DataDB.get_rule("colleague_lend_segment", "")): 30}
	var before := RunCapital.credibility_now(GameState)
	var done := RunAccusations.resolve_accusation(GameState, "lend")
	assert_eq(str(done["outcome"]), "lent")
	var cost := Levers.whole("scandal_answer_credibility")
	var reward := Levers.whole("colleague_lend_reward_scandal")
	var fell := before - RunCapital.credibility_now(GameState)
	assert_between(fell, cost - reward, cost, "credibility fell by the price, less what the segment regained")
	assert_eq(GameState.campaign_favors.size(), 1, "the colleague now owes a favor")
	var segment := str(DataDB.get_rule("colleague_lend_segment", ""))
	assert_false(segment.is_empty(), "the Rules row names the segment")
	assert_eq(int(GameState.segment_debits[segment]), 30 + cost - reward)
	assert_true(GameState.accusation_card.is_empty())


func test_lending_is_refused_without_enough_credibility_and_staying_out_is_free() -> void:
	_queue("scandal", "colleague")
	GameState.suit_plays = {}
	assert_false(bool(RunAccusations.resolve_accusation(GameState, "lend")["ok"]))
	assert_false(GameState.accusation_card.is_empty())
	var done := RunAccusations.resolve_accusation(GameState, "stay_out")
	assert_eq(str(done["outcome"]), "stayed_out")
	assert_true(GameState.campaign_favors.is_empty())


# --- The temporary triggers ----------------------------------------------------------------------------------------------------

func test_a_low_reputation_queues_the_hand_made_claims_at_the_weeks_end_once() -> void:
	GameState.meta["Reputation"] = 3
	RunAccusations._fire_accusation_triggers(GameState)
	var ids := GameState.accusations_pending.map(func(entry: Variant) -> String: return str((entry as Dictionary)["claim_id"]))
	assert_true(ids.has("H01") and ids.has("H06") or ids.has("H01"), "the claims named by the rule are queued where the pool has them")
	var before := GameState.accusations_pending.size()
	RunAccusations._fire_accusation_triggers(GameState)
	assert_eq(GameState.accusations_pending.size(), before, "one already waiting: not queued again")


func test_a_reputation_of_five_or_more_queues_nothing() -> void:
	GameState.meta["Reputation"] = 5
	RunAccusations._fire_accusation_triggers(GameState)
	assert_true(GameState.accusations_pending.is_empty())


func test_a_claims_story_is_told_with_its_names_filled_and_a_blank_one_is_not() -> void:
	(DataDB.claims[2] as Dictionary)["story"] = null
	_queue("scandal")
	assert_eq(str(RunAccusations.accusation_view(GameState)["story"]), "", "no story on this claim")
	GameState.accusation_card = {}
	GameState.accusations_pending = []
	GameState.claim_history = {}   # the same claim may be drawn again
	(DataDB.claims[2] as Dictionary)["story"] = "A driver told {accuser}."
	_queue("scandal")
	assert_eq(str(RunAccusations.accusation_view(GameState)["story"]), "A driver told Rep A.")
