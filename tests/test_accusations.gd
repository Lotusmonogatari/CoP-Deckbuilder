extends GutTest
## Rumor! and Scandal! rules (P21 phase D, 2026-11-29, Cameron): who accuses, what is claimed, in which paper, the prices and penalties, and growth.
## Every number is read from the Balance tab, never typed here.


func _accuser(id: String, org: String, title: String = "Chair") -> Dictionary:
	return {"accuser_id": id, "accuser": "A " + id, "title": title, "group": "G " + org, "tracked_org": org}


func _claim(id: String, kind: String, fits: Array, target: String = "Player", source: String = "Blunder!") -> Dictionary:
	return {"claim_id": id, "kind": kind, "claim_en": "text " + id, "fits": fits, "target": target, "source": source}


# --- Who accuses ---------------------------------------------------------------------------------------------------

func test_only_complete_accusers_can_be_drawn() -> void:
	var rows := [_accuser("AC01", "BO07"), _accuser("AC02", "BO08", ""), {"accuser_id": "AC03", "accuser": "A", "title": "Chair", "group": "G", "tracked_org": null}]
	assert_eq(Accusations.approved_accusers(rows).size(), 1)
	assert_eq(Accusations.organizations_with_accusers(rows), ["BO07"] as Array[String])


func test_the_accusers_pronouns_follow_the_gender_column() -> void:
	var male := Accusations.pronoun_slots(Text.say("accusation.pronouns_male"))
	var female := Accusations.pronoun_slots(Text.say("accusation.pronouns_female"))
	var neutral := Accusations.pronoun_slots(Text.say("accusation.pronouns_neutral"))
	assert_ne(str(male["they"]), str(female["they"]))
	assert_ne(str(male["their"]), str(neutral["their"]))
	assert_eq(Accusations.pronoun_slots("too|few"), {}, "a row that is not four words fills nothing")
	var line := Accusations.fill("{They} said {their} piece to {them}.", female)
	assert_false(line.contains("{"), "every pronoun slot is filled")
	assert_eq(line.substr(0, 1), line.substr(0, 1).to_upper(), "the capitalized slot starts a sentence")


func test_the_organization_is_the_one_with_the_lowest_standing_among_those_with_an_accuser() -> void:
	var standing := {"BO07": 40, "BO08": 12, "BO09": 5, "BO10": 70}
	assert_eq(Accusations.organization(standing, ["BO07", "BO08", "BO10"], 0.5), "BO08", "BO09 is lower but has no approved accuser")
	assert_eq(Accusations.organization(standing, [], 0.5), "")


func test_a_tie_for_the_lowest_standing_is_settled_by_the_roll() -> void:
	var standing := {"BO07": 10, "BO08": 10, "BO09": 50}
	assert_eq(Accusations.organization(standing, ["BO07", "BO08", "BO09"], 0.0), "BO07")
	assert_eq(Accusations.organization(standing, ["BO07", "BO08", "BO09"], 0.99), "BO08")


func test_an_accuser_speaks_for_the_chosen_organization_only() -> void:
	var rows := [_accuser("AC01", "BO07"), _accuser("AC02", "BO08")]
	assert_eq(str(Accusations.pick_accuser(rows, "BO08", 0.3)["accuser_id"]), "AC02")
	assert_true(Accusations.pick_accuser(rows, "BO30", 0.3).is_empty(), "nobody speaks for an organization with no accuser")


# --- What is claimed -----------------------------------------------------------------------------------------------

func test_a_claim_is_of_the_right_kind_source_and_target_and_has_text() -> void:
	var rows := [_claim("R01", "Rumor!", ["any"]), _claim("S01", "Scandal!", ["any"]), _claim("R02", "Rumor!", ["any"], "Colleague"),
		{"claim_id": "R03", "kind": "Rumor!", "claim_en": "", "fits": ["any"], "target": "Player", "source": "Blunder!"}, _claim("H01", "Rumor!", ["any"], "Player", "Hand-made"),
		_claim("R04", "Rumor!", ["any"], "Either")]
	var drawn := {}
	for roll: float in [0.0, 0.3, 0.6, 0.99]:
		drawn[str(Accusations.pick_claim(rows, Accusations.RUMOR, Accusations.TARGET_PLAYER, "Blunder!", [], {}, 100, roll)["claim_id"])] = true
	assert_eq(drawn.keys().size() > 0, true)
	for id: Variant in drawn.keys():
		assert_true(["R01", "R04"].has(id), "%s is not a Rumor! about the player from a Blunder!" % id)
	assert_eq(str(Accusations.pick_claim(rows, Accusations.RUMOR, Accusations.TARGET_COLLEAGUE, "Blunder!", [], {}, 100, 0.0)["claim_id"]), "R02")
	assert_eq(str(Accusations.pick_claim(rows, Accusations.RUMOR, Accusations.TARGET_PLAYER, "Hand-made", [], {}, 100, 0.0)["claim_id"]), "H01")


func test_a_claim_that_fits_what_the_organization_likes_comes_first_then_any_then_anything() -> void:
	var rows := [_claim("R01", "Rumor!", ["fishing"]), _claim("R02", "Rumor!", ["any"]), _claim("R03", "Rumor!", ["labor"])]
	assert_eq(str(Accusations.pick_claim(rows, Accusations.RUMOR, Accusations.TARGET_PLAYER, "Blunder!", ["fishing", "seafood"], {}, 100, 0.9)["claim_id"]), "R01")
	assert_eq(str(Accusations.pick_claim(rows, Accusations.RUMOR, Accusations.TARGET_PLAYER, "Blunder!", ["youth"], {}, 100, 0.9)["claim_id"]), "R02", "no match: an any claim")
	var no_any := [_claim("R01", "Rumor!", ["fishing"]), _claim("R03", "Rumor!", ["labor"])]
	assert_false(Accusations.pick_claim(no_any, Accusations.RUMOR, Accusations.TARGET_PLAYER, "Blunder!", ["youth"], {}, 100, 0.9).is_empty(), "else anything that is left")


func test_a_claim_used_in_the_repeat_window_is_not_drawn_again() -> void:
	var window := Levers.whole("claim_repeat_weeks") * 7
	var rows := [_claim("R01", "Rumor!", ["any"]), _claim("R02", "Rumor!", ["any"])]
	var history := {"R01": 100 - 3}
	for roll: float in [0.0, 0.4, 0.8, 0.99]:
		assert_eq(str(Accusations.pick_claim(rows, Accusations.RUMOR, Accusations.TARGET_PLAYER, "Blunder!", [], history, 100, roll)["claim_id"]), "R02")
	var old := {"R01": 100 - window}
	var seen := {}
	for roll: float in [0.0, 0.99]:
		seen[str(Accusations.pick_claim(rows, Accusations.RUMOR, Accusations.TARGET_PLAYER, "Blunder!", [], old, 100, roll)["claim_id"])] = true
	assert_true(seen.has("R01"), "a claim older than the window may come back")
	assert_eq(Accusations.trimmed_history({"R01": 100 - window, "R02": 100 - 1}, 100), {"R02": 99})


func test_a_scandal_is_printed_only_by_a_national_paper_that_lodges_it() -> void:
	var rows := [{"outlet_id": "PR01", "outlet": "A", "reach": "National", "lodges": "Both"}, {"outlet_id": "PR02", "outlet": "B", "reach": "District", "lodges": "Both"},
		{"outlet_id": "PR03", "outlet": "C", "reach": "National", "lodges": "Rumor!"}, {"outlet_id": "PR04", "outlet": "D", "reach": "District", "lodges": "Rumor!"}]
	for roll: float in [0.0, 0.5, 0.99]:
		assert_eq(str(Accusations.pick_outlet(rows, Accusations.SCANDAL, roll)["outlet_id"]), "PR01", "the only National paper that lodges a Scandal!")
	var seen := {}
	for roll: float in [0.0, 0.3, 0.6, 0.99]:
		seen[str(Accusations.pick_outlet(rows, Accusations.RUMOR, roll)["outlet_id"])] = true
	assert_eq(seen.keys().size(), 4, "a Rumor! can be printed by any of them")
	assert_true(Accusations.pick_outlet([rows[3]], Accusations.SCANDAL, 0.0).is_empty())
	var blank := [{"outlet_id": "PR09", "outlet": "E", "reach": "National", "lodges": null}]
	assert_false(Accusations.pick_outlet(blank, Accusations.SCANDAL, 0.0).is_empty(), "a blank Lodges lodges both")


func test_slots_in_a_claim_are_filled() -> void:
	assert_eq(Accusations.fill("{accuser_full} says {player} met {colleague}.", {"accuser_full": "A, Chair of the G", "player": "P", "colleague": "C"}), "A, Chair of the G says P met C.")


func test_the_draw_is_the_same_for_the_same_seed_counter_and_salt() -> void:
	assert_eq(Accusations.draw(1234, 7, "org"), Accusations.draw(1234, 7, "org"))
	assert_ne(Accusations.draw(1234, 7, "org"), Accusations.draw(1234, 7, "claim"))
	assert_ne(Accusations.draw(1234, 7, "org"), Accusations.draw(1234, 8, "org"))


# --- Prices and penalties ---------------------------------------------------------------------------------------------

func test_answer_prices_are_the_balance_rows_and_a_half_answer_rounds_up() -> void:
	assert_eq(Accusations.answer_credibility(Accusations.RUMOR), Levers.whole("rumor_answer_credibility"))
	assert_eq(Accusations.answer_credibility(Accusations.SCANDAL), Levers.whole("scandal_answer_credibility"))
	for tier in 3:
		assert_eq(Accusations.answer_pc(Accusations.RUMOR, tier), Levers.whole("rumor_answer_xp_tier_%d" % tier))
		assert_eq(Accusations.answer_pc(Accusations.SCANDAL, tier), Levers.whole("scandal_answer_xp_tier_%d" % tier))
	assert_lt(Accusations.answer_pc(Accusations.SCANDAL, 2), Accusations.answer_pc(Accusations.SCANDAL, 0), "a higher tier is cheaper")
	assert_eq(Accusations.half_price(21), 11)
	assert_eq(Accusations.half_price(20), 10)
	assert_eq(Accusations.half_price(0), 0)


func test_a_rumor_costs_reputation_and_standing_and_a_scandal_adds_constituency_support() -> void:
	var rumor := Accusations.penalty(Accusations.RUMOR)
	assert_eq(int(rumor["constituency"]), 0)
	assert_eq(int(rumor["reputation"]), Levers.whole("rumor_penalty_reputation"))
	assert_eq(int(rumor["standing"]), Levers.whole("rumor_penalty_standing"))
	var scandal := Accusations.penalty(Accusations.SCANDAL)
	assert_eq(int(scandal["constituency"]), Levers.whole("scandal_penalty_constituency"))
	assert_eq(int(scandal["reputation"]), Levers.whole("scandal_penalty_reputation"))
	assert_eq(int(scandal["standing"]), Levers.whole("scandal_penalty_standing"))
	assert_gt(int(scandal["reputation"]), int(rumor["reputation"]))


func test_half_a_penalty_rounds_toward_the_player() -> void:
	assert_eq(Accusations.half_penalty({"constituency": 10, "reputation": 5, "standing": 7, "staff_loyalty": 5}), {"constituency": 5, "reputation": 2, "standing": 3, "staff_loyalty": 2})


# --- Growth ---------------------------------------------------------------------------------------------------------

func test_an_unanswered_rumor_grows_after_the_balance_weeks_and_no_other_accusation_does() -> void:
	var lodged := 200
	var grow_at := Accusations.grow_day(lodged)
	assert_eq(grow_at, lodged + Levers.whole("rumor_grow_weeks") * 7)
	var rumor := {"kind": "rumor", "target": "player", "grow_at": grow_at, "outcome": "stood"}
	assert_false(Accusations.grows(rumor, grow_at - 1))
	assert_true(Accusations.grows(rumor, grow_at))
	assert_eq(Accusations.days_left(rumor, grow_at - 3), 3)
	assert_eq(Accusations.days_left(rumor, grow_at + 5), 0)
	assert_false(Accusations.grows({"kind": "scandal", "target": "player", "grow_at": -1, "outcome": "stood"}, grow_at + 9))
	assert_false(Accusations.grows({"kind": "rumor", "target": "colleague", "grow_at": grow_at, "outcome": ""}, grow_at + 9))
	assert_false(Accusations.grows({"kind": "rumor", "target": "player", "grow_at": grow_at, "outcome": "cleared"}, grow_at + 9), "an answered Rumor! does not grow")


# --- Hand-made triggers (temporary) ---------------------------------------------------------------------------------------

func test_the_trigger_rule_reads_claim_meter_and_number() -> void:
	var triggers := Accusations.parse_triggers("H01:Reputation<5; H06:Reputation<5")
	assert_eq(triggers.size(), 2)
	assert_eq(triggers[0], {"claim_id": "H01", "meter": "Reputation", "below": 5})
	assert_eq(Accusations.parse_triggers("nonsense; H02:Funds<x; :Funds<3").size(), 0, "a piece that does not read that way is skipped")
	assert_eq(Accusations.parse_triggers("").size(), 0)


func test_a_trigger_is_due_only_while_the_meter_is_under_its_number_and_outside_the_repeat_window() -> void:
	var triggers := Accusations.parse_triggers("H01:Reputation<5; H06:Reputation<5")
	assert_eq(Accusations.due_triggers(triggers, {"Reputation": 4}, {}, 100), ["H01", "H06"] as Array[String])
	assert_eq(Accusations.due_triggers(triggers, {"Reputation": 5}, {}, 100).size(), 0, "5 is not under 5")
	assert_eq(Accusations.due_triggers(triggers, {"Reputation": 0}, {"H01": 100 - 3}, 100), ["H06"] as Array[String], "H01 was lodged a few days ago")
	var old := 100 - Levers.whole("claim_repeat_weeks") * 7
	assert_eq(Accusations.due_triggers(triggers, {"Reputation": 0}, {"H01": old}, 100), ["H01", "H06"] as Array[String], "a claim older than the window may fire again")
