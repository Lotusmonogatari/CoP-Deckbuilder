class_name RunTrade
extends RefCounted
## The lobbyist trade's bookkeeping on the run (influence building step C, 2026-10-19),
## moved out of GameState.gd on 2026-12-23 as the pilot of the split in
## design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md. Nothing about how the game plays changed.
##
## What it is: the glue between the pure trade rules (LobbyistTrade, in scripts/rules/) and the
## run's fields. GameState keeps one-line forwarding functions with the same names, so no screen,
## test or tool changed. Every function here takes `gs`, the GameState autoload, because the run's
## fields (patron_runtime, patron_requests, patron_composed, level_runner) and its own helpers
## (add_worked_against, add_won_over, _apply_booster_delta ...) still live there.
##
## Unlike scripts/rules/, this folder may touch the autoloads (DataDB, Levers) and GameState.


## The trade in progress, or {} (the level's own dictionary, so changes are saved).
static func current_trade(gs: Node) -> Dictionary:
	var level: Variant = (gs.patron_runtime as Dictionary).get("level")
	if level is Dictionary and (level as Dictionary).get("trade") is Dictionary:
		return (level as Dictionary)["trade"]
	return {}


static func patron_kind(gs: Node) -> String:
	var patron_bill_id := str((gs.patron_runtime as Dictionary).get("patron_bill_id", ""))
	return str(PatronLevel.patron_bill(patron_bill_id).get("kind", PatronRequests.FAVOR))


## The bill's party positions as they stand now (the trade may have recomposed it).
static func bill_positions(gs: Node) -> Array:
	var patron_bill_id := str((gs.patron_runtime as Dictionary).get("patron_bill_id", ""))
	return DataDB.get_bill(patron_bill_id).get("positions", []) as Array


## The player met the lobbyist (or refused to) and no deal was made: on a
## Flagship the lobbyists take seats from the bill (BillAssist worked_against),
## fewer for meeting than for refusing; on a Favor, none by default. Returns
## {"seats", "party_id"}.
static func conclude_without_deal(gs: Node, refused: bool) -> Dictionary:
	var trade := current_trade(gs)
	if trade.is_empty() or bool(trade.get("done", false)):
		return {"seats": 0, "party_id": ""}
	trade["done"] = true
	trade["deal"] = false
	var seats := LobbyistTrade.seats_lost(patron_kind(gs), refused, DataDB.balance)
	var party_id := LobbyistTrade.party_for_org(str(trade.get("org", "")), DataDB.party_stakeholders, bill_positions(gs))
	if seats > 0 and not party_id.is_empty():
		gs.add_worked_against(party_id, seats)
	else:
		seats = 0
	return {"seats": seats, "party_id": party_id}


## A deal: `dropped_id` leaves the bill, and the chosen `rewards` (LobbyistTrade
## DONATION, SENTIMENT, PARTY_FAVOR, HELP) are paid, if `leverage` covers them.
## The bill is recomposed without the component and the vote stage is updated.
## Returns {"ok", "gains": [{...}]}; ok is false (nothing changes) when the
## deal is not allowed.
static func conclude_deal(gs: Node, dropped_id: String, rewards: Array, leverage: int) -> Dictionary:
	var trade := current_trade(gs)
	var patron_bill_id := str((gs.patron_runtime as Dictionary).get("patron_bill_id", ""))
	if trade.is_empty() or bool(trade.get("done", false)) or not (gs.patron_requests as Dictionary).has(patron_bill_id):
		return {"ok": false, "gains": []}
	var state: Dictionary = (gs.patron_requests as Dictionary)[patron_bill_id]
	var ids: Array = (state.get("components", []) as Array).duplicate()
	if not (trade.get("drops", []) as Array).has(dropped_id) or not ids.has(dropped_id) \
			or not LobbyistTrade.can_close(rewards, leverage, DataDB.balance):
		return {"ok": false, "gains": []}

	var row := PatronLevel.patron_bill(patron_bill_id)
	var org := str(trade.get("org", ""))
	var ally := str(row.get("ally", "")) if row.get("ally") != null else ""
	var by_id := ComposedBill.index(DataDB.bill_components)
	var dropped_owner := str((by_id.get(dropped_id, {}) as Dictionary).get("owner", ""))
	var phrase := str((by_id.get(dropped_id, {}) as Dictionary).get("phrase", ""))

	# The party each reward works on is chosen against the bill as it stands.
	var ties := DataDB.party_stakeholders
	var positions := bill_positions(gs)
	var help_party := LobbyistTrade.party_for_help(org, ties, positions)
	var favor_party_id := LobbyistTrade.party_for_org(org, ties, positions)
	if favor_party_id.is_empty():
		favor_party_id = help_party

	ids.erase(dropped_id)
	var bill := PatronLevel.compose_ids(patron_bill_id, ids)
	DataDB.register_runtime_bill(bill, ids)
	(gs.patron_composed as Dictionary)[patron_bill_id] = {"bill": bill, "component_ids": ids}
	state["components"] = ids
	(gs.patron_requests as Dictionary)[patron_bill_id] = state
	refresh_vote_stage(gs, patron_bill_id)

	for entry: Dictionary in LobbyistTrade.drop_costs(dropped_owner, str(row.get("organization", "")), ally, DataDB.balance):
		gs._apply_booster_delta(str(entry["target"]), int(entry["delta"]))

	var gains: Array = []
	for reward: Variant in rewards:
		match str(reward):
			LobbyistTrade.DONATION:
				var funds := Levers.whole("trade_donation_funds")
				var xp_gain := Levers.whole("trade_donation_xp")
				gs._apply_meta_reward("Funds", funds)
				gs._move_xp(xp_gain)
				gains.append({"type": LobbyistTrade.DONATION, "funds": funds, "xp": xp_gain})
			LobbyistTrade.SENTIMENT:
				gs._apply_booster_delta(org, Levers.whole("trade_sentiment_standing"))
				gains.append({"type": LobbyistTrade.SENTIMENT, "org": org})
			LobbyistTrade.PARTY_FAVOR:
				var party := DataDB.get_party_by_id(favor_party_id)
				if not party.is_empty():
					gs.apply_floor_vote_favorability({str(party.get("name", "")): Levers.whole("trade_party_favor")})
					gains.append({"type": LobbyistTrade.PARTY_FAVOR, "party": str(party.get("name", ""))})
			LobbyistTrade.HELP:
				var seats := Levers.whole("trade_help_seats")
				if not help_party.is_empty():
					gs.add_won_over(help_party, seats)
					gains.append({"type": LobbyistTrade.HELP, "count": seats})
	trade["done"] = true
	trade["deal"] = true
	return {"ok": true, "gains": gains, "dropped": phrase}


## The vote stage was built when the level began; after a trade it must carry
## the recomposed bill.
static func refresh_vote_stage(gs: Node, patron_bill_id: String) -> void:
	if gs.level_runner == null:
		return
	for stage: Dictionary in gs.level_runner.stages:
		if str(stage.get("mode", "")) == "Vote":
			stage["floor_vote"] = BattleSetup.enriched_floor_vote(DataDB.get_bill(patron_bill_id))
