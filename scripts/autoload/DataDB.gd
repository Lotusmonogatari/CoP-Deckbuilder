extends Node
## Loads every game content file from data/ and hands it out on request.
##
## This is the only place that reads data/*.json. Everything else asks DataDB.
##
## Nothing in this game hardcodes a card's numbers, a stage's rules, or a
## character's name — it all comes from the design workbook, via the JSON
## files that tools/export_data.py writes. If a value looks wrong in-game,
## the fix is in the workbook, not in the code.
##
## On startup it also re-runs the same cross-reference checks the exporter
## runs, and prints a report. That is deliberate belt-and-braces: the exporter
## catches problems at Cameron's desk, and this catches a data file that was
## hand-edited or half-copied afterwards.

const DATA_PATH := "res://data/"

## Every file that must be present for the game to start.
##
## 2026-09-22 workbook: "committee", "intent_patterns" and "modifier_effects"
## were hand-written bridge files for columns the workbook now carries
## directly (a committee's roster comes from opponents.json's own "stages"
## list, the same as any other combat stage's opponents; an opponent's
## intent_*_range fields build their pattern; a modifier's effect_type/
## target/value replace the old key lookup) — see get_opponent() and
## ModifierEffects.gd. "modules" is gone the same way: a level's stage order
## is levels.json's own
## stage_1..stage_10 now (see BattleSetup.expand_level()). All four bridge
## files are deleted; nothing reads them any more.
##
## "level_opponent_overrides" is new: the hand-written pin file that lets
## Cameron name a specific opponent for a specific level+stage slot, for the
## rare case the dynamic "every eligible opponent" pick should not decide.
const REQUIRED_FILES := [
	"affinity", "art", "balance", "booster_standing", "boosters", "cards",
	"bill_components", "bill_level_templates", "patron_bills", "party_values",
	"visit_questions", "visit_answers", "trade_questions", "lobbyist_lines", "places", "local_groups", "venues", "venue_activities", "venue_milestones", "library_documents", "area_characters", "stage_events", "election_cycles", "segment_map", "party_weekly_targets", "accusers", "claims", "outlets", "campaign_staff", "venue_choices", "venue_lines",
	"rivals", "drive_areas", "drive_sites", "times_of_day", "weather_seasons", "weather_effects", "site_kinds", "street_questions", "private_wordings",
	"floor_votes", "how_to_play", "law_effects", "level_intro_thoughts", "level_intros", "level_opponent_overrides",
	"level_visitor_overrides", "levels",
	"modifiers", "opponent_cues", "opponents", "parties", "party_standing", "party_stakeholders", "standing_links",
	"player", "player_cues", "playtest_cards", "playtest_level", "rules", "sanban", "office_notices", "office_ticker",
	"card_cues", "questions", "shop", "visitors", "visitor_questions",
	"sounds", "staff", "strings",
	"segments", "stages", "suits", "vote_influence_triggers", "vote_influence_cues", "awareness_effects", "events", "decision_scenes", "event_choices", "hosted_events", "event_options", "organization_tastes", "reaction_lines",
	"cosmetic_packages", "ui_styles", "move_flashes", "staff_tasks", "staff_roles", "staff_task_families", "staff_task_ramp", "staff_task_drivers", "transition_cast", "transition_backgrounds", "transition_dialogue",
	"topics", "regions", "bars", "region_bars", "bar_bands", "bar_goals", "bar_moments", "bar_extremes",
]

# --- Raw loaded content ----------------------------------------------------
# Lists of dictionaries, exactly as they appear in the JSON files.
var cards: Array = []
## Cards no deck, collection or shop holds: an item puts one into the hand (SpecialEffects.ONE_USE).
var one_use_cards: Array = []
## The cards a party gives for good (Cards tab, Party and Party Step): they can join a deck, but no opening deck, training session or shop draws one.
var party_cards: Array = []
var stages: Array = []
var suits: Array = []
var segments: Array = []
var modifiers: Array = []
var boosters: Array = []
var opponents: Array = []
var sanban: Array = []
var affinity: Array = []

## The Office's own dynamic flavor lines (design proposal, 2026-09-26):
## each row shows when its one condition (a staff role hired/not-hired, or a
## meta variable against a threshold) is true. See OfficeNotices.gd.
var office_notices: Array = []

## The Office screen's own scrolling news strip (2026-09-28): every row
## whose condition currently holds is eligible to show, one at a time — no
## one-per-slot picking like office_notices, a ticker can cycle through as
## many true lines as there are. See OfficeTicker.gd.
var office_ticker: Array = []

## A hired staff member's own line about a specific level, shown on the
## Level Intro screen between the Office and that level's first stage
## (2026-09-27). Flat rows — { level_id, role, cue_text } — same shape as
## office_notices, entirely optional per (level, role): most combinations
## have no row at all. See LevelIntroCues.gd.
var level_intros: Array = []

## The player protagonist's own internal thought about a level, shown on the
## Level Intro screen right after the staff finish speaking — one optional
## row per level_id (2026-10-01), only ever shown on a level that names a
## Floor Vote bill. See LevelIntroCues.player_thought().
var level_intro_thoughts: Array = []
## Party Standing tab (2026-10-10): which organisations each party's opinion of
## the player rests on, and with what weight (negative = rival). See PartyOpinion.gd.
var party_stakeholders: Array = []
## Standing Links tab (2026-10-18): one organization following or opposing
## another organization or a meta-variable. StandingLinks.gd reads it.
var standing_links: Array = []

## The How to Play guide's entries (workbook tab "How To Play"), in workbook
## order. HowToPlay.gd sorts and groups them.
var how_to_play: Array = []

## The Stage Transition screen's three pools (2026-10-01, §7.9): which
## characters, backgrounds, and dialogue lines are eligible for a given
## stage's between-stages beat. Each is a flat, optional, blank-tolerant
## table; a row's own `stage_id` left blank makes it usable for ANY
## stage's transition. See PoolPicker.gd and StageTransition.gd.
var transition_cast: Array = []
var transition_backgrounds: Array = []
var transition_dialogue: Array = []

## The Floor Vote influence swing's own gate (2026-09-28, §7.7): which meta
## values or booster standings count as trigger variables, each switched on
## or off and given its own threshold. See VoteInfluence.gd.
var vote_influence_triggers: Array = []
var awareness_effects: Array = []
var events: Array = []
## Decision! scenes (2026-11-21): the Decision Scenes tab, one row per scene (DecisionScenes.gd).
var decision_scenes: Array = []
var event_choices: Array = []
var hosted_events: Array = []
var event_options: Array = []
var organization_tastes: Array = []
## The move flash settings, one row per side and move (Move Flashes tab, 2026-11-13).
var move_flashes: Array = []
## The daily staff tasks (Staff Assignments tab, 2026-11-16).
var staff_tasks: Array = []
## Each family's daily range, and the weekly ramp of the day's maximum (2026-11-16).
## What each Staff role does beyond the other tabs (Staff Roles tab, 2026-12-18): its "moved" line and the two jobs one role holds.
var staff_roles: Array = []
var staff_task_families: Array = []
var staff_task_ramp: Array = []
var staff_task_drivers: Array = []
var reaction_lines: Array = []

## The optional cutscene line for a bill the influence swing above flipped —
## one row per (bill_id, outcome_direction) pair. See VoteInfluenceCues.gd.
var vote_influence_cues: Array = []

## Purely decorative packages the player can buy (2026-09-28): an outfit,
## an Office background, and/or a music theme. Any subset of a package's
## four piece columns may be blank. See CosmeticPieces.gd, ArtLoader.gd's
## variant axis, and Audio.gd's music override.
var cosmetic_packages: Array = []
## One row per UI style token (P9, 2026-11-17): see UiStyle.
var ui_styles: Array = []

## data/shop.json's SHxx rows — one-time Office actions (see the file's own
## comments), not previously loaded by anything. Added 2026-09-25 so a
## reward column (a visitor's, a modifier's, anywhere else an ID list names
## a target) can actually resolve a SHxx it finds by prefix, the same way it
## already resolves a BOxx or MODxx.
var shop: Array = []

## Office Hours (design/proposals/office_hours.md): visitors.json is one row
## per character — identity, which STxx they can be drawn for, and their
## Reward/Penalty target_delta_list. visitor_questions.json is one row per
## POSSIBLE exchange — many rows can share a visitor_id, the "several
## questions per visitor" shape Cameron asked for 2026-09-25.
var visitors: Array = []
var visitor_questions: Array:
	get:
		ensure_heavy()
		return _visitor_questions
	set(value):
		ensure_heavy()
		_visitor_questions = value
var _visitor_questions: Array = []

## The 21 hireable Staff candidates (SF01-21): 3 roles x 7 candidates each.
## Names come from the workbook's own Name column where it is filled in, and
## from data/staff_names.json (a hand-written fallback) where it is not — see
## tools/export_data.py's apply_staff_names(). Read by the Office's
## Recruitment shop; see GameState.staff_hired for who is actually hired.
var staff: Array = []

## The 30 rows of the workbook's Levels tab (LV01-30), flat: level_id,
## description, unlock costs, stage_1..stage_10, bonus win ranges, win deltas
## per booster. Retired Cameron's old hand-written six-level draft
## (level_id LV01-06, nested stage/opponent objects) 2026-09-22 — this IS the
## level data now. BattleSetup.expand_level() turns one row into the ordered,
## opponent-filled shape LevelRunner.gd plays.
var levels: Array = []

## The hand-written pin file letting a level+stage slot name a specific
## opponent instead of the dynamic "every eligible opponent" pick. One entry
## per pin: { level_id, slot (1-10, matching stage_1..stage_10), opp_id }.
## Most levels have none. See data/level_opponent_overrides.json's own
## README for how Cameron uses it.
var level_opponent_overrides: Array = []

## Same shape and purpose as level_opponent_overrides, for a Non-combat
## stage's visitors instead of a Combat stage's opponent. Separate file
## rather than widened onto the opponent one — see its own README.
var level_visitor_overrides: Array = []

# Objects rather than lists.
var balance: Dictionary = {}
## The Balance and Shop numbers exactly as the workbook gave them, kept so
## Campaign Pressure (Difficulty.gd) can rewrite the live ones and go back.
var balance_base: Dictionary = {}
var shop_base: Array = []
var rules: Dictionary = {}

## The playtest level. Hand-written like rules.json rather than generated
## from the workbook, because its shape is still being tried out.
var playtest_level: Dictionary = {}

## Who the player is: the protagonist in play, one row of `protagonists`.
## Hand-written placeholders until the cast is decided (data/player.json).
## Switched by use_protagonist(), which GameState calls at New Game and on
## loading a save.
var player: Dictionary = {}

## Every main character the player can choose, in data/player.json's order.
var protagonists: Array = []

## The six real-world parties (National Assembly Floor Voting, ST23): party
## name, official colour, and — once Cameron casts one — a Leader Opp ID
## (an Opponents-tab row) for that party's portrait and cue on the vote
## screen. See DataDB.get_party().
var parties: Array = []

## One entry per Floor Vote bill, by bill_id (BIxx — its own namespace,
## separate from level_id: 2026-09-26, Cameron) — the bill's own name and
## scroll text, its per-disposition favorability deltas, and a "positions"
## list (one row per party: its baked-in Yes/No/Abstain split, disposition,
## and cue line). No level_id here: a level names its own bill directly in
## its stage sequence (a "BIxx" value, 2026-09-27 pull), so get_floor_vote()
## finds a level's bill by scanning that level's own row, not the other way
## around — see its own doc comment and tools/export_data.py's
## fold_floor_votes().
var floor_votes: Dictionary = {}

## Topics (Topics tab, TP##, 2026-12-20): a non-bill level's subject. Each is kept in the shape of a bill row
## (bill_id, bill_name, bill_description, stakeholders_override, case_for ...) so the lean pick, the stance sides and the scoping of
## cues, questions and transition lines treat a topic like a bill, with no Floor Vote. Its party positions say only Supportive, Neutral or Opposed (2026-12-24).
var topics: Dictionary = {}
## The alignment bars (2026-12-24): cities the player can fly to, each country's bar, which city feeds which bar, the named bands,
## what parties and organizations want of a bar, and the news that moves one. Read by AlignmentBars and RunBars.
var regions: Array = []
var bars: Array = []
var region_bars: Array = []
var bar_bands: Array = []
var bar_goals: Array = []
## What waits at each end of a bar (the Bar Extremes tab; BarExtremes reads it).
var bar_extremes: Array = []
var bar_moments: Array = []
## The ID prefix of a topic (TP01). A bill is BI##; a stance, a cue or a question names either.
const TOPIC_PREFIX := "TP"


static func _index_topics(rows: Variant) -> Dictionary:
	var out := {}
	if not (rows is Array):
		return out
	for row: Variant in rows:
		if not (row is Dictionary):
			continue
		var topic_id := str((row as Dictionary).get("topic_id", "")).strip_edges()
		if topic_id.is_empty():
			continue
		var subject := {"bill_id": topic_id, "bill_name": (row as Dictionary).get("name"),
			"bill_description": (row as Dictionary).get("description"), "is_topic": true,
			"positions": _list_or_empty((row as Dictionary).get("positions"))}   # where each party stands (2026-12-24); no seats, as nobody votes
		for field: String in ["case_for", "case_against", "who_gains", "who_pays", "stakeholders_override", "room"]:
			subject[field] = (row as Dictionary).get(field)
		out[topic_id] = subject
	return out


## The Topic a level is about (its Topic cell), in bill shape; {} for a level with none.
func get_level_topic(level_id: String) -> Dictionary:
	var raw: Variant = get_level(level_id).get("topic")
	return topics.get(str(raw).strip_edges(), {}) if raw != null else {}


## The room questions an organization's liked styles are read from (BoosterSuitTendency): all but those asked only in an Amendment Debate.
## There are hundreds of those, and counting them would quietly change what ten organizations like (2026-12-24).
func taste_questions() -> Dictionary:
	if not _taste_questions.is_empty():
		return _taste_questions
	var rooms := floor_votes.values().map(func(bill: Dictionary) -> String: return str(bill.get("amendment_stage", "")))
	for pool: String in questions:
		_taste_questions[pool] = (questions[pool] as Array).filter(func(question: Dictionary) -> bool:
			var asked_in: Variant = question.get("stage_ids")
			return not asked_in is Array or (asked_in as Array).is_empty() \
				or not (asked_in as Array).all(func(stage_id: Variant) -> bool: return rooms.has(str(stage_id))))
	return _taste_questions


## What a level is about: its Floor Vote bill, else its Topic, else {}. The lean pick, the stance and the scoping of lines read this.
func get_level_subject(level_id: String) -> Dictionary:
	var bill := get_floor_vote(level_id)
	return bill if not bill.is_empty() else get_level_topic(level_id)


## A bill or a topic by its ID (BIxx or TPxx).
func get_subject(subject_id: String) -> Dictionary:
	if floor_votes.has(subject_id):
		return floor_votes[subject_id]
	return topics.get(subject_id, {})


## The suit names in suits.json's own order, for Levers.
static func _suit_names(rows: Variant) -> Array[String]:
	var out: Array[String] = []
	if rows is Array:
		for row: Variant in rows:
			if row is Dictionary and not str(row.get("element", "")).is_empty():
				out.append(str(row["element"]))
	return out


## {suit: kin suit} from suits.json; a suit with a blank Kin Suit is left out.
static func _kin_of(rows: Variant) -> Dictionary:
	var out := {}
	if rows is Array:
		for row: Variant in rows:
			if row is Dictionary and row.get("kin_suit") != null and not str(row["kin_suit"]).is_empty():
				out[str(row["element"])] = str(row["kin_suit"])
	return out


## Where art lives and what it is called (data/art.json). ArtLoader reads it.
var art: Dictionary = {}

## What plays when, and who says what. Hand-written; see the file's README.
## Every sound is blank so far, so the game ships silent.
var sounds: Dictionary = {}
var speech: Dictionary = {}
## The background music in play order (data/sounds.json "playlist"): [{"file": "music/y01_....ogg", "title": ...}].
var playlist: Array = []

## Every line the game says to the player, by key, from the workbook's Text
## tab. Flattened to key -> English here so nothing downstream has to know
## the sheet has a Where or a Notes column. Text.gd hands these out.
var strings: Dictionary = {}

## The five spoken lines each card can say when it is played, by card ID,
## from the workbook's Flavor Text tab. Flattened here from the sheet's five
## columns into one list per card, so nothing downstream counts columns.
var card_cues: Dictionary = {}

## What an opponent might say on their turn, from the workbook's Opponent
## Cues tab — raw rows, kept for OpponentCues.gd and the tests; see
## _opponent_cues_by_suit_verb / _opponent_cues_by_opponent_verb below for
## what actually gets looked up.
var opponent_cues: Array:
	get:
		ensure_heavy()
		return _opponent_cues
	set(value):
		ensure_heavy()
		_opponent_cues = value
var _opponent_cues: Array = []

## What the PLAYER says, by suit and what the card did, from the workbook's
## Player Cues tab (2026-10-12) — raw rows; see _player_cue_lines below for
## the lookup. Checked before a card's own Flavor Text lines (CardCues.gd).
var player_cues: Array:
	get:
		ensure_heavy()
		return _player_cues
	set(value):
		ensure_heavy()
		_player_cues = value
var _player_cues: Array = []

## Law Effects (2026-10-12): what a passed or failed bill does, once at the
## vote or after every later level. See StatuteBook.gd.
var law_effects: Array = []

## Patron Bills (2026-10-19): the component library, the patron bills built
## from it, the level templates and the party-values table the lean model
## reads. See ComposedBill.gd, PatronRequests.gd, BillPositions.gd.
var bill_components: Array = []
var patron_bills: Array = []
var bill_level_templates: Array = []
## The named places of each protagonist's district, by type (two offices, slice 5): see PlaceTokens.
var places: Array = []
## The local groups that speak for an organization, by district (2026-12-29): see LocalGroups.
var local_groups: Array = []
var _event_chain_starts: Dictionary = {}
## Capitol venues (P16, 2026-11-23): the places on the map, what you do there, and the daily gossip lines.
var venues: Array = []
var venue_activities: Array = []
var venue_milestones: Array = []
var library_documents: Array = []
## Area Characters (2026-11-25): the open-world people who speak in venues and stand over their backgrounds (VEN##, CA##, CB##, DI##).
var area_characters: Array = []
## How many Area Characters rows the file holds, named or not (placeholders and people without a picture are left out of `area_characters`).
var area_character_rows_total: int = 0
## Venue Choices (2026-11-25): the seats and meals a venue visit starts with.
var venue_choices: Array = []
## Stage Events (2026-11-25): what is on at the Sapporo Stage by date range, and who performs.
var stage_events: Array = []
## The election calendar and the campaign staff pool (P20, 2026-11-26).
var election_cycles: Array = []
## The street campaign (2026-12-26): the rival candidates, the districts' areas and sites, and the hours and weather a street outing meets.
var rivals: Array = []
var drive_areas: Array = []
var drive_sites: Array = []
var times_of_day: Array = []
var weather_seasons: Array = []
var weather_effects: Array = []
## What a line said for a crowd becomes in a small room (the Private Wordings tab; PrivateWording).
var private_wordings: Array = []
var site_kinds: Array = []
var street_questions: Array = []
## Which organizations make each segment and the suit that moves it (P21 phase C).
var segment_map: Array = []

## Party Weekly Targets (2026-11-29): the whip's weekly Directives, one row per party and organization (PartyWeeklyTarget).
var party_weekly_targets: Array = []
## The Rumor! and Scandal! pool (P21 phase D, 2026-11-29): the Accusers, Claims and Outlets tabs.
var accusers: Array = []
var claims: Array = []
var outlets: Array = []
var campaign_staff: Array = []
var venue_lines: Array = []
## The text of rows that ask for place tokens, as loaded, so choosing another protagonist refills them.
var _place_templates: Dictionary = {}
var party_values: Array = []
var visit_questions: Array = []
var visit_answers: Array = []
var trade_questions: Array = []
var lobbyist_lines: Array = []   ## Lobbyist Lines tab: an organization's own Protect and Deal lines (2026-11-03)

## The questions each kind of room can ask, by stage type, from the five
## question tabs. A stage draws from the pool for its type rather than
## naming its own, so a new question is one row in the workbook.
var _taste_questions := {}
var questions: Dictionary:
	get:
		ensure_heavy()
		return _questions
	set(value):
		ensure_heavy()
		_taste_questions = {}
		_questions = value
var _questions: Dictionary = {}

## How standing with the organizations works: where it starts, what it
## is bounded by, and what pleasing one is worth. Hand-written.
var booster_standing: Dictionary = {}

## Where the five parties the player isn't in start and are bounded —
## data/party_standing.json, hand-written like booster_standing.json.
var party_standing: Dictionary = {}

## The IDs of cards that came from playtest_cards.json rather than the
## workbook. They sit in `cards` like any other, and this is only here so
## that a count against a workbook number knows how many are not the
## workbook's to account for.
var playtest_card_ids: Array[String] = []

# --- Lookup tables ---------------------------------------------------------
# Built once at startup so nothing has to search a list at runtime.
var _cards_by_id: Dictionary = {}
var _stages_by_id: Dictionary = {}
var _opponents_by_id: Dictionary = {}
var _cosmetic_packages_by_id: Dictionary = {}
var _segments_by_id: Dictionary = {}
var _modifiers_by_id: Dictionary = {}
var _boosters_by_id: Dictionary = {}
var _shop_by_id: Dictionary = {}
var _visitors_by_id: Dictionary = {}

## visitor_id -> Array of that visitor's own rows in visitor_questions.json.
## Built once here rather than filtered fresh on every draw, the same reason
## _index() exists at all.
var _questions_by_visitor: Dictionary = {}

## "{suit}|{verb}" -> Array[String] of lines, for the general pool every
## opponent with that suit draws from. "{opp_id}|{verb}" -> Array[String],
## for a bespoke row that names one or more Opponent IDs — checked first,
## and never blended with the general pool (OpponentCues.gd).
var _opponent_cues_by_suit_verb: Dictionary = {}
var _opponent_cues_by_opponent_verb: Dictionary = {}
## Personal rows filed by opponent, suit and verb (2026-10-18): lets one
## opponent sound different when they roll their second or third style.
var _opponent_cues_by_opponent_suit_verb: Dictionary = {}
## The same two, for rows that name a Stage ID (2026-10-12): keys carry the
## stage as well, "{stage}|{suit}|{verb}" and "{opp_id}|{stage}|{verb}".
## Checked before the any-stage tables above (OpponentCues.gd).
var _opponent_cues_by_stage_suit_verb: Dictionary = {}
var _opponent_cues_by_opponent_stage_verb: Dictionary = {}
## Player Cues (2026-10-12): "{stage}|{suit}|{verb}" and "{suit}|{verb}" ->
## Array of {"text", "line_id"}. An empty verb means any verb, and an empty
## stage means any stage.
var _player_cue_lines: Dictionary = {}
## Bill-scoped content (2026-10-18): rows whose Bill ID names a bill, kept apart
## from the room-scoped indexes so they can never leak into another level.
var _bill_player_cues: Dictionary = {}      ## "BI|suit|verb|stance" -> lines
var _reply_player_cues: Dictionary = {}     ## "Reply Kind|suit|stance" -> lines
var _room_player_cues: Dictionary = {}      ## "STxx|suit|verb|stance" -> lines (topic rooms only)
var _theme_player_cues: Dictionary = {}     ## "theme|suit|verb" -> [{lines, stages}] (M14, 2026-12-01)
var _player_cue_rows: Dictionary = {}       ## "STxx|suit|verb" -> [{lines, rooms}], one per Player Cues row that names the room
var _player_cue_split: Dictionary = {}      ## "STxx|suit|verb" -> {own, rest}: M13, the rows listing the fewest rooms are the room's own
var _bill_opponent_cues: Dictionary = {}    ## "BI|opp_id or suit|verb" -> lines
var _bill_opponent_cue_stages: Dictionary = {}  ## the same keys -> one list of Stage IDs per line (empty = every room of the bill)
## The same keys -> each line's Side (For / Against / Neutral), in line order
## (2026-11-04, Cameron; MemberStance.gd).
var _bill_opponent_cue_sides: Dictionary = {}
## "suit|verb" -> the shared demanding-ally lines (Side Ally, no Bill ID).
var _ally_opponent_cues: Dictionary = {}
var _questions_by_bill: Dictionary = {}     ## "BI" -> questions
## Stage Questions (2026-10-12): stage_id -> the questions that name it.
var _questions_by_stage: Dictionary = {}
var _sanban_by_name: Dictionary = {}
var _levels_by_id: Dictionary = {}
var _staff_by_id: Dictionary = {}
var _parties_by_name: Dictionary = {}   ## party's own "name" -> its row
var _parties_by_id: Dictionary = {}     ## "PT01" etc -> its row

## Problems found at startup. Errors mean something is genuinely broken;
## warnings mean a known gap that the game can still run around.
var errors: PackedStringArray = []
var warnings: PackedStringArray = []

var _loaded := false

## The four big files (19 of the 25 MB of data: what opponents and the player say, the visitors' questions and the room
## questions) are read on a background thread while the title screen shows, and are only needed once a battle or a visit
## starts. Anything that reads them through the properties above (or an accessor below) waits for them if they are not
## ready yet, so no caller has to know. (Cameron, 2026-12-18: a faster start.)
const HEAVY_FILES := ["opponent_cues", "player_cues", "questions", "visitor_questions"]
var _heavy_ready := true
var _heavy_thread: Thread = null
var _heavy_raw: Dictionary = {}
var _heavy_errors: Array[String] = []


func _ready() -> void:
	load_all(true)


## Loads and checks everything. Safe to call again — it starts from scratch.
func load_all(background: bool = false) -> void:
	# A reload never leaves a half-finished thread behind.
	if _heavy_thread != null:
		_heavy_thread.wait_to_finish()
		_heavy_thread = null
	_heavy_raw = {}
	_heavy_ready = false
	errors.clear()
	warnings.clear()

	for file_name in REQUIRED_FILES:
		if HEAVY_FILES.has(file_name):
			continue
		var content: Variant = _read_json(file_name)
		if content == null:
			continue
		_store_data_file(file_name, content)

	_tidy_loaded_rows()

	_apply_default_consumable_cap()
	balance_base = balance.duplicate(true)
	shop_base = shop.duplicate(true)

	_fill_name_tokens()
	_fill_place_tokens()
	_build_lookups()
	_loaded = true

	if background:
		_heavy_thread = Thread.new()
		_heavy_thread.start(_heavy_worker)
		set_process(true)
	else:
		_heavy_raw = _read_heavy_files(_heavy_errors)
		_finish_heavy()


## Puts one file's content where the game reads it from: the core rules, levels, events, staff and parties here,
## and the rest in the function below.
func _store_data_file(file_name: String, content: Variant) -> void:
	match file_name:
		"cards":
			var rows: Array = content if content is Array else []
			one_use_cards = rows.filter(BattleEngine.is_one_use)
			party_cards = rows.filter(func(card: Dictionary) -> bool: return card.get("party") != null and not BattleEngine.is_one_use(card))
			cards = rows.filter(func(card: Dictionary) -> bool: return card.get("party") == null and not BattleEngine.is_one_use(card))
		"stages": stages = content
		"suits":
			suits = content
			Levers.suit_names = _suit_names(content)
			Levers.kin_of = _kin_of(content)
		"segments": segments = content
		"modifiers": modifiers = content
		"boosters": boosters = content
		"opponents": opponents = content
		"sanban": sanban = content
		"affinity": affinity = content
		"art": art = content if content is Dictionary else {}
		"staff":
			staff = content
			var roles := Ledger.staff_roles(staff)
			Levers.unlock_role = roles[0] if not roles.is_empty() else ""
		"balance":
			balance = content
			Levers.balance = content if content is Dictionary else {}
		"rules": rules = _flatten_rules(content)
		"playtest_level": playtest_level = content
		# 2026-09-22: the workbook's Levels tab exports straight to
		# levels.json now, as a plain 30-row array — not wrapped the way
		# the old hand-written file was, so this is a direct assignment
		# rather than a _list_under() unwrap.
		"levels": levels = content if content is Array else []
		"level_opponent_overrides":
			level_opponent_overrides = _list_under(content, file_name, "overrides")
		"level_visitor_overrides":
			level_visitor_overrides = _list_under(content, file_name, "overrides")
		"player": _load_protagonists(content)
		"office_notices": office_notices = content if content is Array else []
		"office_ticker": office_ticker = content if content is Array else []
		"level_intros": level_intros = content if content is Array else []
		"level_intro_thoughts": level_intro_thoughts = content if content is Array else []
		"party_stakeholders": party_stakeholders = content if content is Array else []
		"standing_links": standing_links = content if content is Array else []
		"how_to_play": how_to_play = content if content is Array else []
		"transition_cast": transition_cast = content if content is Array else []
		"topics": topics = _index_topics(content)
		"transition_backgrounds": transition_backgrounds = content if content is Array else []
		"transition_dialogue": transition_dialogue = content if content is Array else []
		"vote_influence_triggers": vote_influence_triggers = content if content is Array else []
		"awareness_effects": awareness_effects = content if content is Array else []
		"events": events = content if content is Array else []
		"decision_scenes": decision_scenes = content if content is Array else []
		"event_choices": event_choices = content if content is Array else []
		"hosted_events": hosted_events = content if content is Array else []
		"event_options": event_options = content if content is Array else []
		"organization_tastes": organization_tastes = content if content is Array else []
		"reaction_lines": reaction_lines = content if content is Array else []
		"vote_influence_cues": vote_influence_cues = content if content is Array else []
		"cosmetic_packages": cosmetic_packages = content if content is Array else []
		"ui_styles": ui_styles = content if content is Array else []
		"move_flashes": move_flashes = content if content is Array else []
		"staff_tasks": staff_tasks = content if content is Array else []
		"staff_roles": staff_roles = content if content is Array else []
		"staff_task_families": staff_task_families = content if content is Array else []
		"staff_task_ramp": staff_task_ramp = content if content is Array else []
		"staff_task_drivers": staff_task_drivers = content if content is Array else []
		"parties": parties = content if content is Array else []
		"floor_votes": floor_votes = content if content is Dictionary else {}
		_: _store_bills_places_or_shop_file(file_name, content)


## The second half of _store_data_file: wording, bills and laws, visits and trades, places, sounds, standing and the shop.
func _store_bills_places_or_shop_file(file_name: String, content: Variant) -> void:
	match file_name:
		"strings": strings = _strings_by_key(content)
		"card_cues": card_cues = _cues_by_card(content)
		"law_effects": law_effects = content if content is Array else []
		"bill_components": bill_components = content if content is Array else []
		"patron_bills": patron_bills = content if content is Array else []
		"bill_level_templates": bill_level_templates = content if content is Array else []
		"party_values": party_values = content if content is Array else []
		"visit_questions": visit_questions = content if content is Array else []
		"visit_answers": visit_answers = content if content is Array else []
		"trade_questions": trade_questions = content if content is Array else []
		"lobbyist_lines": lobbyist_lines = content if content is Array else []
		"places": places = content if content is Array else []
		"local_groups": local_groups = content if content is Array else []
		"regions":
			regions = content if content is Array else []
			Offices.abroad.assign(regions.map(func(row: Dictionary) -> String: return str(row.get("zone", ""))))
		"bars": bars = content if content is Array else []
		"region_bars": region_bars = content if content is Array else []
		"bar_bands": bar_bands = content if content is Array else []
		"bar_goals": bar_goals = content if content is Array else []
		"bar_extremes": bar_extremes = content if content is Array else []
		"bar_moments": bar_moments = content if content is Array else []
		"venues": venues = content if content is Array else []
		"venue_activities": venue_activities = content if content is Array else []
		"venue_milestones": venue_milestones = content if content is Array else []
		"library_documents": library_documents = content if content is Array else []
		"area_characters":
			# A row with no Name yet is a placeholder waiting for its character: hidden from the game until named.
			area_characters = []
			for person: Variant in (content if content is Array else []):
				if person is Dictionary and person.get("name") != null and str((person as Dictionary)["name"]) != "":
					area_characters.append(person)
			area_character_rows_total = (content as Array).size() if content is Array else 0
		"venue_choices": venue_choices = content if content is Array else []
		"stage_events": stage_events = content if content is Array else []
		"election_cycles": election_cycles = content if content is Array else []
		"rivals": rivals = content if content is Array else []
		"drive_areas": drive_areas = content if content is Array else []
		"drive_sites": drive_sites = content if content is Array else []
		"times_of_day": times_of_day = content if content is Array else []
		"weather_seasons": weather_seasons = content if content is Array else []
		"weather_effects": weather_effects = content if content is Array else []
		"private_wordings": private_wordings = content if content is Array else []
		"site_kinds": site_kinds = content if content is Array else []
		"street_questions": street_questions = content if content is Array else []
		"segment_map": segment_map = content if content is Array else []
		"party_weekly_targets": party_weekly_targets = content if content is Array else []
		"accusers": accusers = content if content is Array else []
		"claims": claims = content if content is Array else []
		"outlets": outlets = content if content is Array else []
		"campaign_staff": campaign_staff = content if content is Array else []
		"venue_lines": venue_lines = content if content is Array else []
		"sounds":
			sounds = _map_under(content, file_name, "sounds")
			speech = _map_under(content, file_name, "speech")
			var listed: Variant = (content as Dictionary).get("playlist", []) if content is Dictionary else []
			playlist = listed if listed is Array else []
		"booster_standing": booster_standing = content
		"party_standing": party_standing = content if content is Dictionary else {}
		"shop": shop = content
		"visitors": visitors = content
		# Cards that exist for the playtest but are not in the workbook
		# yet. Appended rather than kept apart, so everything downstream —
		# the card table, the starter deck, every lookup — treats them as
		# ordinary cards without knowing where they came from. This runs
		# after "cards" because REQUIRED_FILES is in alphabetical order,
		# and "cards" is reassigned on every load, so reloading cannot
		# stack them up twice.
		"playtest_cards": _add_playtest_cards(_list_under(content, file_name, "cards"))


## Tidies rows that need every file in place first: blank Stage cells, and people whose picture is not there yet.
func _tidy_loaded_rows() -> void:
	# The <null> trap again (BarModel.for_stage()'s own comment): a blank
	# Stage column exports as JSON null, not [] — real now for the four
	# opponents who share a name with a protagonist (2026-09-26, Cameron:
	# blanked on purpose so the dynamic pick never reaches them — see
	# eligible_opponents()). Normalized once here rather than at every one
	# of the dozen-plus places an opponent's own "stages" gets read.
	for opponent: Dictionary in opponents:
		if not (opponent.get("stages") is Array):
			opponent["stages"] = []

	# An Area Characters person with no picture yet stays hidden until the picture arrives (Cameron, 2026-12-13).
	area_characters = area_characters.filter(func(person: Variant) -> bool:
		return ArtLoader.exists(ArtLoader.character_path(str((person as Dictionary).get("character_id", "")))))


func is_loaded() -> bool:
	return _loaded


## True once the four big files are read and indexed (the title screen does not need them).
func is_heavy_ready() -> bool:
	return _heavy_ready


## Waits for the four big files if they are not ready: the thread is joined and the indexes built. Cheap when ready.
func ensure_heavy() -> void:
	if _heavy_ready:
		return
	if _heavy_thread != null:
		_heavy_thread.wait_to_finish()
		_heavy_thread = null
	if _heavy_raw.is_empty():
		_heavy_raw = _read_heavy_files(_heavy_errors)
	_finish_heavy()


## Never leave the reader thread running when the game closes.
func _exit_tree() -> void:
	if _heavy_thread != null:
		_heavy_thread.wait_to_finish()
		_heavy_thread = null


func _process(_delta: float) -> void:
	# While the title shows, finish the job as soon as the thread has read the files (indexing is the only work left).
	if _heavy_thread != null and not _heavy_thread.is_alive():
		ensure_heavy()
	if _heavy_ready:
		set_process(false)


func _heavy_worker() -> void:
	_heavy_raw = _read_heavy_files(_heavy_errors)


## Reads and parses the four big files. Touches nothing shared except the arrays it is given and is safe on a thread.
func _read_heavy_files(problems: Array[String]) -> Dictionary:
	var out := {}
	for file_name: String in HEAVY_FILES:
		var path := DATA_PATH + file_name + ".json"
		if not FileAccess.file_exists(path):
			problems.append("%s.json is missing. Run: python3 tools/export_data.py" % file_name)
			continue
		var json := JSON.new()
		if json.parse(FileAccess.get_file_as_string(path)) != OK:
			problems.append("%s.json is not valid JSON: line %d, %s" % [file_name, json.get_error_line(), json.get_error_message()])
			continue
		out[file_name] = json.data
	return out


## Puts the four files in place, builds what is looked up from them, and runs the checks (developers only report them).
func _finish_heavy() -> void:
	_heavy_ready = true
	errors.append_array(_heavy_errors)
	_heavy_errors.clear()
	var raw := _heavy_raw
	_heavy_raw = {}
	_opponent_cues = raw.get("opponent_cues", []) if raw.get("opponent_cues") is Array else []
	_player_cues = raw.get("player_cues", []) if raw.get("player_cues") is Array else []
	_questions = raw.get("questions", {}) if raw.get("questions") is Dictionary else {}
	_visitor_questions = raw.get("visitor_questions", []) if raw.get("visitor_questions") is Array else []
	_build_heavy_lookups()
	_validate()
	# The report is for developers; a release build stays quiet (audit C-11).
	if OS.is_debug_build():
		print_report()


## Substitutes {party} in stage names with the player's actual party.
##
## The caucus is the player's OWN party's caucus, so its name has to follow
## whoever the protagonist turns out to be — and CLAUDE.md still lists the
## protagonist's party as an open decision. Writing a party name into
## playtest_level.json would quietly settle it.
##
## Resolved here, once, at load: everything downstream — the rules engine,
## every screen, the web build — then sees an ordinary name and no consumer
## has to know tokens exist. This is the same cross-file resolution DataDB
## already does elsewhere, not presentation.
## Fills the place tokens ("{place:harbor}", "{office_city}") in the text of events and their choices with the
## protagonist's own names (two offices, slice 5). The unfilled text is kept, like _fill_name_tokens(), so choosing a
## different protagonist refills it. The local groups ("{group:BO06}", 2026-12-29) are filled in the same pass.
func _fill_place_tokens() -> void:
	var names := PlaceTokens.names_by_type(places, str(player.get("player_id", "")))
	var town := str(player.get("district_office", ""))
	var org_names := {}
	for booster: Dictionary in boosters:
		org_names[str(booster.get("booster_id", ""))] = str(booster.get("name_en", ""))
	_event_chain_starts = LocalGroups.chain_starts(event_choices)
	for entry: Array in [[events, "event_id", ["title", "flavor"]],
			[event_choices, "event_id", ["choice_text", "result_text", "promise_kept_text"]],
			[levels, "level_id", ["purpose"]], [claims, "claim_id", ["story"]]]:
		var rows: Array = entry[0]
		for index in rows.size():
			var row: Dictionary = rows[index]
			for field: String in entry[2]:
				var key := "%s|%d|%s" % [entry[1], index, field]
				if not _place_templates.has(key):
					var raw: Variant = row.get(field)
					if raw is String and ((raw as String).contains("{place:") or (raw as String).contains(PlaceTokens.OFFICE_CITY) or (raw as String).contains(LocalGroups.OPENS)):
						_place_templates[key] = raw
					else:
						continue
				var id := str(row.get(entry[1], ""))
				var first := str(_event_chain_starts.get(id, id))   # a follow-up names the same place and group as the event before it
				row[field] = LocalGroups.fill(PlaceTokens.fill(str(_place_templates[key]), names, town, first), local_groups, org_names,
					str(player.get("player_id", "")), first)
	_fill_arena_names(names, town)


## The local group that speaks for `org_id` in this event's own words, or "" when its words name none.
func event_group(event_id: String, org_id: String) -> String:
	for index in events.size():
		if str((events[index] as Dictionary).get("event_id", "")) == event_id:
			for field: String in ["title", "flavor"]:
				if str(_place_templates.get("event_id|%d|%s" % [index, field], "")).contains("%s%s}" % [LocalGroups.OPENS, org_id]):
					return LocalGroups.pick(local_groups, org_id, str(player.get("player_id", "")), str(_event_chain_starts.get(event_id, event_id)))
	return ""


## An arena's name may end with a place in the player's own district ("Town Hall on Harbor Dredging, Port of Wakkanai"; 2026-12-27, Cameron).
func _fill_arena_names(names: Dictionary, town: String) -> void:
	var titles := PlaceTokens.title_names(names)
	for stage: Dictionary in stages:
		var id := str(stage.get("stage_id", ""))
		if not _place_templates.has(id) and str(stage.get("name_en", "")).contains("{place:"):
			_place_templates[id] = str(stage["name_en"])
		if _place_templates.has(id):
			stage["name_en"] = PlaceTokens.fill(str(_place_templates[id]), titles, town, id)


## The place types this protagonist's district has (the Places tab), for Needs Place.
func place_types_for(player_id: String) -> Array:
	return PlaceTokens.names_by_type(places, player_id).keys()


func _fill_name_tokens() -> void:
	var party := str(player.get("party", "")).strip_edges()

	for stage: Variant in playtest_level.get("stages", []):
		if typeof(stage) != TYPE_DICTIONARY:
			continue
		# The unfilled name is kept, so choosing a different protagonist
		# refills it with the new party instead of finding the token gone.
		if not stage.has("_name_template"):
			stage["_name_template"] = str(stage.get("name_en", ""))
		var name_en := str(stage["_name_template"])
		if not name_en.contains("{party}"):
			continue
		if party.is_empty():
			# No party settled yet. "Party Caucus" reads worse than plain
			# "Caucus", so the token takes its trailing space with it.
			stage["name_en"] = (name_en.replace("{party} ", "")
				.replace("{party}", "").strip_edges())
		else:
			stage["name_en"] = name_en.replace("{party}", party)


# ---------------------------------------------------------------------------
# The protagonist
# ---------------------------------------------------------------------------

func _load_protagonists(content: Variant) -> void:
	protagonists = _list_under(content, "player", "protagonists")
	var default_id := ""
	if content is Dictionary:
		default_id = str((content as Dictionary).get("default_protagonist", ""))
	player = get_protagonist(default_id)
	if player.is_empty() and not protagonists.is_empty():
		player = protagonists[0]


## One protagonist by ID, or an empty dictionary.
func get_protagonist(player_id: String) -> Dictionary:
	for entry: Variant in protagonists:
		if entry is Dictionary and str((entry as Dictionary).get("player_id", "")) == player_id:
			return entry
	return {}


## Makes `player_id` the protagonist in play. False, and nothing changes,
## when there is no such protagonist.
func use_protagonist(player_id: String) -> bool:
	var chosen := get_protagonist(player_id)
	if chosen.is_empty():
		return false
	player = chosen
	_fill_name_tokens()
	_fill_place_tokens()
	# The button outlines wear the protagonist's party colour (Layout loads
	# after this autoload, so it may not exist yet at boot).
	var layout := get_node_or_null("/root/Layout")
	if layout != null and layout.has_method("refresh_outline_colour"):
		layout.refresh_outline_colour()
	return true


# ---------------------------------------------------------------------------
# Reading files
# ---------------------------------------------------------------------------

func _read_json(file_name: String) -> Variant:
	var path := DATA_PATH + file_name + ".json"
	if not FileAccess.file_exists(path):
		errors.append("%s.json is missing. Run: python3 tools/export_data.py" % file_name)
		return null

	var text := FileAccess.get_file_as_string(path)
	var json := JSON.new()
	var parse_result := json.parse(text)
	if parse_result != OK:
		errors.append("%s.json is not valid JSON: line %d, %s"
			% [file_name, json.get_error_line(), json.get_error_message()])
		return null

	return json.data


## Folds the hand-written playtest cards in with the workbook's.
##
## A card here that uses an ID the workbook already has would shadow it, so
## that is refused rather than quietly replacing a real card.
func _add_playtest_cards(extras: Array) -> void:
	playtest_card_ids.clear()

	for card: Dictionary in extras:
		var card_id := str(card.get("card_id", ""))
		if card_id.is_empty():
			errors.append("a card in playtest_cards.json has no card_id")
			continue

		var clash := false
		for existing: Dictionary in cards:
			if str(existing.get("card_id", "")) == card_id:
				clash = true
				break
		if clash:
			errors.append(("playtest_cards.json has a card called '%s', but the "
				+ "workbook already has one. Give it a different ID.") % card_id)
			continue

		cards.append(card)
		playtest_card_ids.append(card_id)


## Pulls a list out of a hand-written file that wraps it in an object.
##
## The hand-written files carry a "_README" beside their content, so their
## top level is an object rather than the bare array the exporter writes.
## This reaches in for the list and returns an empty one rather than failing
## if the file has been edited into a shape it did not expect.
##
## `file_name` is passed in rather than assumed from `key`: the two are
## usually different, and building the message out of the key sent the reader
## to a file that was not the broken one. `playtest_cards.json` reported its
## problems against `cards.json` — a real file, and an innocent one.
func _list_under(content: Variant, file_name: String, key: String) -> Array:
	if not (content is Dictionary):
		errors.append("%s.json should be an object with a '%s' list in it."
			% [file_name, key])
		return []
	var found: Variant = (content as Dictionary).get(key)
	if not (found is Array):
		errors.append("%s.json has no '%s' list in it." % [file_name, key])
		return []
	return found


## The same, for a file whose payload is an object rather than a list.
func _map_under(content: Variant, file_name: String, key: String) -> Dictionary:
	if not (content is Dictionary):
		errors.append("%s.json should be an object with a '%s' map in it."
			% [file_name, key])
		return {}
	var found: Variant = (content as Dictionary).get(key)
	if not (found is Dictionary):
		errors.append("%s.json has no '%s' map in it." % [file_name, key])
		return {}
	return found


## The Flavor Text tab's five cue columns, folded into one list per card.
##
## A card with no cues written yet comes back as an empty list rather than
## five blanks, so "has this card anything to say" is one is_empty() call.
func _cues_by_card(rows: Variant) -> Dictionary:
	var by_card := {}
	if not (rows is Array):
		return by_card
	for row: Variant in rows:
		if not (row is Dictionary):
			continue
		var card_id := str(row.get("card_id", "")).strip_edges()
		if card_id.is_empty():
			continue
		by_card[card_id] = _cue_lines(row)
	return by_card


## The five "Cue N" columns Flavor Text and Opponent Cues both use, flattened
## into one list — blank cells dropped, so a row with fewer than five lines
## written still works.
func _cue_lines(row: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	for index in range(1, 6):
		# A blank cell is JSON null, and str(null) is "<null>" — skip it
		# explicitly so a row with fewer than five lines never speaks "<null>".
		var raw: Variant = row.get("cue_%d" % index)
		var line := "" if raw == null else str(raw).strip_edges()
		if not line.is_empty():
			lines.append(line)
	return lines



## Each non-blank line's Side, in the same order as _cue_lines() (blank or
## missing = Neutral).
func _cue_line_sides(row: Dictionary) -> Array[String]:
	var sides: Array[String] = []
	for index in range(1, 6):
		var raw: Variant = row.get("cue_%d" % index)
		if raw == null or str(raw).strip_edges().is_empty():
			continue
		var side: Variant = row.get("cue_%d_side" % index)
		var text := "" if side == null else str(side).strip_edges()
		sides.append(text if text in MemberStance.SIDES else MemberStance.NEUTRAL)
	return sides


## Turns the Text tab's rows into a plain key -> English lookup.
##
## The sheet carries Where, Placeholders and Notes columns so that Cameron can
## find and understand a line; none of that reaches the game, so it is dropped
## here rather than everywhere downstream.
func _strings_by_key(content: Variant) -> Dictionary:
	var table := {}
	if not (content is Array):
		errors.append("strings.json should be a list of lines from the Text tab.")
		return table
	for row: Variant in content:
		if not (row is Dictionary):
			continue
		var key := str((row as Dictionary).get("key", "")).strip_edges()
		if key.is_empty():
			continue
		table[key] = str((row as Dictionary).get("english", ""))
	return table


## rules.json keeps each switch alongside notes explaining the options.
## The game only needs the chosen value, so pull that out and drop the prose.
func _flatten_rules(raw: Variant) -> Dictionary:
	var flat := {}
	if raw is Dictionary:
		for key: String in (raw as Dictionary).keys():
			if key.begins_with("_"):
				continue   # "_README" and friends are documentation
			var entry: Variant = raw[key]
			flat[key] = entry["value"] if entry is Dictionary and entry.has("value") else entry
	return flat


func _build_lookups() -> void:
	_cards_by_id = _index(cards + one_use_cards + party_cards, "card_id")
	_cosmetic_packages_by_id = _index(cosmetic_packages, "package_id")
	_stages_by_id = _index(stages, "stage_id")
	_opponents_by_id = _index(opponents, "opp_id")
	_segments_by_id = _index(segments, "segment_id")
	_modifiers_by_id = _index(modifiers, "mod_id")
	_boosters_by_id = _index(boosters, "booster_id")
	_shop_by_id = _index(shop, "item_id")
	_visitors_by_id = _index(visitors, "visitor_id")

	if _heavy_ready:
		_build_heavy_lookups()
	_build_light_lookups()


## What is looked up from the four big files (visitor questions, both sets of cues, the room questions).
func _build_heavy_lookups() -> void:
	_questions_by_visitor.clear()
	for question: Dictionary in _visitor_questions:
		# "VI01; VI02" — one question shared by several visitors — is already
		# a list by the time it gets here (tools/export_data.py's "id_list"),
		# so it is registered under every one of them.
		for vid: String in (question.get("visitor_ids", []) as Array):
			if not _questions_by_visitor.has(vid):
				_questions_by_visitor[vid] = []
			(_questions_by_visitor[vid] as Array).append(question)

	_index_opponent_cues()
	_index_player_cues()
	_index_stage_questions()


func _build_light_lookups() -> void:
	_sanban_by_name = _index(sanban, "name_en")
	_levels_by_id = _index(levels, "level_id")
	_staff_by_id = _index(staff, "staff_id")
	_parties_by_name = _index(parties, "name")
	_parties_by_id = _index(parties, "party_id")


func _index(records: Array, key: String) -> Dictionary:
	var table := {}
	for record: Dictionary in records:
		var id_value: Variant = record.get(key)
		if id_value != null:
			table[id_value] = record
	return table


# ---------------------------------------------------------------------------
# Getters
# ---------------------------------------------------------------------------
# Each returns an empty dictionary rather than crashing when an ID is unknown,
# and says so in the console. A missing card should never take the game down
# mid-battle.

func get_card(card_id: String) -> Dictionary:
	return _lookup(_cards_by_id, card_id, "card")


func get_cosmetic_package(package_id: String) -> Dictionary:
	return _lookup(_cosmetic_packages_by_id, package_id, "cosmetic package")


## The stage whose picture `stage_id` borrows when it has none of its own
## (Stages tab, Background ID); "" when it names none. Never warns.
func stage_background_id(stage_id: String) -> String:
	var row: Variant = _stages_by_id.get(stage_id)
	if not (row is Dictionary):
		return ""
	var value: Variant = (row as Dictionary).get("background_id")
	return "" if value == null else str(value).strip_edges()


func get_stage(stage_id: String) -> Dictionary:
	return _lookup(_stages_by_id, stage_id, "stage")


## An opponent, with their intent pattern built from the workbook's own
## intent_attack_range / intent_gain_range / intent_block_range columns.
##
## 2026-09-22 workbook: those three columns replace the old single
## "intent_pattern" JSON blob (and the hand-written bridge that used to fill
## it in before the workbook had one). Each is either null — this opponent
## never uses that move — or {"min": x, "max": y}, in the fixed order attack,
## gain, block. IntentRunner.gd's pattern shape is a list of
## [verb, low, high] moves, so this is a straight translation, not a design
## choice: which three verbs exist and what order they cycle in is
## CLAUDE.md §7.6's, unchanged since M1.
##
## The row's own "intent_pattern" wins if a row somehow has one (a hand-built
## fixture in the old shape, say), so nothing here fights real data.
func get_opponent(opp_id: String) -> Dictionary:
	if _runtime_opponents.has(opp_id):
		return _runtime_opponents[opp_id]
	var opponent := _lookup(_opponents_by_id, opp_id, "opponent")
	if opponent.is_empty() or opponent.get("intent_pattern") != null:
		return opponent

	var pattern := _intent_pattern_from_ranges(opponent)
	if pattern.is_empty():
		return opponent

	# Copied rather than written into: _opponents_by_id holds the loaded
	# data, and a caller that edits what it is given must not change it for
	# everyone else.
	var filled := opponent.duplicate(true)
	filled["intent_pattern"] = pattern
	return filled


## The [verb, low, high] pattern IntentRunner.gd wants, built from one
## opponent row's three intent_*_range columns. A verb whose range is null —
## the hard sentinel for "this opponent never does this" — is left out of the
## pattern entirely, rather than turned into a [verb, 0, 0] move: the zero
## rule in IntentRunner.gd already treats a move worth zero as skipped, but a
## real range that happens to roll 0-0 is a different fact than "never rolls
## this at all", and collapsing them would hide the difference in a report.
func _intent_pattern_from_ranges(opponent: Dictionary) -> Array:
	var pattern: Array = []
	for pair: Array in [
		["attack", "intent_attack_range"], ["gain", "intent_gain_range"],
		["block", "intent_block_range"],
	]:
		var range_value: Variant = opponent.get(pair[1])
		if range_value is Dictionary and (range_value as Dictionary).has("min"):
			pattern.append([pair[0], int(range_value["min"]), int(range_value["max"])])
	return pattern


## Every opponent eligible for a stage — every row whose own "stages" list
## names this STxx. Used by BattleSetup to pick who a level's stage fights —
## a committee stage among them, drawing several from this same pool — kept
## here too since DataDB is where opponents.json itself lives and this is a
## pure lookup over it.
func get_opponents_for_stage(stage_id: String) -> Array:
	var found: Array = []
	for opponent: Dictionary in opponents:
		if (opponent.get("stages", []) as Array).has(stage_id):
			found.append(opponent)
	return found


## A level row from levels.json, by its LV-number ID.
func get_level(level_id: String) -> Dictionary:
	if _runtime_levels.has(level_id):
		return _runtime_levels[level_id]
	return _lookup(_levels_by_id, level_id, "level")


# ---------------------------------------------------------------------------
# Runtime bills and levels (Patron Bills step 3, 2026-10-19)
# ---------------------------------------------------------------------------
# A patron bill is composed from components when the player accepts it, so
# neither the bill nor its level exists in the workbook. They are registered
# here for the run: the bill in floor_votes (so every bill lookup finds it),
# the level apart from levels.json (so it never shows in the Levels list), and
# the bill's components remembered so content written about a component is
# found by the bill's own id.
var _runtime_levels: Dictionary = {}
var _runtime_components: Dictionary = {}    ## bill_id -> Array of component ids


func register_runtime_bill(bill: Dictionary, component_ids: Array) -> void:
	var bill_id := str(bill.get("bill_id", ""))
	if bill_id.is_empty():
		return
	floor_votes[bill_id] = bill
	_runtime_components[bill_id] = component_ids.duplicate()


# ---------------------------------------------------------------------------
# The Assembly's seats (test version, 2026-12-27, Cameron)
# ---------------------------------------------------------------------------
# The seats and votes as the workbook types them, kept the first time a run changes them so that every change starts from them.
var _typed_seats: Dictionary = {}        ## party_id -> seats
var _typed_positions: Dictionary = {}    ## bill_id -> its positions


## Seats the Assembly: `changed` ({party_id: seats}) replaces those parties' typed seats, and every workbook bill's votes follow
## (SeatChange). {} puts back what the workbook types. Bills composed during the run read the parties' seats when they are made.
## False, with the typed seats in place, when `changed` is no Assembly (its total is not the House's, or it names a party nobody knows).
func seat_the_assembly(changed: Dictionary) -> bool:
	if _typed_seats.is_empty():
		if changed.is_empty():
			return true   # nothing was ever changed
		for party: Dictionary in parties:
			_typed_seats[str(party.get("party_id", ""))] = SafeNum.to_int(party.get("seats"))
		for bill_id: String in floor_votes:
			if not _runtime_components.has(bill_id):
				_typed_positions[bill_id] = (floor_votes[bill_id] as Dictionary).get("positions", [])
	var seats := SeatChange.assembly(_typed_seats, changed)
	var real := not seats.is_empty()
	if not real:
		seats = _typed_seats
	for party: Dictionary in parties:
		party["seats"] = int(seats[str(party.get("party_id", ""))])
	for bill_id: String in _typed_positions:
		floor_votes[bill_id]["positions"] = SeatChange.positions(_typed_positions[bill_id], seats)
	return real


## Somebody who is not in the Opponents tab but sits across the table for one level (a rival candidate in the campaign's debate).
var _runtime_opponents: Dictionary = {}


func register_runtime_opponent(row: Dictionary) -> void:
	_runtime_opponents[str(row["opp_id"])] = row


func register_runtime_level(level: Dictionary) -> void:
	var level_id := str(level.get("level_id", ""))
	if not level_id.is_empty():
		_runtime_levels[level_id] = level


## Forgets every runtime bill and level (a new run, or a test's cleanup).
func clear_runtime() -> void:
	for bill_id: String in _runtime_components.keys():
		floor_votes.erase(bill_id)
	_runtime_components.clear()
	_runtime_opponents.clear()
	_runtime_levels.clear()


func is_runtime_level(level_id: String) -> bool:
	return _runtime_levels.has(level_id)


## The component ids a runtime bill was composed from ([] for an ordinary bill).
func component_ids_of(bill_id: String) -> Array:
	return (_runtime_components.get(bill_id, []) as Array).duplicate()


## Every key content about a bill may be filed under: the bill's own id, then
## (for a composed bill) each of its components'.
func content_keys(bill_id: String) -> Array:
	return [bill_id] + component_ids_of(bill_id)


## A row's scope ids: the Bill IDs and Component IDs it names (either may be
## blank, which exports as JSON null).
static func scope_ids(row: Dictionary) -> Array:
	var out: Array = []
	for column: String in ["bill_ids", "component_ids"]:
		var raw: Variant = row.get(column)
		if raw is Array:
			out.append_array(raw)
	return out


## A party row from parties.json, by its own free-text "Party Name" — the
## same string opponents.json/player.json already carry in their own
## "party" column, so a caller never has to know PT01-06 exist.
func get_party(party_name: String) -> Dictionary:
	return _lookup(_parties_by_name, party_name, "party")


## A party row from parties.json, by its PT-number ID rather than its name —
## what a Floor Vote's own "Party ID" positions carry.
func get_party_by_id(party_id: String) -> Dictionary:
	return _lookup(_parties_by_id, party_id, "party")


## This level's Floor Vote bill (ST23), or {} when it has none — most levels
## don't. { "bill_id", "level_id", "bill_name", "bill_description",
## "favorability_delta_supportive/opposed/neutral", "positions": [...] }.
## Looked up by level_id, not bill_id — see get_bill() for the other
## direction. A level names its own bill directly in its own stage sequence
## (a "BIxx" value where another slot would hold an "STxx" — the workbook's
## Levels tab, 2026-09-27 pull), so this scans that level's own row rather
## than following a link stored on the bill; floor_votes carries no
## level_id at all any more.
func get_floor_vote(level_id: String) -> Dictionary:
	var level := get_level(level_id)
	for slot in range(1, 11):
		var raw: Variant = level.get("stage_%d" % slot)
		if raw == null:
			continue
		var value := str(raw).strip_edges()
		if floor_votes.has(value):
			return floor_votes[value]
	return {}


## A bill by its own ID (BIxx), rather than by which level plays it.
func get_bill(bill_id: String) -> Dictionary:
	return _lookup(floor_votes, bill_id, "Floor Vote bill")


func get_staff(staff_id: String) -> Dictionary:
	return _lookup(_staff_by_id, staff_id, "staff candidate")


## The role that holds a job in the Staff Roles tab: JOB_BRIEFS (the vote and visit briefings) or JOB_BLUNDERS (cancels a Blunder!). "" when no
## role holds it. Nothing in the code names a role.
const JOB_BRIEFS := "briefs"
const JOB_BLUNDERS := "handles_blunders"


func staff_role_for(job: String) -> String:
	for row: Dictionary in staff_roles:
		if str(row.get(job, "")) == "Y":
			return str(row.get("role", ""))
	return ""


## What a role says when the player is moved ("" when the tab gives it no line).
func staff_role_moved_line(role: String) -> String:
	for row: Dictionary in staff_roles:
		if str(row.get("role", "")) == role:
			return str(row.get("moved_line", "")) if row.get("moved_line") != null else ""
	return ""


## Every candidate for one Staff role ("Policy Research Assistant", "Media
## Spokesperson", "District Representative"), in staff.json's own order
## (SF01-07, SF08-14, SF15-21) — that order is Cameron's own workbook layout,
## not something this file decides.
func get_staff_by_role(role: String) -> Array:
	return staff.filter(func(member: Dictionary) -> bool: return member.get("role") == role)


func get_segment(segment_id: String) -> Dictionary:
	return _lookup(_segments_by_id, segment_id, "segment")


func get_modifier(mod_id: String) -> Dictionary:
	return _lookup(_modifiers_by_id, mod_id, "modifier")


func get_booster(booster_id: String) -> Dictionary:
	return _lookup(_boosters_by_id, booster_id, "booster")


## Every booster of one tier ("Party"/"Constituency"/"National"), read live —
## a booster added to the workbook later joins this with no other edit.
## Used both for a "TIER:X" reward target (a random pick from the tier) and
## for the player-choice picker (Items.is_player_choice()), which offers
## every one of them.
func boosters_for_tier(tier: String) -> Array:
	# "All" is every organisation whatever its tier — the pool the snub items
	# (Attacking Op-Ed, Leak a Memo) let the player aim at.
	if tier == RewardTargets.TIER_ALL:
		return boosters.duplicate()
	return boosters.filter(func(b: Dictionary) -> bool: return str(b.get("tier", "")) == tier)


## The real options a Player Choice item's picker offers — every booster in
## Items.choice_pool_spec(item)'s pool or tier, as full records (names,
## current everything). Empty when the item has nothing to choose from.
func choice_options(item: Dictionary) -> Array:
	var spec: Variant = Items.choice_pool_spec(item)
	if spec is String and RewardTargets.is_booster_tier(str(spec)):
		return boosters_for_tier(str(spec).substr(RewardTargets.TIER_PREFIX.length()))
	if spec is Array:
		var found: Array = []
		for target_id: Variant in spec:
			var booster := get_booster(str(target_id))
			if not booster.is_empty():
				found.append(booster)
		return found
	return []


func get_shop_item(item_id: String) -> Dictionary:
	return _lookup(_shop_by_id, item_id, "shop item")


## Pulls the real record a reward/penalty target ID names — a
## "target_delta_list" entry (RewardTargets.gd's classification plus the
## actual DataDB row), e.g. from a Visitor's Reward/Penalty column:
## { "target": "SH04", "delta": null } in, { "kind": "shop_item", "id":
## "SH04", "delta": null, "record": {...the real SH04 row...} } out.
##
## An unknown prefix or a target that doesn't actually exist both come back
## with an empty "record" and a warning — same "readable problem, not a
## crash" contract as every other DataDB lookup — rather than the caller
## having to know three different getters and three different empty shapes.
func resolve_reward_target(entry: Dictionary) -> Dictionary:
	var target_id := str(entry.get("target", ""))
	var kind := RewardTargets.kind_of(target_id)
	var record: Dictionary
	match kind:
		RewardTargets.BOOSTER:
			record = get_booster(target_id)
		RewardTargets.MODIFIER:
			record = get_modifier(target_id)
		RewardTargets.SHOP_ITEM:
			record = get_shop_item(target_id)
		RewardTargets.SEGMENT:
			record = get_segment(target_id)
		RewardTargets.BOOSTER_TIER:
			# Not a row of its own — every booster of that tier, live.
			record = {"tier": target_id.substr(RewardTargets.TIER_PREFIX.length()),
				"boosters": boosters_for_tier(target_id.substr(RewardTargets.TIER_PREFIX.length()))}
		RewardTargets.STAGE_EFFECT:
			# Not a row anywhere — one of RewardTargets.STAGE_EFFECT_TOKENS.
			record = {"token": target_id.to_upper()}
		_:
			warnings.append("reward target '%s' does not match any known ID prefix "
				% target_id + "(BOxx, Mxx, SHxx, SGxx) or stage effect")
	return {
		"kind": kind,
		"id": target_id,
		"delta": entry.get("delta"),
		"record": record,
	}


## An Area Characters row by ID (VEN01, CA01...), or {}.
func get_area_character(character_id: String) -> Dictionary:
	for row: Dictionary in area_characters:
		if str(row.get("character_id", "")) == character_id:
			return row
	return {}


func get_visitor(visitor_id: String) -> Dictionary:
	return _lookup(_visitors_by_id, visitor_id, "visitor")


## Every visitor eligible for a stage — every visitors.json row whose own
## "stages" list names this STxx — same shape as get_opponents_for_stage().
func get_visitors_for_stage(stage_id: String) -> Array:
	var found: Array = []
	for visitor: Dictionary in visitors:
		if _list_or_empty(visitor.get("stages")).has(stage_id):
			found.append(visitor)
	return found


## A workbook list cell as an Array: a blank cell is a JSON null, which cannot
## be cast to Array, so it reads as an empty list (2026-11-13: a new visitor
## row with no Stage cell crashed every visitor lookup).
static func _list_or_empty(value: Variant) -> Array:
	return value as Array if value is Array else []


## Every possible question a visitor might ask — visitor_questions.json rows
## sharing that visitor_id. Which ONE is actually asked in a given stage is
## drawn from this list elsewhere (BattleSetup), not decided here.
## A question with a Bill ID (Visitor Questions tab, 2026-12-14) is asked only in that bill's level, so it never
## turns up in another room the visitor attends. With no `bill_id` (the default) only general questions come back;
## in a bill's level the general questions and that bill's own are both returned.
func get_questions_for_visitor(visitor_id: String, bill_id: String = "") -> Array:
	ensure_heavy()
	return (_questions_by_visitor.get(visitor_id, []) as Array).filter(func(question: Dictionary) -> bool:
		var scope: Variant = question.get("bill_ids")
		if not (scope is Array) or (scope as Array).is_empty():
			return true
		return not bill_id.is_empty() and (scope as Array).has(bill_id))


## What a specific opponent might say on this verb, if the Opponent Cues tab
## has a bespoke row naming them — checked first by OpponentCues.gd, and
## never blended with the general per-suit pool below.
##
## With a stage_id, a row naming that stage wins over the any-stage rows.
func get_bespoke_opponent_cue_lines(opponent_id: String, verb: String,
		stage_id: String = "", suit: String = "") -> Array[String]:
	ensure_heavy()
	var found: Array = []
	if not stage_id.is_empty():
		found = _opponent_cues_by_opponent_stage_verb.get(
			"%s|%s|%s" % [opponent_id, stage_id, verb], [])
	# This opponent speaking in this style (2026-10-18), before the lines
	# written for them in any style.
	if found.is_empty() and not suit.is_empty():
		found = _opponent_cues_by_opponent_suit_verb.get(
			"%s|%s|%s" % [opponent_id, suit, verb], [])
	if found.is_empty():
		found = _opponent_cues_by_opponent_verb.get("%s|%s" % [opponent_id, verb], [])
	var lines: Array[String] = []
	lines.assign(found)
	return lines


## The general pool every opponent with this suit draws from for this verb,
## when no bespoke row names them. With a stage_id, a row naming that stage
## wins over the any-stage rows.
func get_general_opponent_cue_lines(suit: String, verb: String,
		stage_id: String = "") -> Array[String]:
	ensure_heavy()
	var found: Array = []
	if not stage_id.is_empty():
		found = _opponent_cues_by_stage_suit_verb.get(
			"%s|%s|%s" % [stage_id, suit, verb], [])
	if found.is_empty():
		found = _opponent_cues_by_suit_verb.get("%s|%s" % [suit, verb], [])
	var lines: Array[String] = []
	lines.assign(found)
	return lines


## What the player might say for a card of this suit that did this (attack,
## gain or block), from the Player Cues tab. Most specific first: this stage
## and verb, this stage and any verb, any stage and this verb, any stage and
## any verb. Each line is {"text", "line_id"}; empty when nothing is written,
## and CardCues.gd then falls back to the card's own Flavor Text lines.
func get_player_cue_lines(suit: String, verb: String, stage_id: String = "") -> Array:
	var keys: Array[String] = []
	if not stage_id.is_empty():
		if not verb.is_empty():
			keys.append("%s|%s|%s" % [stage_id, suit, verb])
		keys.append("%s|%s|" % [stage_id, suit])
	if not verb.is_empty():
		keys.append("%s|%s" % [suit, verb])
	keys.append("%s|" % suit)
	for key in keys:
		var found: Array = _player_cue_lines.get(key, [])
		if not found.is_empty():
			return found.duplicate()
	return []


## What the player might say for this card, about this bill, from Player Cues
## rows that name the bill (2026-10-18). Most specific first: this verb and
## this stance, this verb any stance, any verb this stance, any verb any
## stance. Empty when nothing is written for the bill.
func get_bill_player_cue_lines(bill_id: String, suit: String, verb: String, stance: String, stage_id: String = "", said: Dictionary = {}) -> Array:
	ensure_heavy()
	var verbs: Array[String] = []
	if not verb.is_empty():
		verbs.append(verb)
	verbs.append("")
	var stances: Array[String] = []
	if not stance.is_empty():
		stances.append(stance)
	stances.append("")
	var out: Array = []
	# A composed bill pools the lines of each of its components (and its own).
	for scope: String in content_keys(bill_id):
		for v in verbs:
			var hit := false
			for st in stances:
				var found: Array = _bill_player_cues.get("%s|%s|%s|%s" % [scope, suit, v, st], [])
				# A line tied to rooms (a Stage ID beside the Bill ID) is heard only in them (2026-12-08).
				if not stage_id.is_empty():
					found = found.filter(func(line: Dictionary) -> bool:
						var rooms: Array = line.get("stages", [])
						return rooms.is_empty() or rooms.has(stage_id))
					found = own_lines_first(found, stage_id, func(line: Dictionary) -> bool: return not (line.get("stages", []) as Array).is_empty(),
						func(line: Dictionary) -> bool: return said.has(str(line.get("text", ""))))
				if not found.is_empty():
					out.append_array(found)
					hit = true
					break
			if hit:
				break
	return out


## A topic room's own lines for this suit and verb that fit the player's lean:
## those tagged with the lean and those tagged for either side (2026-11-09).
## Empty for a generic room, or when none are written.
func get_room_player_cue_lines(stage_id: String, suit: String, verb: String, lean: String) -> Array:
	ensure_heavy()
	var out: Array = []
	if not lean.is_empty():
		out.append_array(_room_player_cues.get("%s|%s|%s|%s" % [stage_id, suit, verb, lean], []))
	out.append_array(_room_player_cues.get("%s|%s|%s|" % [stage_id, suit, verb], []))
	return out


## The lines of the theme rows that answer a question of `theme` for this suit and move, in this room (a row with no Stage ID answers
## everywhere). Empty when none is written.
func get_theme_player_cue_lines(theme: String, suit: String, verb: String, stage_id: String) -> Array:
	ensure_heavy()
	var out: Array = []
	if theme.is_empty():
		return out
	for entry: Dictionary in _theme_player_cues.get("%s|%s|%s" % [theme, suit, verb], []):
		var rooms: Array = entry["stages"]
		if rooms.is_empty() or rooms.has(stage_id):
			out.append_array(entry["lines"])
	return out


## {own, rest} for this room, suit and move (M13), or {} when the rows that name the room are not split (one row, or all the same size).
func get_player_cue_split(suit: String, verb: String, stage_id: String) -> Dictionary:
	ensure_heavy()
	return _player_cue_split.get("%s|%s|%s" % [stage_id, suit, verb], {})


## What the player might say in a bill room in reply to a kind of question
## (a Stage Questions Reply Kind), from Player Cues rows that name it
## (2026-11-01). The lines for the player's lean first; with no lean, or none
## written for it, the lines written for either lean. Each line still holds
## {bill} / {Bill}, which CardCues.gd fills in.
func get_reply_player_cue_lines(reply_kind: String, suit: String, stance: String) -> Array:
	ensure_heavy()
	if reply_kind.is_empty():
		return []
	if not stance.is_empty():
		var own: Array = _reply_player_cues.get("%s|%s|%s" % [reply_kind, suit, stance], [])
		if not own.is_empty():
			return own.duplicate()
	return (_reply_player_cues.get("%s|%s|" % [reply_kind, suit], []) as Array).duplicate()


## An opponent's lines about a bill: this opponent's own rows, else the suit's.
## `allowed_sides` (MemberStance.sides()) keeps only lines on those sides;
## empty keeps every line. Within each scope, the opponent's own lines come
## first, then the style's, whichever has a line on an allowed side.
func get_bill_opponent_cue_lines(bill_id: String, opp_id: String, suit: String, verb: String,
		allowed_sides: Array = [], include_ally: bool = true, stage_id: String = "", said: Dictionary = {}) -> Array[String]:
	ensure_heavy()
	var lines: Array[String] = []
	var amending := is_amendment_room(stage_id)
	for scope: String in content_keys(bill_id):
		var kept: Array = []   # [line, tied to this room]
		for who in [opp_id, suit]:
			# The first of the two with a line speaks alone, except in an Amendment Debate, whose own lines are filed by style.
			if str(who).is_empty() or (not kept.is_empty() and not amending):
				continue
			var key := "%s|%s|%s" % [scope, who, verb]
			var found: Array = _bill_opponent_cues.get(key, [])
			var sides: Array = _bill_opponent_cue_sides.get(key, [])
			var rooms: Array = _bill_opponent_cue_stages.get(key, [])
			for i in found.size():
				var side := str(sides[i]) if i < sides.size() else MemberStance.NEUTRAL
				if not (allowed_sides.is_empty() or allowed_sides.has(side)):
					continue
				# A line tied to rooms is heard only in them; with no room given (a caller that does not know it) every line counts.
				if not stage_id.is_empty() and i < rooms.size() and not (rooms[i] as Array).is_empty() and not (rooms[i] as Array).has(stage_id):
					continue
				kept.append([str(found[i]), i < rooms.size() and not (rooms[i] as Array).is_empty()])
		for entry: Array in own_lines_first(kept, stage_id, func(entry: Array) -> bool: return bool(entry[1]),
				func(entry: Array) -> bool: return said.has(entry[0])):
			lines.append(str(entry[0]))
	# A same-side speaker also has the shared demanding-ally lines, which fit
	# any bill.
	if include_ally and allowed_sides.has(MemberStance.ALLY):
		lines.append_array(get_ally_opponent_cue_lines(suit, verb))
	return lines


## In a bill's Amendment Debate the argument is about the amendment, so the lines written for that room are heard first; the bill's general
## lines fill in where there are none, and once they have all been said (`is_said`, 2026-12-24: a light amendment has one or two for a move).
## Every other room hears both together, as before.
func own_lines_first(found: Array, stage_id: String, is_own: Callable, is_said: Callable = Callable()) -> Array:
	if not is_amendment_room(stage_id):
		return found
	var own := found.filter(is_own)
	if own.is_empty() or (is_said.is_valid() and own.size() < found.size() and own.all(is_said)):
		return found
	return own


## True when a bill names this stage as the room its amendment is argued in.
func is_amendment_room(stage_id: String) -> bool:
	if stage_id.is_empty():
		return false
	for bill: Dictionary in floor_votes.values():
		if Amendment.room_of(bill) == stage_id:
			return true
	return false


## What the members of a party say on a topic or a bill, in their party's own words (2026-12-24, Cameron): the Opponent Cues rows with that
## Party ID in the Opponent ID cell, for this move and this side.
func get_party_cue_lines(subject_id: String, party_id: String, verb: String, side: String) -> Array[String]:
	ensure_heavy()
	var key := "%s|%s|%s" % [subject_id, party_id, verb]
	var sides: Array = _bill_opponent_cue_sides.get(key, [])
	var lines: Array[String] = []
	for i in sides.size():
		if str(sides[i]) == side:
			lines.append(str(_bill_opponent_cues[key][i]))
	return lines


## True when the bill has at least one line on this side for this move in this room (the same lookup as get_bill_opponent_cue_lines()).
func has_bill_opponent_side_lines(bill_id: String, opp_id: String, suit: String, verb: String, side: String, stage_id: String = "") -> bool:
	return not get_bill_opponent_cue_lines(bill_id, opp_id, suit, verb, [side], false, stage_id).is_empty()


## The shared demanding-ally lines for a suit and verb: they fit any bill, and
## only a same-side speaker says them (Opponent Cues rows with an Ally side).
func get_ally_opponent_cue_lines(suit: String, verb: String) -> Array[String]:
	ensure_heavy()
	var lines: Array[String] = []
	for line: Variant in _ally_opponent_cues.get("%s|%s" % [suit, verb], []):
		lines.append(str(line))
	return lines


## Questions written about this bill (Stage Questions rows with a Bill ID, or
## with the Component ID of one of its components). A composed bill's
## questions are dealt round-robin across its components, so any prefix of the
## list is an even mix of them.
func get_bill_questions(bill_id: String) -> Array:
	ensure_heavy()
	var per_key: Array = []
	for scope: String in content_keys(bill_id):
		var list: Array = _questions_by_bill.get(scope, [])
		if not list.is_empty():
			per_key.append(list)
	var out: Array = []
	var round_index := 0
	var more := true
	while more:
		more = false
		for list: Array in per_key:
			if round_index < list.size():
				out.append(list[round_index])
				more = true
		round_index += 1
	return out


## The Stage Questions tab's questions that name this stage, asked before the
## room's own pool (BattleSetup). Empty for a stage with none written.
func get_stage_questions(stage_id: String) -> Array:
	ensure_heavy()
	return (_questions_by_stage.get(stage_id, []) as Array).duplicate()


func _index_opponent_cues() -> void:
	_bill_opponent_cues.clear()
	_bill_opponent_cue_stages.clear()
	_bill_opponent_cue_sides.clear()
	_ally_opponent_cues.clear()
	_opponent_cues_by_suit_verb.clear()
	_opponent_cues_by_opponent_verb.clear()
	_opponent_cues_by_opponent_suit_verb.clear()
	_opponent_cues_by_stage_suit_verb.clear()
	_opponent_cues_by_opponent_stage_verb.clear()
	for row: Dictionary in opponent_cues:
		var suit := str(row.get("suit", ""))
		var verb := str(row.get("verb", ""))
		var lines: Array[String] = _cue_lines(row)
		if lines.is_empty():
			continue
		# The <null> trap again (BarModel.for_stage()'s own comment): a blank
		# "Opponent ID" cell exports as JSON null, not [] — the key IS
		# present, so .get()'s default never fires. Every row in the real
		# workbook is blank here today (the general pool), so this crashed
		# on the first real Opponent Cues data the game ever loaded.
		var opp_ids_raw: Variant = row.get("opponent_ids")
		var opp_ids: Array = opp_ids_raw if opp_ids_raw is Array else []
		# A row about a bill is filed under that bill only (2026-10-18); with a Stage ID as well it is heard only in that room (2026-12-08).
		var bills: Array = scope_ids(row)
		if not bills.is_empty():
			var row_stages_raw: Variant = row.get("stage_ids")
			var row_stages: Array = row_stages_raw if row_stages_raw is Array else []
			var stage_lists: Array = []
			for _line in lines:
				stage_lists.append(row_stages)
			for bill_id: String in bills:
				var who: Array = opp_ids if not opp_ids.is_empty() else [suit]
				for who_key: String in who:
					var bkey := "%s|%s|%s" % [bill_id, who_key, verb]
					_bill_opponent_cues[bkey] = (_bill_opponent_cues.get(bkey, []) as Array) + lines
					_bill_opponent_cue_stages[bkey] = (_bill_opponent_cue_stages.get(bkey, []) as Array) + stage_lists
					_bill_opponent_cue_sides[bkey] = (_bill_opponent_cue_sides.get(bkey, []) as Array) + _cue_line_sides(row)
			continue
		# A row's Ally lines with no Bill ID are the demanding ally's, shared by
		# every bill (2026-11-04, Cameron); they never join the general pools.
		var line_sides := _cue_line_sides(row)
		if line_sides.has(MemberStance.ALLY):
			var kept_general: Array[String] = []
			for i in lines.size():
				if line_sides[i] == MemberStance.ALLY:
					var ally_key := "%s|%s" % [suit, verb]
					_ally_opponent_cues[ally_key] = (_ally_opponent_cues.get(ally_key, []) as Array) + [lines[i]]
				else:
					kept_general.append(lines[i])
			lines = kept_general
			if lines.is_empty():
				continue
		# Optional Stage ID (2026-10-12), past the same <null> trap.
		var stages_raw: Variant = row.get("stage_ids")
		var stages: Array = stages_raw if stages_raw is Array else []
		if opp_ids.is_empty():
			# The general pool: every opponent with this suit draws from it
			# for this verb — in every stage, or only the stages named.
			if stages.is_empty():
				var key := "%s|%s" % [suit, verb]
				_opponent_cues_by_suit_verb[key] = (
					_opponent_cues_by_suit_verb.get(key, []) as Array) + lines
			else:
				for stage_id: String in stages:
					var stage_key := "%s|%s|%s" % [stage_id, suit, verb]
					_opponent_cues_by_stage_suit_verb[stage_key] = (
						_opponent_cues_by_stage_suit_verb.get(stage_key, []) as Array) + lines
		else:
			# A bespoke row: registered under EACH named opponent, never
			# folded into the general pool.
			for opp_id: String in opp_ids:
				if stages.is_empty():
					var opp_key := "%s|%s" % [opp_id, verb]
					_opponent_cues_by_opponent_verb[opp_key] = (
						_opponent_cues_by_opponent_verb.get(opp_key, []) as Array) + lines
					if not suit.is_empty():
						var suit_key := "%s|%s|%s" % [opp_id, suit, verb]
						_opponent_cues_by_opponent_suit_verb[suit_key] = (
							_opponent_cues_by_opponent_suit_verb.get(suit_key, []) as Array) + lines
				else:
					for stage_id: String in stages:
						var opp_stage_key := "%s|%s|%s" % [opp_id, stage_id, verb]
						_opponent_cues_by_opponent_stage_verb[opp_stage_key] = (
							_opponent_cues_by_opponent_stage_verb.get(opp_stage_key, []) as Array) + lines


func _index_player_cues() -> void:
	_player_cue_lines.clear()
	_bill_player_cues.clear()
	_reply_player_cues.clear()
	_room_player_cues.clear()
	_theme_player_cues.clear()
	_player_cue_rows.clear()
	_player_cue_split.clear()
	for row: Variant in player_cues:
		if not (row is Dictionary):
			continue
		var cue_id := str(row.get("cue_id", ""))
		var suit := str(row.get("suit", ""))
		var verb_raw: Variant = row.get("verb")
		var verb := "" if verb_raw == null else str(verb_raw).strip_edges()
		var stages_raw: Variant = row.get("stage_ids")
		var stages: Array = stages_raw if stages_raw is Array else []
		var bills: Array = scope_ids(row)
		var stance_raw: Variant = row.get("stance")
		var stance := "" if stance_raw == null else str(stance_raw).strip_edges()
		var lines: Array = []
		for index in range(1, 6):
			# A blank cell is JSON null, not "" (the <null> trap again).
			var raw: Variant = row.get("cue_%d" % index)
			var line := "" if raw == null else str(raw).strip_edges()
			if not line.is_empty():
				lines.append({"text": line, "line_id": "%s_%d" % [cue_id, index]})
		if lines.is_empty():
			continue
		# A theme line (M14, 2026-12-01) answers a kind of question by its theme, in any room or in the rooms it lists; a blank Verb means
		# attack, gain and block. Kept apart from the suit-and-verb lines, like the reply lines below.
		var themes_raw: Variant = row.get("theme_ids")
		if themes_raw is Array and not (themes_raw as Array).is_empty():
			var verbs: Array = [verb] if not verb.is_empty() else ["attack", "gain", "block"]
			for theme: Variant in themes_raw:
				for each_verb: Variant in verbs:
					var tkey := "%s|%s|%s" % [str(theme), suit, str(each_verb)]
					if not _theme_player_cues.has(tkey):
						_theme_player_cues[tkey] = []
					(_theme_player_cues[tkey] as Array).append({"lines": lines, "stages": stages})
			continue
		# A reply line (2026-11-01) answers a kind of question in any bill
		# room, so it is kept apart from the suit-and-verb lines.
		var kinds_raw: Variant = row.get("reply_kinds")
		if kinds_raw is Array and not (kinds_raw as Array).is_empty():
			for kind: Variant in kinds_raw:
				var rkey := "%s|%s|%s" % [str(kind), suit, stance]
				_reply_player_cues[rkey] = (_reply_player_cues.get(rkey, []) as Array) + lines
			continue
		if not bills.is_empty():
			var scoped: Array = []
			for line: Dictionary in lines:
				var tied := line.duplicate()
				tied["stages"] = stages
				scoped.append(tied)
			for bill_id: String in bills:
				var bkey := "%s|%s|%s|%s" % [bill_id, suit, verb, stance]
				_bill_player_cues[bkey] = (_bill_player_cues.get(bkey, []) as Array) + scoped
			continue
		# A topic room's own lines (stages ST24 and up, never a generic room)
		# are also kept by stance, so a bill level can mix a few in on the
		# player's side (Cameron, 2026-11-09).
		if not stages.is_empty() and stages.all(func(sid: Variant) -> bool:
				return str(sid).substr(2).is_valid_int() and int(str(sid).substr(2)) > 23):
			for sid: Variant in stages:
				var rkey := "%s|%s|%s|%s" % [str(sid), suit, verb, stance]
				_room_player_cues[rkey] = (_room_player_cues.get(rkey, []) as Array) + lines
		var keys: Array[String] = []
		if stages.is_empty():
			keys.append("%s|%s" % [suit, verb])
		else:
			for stage_id: String in stages:
				keys.append("%s|%s|%s" % [stage_id, suit, verb])
		for key in keys:
			_player_cue_lines[key] = (_player_cue_lines.get(key, []) as Array) + lines
			if not stages.is_empty():
				if not _player_cue_rows.has(key):
					_player_cue_rows[key] = []
				(_player_cue_rows[key] as Array).append({"lines": lines, "rooms": stages.size()})
	_split_player_cue_rows()


## M13 (2026-12-01, Cameron): when more than one Player Cues row names a room for a suit and move, the rows that list the FEWEST rooms are that
## room's own rows and the others are the shared rows; the two are kept apart so CardCues can play the own rows at a set chance. Rows that
## all list the same number of rooms are not split (they pool, as before).
func _split_player_cue_rows() -> void:
	for key: Variant in _player_cue_rows.keys():
		var rows: Array = _player_cue_rows[key]
		if rows.size() < 2:
			continue
		var fewest := 1000000
		for entry: Dictionary in rows:
			fewest = mini(fewest, int(entry["rooms"]))
		var own: Array = []
		var rest: Array = []
		for entry: Dictionary in rows:
			(own if int(entry["rooms"]) == fewest else rest).append_array(entry["lines"])
		if not own.is_empty() and not rest.is_empty():
			_player_cue_split[key] = {"own": own, "rest": rest}


func _index_stage_questions() -> void:
	_questions_by_stage.clear()
	_questions_by_bill.clear()
	if not (questions is Dictionary):
		return
	for question: Variant in (questions.get("stage", []) as Array):
		if not (question is Dictionary):
			continue
		var stages_raw: Variant = question.get("stage_ids")
		var stages: Array = stages_raw if stages_raw is Array else []
		var bills: Array = scope_ids(question)
		if not bills.is_empty():
			# About a bill: asked in that bill's level, not in the room everywhere.
			for bill_id: String in bills:
				if not _questions_by_bill.has(bill_id):
					_questions_by_bill[bill_id] = []
				(_questions_by_bill[bill_id] as Array).append(question)
			continue
		for stage_id: String in stages:
			if not _questions_by_stage.has(stage_id):
				_questions_by_stage[stage_id] = []
			(_questions_by_stage[stage_id] as Array).append(question)


## Meta-variables are looked up by their English name: "Constituency support",
## "Reputation", "Funds", "Party support".
func get_sanban(variable_name: String) -> Dictionary:
	return _lookup(_sanban_by_name, variable_name, "meta-variable")


func _lookup(table: Dictionary, key: String, kind: String) -> Dictionary:
	if table.has(key):
		return table[key]
	push_warning("DataDB: no %s with ID '%s'." % [kind, key])
	return {}


## A global tuning number from the Balance tab, e.g. "guard_cap".
func get_balance(lever: String, fallback: float = 0.0) -> float:
	if balance.has(lever):
		return float(balance[lever])
	push_warning("DataDB: no balance lever called '%s'." % lever)
	return fallback


## One of the open-design switches from rules.json.
## Every Supplies consumable — an item usable in the Office or in a stage —
## whose own Stack Cap cell is blank gets rules.json's
## default_consumable_stack_cap instead (Cameron, 2026-09-27: 5). Without it
## nothing stopped a player stacking twenty Coffees into one stage. Filled
## in here, once, so every rule that reads Items.stack_cap() — buying,
## holding, visitor rewards — sees the same cap without being told about it.
## An item with its own cap in the workbook keeps it.
func _apply_default_consumable_cap() -> void:
	var default_cap := int(rules.get("default_consumable_stack_cap", 0))
	if default_cap <= 0:
		return
	for item: Dictionary in shop:
		if Items.stack_cap(item) > 0:
			continue
		if Items.usable_in(item, Items.OFFICE) or Items.usable_in(item, Items.STAGE):
			item["stack_cap"] = default_cap


func get_rule(flag: String, fallback: Variant = null) -> Variant:
	if rules.has(flag):
		return rules[flag]
	push_warning("DataDB: no rule flag called '%s'." % flag)
	return fallback


## Every card of a given tier — used by the XP shop.
func get_cards_by_tier(tier: String) -> Array:
	return cards.filter(func(card: Dictionary) -> bool: return card.get("tier") == tier)


# ---------------------------------------------------------------------------
# Validation
# ---------------------------------------------------------------------------
# The same checks tools/export_data.py runs. Kept here as well so a data file
# that was edited by hand after export still gets caught.

## Whether the stage in `slot` of `level` belongs to a member-visit pair: a stage whose Mode is
## Visit, or the stage straight after one (the one-on-one fight). Found by Mode, not by Stage ID,
## the same test BattleSetup uses when the level is played.
func _is_member_visit_slot(level: Dictionary, slot: int, stage_id: String) -> bool:
	# A slot can hold a bill ("BI60") or nothing: only a real Stage ID is looked up.
	if _stages_by_id.has(stage_id) and str(get_stage(stage_id).get("mode", "")) == "Visit":
		return true
	if slot < 2:
		return false
	var before := str(level.get("stage_%d" % (slot - 1), ""))
	return _stages_by_id.has(before) and str(get_stage(before).get("mode", "")) == "Visit"


func _validate() -> void:
	if errors.size() > 0:
		return   # files are missing or unreadable; the rest would be noise

	var suit_names := _values(suits, "element")
	var stage_ids := _values(stages, "stage_id")
	var segment_names := _values(segments, "name_en")
	var segment_ids := _values(segments, "segment_id")
	var mod_ids := _values(modifiers, "mod_id")
	var opp_ids := _values(opponents, "opp_id")
	_validate_protagonists()
	_validate_cards_and_affinity(suit_names, stage_ids, segment_names)
	_validate_stages(suit_names)
	_validate_modifiers_and_boosters(segment_ids, mod_ids)
	_validate_parties_and_bills(opp_ids)
	_validate_opponents(suit_names, stage_ids)
	_validate_levels(stage_ids, opp_ids)
	_validate_opponent_overrides(opp_ids)

	# Office Hours (design/proposals/office_hours.md). Every Visitor's stage
	# eligibility and Reward/Penalty targets, and every Visitor Question's
	# link back to a real Visitor and a real, answerable set of choices.
	var visitor_ids := _values(visitors, "visitor_id")
	_validate_visitor_overrides(visitor_ids)
	_validate_visitors(stage_ids)
	_validate_visitor_questions(visitor_ids)
	_validate_shop()
	_validate_rules()


## Every card's suit and target segment, and every suit and stage in the affinity table, must exist.
func _validate_cards_and_affinity(suit_names: Array, stage_ids: Array, segment_names: Array) -> void:
	for card: Dictionary in cards + one_use_cards + party_cards:
		var cid: String = str(card.get("card_id"))
		if not suit_names.has(card.get("suit")):
			errors.append("Card %s has suit '%s', which is not in suits.json" % [cid, card.get("suit")])
		var target: Variant = card.get("target_segment")
		if target != null and target != "Any" and not segment_names.has(target):
			errors.append("Card %s targets '%s', which is not in segments.json" % [cid, target])

	for row: Dictionary in affinity:
		if not suit_names.has(row.get("element")):
			errors.append("affinity.json has a row for '%s', which is not a suit" % row.get("element"))
		for stage_id: String in (row.get("multipliers", {}) as Dictionary).keys():
			if not stage_ids.has(stage_id):
				errors.append("affinity.json has a column for '%s', which is not a stage" % stage_id)


## Each stage's favored suit must exist, and a battle's audience must add up to 100%.
func _validate_stages(suit_names: Array) -> void:
	for stage: Dictionary in stages:
		var sid: String = str(stage.get("stage_id"))
		var favored: Variant = stage.get("favored_suit")
		if favored != null and not suit_names.has(favored):
			errors.append("Stage %s favours '%s', which is not a suit" % [sid, favored])
		if stage.get("mode") == "Combat":
			var total := 0.0
			for share: float in (stage.get("segment_mix", {}) as Dictionary).values():
				total += share
			# 2026-09-22 workbook: "% Other" (pct_other) isn't a segments.json
			# row, but it's still part of the room, so it belongs in the 100%
			# check the same way tools/export_data.py's own copy of this
			# check already counts it. Without this, every stage with any
			# "Other" share in its audience looked broken.
			total += float(stage.get("pct_other", 0.0))
			if absf(total - 1.0) > 0.001:
				errors.append("Stage %s audience shares add up to %d%%, not 100%%" % [sid, roundi(total * 100.0)])


## A modifier must be triggered by real segments, and an organization must link real modifiers.
func _validate_modifiers_and_boosters(segment_ids: Array, mod_ids: Array) -> void:
	# 2026-09-22 workbook: "trigger_segment" was split into trigger_segment_ids
	# / trigger_booster_ids by the exporter (see tools/export_data.py); only
	# the segment half is a segments.json cross-reference. A modifier can name
	# more than one now ("SG03; SG05" — any one of them can trigger it).
	for mod: Dictionary in modifiers:
		for trigger: String in (mod.get("trigger_segment_ids", []) as Array):
			if not segment_ids.has(trigger):
				errors.append("Modifier %s triggers on '%s', which is not a segment" % [mod.get("mod_id"), trigger])

	for booster: Dictionary in boosters:
		# The <null> trap again: BO17/BO18 (2026-09-26 pull) have no Linked
		# modifiers at all, which exports as JSON null, not [] — same
		# pattern as opponent_cues' opponent_ids just above.
		var linked_raw: Variant = booster.get("linked_modifiers")
		for mod_id: String in (linked_raw if linked_raw is Array else []):
			if not mod_ids.has(mod_id):
				errors.append("Booster %s links '%s', which is not a modifier" % [booster.get("booster_id"), mod_id])


## Each party's leader must be a real opponent, and each bill's positions must name real parties.
func _validate_parties_and_bills(opp_ids: Array) -> void:
	var party_ids := _values(parties, "party_id")
	for party: Dictionary in parties:
		var leader: Variant = party.get("leader_opp_id")
		if leader != null and not opp_ids.has(leader):
			errors.append("Party %s names leader '%s', which is not an opponent" % [party.get("party_id"), leader])

	for bill_id: String in floor_votes.keys():
		var bill: Dictionary = floor_votes[bill_id]
		for position: Dictionary in (bill.get("positions", []) as Array):
			var party_id: String = str(position.get("party_id", ""))
			if not party_ids.has(party_id):
				errors.append("%s's Floor Vote names party '%s', which is not in parties.json" % [bill_id, party_id])


## Each opponent's suits and stages must exist, and their list of moves must be playable.
func _validate_opponents(suit_names: Array, stage_ids: Array) -> void:
	# 2026-09-22 workbook: element_1/element_2 were renamed suit_1/suit_2, and
	# a third, suit_3, was added. The intent pattern used to be one JSON blob
	# column with a hand-written fallback for when it was missing; now it is
	# three range columns (get_opponent()/_intent_pattern_from_ranges()
	# builds the pattern IntentRunner.gd wants from them), so what used to be
	# "no pattern written" is now "all three ranges are null".
	for opp: Dictionary in opponents:
		var oid: String = str(opp.get("opp_id"))
		for field: String in ["suit_1", "suit_2", "suit_3"]:
			var element: Variant = opp.get(field)
			if element != null and not suit_names.has(element):
				errors.append("Opponent %s has %s '%s', which is not a suit" % [oid, field, element])
		for stage_id: String in (opp.get("stages", []) as Array):
			if not stage_ids.has(stage_id):
				errors.append("Opponent %s is eligible for stage '%s', which does not exist" % [oid, stage_id])

		var pattern: Variant = opp.get("intent_pattern")
		if pattern == null:
			pattern = _intent_pattern_from_ranges(opp)
			if (pattern as Array).is_empty():
				pattern = null
		if pattern == null:
			warnings.append(
				("Opponent %s has no intent pattern of their own, so they fall back to "
				+ "the shared default in rules.json and play generically.") % oid)
		else:
			# A pattern that cannot be played is worse than none at all: the
			# fallback would at least let the battle start.
			for problem: String in IntentRunner.new(pattern).problems():
				errors.append("Opponent %s's intent pattern: %s" % [oid, problem])
			# The same person in a Tier 1 or Tier 2 level (LateMoves): the bonuses and rates must leave them something to do.
			for tier in [1, 2]:
				for problem: String in IntentRunner.new(LateMoves.pattern(pattern, opp, tier, 100)).problems():
					errors.append("Opponent %s's moves in a Tier %d level: %s" % [oid, tier, problem])


## Each level's stage slots must name real stages or bills, with at least one stage and at most one bill.
func _validate_levels(stage_ids: Array, opp_ids: Array) -> void:
	# 2026-09-22 workbook: modules.json/committee.json are retired — a
	# level's stage order is its own stage_1..stage_10 now, and a committee's
	# roster is opponents eligible for that STxx, the same as any other
	# combat stage (see get_opponents_for_stage()). Checked the same way
	# modules used to be.
	for level: Dictionary in levels:
		var lid := str(level.get("level_id", "?"))
		var named_any := false
		var bills_named: Array = []
		for slot in range(1, 11):
			var stage_id: Variant = level.get("stage_%d" % slot)
			if stage_id == null or str(stage_id).is_empty():
				continue
			named_any = true
			var slot_value := str(stage_id)

			# A "BIxx" value (2026-09-27 pull) is a bill, not a Stage ID — it
			# always means National Assembly Floor Voting (ST23), played with
			# that specific bill. Checked against floor_votes.json instead of
			# the Stages tab.
			if slot_value.begins_with("BI") and slot_value.substr(2).is_valid_int():
				bills_named.append(slot_value)
				if not floor_votes.has(slot_value):
					errors.append("%s names bill '%s' at slot %d, which is not in floor_votes.json" % [lid, slot_value, slot])
				continue

			if not stage_ids.has(slot_value):
				errors.append("%s names stage '%s' at slot %d, which does not exist" % [lid, stage_id, slot])
				continue
			_validate_slot_people(level, lid, slot, stage_id, slot_value, opp_ids)
		if not named_any:
			errors.append("%s names no stages at all" % lid)
		if bills_named.size() > 1:
			errors.append("%s names more than one bill (%s) — a level plays at most one" % [lid, ", ".join(bills_named)])


## Whether anyone can turn up in one stage slot of a level: a visitor, a visiting colleague or an opponent.
func _validate_slot_people(level: Dictionary, lid: String, slot: int, stage_id: Variant, slot_value: String, opp_ids: Array) -> void:
	if str(get_stage(slot_value).get("mode", "")) == "Non-combat":
		# Office Hours: draws visitors, not opponents — checking
		# opponents.json here always warned, even once VI01 existed,
		# because nothing about this stage was ever going to have one.
		if get_visitors_for_stage(slot_value).is_empty():
			warnings.append(
				("%s's stage '%s' (slot %d) has no eligible visitor in visitors.json, "
				+ "so it cannot open until level_visitor_overrides.json pins one "
				+ "or the workbook adds one.") % [lid, stage_id, slot])
	elif _is_member_visit_slot(level, slot, slot_value):
		# The member-visit pair draws its colleagues from the level's own
		# Visit Members column, not from the opponent pool (2026-12-18).
		# Found by the stage's Mode (a Visit stage, or the fight straight after
		# one), not by the IDs ST260 and ST261, so a bill's own pair such as
		# ST392 and ST393 is recognised too (2026-12-23).
		var members_raw: Variant = level.get("visit_members")
		var members: Array = members_raw if members_raw is Array else []
		if members.is_empty():
			warnings.append(("%s uses the member-visit stage '%s' (slot %d) but names no "
				+ "Visit Members, so any seated member will visit.") % [lid, stage_id, slot])
		for member: Variant in members:
			if not opp_ids.has(str(member)):
				errors.append("%s's Visit Members names '%s', who is not in opponents.json" % [lid, str(member)])
	elif get_opponents_for_stage(slot_value).is_empty():
		warnings.append(
			("%s's stage '%s' (slot %d) has no eligible opponent in opponents.json, "
			+ "so it cannot be fought until level_opponent_overrides.json pins one "
			+ "or the workbook adds one.") % [lid, stage_id, slot])


## Each pinned opponent (level_opponent_overrides.json) must name a real level, slot and opponent.
func _validate_opponent_overrides(opp_ids: Array) -> void:
	for override_row: Dictionary in level_opponent_overrides:
		var lid := str(override_row.get("level_id", ""))
		var slot := int(override_row.get("slot", -1))
		var opp_id := str(override_row.get("opp_id", ""))
		var level := get_level(lid)
		if level.is_empty():
			errors.append("level_opponent_overrides.json pins slot %d of '%s', which is not a level" % [slot, lid])
			continue
		if slot < 1 or slot > 10:
			errors.append("level_opponent_overrides.json: the slot for '%s' must be 1-10, not %d" % [lid, slot])
			continue
		# An unused slot is JSON null, not "" — str(null) is the literal text
		# "<null>", so the null check has to come before the str() cast (see
		# BattleSetup.expand_level()'s matching note).
		var raw_stage_id: Variant = level.get("stage_%d" % slot)
		var stage_id := "" if raw_stage_id == null else str(raw_stage_id)
		if stage_id.is_empty():
			errors.append("level_opponent_overrides.json pins %s slot %d, which %s does not use" % [lid, slot, lid])
			continue
		if not opp_ids.has(opp_id):
			errors.append("level_opponent_overrides.json pins unknown opponent '%s' for %s slot %d" % [opp_id, lid, slot])
		elif not (get_opponent(opp_id).get("stages", []) as Array).has(stage_id):
			warnings.append(
				("level_opponent_overrides.json pins %s to %s slot %d (%s), but %s is not "
				+ "eligible for %s, so the game will fall back to the dynamic pick there.")
				% [opp_id, lid, slot, stage_id, opp_id, stage_id])


## Each pinned visitor (level_visitor_overrides.json) must name a real level, slot and visitor.
func _validate_visitor_overrides(visitor_ids: Array) -> void:
	for override_row: Dictionary in level_visitor_overrides:
		var lid := str(override_row.get("level_id", ""))
		var slot := int(override_row.get("slot", -1))
		var visitor_id := str(override_row.get("visitor_id", ""))
		var level := get_level(lid)
		if level.is_empty():
			errors.append("level_visitor_overrides.json pins slot %d of '%s', which is not a level" % [slot, lid])
			continue
		if slot < 1 or slot > 10:
			errors.append("level_visitor_overrides.json: the slot for '%s' must be 1-10, not %d" % [lid, slot])
			continue
		var raw_stage_id: Variant = level.get("stage_%d" % slot)
		var stage_id := "" if raw_stage_id == null else str(raw_stage_id)
		if stage_id.is_empty():
			errors.append("level_visitor_overrides.json pins %s slot %d, which %s does not use" % [lid, slot, lid])
			continue
		if not visitor_ids.has(visitor_id):
			errors.append("level_visitor_overrides.json pins unknown visitor '%s' for %s slot %d" % [visitor_id, lid, slot])
		elif not _list_or_empty(get_visitor(visitor_id).get("stages")).has(stage_id):
			warnings.append(
				("level_visitor_overrides.json pins %s to %s slot %d (%s), but %s is not "
				+ "eligible for %s, so the game will fall back to the dynamic pick there.")
				% [visitor_id, lid, slot, stage_id, visitor_id, stage_id])


## Each visitor's stages, rewards and penalties must exist; one with no questions is a warning.
func _validate_visitors(stage_ids: Array) -> void:
	for visitor: Dictionary in visitors:
		var vid := str(visitor.get("visitor_id"))
		for stage_id: String in _list_or_empty(visitor.get("stages")):
			if not stage_ids.has(stage_id):
				errors.append("Visitor %s is eligible for stage '%s', which does not exist" % [vid, stage_id])
		for entry: Dictionary in _list_or_empty(visitor.get("reward")):
			_validate_reward_target(vid, "Reward", entry)
		for entry: Dictionary in _list_or_empty(visitor.get("penalty")):
			_validate_reward_target(vid, "Penalty", entry)
		if get_questions_for_visitor(vid).is_empty():
			# Not an error: a visitor mid-authoring (identity written, no
			# question yet) is a normal draft state, not broken data — but a
			# stage could draw this visitor and have nothing to ask them,
			# which is worth knowing about before it happens at runtime.
			warnings.append("Visitor %s has no Visitor Questions, so it has nothing to ask if drawn" % vid)


## Each visitor question must name real visitors and have four answerable choices.
func _validate_visitor_questions(visitor_ids: Array) -> void:
	for question: Dictionary in visitor_questions:
		var qid := str(question.get("question_id"))
		var q_vids: Array = question.get("visitor_ids", [])
		if q_vids.is_empty():
			errors.append("Visitor Question %s names no visitor" % qid)
		for q_vid: String in q_vids:
			if not visitor_ids.has(q_vid):
				errors.append("Visitor Question %s names visitor '%s', which does not exist" % [qid, q_vid])
		# A choice is complete when it has its own Effects (a dilemma) or, as
		# before, the question names a Correct Choice to fall back on.
		var correct := str(question.get("correct_choice", "")).strip_edges().to_upper()
		var has_any_effects := false
		for letter in ["A", "B", "C", "D"]:
			var own: Variant = question.get("effects_%s" % letter.to_lower())
			if own is Array and not (own as Array).is_empty():
				has_any_effects = true
				for entry: Variant in own:
					if entry is Dictionary:
						_validate_reward_target(qid, "Effects %s" % letter, entry)
		if not has_any_effects and not ["A", "B", "C", "D"].has(correct):
			errors.append("Visitor Question %s's Correct Choice is '%s', not A/B/C/D"
				% [qid, question.get("correct_choice")])
		for letter in ["A", "B", "C", "D"]:
			if str(question.get("choice_%s" % letter.to_lower(), "")).strip_edges().is_empty():
				errors.append("Visitor Question %s has no Choice %s text" % [qid, letter])


## Each shop item's switches, duration, grants and staff bonuses must be readable.
func _validate_shop() -> void:
	# The Shop tab's item columns (design/proposals/inventory.md). A typo in
	# a Yes/No or Duration cell would otherwise quietly read as "No" or
	# "Stage", so anything unrecognised is reported rather than guessed at.
	for item: Dictionary in shop:
		var iid := str(item.get("item_id", ""))
		for column: String in ["use_in_office", "use_in_stage", "player_choice"]:
			var yes_no: Variant = item.get(column)
			if yes_no != null and not ["yes", "no", "y", "n", "true", "false", "1", "0"].has(
					str(yes_no).strip_edges().to_lower()):
				errors.append("Shop item %s's %s is '%s', not Yes or No" % [iid, column, yes_no])
		var duration: Variant = item.get("duration")
		if duration != null and not ["stage", "level"].has(str(duration).strip_edges().to_lower()):
			errors.append("Shop item %s's Duration is '%s', not Stage or Level" % [iid, duration])
		var grants: Variant = item.get("grants")
		if grants is Array:
			for entry: Dictionary in grants:
				_validate_reward_target(iid, "Grants", entry)

		# Player Choice needs something to choose from — a pool or a tier —
		# or the picker it opens would have nothing to show.
		if Items.is_player_choice(item) and Items.choice_pool_spec(item) == null:
			errors.append("Shop item %s is Player Choice but its Grants has no pool or tier to choose from" % iid)

		# The Bonus 1/2/3 Role columns (design/proposals/inventory.md,
		# 2026-09-25 follow-up): each named role has to be a real Staff role,
		# or the bonus can never actually trigger.
		for row: Dictionary in Items.staff_bonus_rows(item):
			var roles := Ledger.staff_roles(staff)
			if not roles.has(row["role"]):
				errors.append("Shop item %s names Staff role '%s', which is not %s"
					% [iid, row["role"], ", ".join(roles)])


## Every protagonist in player.json has an ID, and no two share one.
func _validate_protagonists() -> void:
	if protagonists.is_empty():
		errors.append("player.json has no protagonists")
		return
	var seen: Array[String] = []
	for entry: Variant in protagonists:
		var player_id := str((entry as Dictionary).get("player_id", "")) if entry is Dictionary else ""
		if player_id.is_empty():
			errors.append("a protagonist in player.json has no player_id")
		elif seen.has(player_id):
			errors.append("player.json lists protagonist %s twice" % player_id)
		else:
			seen.append(player_id)


## A single target_delta_list entry (a Visitor's Reward or Penalty column) —
## its target must match a known ID prefix (RewardTargets.gd) AND actually
## exist, or the reward silently does nothing the moment a player earns it.
func _validate_reward_target(owner_id: String, column: String, entry: Dictionary) -> void:
	# A pool ("BO01|BO02 +1") is checked member by member: every one of them
	# has to be real, since any one of them can be the one picked.
	var pool: Variant = entry.get("target_pool")
	if pool is Array:
		if (pool as Array).is_empty():
			errors.append("%s's %s has an empty pool" % [owner_id, column])
		for member: Variant in pool:
			_validate_reward_target(owner_id, column, {"target": str(member), "delta": entry.get("delta")})
		return

	var target_id := str(entry.get("target", ""))
	var kind := RewardTargets.kind_of(target_id)
	var record: Dictionary
	match kind:
		RewardTargets.BOOSTER:
			record = get_booster(target_id)
		RewardTargets.MODIFIER:
			record = get_modifier(target_id)
		RewardTargets.SHOP_ITEM:
			record = get_shop_item(target_id)
		RewardTargets.SEGMENT:
			record = get_segment(target_id)
		RewardTargets.STAGE_EFFECT:
			return   # one of a closed list; recognising it is the whole check
		RewardTargets.CARD:
			record = get_card(target_id)
		RewardTargets.BOOSTER_TIER:
			var tier_name := target_id.substr(RewardTargets.TIER_PREFIX.length())
			if not ["Party", "Constituency", "National", RewardTargets.TIER_ALL].has(tier_name):
				errors.append("%s's %s names tier '%s', which is not Party, Constituency, National or All"
					% [owner_id, column, tier_name])
			return
		_:
			errors.append(("%s's %s names '%s', which doesn't match any known ID prefix "
				+ "(BOxx, Mxx, SHxx, SGxx), a stage effect (%s), or a tier (TIER:Party etc.)")
				% [owner_id, column, target_id, ", ".join(RewardTargets.STAGE_EFFECT_TOKENS)])
			return
	if record.is_empty():
		errors.append("%s's %s names '%s', which does not exist" % [owner_id, column, target_id])


func _validate_rules() -> void:
	## Each switch and the values it accepts. Anything else is a typo in
	## rules.json and would otherwise cause confusing behaviour in a battle.
	var allowed := {
		"turn_limit_outcome": ["loss", "highest_support_wins", "tie_retry"],
		"opponent_can_win_by_threshold": [true, false],
		"opponent_engine": ["intent_patterns", "deck_ai"],
		"press_answer_timer": [true, false],
		"discard_hand_end_of_turn": [true, false],
		"image_scroll_default": [true, false],
		"image_pan_default": [true, false],
	}
	for flag: String in allowed.keys():
		if not rules.has(flag):
			errors.append("rules.json is missing the '%s' switch" % flag)
		elif not (allowed[flag] as Array).has(rules[flag]):
			errors.append("rules.json has '%s' set to %s; allowed values are %s"
				% [flag, rules[flag], allowed[flag]])

	# Every opponent without a pattern of their own uses this one, so a typo
	# here would break every battle in the game at the same time.
	if not rules.has("default_intent_pattern"):
		errors.append("rules.json is missing the 'default_intent_pattern' switch")
	else:
		var runner := IntentRunner.new(rules["default_intent_pattern"])
		for problem: String in runner.problems():
			errors.append("rules.json default_intent_pattern: %s" % problem)

	# 2026-09-22 workbook: a level no longer embeds its own opponent rows —
	# every one it can fight is a row of opponents.json, and every one of
	# those was already walked, and had its pattern checked, in the main
	# opponents loop above. Nothing further to check here per level.


func _values(records: Array, key: String) -> Array:
	var found: Array = []
	for record: Dictionary in records:
		var value: Variant = record.get(key)
		if value != null and not found.has(value):
			found.append(value)
	return found


# ---------------------------------------------------------------------------
# Report
# ---------------------------------------------------------------------------

func print_report() -> void:
	print("\n" + "=".repeat(70))
	print("GAME DATA")
	print("=".repeat(70))
	print("  %d cards, %d stages, %d opponents, %d modifiers, %d boosters"
		% [cards.size(), stages.size(), opponents.size(), modifiers.size(), boosters.size()])

	if not warnings.is_empty():
		print("\n  %d warning(s) — known gaps in the design data:" % warnings.size())
		for line: String in warnings:
			print("    ! " + line)

	if errors.is_empty():
		print("\n  No errors. All game data loaded and cross-checked.")
	else:
		print("\n  %d ERROR(S) — fix these in the workbook and re-export:" % errors.size())
		for line: String in errors:
			print("    X " + line)

	print("=".repeat(70) + "\n")


## A one-line summary for the boot check screen.
func summary_line() -> String:
	if not errors.is_empty():
		return "%d error(s), %d warning(s)" % [errors.size(), warnings.size()]
	return "OK — %d cards, %d stages, %d opponents (%d warnings)" \
		% [cards.size(), stages.size(), opponents.size(), warnings.size()]
