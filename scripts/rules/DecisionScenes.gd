class_name DecisionScenes
extends RefCounted
## Decision! scenes (2026-11-21, Cameron): the calendar's own moments, one row each in the Decision Scenes tab. A scene names the
## event that holds its title, flavor, choices and effects, and adds what only a scene has: Mandatory or Optional, the office it
## happens at, who speaks, the face they wear and the pictures behind it. Pure: no screens, no autoloads, no files (the tests
## prove it). The design is in design/proposals/DECISION_SCENES_SCHEME_2026-11-21.md.

const MANDATORY := "Mandatory"
const OPTIONAL := "Optional"
const FACES: Array[String] = ["neutral", "attacking", "gaining"]


## The scene row that holds an event, or {} when the event is not a scene.
static func of_event(scenes: Array, event_id: String) -> Dictionary:
	for scene: Variant in scenes:
		if scene is Dictionary and str((scene as Dictionary).get("event_id", "")) == event_id:
			return scene as Dictionary
	return {}


## The scene row with this Scene ID, or {}.
static func find(scenes: Array, scene_id: String) -> Dictionary:
	for scene: Variant in scenes:
		if scene is Dictionary and str((scene as Dictionary).get("scene_id", "")) == scene_id:
			return scene as Dictionary
	return {}


## Mandatory scenes open by themselves and take the player to their office; an unknown or blank Kind counts as Mandatory (the
## exporter refuses anything else, so this only guards a hand-edited file).
static func is_mandatory(scene: Dictionary) -> bool:
	return str(scene.get("kind", MANDATORY)) != OPTIONAL


## The speaker IDs of a scene, first speaker then second, blanks left out.
static func speaker_ids(scene: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for column: String in ["speaker", "second_speaker"]:
		var raw: Variant = scene.get(column)
		if raw != null and not str(raw).strip_edges().is_empty():
			out.append(str(raw).strip_edges())
	return out


## The face a speaker wears: neutral, attacking or gaining. A blank or unknown cell is neutral.
static func face(scene: Dictionary) -> String:
	var raw := str(scene.get("speaker_face", "")).strip_edges().to_lower() if scene.get("speaker_face") != null else ""
	return raw if FACES.has(raw) else "neutral"


## The office a scene happens at ("Capitol" or "District"); blank means Either.
static func office(scene: Dictionary) -> String:
	var raw: Variant = scene.get("office")
	return "Either" if raw == null or str(raw).strip_edges().is_empty() else str(raw).strip_edges()


# --- Follow-ups (phase 2) ------------------------------------------------------------------------------------------------------
# A follow-up is a scene row that names the scene it Follows, a Delay in days counted from the day the earlier scene was ANSWERED,
# and (optionally) the choice letters of the earlier scene that lead to it (Follow If; blank = any). Different choices can lead to
# different follow-ups (branching). `log` is {scene_id: {"day": <day number it was answered>, "choice": "<letter>"}}.

## The most follow-ups one first scene may have in total, down every branch (Cameron, 2026-11-21).
const MAX_FOLLOW_UPS := 5

## The Follow If word for "the vote this scene started has passed" (2026-12-15).
const LAW_PASSED := "law_passed"

## The Follow If word for "the level the earlier scene unlocked has not been played" (2026-12-17): a deadline scene. Its
## counterpart is the outcome word `LEVEL_PLAYED`, which GameState records for a scene whose unlocked level has been played.
const LEVEL_NOT_PLAYED := "level_not_played"
const LEVEL_PLAYED := "level_played"


## The most follow-ups one first scene may have: its own Max Follow-Ups cell when Cameron has approved a longer chain (P15,
## 2026-11-23), else MAX_FOLLOW_UPS.
static func max_follow_ups(scene: Dictionary) -> int:
	var raw: Variant = scene.get("max_follow_ups")
	return maxi(MAX_FOLLOW_UPS, int(raw)) if raw != null else MAX_FOLLOW_UPS


static func is_follow_up(scene: Dictionary) -> bool:
	var raw: Variant = scene.get("follows")
	return raw != null and not str(raw).strip_edges().is_empty()


## True when the scene waits on a law's result (its After Law cell, "BI58 passed" or "BI58 failed") instead of an earlier scene.
static func has_after_law(scene: Dictionary) -> bool:
	return not LawGate.parse(scene.get("after_law")).is_empty()


## True for a scene that opens on the day the player lands abroad (2026-12-24): its Office is a city of the Regions tab, and it names no
## day, no earlier scene and no law. The player chooses the week by flying, so the landing is its day.
static func is_landing(scene: Dictionary) -> bool:
	return Offices.is_abroad(office(scene)) and not is_follow_up(scene) and not has_after_law(scene) and scene.get("opens") == null


## The landing scenes of `city` that have not been answered yet, in the tab's order. A city has one, or one for each period (its event's
## Activation Duration) and protagonist: Tokyo's freshman trip and its committee trips.
static func landing_scenes(scenes: Array, log: Dictionary, city: String) -> Array:
	return scenes.filter(func(scene: Variant) -> bool:
		return scene is Dictionary and is_landing(scene as Dictionary) and office(scene as Dictionary) == city \
			and not log.has(str((scene as Dictionary).get("scene_id", ""))))


## Whether a scene belongs to this protagonist (its Protagonist cell; blank means everyone; 2026-12-25).
static func is_for(scene: Dictionary, protagonist_id: String) -> bool:
	var who: Variant = scene.get("protagonist")
	return not (who is Array) or (who as Array).is_empty() or (who as Array).has(protagonist_id)


## The scene IDs an earlier scene's choice has to be one of, for a follow-up to come; [] means any choice.
static func follow_if(scene: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var raw: Variant = scene.get("follow_if")
	if raw is Array:
		for letter: Variant in raw as Array:
			if not str(letter).strip_edges().is_empty():
				out.append(str(letter).strip_edges().to_upper())
	return out


## The scenes that follow `scene_id` directly, in the tab's order.
static func children_of(scenes: Array, scene_id: String) -> Array:
	var out: Array = []
	for scene: Variant in scenes:
		if scene is Dictionary and str((scene as Dictionary).get("follows", "")) == scene_id:
			out.append(scene)
	return out


## How many follow-ups hang under `scene_id`, down every branch.
static func descendant_count(scenes: Array, scene_id: String) -> int:
	return family(scenes, scene_id).size() - 1


## `scene_id` and every scene that follows it, down every branch. A loop is cut off rather than followed forever.
static func family(scenes: Array, scene_id: String) -> Array[String]:
	var found: Array[String] = [scene_id]
	var next := 0
	while next < found.size():
		for child: Dictionary in children_of(scenes, found[next]):
			var id := str(child.get("scene_id", ""))
			if not found.has(id):
				found.append(id)
		next += 1
	return found


## The day a follow-up comes due: the day its earlier scene was answered plus its Delay; -1 when it cannot come (the earlier
## scene has not been answered, the choice made is not in Follow If, or the scene is not a follow-up).
static func due_day(scene: Dictionary, log: Dictionary, outcomes: Dictionary = {}, laws: Dictionary = {}) -> int:
	# A scene with an After Law cell (Version C, 2026-12-15) has no earlier scene: it comes Delay days after the law was decided, and
	# never when the law went the other way or is not decided yet.
	if has_after_law(scene):
		if not LawGate.met(scene.get("after_law"), laws):
			return -1
		var decided := LawGate.day(scene.get("after_law"), laws)
		var wait: Variant = scene.get("delay")
		return maxi(decided, 0) + (0 if wait == null else int(wait))
	if not is_follow_up(scene):
		return -1
	var parent: Variant = log.get(str(scene.get("follows")))
	if not (parent is Dictionary):
		return -1
	var wanted := follow_if(scene)
	# "level_not_played" (2026-12-17): the level the earlier scene unlocked is still unplayed when the follow-up is due; once it has
	# been played (win or loss) the follow-up never comes. Any choice letters beside the word still apply.
	if wanted.has(LEVEL_NOT_PLAYED.to_upper()):
		if str(outcomes.get(str(scene.get("follows")), "")).to_lower() == LEVEL_PLAYED:
			return -1
		wanted.erase(LEVEL_NOT_PLAYED.to_upper())
	# A challenge scene's follow-ups are judged by `outcomes` ({scene_id: "challenge_met" | "challenge_failed"}), not by a letter (P20).
	var judged := wanted.has(CampaignMoments.CHALLENGE_MET.to_upper()) or wanted.has(CampaignMoments.CHALLENGE_FAILED.to_upper())
	# "law_passed" (2026-12-15): the earlier scene's vote has passed. Any scene that started a vote comes only once it has; the
	# word is true for as long as the law stands, so the follow-up comes once (a scene fires once) and never after a failure.
	if wanted.has(LAW_PASSED.to_upper()):
		if str(outcomes.get(str(scene.get("follows")), "")).to_lower() != LAW_PASSED:
			return -1
	elif judged:
		if not wanted.has(str(outcomes.get(str(scene.get("follows")), "")).to_upper()):
			return -1
	elif not wanted.is_empty() and not wanted.has(str((parent as Dictionary).get("choice", "")).to_upper()):
		return -1
	var delay: Variant = scene.get("delay")
	return int((parent as Dictionary).get("day", 0)) + (0 if delay == null else int(delay))


## The day a sponsored level's deadline falls (2026-12-17): the level was unlocked by an answered scene whose answer opens it, and a deadline
## scene (Follow If `level_not_played`) follows that scene. -1 when no deadline is running: no such scene, the level has been played, or
## the deadline scene has already come. `outcomes` is RunCampaign.challenge_outcomes().
static func level_deadline(scenes: Array, log: Dictionary, level_id: String, outcomes: Dictionary = {}) -> int:
	for scene: Variant in scenes:
		if not (scene is Dictionary):
			continue
		var scene_id := str((scene as Dictionary).get("scene_id", ""))
		var answered: Variant = log.get(scene_id)
		if not (answered is Dictionary):
			continue
		var opened := false
		for entry: Dictionary in activations_for(scene as Dictionary, str((answered as Dictionary).get("choice", ""))):
			if str(entry["kind"]) == KIND_UNLOCK and str(entry["id"]) == level_id:
				opened = true
		if not opened:
			continue
		for child: Dictionary in children_of(scenes, scene_id):
			if not follow_if(child).has(LEVEL_NOT_PLAYED.to_upper()) or log.has(str(child.get("scene_id", ""))):
				continue
			var day := due_day(child, log, outcomes)
			if day >= 0:
				return day
	return -1


## The follow-ups due on or before `today` that have not happened, earliest first (ties in the tab's order).
static func due_follow_ups(scenes: Array, log: Dictionary, today: int, outcomes: Dictionary = {}, laws: Dictionary = {}) -> Array:
	return _follow_ups_between(scenes, log, -1000000, today, outcomes, laws)


## The follow-ups that will come due after `today` and within `days_ahead` days, earliest first.
static func upcoming_follow_ups(scenes: Array, log: Dictionary, today: int, days_ahead: int) -> Array:
	return _follow_ups_between(scenes, log, today + 1, today + days_ahead)


static func _follow_ups_between(scenes: Array, log: Dictionary, first: int, last: int, outcomes: Dictionary = {}, laws: Dictionary = {}) -> Array:
	var found: Array = []
	for scene: Variant in scenes:
		# An Optional follow-up is opened by the player from the Events screen, never by itself.
		if not (scene is Dictionary) or log.has(str((scene as Dictionary).get("scene_id", ""))) or is_optional(scene as Dictionary):
			continue
		var day := due_day(scene as Dictionary, log, outcomes, laws)
		if day >= 0 and day >= first and day <= last:
			found.append({"day": day, "scene": scene})
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["day"]) < int(b["day"]))
	var out: Array = []
	for entry: Dictionary in found:
		out.append(entry["scene"])
	return out


## The day each scene of a chain happens when the player answers every scene on the day it opens: {scene_id: day number}. The
## first scene is its Opens date; a follow-up is its earlier scene's day plus its Delay. A scene in no chain from `root_id` is left
## out. Used to check a deadline (the exporter does the same sum) and in tests.
static func chain_days(scenes: Array, root_id: String) -> Dictionary:
	var root := find(scenes, root_id)
	var out := {}
	if root.is_empty() or root.get("opens") == null:
		return out
	out[root_id] = WeekCalendar.parse_date(str(root.get("opens")))
	var queue: Array = [root_id]
	while not queue.is_empty():
		var parent_id := str(queue.pop_front())
		for child: Dictionary in children_of(scenes, parent_id):
			var id := str(child.get("scene_id", ""))
			if out.has(id):
				continue
			var delay: Variant = child.get("delay")
			out[id] = int(out[parent_id]) + (0 if delay == null else int(delay))
			queue.append(id)
	return out


# --- Whip scenes and vote scenes (P15) -------------------------------------------------------------------------------------------

## A scene with a Whip Bill is a whip scene: a whip asks the player to vote the party's way on that bill.
static func whip_bill(scene: Dictionary) -> String:
	return _text_cell(scene, "whip_bill")


static func is_whip(scene: Dictionary) -> bool:
	return not whip_bill(scene).is_empty()


## A scene with a Vote Bill ends in that bill's Floor Vote.
static func vote_bill(scene: Dictionary) -> String:
	return _text_cell(scene, "vote_bill")


## The level a scene's answer unlocks (the id of its first `unlock:` entry in Activates); "" when none (2026-12-17).
static func level_unlocked_by(scene: Dictionary) -> String:
	for entry: Dictionary in parse_activates(scene.get("activates")):
		if str(entry["kind"]) == KIND_UNLOCK:
			return str(entry["id"])
	return ""


## The bill a scene's answer starts a Floor Vote on: its Vote Bill, else the id of a `vote:` entry in Activates; "" when none.
static func vote_started_by(scene: Dictionary) -> String:
	var bill := vote_bill(scene)
	if not bill.is_empty():
		return bill
	for entry: Dictionary in parse_activates(scene.get("activates")):
		if str(entry["kind"]) == KIND_VOTE:
			return str(entry["id"])
	return ""


## A whip scene with no Speaker picks its whip from the player's Party support; one with a Speaker (the Minister of
## Agriculture) is that person's, for every player.
static func whip_is_banded(scene: Dictionary) -> bool:
	return is_whip(scene) and speaker_ids(scene).is_empty()


static func _text_cell(scene: Dictionary, key: String) -> String:
	var raw: Variant = scene.get(key)
	return "" if raw == null else str(raw).strip_edges()


# --- Optional scenes (phase 4) -------------------------------------------------------------------------------------------------
# An Optional scene is opened by the player from the Events screen, at its own office, while its window is open. The window runs
# from Opens (a first scene) or the day its Delay runs out (a follow-up) to Closes. If it closes unopened the scene LAPSES: it is
# remembered as answered with the reserved choice letter L, and that choice's effects are the penalty. Optional scenes never open
# by themselves and never move the player.

## The reserved choice letter an Optional scene's penalty lives under. It is never shown as a button.
const LAPSE_LETTER := "L"


static func is_optional(scene: Dictionary) -> bool:
	return str(scene.get("kind", MANDATORY)) == OPTIONAL


## [first day, last day] a scene can be opened, as day numbers; [-1, -1] when it has no window yet (a follow-up whose earlier
## scene is not answered, or a cell that is not a date).
static func window(scene: Dictionary, log: Dictionary) -> Array[int]:
	var closes := WeekCalendar.parse_date(str(scene.get("closes", ""))) if scene.get("closes") != null else -1
	var opens := due_day(scene, log) if is_follow_up(scene) \
		else (WeekCalendar.parse_date(str(scene.get("opens", ""))) if scene.get("opens") != null else -1)
	if opens < 0 or closes < 0:
		return [-1, -1]
	return [opens, closes]


## The Optional scenes that can be opened today and have not been answered or lapsed, earliest closing first.
static func open_now(scenes: Array, log: Dictionary, today: int) -> Array:
	var found: Array = []
	for scene: Variant in scenes:
		if not (scene is Dictionary) or not is_optional(scene as Dictionary) or log.has(str((scene as Dictionary).get("scene_id", ""))):
			continue
		var span := window(scene as Dictionary, log)
		if span[0] >= 0 and span[0] <= today and today <= span[1]:
			found.append({"closes": span[1], "scene": scene})
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["closes"]) < int(b["closes"]))
	var out: Array = []
	for entry: Dictionary in found:
		out.append(entry["scene"])
	return out


## The Optional scenes whose window opens after today and within `days_ahead` days.
static func optional_upcoming(scenes: Array, log: Dictionary, today: int, days_ahead: int) -> Array:
	var out: Array = []
	for scene: Variant in scenes:
		if not (scene is Dictionary) or not is_optional(scene as Dictionary) or log.has(str((scene as Dictionary).get("scene_id", ""))):
			continue
		var span := window(scene as Dictionary, log)
		if span[0] > today and span[0] <= today + days_ahead:
			out.append(scene)
	return out


## The Optional scenes whose window closed before today without being opened.
static func lapsed(scenes: Array, log: Dictionary, today: int) -> Array:
	var out: Array = []
	for scene: Variant in scenes:
		if not (scene is Dictionary) or not is_optional(scene as Dictionary) or log.has(str((scene as Dictionary).get("scene_id", ""))):
			continue
		var span := window(scene as Dictionary, log)
		if span[1] >= 0 and span[1] < today:
			out.append(scene)
	return out


## Days left to open a scene, counting today (1 on its last day); 0 when it is not open today.
static func days_left(scene: Dictionary, log: Dictionary, today: int) -> int:
	var span := window(scene, log)
	return span[1] - today + 1 if span[0] >= 0 and span[0] <= today and today <= span[1] else 0


# --- Activations (phase 3) -----------------------------------------------------------------------------------------------------
# The Activates column lists what answering a scene starts: `kind:ID` entries separated by `;`, each optionally limited to some
# of the earlier choices with `@A,B` ("level:LV12@A; event:EV30"). Kinds: level (an existing level), stage (one room on its own),
# vote (a Floor Vote on a named bill or motion), event (an event queued for the next Office visit), unlock (a level made
# available). level, stage and vote begin as a level; event and unlock are applied at once.

const KIND_LEVEL := "level"
const KIND_STAGE := "stage"
const KIND_VOTE := "vote"
const KIND_EVENT := "event"
const KIND_UNLOCK := "unlock"
## P20 (2026-11-26): open a venue, make a chain candidate available to hire, start a challenge ("CM01x3in14").
const KIND_VENUE := "venue"
const KIND_CAMPAIGN_STAFF := "campaign_staff"
const KIND_CHALLENGE := "challenge"
## A hand-made Rumor! or Scandal! (P21 phase D): `accusation:H01` names a Claims row with Source Hand-made.
const KIND_ACCUSATION := "accusation"
const ACTIVATION_KINDS: Array[String] = [KIND_LEVEL, KIND_STAGE, KIND_VOTE, KIND_EVENT, KIND_UNLOCK, KIND_VENUE, KIND_CAMPAIGN_STAFF, KIND_CHALLENGE, KIND_ACCUSATION]
## The kinds that begin as a level, in a battle or vote screen.
const LEVEL_KINDS: Array[String] = [KIND_LEVEL, KIND_STAGE, KIND_VOTE]
## The ID prefix of the one-stage levels built for stage and vote activations.
const AD_HOC_PREFIX := "DSL_"


## The entries of an Activates cell as [{"kind", "id", "letters"}], in order. A piece that is not `kind:ID` is skipped (the
## exporter rejects it); `letters` is [] for "any choice".
static func parse_activates(cell: Variant) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if cell == null:
		return out
	for piece: String in str(cell).split(";"):
		var text := piece.strip_edges()
		var letters: Array[String] = []
		if text.contains("@"):
			for letter: String in text.get_slice("@", 1).split(","):
				if not letter.strip_edges().is_empty():
					letters.append(letter.strip_edges().to_upper())
			text = text.get_slice("@", 0).strip_edges()
		if not text.contains(":"):
			continue
		var kind := text.get_slice(":", 0).strip_edges().to_lower()
		var id := text.get_slice(":", 1).strip_edges()
		if not kind.is_empty() and not id.is_empty():
			out.append({"kind": kind, "id": id, "letters": letters})
	return out


## The activations of a scene that the choice `letter` triggers.
static func activations_for(scene: Dictionary, letter: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry: Dictionary in parse_activates(scene.get("activates")):
		var letters: Array = entry["letters"]
		if letters.is_empty() or letters.has(letter.to_upper()):
			out.append(entry)
	# A Vote Bill is its scene's Floor Vote: it follows whatever choice the player makes, unless Activates already names a vote.
	var bill := vote_bill(scene)
	if not bill.is_empty() and not out.any(func(entry: Dictionary) -> bool: return str(entry["kind"]) == KIND_VOTE):
		out.append({"kind": KIND_VOTE, "id": bill, "letters": []})
	return out


## The one-stage level a stage or vote activation plays: the stage (or the bill, whose Floor Vote stage it is) as its only
## stage. `description` is what the briefing calls it; `office` is where it happens.
static func ad_hoc_level(kind: String, id: String, description: String, office: String) -> Dictionary:
	return {"level_id": AD_HOC_PREFIX + kind + "_" + id, "description": description, "tier": 0, "stage_1": id,
		"event_only": "Yes", "location": office if office != "Either" else null, "decision_scene": true}


static func is_ad_hoc_level_id(level_id: String) -> bool:
	return level_id.begins_with(AD_HOC_PREFIX)


## What kind of person an ID names, by its prefix: "opponent" (OP..), "staff" (SF..), "visitor" (VI..), or "" for anything else.
static func person_kind(id: String) -> String:
	if id.begins_with("OP"):
		return "opponent"
	if id.begins_with("SF"):
		return "staff"
	if id.begins_with("VI"):
		return "visitor"
	if AreaCharacters.is_area_id(id):
		return "area"
	if id.begins_with("CS"):
		return "campaign_staff"
	return ""


## The pictures a scene names, in order; blank gives none.
static func pictures(scene: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var raw: Variant = scene.get("scene_picture")
	if raw is Array:
		for id: Variant in raw as Array:
			if not str(id).strip_edges().is_empty():
				out.append(str(id).strip_edges())
	return out
