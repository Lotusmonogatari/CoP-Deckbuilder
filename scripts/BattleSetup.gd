class_name BattleSetup
extends RefCounted
## Builds the configuration a battle needs, out of the game's data files.
##
## WHY THIS EXISTS
## The rules engine in scripts/rules/ is deliberately cut off from everything
## else: it never reads a file and never asks an autoload for anything. That
## separation is what lets the whole of it be tested without the game running.
##
## But something has to fetch the stage, the opponent and the deck and hand
## them over. That is this file's only job. It knows about DataDB, and it
## knows what shape BattleEngine.setup() wants, and nothing else.
##
## It sits at the top of scripts/ rather than in rules/ or ui/, because it is
## neither: putting it in rules/ would break the rule that rules code touches
## no autoloads, and it draws nothing on screen.
##
## USE
##     var config := BattleSetup.for_level_stage("LV06", "ST02")
##     var engine := BattleEngine.new()
##     engine.setup(config)


## Builds a battle straight from a level ID and a stage ID — the normal way
## to open one stage of a real level without going through a LevelRunner
## first (the battle screen's own editor-default fallback uses this; the
## in-level route is for_playtest_stage(), fed by LevelRunner.current_stage()
## on an already-expanded level).
##
## `meta` is the player's current standing; leave it out and the starting
## values from sanban.json are used.
static func for_level_stage(level_id: String, stage_id: String, meta: Dictionary = {}) -> Dictionary:
	var expanded := expand_level(DataDB.get_level(level_id))
	for stage: Dictionary in expanded.get("stages", []):
		if str(stage.get("stage_id", "")) == stage_id:
			return for_playtest_stage(stage, {}, meta)

	push_error("BattleSetup: %s has no stage '%s'." % [level_id, stage_id])
	return {}


## Expands one of levels.json's 30 flat rows (stage_1..stage_10, no opponent
## column) into the { level_id, stages: [...] } shape LevelRunner.gd already
## understands — the same shape the old hand-written levels.json used to
## produce, so LevelRunner needed no changes for this migration.
##
## Each entry in "stages" is a full row from DataDB.stages (so segment_mix,
## every win_delta_*/loss_delta_* field, everything LevelRunner already reads
## is present) plus:
##   seq                1, 2, 3... in stage_1..stage_10 order, skipping nulls
##   opponents          the opponent(s) for a combat stage — one, or several
##                      drawn from the eligible pool when sequence_mode
##                      calls for it (a committee stage among them)
##
## Who fights whom is not in the workbook — see _opponent_for()'s own
## comment for how that is decided, and how to pin one by hand.
static func expand_level(level: Dictionary) -> Dictionary:
	if level.is_empty():
		return {}

	var level_id := str(level.get("level_id", ""))
	var stages: Array = []

	for slot in range(1, 11):
		# An empty slot is JSON null, not "" — most levels use fewer than
		# ten. str(null) in GDScript is the literal text "<null>", not an
		# empty string, so the null check has to happen before the str()
		# cast or an unused slot is mistaken for a stage called "<null>".
		var raw_stage_id: Variant = level.get("stage_%d" % slot)
		if raw_stage_id == null:
			continue
		var stage_id := str(raw_stage_id).strip_edges()
		if stage_id.is_empty():
			continue

		var stage := build_stage_for_slot(level_id, stage_id, slot)
		if stage.is_empty():
			continue
		stage["seq"] = stages.size() + 1
		var level_bill := str(DataDB.get_level_subject(level_id).get("bill_id", ""))
		if not level_bill.is_empty() and not stage.has("bill_id"):
			stage["bill_id"] = level_bill
		stages.append(stage)

	var expanded := level.duplicate(true)
	expanded["stages"] = stages
	return expanded


## Draws the level's rooms again once the player has picked a side in a topic level (2026-12-20, Cameron): the opponents were drawn when the
## level began, before any lean existed, and the draw now leans toward the side against the player (_opposing_people). Only ordinary Combat rooms
## are redrawn; a one-on-one member fight, a whip fight and rooms with no drawn opponent are left alone. `stages` is the level runner's own list.
static func reseat_for_stance(level: Dictionary, stages: Array) -> void:
	var level_id := str(level.get("level_id", ""))
	var index := 0
	for slot in range(1, 11):
		var raw: Variant = level.get("stage_%d" % slot)
		if raw == null or str(raw).strip_edges().is_empty():
			continue
		if index >= stages.size():
			return
		var stage: Dictionary = stages[index]
		index += 1
		if str(stage.get("mode", "")) != "Combat" or bool(stage.get("member_fight", false)) or stage.has("whip") \
				or (stage.get("opponents", []) as Array).is_empty():
			continue
		for person: Variant in (stage["opponents"] as Array):
			var old_id := str((person as Dictionary).get("opp_id", ""))
			GameState.faced_people[old_id] = maxi(int(GameState.faced_people.get(old_id, 0)) - 1, 0)
		var seated := _opponents_for(level_id, str(stage.get("stage_id", "")), slot, _opponent_count(stage))
		if seated.is_empty():
			continue
		stage["opponents"] = seated
		for person: Variant in seated:
			var new_id := str((person as Dictionary).get("opp_id", ""))
			GameState.faced_people[new_id] = int(GameState.faced_people.get(new_id, 0)) + 1


## A bill with each position carrying what the Floor Vote screen needs: the
## party's name and colour, and how strongly it reacts (salience factor).
static func enriched_floor_vote(source: Dictionary) -> Dictionary:
	var bill := source.duplicate(true)
	var positions: Array = (bill.get("positions", []) as Array).duplicate(true)
	for position: Dictionary in positions:
		var party := DataDB.get_party_by_id(str(position.get("party_id", "")))
		position["party_name"] = str(party.get("name", ""))
		position["party_color"] = [party.get("r", 128), party.get("g", 128), party.get("b", 128)]
		position["favorability_factor"] = salience_factor(position)
	bill["positions"] = positions
	return bill


## True for a "BIxx" value — a bill, not a Stage ID. A level's own stage
## sequence can hold either kind of thing in any slot (2026-09-27 pull);
## this is the one place both this file and DataDB.gd tell them apart.
static func _is_bill_id(value: String) -> bool:
	if value.begins_with("BI") and value.length() > 2 and value.substr(2).is_valid_int():
		return true
	# A composed (patron) bill registered for this run.
	return not DataDB.component_ids_of(value).is_empty()


## Enriches a bare stages.json row into a battle/visitor-ready stage dict —
## opponents, or a drawn visitor pool, plus
## question_pool_size — exactly what expand_level()'s own per-slot loop needs,
## factored out here so a stage dealt with the level from the start and one
## forced in later by a crisis trigger (GameState.gd, LevelRunner.
## insert_stage()) are built identically. Leaves `seq` for the caller: only
## it knows where in the queue this stage is landing.
##
## Empty (with a warning already logged) when `stage_id` doesn't exist —
## the same failure expand_level() always tolerated for a bad levels.json
## row.
static func build_stage_for_slot(level_id: String, stage_id: String, slot: int) -> Dictionary:
	# A "BIxx" value (2026-09-27 pull) is a bill, not a Stage ID — a level
	# names its own Floor Vote by naming the bill directly, the same slot
	# series every other room uses. It always means ST23; the bill itself is
	# looked up by level_id below, in the "Vote" branch.
	var real_stage_id := str(DataDB.get_rule("bill_vote_stage", "")) if _is_bill_id(stage_id) else stage_id

	var stage := DataDB.get_stage(real_stage_id)
	if stage.is_empty():
		push_warning("BattleSetup: %s names stage '%s', which does not exist." % [level_id, stage_id])
		return {}
	stage = stage.duplicate(true)
	# The one-on-one fight is whatever Combat stage follows a Member Visit stage, so a bill can have visit
	# and fight stages of its own (BI60, 2026-12-16) as well as the shared ST260 and ST261.
	stage["member_fight"] = str(stage.get("mode", "")) == "Combat" and _follows_visit(level_id, slot)

	match str(stage.get("mode", "")):
		"Vote":
			_fill_vote_stage(stage, level_id)
			return stage
		"Trade":
			_fill_trade_stage(stage, level_id)
			return stage
		"Visit":
			_fill_visit_stage(stage, level_id, stage_id, slot)
			return stage
		"Non-combat":
			_fill_visitor_stage(stage, level_id, stage_id, slot)
		_:
			_fill_combat_stage(stage, level_id, stage_id, slot)

	_add_bill_and_pool_size(stage, level_id, stage_id)
	return stage


## National Assembly Floor Voting (ST23): not a battle and not a
## visitor room — a single Yes/No/Abstain choice against one bill,
## generic and reusable exactly like a combat stage, except what's
## specific to THIS level is a bill (Floor Vote Bills/Party Positions,
## floor_votes.json) rather than an opponent. FloorVoteEngine has no
## DataDB of its own, so party_id -> party name is resolved here, the
## same separation BattleEngine/CardResolver already keep.
static func _fill_vote_stage(stage: Dictionary, level_id: String) -> void:
	stage["opponents"] = []
	stage["visitors"] = []
	stage["floor_vote"] = enriched_floor_vote(DataDB.get_floor_vote(level_id))
	stage["question_pool_size"] = 0


## A lobbyist's trade (influence building step C): the lobbyist and the
## questions were drawn when the patron level was built.
static func _fill_trade_stage(stage: Dictionary, level_id: String) -> void:
	stage["opponents"] = []
	stage["visitors"] = []
	stage["trade"] = (DataDB.get_level(level_id).get("trade", {}) as Dictionary).duplicate(true)
	stage["question_pool_size"] = 0


## A member visit (influence building, 2026-10-19): the member and the
## questions were drawn when the patron level was built (PatronLevel).
static func _fill_visit_stage(stage: Dictionary, level_id: String, stage_id: String, slot: int) -> void:
	stage["opponents"] = []
	stage["visitors"] = []
	var visit_index := _visit_index(level_id, stage_id, slot)
	stage["visit_index"] = visit_index
	stage["visit"] = _visit_of(level_id, visit_index).duplicate(true)
	stage["question_pool_size"] = 0


## Office Hours (and the Steering Committee check-in, ST22): not a
## battle, so no opponent at all — a drawn pool of visitors instead,
## each with its own drawn question already attached, resolved once
## here the same way a combat stage's opponent(s) and question pool
## are.
static func _fill_visitor_stage(stage: Dictionary, level_id: String, stage_id: String, slot: int) -> void:
	stage["opponents"] = []
	var drawn_visitors: Array = []
	if stage_id == PatronVisit.STAGE:
		# The sponsoring organization's representative, built with the
		# level (PatronVisit), each entry with its question attached.
		var patron_visit: Dictionary = DataDB.get_level(level_id).get("patron_visit", {})
		drawn_visitors = (patron_visit.get("visitors", []) as Array).duplicate(true)
	else:
		for visitor: Dictionary in _visitors_for(level_id, stage_id, slot, _opponent_count(stage)):
			var with_question := visitor.duplicate(true)
			with_question["question"] = _question_for_visitor(str(visitor.get("visitor_id", "")), level_id)
			drawn_visitors.append(with_question)
	stage["visitors"] = drawn_visitors


## Seats whoever is argued with in a Combat stage: the room's own draw, the
## party's whip, or the member who just visited.
static func _fill_combat_stage(stage: Dictionary, level_id: String, stage_id: String, slot: int) -> void:
	# A committee stage (ST01, ST09-ST18) is an ordinary Combat stage
	# like any other here — sequence_mode "reset" and a real
	# opponent_count are what make it draw several opponents from its
	# eligible pool and fight them one at a time, not a special branch.
	stage["opponents"] = _opponents_for(level_id, stage_id, slot, _opponent_count(stage))
	# Whoever the level pins to this room leads it: they also speak first on the way in (StageTransition.pick_speakers()'s lock).
	stage["lead_id"] = str(_resolve_pin(level_id, stage_id, slot).get("opp_id", ""))
	stage["visitors"] = []
	if PlaysIf.condition(stage) == PlaysIf.LEAN_AGAINST_PARTY:
		_seat_whip(stage, level_id)
	if bool(stage.get("member_fight", false)):
		_seat_visiting_member(stage, level_id, stage_id, slot)
	stage["moves_tier"] = _moves_tier(stage, DataDB.get_level(level_id))
	if DataDB.get_level(level_id).has("debate"):
		RunDebate.dress(stage, DataDB.get_level(level_id)["debate"])   # the campaign's debate (2026-12-26)
	if DataDB.get_level(level_id).has("hall"):
		RunHall.dress(stage, DataDB.get_level(level_id)["hall"])   # a hall an organization hosts (2026-12-26)


## Which tier's stronger moves the room's opponents make (LateMoves, 2026-12-24): the level's own tier, but 0 (their usual moves) in a whip
## fight, a one-on-one with a member who visited, and a level a crisis forces on the player.
static func _moves_tier(stage: Dictionary, level: Dictionary) -> int:
	if PlaysIf.condition(stage) == PlaysIf.LEAN_AGAINST_PARTY or bool(stage.get("member_fight", false)) or SpecialLevels.is_special(level):
		return 0
	return SafeNum.to_int(level.get("tier"), 0)


## The room's opponents with the moves they make in a level of this tier. Worked out when the fight is set up rather than when they are seated,
## because a transition or a side pick may seat other people after the level began.
static func _with_late_moves(stage: Dictionary) -> Array:
	var opponents: Array = stage.get("opponents", [])
	var tier := SafeNum.to_int(stage.get("moves_tier"), 0)
	if tier <= 0:
		return opponents
	var share := LateMoves.share_of(stage, DataDB.balance)
	return opponents.map(func(person: Dictionary) -> Dictionary:
		var out := person.duplicate()
		if person.get("intent_pattern") is Array:
			out["intent_pattern"] = LateMoves.pattern(person["intent_pattern"], person, tier, share)
		return out)


## A whip fight inside a level (Plays If = lean_against_party, 2026-12-15) is against the party's whip, not a room draw;
## the fight carries who and what was asked, so losing it locks the vote (RunScenes._record_whip_result).
static func _seat_whip(stage: Dictionary, level_id: String) -> void:
	var whip := RunScenes.level_whip(GameState, level_id)
	var fighter := RunScenes.whip_opponent(GameState, str(whip.get("opp_id", ""))) if not whip.is_empty() else {}
	if not fighter.is_empty():
		stage["opponents"] = [fighter]
		stage["whip"] = whip


## The one-on-one fight is against the member who visited.
static func _seat_visiting_member(stage: Dictionary, level_id: String, stage_id: String, slot: int) -> void:
	var visit_index := _visit_index(level_id, stage_id, slot)
	stage["visit_index"] = visit_index
	var visit: Dictionary = _visit_of(level_id, visit_index)
	var member := DataDB.get_opponent(str(visit.get("opp_id", ""))) if not visit.is_empty() else {}
	stage["opponents"] = [member] if not member.is_empty() else []
	# "Convince <the member>" (Cameron, 2026-11-05); the Stages tab's own
	# name, "Convince Your Colleague", stays when no member is known.
	if not member.is_empty():
		stage["name_en"] = Text.say("stage.convince_member", {"name": str(member.get("name", member.get("name_en", "")))})


## Marks the stage with the bill it is about, and counts the questions it could ask.
static func _add_bill_and_pool_size(stage: Dictionary, level_id: String, stage_id: String) -> void:
	# A level about a bill (2026-10-18) carries the bill's ID on its Combat
	# stages, so the questions and lines written about that bill reach them.
	var bill_id := str(DataDB.get_level_subject(level_id).get("bill_id", ""))   # a bill, or a topic (TPxx)
	# A whip fight is about the bill the whip asks about, so the lines written for that bill reach it.
	if bill_id.is_empty():
		bill_id = str(DataDB.get_level(level_id).get("whip_bill", ""))
	if not bill_id.is_empty():
		stage["bill_id"] = bill_id

	# LevelRunner.problems() needs to know whether a stage has anything to
	# push back with — opponents, or questions — before it can be played,
	# but it never touches DataDB itself. A real workbook stage never
	# writes its questions out longhand (that "questions" key is a
	# hand-written playtest fixture's shape); it names its pool in
	# "question_pool" instead and the questions are drawn from
	# DataDB.questions at battle setup. Resolving the pool's size here, the
	# same place "opponents" is resolved, is what lets LevelRunner see a
	# real stage's pool at all.
	#
	# Its own name, NOT "questions_count" (2026-09-27): the engine reads
	# questions_count as how many questions the room ASKS. Writing the whole
	# pool's size (20) there made the press conference deal 20 questions
	# against its 5-turn clock — "Question 6 of 20" on screen, then a loss
	# on time with the questions nowhere near done.
	stage["question_pool_size"] = (DataDB.questions.get(_question_pool_name(stage, stage_id), []).size()
		+ DataDB.get_stage_questions(stage_id).size() + bill_questions_for(bill_id, stage_id).size())


## Which member visit a Member Visit or Win Over a Member stage belongs to:
## 1 for the first such stage in the level, 2 for the second. A stage added
## to a running level (`slot` below 1) counts as the first.
## The Nth visit of a level: a sponsored bill's own (drawn when it was built), else the
## one a workbook level names (RunLevel.level_visit).
static func _visit_of(level_id: String, visit_index: int) -> Dictionary:
	var own: Variant = DataDB.get_level(level_id).get(PatronLevel.visit_key(visit_index))
	if own is Dictionary and not (own as Dictionary).is_empty():
		return own
	return RunLevel.level_visit(GameState, level_id, visit_index)


static func _visit_index(level_id: String, stage_id: String, slot: int) -> int:
	var level := DataDB.get_level(level_id)
	# Count the visits before this one; a fight counts the visit it follows.
	var earlier := 0
	for number in range(1, slot):
		if str(DataDB.get_stage(str(level.get("stage_%d" % number, ""))).get("mode", "")) == "Visit":
			earlier += 1
	if str(DataDB.get_stage(stage_id).get("mode", "")) != "Visit":
		earlier -= 1   # the fight's own visit is one of those counted
	return earlier + 1


## Whether the stage in `slot` comes straight after a Member Visit stage of the same level.
static func _follows_visit(level_id: String, slot: int) -> bool:
	if slot < 2:
		return false
	var before: Variant = DataDB.get_level(level_id).get("stage_%d" % (slot - 1))
	return before != null and str(DataDB.get_stage(str(before)).get("mode", "")) == "Visit"


## The questions written about a bill (Stage Questions rows with a Bill ID)
## that this stage may ask: all of them, or only those whose Stage ID cell also
## names this stage.
static func bill_questions_for(bill_id: String, stage_id: String) -> Array:
	if bill_id.is_empty():
		return []
	var asked := DataDB.get_bill_questions(bill_id).filter(func(question: Dictionary) -> bool:
		var named: Variant = question.get("stage_ids")
		return not (named is Array) or (named as Array).is_empty() or (named as Array).has(stage_id))
	# The Amendment Debate asks about the amendment, when questions were written for it.
	return DataDB.own_lines_first(asked, stage_id, func(question: Dictionary) -> bool:
		var named: Variant = question.get("stage_ids")
		return named is Array and not (named as Array).is_empty())


## The same enrichment, for a stage forced into an ALREADY-RUNNING level by
## a crisis trigger rather than dealt with it from the start (Jiban/party
## support crossing a threshold — GameState.gd, MetaRules.gd). Slot is
## always -1: a dynamically-inserted stage is never a hand-authored
## level_opponent_overrides.json/level_visitor_overrides.json pin (those
## always match a real slot, >= 1), so this always gets the dynamic pick,
## the same as a level with no pin for that slot.
static func build_inserted_stage(level_id: String, stage_id: String) -> Dictionary:
	return build_stage_for_slot(level_id, stage_id, -1)


## Every opponent eligible for a stage — every opponents.json row whose own
## "stages" list names this STxx — in a stable, deterministic order (lowest
## opp_id first) so the same data always resolves the same way.
##
## Fetched through DataDB.get_opponent() rather than read straight off
## DataDB.opponents, so each one already carries its built intent_pattern —
## an opponent handed to a battle without it plays as the generic default,
## which is exactly the bug this would otherwise reintroduce for every level.
static func eligible_opponents(stage_id: String, level_id: String = "") -> Array:
	# Never the player's own name (Cameron, 2026-09-26): four opponents share
	# a name with a protagonist — the same character, before being cast as
	# playable — and the workbook leaves their own Stage column blank so the
	# dynamic pick never reaches them. This is the general case that guards
	# for: whoever plays as them should never then run into themselves,
	# whether that is one of today's four or one the workbook adds later.
	var player_name := str(DataDB.player.get("name_en", "")).strip_edges()
	var found: Array = []
	for opponent: Dictionary in DataDB.get_opponents_for_stage(stage_id):
		var candidate := DataDB.get_opponent(str(opponent.get("opp_id", "")))
		if not player_name.is_empty() and str(candidate.get("name", "")).strip_edges() == player_name:
			continue
		found.append(candidate)
	# In a level locked to a protagonist, the other protagonists join the pool of every battle room that
	# already seats members of parliament (Cameron, 2026-12-16).
	if not level_id.is_empty() and str(DataDB.get_stage(stage_id).get("mode", "")) == "Combat" and _seats_members(found):
		var seated := {}
		for person: Dictionary in found:
			seated[str(person.get("opp_id", ""))] = true
		for rival: Dictionary in rival_protagonists(level_id):
			if not seated.has(str(rival.get("opp_id", ""))):
				found.append(rival)
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("opp_id", "")) < str(b.get("opp_id", "")))
	return _own_party_filter(stage_id, found)


## The other protagonists' Opponents rows when `level_id` is locked to the protagonist in play, else [].
## The player's own row is never among them, and an open level has no rivals.
static func rival_protagonists(level_id: String) -> Array:
	var locked: Variant = DataDB.get_level(level_id).get("protagonist")
	var own_id := str(DataDB.player.get("player_id", ""))
	if not (locked is Array) or (locked as Array).is_empty() or not (locked as Array).has(own_id):
		return []
	var own_name := str(DataDB.player.get("name_en", "")).strip_edges()
	var rivals: Array = []
	for protagonist: Dictionary in DataDB.protagonists:
		var name := str(protagonist.get("name_en", "")).strip_edges()
		if name == own_name:
			continue
		for opponent: Dictionary in DataDB.opponents:
			if str(opponent.get("name", "")).strip_edges() == name:
				rivals.append(DataDB.get_opponent(str(opponent.get("opp_id", ""))))
				break
	return rivals


## Whether a room's pool holds anyone but reporters (a press room stays a press room).
static func _seats_members(pool: Array) -> bool:
	return pool.any(func(o: Dictionary) -> bool: return str(o.get("role", "")).strip_edges() != "Journalist")


## A room marked "Own Party Only" on the Stages tab (the party caucus,
## Cameron 2026-10-12) seats only MPs of the player's own party. If the
## workbook seats nobody from that party there, the room falls back to
## everyone eligible, with a warning, rather than having nobody to fight.
static func _own_party_filter(stage_id: String, found: Array) -> Array:
	if str(DataDB.get_stage(stage_id).get("own_party_only", "")).strip_edges() != "Yes":
		return found
	var party := str(DataDB.player.get("party", "")).strip_edges()
	var own: Array = found.filter(func(o: Dictionary) -> bool:
		return str(o.get("party", "")).strip_edges() == party)
	if own.is_empty():
		push_warning("BattleSetup: %s is Own Party Only, but nobody from %s lists it; seating everyone eligible." % [stage_id, party])
		return found
	return own


## The room's questions with an asker who is actually in the room and of a
## party the question allows (QuestionAskers, 2026-10-12).
static func questions_for_room(questions: Array, stage_id: String) -> Array:
	var party_names := {}
	for party: Dictionary in DataDB.parties:
		party_names[str(party.get("party_id", ""))] = str(party.get("name", ""))
	return QuestionAskers.resolve(questions, eligible_opponents(stage_id),
		str(DataDB.player.get("party", "")).strip_edges(), party_names)


## The hand-written pin for one level+slot from
## data/level_opponent_overrides.json, or null when there isn't one.
static func _override_for(level_id: String, slot: int) -> Variant:
	for row: Dictionary in DataDB.level_opponent_overrides:
		if str(row.get("level_id", "")) == level_id and int(row.get("slot", -1)) == slot:
			return row
	return null


## Which single opponent a level's non-committee stage fights.
##
## [DEFAULT] Cameron settled this 2026-09-22: read it DYNAMICALLY off the
## Opponents tab's own "stages" list rather than storing a chosen opponent per
## level, so adding or editing an opponent's eligible stages is the whole job
## — no level data to touch. Where more than one opponent is eligible, one is
## drawn at random each time the level is set up (Cameron, 2026-10-07; it was
## the lowest opp_id, arbitrary but stable, until then). A pin still wins.
##
## data/level_opponent_overrides.json can PIN a specific opponent to a
## specific level+stage slot; a pin always wins when it names someone who
## really is eligible for that stage, and falls back to the dynamic pick
## (with a warning) otherwise, rather than seating someone in a room the
## workbook does not say they belong in.
static func _opponent_for(level_id: String, stage_id: String, slot: int) -> Dictionary:
	# A whip fight (P15, 2026-11-23) is against the whip the scene picked: the level carries their opponent ID and the room's own
	# Stage cell is not consulted (a minister or a leader is not listed for it).
	var whip_pin := str(DataDB.get_level(level_id).get("opponent_pin", ""))
	if not whip_pin.is_empty():
		var whip := RunScenes.whip_opponent(GameState, whip_pin)
		if not whip.is_empty():
			return whip
	var eligible := eligible_opponents(stage_id, level_id)
	var pinned := _resolve_pin(level_id, stage_id, slot)
	if not pinned.is_empty():
		return pinned
	var drawn := PeopleDraw.pick(eligible, "opp_id", GameState.faced_people, 1, [], _rng(), _opposing_people(eligible), Levers.whole("topic_opposing_draw_percent"))
	return drawn[0] if not drawn.is_empty() else {}


## The opponent ids in `eligible` who belong to the side AGAINST the player's lean, in a level about a topic (2026-12-20, Cameron): the
## room draw then leans toward them. Their side is their organization (the Opponents tab's Affiliation) against the stance's sides.
## Empty outside a topic level, before a lean is picked, or when the side has no members, so a bill level draws as it always has.
static func _opposing_people(eligible: Array) -> Array:
	if not str(GameState.bill_stance.get("bill_id", "")).begins_with(DataDB.TOPIC_PREFIX) or RunStance.stance_lean(GameState).is_empty():
		return []
	var theirs: Array = BillStance.other_side(RunStance.stance_sides(GameState), RunStance.stance_lean(GameState))
	var out: Array = []
	for person: Variant in eligible:
		if theirs.has(str((person as Dictionary).get("affiliation", ""))):
			out.append(str((person as Dictionary).get("opp_id", "")))
	return out


## A fixed seed for the people draws, or -1 (the game: every draw is random).
## A test, a bug report or a challenge run sets it to replay who gets seated
## (audit C-8, 2026-11-16). Each draw takes the next number from it, so one
## seed gives the same whole sequence of draws, not the same person each time.
static var people_seed := -1
static var _people_draws := 0


## Starts the people draws over from `seed_value` (-1 goes back to random).
static func seed_people_draws(seed_value: int) -> void:
	people_seed = seed_value
	_people_draws = 0


## One generator for the people draws: random unless seed_people_draws() fixed it.
static func _rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	if people_seed >= 0:
		_people_draws += 1
		rng.seed = people_seed * 1000003 + _people_draws
	else:
		rng.randomize()
	return rng


## How many opponents a non-committee stage fights, from its own
## "opponent_count" range column (a proposed stages.json addition, the same
## "min-max" range-string convention as Levels' bonus-win columns — exported
## as {"min","max"} or null). No column, or a range that only ever rolls 1,
## is the same single-opponent stage every canon row plays today; the roll
## itself is unseeded, matching how every other range in the game (a level's
## bonus_win_range_*, RunMeta._roll_range()) is already rolled.
static func _opponent_count(stage: Dictionary) -> int:
	var declared: Variant = stage.get("opponent_count")
	if not (declared is Dictionary) or not (declared as Dictionary).has("min"):
		return 1
	var low := int((declared as Dictionary)["min"])
	var high := int((declared as Dictionary)["max"])
	if high <= low:
		return maxi(low, 1)
	return randi_range(low, high)


## `count` opponents for a non-committee stage whose "opponent_count" calls
## for more than one, in sequence — what CARRIES OVER between them (energy,
## hand, gaffe, or a fresh start each time) is a separate question, answered
## entirely by the stage's own "sequence_mode" (BattleEngine._sequence_mode);
## this function only decides WHO is in the sequence. Same dynamic-by-default
## rule as _opponent_for(): a pin fills the first slot, lowest opp_id among
## the rest of the eligible pool fills however many more are needed. A stage
## whose eligible pool is smaller than its own opponent_count plays with
## whoever exists rather than failing setup outright — an empty list here
## simply means the stage has nobody to fight, the same as any other empty
## opponent pool.
static func _opponents_for(level_id: String, stage_id: String, slot: int, count: int) -> Array:
	if count <= 1:
		var opponent := _opponent_for(level_id, stage_id, slot)
		return [opponent] if not opponent.is_empty() else []

	var eligible := eligible_opponents(stage_id, level_id)
	var chosen: Array = []

	var pinned := _resolve_pin(level_id, stage_id, slot)
	if not pinned.is_empty():
		chosen.append(pinned)

	# A random draw that leans toward people the player has met least this
	# run (PeopleDraw, Cameron 2026-10-13): the same person can come back, but
	# nobody is seated twice in one stage. Like every other roll here it is
	# unseeded.
	var excluded: Array = [str(pinned.get("opp_id", ""))] if not pinned.is_empty() else []
	chosen.append_array(PeopleDraw.pick(eligible, "opp_id", GameState.faced_people,
		count - chosen.size(), excluded, _rng(), _opposing_people(eligible), Levers.whole("topic_opposing_draw_percent")))

	return chosen


## Looks up and validates one level+slot's override row, if any. Returns an
## empty dictionary where there is none, the pin names someone who does not
## exist, or the pin names someone not eligible for that stage — in the last
## two cases with a warning, since a pin that cannot be honoured should be
## noticed rather than silently ignored.
static func _resolve_pin(level_id: String, stage_id: String, slot: int) -> Dictionary:
	var override_row: Variant = _override_for(level_id, slot)
	if override_row == null:
		return {}

	var opp_id := str((override_row as Dictionary).get("opp_id", ""))
	var pinned := DataDB.get_opponent(opp_id)
	if pinned.is_empty():
		push_warning("BattleSetup: %s slot %d pins unknown opponent '%s'." % [level_id, slot, opp_id])
		return {}
	var seated := eligible_opponents(stage_id, level_id).any(func(o: Dictionary) -> bool:
		return str(o.get("opp_id", "")) == opp_id)
	if not (pinned.get("stages", []) as Array).has(stage_id) or not seated:
		push_warning(("BattleSetup: %s slot %d pins %s, who is not eligible for %s. "
			+ "Falling back to the dynamic pick.") % [level_id, slot, opp_id, stage_id])
		return {}
	return pinned


# ---------------------------------------------------------------------------
# Office Hours (design/proposals/office_hours.md) — visitor selection.
#
# Every function below is the direct twin of the opponent one just above it:
# same dynamic-by-default rule (every eligible visitor, drawn at random; a
# pin in level_visitor_overrides.json can name one specifically),
# same fallback behaviour on an unresolvable pin. Kept as separate functions
# rather than generalising both into one, because "eligible for a stage" and
# "who is in the room" mean different things for a person you argue with and
# a person you talk to — the moment they diverge (and Office Hours already
# diverges: no committee shape, no sequence_mode) sharing the code would cost
# more than these few lines of duplication save.
# ---------------------------------------------------------------------------

## Every visitor eligible for a stage, in a stable, deterministic order
## (lowest visitor_id first) — the same shape and reason as
## eligible_opponents().
static func eligible_visitors(stage_id: String) -> Array:
	var found := DataDB.get_visitors_for_stage(stage_id)
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("visitor_id", "")) < str(b.get("visitor_id", "")))
	return found


## The visitors this office's room draws from (two offices, 2026-11-20): constituents come to the District, fellow
## members and party people to the Capitol, and an Either visitor to both. If `count` visitors are wanted and fewer
## belong here, the room is filled out with the others, so a room never seats fewer people than it always has.
static func prefer_here(eligible: Array, count: int, met: Dictionary = GameState.faced_people) -> Array:
	var here: Array = eligible.filter(func(visitor: Dictionary) -> bool:
		return Offices.is_here(visitor.get("location"), GameState.office_location))
	if here.size() >= count:
		return here
	var others: Array = eligible.filter(func(visitor: Dictionary) -> bool:
		return not Offices.is_here(visitor.get("location"), GameState.office_location))
	# The filler is drawn at random, not lowest ID first (Cameron, 2026-12-14), so a room with few people of its own office
	# lets every eligible visitor from the other office take a turn; those met least often come first (2026-12-24, Cameron), so a
	# second trip to a city brings new faces while there are any.
	return here + PeopleDraw.pick(others, "visitor_id", met, count - here.size(), [], _rng())


## The hand-written pin for one level+slot from
## data/level_visitor_overrides.json, or null when there isn't one.
static func _visitor_override_for(level_id: String, slot: int) -> Variant:
	for row: Dictionary in DataDB.level_visitor_overrides:
		if str(row.get("level_id", "")) == level_id and int(row.get("slot", -1)) == slot:
			return row
	return null


## Looks up and validates one level+slot's visitor pin, if any — same
## contract as _resolve_pin().
static func _resolve_visitor_pin(level_id: String, stage_id: String, slot: int) -> Dictionary:
	var override_row: Variant = _visitor_override_for(level_id, slot)
	if override_row == null:
		return {}

	var visitor_id := str((override_row as Dictionary).get("visitor_id", ""))
	var pinned := DataDB.get_visitor(visitor_id)
	if pinned.is_empty():
		push_warning("BattleSetup: %s slot %d pins unknown visitor '%s'." % [level_id, slot, visitor_id])
		return {}
	if not (pinned.get("stages", []) as Array).has(stage_id):
		push_warning(("BattleSetup: %s slot %d pins visitor %s, who is not eligible for %s. "
			+ "Falling back to the dynamic pick.") % [level_id, slot, visitor_id, stage_id])
		return {}
	return pinned


## How strongly a party reacts to a bill, from its Salience cell on the
## Party Positions tab (PartySalience.factor) and the three Balance levers.
## 1.0 when the cell is blank, so unscored bills behave as before.
static func salience_factor(position: Dictionary) -> float:
	return PartySalience.factor(position.get("salience"),
		Levers.num("party_salience_reference"),
		Levers.num("party_salience_min_factor"),
		Levers.num("party_salience_max_factor"))


## `count` visitors for a Non-combat stage, drawn from its eligible pool —
## same shape as _opponents_for(), reusing that same "count" (the stage's
## own Opponent Count range column; Office Hours does not get a second,
## parallel column just to mean the same thing for visitors instead of
## opponents, per office_hours.md §1.3).
static func _visitors_for(level_id: String, stage_id: String, slot: int, count: int) -> Array:
	var everyone := eligible_visitors(stage_id)
	var subject := str(DataDB.get_level_subject(level_id).get("bill_id", ""))
	var met := _met_about(subject, everyone)
	var eligible := prefer_here(everyone, maxi(count, 1) + 1, met)
	var pinned := _resolve_visitor_pin(level_id, stage_id, slot)
	if pinned.is_empty():
		pinned = _visitor_with_a_question_on(subject, everyone)

	if count <= 1:
		if not pinned.is_empty():
			return [pinned]
		return PeopleDraw.pick(eligible, "visitor_id", met, 1, [], _rng())

	var chosen: Array = []
	if not pinned.is_empty():
		chosen.append(pinned)

	# Same lean-toward-the-unmet draw as opponents (PeopleDraw).
	var excluded: Array = [str(pinned.get("visitor_id", ""))] if not pinned.is_empty() else []
	chosen.append_array(PeopleDraw.pick(eligible, "visitor_id", met,
		count - chosen.size(), excluded, _rng()))

	return chosen


## How often each visitor has been met, for the draw. Someone who has already asked about this bill or topic counts as met more than
## anybody who has not (2026-12-24, Cameron): otherwise a face known well from home would lose its chair to one from the last trip.
static func _met_about(bill_id: String, visitors: Array) -> Dictionary:
	if bill_id.is_empty():
		return GameState.faced_people
	var met := GameState.faced_people.duplicate()
	var most := 0
	for count: Variant in met.values():
		most = maxi(most, int(count))
	for visitor: Dictionary in visitors:
		var id := str(visitor.get("visitor_id", ""))
		var asked: Array = GameState.visitor_questions_asked.get(id, [])
		if not asked.is_empty() and DataDB.get_questions_for_visitor(id, bill_id).any(func(question: Dictionary) -> bool:
				return question.get("bill_ids") is Array and (question["bill_ids"] as Array).has(bill_id) and asked.has(str(question["question_id"]))):
			met[id] = int(met.get(id, 0)) + most + 1
	return met


## A visitor who has come about the level's bill (a Visitor Questions row names both) takes the first seat in its Office Hours, the one met
## least often first (2026-12-24); {} when nobody has. Without this one visitor among seventy would bring the bill's own question.
static func _visitor_with_a_question_on(bill_id: String, eligible: Array) -> Dictionary:
	if bill_id.is_empty():
		return {}
	var asking := eligible.filter(func(visitor: Dictionary) -> bool:
		return DataDB.get_questions_for_visitor(str(visitor.get("visitor_id", "")), bill_id).any(func(question: Dictionary) -> bool:
			return question.get("bill_ids") is Array and (question["bill_ids"] as Array).has(bill_id)))
	var drawn := PeopleDraw.pick(asking, "visitor_id", GameState.faced_people, 1, [], _rng())
	return {} if drawn.is_empty() else drawn[0]


## Which one of a visitor's several possible questions this exchange asks —
## drawn once, here, at setup time, the same reason a stage's own question
## pool is drawn once rather than re-rolled mid-battle. Unseeded, matching
## every other draw/roll in this file. Empty when the visitor has no
## questions at all (DataDB already warns about this at load time; setup
## does not crash over it, the same way a committee with an empty roster
## does not crash — OfficeHoursEngine reports the real problem instead).
static func _question_for_visitor(visitor_id: String, level_id: String = "") -> Dictionary:
	var bill_id := str(DataDB.get_level_subject(level_id).get("bill_id", ""))   # a bill, or a topic (2026-12-24)
	var questions := DataDB.get_questions_for_visitor(visitor_id, bill_id)
	if questions.is_empty():
		return {}
	# In a bill's level, a question written for that bill comes before the visitor's general ones (Cameron, 2026-12-14).
	var about_bill: Array = questions.filter(func(question: Dictionary) -> bool:
		var scope: Variant = question.get("bill_ids")
		return scope is Array and (scope as Array).has(bill_id))
	if not bill_id.is_empty() and not about_bill.is_empty():
		questions = about_bill
		# Among those, one that asks for the player's vote (an answer promises it) comes up more often (2026-12-24).
		var asks_for_vote: Array = questions.filter(func(question: Dictionary) -> bool:
			return ["a", "b", "c", "d"].any(func(letter: String) -> bool:
				return Commitments.of(question, "commitment_" + letter).any(Promises.is_vote)))
		if not asks_for_vote.is_empty() and _rng().randf() * 100.0 < Levers.num("visitor_vote_question_chance"):
			questions = asks_for_vote
	# A question with a Seasons cell is only asked in those seasons' months (Cameron, 2026-11-22); if none is in season, any is.
	var in_season: Array = questions.filter(func(question: Dictionary) -> bool: return GameState.in_season(question))
	if not in_season.is_empty():
		questions = in_season
	# A visitor who returns is asked something new until every applicable question has been asked (Cameron, 2026-12-20).
	var rotation := QuestionRotation.pick(questions,
		GameState.visitor_questions_asked.get(visitor_id, []) as Array, _rng())
	GameState.visitor_questions_asked[visitor_id] = rotation["asked"]
	return rotation["question"]


## Which stage IDs draw from which of data/questions.json's five pools.
##
## [DEFAULT], 2026-09-22: nothing in the new stages.json says which STxx asks
## from which pool — the old link ran through a hand-written
## playtest file (stage_types.json, removed 2026-10-11) that did not line up with the real committee stages this migration adds (it points
## policy_study at ST01 and lobbyist_meeting at ST07, which are not their
## real workbook counterparts). Mapped directly here instead, by the plainest
## reading of each pool's name against the 21 canon stages. ST06 TV Debate is
## not one of the five pools.
##
## ST05 Town Hall now draws too (2026-09-25, Cameron): its bar is
## Shared_pool rather than Single, so it is never is_press_conference() and
## the reporter-shaped question UI never applies to it — see
## OpponentPresenter.show_state()'s own branch on that same check. Instead
## every card played still quietly answers the drawn question the same way
## (BattleEngine._answer_question()), and BattleScreen shows what is being
## asked on the CueBanner itself, as its own default content
## (_announce_question()), rather than swapping the opponent row for a
## reporter the way a press conference does.

## Which of data/questions.json's five pools a stage draws from: its own
## "question_pool" column (every stages.json row carries it, blank for none). Each
## field is read past the <null> trap (BarModel.for_stage()'s own comment)
## separately, empty treated as absent same as there.
static func _question_pool_name(stage: Dictionary, stage_id: String) -> String:
	var pool_value: Variant = stage.get("question_pool")
	if pool_value != null and not str(pool_value).is_empty():
		return str(pool_value).to_lower()
	return ""


## Whether Reputation nudges this stage's opening bar. Checks the stage's own
## "reputation_affects_start" (Yes/No, from a proposed stages.json column,
## read past the <null> trap — BarModel.for_stage()'s own comment — then
## trimmed, unlike that one); a blank or absent cell means No.
static func _reputation_affects_start(stage: Dictionary, stage_id: String) -> bool:
	var raw: Variant = stage.get("reputation_affects_start")
	if raw != null:
		var declared := str(raw).strip_edges()
		if not declared.is_empty():
			return declared.to_lower() == "yes"
	return false


## Builds a battle from one stage — a canon stages.json row, whether it
## arrived via a level's expand_level() (with "opponents" already attached)
## or the old hand-written playtest stage shape. The two produce the same
## kind of dictionary, so BattleEngine cannot tell them apart.
##
## `buffs` is whatever earlier stages of the level left behind, from
## LevelRunner.carried_buffs().
static func for_playtest_stage(stage: Dictionary, buffs: Dictionary = {},
		meta: Dictionary = {}) -> Dictionary:
	if stage.is_empty():
		return {}

	if meta.is_empty():
		meta = starting_meta()

	var opponents := _with_late_moves(stage)
	var stage_id := str(stage.get("stage_id", ""))
	var bonus := backing_bonus(stage)

	var start_adjustment := int(buffs.get("support_bonus", 0)) + int(bonus.get("start_support", 0))
	if bool(stage.get("member_fight", false)):
		# Rapport built in the visit changes how the fight opens.
		start_adjustment += PatronLevel.visit_start_bonus()
	# Reputation opens a press stage for or against the player — the same
	# effect from_row() used to apply for the workbook's module route, now
	# folded in here since a level's expanded stages are real ST04/ST06 rows.
	if _reputation_affects_start(stage, stage_id):
		start_adjustment += MetaRules.press_start_adjustment(
			int(meta.get("Reputation", 50)), DataDB.sanban)

	var config := {
		# Campaign Pressure moves the fight margin (Difficulty.adjust_stage).
		"stage": Difficulty.adjust_stage(with_audience(stage), DataDB.balance_base, GameState.difficulty),
		# The first opponent; the rest arrive as the stage's sequencing is
		# built in phase 3. Until then a stage plays its opening opponent.
		"opponent": opponents[0] if not opponents.is_empty() else {},
		"opponents": opponents,
		"cards": card_table(),
		"affinity": affinity_table(),
		"rules": DataDB.rules,
		"strings": DataDB.strings,
		"meta": meta,
		# The questions this kind of room can ask. The engine deals from it
		# with the battle's own seed, and only where the stage has not
		# written its own questions out longhand. A stage's own type or
		# "question_pool" column (a proposed stages.json addition) wins;
		# QUESTION_POOL_BY_STAGE is the fallback for a canon row with neither.
		"question_pool": questions_for_room(DataDB.questions.get(_question_pool_name(stage, stage_id), []), stage_id),
		# Questions written for this stage itself (Stage Questions tab,
		# 2026-10-12): dealt before the room's own pool, and the only
		# questions a stage with no room pool (a committee) asks.
		"question_pool_first": questions_for_room(DataDB.get_stage_questions(stage_id), stage_id),
		# Questions about the bill this level votes on (Bill ID column,
		# 2026-10-18): up to bill_question_share_percent of the room's questions.
		"question_pool_bill": questions_for_room(
			bill_questions_for(str(stage.get("bill_id", "")), stage_id), stage_id),
		"bill_question_share_percent": Levers.whole("bill_question_share_percent"),
		# A room's own questions take at most this share when it has a pool too
		# (Balance "Questions: Own Share Percent"; Cameron, 2026-11-09).
		"own_question_share_percent": Levers.whole("questions_own_share_percent"),
		# How often a weak answer actually costs tone (§9/§8, 2026-09-28,
		# Cameron: 0.75) — the same number across every question-asking
		# stage, rather than one per stage type. Defaults to 1.0 (always
		# effective) if the Balance tab ever leaves it blank.
		"question_strong_multiplier": Levers.num("question_strong_multiplier"),
		"question_weak_multiplier": Levers.num("question_weak_multiplier"),
		"deck": player_deck(),
		# A good caucus earlier in the level starts this stage ahead, and so
		# does an organisation whose backing you have bought (STAGE_START_BONUS).
		"start_adjustment": start_adjustment,
		"hand_size_bonus": int(bonus.get("hand_size_bonus", 0)),
		"gaffe_sense": RunVenues.gaffe_sense_tier(GameState),
		"cool_off": RunVenues.cool_off_learned(GameState),
		"gaffe_limit_bonus": Difficulty.gaffe_limit_bonus(DataDB.balance_base, GameState.difficulty,
			SafeNum.to_int(stage.get("gaffe_limit"), 0), int(bonus.get("gaffe_limit_bonus", 0))),
	}

	if stage.has("moderator_suits"):
		# The campaign's debate: the moderator asks for a suit each turn, so the room's own questions stay out (2026-12-26).
		for pool: String in ["question_pool", "question_pool_first", "question_pool_bill"]:
			config[pool] = []

	return config


## What the organisations backing you are worth in this room.
##
## Backing only counts where the audience it cares about is actually here:
## a friendly beat reporter does nothing in a caucus with no press in it.
## MetaRules.active_modifiers decides that, off the stage's own mix. Which of
## the three stage-scoped effect types actually apply is then narrowed again
## by the room's type, committee or ID, inside ModifierEffects.battle_start_bonus().
static func backing_bonus(stage: Dictionary) -> Dictionary:
	var owned: Array = []
	for mod_id: String in GameState.owned_modifiers:
		var modifier := DataDB.get_modifier(mod_id)
		if not modifier.is_empty():
			owned.append(modifier)

	var bonus := {"start_support": 0, "hand_size_bonus": 0, "gaffe_limit_bonus": 0}
	if not owned.is_empty():
		var active := MetaRules.active_modifiers(owned, with_audience(stage), "Player", GameState.booster_standing)
		if not active.is_empty():
			bonus = ModifierEffects.battle_start_bonus(active, stage)
	# Name awareness (Awareness Effects tab): a well-known player starts some rooms ahead.
	bonus["start_support"] += RunWeekEnd.awareness_start_bonus(GameState, stage)
	return bonus


## Fills the tokens a stage name may carry.
##
## Only {party} so far: a caucus is the player's own party's caucus, and
## naming it in the data would fix a party CLAUDE.md still lists as open.
static func fill_tokens(text: String) -> String:
	if not text.contains("{party}"):
		return text
	var party := str(DataDB.player.get("party", "")).strip_edges()
	if party.is_empty():
		return text.replace("{party} ", "").replace("{party}", "").strip_edges()
	return text.replace("{party}", party)


## Fills in who is in the room, where a stage does not say.
##
## Every stage in the workbook carries a segment_mix — how much of the
## audience is Press, Loyalists, Constituents, Donors, Bureaucrats — and the
## hand-written playtest stages carry none, so every card aimed at a
## particular audience currently reads that audience as zero per cent of the
## room.
##
## Rather than invent percentages, a playtest stage borrows the mix of the
## canon stage it already names in affinity_stage_id: the playtest press
## conference is modelled on ST04, so it gets ST04's room. A stage that
## declares its own mix keeps it.
static func with_audience(stage: Dictionary) -> Dictionary:
	if stage.has("segment_mix"):
		return stage

	var modelled_on := str(stage.get("affinity_stage_id", ""))
	if modelled_on.is_empty():
		return stage

	var canon := DataDB.get_stage(modelled_on)
	if not canon.has("segment_mix"):
		return stage

	var filled := stage.duplicate(true)
	filled["segment_mix"] = canon["segment_mix"]
	# 2026-09-22 workbook: a room's audience can include a "% Other" share
	# (pct_other) that isn't one of segment_mix's rows but is still part of
	# the 100%, the same as DataDB.gd's own audience-shares check now reads
	# it. Borrowed alongside segment_mix so a playtest stage modelled on a
	# canon room gets the same total, not 100% minus whatever Other was.
	if canon.has("pct_other"):
		filled["pct_other"] = canon["pct_other"]
	return filled


## The player's opening deck: every Starter-tier card in the workbook.
##
## There are 12 of them, and balance.json's "starter deck size" is also 12,
## so the two agree today. They are not the same thing though, so if the
## counts ever diverge this says so rather than quietly dealing a wrong deck.
## The deck the player is taking in.
##
## The run's chosen deck where there is one, and the Starter twelve
## otherwise — a battle started outside a run, or before anything has been
## chosen, still deals a playable hand rather than nothing.
static func player_deck() -> Array[String]:
	if GameState.deck.is_empty():
		return starter_deck()
	return GameState.deck.duplicate()


static func starter_deck() -> Array[String]:
	var deck: Array[String] = []
	for card: Dictionary in DataDB.get_cards_by_tier(Ledger.OPENING_TIER):
		deck.append(str(card.get("card_id")))

	# Cards written by hand for the playtest are not the workbook's to count,
	# so they are taken off before comparing. Otherwise adding one to
	# playtest_cards.json would make the workbook look wrong.
	var from_workbook := deck.size()
	for card_id: String in deck:
		if DataDB.playtest_card_ids.has(card_id):
			from_workbook -= 1

	var expected := int(DataDB.get_balance("starter_deck_size", float(from_workbook)))
	if from_workbook != expected:
		push_warning(
			("BattleSetup: the workbook has %d Starter cards but says the starter deck "
			+ "should be %d. Using the %d that exist.") % [from_workbook, expected, deck.size()])

	return deck


## Every card, keyed by ID, for the engine to look up as they are played.
static func card_table() -> Dictionary:
	var table := {}
	for card: Dictionary in DataDB.cards + DataDB.one_use_cards + DataDB.party_cards:
		table[str(card.get("card_id"))] = card
	return table


## Every organisation's ID, so the Ledger can tell a real backer from a
## modifier that names a meta-variable in the same column.
static func booster_ids() -> Array:
	var ids: Array = []
	for booster: Dictionary in DataDB.boosters:
		ids.append(str(booster.get("booster_id")))
	return ids


## What each organisation is called, keyed by ID. The rules engine deals in
## IDs; anything shown to the player needs the name.
static func booster_names() -> Dictionary:
	var names := {}
	for booster: Dictionary in DataDB.boosters:
		names[str(booster.get("booster_id"))] = str(booster.get("name_en", ""))
	return names


## stage_id -> name_en, for dropping an internal STxx code from workbook
## prose (ModifierEffects.describe) without the rules layer touching UI.
static func stage_names() -> Dictionary:
	var names := {}
	for stage: Dictionary in DataDB.stages:
		names[str(stage.get("stage_id"))] = str(stage.get("name_en", ""))
	return names


## The suit-by-stage multipliers, in the shape the engine reads.
static func affinity_table() -> Dictionary:
	var table := {}
	for row: Dictionary in DataDB.affinity:
		table[str(row.get("element"))] = row.get("multipliers", {})
	return table


## The player's standing at the very start of a run, from sanban.json.
## The player's opening standing: sanban.json's own starting values, with
## whichever protagonist is currently chosen (DataDB.player) allowed to
## override any of them via their own optional "starting_meta" (data/
## player.json) — blank or missing there means "use the sanban.json
## default", exactly what this always returned before protagonists could
## differ at all. All four protagonists now carry real, distinct numbers
## (2026-10-04 databook pull) — PC01 opens strongest (Constituency support
## 35, Funds 100,000) down to PC04 weakest (5, 10,000) — so a New Game pick
## genuinely changes the opening run now, not just in principle.
static func starting_meta() -> Dictionary:
	return starting_meta_for(DataDB.player)


## As starting_meta(), for an arbitrary protagonist rather than the one
## currently chosen — the New Game screen's own use, to show each
## candidate's own numbers before picking one commits to them.
static func starting_meta_for(protagonist: Dictionary) -> Dictionary:
	var meta := {}
	for variable: Dictionary in DataDB.sanban:
		meta[str(variable.get("name_en"))] = int(variable.get("start", 0))

	var overrides: Dictionary = protagonist.get("starting_meta", {})
	for name: String in overrides.keys():
		if meta.has(name):
			meta[name] = int(overrides[name])
	return meta


## The player's opening XP: 0 unless the chosen protagonist names their own
## "starting_xp" (data/player.json) — same override/default split as
## starting_meta(). Real today: PC01 opens with 60, down to PC03/PC04's 0.
static func starting_xp() -> int:
	return starting_xp_for(DataDB.player)


static func starting_xp_for(protagonist: Dictionary) -> int:
	return int(protagonist.get("starting_xp", 0))
