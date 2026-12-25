class_name BarExtremeCountry
extends RefCounted
## A made-up country at its low extreme, for the tests of the Bar Extremes tab (its own rows are played through in test_bar_extreme_rows.gd): a
## folder with a way back, a real topic level and a real bill level, what the bill does to the bar, and an emergency motion with its whip.

const FOLDER := "EV_TEST_FOLDER"
const WAY_BACK := "EV_TEST_BACK"
const ANNOUNCEMENT := "EV_TEST_MOTION"
const WHIP := "EV_TEST_WHIP"
const VOTE := "EV_TEST_VOTE"
const MOTION := "BI9999"   # a floor vote is found by BI and a number
const DATA := ["bar_extremes", "events", "event_choices", "decision_scenes", "law_effects", "levels", "floor_votes"]


## The loaded tables this changes; hand the result to put_back() when done.
static func keep() -> Dictionary:
	var kept := {}
	for table: String in DATA:
		kept[table] = DataDB.get(table)
		DataDB.set(table, DataDB.get(table).duplicate(true))
	# get_level() hands out the loaded rows and not these copies, so what build() gates is remembered and undone (2026-12-25).
	kept["gates"] = {}
	for level: Dictionary in kept["levels"]:
		kept["gates"][str(level["level_id"])] = level.get("needs_discovery")
	return kept


static func put_back(kept: Dictionary) -> void:
	for table: String in DATA:
		DataDB.set(table, kept[table])
	for id: String in kept["gates"]:
		DataDB.get_level(id)["needs_discovery"] = kept["gates"][id]


## Returns { "bar", "bill", "topic_level", "bill_level" }.
static func build() -> Dictionary:
	var bar := RunBars.running_ids()[0]
	var bill := ""
	var topic_level := ""
	var bill_level := ""
	for level: Dictionary in DataDB.levels:
		if topic_level.is_empty() and level.get("topic") != null:
			topic_level = str(level["level_id"])
		if bill_level.is_empty() and not DataDB.get_floor_vote(str(level["level_id"])).is_empty():
			bill_level = str(level["level_id"])
			bill = str(DataDB.get_floor_vote(bill_level)["bill_id"])
	for id: String in [topic_level, bill_level]:
		DataDB.get_level(id)["needs_discovery"] = "Yes"
	var low: Dictionary = AlignmentBars.bands_of(DataDB.bar_bands, AlignmentBars.find(DataDB.bars, bar))[0]
	DataDB.bar_extremes = [{"bar_id": bar, "band": str(low["band"]), "topic_id": str(DataDB.get_level(topic_level)["topic"]), "bill_id": bill,
		"folder_event_id": FOLDER, "donor_group": "Test Donor Group", "weekly_funds": 15000, "weekly_campaign_fund": 7000, "overturned_at": 50,
		"overturn_bill_id": MOTION, "overturn_event_id": ANNOUNCEMENT, "active": "Yes"}]
	for id: String in [FOLDER, WAY_BACK, ANNOUNCEMENT, WHIP, VOTE]:
		DataDB.events.append({"event_id": id, "title": id, "flavor": "", "location": "Capitol", "hours": 1,
			"trigger": "Bar Extreme" if id in [FOLDER, ANNOUNCEMENT] else "Followup"})
		for letter: String in ["A", "B"]:
			DataDB.event_choices.append({"event_id": id, "choice": letter, "choice_text": letter, "result_text": letter})
	var opens := "unlock:%s@A; unlock:%s@A" % [topic_level, bill_level]
	DataDB.decision_scenes = [
		{"scene_id": "DS_T1", "event_id": FOLDER, "kind": "Mandatory", "office": "Capitol", "activates": opens},
		{"scene_id": "DS_T2", "event_id": WAY_BACK, "kind": "Mandatory", "office": "Capitol", "follows": "DS_T1", "delay": 21, "follow_if": ["B"], "activates": opens},
		{"scene_id": "DS_T3", "event_id": ANNOUNCEMENT, "kind": "Mandatory", "office": "Capitol"},
		{"scene_id": "DS_T4", "event_id": WHIP, "kind": "Mandatory", "office": "Capitol", "follows": "DS_T3", "delay": 0, "whip_bill": MOTION, "whip_line": "Aye"},
		{"scene_id": "DS_T5", "event_id": VOTE, "kind": "Mandatory", "office": "Capitol", "follows": "DS_T3", "delay": 1, "vote_bill": MOTION}]
	var motion: Dictionary = DataDB.floor_votes[bill].duplicate(true)
	motion["bill_id"] = MOTION
	motion["bill_name"] = "Test Motion"
	for position: Dictionary in motion["positions"] + DataDB.floor_votes[bill]["positions"]:   # both carry, whatever the player votes
		position["votes_yes"] = int(position["votes_yes"]) + int(position["votes_no"]) + int(position["votes_abstain"])
		position["votes_no"] = 0
		position["votes_abstain"] = 0
		position["disposition"] = "Supportive"
	DataDB.floor_votes[MOTION] = motion
	DataDB.law_effects = [{"law_id": "LW_T1", "bill_id": bill, "outcome": "Passed", "timing": "Once", "bar_effects": [{"target": bar, "delta": -5}]},
		{"law_id": "LW_T2", "bill_id": bill, "outcome": "Failed", "timing": "Once", "bar_effects": [{"target": bar, "delta": 2}]}]
	return {"bar": bar, "bill": bill, "topic_level": topic_level, "bill_level": bill_level}
