class_name RunStand
extends RefCounted
## A stand on the run (2026-12-26): one site, one hour, and the district comes to the player. This sets up Streetside Speech from the run and carries its
## answers and gifts back (RunOuting does the sharing out).


## The crowd a stand draws: how many stand there at first and how many drift in with each question, after the hour, the site and the weather.
static func crowd(gs: Node, site: Dictionary, time_id: String) -> Dictionary:
	var row := RunOuting.time_row(time_id)
	var share := RunOuting.crowd_percent(gs, site, time_id) / 100.0
	return {"start": maxi(2, roundi(int(row["speech_start"]) * share)) if share > 0.0 else 0, "new": maxi(1, roundi(int(row["speech_new"]) * share)) if share > 0.0 else 0,
		"questions": int(row["speech_questions"])}


## The site's noise limit is also how much it puts up with.
static func gaffe_limit(site: Dictionary) -> int:
	return int(site.get("noise_limit", 0))


## Sets off for a Streetside Speech: {outing, game}. The hours are charged here.
static func begin_speech(gs: Node, site_id: String, time_id: String, staff: Array[String], box: Dictionary) -> Dictionary:
	var site := RunStreet.site(site_id)
	var draws := crowd(gs, site, time_id)
	var row := RunOuting.time_row(time_id)
	var outing := RunOuting.begin(gs, RunOuting.STAND, str(site["area_id"]), time_id, int(row["hours"]), staff, box)
	outing["site"] = site_id
	var rng := RandomNumberGenerator.new()
	rng.seed = int(outing["seed"])
	var open := not RunOuting.sheltered(site)
	var organizer := RunOuting.role_tier(gs, RunOuting.ROLE_ORGANIZER, staff) >= 0
	var people := RunOuting.people_for(gs, str(site["area_id"]), site, int(draws["start"]) + int(draws["new"]) * (int(draws["questions"]) - 1), rng, [], organizer)
	outing["fog"] = open and str(outing["weather"].get("hides_groups") if outing["weather"].get("hides_groups") != null else "") == "Y"
	outing["organizer"] = organizer
	var cards := {}
	for id: String in gs.deck:
		cards[id] = DataDB.get_card(id)
	var game := StreetSpeech.new()
	game.setup({"crowd": people, "start": draws["start"], "new_people": draws["new"], "questions": draws["questions"], "deck": gs.deck, "cards": cards,
		"ask": func(person: Dictionary) -> Dictionary: return RunOuting.question_for(outing, person, rng), "gaffe_limit": gaffe_limit(site), "staff": staff.size(),
		"announcer": RunOuting.role_tier(gs, RunOuting.ROLE_ANNOUNCER, staff) >= 0, "leave_back": int(outing["weather"].get("leave_back", 0)) if open else 0, "seed": outing["seed"]})
	return {"outing": outing, "game": game}


## Plays a card: the game's answer, and the suit counted like any other card played.
static func answer(gs: Node, game: StreetSpeech, card_id: String) -> Dictionary:
	var out := game.answer(card_id)
	if not out.is_empty():
		RunLevel.record_card_played(gs, card_id)
	return out


## Gives something from the box to a person in the front row: {} when it cannot be, else RunOuting.hand_over's result.
static func give(gs: Node, game: StreetSpeech, outing: Dictionary, person: Dictionary, item_id: String) -> Dictionary:
	if int(outing["box"].get(item_id, 0)) <= 0 or not game.can_give(str(person["id"])):
		return {}
	var out := RunOuting.hand_over(gs, outing, person, item_id, RunOuting.sheltered(RunStreet.site(str(outing["site"]))))
	game.give(str(person["id"]), item_id, str(out["reaction"]), int(out["warmth"]))
	return out


## Packs up and settles. The megaphone is allowed only from 8 in the morning to 8 at night, so nobody hears it after dark.
static func finish_speech(gs: Node, game: StreetSpeech, outing: Dictionary) -> Dictionary:
	outing["warmth"] = game.finish()
	outing["heard"] = game.heard.size() if str(outing["time"]) != "dark" else 0
	outing["met"] = game.heard.values().map(func(p: Dictionary) -> String: return str(p["org"]))
	outing["answers"] = game.answers
	outing["moved_along"] = game.moved_along
	outing["left"] = game.left_count
	outing["front"] = (game.rows[StreetSpeech.FRONT] as Array).size()
	outing["middle"] = (game.rows[StreetSpeech.MIDDLE] as Array).size()
	return RunOuting.settle(gs, outing, RunStreet.CAUSE_STAND)
