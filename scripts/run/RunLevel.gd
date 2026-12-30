class_name RunLevel
extends RefCounted
## A level on the run, from its first stage to its last: starting it, each stage's result and rewards, the crisis triggers a result can set off, and closing it.
## Moved out of GameState.gd on 2026-12-23 (core step of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## Every function takes `gs`, the GameState autoload, which still owns the run's fields and the saved-field list.


## Called by the Office when the player starts a level.
static func begin_level(gs: Node, runner: LevelRunner) -> void:
	RunVoteRead.reset_vote_read(gs)
	RunPromises._resume_promise_deadlines(gs)
	gs.level_clock_started = gs.time_units
	gs.level_runner = runner
	gs.level_visits = {}
	gs.transition_memory = {}
	gs.opponent_lines_said = {}
	gs.player_lines_said = {}
	gs.bill_stance = {}
	gs.bill_amendment = {}
	gs.bill_assist = BillAssist.empty()
	gs.mid_stage = false
	gs.stage_checkpoint = {}
	gs.last_level_outcome = ""
	gs.last_meta_change = {}
	gs.last_meta_cause = {}
	gs.last_xp_gained = 0
	gs.last_booster_change = {}
	gs.last_booster_cause = {}

	# A level buff used in the Office now runs for every stage of this level.
	gs.level_bonuses = gs.pending_level_bonuses.duplicate()
	gs.pending_level_bonuses = {}

	RunHall.on_begin(gs, runner.level)
	RunDebate.on_begin(gs, runner.level)
	for stage: Variant in runner.stages:
		record_faced(gs, stage)
	# A save at the start of the level (2026-11-16, Cameron: save at stage
	# start). Until now the save before the first stage depended on a button
	# press being written after the scene had changed, which is not guaranteed.
	SaveManager.autosave()


## One card played in a battle (its suit), for the statistics. Called by the battle screen after the engine accepts the card.
static func record_card_played(gs: Node, card_id: String) -> void:
	var suit := str(DataDB.get_card(card_id).get("suit", ""))
	RunStats.bump(gs.run_stats, "suits", suit)
	if not suit.is_empty():
		var week := str(int(gs.calendar.get("week", 0)))
		var this_week: Dictionary = gs.suit_plays.get(week, {})
		this_week[suit] = int(this_week.get(suit, 0)) + 1
		gs.suit_plays[week] = this_week


## Counts everyone seated in `stage` (opponents and visitors) as met once
## more, so PeopleDraw leans away from them next time.
static func record_faced(gs: Node, stage: Variant) -> void:
	if not (stage is Dictionary):
		return
	for person: Variant in ((stage as Dictionary).get("opponents", []) as Array):
		var id := str((person as Dictionary).get("opp_id", ""))
		if not id.is_empty():
			gs.faced_people[id] = int(gs.faced_people.get(id, 0)) + 1
	for person: Variant in ((stage as Dictionary).get("visitors", []) as Array):
		var id := str((person as Dictionary).get("visitor_id", ""))
		if not id.is_empty():
			gs.faced_people[id] = int(gs.faced_people.get(id, 0)) + 1


## Seats `opponents` in the level's current stage in place of those drawn when
## the level began (a transition locked its speakers into the stage that
## follows, StageTransition.lock_opponents()), and moves the met-people counts
## with them so PeopleDraw keeps leaning the right way (2026-11-02).
static func reseat_current_stage(gs: Node, opponents: Array) -> void:
	if gs.level_runner == null:
		return
	var stage: Variant = gs.level_runner.current_stage()
	if stage.is_empty():
		return
	for person: Variant in (stage.get("opponents", []) as Array):
		var id := str((person as Dictionary).get("opp_id", ""))
		if not id.is_empty():
			gs.faced_people[id] = maxi(int(gs.faced_people.get(id, 0)) - 1, 0)
	stage["opponents"] = opponents
	for person: Variant in opponents:
		var id := str((person as Dictionary).get("opp_id", ""))
		if not id.is_empty():
			gs.faced_people[id] = int(gs.faced_people.get(id, 0)) + 1


## True while a level is in progress.
static func is_in_level(gs: Node) -> bool:
	return gs.level_runner != null and not gs.level_runner.is_finished()


## Records how a stage went and moves the level on. Returns true when the
## level is now over, which is the battle screen's cue to head back.
##
## `gaffe_caused_loss` (BattleScreen: `state.gaffe >= state.gaffe_limit`,
## false from VisitorScreen, which has no gaffe meter at all — see
## test_game_state_meta_tracking.gd) and `gaffes` (the stage's own final
## BattleState.gaffe) feed the lifetime tracking below; neither changes
## what a stage is WORTH, only what gets counted about it.
##
## `gaffe_caused_loss` is a plain boolean rather than BattleState.
## outcome_reason's own text on purpose: that text is already translated
## by the time BattleScreen sees it (Phrase.say()), so comparing it against
## a key string never matches in a real build — only in a hand-built test
## fixture with an empty wording table, which is exactly the bug a first
## version of this parameter had (caught in review, 2026-09-25, before it
## shipped anywhere real).
##
## `displeased_boosters` (2026-09-28, Cameron) is kept separate from
## `boosters` on purpose: `boosters` (the pleased list) also carries a buff
## into a later stage of the level (LevelRunner.carried_buffs()) — a weak
## answer must never grant that, so it is never mixed into that list, only
## used for the standing penalty below.
##
## `crushed_boosters` (2026-09-29, Cameron) is the organisations behind any
## opponent argued all the way down to zero support (BattleEngine.
## crushed_opponent_boosters()) — a separate, flat penalty from the
## please/displease netting above, since it is never about a question's
## own grade.
static func finish_stage(gs: Node, outcome: String, score: int = 0, boosters: Array = [], gaffe_caused_loss: bool = false, gaffes: int = 0, displeased_boosters: Array = [], crushed_boosters: Array = [], opposed_boosters: Array = [], booster_tally: Dictionary = {}, win_kind: String = "", win_margins: Array = [], flip_earned: bool = false) -> bool:
	gs.mid_stage = false
	gs.stage_checkpoint = {}
	gs.pending_stage_result = {}
	if gs.level_runner == null:
		return true

	var stage: Variant = gs.level_runner.current_stage()
	_pass_stage_hours(gs, stage)
	_record_stage_type_result(gs, str(stage.get("stage_id", "")), outcome)
	if outcome == LevelRunner.WON:
		RunVoteRead._note_vote_read(gs, str(stage.get("stage_id", "")), win_margins)
		RunStats.note_win(gs.run_stats, win_kind)
	_record_lifetime_gaffes(gs, gaffes, outcome, gaffe_caused_loss)
	gs.last_awareness_change = {}
	if str(stage.get("mode", "")) == "Combat":
		RunAwareness.apply_gaffes(gs, gaffes, gaffe_caused_loss)

	# What the stage just played did to the player's standing, before the
	# runner moves on and current_stage() becomes the next one.
	if outcome == LevelRunner.WON and bool(stage.get("member_fight", false)):
		_won_over_member(gs)
	# A lobbyist room played on and finished high enough (Flip Vote At, 2026-12-19): one vote comes round to the player's side.
	if outcome == LevelRunner.WON and flip_earned:
		RunParties._apply_lobbyist_flip(gs)
	_apply_stage_rewards(gs, stage, outcome, score)
	gs.last_whip_lock = RunScenes._record_whip_result(gs, gs.level_runner.level, outcome, stage)
	if outcome == LevelRunner.WON:
		RunAwareness.apply_delta(gs, "district", MetaRules.stage_delta(stage, "win_delta_awareness_district"))
		RunAwareness.apply_delta(gs, "national", MetaRules.stage_delta(stage, "win_delta_awareness_national"))
	RunMeta._apply_question_boosters(gs, boosters, displeased_boosters, opposed_boosters, booster_tally)
	RunMeta._apply_instant_win_penalties(gs, crushed_boosters)
	if outcome == LevelRunner.WON and str(stage.get("mode", "")) == "Combat":
		RunStance._apply_stance_win_drift(gs)
	if outcome == LevelRunner.WON:
		RunBars.on_stage_won(gs, stage)

	gs.level_runner.finish_stage(outcome, score, boosters)
	RunAmendment.settle(gs, stage, outcome)
	RunScenes.skip_unplayed_stages(gs)

	# Funding freeze has nothing to insert into the queue, so both its edges
	# are always checked — a level ending on this very stage doesn't stop
	# the player finding out their money is frozen (or freed) once they're
	# back in the Office. Town Hall/Steering Committee insert a stage, so
	# their own checks internally skip entering a zone when there is
	# nowhere left to put one (level_runner.is_finished()) — leaving a zone
	# never needs anywhere to put anything, so that half always fires.
	RunMeta._apply_time_decays(gs)
	RunPatron.arm_patron_requests(gs)
	RunCrisis._check_funding_freeze(gs)
	var level_id := str(gs.level_runner.level.get("level_id", ""))
	RunCrisis._check_town_hall(gs)
	RunCrisis._check_steering_committee(gs)

	if gs.level_runner.is_finished():
		_conclude_level(gs, level_id)
		SaveManager.autosave(true)
		return true
	SaveManager.autosave(true)
	return false


## The hours a stage takes: overtime first, then the calendar, then the clock everything else counts by.
static func _pass_stage_hours(gs: Node, stage: Dictionary) -> void:
	var stage_hours := TimeClock.units_for_stage(stage)
	gs.week_overtime += WeekCalendar.overflow(gs.calendar, stage_hours, RunCalendar.calendar_config(gs))
	gs.calendar = WeekCalendar.advance(gs.calendar, stage_hours, RunCalendar.calendar_config(gs))
	# The same clock step Office time takes, so backings lapse AND promises
	# that fell due during the stage are broken now, not at the next event
	# or week end (mechanics audit, 2026-10-31).
	gs._advance_clock(stage_hours)


## Everything that happens once, when the last stage of a level is over: its cooldown, its items, the laws that pay each
## level, the win rewards, and which special level comes next.
static func _conclude_level(gs: Node, level_id: String) -> void:
	gs.last_level_outcome = gs.level_runner.outcome()
	gs.event_roll_due = true
	RunHall.on_end(gs, gs.level_runner.level, gs.last_level_outcome == LevelRunner.WON)
	RunDebate.on_end(gs, gs.level_runner.level, gs.last_level_outcome == LevelRunner.WON)

	# Cooldown counts every completion, win or loss (see the comment on
	# levels_completed_count) — recorded here regardless of which way
	# last_level_outcome comes out, right where the level as a whole (not
	# just the stage just played) is known to be over.
	var patron_level := DataDB.is_runtime_level(level_id)
	if not level_id.is_empty() and not patron_level:
		gs.levels_completed_count += 1
		gs.level_last_completed_at[level_id] = gs.levels_completed_count
		gs.level_cleared_units[level_id] = gs.time_units

	# The level has concluded, success or failure: each Supplies item's
	# Purchase Limit starts counting again, and level buffs run out.
	_conclude_level_items(gs)

	# Laws with an "each level" effect pay out at the end of every level
	# after the one that passed them, win or loss (Law Effects tab).
	RunStance._apply_law_effect_rows(gs, StatuteBook.ongoing_effects(
		StatuteBook.standing(gs.statute_book), DataDB.law_effects, gs.levels_completed_count, RunAmendment.law_size(true)))

	if gs.last_level_outcome == LevelRunner.WON:
		gs._cause = Text.say("record.cause_level_win")
		_pay_level_rewards(gs)
		_apply_level_bonus_win(gs, gs.level_runner.level)
		gs._cause = ""
		if not level_id.is_empty() and not patron_level and not DecisionScenes.is_ad_hoc_level_id(level_id):
			gs.levels_cleared[level_id] = int(gs.levels_cleared.get(level_id, 0)) + 1
	if patron_level:
		RunPatron._conclude_patron_level(gs)
	RunParties.record_absent_vote_if_lost_act(gs)

	# A special level, once played (win or lose), is done until its trigger
	# comes round again; after an ordinary level, any special level that is
	# due is forced in next.
	var finished_trigger := SpecialLevels.trigger_of(DataDB.get_level(level_id))
	if not finished_trigger.is_empty():
		gs.special_levels.erase(finished_trigger)
	elif not RunCrisis.due_special_levels(gs).is_empty():
		gs.special_forced = true


## Wins/losses for this stage_id, lazily bucketed.
static func _record_stage_type_result(gs: Node, stage_id: String, outcome: String) -> void:
	if stage_id.is_empty():
		return
	var bucket: Dictionary = gs.stage_type_results.get(stage_id, {"wins": 0, "losses": 0})
	if outcome == LevelRunner.WON:
		bucket["wins"] = int(bucket.get("wins", 0)) + 1
	elif outcome == LevelRunner.LOST:
		bucket["losses"] = int(bucket.get("losses", 0)) + 1
	gs.stage_type_results[stage_id] = bucket


## Adds this stage's own gaffe count to the run's lifetime total, counts a
## gaffe-caused loss, and applies the one-time Jiban penalty the moment the
## lifetime total crosses the Balance tab's own threshold.
static func _record_lifetime_gaffes(gs: Node, gaffes: int, outcome: String, gaffe_caused_loss: bool) -> void:
	if gaffes > 0:
		gs.lifetime_gaffes += gaffes
	if outcome == LevelRunner.LOST and gaffe_caused_loss:
		gs.stages_lost_to_gaffes += 1

	if gs.gaffe_penalty_applied:
		return
	var threshold := Levers.whole("gaffes_lifetime_penalty_threshold")
	if gs.lifetime_gaffes < threshold:
		return

	gs.gaffe_penalty_applied = true
	var delta := Levers.whole("gaffes_lifetime_penalty_jiban_delta")
	gs._cause = Text.say("record.cause_gaffes")
	RunMeta._apply_meta_reward(gs, "Constituency support", delta)
	gs._cause = ""
	gs.pending_trigger_alerts.append({"kind": "gaffe_penalty", "edge": "entered",
		"count": gs.lifetime_gaffes, "amount": absi(delta)})


## Everything a finished stage is worth, in the order the brief sets out.
##
## Two separate things, and they stack:
##
##   Win deltas — flat rewards for winning, straight off the stage row.
##   These have been in the workbook and in MetaRules since milestone 1 and
##   have never had a caller, so winning a stage moved nothing at all.
##
##   Score effects — what the closing number was worth, for the stages that
##   produce one. The conversion lives in the stage's own data, so what a
##   press conference is worth is a number Cameron can change rather than a
##   rule written in code.
##
## The playtest stages carry zeroes for the win deltas until Cameron fills
## them in; the wiring is here so the moment he does, they land.
static func _apply_stage_rewards(gs: Node, stage: Dictionary, outcome: String, score: int) -> void:
	# NOT reset here (2026-09-30): last_meta_change is scoped to the whole
	# level, the same as last_booster_change — resetting it per stage would
	# wipe out a Floor Vote's own favorability/influence-bonus moves, which
	# land on Sanban before finish_stage() (and this function) ever runs.
	gs.last_xp_gained = 0
	if stage.is_empty():
		return

	# A win pays the stage's win_delta_* columns; a loss charges its
	# loss_delta_* columns (2026-09-27 — before this a loss cost nothing,
	# though every stage's penalties were already in the workbook).
	# 2026-09-22 workbook: xp_reward was renamed win_delta_xp.
	if outcome == LevelRunner.WON or outcome == LevelRunner.LOST:
		var side := "win" if outcome == LevelRunner.WON else "loss"
		var named := {"stage": str(stage.get("name_en", ""))}
		gs._cause = Text.say("record.cause_stage_win", named) if side == "win" else Text.say("record.cause_stage_loss", named)
		if LevelBriefing.kind_of(stage) != LevelBriefing.KIND_DEBATE:
			gs._cause = Text.say("record.cause_meeting", named)
		var paid_stage := paid_stage_of(gs, stage, side)
		var moved := (MetaRules.apply_win_deltas(gs.meta, paid_stage, RunMeta.sanban_rows_with_bonuses(gs)) if side == "win"
			else MetaRules.apply_loss_deltas(gs.meta, paid_stage, RunMeta.sanban_rows_with_bonuses(gs)))
		gs.meta = moved["meta"]
		RunMeta._record_meta_change(gs, moved["applied"], moved.get("requested", {}))
		gs.last_xp_gained = MetaRules.stage_delta(paid_stage, side + "_delta_xp")
		RunMeta._move_xp(gs, gs.last_xp_gained)

	var scored := MetaRules.apply_score_effects(gs.meta, stage, score, RunMeta.sanban_rows_with_bonuses(gs))
	gs.meta = scored["meta"]
	RunMeta._record_meta_change(gs, scored["applied"], scored.get("requested", {}))
	gs._cause = ""


## The stage as this run pays it: its own row, with the difficulty and the Funding Freeze taken into account. The result card
## reads the same row (2026-12-30), so it cannot name a different amount from the one that lands.
static func paid_stage_of(gs: Node, stage: Dictionary, side: String) -> Dictionary:
	var paid_stage := stage
	# Campaign Pressure: a win pays more or less Funds and XP.
	if side == "win" and gs.difficulty != Difficulty.STANDARD:
		paid_stage = stage.duplicate(true)
		for column in ["win_delta_yen", "win_delta_xp"]:
			paid_stage[column] = Difficulty.payout(MetaRules.stage_delta(stage, column), DataDB.balance_base, gs.difficulty)
	# Funding Freeze (M32) — party support at or below the Balance tab's
	# own threshold. Zeroed at the source rather than undone afterward,
	# so this is the one and only place Funds income can be frozen. Only
	# INCOME freezes: a Funds penalty for losing still lands.
	if RunMeta.funds_frozen(gs) \
			and MetaRules.stage_delta(stage, side + "_delta_yen") > 0:
		paid_stage = paid_stage.duplicate(true)
		paid_stage[side + "_delta_yen"] = 0
	return paid_stage


## What the organisations backing you pay out for winning a LEVEL — not a
## single stage. RESOURCE_BONUS_ON_WIN's own workbook wording says "after
## successful completion of a level", so this is called once, when
## finish_stage() sees the level itself is won, rather than after every stage.
##
## Unlike the battle-start effects, this does not care who was in the
## room: a business circle pays for the result, not the audience.
static func _pay_level_rewards(gs: Node) -> void:
	# M09's RESOURCE_BONUS_ON_WIN is what this function pays out.
	var owned: Array = RunPurchases._effectively_owned_modifiers(gs)
	# An organisation-triggered backing only pays while that organisation's
	# standing is at or above its number (Cameron, 2026-10-12).
	owned = owned.filter(func(m: Dictionary) -> bool:
		return m.get("trigger_booster_ids", []).is_empty() \
			or MetaRules.booster_trigger_met(m, gs.booster_standing))
	if owned.is_empty():
		return

	# XP first — it is not a sanban row, so it goes through _move_xp rather
	# than the clamp-and-record path the other three share.
	var xp_bonus := ModifierEffects.level_win_resource_bonus(owned, "XP")
	if xp_bonus != 0:
		RunMeta._move_xp(gs, xp_bonus)
		gs.last_xp_gained += xp_bonus

	for name: String in ["Funds", "Constituency support", "Party support"]:
		RunMeta._apply_meta_reward(gs, name, RunMeta._unless_frozen(gs, name, ModifierEffects.level_win_resource_bonus(owned, name)))


## The level's own "bonus_win_range_*" and "win_delta_bo01..32" columns,
## rolled and applied. Called on the same LEVEL win as _pay_level_rewards().
##
## [DEFAULT] "bonus win" is not a concept CLAUDE.md or the rest of the code
## defines anywhere — there is no separate "ordinary win" the workbook
## contrasts it with, and no flag anywhere marking some level wins as bonus
## and others not. Rather than invent that distinction, every one of these
## ranges is rolled on every win of the level that carries it, per the
## brief's own fallback for this case. If Cameron means something more
## specific by "bonus" — a clean win, a win within the turn limit, a
## first-time clear — that is a design decision for him to make, not one
## to guess at here.
static func _apply_level_bonus_win(gs: Node, level: Dictionary) -> void:
	# Which columns are the bonus is LevelBonus's to say (2026-11-19), so the briefing's preview
	# (LevelBonus.preview) and this payout read the same ones.
	for key: String in LevelBonus.META_COLUMNS.keys():
		var meta_name: String = LevelBonus.META_COLUMNS[key]
		var rolled: int = RunMeta._roll_range(gs, level.get(key))
		if meta_name == "Funds":
			rolled = Difficulty.payout(rolled, DataDB.balance_base, gs.difficulty)
		RunMeta._apply_meta_reward(gs, meta_name, RunMeta._unless_frozen(gs, meta_name, rolled))

	var xp_amount := Difficulty.payout(RunMeta._roll_range(gs, level.get(LevelBonus.XP_COLUMN)), DataDB.balance_base, gs.difficulty)
	if xp_amount != 0:
		RunMeta._move_xp(gs, xp_amount)
		gs.last_xp_gained += xp_amount

	# Every booster gets a chance at its own win_delta_boNN column, not just
	# the 16 that exist today — sorted by ID first so a booster added to the
	# workbook later rolls in the same order these always have (each roll
	# consumes the unseeded RNG, so the ORDER of these calls is part of what
	# "behaviour-neutral" means here, not just the set of keys read).
	var booster_ids: Array[String] = []
	for booster: Dictionary in DataDB.boosters:
		booster_ids.append(str(booster.get("booster_id", "")))
	booster_ids.sort()
	for booster_id: String in booster_ids:
		var rolled: int = RunMeta._roll_range(gs, level.get(LevelBonus.column_for(booster_id)))
		RunMeta._under_cause(gs, Text.say("record.cause_level_win"),
			func() -> void: RunMeta._apply_booster_delta(gs, booster_id, rolled))


## Clears the level, on the way back to the Office.
static func end_level(gs: Node) -> void:
	gs.level_runner = null
	RunPromises._resume_promise_deadlines(gs)
	gs.patron_runtime = {}
	gs.scene_runtime = {}
	gs.bill_assist = BillAssist.empty()
	gs.bill_stance = {}
	# Level buffs belong to the level; nothing else here to clear, since
	# finish_stage() already reset the purchase counts when it concluded.
	gs.level_bonuses = {}
	RunOffices._arrive_after_level(gs)


## Throws away a level in progress without recording a win, a loss, or a
## completion of any kind — the level goes right back to being just another
## choice in the Levels panel, not shown-locked like a cooldown and not
## hidden like a finished One-Time level, since neither
## level_last_completed_at nor levels_completed_count are touched here.
##
## Whatever the player already banked from stages they actually finished
## earlier in this same attempt stays banked — finish_stage() already
## applied those rewards and saved the game at the time. Only the stage
## still ahead of them, and this attempt's own per-level purchase limits,
## are thrown away; picking the level again starts it over from stage one.
##
## The only real caller is the Office's own "a level was in progress"
## choice (OfficeScreen._show_resume_choice_if_in_level()), reached only
## when the app was closed and reopened mid-level — normal play never
## returns to the Office until a level actually concludes, so this can
## never fire mid-stage by accident.
static func abandon_level(gs: Node) -> void:
	if not gs.patron_runtime.is_empty():
		# An abandoned patron level leaves the request open to accept again.
		var abandoned := str(gs.patron_runtime.get("patron_bill_id", ""))
		if gs.patron_requests.has(abandoned) and gs.patron_requests[abandoned]["status"] == PatronRequests.ACCEPTED:
			# A drafted bill cannot be offered again: its cost is spent.
			gs.patron_requests[abandoned]["status"] = PatronRequests.LAPSED if gs.patron_drafts.has(abandoned) else PatronRequests.OPEN
		gs.patron_runtime = {}
	gs.scene_runtime = {}
	gs.bill_assist = BillAssist.empty()
	gs.level_runner = null
	RunPromises._resume_promise_deadlines(gs)
	gs.bill_stance = {}
	gs.bill_amendment = {}
	gs.level_bonuses = {}
	gs.shop_bought_this_level = {}
	RunOffices._arrive_after_level(gs)


static func _conclude_level_items(gs: Node) -> void:
	gs.shop_bought_this_level = {}
	gs.level_bonuses = {}


## Which stage a checkpoint belongs to: the level, the place in it and the
## stage, so a save point is never applied to a different fight.
## The player resigns (2026-11-11, Cameron): the run ends on the spot and its
## save is deleted, so Continue is gone. Nothing saves again until a new run
## starts (awaiting_new_game). A manual backup, if the player made one, stays.
static func resign_run(gs: Node) -> void:
	gs.level_runner = null
	gs.mid_stage = false
	gs.stage_checkpoint = {}
	gs.pending_stage_result = {}
	if SaveManager.enabled:
		SaveManager.delete_save()
	gs.awaiting_new_game = true


## Notes that the stage in front of the player has ended, and saves it, so the
## result survives the app being closed before the result panel is dismissed.
## `args` are finish_stage()'s arguments by name (see BattleScreen).
static func record_pending_stage_result(gs: Node, args: Dictionary) -> void:
	if gs.level_runner == null:
		return
	var noted := args.duplicate(true)
	noted["key"] = stage_checkpoint_key(gs)
	gs.pending_stage_result = noted
	SaveManager.save_checkpoint()


## The recorded result if it belongs to the stage now in front of the player,
## else empty. Does not clear it: finish_stage() does.
static func pending_result_for_current_stage(gs: Node) -> Dictionary:
	if gs.pending_stage_result.is_empty() or gs.level_runner == null:
		return {}
	if str(gs.pending_stage_result.get("key", "")) != stage_checkpoint_key(gs):
		gs.pending_stage_result = {}
		return {}
	return gs.pending_stage_result


static func stage_checkpoint_key(gs: Node) -> String:
	if gs.level_runner == null:
		return ""
	return "%s:%d:%s" % [str(gs.level_runner.level.get("level_id", "")), gs.level_runner.index,
		str(gs.level_runner.current_stage().get("stage_id", ""))]


## Whether a level is offered to this protagonist (the Levels tab's Protagonist column; blank means everyone): the eight
## levels of slice 6 belong to one protagonist each.
static func level_is_for_player(gs: Node, level: Dictionary) -> bool:
	var who: Variant = level.get("protagonist")
	return not (who is Array) or (who as Array).is_empty() or (who as Array).has(gs.protagonist_id)


## False while a level's After Law cell asks for a law result the statute book does not hold (Version C, 2026-12-15), and outside the dates
## of its Activation Duration cell (2026-12-24).
static func level_law_open(gs: Node, level: Dictionary) -> bool:
	if level.get("after_law") == null and level.get("activation_duration") == null:
		return true   # nearly every level: nothing to look up
	return LawGate.met(level.get("after_law"), RunStance.law_facts(gs)) \
		and DateWindow.open_on(level.get("activation_duration"), WeekCalendar.today_number(gs.calendar, RunCalendar.calendar_config(gs)))


## Whether a level an event can reveal is open to the player. Levels not
## marked "Needs Discovery" always are.
static func is_level_discovered(gs: Node, level: Dictionary) -> bool:
	if str(level.get("needs_discovery", "")).strip_edges().to_lower() != "yes":
		return true
	return gs.discovered_levels.has(str(level.get("level_id", "")))


## The day a sponsored level's deadline falls, or -1 (see DecisionScenes.level_deadline).
static func level_deadline_day(gs: Node, level_id: String) -> int:
	return DecisionScenes.level_deadline(RunScenes.scenes(gs), gs.decision_log, level_id, RunCampaign.challenge_outcomes(gs))


## The visit in progress, or {} (the dictionary is the level's own, so changes
## to it are saved with the patron level).
static func current_visit(gs: Node) -> Dictionary:
	# A drafted bill may have a second visit (2026-11-05): the stage in progress
	# says which one it belongs to; with no stage in progress it is the first.
	var index := 1
	if gs.level_runner != null and not gs.level_runner.is_finished():
		index = int(gs.level_runner.current_stage().get("visit_index", 1))
	var level: Variant = gs.patron_runtime.get("level")
	if not (level is Dictionary):
		# A workbook level that names its member (Levels: Visit Members).
		return level_visit(gs, str(gs.level_runner.level.get("level_id", "")), index) if gs.level_runner != null else {}
	var visit: Variant = (level as Dictionary).get(PatronLevel.visit_key(index))
	return visit if visit is Dictionary else {}


## The Nth visit of a workbook level (Levels: Visit Members names the people, Visit
## Topic the phrase the questions are about), built once and kept in `level_visits`
## so its rapport and result are saved. {} when the level names no such member.
static func level_visit(gs: Node, level_id: String, index: int) -> Dictionary:
	var key := PatronLevel.visit_key(index)
	var kept: Variant = (gs.level_visits.get(level_id, {}) as Dictionary).get(key)
	if kept is Dictionary:
		return kept
	var names: Array = DataDB.get_level(level_id).get("visit_members", []) as Array
	if index < 1 or (index > names.size() and not names.is_empty()):
		return {}
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var member: Dictionary
	if names.is_empty():
		# The level names nobody: any seated member visits (kept in level_visits, so it is the same one on a reload).
		var already: Array = []
		for earlier: Variant in (gs.level_visits.get(level_id, {}) as Dictionary).values():
			if earlier is Dictionary:
				already.append(str((earlier as Dictionary).get("opp_id", "")))
		member = MpVisit.fallback_member(DataDB.opponents, already, rng)
	else:
		member = DataDB.get_opponent(str(names[index - 1]))
	var party := DataDB.get_party(str(member.get("party", ""))) if not member.is_empty() else {}
	var built := MpVisit.build_named_visit(member, party, DataDB.visit_questions, DataDB.visit_answers,
		Levers.whole("mp_visit_questions"), str(DataDB.get_level(level_id).get("visit_topic", "")), rng)
	if built.is_empty():
		return {}
	if not gs.level_visits.has(level_id):
		gs.level_visits[level_id] = {}
	(gs.level_visits[level_id] as Dictionary)[key] = built
	return built


## The one-on-one fight was won: the member is won over for this vote.
static func _won_over_member(gs: Node) -> void:
	var visit := current_visit(gs)
	if visit.is_empty() or bool(visit.get("won", false)):
		return
	visit["won"] = true
	add_won_over(gs, str(visit.get("party_id", "")), Levers.whole("mp_visit_seats_won"))


## The player declined the visit: both of its stages pass with nothing earned
## (no rewards, no fight, no cost, no time).
static func skip_member_visit(gs: Node) -> void:
	if gs.level_runner == null or str(gs.level_runner.current_stage().get("mode", "")) != "Visit":
		return
	gs.level_runner.finish_stage(LevelRunner.WON)
	if bool(gs.level_runner.current_stage().get("member_fight", false)):
		gs.level_runner.finish_stage(LevelRunner.WON)
	SaveManager.autosave(true)


## Seats a visit or a lobbyist adds to or takes from the vote (BillAssist).
static func add_won_over(gs: Node, party_id: String, seats: int = 1) -> void:
	BillAssist.add(gs.bill_assist, "won_over", party_id, seats)


static func add_worked_against(gs: Node, party_id: String, seats: int = 1) -> void:
	BillAssist.add(gs.bill_assist, "worked_against", party_id, seats)
