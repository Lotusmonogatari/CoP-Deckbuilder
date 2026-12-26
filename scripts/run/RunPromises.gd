class_name RunPromises
extends RefCounted
## Promises on the run (Events and Hosted events, 2026-10-31): promises that fall due, are kept or broken, and the follow-ups they leave.
## Moved out of GameState.gd on 2026-12-23 (phase 4 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how the game plays changed.
## The rules are in Promises and Commitments (scripts/rules/); every function here takes `gs`, the GameState autoload, which still owns the run's fields.


## Promises that fell due unkept are broken: the organization they were made
## to loses standing and Reputation drops (Balance levers), and the Office says
## so next time it opens.
static func _break_overdue_promises(gs: Node) -> void:
	# Nothing is broken while a level is played: the Office, where promises are kept, cannot be reached until it ends. The clock still
	# runs, so a promise that fell due during the level breaks the moment it is over (Cameron, 2026-12-02).
	if gs.level_clock_started >= 0:
		return
	for promise: Dictionary in Promises.overdue(gs.promises, gs.time_units):
		_break_promise(gs, promise, Promises.LATE)
	# A promise about a vote that never came runs out when the campaign season opens, at several times the price (Cameron, 2026-12-24).
	for promise: Dictionary in Promises.expired(gs.promises, RunCampaign.campaign_today(gs)):
		_break_promise(gs, promise, Promises.EXPIRED)


## A promise is broken: it costs standing with whoever it was made to, and Reputation. `how` is one of Promises' four ways. With `announce`
## off the caller has already told the player (the vote's own result does).
static func _break_promise(gs: Node, promise: Dictionary, how: String, announce: bool = true) -> void:
	gs.promises.erase(promise)
	RunStats.note_promise(gs.run_stats, false)
	if not str(promise.get("for_org", "")).is_empty():
		gs.street["broken_to"] = str(promise["for_org"])   # a rival will bring it up in the debate
	_drop_followups_of(gs, promise)
	var cause := Text.say("record.cause_promise_broken")
	if Promises.has_own(promise, "broken"):
		_apply_promise_effects(gs, promise["broken"], cause)
	else:
		var price := broken_price(how)
		var org := str(promise.get("for_org", ""))
		if not org.is_empty():
			RunMeta._under_cause(gs, cause, func() -> void: RunMeta._apply_booster_delta(gs, org, int(price["standing"])))
		if int(price["reputation"]) != 0:
			RunMeta._under_cause(gs, cause, func() -> void: RunMeta._apply_meta_reward(gs, "Reputation", int(price["reputation"])))
	RunBrokenPromises.schedule(gs, promise, how)
	if announce:
		gs.promises_broken_unseen.append(promise)


## What breaking a promise costs: { "standing", "reputation" }, both negative.
static func broken_price(how: String) -> Dictionary:
	var times := Levers.whole("promise_expired_multiplier") if how == Promises.EXPIRED else 1
	return {"standing": Levers.whole("promise_broken_standing") * times, "reputation": Levers.whole("promise_broken_reputation") * times}


# --- promises about a vote (2026-12-24, Cameron) ---

## The open promises about this bill. There can be several, and they can ask for opposite votes: one from a dinner, one from a visitor.
static func vote_promises(gs: Node, bill_id: String) -> Array:
	return gs.promises.filter(func(promise: Dictionary) -> bool:
		return Promises.is_vote(promise) and str(promise.get("bill_id", "")) == bill_id)


## The first open promise about this bill, or {}.
static func vote_promise(gs: Node, bill_id: String) -> Dictionary:
	var open := vote_promises(gs, bill_id)
	return {} if open.is_empty() else open[0]


## Promises `org` the player's vote on a bill. It runs out on the day the next campaign season opens.
static func promise_vote(gs: Node, bill_id: String, vote: String, org: String, source: String) -> Dictionary:
	gs.promise_serial += 1
	var promise := Promises.make_vote(bill_id, vote, gs.time_units, ElectionCycle.next_open(RunCampaign.campaign_today(gs), DataDB.election_cycles),
		org, source, gs.promise_serial)
	gs.promises.append(promise)
	return promise


## The player voted on a bill, or the vote passed without them (`choice` is then anything but Yes and No): a promise about it is kept or
## broken on the spot. The line that tells the player waits in gs.last_promise_line for the vote's result; a missed vote is told at the Office.
static func vote_cast(gs: Node, bill_id: String, choice: String, missed: bool = false) -> void:
	gs.last_promise_line = ""
	var lines: Array[String] = []
	for promise: Dictionary in vote_promises(gs, bill_id):
		var how := Promises.vote_breaks(promise, choice)
		lines.append(_vote_effect_line(gs, promise, how))
		if how.is_empty():
			gs.promises.erase(promise)
			_reward_kept(gs, promise)
			RunWordKept.give(gs, promise)
		else:
			_break_promise(gs, promise, how, missed)
	gs.last_promise_line = "\n".join(lines)


## What voting `choice` would do to the open promises about this bill, a line for each, for the vote screen; "" when there are none.
static func vote_preview(gs: Node, bill_id: String, choice: String) -> String:
	var lines: Array[String] = []
	for promise: Dictionary in vote_promises(gs, bill_id):
		lines.append(_vote_effect_line(gs, promise, Promises.vote_breaks(promise, choice)))
	return "\n".join(lines)


## "Keeps your promise to ..." or "Breaks your promise to ...", with what it brings or costs. `how` is "" for a promise kept.
static func _vote_effect_line(gs: Node, promise: Dictionary, how: String) -> String:
	var who := promise_who(gs, promise)
	if how.is_empty():
		var words := {"who": who, "standing": "%+d" % Levers.whole("promise_kept_standing")}
		var item := RunWordKept.item_for(gs, promise)
		if item.is_empty():
			return Text.say("promises.vote_kept", words)
		words["item"] = str(DataDB.get_shop_item(item).get("name", item))
		return Text.say("promises.vote_kept_card", words)
	var price := broken_price(how)
	return Text.say("promises.vote_broken", {"who": who, "standing": "%+d" % int(price["standing"]), "reputation": "%+d" % int(price["reputation"])})


## The standing (or the promise's own effects) a kept promise brings.
static func _reward_kept(gs: Node, promise: Dictionary) -> void:
	RunStats.note_promise(gs.run_stats, true)
	var org := str(promise.get("for_org", ""))
	if Promises.has_own(promise, "kept"):
		_apply_promise_effects(gs, promise["kept"], Text.say("record.cause_promise_kept"))
	elif not org.is_empty():
		var gain := Levers.whole("promise_kept_standing")
		RunMeta._under_cause(gs, Text.say("record.cause_promise_kept"), func() -> void: RunMeta._apply_booster_delta(gs, org, gain))


## The level is over: a promise made during it starts its clock now (its due time moves on by the hours since it was made), then any
## that fell due while the level was played break.
static func _resume_promise_deadlines(gs: Node) -> void:
	if gs.level_clock_started < 0:
		return
	Promises.start_clocks_after_level(gs.promises, gs.time_units)
	gs.level_clock_started = -1
	_break_overdue_promises(gs)


## A promise's own kept or broken effects (Event Choices' Promise Kept /
## Promise Broken): organizations, Sanban values and the awareness meters.
static func _apply_promise_effects(gs: Node, effects: Array, cause: String) -> void:
	for entry: Variant in effects:
		if not (entry is Dictionary):
			continue
		var target := str(entry.get("target", ""))
		var delta := int(entry.get("delta", 0))
		if delta == 0:
			continue
		if target.begins_with("BO"):
			RunMeta._under_cause(gs, cause, func() -> void: RunMeta._apply_booster_delta(gs, target, delta))
		elif target == "District" or target == "National":
			RunAwareness.apply_delta(gs, target.to_lower(), delta)
		else:
			RunMeta._under_cause(gs, cause, func() -> void: RunMeta._apply_meta_reward(gs, target, delta))


## Who a promise was made to, in words: the organization, else where it came from.
static func promise_who(gs: Node, promise: Dictionary) -> String:
	var org := str(promise.get("for_org", ""))
	if not org.is_empty():
		return Text.phrase().with_the(str(DataDB.get_booster(org).get("name_en", org)))
	return str(promise.get("source", ""))


## What a promise owes, in words.
static func promise_what(gs: Node, promise: Dictionary) -> String:
	if Promises.is_vote(promise):
		return Text.say("promise.what_vote", {"vote": VoteWords.vote_word(str(promise.get("vote", ""))),
			"bill": str(DataDB.floor_votes.get(str(promise.get("bill_id", "")), {}).get("bill_name", ""))})
	if str(promise.get("kind", "")) == Promises.PROMISE_ITEM:
		var item_id := str(promise.get("item_id", ""))
		return Text.say("promise.what_item", {"item": str(DataDB.get_shop_item(item_id).get("name", item_id))})
	if str(promise.get("kind", "")) == Promises.PROMISE_FUNDS:
		return Text.say("promise.what_funds", {"yen_amount": int(promise.get("funds", 0))})
	return Text.say("promise.what_hours", {"count": int(promise.get("hours", 0))})


## Why a promise cannot be kept now, in words, or "".
static func promise_keep_refusal(gs: Node, promise: Dictionary) -> String:
	var cfg: Dictionary = RunCalendar.calendar_config(gs)
	var hours := 0 if WeekCalendar.is_full(gs.calendar, cfg) else WeekCalendar.hours_left(gs.calendar, cfg)
	match Promises.keep_refusal(promise, gs.inventory, hours, int(gs.meta.get("Funds", 0)), gs.office_location):
		"office":
			return Text.say("promises.refuse_elsewhere", {"place": TravelText.place_name(Offices.normalize(promise.get("location")))})
		"item":
			var item_id := str(promise.get("item_id", ""))
			return Text.say("commit.refuse_item", {"item": str(DataDB.get_shop_item(item_id).get("name", item_id))})
		"hours":
			return Text.say("event.refuse_work_hours")
		"funds":
			return Text.say("event.refuse_funds")
	return ""


## Keeps a promise: the item is handed over or the hours spent, and the
## organization it was made to gains standing. "" when kept, else the refusal.
static func keep_promise(gs: Node, promise_id: String) -> String:
	for promise: Dictionary in gs.promises:
		if str(promise.get("id", "")) != promise_id:
			continue
		var why := promise_keep_refusal(gs, promise)
		if not why.is_empty():
			return why
		gs.promises.erase(promise)
		if str(promise.get("kind", "")) == Promises.PROMISE_ITEM:
			RunInventory._take_item(gs, str(promise.get("item_id", "")))
		_reward_kept(gs, promise)
		if str(promise.get("kind", "")) == Promises.PROMISE_HOURS:
			gs.spend_hours(int(promise.get("hours", 0)))
		if str(promise.get("kind", "")) == Promises.PROMISE_FUNDS:
			var owed := int(promise.get("funds", 0))
			RunMeta._under_cause(gs, Text.say("record.cause_commitment"), func() -> void: RunMeta._apply_meta_reward(gs, "Funds", -owed))
		RunCrisis.check_crisis_triggers(gs)
		return ""
	return ""


## The first scheduled follow-up event that is due now, removed from the
## queue, or "" (the Office shows it).
static func take_due_followup(gs: Node) -> String:
	for entry: Dictionary in gs.scheduled_events:
		# A follow-up tied to a promise waits while that promise is still open.
		if _group_promise_open(gs, str(entry.get("group", ""))):
			continue
		if gs.time_units >= int(entry.get("due_at", 0)) and not RunScenes.get_event(gs, str(entry.get("event_id", ""))).is_empty():
			# A follow-up arrives at its own office (two offices, 2026-11-20); away from it, it waits.
			if not Offices.is_here(RunScenes.get_event(gs, str(entry.get("event_id", ""))).get("location"), gs.office_location):
				continue
			gs.scheduled_events.erase(entry)
			if entry.has("promise"):
				gs.promise_scene = entry["promise"]
			return str(entry.get("event_id", ""))
	return ""


## True while a promise made with follow-up group `group` is still open.
static func _group_promise_open(gs: Node, group: String) -> bool:
	if group.is_empty():
		return false
	for promise: Dictionary in gs.promises:
		if str(promise.get("group", "")) == group:
			return true
	return false


## Drops the follow-ups queued with a promise that has just broken.
static func _drop_followups_of(gs: Node, promise: Dictionary) -> void:
	var group := str(promise.get("group", ""))
	if group.is_empty():
		return
	for entry: Dictionary in gs.scheduled_events.duplicate():
		if str(entry.get("group", "")) == group:
			gs.scheduled_events.erase(entry)


## True when some promise owes this item (the Marketplace marks it).
static func item_is_promised(gs: Node, item_id: String) -> bool:
	for promise: Dictionary in gs.promises:
		if str(promise.get("item_id", "")) == item_id:
			return true
	return false
