class_name RunBrokenPromises
extends RefCounted
## What follows a broken promise (2026-12-24, Cameron): the person it was made to comes to the Office and says so, and a broken vote is taken to
## a press conference, with an accusation after it. The scenes are Events rows whose Trigger says which breach they answer; their words are
## filled from the promise. Static functions on the GameState autoload, like the rest of scripts/run.

## Each way a promise breaks, and the Trigger of the events that answer it.
const TRIGGERS := {
	Promises.LATE: "Promise Late",
	Promises.EXPIRED: "Promise Expired",
	Promises.VOTED_AGAINST: "Promise Voted Against",
	Promises.DID_NOT_VOTE: "Promise Not Voted",
}


## Queues the scene that answers this broken promise. Nothing when it was made to nobody in particular (no organization), or no event answers it.
static func schedule(gs: Node, promise: Dictionary, how: String) -> void:
	var org := str(promise.get("for_org", ""))
	if org.is_empty():
		return
	var events := _least_seen(gs, DataDB.events.filter(func(event: Dictionary) -> bool: return str(event.get("trigger", "")) == TRIGGERS[how]))
	if events.is_empty():
		return
	var serial := int(str(promise.get("id", "P0")).trim_prefix("P"))
	var event: Dictionary = events[serial % events.size()]
	var press := how in [Promises.VOTED_AGAINST, Promises.DID_NOT_VOTE]
	var accuser := Accusations.pick_accuser(DataDB.accusers, org, Accusations.draw(gs.run_seed, serial, "broken promise"))
	# The person who was promised comes in person; the press conference is given by the organization's own spokesperson, who then lodges
	# the accusation, so the same face is on both.
	var person: Dictionary = promise.get("person", {})
	if press or person.is_empty():
		person = {"id": str(accuser.get("accuser_id", "")), "name": str(accuser.get("accuser", "")), "title": str(accuser.get("title", ""))}
	gs.scheduled_events.append({"event_id": str(event["event_id"]),
		"due_at": gs.time_units + Levers.whole("promise_press_scene_delay" if press else "promise_visit_scene_delay"),
		"promise": {"org": org, "person": person, "accuser_id": str(accuser.get("accuser_id", "")), "occasion": _occasion(promise),
			"what": RunPromises.promise_what(gs, promise), "donation": _draw_donation(gs, serial)}})


## The scenes met least often this run, counting those already on their way: none comes back until every other has been seen.
static func _least_seen(gs: Node, events: Array) -> Array:
	var seen := func(event: Dictionary) -> int:
		var id := str(event.get("event_id", ""))
		return int((gs.event_fire_log.get(id, {}) as Dictionary).get("count", 0)) \
			+ gs.scheduled_events.filter(func(entry: Dictionary) -> bool: return str(entry.get("event_id", "")) == id).size()
	var fewest: Variant = events.map(seen).min()
	return events.filter(func(event: Dictionary) -> bool: return seen.call(event) == fewest)


## The donation asked for, drawn once when the scene is queued, so closing and opening the card never changes it.
static func _draw_donation(gs: Node, serial: int) -> int:
	return Promises.donation(Levers.whole("promise_donation_lowest"), Levers.whole("promise_donation_highest"), Levers.whole("promise_donation_step"),
		Accusations.draw(gs.run_seed, serial, "donation"))


## A choice's commitments, with a Donation as the Funds it costs in this scene.
static func commitments(gs: Node, choice: Dictionary) -> Array:
	return Commitments.of(choice).map(func(entry: Dictionary) -> Dictionary:
		return {"kind": Commitments.FUNDS, "amount": int(gs.promise_scene.get("donation", Levers.whole("promise_donation_lowest")))} \
			if str(entry.get("kind", "")) == Commitments.DONATION else entry)


## A choice's rewards, with the standing a Donation wins back with the organization.
static func rewards(gs: Node, choice: Dictionary) -> Array:
	var found: Array = (choice["rewards"] as Array).duplicate() if choice.get("rewards") is Array else []
	if Commitments.of(choice).any(func(entry: Dictionary) -> bool: return str(entry.get("kind", "")) == Commitments.DONATION):
		found.append({"target": str(gs.promise_scene.get("org", "")), "delta": Levers.whole("promise_donation_standing")})
	return found


## Where the promise was made, in words.
static func _occasion(promise: Dictionary) -> String:
	match str(RunHosted.get_hosted_event(str(promise.get("hosted_id", ""))).get("promise_about", "")):
		RunHosted.ABOUT_BILL: return Text.say("broken.at_dinner")
		RunHosted.ABOUT_TOPIC: return Text.say("broken.at_tour")
	return Text.say("broken.at_talk")


## True when this event answers a broken promise.
static func is_scene(event: Dictionary) -> bool:
	return TRIGGERS.values().has(str(event.get("trigger", "")))


## An event's text with the promise's words in it ({person}, {the organization}, {promise}, {occasion}); unchanged for any other event.
static func fill(gs: Node, event_id: String, text: String) -> String:
	if gs.promise_scene.is_empty() or not is_scene(RunScenes.get_event(gs, event_id)):
		return text
	var scene: Dictionary = gs.promise_scene
	return Text.phrase().fill_text(text, {"person": str((scene["person"] as Dictionary).get("name", "")), "promise": str(scene["what"]),
		"occasion": str(scene["occasion"]), "organization": str(DataDB.get_booster(str(scene["org"])).get("name_en", ""))})


## Who stands in the scene, as RunScenes.event_speakers lists people.
static func speakers(gs: Node) -> Array:
	var person: Dictionary = gs.promise_scene.get("person", {})
	if person.is_empty():
		return []
	return [{"id": str(person["id"]), "name": str(person["name"]), "title": str(person.get("title", "")), "face": "attacking"}]
