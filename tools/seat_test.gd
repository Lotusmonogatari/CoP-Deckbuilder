extends Node
## What a new Assembly does to every workbook bill (test version, 2026-12-27, Cameron). Reads the seats of the "new_seats" test start
## (data/test_starts.json), holds every vote before and after through the game's own vote engine, and prints Markdown. Change the seats there
## and run it again:
##
##     .tools/godot --headless --path . tools/seat_test.tscn > design/review/SEAT_TEST_<date>.md   (the first two lines are Godot's own)

const START := "new_seats"


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var before_seats := _seats()
	var before := _read_all()
	if not DataDB.seat_the_assembly(RunTestStart.row(START).get("seats", {}) as Dictionary):
		printerr("The seats of the test start do not add up to the House")
		get_tree().quit(1)
		return
	var after_seats := _seats()
	var after := _read_all()
	var lines: Array[String] = ["# Seat test: every bill before and after", "",
		"Made by `tools/seat_test.gd` from the seats of the \"%s\" test start. Before anything the player does, and then with a player who meets every gravitas gate and whips nobody." % RunTestStart.row(START)["label"], "",
		"| Party | Seats before | Seats after |", "|---|---|---|"]
	for party: Dictionary in DataDB.parties:
		var id := str(party["party_id"])
		lines.append("| %s | %d | %d |" % [party["name"], before_seats[id], after_seats[id]])
	lines.append_array(["", "## Totals", "", "| | Before | After |", "|---|---|---|"])
	lines.append("| Bills that pass if the player does nothing | %d | %d |" % [_count(before, "alone", true), _count(after, "alone", true)])
	for own: String in _player_parties():
		lines.append("| Bills a %s player decides | %d | %d |" % [own, _count(before, own, "decides"), _count(after, own, "decides")])
		lines.append("| Bills that same player cannot pass | %d | %d |" % [_count(before, own, "cannot pass"), _count(after, own, "cannot pass")])
		lines.append("| Bills that same player cannot stop | %d | %d |" % [_count(before, own, "cannot stop"), _count(after, own, "cannot stop")])
	lines.append_array(["", "## Every bill", "", "Ayes, Nays and abstentions of the parties whose seats changed, then the whole House.", "",
		"| Bill | Needs | %s | Ayes before | Ayes after | Result by itself |" % " | ".join(_changed(before_seats, after_seats).map(func(id: String) -> String: return str(DataDB.get_party_by_id(id)["name"]))),
		"|---|---|%s---|---|---|" % "---|".repeat(_changed(before_seats, after_seats).size())])
	for bill_id: String in before:
		var a: Dictionary = before[bill_id]
		var b: Dictionary = after[bill_id]
		var cells: Array[String] = []
		for id: String in _changed(before_seats, after_seats):
			cells.append("%s → %s" % [a["votes"][id], b["votes"][id]])
		var word := "passes" if b["alone"] else "fails"
		lines.append("| %s %s | %d | %s | %d | %d | %s |" % [bill_id, a["name"], a["needs"], " | ".join(cells), a["yes"], b["yes"],
			word if a["alone"] == b["alone"] else "**now %s**" % word])
	print("\n".join(lines))
	DataDB.seat_the_assembly({})
	get_tree().quit()


func _seats() -> Dictionary:
	var out := {}
	for party: Dictionary in DataDB.parties:
		out[str(party["party_id"])] = int(party["seats"])
	return out


func _changed(before: Dictionary, after: Dictionary) -> Array:
	return before.keys().filter(func(id: String) -> bool: return before[id] != after[id])


## The parties the four protagonists sit for, each once.
func _player_parties() -> Array:
	var out: Array = []
	for protagonist: Dictionary in DataDB.protagonists:
		if not out.has(str(protagonist["party"])):
			out.append(str(protagonist["party"]))
	return out


func _count(read: Dictionary, key: String, value: Variant) -> int:
	return read.values().filter(func(row: Dictionary) -> bool: return row[key] == value).size()


## {bill_id: {name, needs, yes, alone, votes: {party_id: "a / n / x"}, and for each player party "decides", "cannot pass" or "cannot stop"}}
func _read_all() -> Dictionary:
	var out := {}
	for bill_id: String in DataDB.floor_votes:
		var bill := BattleSetup.enriched_floor_vote(DataDB.get_bill(bill_id))
		var row := {"name": bill["bill_name"], "yes": 0, "votes": {}}
		for position: Dictionary in bill["positions"]:
			row["yes"] += int(position["votes_yes"])
			row["votes"][str(position["party_id"])] = "%d / %d / %d" % [position["votes_yes"], position["votes_no"], position["votes_abstain"]]
		for own: String in _player_parties():
			var engine := _engine(bill, own)
			row["needs"] = engine.yes_needed_now()
			var aye := bool(engine.choose("Yes")["passed"])
			var nay := bool(_engine(bill, own).choose("No")["passed"])
			row[own] = "decides" if aye and not nay else ("cannot stop" if aye else "cannot pass")
		row["alone"] = int(row["yes"]) >= int(row["needs"])
		out[bill_id] = row
	return out


func _engine(bill: Dictionary, own_party: String) -> FloorVoteEngine:
	var standing := {}
	for booster: Dictionary in DataDB.boosters:
		standing[str(booster["booster_id"])] = 100
	var resistance := {}
	for party: Dictionary in DataDB.parties:
		if party.get("vote_resistance") != null:
			resistance[str(party["name"])] = int(party["vote_resistance"])
	var engine := FloorVoteEngine.new()
	engine.setup({"bill": bill, "player_party": own_party, "meta": {"Reputation": 100, "Constituency support": 100, "Party support": 100, "Funds": 1000000},
		"booster_standing": standing, "triggers": DataDB.vote_influence_triggers, "resistance_by_party": resistance,
		"default_threshold": Levers.whole("vote_influence_default_threshold"), "default_resistance": Levers.whole("vote_swing_resistance_default"),
		"supermajority_percent": Levers.whole("supermajority_percent_of_house"), "assist": {}})
	return engine
