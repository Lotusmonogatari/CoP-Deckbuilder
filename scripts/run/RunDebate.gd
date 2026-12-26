class_name RunDebate
extends RefCounted
## The campaign's one debate (Say It to Their Face, 2026-12-26, Cameron): from the middle day of the campaign, in the TV Debate room, against whoever is
## the strongest rival that day. A moderator names a suit each turn; the rival opens with something from the player's own record. It gives Momentum from
## -3 to +3, and a clear win costs the rival some strength. Staying away after the invitation costs a little on Election Day.
## `gs.street.debate` keeps {cycle, rival, suits, told, held, margin, turns_left, result}.

const STAGE := "ST06"
const LEVEL_ID := DecisionScenes.AD_HOC_PREFIX + "debate_" + STAGE


static func _part(gs: Node) -> Dictionary:
	return RunStreet._part(gs, "debate")


## The first day of the debate: halfway from Campaign Open to Election Day.
static func first_day(cycle: Dictionary) -> int:
	return int(cycle["open"]) + (int(cycle["day"]) - int(cycle["open"])) / 2


## True while the debate can be held: from its day to the day before the election, once. Settles who the rival is, the first time.
static func is_on(gs: Node) -> bool:
	if not RunStreet.campaigning(gs) or str(gs.election_phase()["phase"]) != ElectionCycle.CAMPAIGN:
		return false
	var today := RunCampaign.campaign_today(gs)
	var cycle := ElectionCycle.cycle_ahead(today, DataDB.election_cycles)
	if today < first_day(cycle):
		return false
	var debate := _part(gs)
	if str(debate.get("cycle", "")) != str(cycle["id"]):
		debate.clear()
		debate.merge({"cycle": str(cycle["id"]), "rival": strongest(gs), "told": false, "held": false})
	return not bool(debate["held"]) and not str(debate["rival"]).is_empty()


## The Momentum an empty chair costs on Election Day (0 or below): the player was invited and never went. Somebody who was never told loses nothing.
static func no_show(gs: Node, cycle: Dictionary, on_day: int = -1) -> int:
	var debate := _part(gs)
	var day := on_day if on_day >= 0 else RunCampaign.campaign_today(gs)
	if day < int(cycle["day"]) or str(debate.get("cycle", "")) != str(cycle["id"]) or not bool(debate["told"]) or bool(debate["held"]):
		return 0
	return -Levers.whole("debate_no_show_momentum")


static func strongest(gs: Node) -> String:
	var best := {}
	for rival: Dictionary in RunRivals.standing(gs):
		if best.is_empty() or float(rival["strength"]) > float(best["strength"]):
			best = rival
	return str(best.get("id", ""))


## What the rival will throw at the player, the worst first: a pledge broken, a promise broken, or a law of theirs that an organization still resents.
## {kind: "pledge" | "promise" | "law" | "none", bill_id, org}.
static func material(gs: Node) -> Dictionary:
	for pledge: Dictionary in RunPledges.all(gs):
		if str(pledge["status"]) == Pledges.BROKEN:
			return {"kind": "pledge", "bill_id": str(pledge["bill_id"]), "org": ""}
	var broken := str(gs.street.get("broken_to", ""))
	if not broken.is_empty():
		return {"kind": "promise", "bill_id": "", "org": broken}
	var worst := {}
	for law: Dictionary in StatuteBook.in_force(gs.statute_book):
		if str(law.get("player_vote", "")) != "Yes":
			continue
		for host: String in RunHall.hosts():
			var weight := HostMemory.weight_of(host, str(law["bill_id"]), DataDB.law_effects)
			if weight < int(worst.get("weight", 0)):
				worst = {"kind": "law", "bill_id": str(law["bill_id"]), "org": host, "weight": weight}
	return worst if not worst.is_empty() else {"kind": "none", "bill_id": "", "org": ""}


## The rival's opening words, from their material.
static func opening_line(found: Dictionary) -> String:
	var words := {"bill": str(DataDB.get_bill(str(found["bill_id"])).get("bill_name", "")) if not str(found["bill_id"]).is_empty() else "",
		"org": str(DataDB.get_booster(str(found["org"])).get("name_en", "")) if not str(found["org"]).is_empty() else ""}
	match str(found["kind"]):
		"pledge": return Text.say("debate.quote_pledge", words)
		"promise": return Text.say("debate.quote_promise", words)
		"law": return Text.say("debate.quote_law", words)
	return Text.say("debate.quote_none")


## The rival as somebody the battle screen can seat.
static func opponent(gs: Node, rival_id: String) -> Dictionary:
	var row := RunRivals.row(rival_id)
	var strength := 0.0
	for entry: Dictionary in RunRivals.standing(gs):
		if str(entry["id"]) == rival_id:
			strength = float(entry["strength"])
	return {"opp_id": rival_id, "name": str(row["name"]), "name_jp": row.get("name_jp"), "title": Text.say("debate.candidate"), "gender": str(row["gender"]),
		"party": str(row["party"]), "party_acronym": null, "affiliation": null, "role": Text.say("debate.candidate"), "stages": [STAGE],
		"suit_1": row.get("suit_1"), "suit_2": row.get("suit_2"), "suit_3": row.get("suit_3"), "intent_pattern": DebateScore.moves(strength),
		"opening_line": opening_line(material(gs))}


## The suits the moderator names, fixed when the debate is set up.
static func _named(gs: Node) -> Array:
	var debate := _part(gs)
	if not debate.has("suits"):
		var held := {}
		for id: String in gs.deck:
			held[str(DataDB.get_card(id).get("suit", ""))] = true
		var known: Array = held.keys()
		var asked := str(DataDB.get_rule("debate_moderator_suits", "")).split(";", false)
		var fitting := known.filter(func(s: String) -> bool: return asked.has(s))
		known = fitting if not fitting.is_empty() else known
		known.sort()
		debate["suits"] = DebateScore.suits(known, Levers.whole("debate_turns"), hash([gs.run_seed, "debate", debate["cycle"]]))
	return debate["suits"]


## The debate as a one-room level, registered so the briefing and the runner find it.
static func level(gs: Node) -> Dictionary:
	if not is_on(gs):
		return {}
	var rival := str(_part(gs)["rival"])
	var person := opponent(gs, rival)
	DataDB.register_runtime_opponent(person)
	var words := {"name": str(person["name"])}
	var row := {"level_id": LEVEL_ID, "description": Text.say("debate.level_name", words), "tier": 0, "stage_1": STAGE, "event_only": "Yes", "location": null,
		"weekend_ok": "Yes", "purpose": Text.say("debate.purpose", words), "purpose_speaker": "Press Secretary", "debate": {"rival": person, "suits": _named(gs)}}
	DataDB.register_runtime_level(row)
	return row


## The TV Debate room with the rival across the table and the moderator's suits.
static func dress(stage: Dictionary, debate: Dictionary) -> void:
	stage["name_en"] = Text.say("debate.level_name", {"name": str(debate["rival"]["name"])})
	stage["opponents"] = [(debate["rival"] as Dictionary).duplicate(true)]
	stage["lead_id"] = str(debate["rival"]["opp_id"])
	stage["turn_limit"] = Levers.whole("debate_turns")
	stage["player_start"] = Levers.whole("debate_player_start")
	stage["threshold_rise_min"] = Levers.whole("debate_line_rise_low")
	stage["threshold_rise_max"] = Levers.whole("debate_line_rise_high")
	stage["moderator_suits"] = debate["suits"]


static func on_begin(gs: Node, level_row: Dictionary) -> void:
	if level_row.has("debate"):
		gs.scene_runtime = {"level": DataDB.get_level(LEVEL_ID)}


## A saved debate's rival is known again after a load.
static func on_load(level_row: Dictionary) -> void:
	if level_row.has("debate"):
		DataDB.register_runtime_opponent(level_row["debate"]["rival"])


## How a debate closed, noted by the battle screen as its result is shown: how far above the line, and with how many turns left.
static func note_close(gs: Node, margin: int, turns_left: int) -> void:
	if gs.level_runner != null and (gs.level_runner.level as Dictionary).has("debate"):
		_part(gs)["margin"] = margin
		_part(gs)["turns_left"] = turns_left


static func on_end(gs: Node, level_row: Dictionary, won: bool) -> void:
	if not level_row.has("debate"):
		return
	var debate := _part(gs)
	var points := DebateScore.momentum(won, int(debate.get("margin", 0)), int(debate.get("turns_left", 0)))
	var big := points >= 3
	debate["held"] = true
	debate["result"] = {"rival": str(debate["rival"]), "points": points, "big": big}
	gs.street["extra"] = RunStreet.extra_momentum(gs) + points
	if big:
		RunRivals.shift(gs, str(debate["rival"]), -Levers.num("debate_rival_loss"))


static func take_result(gs: Node) -> Dictionary:
	var result: Dictionary = _part(gs).get("result", {})
	_part(gs).erase("result")
	return result
