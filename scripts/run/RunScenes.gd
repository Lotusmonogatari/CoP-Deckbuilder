class_name RunScenes
extends RefCounted
## Dated events, Decision! scenes and the party whip on the run (Events, 2026-10-23, Cameron): which scene is due, its activations and lapses, who speaks,
## and the whip lines and locks. Moved out of GameState.gd on 2026-12-23 (phase 4 of design/proposals/GAMESTATE_SPLIT_PLAN_2026-12-23.md). Nothing about how
## the game plays changed. The rules are in EventEngine, DecisionScenes, WhipPick and friends (scripts/rules/); every function here takes `gs`, the GameState
## autoload, which still owns the run's fields.


static func get_event(gs: Node, event_id: String) -> Dictionary:
	for event: Dictionary in DataDB.events:
		if str(event.get("event_id", "")) == event_id:
			return event
	return {}


## The Decision! scenes of the player's own protagonist: every row but those another protagonist's trips own (the Protagonist column, 2026-12-25).
static func scenes(gs: Node) -> Array:
	return DataDB.decision_scenes.filter(func(scene: Dictionary) -> bool: return DecisionScenes.is_for(scene, gs.protagonist_id))


## The scene that would meet the player on landing in `city` today, or {}: theirs, not answered yet, and inside its event's dates.
static func landing_scene(gs: Node, city: String) -> Dictionary:
	var today := WeekCalendar.today_number(gs.calendar, RunCalendar.calendar_config(gs))
	for scene: Dictionary in DecisionScenes.landing_scenes(scenes(gs), gs.decision_log, city):
		if DateWindow.open_on(get_event(gs, str(scene.get("event_id", ""))).get("activation_duration"), today):
			return scene
	return {}


## The dated event due today, as an Event ID; "" when none is. It stays due
## until the player has made its choice.
static func due_dated_event(gs: Node) -> String:
	var today := WeekCalendar.today_number(gs.calendar, RunCalendar.calendar_config(gs))
	# An Optional scene's event is opened from the Events screen, never by itself.
	var held_back: Array[String] = gs.dated_events_done.duplicate()
	for scene: Dictionary in DataDB.decision_scenes:
		if DecisionScenes.is_optional(scene):
			held_back.append(str(scene.get("event_id", "")))
	var due := EventEngine.due_dated(DataDB.events, today, held_back, RunStance.law_facts(gs))
	for event: Dictionary in due:
		if RunTrips.can_reach(gs, RunEvents.event_office(gs, event)):   # on a trip, home waits; at home, a scene abroad waits
			return str(event.get("event_id", ""))
	# The scene that meets the player on the first landing in a city (2026-12-24).
	var landing := landing_scene(gs, gs.office_location)
	if not landing.is_empty():
		return str(landing.get("event_id", ""))
	# A Decision! follow-up whose Delay has run out comes next (Mandatory: it opens by itself). One waits while what its earlier
	# scene started (a whip fight, a vote) has not been played yet, and a whip scene for a party with no line never opens (P15).
	for scene: Dictionary in DecisionScenes.due_follow_ups(scenes(gs), gs.decision_log, today, RunCampaign.challenge_outcomes(gs), RunStance.law_facts(gs)):
		if _scene_waits_for_activation(gs, str(scene.get("follows", ""))) or not RunTrips.can_reach(gs, DecisionScenes.office(scene)):
			continue
		if not DateWindow.open_on(get_event(gs, str(scene.get("event_id", ""))).get("activation_duration"), today):
			continue   # before its window it waits; after it, it never comes
		if DecisionScenes.whip_is_banded(scene) and whip_line(gs, scene).is_empty():
			gs.decision_log[str(scene.get("scene_id", ""))] = {"day": today, "choice": gs.WHIP_SKIPPED_LETTER}
			continue
		return str(scene.get("event_id", ""))
	# A folder from a bar at an extreme, or the motion that overturns its law (2026-12-24).
	var extreme := RunExtremes.due_event(gs)
	if not extreme.is_empty():
		return extreme
	return "" if RunTrips.is_abroad(gs) else RunCampaign.campaign_moment_due(gs)


## True while a scene's answer has started a level, stage or vote the player has not played yet.
static func _scene_waits_for_activation(gs: Node, scene_id: String) -> bool:
	for entry: Dictionary in gs.pending_activations:
		if str(entry.get("scene_id", "")) == scene_id:
			return true
	return false


## The Floor Vote bill a whip scene is about, as its data row; {} when the scene is not a whip scene.
static func whip_bill_of(gs: Node, scene: Dictionary) -> Dictionary:
	return DataDB.floor_votes.get(DecisionScenes.whip_bill(scene), {}) if DecisionScenes.is_whip(scene) else {}


## What the whip of this scene asks of the player: "Yes" or "No", or "" for a free vote (no line).
static func whip_line(gs: Node, scene: Dictionary) -> String:
	return WhipPick.line_for(scene, whip_bill_of(gs, scene), RunParties.own_party_id(gs))


## Who whips the player in this scene, as an opponent ID: the scene's own Speaker, or, for a scene picked by Party support, the
## party's whip for the band (WhipPick). Fixed the first time it is asked, so the card, the stage and a reload agree.
static func whip_pick_for(gs: Node, scene: Dictionary) -> String:
	var speakers := DecisionScenes.speaker_ids(scene)
	if not speakers.is_empty():
		return speakers[0]
	var scene_id := str(scene.get("scene_id", ""))
	if not gs.whip_picks.has(scene_id):
		var bands: Dictionary = DataDB.rules.get("whip_bands", {})
		var minister := DataDB.get_opponent(str(scene.get("minister", ""))) if scene.get("minister") != null else {}
		gs.whip_picks[scene_id] = WhipPick.pick(RunParties.party_support_effective(gs), bands, DataDB.get_party(str(DataDB.player.get("party", ""))), minister)
	return str(gs.whip_picks[scene_id])


## The whip fight a level holds in a Plays If stage (2026-12-15): who whips the player (picked by Party support the first time it
## is asked, then fixed for the level, as for a whip scene), the bill and what the party asks ("Yes" or "No"). {} when the level
## has no bill. `level_id` doubles as the scene id in `whip_picks` and in the lock.
static func level_whip(gs: Node, level_id: String) -> Dictionary:
	var bill := DataDB.get_floor_vote(level_id)
	if bill.is_empty():
		return {}
	var key := "level:%s" % level_id
	if not gs.whip_picks.has(key):
		var bands: Dictionary = DataDB.rules.get("whip_bands", {})
		gs.whip_picks[key] = WhipPick.pick(RunParties.party_support_effective(gs), bands, DataDB.get_party(str(DataDB.player.get("party", ""))), {})
	return {"opp_id": str(gs.whip_picks[key]), "bill": str(bill.get("bill_id", "")),
		"line": WhipPick.party_line(bill, RunParties.own_party_id(gs)), "scene_id": level_id}


## Skips the stages ahead whose Plays If condition does not hold (PlaysIf; LevelRunner.skip_unplayed): a whip fight the player
## is not walking into. Called when a level begins, when a lean is picked and after every stage. Returns how many were skipped.
static func skip_unplayed_stages(gs: Node) -> int:
	if gs.level_runner == null:
		return 0
	var level_id := str(gs.level_runner.level.get("level_id", ""))
	var line := WhipPick.party_line(DataDB.get_floor_vote(level_id), RunParties.own_party_id(gs))
	return gs.level_runner.skip_unplayed(RunStance.stance_lean(gs), line)


## The opponent a whip fights as: the pick, with the player's own party written on a Party Whip's Office row (their party cell is
## blank so one row serves every party), so the cue lines "the party backs / opposes joining" read the player's party's line.
static func whip_opponent(gs: Node, opp_id: String) -> Dictionary:
	var opponent := DataDB.get_opponent(opp_id).duplicate(true)
	if opponent.is_empty():
		return opponent
	var written: Variant = opponent.get("party")
	if written == null or str(written).strip_edges().is_empty():
		var party := DataDB.get_party(str(DataDB.player.get("party", "")))
		opponent["party"] = str(party.get("name", ""))
		opponent["party_acronym"] = str(party.get("short_name", ""))
	return opponent


## What the player may press on a Floor Vote for this bill: WhipPick.resolve over the locks lost whip fights put on it.
static func vote_lock(gs: Node, bill_id: String) -> Dictionary:
	return WhipPick.resolve(gs.whip_locks.get(bill_id, []))


## A whip stage has ended: losing it locks the bill's vote to what the whip asked (the level carries "whip"). Returns the lock
## state after, {} when the stage was not a whip fight or was won.
static func _record_whip_result(gs: Node, level: Dictionary, outcome: String, stage: Dictionary = {}) -> Dictionary:
	# A whip fight inside a level (a Plays If stage) carries its own whip; a whip scene's one-stage level carries it on the level.
	var whip: Variant = stage.get("whip") if stage.get("whip") is Dictionary else level.get("whip")
	if not (whip is Dictionary) or outcome != LevelRunner.LOST:
		return {}
	var bill_id := str((whip as Dictionary).get("bill", ""))
	var lock := {"choice": str((whip as Dictionary).get("line", "")), "by": str((whip as Dictionary).get("opp_id", "")),
		"scene_id": str((whip as Dictionary).get("scene_id", ""))}
	gs.whip_locks[bill_id] = WhipPick.with_lock(gs.whip_locks.get(bill_id, []), lock)
	var state := vote_lock(gs, bill_id)
	gs.pending_trigger_alerts.append({"kind": "whip_lost", "edge": "abstain" if str(state["state"]) == "abstain" else "entered",
		"name": str(DataDB.get_opponent(str(lock["by"])).get("name", "")), "bill": str(DataDB.get_bill(bill_id).get("bill_name", bill_id)),
		"vote": Text.say("whip.aye" if str(lock["choice"]) == WhipPick.YES else "whip.nay")})
	return state


## What answering a scene with choice `letter` starts (Activates column, phase 3): an unlock and a queued event happen at once;
## a level, stage or vote waits in pending_activations for the Office to offer. Returns the lines that tell the player.
static func _start_scene_activations(gs: Node, scene: Dictionary, letter: String) -> Array[String]:
	var lines: Array[String] = []
	for entry: Dictionary in DecisionScenes.activations_for(scene, letter):
		var kind := str(entry["kind"])
		var id := str(entry["id"])
		match kind:
			DecisionScenes.KIND_UNLOCK:
				# One invitation may open each protagonist's own levels: only the player's are opened, and named.
				if not gs.discovered_levels.has(id) and RunLevel.level_is_for_player(gs, DataDB.get_level(id)):
					gs.discovered_levels.append(id)
					lines.append(Text.say("event.level_revealed", {"name": str(DataDB.get_level(id).get("description", id))}))
			DecisionScenes.KIND_EVENT:
				if not get_event(gs, id).is_empty():
					gs.scheduled_events.append({"event_id": id, "due_at": gs.time_units})
			DecisionScenes.KIND_VENUE:
				if not gs.venues_opened.has(id):
					RunPurchases.open_venue(gs, id)
					lines.append(Text.say("campaign.effect.venue_opened", {"name": str(RunVenues.venue_row(gs, id).get("name", id))}))
			DecisionScenes.KIND_CAMPAIGN_STAFF:
				if not gs.campaign_staff_unlocked.has(id):
					gs.campaign_staff_unlocked.append(id)
					lines.append(Text.say("campaign.effect.staff_found", {"name": str(RunCampaign._campaign_row(gs, id).get("name", id))}))
			DecisionScenes.KIND_ACCUSATION:
				RunAccusations.queue_hand_made_accusation(gs, id)
			DecisionScenes.KIND_CHALLENGE:
				var spec := CampaignMoments.parse_challenge(id)
				if not spec.is_empty():
					gs.campaign_challenges.append(CampaignMoments.start_challenge(str(scene.get("scene_id", "")), spec, RunCampaign.campaign_today(gs)))
			_:
				if DecisionScenes.LEVEL_KINDS.has(kind) and not _activation_pending(gs, kind, id):
					var started := {"kind": kind, "id": id, "scene_id": str(scene.get("scene_id", ""))}
					# A whip scene's stage is the fight with its whip: who it is and what they asked go with it.
					if kind == DecisionScenes.KIND_STAGE and DecisionScenes.is_whip(scene):
						started["whip"] = {"opp_id": whip_pick_for(gs, scene), "bill": DecisionScenes.whip_bill(scene),
							"line": whip_line(gs, scene), "scene_id": str(scene.get("scene_id", ""))}
					gs.pending_activations.append(started)
					lines.append(Text.say("decision.activation_ready", {"name": activation_name(gs, kind, id)}))
	return lines


## Puts a scene's Activates cell back as it was (a test changes it on the loaded data and undoes it here).
static func scene_decision_scene_restore(gs: Node, event_id: String, activates: Variant) -> void:
	decision_scene_of(gs, event_id)["activates"] = activates


static func _activation_pending(gs: Node, kind: String, id: String) -> bool:
	for entry: Dictionary in gs.pending_activations:
		if str(entry.get("kind")) == kind and str(entry.get("id")) == id:
			return true
	return false


## What the briefing and the notice call an activation: the level's description, the stage's name or the bill's name.
static func activation_name(gs: Node, kind: String, id: String) -> String:
	match kind:
		DecisionScenes.KIND_LEVEL:
			return str(DataDB.get_level(id).get("description", id))
		DecisionScenes.KIND_STAGE:
			return str(DataDB.get_stage(id).get("name_en", id))
		_:
			return str(DataDB.get_bill(id).get("bill_name", id))


## The first level a scene has started and the player has not yet played, as {"kind", "id", "scene_id", "level"}; {} when none.
## A stage or vote becomes a one-stage level here (registered so the briefing and the level runner can find it by its ID).
static func next_activation(gs: Node) -> Dictionary:
	for entry: Dictionary in gs.pending_activations:
		var kind := str(entry.get("kind", ""))
		var id := str(entry.get("id", ""))
		var scene := DecisionScenes.find(DataDB.decision_scenes, str(entry.get("scene_id", "")))
		var level := {}
		if kind == DecisionScenes.KIND_LEVEL:
			level = DataDB.get_level(id)
		else:
			level = DecisionScenes.ad_hoc_level(kind, id, activation_name(gs, kind, id), DecisionScenes.office(scene))
			var whip: Variant = entry.get("whip")
			if whip is Dictionary:
				level["whip"] = whip
				level["opponent_pin"] = str((whip as Dictionary).get("opp_id", ""))
				level["whip_bill"] = str((whip as Dictionary).get("bill", ""))
			DataDB.register_runtime_level(level)
		if not level.is_empty() and RunTrips.can_reach(gs, level.get("location")):   # on a trip, what a scene at home started waits
			return {"kind": kind, "id": id, "scene_id": str(entry.get("scene_id", "")), "level": level}
	return {}


## The level has begun: its activation is no longer pending, and a one-stage level is remembered for a mid-level save.
static func finish_activation(gs: Node, level_id: String) -> void:
	for entry: Dictionary in gs.pending_activations.duplicate():
		var kind := str(entry.get("kind", ""))
		var id := str(entry.get("id", ""))
		var made := DecisionScenes.AD_HOC_PREFIX + kind + "_" + id
		if (kind == DecisionScenes.KIND_LEVEL and id == level_id) or made == level_id:
			gs.pending_activations.erase(entry)
			if made == level_id:
				gs.scene_runtime = {"level": DataDB.get_level(level_id)}


## The Optional scenes that can be opened today, as [{scene, event, days_left, refusal}]: refusal is "" when the player stands at
## the scene's office, else why not.
static func optional_scenes_open(gs: Node) -> Array:
	var today := WeekCalendar.today_number(gs.calendar, RunCalendar.calendar_config(gs))
	var out: Array = []
	for scene: Dictionary in DecisionScenes.open_now(RunTrips.scenes_in_reach(gs), gs.decision_log, today):
		var event := get_event(gs, str(scene.get("event_id", "")))
		if event.is_empty():
			continue
		var office := Offices.normalize(DecisionScenes.office(scene))
		var refusal := ""
		if office != Offices.EITHER and office != gs.office_location:
			refusal = Text.say("event.optional_elsewhere", {"place": TravelText.place_name(office)})
		out.append({"scene": scene, "event": event, "days_left": DecisionScenes.days_left(scene, gs.decision_log, today), "refusal": refusal})
	return out


## Whether an Optional scene's event can be opened now; "" when it can, else why not.
static func optional_scene_refusal(gs: Node, event_id: String) -> String:
	for entry: Dictionary in optional_scenes_open(gs):
		if str((entry["event"] as Dictionary).get("event_id", "")) == event_id:
			return str(entry["refusal"])
	return Text.say("event.optional_closed")


## Optional scenes whose window closed unopened apply their lapse penalty (the reserved choice L) and are remembered as lapsed.
## Returns what happened, one entry each: {event_id, result_text, lines}, for the Office to tell the player.
static func apply_scene_lapses(gs: Node) -> Array:
	var today := WeekCalendar.today_number(gs.calendar, RunCalendar.calendar_config(gs))
	var told: Array = []
	for scene: Dictionary in DecisionScenes.lapsed(scenes(gs), gs.decision_log, today):
		if Offices.is_abroad(DecisionScenes.office(scene)) and not RunTrips.can_reach(gs, DecisionScenes.office(scene)):
			continue   # a scene abroad the player was not there for costs them nothing
		var event_id := str(scene.get("event_id", ""))
		var result: Dictionary = RunEvents.apply_event_choice(gs, event_id, DecisionScenes.LAPSE_LETTER, "", true)
		# A scene with no penalty row still lapses (and is remembered), so it is not checked again every day.
		if not gs.decision_log.has(str(scene.get("scene_id", ""))):
			gs.decision_log[str(scene.get("scene_id", ""))] = {"day": today, "choice": DecisionScenes.LAPSE_LETTER}
		if bool(result.get("ok", false)):
			told.append({"event_id": event_id, "result_text": str(result.get("result_text", "")), "lines": result.get("lines", [])})
	return told


## The opponent row an event is about, or {}: the Decision Scenes tab's Speaker when the event is a scene (and that speaker is
## an opponent), else the event's Speaker Title.
static func event_speaker(gs: Node, event_id: String) -> Dictionary:
	var scene := decision_scene_of(gs, event_id)
	# A whip scene with no Speaker is spoken by the whip the player's Party support picks (P15).
	if DecisionScenes.whip_is_banded(scene):
		return whip_opponent(gs, whip_pick_for(gs, scene))
	for id: String in DecisionScenes.speaker_ids(scene):
		if DecisionScenes.person_kind(id) == "opponent":
			return DataDB.get_opponent(id)
	var title: Variant = get_event(gs, event_id).get("speaker_title")
	return EventEngine.speaker(DataDB.opponents, "" if title == null else str(title))


## The Decision Scenes row that holds this event, or {} when it is not a scene (2026-11-21).
static func decision_scene_of(gs: Node, event_id: String) -> Dictionary:
	return DecisionScenes.of_event(DataDB.decision_scenes, event_id)


## True once an event has been answered for good: a Decision! scene that is in the decision log, or a Dated event that is done.
## The Office asks before it shows an event a second time (a tester's report, 2026-12-02: a stale MOVED FOR YOU card re-opened
## an answered scene).
static func event_is_answered(gs: Node, event_id: String) -> bool:
	var scene := decision_scene_of(gs, event_id)
	if not scene.is_empty():
		return gs.decision_log.has(str(scene.get("scene_id", "")))
	return str(get_event(gs, event_id).get("trigger", "")) == "Dated" and gs.dated_events_done.has(event_id)


## The people on a Decision! card, first speaker then second: {id, name, title, face}. Each id may be an opponent, a staff
## member or a visitor (the Decision Scenes tab's Speaker columns). With no scene, the event's own speaker (a title lookup), if any.
static func event_speakers(gs: Node, event_id: String) -> Array:
	if RunBrokenPromises.is_scene(get_event(gs, event_id)):
		return RunBrokenPromises.speakers(gs)
	var scene := decision_scene_of(gs, event_id)
	var named: Variant = get_event(gs, event_id).get("speaker_title")
	var post := "" if named == null else str(named)   # the post they speak from here, when they hold several
	var out: Array = []
	if scene.is_empty():
		var lone := event_speaker(gs, event_id)
		if not lone.is_empty():
			out.append({"id": str(lone.get("opp_id", "")), "name": str(lone.get("name", "")),
				"title": OpponentDisplay.title_in(lone, post), "face": "neutral"})
		return out
	var ids := DecisionScenes.speaker_ids(scene)
	# A whip scene with no Speaker is spoken by the whip the player's Party support picks (P15).
	if DecisionScenes.whip_is_banded(scene):
		ids = [whip_pick_for(gs, scene)]
	for id: String in ids:
		# The colleague speaker is the party member this scene drew; a campaign staff member speaks from the Campaign Staff tab (P20).
		if id == CampaignMoments.COLLEAGUE:
			var colleague := DataDB.get_opponent(str(gs.scene_colleagues.get(str(scene.get("scene_id", "")), "")))
			out.append({"id": str(colleague.get("opp_id", "")), "name": str(colleague.get("name", Text.say("campaign.colleague_unknown"))),
				"title": OpponentDisplay.title_for(colleague) if not colleague.is_empty() else "", "face": DecisionScenes.face(scene)})
			continue
		if DecisionScenes.person_kind(id) == "campaign_staff":
			var member: Dictionary = RunCampaign._campaign_row(gs, id)
			out.append({"id": id, "name": str(member.get("name", id)), "title": CampaignViews.role_name(str(member.get("role", ""))), "face": DecisionScenes.face(scene)})
			continue
		var kind := DecisionScenes.person_kind(id)
		var opponent := DataDB.get_opponent(id) if kind == "opponent" else {}
		var staff := DataDB.get_staff(id) if kind == "staff" else {}
		var visitor := DataDB.get_visitor(id) if kind == "visitor" else {}
		var name := str(opponent.get("name", staff.get("name", visitor.get("name_en", ""))))
		var title := OpponentDisplay.title_in(opponent, post) if not opponent.is_empty() \
			else str(staff.get("role", visitor.get("title", "")))
		out.append({"id": id, "name": name, "title": title, "face": DecisionScenes.face(scene)})
	return out
