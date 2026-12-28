extends GutTest
## The Amendment Debate on a run (scripts/run/RunAmendment.gd, 2026-12-23): every bill in the workbook that has an amendment is offered,
## tabled, carried and lost in its own level.


func before_each() -> void:
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))


func after_all() -> void:
	GameState.level_runner = null
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))


## Every level whose bill has an amendment: [level_id, bill].
func _levels() -> Array:
	var out: Array = []
	for level: Dictionary in DataDB.levels:
		var bill := DataDB.get_floor_vote(str(level.get("level_id", "")))
		if Amendment.is_written(bill):
			out.append([str(level["level_id"]), bill])
	return out


## Begins the level and moves to its floor debate.
func _to_the_floor_debate(level_id: String, bill: Dictionary) -> void:
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
	RunLevel.begin_level(GameState, LevelRunner.new(BattleSetup.expand_level(DataDB.get_level(level_id))))
	while not Amendment.is_floor_debate(GameState.level_runner.current_stage(), bill):
		assert_false(RunAmendment.offer_due(GameState), "%s: no offer before the floor debate" % level_id)
		GameState.level_runner.skip_current()


func _votes(bill: Dictionary, key: String) -> int:
	var total := 0
	for position: Dictionary in bill.get("positions", []):
		total += int(position.get(key, 0))
	return total


func test_some_bill_has_an_amendment() -> void:
	assert_gt(_levels().size(), 0)


func test_tabling_puts_the_debate_before_the_floor_debate() -> void:
	for entry: Array in _levels():
		_to_the_floor_debate(entry[0], entry[1])
		assert_true(RunAmendment.offer_due(GameState), "%s offers" % entry[0])
		var offer := RunAmendment.offer(GameState)
		assert_eq(offer["refusal"], "", "%s can be tabled on a fresh week" % entry[0])
		var before := GameState.level_runner.stage_count()
		assert_true(RunAmendment.table(GameState))
		var stage := GameState.level_runner.current_stage()
		assert_eq(str(stage["stage_id"]), Amendment.room_of(entry[1]))
		assert_true(RunAmendment.is_debate(stage))
		assert_eq(GameState.level_runner.stage_count(), before + 1)
		assert_gt((stage["opponents"] as Array).size(), 0, "%s has somebody to argue with" % entry[0])
		assert_eq(str(stage["bill_id"]), str(entry[1]["bill_id"]), "the bill's own lines reach the room")
		assert_false(RunAmendment.offer_due(GameState))
		assert_false(RunAmendment.table(GameState), "one amendment a level")


func test_carrying_it_skips_the_floor_debate_and_amends_the_vote() -> void:
	for entry: Array in _levels():
		_to_the_floor_debate(entry[0], entry[1])
		RunAmendment.table(GameState)
		var hours: int = GameState.time_units
		RunLevel.finish_stage(GameState, LevelRunner.WON)
		assert_eq(GameState.time_units - hours, TimeClock.units_for_stage(DataDB.get_stage(Amendment.room_of(entry[1]))), "its hours are charged once")
		var stage := GameState.level_runner.current_stage()
		assert_eq(str(stage["mode"]), "Vote", "%s goes straight to the vote" % entry[0])
		assert_true(stage["floor_vote"]["amended"])
		assert_eq(_votes(stage["floor_vote"], "votes_yes"), _votes(entry[1], "amended_yes"))
		assert_eq(RunVoteRead._vote_bill(GameState), stage["floor_vote"], "a briefing reads the amended vote too")
		assert_eq(_votes(RunStance.level_bill(GameState), "votes_no"), _votes(entry[1], "amended_no"))
		assert_false(DataDB.get_floor_vote(entry[0]).has("amended"), "the bill in the data is untouched")


func test_tabling_it_draws_one_reaction_from_both_sides_whatever_becomes_of_it() -> void:
	var points := Levers.whole("amendment_reaction")
	for entry: Array in _levels():
		_to_the_floor_debate(entry[0], entry[1])
		var change := RunAmendment.reaction(GameState)
		var sides := BillStance.sides(entry[1], DataDB.law_effects)
		var standing: Dictionary = GameState.booster_standing.duplicate()
		var parties: Dictionary = GameState.party_standing.duplicate()
		RunAmendment.table(GameState)
		assert_gt((change["orgs"] as Dictionary).size(), 0)
		for org_id: String in change["orgs"]:
			assert_eq(int(GameState.booster_standing[org_id]), int(standing[org_id]) + (-points if (sides["supporters"] as Array).has(org_id) else points), "%s %s" % [entry[0], org_id])
		for party_id: String in change["parties"]:
			var name := str(DataDB.get_party_by_id(party_id)["name"])
			if party_id != RunParties.own_party_id(GameState):
				assert_eq(int(GameState.party_standing[name]), int(parties.get(name, 50)) + int(change["parties"][party_id]), "%s %s" % [entry[0], name])
		standing = GameState.booster_standing.duplicate()
		RunLevel.finish_stage(GameState, LevelRunner.LOST)
		assert_eq(GameState.booster_standing, standing, "%s: losing it costs nothing more" % entry[0])


func test_losing_it_sends_the_floor_debate_ahead_on_the_original_bill() -> void:
	for entry: Array in _levels():
		_to_the_floor_debate(entry[0], entry[1])
		RunAmendment.table(GameState)
		RunLevel.finish_stage(GameState, LevelRunner.LOST)
		assert_true(Amendment.is_floor_debate(GameState.level_runner.current_stage(), entry[1]))
		assert_false(RunAmendment.offer_due(GameState), "no second offer")
		assert_eq(_votes(RunStance.level_bill(GameState), "votes_yes"), _votes(entry[1], "votes_yes"), "the vote is on the bill as it was")


func test_an_undecided_debate_settles_nothing() -> void:
	var entry: Array = _levels()[0]
	_to_the_floor_debate(entry[0], entry[1])
	RunAmendment.table(GameState)
	RunLevel.finish_stage(GameState, LevelRunner.RETRY)
	assert_eq(RunAmendment.state(GameState), Amendment.TABLED)
	assert_true(RunAmendment.is_debate(GameState.level_runner.current_stage()))


func test_declining_leaves_the_level_as_it_was() -> void:
	var entry: Array = _levels()[0]
	_to_the_floor_debate(entry[0], entry[1])
	var before := GameState.level_runner.stage_count()
	RunAmendment.decline(GameState)
	assert_false(RunAmendment.offer_due(GameState))
	assert_eq(GameState.level_runner.stage_count(), before)


func test_a_whip_who_holds_the_vote_or_a_full_week_closes_the_offer() -> void:
	var entry: Array = _levels()[0]
	_to_the_floor_debate(entry[0], entry[1])
	var bill_id := str(entry[1]["bill_id"])
	GameState.whip_locks[bill_id] = [{"choice": "Yes", "by": "OP01", "scene_id": "test"}]
	assert_eq(RunAmendment.offer(GameState)["refusal"], Amendment.LOCKED)
	assert_false(RunAmendment.table(GameState))
	GameState.whip_locks = {}
	GameState.calendar = WeekCalendar.advance(GameState.calendar, RunCalendar.work_hours_left(GameState), RunCalendar.calendar_config(GameState))
	assert_eq(RunAmendment.offer(GameState)["refusal"], Amendment.NO_HOURS)


func test_a_carried_amendment_survives_a_save() -> void:
	var entry: Array = _levels()[0]
	_to_the_floor_debate(entry[0], entry[1])
	RunAmendment.table(GameState)
	RunLevel.finish_stage(GameState, LevelRunner.WON)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	GameState.start_new_run(str(DataDB.protagonists[0]["player_id"]))
	GameState.load_save(saved)
	assert_eq(RunAmendment.state(GameState), Amendment.CARRIED)
	assert_true(GameState.level_runner.current_stage()["floor_vote"]["amended"], "the vote is still on the amended bill")


func test_the_debate_hears_its_own_lines_and_other_rooms_never_do() -> void:
	for entry: Array in _levels():
		var room := Amendment.room_of(entry[1])
		var bill_id := str(entry[1]["bill_id"])
		var debate := ""
		for i in range(1, 12):
			var slot: Variant = DataDB.get_level(entry[0]).get("stage_%d" % i)   # an empty slot is null: looking it up only prints warnings
			var id := str(slot) if slot != null else ""
			if not id.is_empty() and str(DataDB.get_stage(id).get("stage_type", "")) == "Floor Debate":
				debate = id
		for suit: Dictionary in DataDB.suits:
			var name := str(suit["element"])
			for verb: String in ["attack", "gain", "block"]:
				var own := _own_opponent_lines(room, bill_id, name, verb)
				var here := DataDB.get_bill_opponent_cue_lines(bill_id, "", name, verb, [], false, room)
				var there := DataDB.get_bill_opponent_cue_lines(bill_id, "", name, verb, [], false, debate)
				for line: String in own:
					assert_false(there.has(line), "%s %s %s is heard in both rooms" % [bill_id, name, verb])
				if own.is_empty():
					continue
				own.sort()
				here.sort()
				assert_eq(here, own, "%s %s %s: its own lines come first" % [bill_id, name, verb])
				# Once they have all been said, whatever else was written for the bill joins them, so nobody repeats a line too soon.
				var said := {}
				for line: String in own:
					said[line] = said.size()
				var later := DataDB.get_bill_opponent_cue_lines(bill_id, "", name, verb, [], false, room, said)
				assert_gte(later.size(), here.size())


## The lines written for this room alone, for a style and a move.
func _own_opponent_lines(room: String, bill_id: String, suit: String, verb: String) -> Array[String]:
	var out: Array[String] = []
	for row: Dictionary in DataDB.opponent_cues:
		if str(row.get("suit")) == suit and str(row.get("verb")) == verb and row.get("opponent_ids") == null \
				and row.get("bill_ids") is Array and (row["bill_ids"] as Array).has(bill_id) and row.get("stage_ids") is Array and (row["stage_ids"] as Array).has(room):
			for i in range(1, 6):
				if row.get("cue_%d" % i) != null:
					out.append(str(row["cue_%d" % i]))
	return out


## The level's sizes: [what a won room moves, what a vote with the lean moves].
func _sizes() -> Array:
	var out: Array = []
	for deltas: Dictionary in [RunStance.stance_drift_preview(GameState), RunStance.preview_stance_vote(GameState, "Yes")["deltas"]]:
		var largest := 0
		for id: String in deltas:
			largest = maxi(largest, absi(int(deltas[id])))
		out.append(largest)
	return out


func test_organizations_feel_less_once_an_amendment_is_tabled_and_least_once_it_carries() -> void:
	var tabled := Levers.whole("amendment_tabled_organization_move")
	var carried := Levers.whole("amendment_carried_organization_move")
	for entry: Array in _levels():
		for outcome: String in [LevelRunner.WON, LevelRunner.LOST]:
			_to_the_floor_debate(entry[0], entry[1])
			RunStance.set_bill_lean(GameState, str(entry[1]["bill_id"]), BillStance.SUPPORT)
			assert_eq(_sizes(), [Levers.whole("stance_win_drift"), Levers.whole("stance_vote_delta")])
			RunAmendment.table(GameState)
			assert_eq(_sizes(), [tabled, tabled])
			RunLevel.finish_stage(GameState, outcome)
			assert_eq(_sizes(), [carried, carried] if outcome == LevelRunner.WON else [tabled, tabled])
			var switched: Dictionary = RunStance.preview_stance_vote(GameState, "No")["deltas"]
			for id: String in switched:
				if outcome == LevelRunner.WON:
					assert_lte(absi(int(switched[id])), carried, "switching sides on an amended bill")


func test_an_amended_bill_writes_a_smaller_law_and_your_record_remembers_it() -> void:
	var size := Levers.whole("amendment_law_effect")
	for entry: Array in _levels():
		var bill_id := str(entry[1]["bill_id"])
		for carries: bool in [true, false]:
			_to_the_floor_debate(entry[0], entry[1])
			RunAmendment.table(GameState)
			RunLevel.finish_stage(GameState, LevelRunner.WON if carries else LevelRunner.LOST)
			var standing := _standing_and_bars()
			GameState._links_suspended = true
			RunParties.record_floor_vote(GameState, RunStance.level_bill(GameState), {"passed": true, "totals": {}}, "Yes")
			GameState._links_suspended = false
			assert_eq(bool((GameState.statute_book.back() as Dictionary).get("amended", false)), carries)
			var now := _standing_and_bars()
			for chip: Dictionary in StatuteBook.effect_chips(DataDB.law_effects, bill_id, true, StatuteBook.ONCE):
				var written := int(chip["delta"])
				var expected := signi(written) * mini(absi(written), size) if carries else written
				assert_eq(int(now[chip["id"]]) - int(standing[chip["id"]]), expected, "%s %s" % [bill_id, chip["id"]])


## Every organization's standing and every country's bar, by ID: what a law's chips can name.
func _standing_and_bars() -> Dictionary:
	var out: Dictionary = GameState.booster_standing.duplicate()
	for bar: Dictionary in DataDB.bars:
		out[str(bar["bar_id"])] = RunBars.value_of(GameState, str(bar["bar_id"]))
	return out


func test_the_result_panel_shows_only_what_the_result_moves() -> void:
	var entry: Array = _levels()[0]
	_to_the_floor_debate(entry[0], entry[1])
	RunStance.set_bill_lean(GameState, str(entry[1]["bill_id"]), BillStance.SUPPORT)
	var floor_debate := GameState.level_runner.current_stage()
	assert_eq(OutcomePresenter.bill_changes(floor_debate, "win"), RunStance.stance_drift_preview(GameState))
	assert_eq(OutcomePresenter.bill_changes(floor_debate, "loss"), {}, "a lost room moves nobody on the bill")
	RunAmendment.table(GameState)
	assert_eq(OutcomePresenter.bill_changes(GameState.level_runner.current_stage(), "loss"), {}, "the reaction came when it was tabled")


func test_amendment_rooms_do_not_change_what_an_organization_likes() -> void:
	var rooms := DataDB.floor_votes.values().map(func(bill: Dictionary) -> String: return str(bill.get("amendment_stage", "")))
	for question: Dictionary in DataDB.taste_questions()["stage"]:
		var asked_in: Array = question.get("stage_ids", [])
		assert_true(asked_in.is_empty() or asked_in.any(func(id: String) -> bool: return not rooms.has(id)), str(question["id"]))
