class_name RunCampaign
extends RefCounted
## The campaign on the run (P20 phase B, 2026-11-26, Cameron): the Campaign Office, its donations, van and staff, candidate selection, polls, elections, and the moments between.
## Moved out of GameState.gd on 2026-12-23 (phase 6 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## The rules are in CampaignOffice, ElectionStrength and friends (scripts/rules/); every function here takes `gs`, the GameState autoload, which still owns the run's fields.


static func campaign_office_open(gs: Node) -> bool:
	return gs.venues_opened.has(gs.CAMPAIGN_VENUE)


static func campaign_today(gs: Node) -> int:
	return WeekCalendar.today_number(gs.calendar, RunCalendar.calendar_config(gs))


## "" while the player's own campaign is open; "stepped_aside" from the Banners date of a cycle the player does not run in; "not_selected" once the
## Candidate Selection Committee has turned the player down for the cycle ahead.
static func campaign_locked(gs: Node) -> String:
	var info: Dictionary = gs.election_phase()
	if not bool(info["player_runs"]):
		return "stepped_aside" if str(info["phase"]) != ElectionCycle.BUILDING else ""
	if str(selection_of(gs, str(info["cycle_id"])).get("outcome", "")) == Selection.NOT_SELECTED:
		return "not_selected"
	return ""


## What CampaignOffice reads: the run's readings for today.
static func campaign_state(gs: Node) -> Dictionary:
	var constituency: Array[String] = []
	for booster: Dictionary in DataDB.boosters:
		if str(booster.get("tier", "")) == "Constituency":
			constituency.append(str(booster.get("booster_id", "")))
	var penalty: Array[String] = []
	for id: String in str(DataDB.get_rule("campaign_van_speech_penalty_orgs", "")).split(";"):
		if not id.strip_edges().is_empty():
			penalty.append(id.strip_edges())
	return {"office_open": campaign_office_open(gs), "locked": campaign_locked(gs), "work_hours_left": 0 if RunCalendar.in_weekend(gs) else RunCalendar.work_hours_left(gs),
		"actions_this_week": gs.campaign_actions_week, "phase": str(gs.election_phase()["phase"]), "xp": gs.xp, "campaign_fund": gs.campaign_fund,
		"van_tier": gs.campaign_van_tier, "staff": gs.campaign_staff_hired, "date": campaign_today(gs), "penalty_orgs": penalty,
		"voters_org": str(DataDB.get_rule("campaign_van_voters_org", "")), "constituency_orgs": constituency}


## Why a campaign action cannot be taken now, in words, or "".
static func campaign_refusal(gs: Node, kind: String) -> String:
	if RunLevel.is_in_level(gs):
		return Text.say("campaign.reason.in_level")
	var verdict := CampaignOffice.can_act(kind, campaign_state(gs))
	return "" if bool(verdict["ok"]) else Text.say(str(verdict["reason_key"]))


## Takes a campaign action: {ok, reason, result, lines}. `target_org` is the organization the letters go to. The hours, the Political Capital,
## the campaign fund, standing and awareness all move here, once.
## During the campaign `area_id` is the area the action warms (the coldest one when none is named).
static func campaign_act(gs: Node, kind: String, target_org: String = "", area_id: String = "") -> Dictionary:
	var why := campaign_refusal(gs, kind)
	if why.is_empty() and kind == CampaignOffice.LETTERS and target_org.is_empty():
		why = Text.say("campaign.reason.pick_org")
	if not why.is_empty():
		return {"ok": false, "reason": why, "result": {}, "lines": []}
	var result := CampaignOffice.resolve(kind, campaign_state(gs), target_org)
	gs.spend_hours(int(result["hours"]))
	if int(result["xp_spent"]) > 0:
		RunMeta._move_xp(gs, -int(result["xp_spent"]))
	gs.campaign_capital = CampaignOffice.capital_after_spend(gs.campaign_capital, int(result["xp_spent"]))
	gs.campaign_fund -= int(result["fund_spent"])
	var lines: Array[String] = []
	if int(result["fund_gain"]) > 0:
		var income := CampaignOffice.fund_after_income(gs.campaign_fund, int(result["fund_gain"]))
		gs.campaign_fund = int(income["fund"])
		lines.append(Text.say("campaign.result.fund_gain", {"yen": int(result["fund_gain"]) - int(income["lost"])}))
		if int(income["lost"]) > 0:
			lines.append(Text.say("campaign.result.fund_lost", {"yen": int(income["lost"])}))
	for org: String in (result["standing"] as Dictionary).keys():
		var delta := int((result["standing"] as Dictionary)[org])
		RunMeta._under_cause(gs, Text.say("record.cause_campaign"), func() -> void: RunMeta._apply_booster_delta(gs, org, delta))
		lines.append(Text.say("campaign.result.standing", {"org": str(DataDB.get_booster(org).get("name_en", org)), "delta": "%+d" % delta}))
	if int(result["district"]) != 0:
		RunAwareness.apply_delta(gs, "district", int(result["district"]))
		lines.append(Text.say("campaign.result.district", {"delta": "%+d" % int(result["district"])}))
	if int(result["national"]) != 0:
		RunAwareness.apply_delta(gs, "national", int(result["national"]))
		lines.append(Text.say("campaign.result.national", {"delta": "%+d" % int(result["national"])}))
	if int(result["capital_gained"]) > 0:
		lines.append(Text.say("campaign.result.capital", {"count": int(result["capital_gained"])}))
	if RunStreet.campaigning(gs):
		var warmed := area_id if not area_id.is_empty() else RunStreet.coldest(gs)
		var moved := RunStreet.warm(gs, warmed, area_warmth_of(kind), RunStreet.CAUSE_ACTION)
		lines.append(Text.say("campaign.result.area", {"area": StreetViews.area_name(warmed), "delta": "%+d" % roundi(moved),
			"band": StreetViews.band_name(AreaWarmth.band(RunStreet.warmth(gs, warmed)))}))
	gs.campaign_actions_week += 1
	if kind == CampaignOffice.VAN:
		gs.van_speech_done = true
	_count_challenges(gs, kind)
	return {"ok": true, "reason": "", "result": result, "lines": lines}


## The Area Warmth an action gives one area during the campaign.
static func area_warmth_of(kind: String) -> float:
	match kind:
		CampaignOffice.FUNDRAISE: return Levers.num("campaign_area_warmth_fundraise")
		CampaignOffice.LETTERS: return Levers.num("campaign_area_warmth_letters")
		CampaignOffice.MAILINGS: return Levers.num("campaign_area_warmth_mailings")
	return Levers.num("campaign_area_warmth_van")


## What an action would do right now, before it is taken (the same numbers campaign_act applies): CampaignOffice.resolve's Dictionary.
static func campaign_preview(gs: Node, kind: String, target_org: String = "") -> Dictionary:
	return CampaignOffice.resolve(kind, campaign_state(gs), target_org)


## The amounts the District office's Donate button offers (Rules campaign_donate_steps, semicolons).
static func campaign_donate_steps(gs: Node) -> Array[int]:
	var steps: Array[int] = []
	for piece: String in str(DataDB.get_rule("campaign_donate_steps", "")).split(";"):
		if piece.strip_edges().is_valid_int():
			steps.append(int(piece.strip_edges()))
	return steps


## Whether the Donate button shows: at the District office, with the Campaign Office open and the player's own campaign open.
static func campaign_donate_visible(gs: Node) -> bool:
	return gs.office_location == Offices.DISTRICT and campaign_office_open(gs) and campaign_locked(gs).is_empty()


## Why Donate cannot be used from the Campaign Office now, or "" (Cameron, 2026-11-30: Donate lives in the Campaign Office, not on the Office home screen).
static func campaign_donate_refusal(gs: Node) -> String:
	if gs.office_location != Offices.DISTRICT:
		return Text.say("campaign.reason.not_district")
	if not campaign_office_open(gs):
		return Text.say("campaign.reason.office_closed")
	if not campaign_locked(gs).is_empty():
		return Text.say("campaign.reason.not_running")
	return ""


## Moves `amount` of the player's Funds into the campaign fund, one way: "" when done, else why not.
static func campaign_donate(gs: Node, amount: int) -> String:
	if not campaign_donate_visible(gs):
		return Text.say("campaign.reason.not_district")
	if amount <= 0:
		return Text.say("campaign.donate.choose")
	if int(gs.meta.get("Funds", 0)) < amount:
		return Text.say("campaign.reason.no_funds")
	RunMeta._move_meta(gs, "Funds", -amount)
	gs.campaign_fund = int(CampaignOffice.fund_after_income(gs.campaign_fund, amount)["fund"])
	return ""


## What the next van step costs from the campaign fund (buying it, then tier 1, then tier 2), or -1 at the top.
static func campaign_van_next_cost(gs: Node) -> int:
	var next: Variant = gs.campaign_van_tier + 1
	return Levers.whole("campaign_van_tier_%d_cost" % next) if next <= 2 else -1


static func campaign_van_refusal(gs: Node) -> String:
	if not campaign_office_open(gs) or not campaign_locked(gs).is_empty():
		return Text.say("campaign.reason.office_closed")
	if campaign_van_next_cost(gs) < 0:
		return Text.say("campaign.reason.van_max")
	if gs.campaign_fund < campaign_van_next_cost(gs):
		return Text.say("campaign.reason.no_fund")
	return ""


static func campaign_buy_van(gs: Node) -> String:
	var why := campaign_van_refusal(gs)
	if not why.is_empty():
		return why
	gs.campaign_fund -= campaign_van_next_cost(gs)
	gs.campaign_van_tier += 1
	return ""


static func campaign_member(gs: Node, staff_id: String) -> Dictionary:
	for member: Variant in gs.campaign_staff_hired:
		if str((member as Dictionary).get("staff_id", "")) == staff_id:
			return member as Dictionary
	return {}


## Every Campaign Staff row with what the player can do about it: [{row, member, available}] in the tab's order.
static func campaign_staff_rows(gs: Node) -> Array:
	var out: Array = []
	for row: Dictionary in DataDB.campaign_staff:
		out.append({"row": row, "member": campaign_member(gs, str(row["staff_id"])),
			"available": CampaignStaff.available(row, campaign_office_open(gs), gs.campaign_staff_unlocked)})
	return out


static func _campaign_row(gs: Node, staff_id: String) -> Dictionary:
	for row: Dictionary in DataDB.campaign_staff:
		if str(row["staff_id"]) == staff_id:
			return row
	return {}


static func campaign_hire_refusal(gs: Node, staff_id: String) -> String:
	var row := _campaign_row(gs, staff_id)
	if row.is_empty() or not CampaignStaff.available(row, campaign_office_open(gs), gs.campaign_staff_unlocked):
		return Text.say("campaign.reason.not_available")
	if not campaign_locked(gs).is_empty():
		return Text.say("campaign.office.locked_stepped_aside")
	if not campaign_member(gs, staff_id).is_empty():
		return Text.say("campaign.reason.already_hired")
	if not CampaignStaff.can_hire_on(campaign_today(gs), DataDB.election_cycles, campaign_office_open(gs)):
		return Text.say("campaign.reason.hire_blocked")
	var cost := CampaignStaff.hire_cost()
	if gs.campaign_capital < int(cost["capital"]):
		return Text.say("campaign.reason.no_capital")
	if gs.campaign_fund < int(cost["yen"]):
		return Text.say("campaign.reason.no_fund")
	return ""


static func campaign_hire(gs: Node, staff_id: String) -> String:
	var why := campaign_hire_refusal(gs, staff_id)
	if not why.is_empty():
		return why
	var cost := CampaignStaff.hire_cost()
	gs.campaign_capital -= int(cost["capital"])
	gs.campaign_fund -= int(cost["yen"])
	gs.campaign_staff_hired.append(CampaignStaff.hire(_campaign_row(gs, staff_id)))
	gs.campaign_staff_weeks[staff_id] = 0
	return ""


static func campaign_upgrade_refusal(gs: Node, staff_id: String) -> String:
	var member := campaign_member(gs, staff_id)
	if member.is_empty():
		return Text.say("campaign.reason.not_hired")
	var row := _campaign_row(gs, staff_id)
	var tier := int(member.get("tier", 0))
	if tier >= CampaignStaff.highest_tier(row):
		return Text.say("campaign.reason.top_tier")
	var cost := CampaignStaff.upgrade_cost(tier)
	if gs.campaign_capital < int(cost["capital"]):
		return Text.say("campaign.reason.no_capital")
	if gs.campaign_fund < int(cost["yen"]):
		return Text.say("campaign.reason.no_fund")
	return ""


static func campaign_upgrade(gs: Node, staff_id: String) -> String:
	var why := campaign_upgrade_refusal(gs, staff_id)
	if not why.is_empty():
		return why
	var member := campaign_member(gs, staff_id)
	var cost := CampaignStaff.upgrade_cost(int(member.get("tier", 0)))
	gs.campaign_capital -= int(cost["capital"])
	gs.campaign_fund -= int(cost["yen"])
	var next := CampaignStaff.upgraded(member, _campaign_row(gs, staff_id))
	gs.campaign_staff_hired[gs.campaign_staff_hired.find(member)] = next
	return ""


## How closely the player's votes match their own party, 0 to 100 (PartyAlignment): floor-vote bills and composed bills both carry positions.
static func party_alignment(gs: Node) -> int:
	var bills := {}
	for law: Variant in gs.statute_book:
		var bill_id := str((law as Dictionary).get("bill_id", ""))
		var bill: Dictionary = DataDB.floor_votes.get(bill_id, {})
		if bill.is_empty():
			for entry: Variant in gs.patron_composed.values():
				var composed: Dictionary = (entry as Dictionary).get("bill", {})
				if str(composed.get("bill_id", "")) == bill_id:
					bill = composed
		bills[bill_id] = bill
	return PartyAlignment.score(gs.statute_book, bills, RunParties.own_party_id(gs), Levers.num("party_salience_reference"))


## The campaign's part of a week's end, after the dues and the staff wages and before the strength step: campaign staff wages from the fund,
## Loyalty, capital fading, and the week's action count back to zero. Returns lines for the new-week popup.
static func _settle_campaign_week(gs: Node) -> Array[String]:
	var lines: Array[String] = []
	if not gs.campaign_staff_hired.is_empty():
		var settled := CampaignStaff.settle_week(gs.campaign_staff_hired, gs.campaign_fund)
		gs.campaign_fund -= int(settled["spent"])
		if int(settled["spent"]) > 0:
			lines.append(Text.say("campaign.week.wages", {"yen": int(settled["spent"])}))
		var leaving: Array = []
		for member: Variant in gs.campaign_staff_hired.duplicate():
			var staff := member as Dictionary
			var id := str(staff.get("staff_id", ""))
			var row := _campaign_row(gs, id)
			var name := str(row.get("name", id))
			var paid := (settled["paid"] as Array).has(id)
			var weeks := int(gs.campaign_staff_weeks.get(id, 0)) + 1
			gs.campaign_staff_weeks[id] = weeks
			var change := StaffLoyalty.weekly_total(paid, 0, StaffLoyalty.tenure_gain(weeks),
				StaffLoyalty.pride_gain(int(staff.get("tier", 0)), int(row.get("starting_tier", 0))), 0)
			var outcome := StaffLoyalty.after_week(clampi(int(staff.get("loyalty", 0)) + change, 0, 100), not paid, int(staff.get("tier", 0)), int(row.get("starting_tier", 0)))
			var updated := staff.duplicate()
			updated["loyalty"] = int(outcome["loyalty"])
			if bool(outcome["rank_lost"]):
				updated["tier"] = maxi(int(row.get("starting_tier", 0)), int(staff.get("tier", 0)) - 1)
				lines.append(Text.say("campaign.week.rank_lost", {"name": name}))
			if not paid:
				lines.append(Text.say("campaign.week.missed", {"name": name}))
			gs.campaign_staff_hired[gs.campaign_staff_hired.find(member)] = updated
			if bool(outcome["quits"]):
				leaving.append(updated)
				lines.append(Text.say("campaign.week.quit", {"name": name}))
		for gone: Variant in leaving:
			gs.campaign_staff_hired.erase(gone)
	var faded := CampaignOffice.capital_after_week(gs.campaign_capital)
	if faded < gs.campaign_capital:
		lines.append(Text.say("campaign.week.faded", {"count": gs.campaign_capital - faded}))
	gs.campaign_capital = faded
	gs.campaign_actions_week = 0
	gs.campaign_moments_week = 0
	return lines


## Every campaign staff member goes home the day after an Election Day (no firing cost). `from_day` and `to_day` are the day numbers before
## and after the week's end moved the calendar. Returns a line for the new-week popup, or none.
static func _campaign_after_election(gs: Node, from_day: int, to_day: int) -> Array[String]:
	if gs.campaign_staff_hired.is_empty() or not ElectionCycle.passed_between(from_day, to_day, DataDB.election_cycles):
		return []
	gs.campaign_staff_hired = CampaignStaff.after_leaving(gs.campaign_staff_hired)
	gs.campaign_staff_weeks = {}
	return [Text.say("campaign.staff.left")]


## The phase banner the Office should show now, or {}: {key, pages, cycle_id}. Banners of War Rising (then Mustering the War Campaign) on the
## Banners date, Gladiators of War Unleashed on Campaign Open and Sengoku no Hi on Election Day; a banner missed (the date passed mid-week) shows
## the next time the Office opens. None in the cycle the player does not run in. A banner already shown is never due again.
static func campaign_banner_due(gs: Node) -> Dictionary:
	var info: Dictionary = gs.election_phase()
	if str(info["cycle_id"]).is_empty() or not bool(info["player_runs"]):
		return {}
	var today := campaign_today(gs)
	var latest := {}
	for phase: String in [ElectionCycle.ANNOUNCEMENT, ElectionCycle.CAMPAIGN, ElectionCycle.ELECTION_DAY]:
		var start := ElectionCycle.start_of(phase, today, DataDB.election_cycles)
		if start >= 0 and today >= start:
			latest = {"key": "%s:%s" % [info["cycle_id"], phase], "phase": phase}
	if latest.is_empty() or gs.campaign_banners_shown.has(str(latest["key"])):
		return {}
	var pages: Array[String] = [str(latest["phase"])]
	if str(latest["phase"]) == ElectionCycle.ANNOUNCEMENT:
		pages.append(ElectionCycle.MUSTERING)
	return {"key": str(latest["key"]), "pages": pages, "cycle_id": str(info["cycle_id"])}


## Remembers a banner as shown (and the ones before it in the cycle, so a late save does not show three in a row).
static func campaign_banner_shown(gs: Node, key: String) -> void:
	if not gs.campaign_banners_shown.has(key):
		gs.campaign_banners_shown.append(key)
	var cycle := key.get_slice(":", 0)
	var order: Array[String] = [ElectionCycle.ANNOUNCEMENT, ElectionCycle.CAMPAIGN, ElectionCycle.ELECTION_DAY]
	var at := order.find(key.get_slice(":", 1))
	for i in range(0, maxi(at, 0)):
		var earlier := "%s:%s" % [cycle, order[i]]
		if not gs.campaign_banners_shown.has(earlier):
			gs.campaign_banners_shown.append(earlier)


## What the Needs words read: whether the office is open, a van is owned, a van speech was ever given, anyone is hired and anyone is free.
static func campaign_facts(gs: Node) -> Dictionary:
	var today := campaign_today(gs)
	return {"office_open": campaign_office_open(gs), "van": gs.campaign_van_tier >= 0, "van_speech_done": gs.van_speech_done,
		"office_staff": not RunStaffPay.staff_members(gs).is_empty(), "staff_hired": not gs.campaign_staff_hired.is_empty(), "staff_free": not CampaignStaff.best_free(gs.campaign_staff_hired, today).is_empty()}


## The Random Campaign Moment! scene to open today, as its event ID, or "". One is drawn at most once a day, by weight, from the scenes the phase,
## the office, the needs and the cooldowns allow, while the week's budget lasts; it stays the answer until the player has answered it. The draw
## uses the run's seed and the day, so a reload draws the same scene. Never in a level, in a weekend, or when its hours would not fit.
static func campaign_moment_due(gs: Node) -> String:
	if RunLevel.is_in_level(gs) or OS.has_environment("COP_NO_RANDOM_EVENTS"):
		return ""
	if not gs.campaign_moment_open.is_empty():
		return str(DecisionScenes.find(DataDB.decision_scenes, gs.campaign_moment_open).get("event_id", ""))
	var today := campaign_today(gs)
	if gs.campaign_draw_day == today or not campaign_office_open(gs) or RunCalendar.in_weekend(gs):
		return ""
	gs.campaign_draw_day = today
	var info: Dictionary = gs.election_phase()
	var phase := str(info["phase"])
	if gs.campaign_moments_week >= CampaignMoments.weekly_budget(phase):
		return ""
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(("%d|%d" % [gs.run_seed, today]).hash())
	var party := DataDB.get_party(str(DataDB.player.get("party", "")))
	var colleague := CampaignMoments.pick_colleague(DataDB.opponents, party, rng.randf())
	var context := {"phase": phase, "office": gs.office_location, "locked": campaign_locked(gs), "facts": campaign_facts(gs), "colleague": not colleague.is_empty()}
	var fitting: Array = []
	for scene: Dictionary in CampaignMoments.eligible(DataDB.decision_scenes, gs.decision_log, gs.scene_cooldowns, today, context):
		if EventEngine.hours_of(RunScenes.get_event(gs, str(scene.get("event_id", "")))) <= RunCalendar.work_hours_left(gs):
			fitting.append(scene)
	var drawn := CampaignMoments.draw(fitting, phase, rng.randf())
	if drawn.is_empty():
		return ""
	gs.campaign_moment_open = str(drawn.get("scene_id", ""))
	if str(drawn.get("speaker", "")) == CampaignMoments.COLLEAGUE:
		gs.scene_colleagues[gs.campaign_moment_open] = colleague
	return str(drawn.get("event_id", ""))


## {scene_id: "challenge_met" | "challenge_failed"} for each challenge that has been decided.
static func challenge_outcomes(gs: Node) -> Dictionary:
	var out := {}
	var today := campaign_today(gs)
	for challenge: Variant in gs.campaign_challenges:
		var verdict := CampaignMoments.verdict(challenge as Dictionary, today)
		if not verdict.is_empty():
			out[str((challenge as Dictionary).get("scene_id", ""))] = verdict
	# A scene that started a Floor Vote is "law_passed" for its follow-ups once that bill stands as a passed law (2026-12-15).
	for scene: Dictionary in DataDB.decision_scenes:
		var bill_id := DecisionScenes.vote_started_by(scene)
		if not bill_id.is_empty() and _law_has_passed(gs, bill_id):
			out[str(scene.get("scene_id", ""))] = DecisionScenes.LAW_PASSED
	# A scene that unlocked a level is "level_played" for its follow-ups once that level has been played, win or loss (2026-12-17).
	for scene: Dictionary in DataDB.decision_scenes:
		var unlocked := DecisionScenes.level_unlocked_by(scene)
		if not unlocked.is_empty() and gs.level_last_completed_at.has(unlocked):
			out[str(scene.get("scene_id", ""))] = DecisionScenes.LEVEL_PLAYED
	return out


## True when the statute book holds a passed vote on this bill.
static func _law_has_passed(gs: Node, bill_id: String) -> bool:
	for law: Dictionary in gs.statute_book:
		if str(law.get("bill_id", "")) == bill_id and bool(law.get("passed", false)):
			return true
	return false


## A campaign action was taken: each open challenge for that activity counts it (inside its window).
static func _count_challenges(gs: Node, kind: String) -> void:
	var today := campaign_today(gs)
	for i in gs.campaign_challenges.size():
		var challenge: Variant = gs.campaign_challenges[i] as Dictionary
		var activity := _activity_of_kind(gs, str(challenge.get("activity", "")))
		if activity == kind:
			gs.campaign_challenges[i] = CampaignMoments.counted(challenge, str(challenge.get("activity", "")), today)


## The campaign action kind a Venue Activities row (CM01..CM04) stands for.
static func _activity_of_kind(gs: Node, activity_id: String) -> String:
	return str(RunVenues.venue_activity(gs, activity_id).get("kind", ""))


## Whether an event choice is shown at all: its Needs words (the campaign's) must hold.
static func choice_visible(gs: Node, choice: Dictionary) -> bool:
	return CampaignMoments.needs_met(CampaignMoments.words(choice.get("needs")), campaign_facts(gs))


## Why a campaign choice cannot be taken, or "": the campaign fund cannot cover its cost, the Funds cannot cover a donation, nobody is free to lend.
static func campaign_choice_refusal(gs: Node, choice: Dictionary) -> String:
	var fund_delta := int(choice.get("campaign_fund_delta", 0)) if choice.get("campaign_fund_delta") != null else 0
	if fund_delta < 0 and gs.campaign_fund < -fund_delta:
		return Text.say("campaign.reason.no_fund")
	var donate := int(choice.get("donate_funds", 0)) if choice.get("donate_funds") != null else 0
	if donate > 0 and int(gs.meta.get("Funds", 0)) < donate:
		return Text.say("campaign.reason.no_funds")
	var lend := int(choice.get("lend_weeks", 0)) if choice.get("lend_weeks") != null else 0
	if lend > 0 and CampaignStaff.best_free(gs.campaign_staff_hired, campaign_today(gs)).is_empty():
		return Text.say("campaign.reason.no_staff_free")
	return ""


## The campaign side of an answered scene: the choice's fund change, donation, lending and favor, and the bookkeeping of a Campaign Moment!
## (the week's count, the cooldown, the open draw cleared). Returns the lines that tell the player.
static func _campaign_scene_answered(gs: Node, scene: Dictionary, choice: Dictionary, _letter: String) -> Array[String]:
	var lines: Array[String] = []
	var scene_id := str(scene.get("scene_id", ""))
	var today := campaign_today(gs)
	var fund_delta := int(choice.get("campaign_fund_delta", 0)) if choice.get("campaign_fund_delta") != null else 0
	if fund_delta < 0:
		gs.campaign_fund -= mini(gs.campaign_fund, -fund_delta)
		lines.append(Text.say("campaign.effect.fund", {"change": WeekPaymentsView.yen(fund_delta)}))
	elif fund_delta > 0:
		var income := CampaignOffice.fund_after_income(gs.campaign_fund, fund_delta)
		gs.campaign_fund = int(income["fund"])
		lines.append(Text.say("campaign.effect.fund", {"change": "+" + WeekPaymentsView.yen(fund_delta - int(income["lost"]))}))
	var donate := int(choice.get("donate_funds", 0)) if choice.get("donate_funds") != null else 0
	if donate > 0 and int(gs.meta.get("Funds", 0)) >= donate:
		RunMeta._move_meta(gs, "Funds", -donate)
		gs.campaign_fund = int(CampaignOffice.fund_after_income(gs.campaign_fund, donate)["fund"])
		lines.append(Text.say("campaign.effect.donated", {"yen": donate}))
	var lend := int(choice.get("lend_weeks", 0)) if choice.get("lend_weeks") != null else 0
	if lend > 0:
		var member := CampaignStaff.best_free(gs.campaign_staff_hired, today)
		if not member.is_empty():
			gs.campaign_staff_hired[gs.campaign_staff_hired.find(member)] = CampaignStaff.lent(member, today, lend)
			lines.append(Text.say("campaign.effect.lent", {"name": str(_campaign_row(gs, str(member.get("staff_id", ""))).get("name", "")), "date": WeekCalendar.date_label(today + lend * 7)}))
	if str(choice.get("favor_owed", "")).strip_edges().to_upper() == "Y":
		var colleague_id := str(gs.scene_colleagues.get(scene_id, ""))
		gs.campaign_favors.append({"colleague_id": colleague_id, "scene_id": scene_id, "date": today})
		lines.append(Text.say("campaign.effect.favor", {"name": str(DataDB.get_opponent(colleague_id).get("name", Text.say("campaign.colleague_unknown")))}))
	if CampaignMoments.is_campaign_card(scene):
		gs.scene_cooldowns[scene_id] = today
		if CampaignMoments.is_random(scene):
			gs.campaign_moments_week += 1
		if gs.campaign_moment_open == scene_id:
			gs.campaign_moment_open = ""
	return lines


## A scene's text with {colleague} and {campaign_staffer} filled in: the party member this scene drew, and the staff member a lending choice would lend.
static func fill_scene_text(gs: Node, event_id: String, text: String) -> String:
	if not text.contains("{"):
		return text
	var out := RunBrokenPromises.fill(gs, event_id, text)
	if out.contains("{colleague}"):
		var scene: Dictionary = RunScenes.decision_scene_of(gs, event_id)
		var colleague := DataDB.get_opponent(str(gs.scene_colleagues.get(str(scene.get("scene_id", "")), "")))
		out = out.replace("{colleague}", str(colleague.get("name", Text.say("campaign.colleague_unknown"))))
	if out.contains("{campaign_staffer}"):
		var member := CampaignStaff.best_free(gs.campaign_staff_hired, campaign_today(gs))
		out = out.replace("{campaign_staffer}", str(_campaign_row(gs, str(member.get("staff_id", ""))).get("name", Text.say("campaign.staffer_unknown"))))
	return _fill_staff(gs, event_id, out)


## "{staff}" in an event's words: the first person hired, else, with nobody hired, a member of the National Assembly's staff at the Capitol
## and of the party's staff anywhere else (Cameron's playtest report, 2026-12-28). A capital where the name opens a sentence.
static func _fill_staff(gs: Node, event_id: String, text: String) -> String:
	const TOKEN := "{staff}"
	if not text.contains(TOKEN):
		return text
	var who := ""
	for staff_id: String in RunStaffHire.all_hired_staff_ids(gs):
		who = str(DataDB.get_staff(staff_id).get("name", ""))
		if not who.is_empty():
			return text.replace(TOKEN, who)
	var at_the_capitol := RunEvents.event_office(gs, RunScenes.get_event(gs, event_id)) == Offices.CAPITOL
	who = Text.say("event.staff_nobody_capitol" if at_the_capitol else "event.staff_nobody_party")
	var opening := who.left(1).to_upper() + who.substr(1)
	var parts := text.split(TOKEN)
	var out := parts[0]
	for i in range(1, parts.size()):
		var before := out.strip_edges(false, true)
		out += (opening if before.is_empty() or before.right(1) in [".", "!", "?"] else who) + parts[i]
	return out


## The selection result kept for a cycle, or {}.
static func selection_of(gs: Node, cycle_id: String) -> Dictionary:
	for result: Variant in gs.selection_results:
		if str((result as Dictionary).get("cycle_id", "")) == cycle_id:
			return result as Dictionary
	return {}


## The cycle whose selection card is owed (Campaign Open has come and no result is kept), or {}.
static func selection_due(gs: Node) -> Dictionary:
	var done: Array = gs.selection_results.map(func(r: Dictionary) -> String: return str(r.get("cycle_id", "")))
	return ElectionCycle.selection_owed(campaign_today(gs), DataDB.election_cycles, done)


## The committee's standing with the player (organization BO32, the Candidate Selection Committee), 0 to 100.
static func committee_standing(gs: Node) -> int:
	return int(gs.booster_standing.get(str(DataDB.get_rule("campaign_committee_org", "BO32")), 0))


## Reads the run and decides: stores {cycle_id, strength, alignment, influence, score, outcome}. A player who is not selected loses the campaign staff
## (they go home, no firing cost) and the office is closed to them for the cycle (campaign_locked). Returns the result.
static func take_selection(gs: Node, cycle: Dictionary) -> Dictionary:
	var decided := Selection.decide(gs.election_strength, float(party_alignment(gs)), int(gs.meta.get("Party support", 0)), committee_standing(gs))
	decided["cycle_id"] = str(cycle["id"])
	gs.selection_results.append(decided)
	if str(decided["outcome"]) == Selection.NOT_SELECTED:
		gs.campaign_staff_hired = CampaignStaff.after_leaving(gs.campaign_staff_hired)
		gs.campaign_staff_weeks = {}
		gs.campaign_moment_open = ""
	return decided


## The Election Day owed: {cycle, kind} with kind "not_selected" (game over), "stepped_aside" (the run ends), "candidate"
## (The Count decides) or "lost" (the seat was lost on the night: game over); {} when none is owed.
static func election_due(gs: Node) -> Dictionary:
	for past: Variant in gs.election_results:
		if str((past as Dictionary).get("kind", "")) == "lost":
			return {"cycle": {"id": str((past as Dictionary).get("cycle_id", ""))}, "kind": "lost"}   # the seat is gone: the run is over
	var done: Array = gs.election_results.map(func(r: Dictionary) -> String: return str(r.get("cycle_id", "")))
	var cycle := ElectionCycle.election_owed(campaign_today(gs), DataDB.election_cycles, done)
	if cycle.is_empty():
		return {}
	if not bool(cycle["player_runs"]):
		return {"cycle": cycle, "kind": "stepped_aside"}
	var selection := selection_of(gs, str(cycle["id"]))
	if selection.is_empty():
		selection = take_selection(gs, cycle)   # Election Day came with no card shown (a long jump): the committee decides now
	return {"cycle": cycle, "kind": "not_selected" if str(selection["outcome"]) == Selection.NOT_SELECTED else "candidate"}


## Settles an Election Day: records it (a candidate's through The Count, with kind "seated" or "lost"). Returns the record.
static func settle_election(gs: Node, due: Dictionary) -> Dictionary:
	var cycle: Dictionary = due["cycle"]
	var record := {"cycle_id": str(cycle["id"]), "kind": str(due["kind"]), "seated": false}
	if str(due["kind"]) == "candidate":
		record = RunStreet.count(gs, cycle, int(cycle["day"]))
		record["kind"] = "seated" if bool(record["seated"]) else "lost"
	gs.election_results.append(record)
	return record


## The day the Campaign Office opened (the poll schedule counts from it); today for an older save that has the office open and no day.
static func campaign_office_day(gs: Node) -> int:
	if not campaign_office_open(gs):
		return -1
	if gs.campaign_office_opened_on < 0:
		gs.campaign_office_opened_on = campaign_today(gs)
	return gs.campaign_office_opened_on


static func poll_due(gs: Node) -> bool:
	return CampaignPolls.due(campaign_today(gs), gs.campaign_last_poll, campaign_office_day(gs), DataDB.election_cycles)


## Takes the poll that is due: {date, source, low, high, likely, could_be, selected, trend, previous_mid, up, down, final}, kept in the history. The range is
## seeded by the run and the day; the outlook says what the committee would likely decide, until it has decided.
static func take_poll(gs: Node) -> Dictionary:
	var today := campaign_today(gs)
	var info: Dictionary = gs.election_phase()
	var phase := str(info["phase"])
	var cycle := ElectionCycle.cycle_ahead(today, DataDB.election_cycles)
	var final_poll := not cycle.is_empty() and today == CampaignPolls.final_poll_day(int(cycle["day"]))
	var range_values := CampaignPolls.reading(gs.election_strength, phase, final_poll, gs.run_seed, today)
	var source := CampaignPolls.source(phase, gs.campaign_poll_late)
	if phase != ElectionCycle.BUILDING:
		gs.campaign_poll_late += 1
	var inputs := {"alignment": party_alignment(gs), "party_support": int(gs.meta.get("Party support", 0)), "committee_standing": committee_standing(gs)}
	var outlook := CampaignPolls.outlook(range_values, inputs)
	var selected := str(selection_of(gs, str(info["cycle_id"])).get("outcome", ""))
	var parts: Array = gs.election_parts()
	var movers := CampaignPolls.movers(gs.campaign_poll_parts, parts)
	var previous_mid := -1.0
	if not gs.campaign_polls.is_empty():
		var last_poll: Dictionary = gs.campaign_polls[gs.campaign_polls.size() - 1]
		previous_mid = (float(last_poll["low"]) + float(last_poll["high"])) / 2.0
	var poll := {"date": today, "source": source, "low": int(range_values["low"]), "high": int(range_values["high"]), "likely": str(outlook["likely"]),
		"could_be": str(outlook["could_be"]), "selected": selected, "previous_mid": previous_mid, "up": str(movers["up"]), "down": str(movers["down"]), "final": final_poll,
		"rival": str(RivalStrength.closest(RunRivals.standing(gs), gs.election_strength).get("id", "")),
		"rival_strength": float(RivalStrength.closest(RunRivals.standing(gs), gs.election_strength).get("strength", 0.0))}
	gs.campaign_polls.append(poll)
	gs.campaign_last_poll = today
	gs.campaign_poll_parts = parts
	return poll
