extends Node
## Holds the state of the current run: which level is being played, how far
## through it the player is, where the player's standing sits, and how the
## last level went.
##
## This is the campaign's memory. It is deliberately separate from the rules
## engine, which is the maths of a single battle and remembers nothing.
##
## Everything here is written to disk by SaveManager (to_save() and
## load_save() below), so quitting and reopening carries on the same run.
## A battle itself is not saved: reopening mid-stage starts that stage again.

## Which of the four protagonists (data/player.json) this run is played as.
var protagonist_id: String = ""

## True from boot until a protagonist is chosen, when there was no save to
## load. The Office opens the New Game screen while it is set. SaveManager
## sets it; tests and the editor never do, so they start as the default.
var awaiting_new_game := false

## False from boot until a run is really started or loaded (start_new_run, which load_save uses too). At boot this object already holds a
## blank default run, so without this flag the phone pausing the game, or a title-screen button, would save that blank run over the
## player's real save before Continue was pressed (a tester's report, 2026-11-25: Continue brought back day one). SaveManager never
## writes while it is false.
var run_is_live := false

## True while a stage is being fought. A save is not taken then — the last
## one, from the stage boundary, is the one to come back to.
var mid_stage := false

## How well the player can read the Floor Vote of the level they are in (VoteRead, 2026-12-07): { "stages": { stage id: Read points earned by
## winning it }, "research": Read points from the Vote Intention Research (0 = not commissioned), "draw": the hidden -100 to 100 draw that decides
## how far off the best guess is }. Starts fresh with each level; "draw" is made the first time it is asked for and then saved, so it cannot be
## rerolled by reopening the screen or loading the game.
var vote_read: Dictionary = {}

## A save point inside a stage with several opponents, taken when one is
## defeated: { "key": which stage, "item_bonuses": what the stage began with,
## "engine": BattleEngine.checkpoint() }. {} otherwise. Saved; cleared when
## the stage ends or a level begins.
var stage_checkpoint: Dictionary = {}

## The result of a stage that has just ended but has not been counted yet
## (2026-11-11, Cameron): written to the save the moment the result is shown,
## cleared by finish_stage(). Closing the game on a loss screen therefore comes
## back to a loss that is already counted, not a free retry. Holds the
## arguments finish_stage() takes, plus the stage's key.
var pending_stage_result: Dictionary = {}

## The bonus for finishing the gauntlet in play, rolled once for its last result card and paid when that card is closed (RunLevelPay).
var level_pay_plan: Dictionary = {}
## Where a beginner's run stands with the story, the lesson, and the Office buttons that arrive (RunBeginner); {} in any other run.
var beginner: Dictionary = {}

## The level being played, or null when the player is in the Office.
var level_runner: LevelRunner = null

## How the last finished level went: "win", "loss", or empty if none yet.
var last_level_outcome: String = ""

## The player's standing: constituency support, reputation, funds and party
## support, by the English names sanban.json gives them. Seeded from that
## file's starting values and then moved by what happens in a stage.
var meta: Dictionary = {}

## What the last finished stage did to those variables, e.g.
## { "Reputation": 3 }. Cleared when the next stage starts. The battle screen
## reads it to tell the player what just happened to them.
var last_meta_change: Dictionary = {}
## Why each variable in last_meta_change moved: { name: [{cause, amount}, ...] },
## in the order they happened, one entry per cause with its amounts summed
## (Your Record shows them, 2026-10-15; amounts added 2026-10-18).
var last_meta_cause: Dictionary = {}
## The same for organizations: { booster_id: [{cause, amount}, ...] }, filed
## beside last_booster_change (Important Stakeholders shows them).
var last_booster_cause: Dictionary = {}
## The cause the next recorded change is filed under; set around a block of
## rewards, cleared after.
var _cause := ""

## Experience: earned from stages, events and laws (a stage's win_delta_xp),
## and spent in the Office on Rhetoric Training, level unlocks, staff, backings
## and some shop items. `last_xp_gained` is what the stage just finished paid.
## Lifetime XP earned (spending never lowers it) is `xp_earned_total`.
var xp := 0
var last_xp_gained := 0

## What the player owns, and what they are taking in.
##
## `owned_cards` starts as the Starter twelve and grows as XP is spent.
## `deck` is the subset carried into a battle — a fixed size, so unlocking a
## card means leaving another out. That trade is the whole point of the deck
## screen; without it an unlock would be a free upgrade.
##
## `owned_modifiers` is the organisations' backing bought with Funds. Held
## for the run rather than the level, like standing.
var owned_cards: Array[String] = []
var deck: Array[String] = []
var owned_modifiers: Array[String] = []

## Cosmetic packages (2026-09-28): purely decorative, bought with Funds/XP.
## `owned_cosmetic_packages` is what's been bought; `active_cosmetics` is
## what's currently equipped, independently per slot —
## { CosmeticPieces.OUTFIT/BACKGROUND/MUSIC : package_id }. A slot missing
## from the dictionary, or set to "", means Default (the base game look).
## See CosmeticPieces.gd, ArtLoader.gd's variant axis, Audio.gd's music
## override.
var owned_cosmetic_packages: Array[String] = []
var active_cosmetics: Dictionary = {}

## The inventory: shop items (SHxx) held and how many of each, e.g.
## { "SH04": 2 }. Filled by buying in the Office's Supplies shop and by an
## Office Hours visitor's reward; emptied one at a time by the Use button in
## the Office or during a stage. See design/proposals/inventory.md.
var inventory: Dictionary = {}
## Uses left on each held copy (Cameron, 2026-11-16): { item_id: [uses_left, ...] },
## one number per copy, fewest first, kept in step with `inventory` (see
## ItemUses and `item_copies`). An id missing here has full-use copies.
var item_uses: Dictionary = {}

## How many of each item have been bought during the current level. An
## item's Purchase Limit is checked against this; it resets when a level
## concludes, win or loss.
var shop_bought_this_level: Dictionary = {}

## A Rhetoric Training draw in progress: { item_id, card_id, look, seen }.
## Empty when none is. Saved, so quitting the app with a card on screen
## brings the same card back rather than a fresh draw — see
## offer_random_card().
var card_draw: Dictionary = {}

## Stage effects waiting for the next stage — an item with Duration "Stage"
## used in the Office. { "ENERGY": 1, ... }; handed to that stage's setup and
## then cleared (take_item_bonuses_for_stage()).
var pending_stage_bonuses: Dictionary = {}

## Stage effects waiting for the next LEVEL — an item with Duration "Level"
## used in the Office. They become level_bonuses when that level begins.
var pending_level_bonuses: Dictionary = {}

## Stage effects active for every stage of the level in progress: a level
## buff used in the Office before it, or one used mid-stage (which covers the
## rest of the level). Cleared when the level concludes.
var level_bonuses: Dictionary = {}

## Exhaustion (2026-12-21, Cameron): hours that ran past the end of this week's work or weekend pool, counted until the week ends.
var week_overtime: int = 0
## True through the week after one that ran over (see go_home): every stage starts with less energy. Never shown while it applies.
var exhausted: bool = false

## Item effects that last a number of game-clock units from use (the Shop
## tab's Duration Units, 2026-10-18): [{"bonuses": {token: amount},
## "expires_at": clock}]. Merged into every stage's item bonuses until they
## run out (take_item_bonuses_for_stage()). Saved.
var timed_bonuses: Array = []

## { mod_id: the clock at which that bought backing lapses } for backings with
## a Duration Units (the Modifiers tab). Saved; a lapsed backing leaves
## owned_modifiers and can be bought again (_expire_modifiers()).
var modifier_expires: Dictionary = {}

## Where the player stands with each organization (boosters.json), by booster
## ID. Pleasing one with an answer, a vote, a law or a kept promise raises it;
## it is held between levels and drifts back toward where it started when
## neglected (see _apply_week_decay()) — unlike the pleased list, which lasts
## one level.
var booster_standing: Dictionary = {}

## What the last finished level did to those, e.g. { "BO08": 5 }.
var last_booster_change: Dictionary = {}

## Where the player stands with each of the 5 audience segments, by segment
## ID (SG01-05). Starts at that segment's "Initial Favorability %" from
## segments.json and is held between levels, the same way booster_standing
## is. This is a DIFFERENT number from a card's "segment_share" (how much of
## a STAGE's audience is a given segment — CardResolver.segment_share(),
## static per-stage data) or a modifier's audience trigger (MetaRules.
## active_modifiers(), same static per-stage data) — those two read
## stages.json's segment_mix and are unrelated to this. This is the
## PERSISTENT sentiment score Staff tier rewards move (Ledger.gd / Staff
## section; a reward's SGxx target lands here).
var segment_favorability: Dictionary = {}

## What the last staff hire/upgrade did to those, e.g. { "SG03": 2 }.
var last_segment_change: Dictionary = {}

## Where the player stands with each of the six real-world parties, by
## party name (parties.json's own "name" — the same string opponents.json/
## player.json already carry in their "party" column). National Assembly
## Floor Voting (ST23) is the first stage to move more than one at once.
##
## The player's OWN party is a special case: rather than a second number to
## keep in sync, party_favorability() reads that party's live entry
## straight out of `meta["Party support"]` — the existing sanban variable
## IS that party's favorability, per Cameron's "the existing party favor
## will feed into the player character's party". Only the other five
## parties actually live in this dictionary.
var party_standing: Dictionary = {}

## How each party saw the player when this week began, { party id: opinion }: the new week's report shows what moved since (2026-12-28).
var party_opinion_week: Dictionary = {}

## What the last Floor Vote did to those, e.g. { "Keizaijiyuutou": -3 }.
var last_party_change: Dictionary = {}

## Who is hired into each of the three Staff roles, and at what tier:
## { "Policy Research Assistant": { "staff_id": "SF04", "tier": 1 }, ... }.
## A role with no entry is vacant, either because nobody has ever been
## hired into it or because its hire was fired (see staff_fired below and
## fire_staff()) — see Ledger.gd's Staff section and
## hire_staff()/upgrade_staff()/fire_staff().
var staff_hired: Dictionary = {}

## Extra staff beyond each role's primary (Cameron, 2026-11-08): { role: [
## {"staff_id", "tier"}, ... ] }. `staff_hired[role]` stays the PRIMARY, the one
## person every scene, notice and item bonus reads; these are the others, who
## pay rank rewards and may speak in stage transitions. Saved.
var staff_extra: Dictionary = {}
## How many times the staff slot item was bought: each purchase adds one place
## to every role. Saved.
var staff_slot_buys := 0

## Every staff_id ever fired this run, { "SF04": true, ... }. Firing costs a
## severance (Ledger.staff_firing_cost()) and is permanent, Cameron's call,
## 2026-09-25 (design/proposals/staff_firing.md): a fired candidate never
## appears hireable again for the rest of this run, so the Recruitment shop
## checks this before listing anyone as a candidate.
var staff_fired: Dictionary = {}

## Staff wages and Loyalty (Cameron, 2026-11-16; StaffLoyalty.gd). All keyed by
## staff_id. Loyalty is 0 to 100; invested is everything paid for the person
## (hire plus upgrades), the base of their weekly wage; weeks counts weeks
## worked. `staff_quit` lists people who resigned: like the fired, they never
## return. `staff_raise_pay` and `staff_thanked` last one week.
## `staff_week_tasks` holds this week's Loyalty from daily tasks (StaffTasks.gd).
## `staff_last_week` keeps the last week-end breakdown for the profile.
var staff_loyalty: Dictionary = {}
var staff_invested: Dictionary = {}
var staff_weeks: Dictionary = {}
var staff_quit: Dictionary = {}
var staff_raise_pay: Dictionary = {}
var staff_thanked: Dictionary = {}
## One-time item gifts from staff ranks ("+1 of SH04"), keyed "SF22:0": given once
## per person per rank for the whole run, so firing, rehiring or losing a rank
## and buying it again never hands the item over twice.
var staff_item_gifts: Dictionary = {}
var staff_week_tasks: Dictionary = {}
var staff_last_week: Dictionary = {}

## The daily staff tasks (Cameron, 2026-11-16; StaffTasks.gd). `staff_day_key`
## is the calendar day the pool belongs to (-1 = none drawn); the pool is the
## day's offered tasks; the plan is { staff_id: [task uid, ...] }; once
## confirmed the plan is locked and is applied when the day ends. A day that
## is skipped over (a long level) goes out of effect with no rewards or
## penalties. `staff_day_delegated` holds blocks an event used from a person's
## day; `staff_full_days` counts days in a row a person's bar was full;
## `staff_week_work` is the week's settled days added up (StaffWeek), waiting for the new week's report.
## `staff_week_bills` is how bills moved Loyalty this week, and `staff_bill_leans` what each bill's lean already did (RunStaffBills).
var staff_day_key := -1
var staff_day_blocks_total := 8
var staff_day_pool: Array = []
var staff_day_plan: Dictionary = {}
var staff_day_confirmed := false
var staff_day_delegated: Dictionary = {}
var staff_full_days: Dictionary = {}
var staff_week_work: Dictionary = {}
var staff_week_bills: Array = []
var staff_bill_leans: Dictionary = {}
## Items given to staff for the day: { staff_id: item_id }, at most one each.
## They are only used up when the day is confirmed.
var staff_day_items: Dictionary = {}
## Changes to the next task pools left by items and events (Cameron,
## 2026-11-16): { family (or "MAX"), amount, draws_left, label }, each applied to
## the next `draws_left` pools drawn. `staff_office_items` are the items in the
## Office box (up to Balance "Staff: Office Box Slots", two), each used up (and
## turned into one of these) when the day is confirmed.
## `staff_day_reasons` and `staff_day_max` say why today's pool looks as it does.
## `staff_taste_known` marks people whose gift taste has been found out.
var staff_pool_mods: Array = []
var staff_office_items: Array[String] = []
var staff_day_reasons: Array = []
var staff_day_max := 0
## The task-count changes today's pool was drawn with, kept so a reshuffle (the
## Priority Inbox) can draw it again, and how many times that has happened today.
var staff_day_adds: Dictionary = {}
var staff_day_shuffles := 0
## What an Office item used on the Staff Assignments screen just did (shown once; not saved).
var staff_use_notes: Array = []
var staff_taste_known: Dictionary = {}
## What the gifts given at the last confirm did (shown once; not saved).
var staff_gift_notes: Array = []
## The same gifts as scenes, so the Office can show who got what: [{"staff_id", "item_id", "text"}] (shown once; not saved).
var staff_gift_scenes: Array = []

## Level IDs the player has paid XP to unlock — only meaningful once
## rules.json's "level_gating_enabled" is true. A level whose relevant
## unlock_cost_* is already 0 does not need an entry here to be playable; see
## Ledger.is_level_unlocked().
var levels_unlocked: Array[String] = []

## How many levels have been FINISHED so far this run — win or loss both
## count. [DEFAULT] The workbook's own note on levels.json's cooldown column
## reads "# of OTHER LEVELS TO PLAY before this level is available to play
## again", and "play" most naturally means "finish", not "specifically win",
## so a loss burns down a cooldown exactly like a win does. If that reading
## is wrong, this is the one line to change (see Ledger.level_cooldown_remaining).
var levels_completed_count: int = 0

## { level_id -> the levels_completed_count value at the moment it last
## finished }. A level with no entry has never been finished and so is never
## on cooldown, no matter what its cooldown number says.
var level_last_completed_at: Dictionary = {}

## { level_id -> the game clock (time_units) when it last finished }. This is
## what a level's cooldown is measured against (2026-10-18; it used to count
## other levels played). Saved; cleared on a new run.
var level_cleared_units: Dictionary = {}

## The game-clock reading at which decay last ran; decay runs every Decay
## Interval units from here (_apply_time_decays()). Saved.
var last_decay_at := 0

## Organizations whose standing moved (other than by decay) since decay last
## ran -- the "dealt with" test for neglect decay. Saved.
var booster_moved_in_period: Dictionary = {}
var _decaying := false

## { level_id -> how many times that level has been WON }, unlike levels_
## completed_count above — this only counts a win, not any finish, and it's
## per level rather than one running total. "Your Record"'s own level-by-
## level tally; a level's own tier total is derived from this at display
## time (OfficeScreen._show_record()) rather than kept as a second counter.
var levels_cleared: Dictionary = {}

## How many of Staff's highest_tier steps are open to hire from, 0 at a
## fresh run (SF01/SF08/SF15, the three highest_tier-0 candidates, are the
## only ones hireable). the Staff Training Consultancy Session (SH12) raises
## this by 1 — Ledger.staff_hire_refusal() is where it actually gates a
## candidate.
var staff_recruitment_tier: int = 0

## Added to rules.json's own "funds_starting_cap" every time Funds is
## clamped (see _sanban_row()) — the Fund Limit Increase Petition (SH13) raises
## this by its own funds_cap_increase (100,000) each time it's bought.
##
## Redesigned 2026-10-04 (Cameron, from a playtest report that the cap
## "is not applied by default"): the EFFECTIVE cap used to just be
## sanban.json's own Funds "max" (1,000,000) with this bonus added on top
## — meaning a fresh run already sat at the full 1,000,000 ceiling before
## buying anything, and every petition after that pushed the cap
## PAST 1,000,000 with nothing to stop it. Now funds_starting_cap
## (100,000) is the real starting point, this bonus ratchets it up from
## there, and the sanban "max" is read as the one hard ceiling neither
## number is ever allowed to cross — see _sanban_row()'s own mini() call.
var funds_cap_bonus: int = 0

## Campaign Pressure (Difficulty.gd): "relaxed", "standard" or "harder". Chosen at
## New Game, raised but never lowered, saved with the run.
var difficulty: String = "standard"

## Leftover gaffes added up over the run (P21 phase B: one total; Blunders decides what the thresholds cost), the Blunders! so far, the Blunder! cards
## waiting for the player ({id}), the accusations they left (recorded only; phase D turns them into cards) and the counter that seeds each roll.
var gaffe_total := 0
var blunder_count := 0
var blunder_cards: Array = []
var accusations_pending: Array = []
var blunder_rolls := 0
## Rumor! and Scandal! (P21 phase D, 2026-11-29): the accusation waiting on a card (drawn once and saved, so a reload shows the same card), the Rumors the
## player let stand with their days to grow, {claim_id: day lodged} for the repeat window, and the counter that seeds each draw.
var accusation_card: Dictionary = {}
var accusations_open: Array = []
var claim_history: Dictionary = {}
var accusation_counter := 0
## Extra deck slots bought (SH34-style items, Shop "Deck Size Increase";
## Cameron, 2026-10-31), and how many times such an item has been bought.
var deck_size_bonus: int = 0
var deck_expansions: int = 0


# ---------------------------------------------------------------------------
# Crisis triggers (CLAUDE.md §8) — Town Hall, Steering Committee, funding
# freeze, and lifetime win/loss/gaffe tracking. Wired 2026-09-25.
# ---------------------------------------------------------------------------
# Each "_active" flag tracks whether the trigger is CURRENTLY in its zone,
# not merely whether the condition is true this instant — that distinction
# is the whole mechanism (see _check_crisis_triggers()): a trigger fires
# once on the way IN and stays quiet, even while its condition keeps
# holding, until the player crosses back OUT. Cameron, 2026-09-25: losing
# the Town Hall while Jiban is still low must not immediately queue another
# one. Persisted, so this holds across levels, not just within one.

## Whether a Town Hall (ST05) is currently the queue's business — set the
## moment MetaRules.town_hall_triggered() first turns true, cleared the
## moment Jiban rises back above its threshold.
var town_hall_active := false

## How many times each person (an OPxx opponent or a VIxx visitor) has been
## seated against the player this run -- PeopleDraw leans the next draw toward
## whoever has been met least, so the same face can return but rarely back to
## back (Cameron, 2026-10-13). Saved; cleared on a new run.
var faced_people: Dictionary = {}

## visitor_id -> the question IDs that visitor has asked this run, so a visitor who
## returns is asked something new until every question that applies has been asked
## (QuestionRotation, Cameron 2026-12-20). Saved; cleared on a new run.
var visitor_questions_asked: Dictionary = {}

## Opponents and visitors the player has met once (id -> true), for the Characters list
## in Administration (CharacterCodex). Filled where a person actually appears (a bout, a transition, Office Hours,
## a visit, a trade), not at level start, so no one is spoiled.
var met_characters: Dictionary = {}

## The run's statistics (2026-11-25, Cameron): suits played, items used, people met and how often, venues gone to, promises kept and
## broken, and how stages were won. RunStats.gd counts them; StatsReport turns them into the Administration screen and the exported
## report. Saved with the run, cleared by New Game. Gaffes are read from `lifetime_gaffes` and each activity's count from
## `venue_activity_totals`, which the run already keeps.
var run_stats: Dictionary = RunStats.fresh()

## Who spoke at the last stage transition and which lines this level has
## already heard ({"speaker": id, "lines": {key: true}}), so the next one can
## avoid repeating them (2026-11-02). Not saved; cleared when a level begins.
var transition_memory: Dictionary = {}

## The opponent lines this level has already heard ({line text: order said}),
## so OpponentCues can pick an unused one first (2026-11-04, Cameron). Not
## saved; cleared when a level begins.
var opponent_lines_said: Dictionary = {}

## The same for what the player has said ({line text: order said}), so CardCues
## picks a line not yet said this level first (2026-12-02, Cameron's content-
## balance review: player lines repeated about one time in five). Not saved;
## cleared when a level begins.
var player_lines_said: Dictionary = {}

## Same shape, for the Party Steering Committee check-in (ST22).
var steering_committee_active := false

## The game clock (2026-10-18): units of time that have passed this run.
## Finishing a stage adds that stage's Time Units (Stages tab; blank = 1).
## Saved; cleared on a new run. Never shown to the player (TimeClock.gd).
var time_units := 0

## The week calendar (WeekCalendar.gd, 2026-10-23): { week, phase, hours }.
## Saved; cleared on a new run. Time units keep counting every hour too.
var calendar: Dictionary = WeekCalendar.fresh()

## Where the player is standing (two offices, 2026-11-20): Offices.CAPITOL or Offices.DISTRICT. Its own saved
## field, not part of `calendar` (WeekCalendar.normalized() would drop it on load). A save without it loads at
## the Capitol.
var office_location: String = Offices.CAPITOL
## The alignment bars the player has opened by landing abroad, and the week each international moment last happened (RunBars).
var alignment_bars: Dictionary = {}
var bar_moments_seen: Dictionary = {}
## The rooms on a home topic that have moved a bar: each does so once a game (2026-12-26, Cameron).
var bar_rooms_counted: Array[String] = []
## What waits at the bars' extremes (2026-12-24, Cameron; RunExtremes has its shape).
var bar_extremes: Dictionary = {}
## While a level with built-in trips is in progress: { "start": office, "trips": n }. The trips' hours were spent
## when the level began; the player ends at the other office after an odd number of trips.
var level_travel: Dictionary = {}
## The train encounter the last trip brought, until the Office has shown it (not saved).
var travel_encounter: String = ""

## Scales decay steps while the week-end decay runs; 1.0 the rest of the time.
var _decay_scale := 1.0

## Party dues (PartyDues.gd, 2026-10-23): the Funds earned Monday to Friday this
## week (the share that adds to the dues), and the balance carried over from
## weeks the dues were not paid in full. Both saved; cleared on a new run.
var week_funds_earned := 0
var dues_balance := 0

## Name awareness (2026-10-23): how many people know the player, in their
## district and nationally, 0 to 100 each. Saved; cleared on a new run.
## `last_awareness_change` is the last stage's own movement, not saved.
var awareness: Dictionary = {"district": 0, "national": 0}
var last_awareness_change: Dictionary = {}

## Consecutive weeks each Week-end awareness effect has held { effect_id: n }.
var awareness_streaks: Dictionary = {}

## Election strength (ElectionStrength.gd, 2026-10-23): a slow stock from 0 to 100,
## and the lifetime XP earned (spending XP does not lower it). Both saved.
var election_strength := 0.0
var xp_earned_total := 0

## The campaign fund (P20, 2026-11-26): a ledger apart from Funds that pays for campaign costs, and campaign capital: Political Capital (XP) spent
## at the Campaign Office, which fades a little each week. Both feed election strength. Saved with the run.
var campaign_fund := 0
var campaign_capital := 0
## Venues a Decision Scene has opened (Venues tab Unlock `scene`), by ID: the Campaign Office VN10 opens on 18.11.01.
var venues_opened: Array = []

## Events (EventEngine.gd, 2026-10-23): the clock when each event last happened,
## the levels an event has revealed, and whether a random event may arrive the
## next time the Office opens (not saved).
var event_last_at: Dictionary = {}
## event_id -> {count: times shown this run, last_day: the day number it last showed}, for Is Repeatable and Repeat Duration Gap.
var event_fire_log: Dictionary = {}
var discovered_levels: Array[String] = []
## Dated events already played (2026-10-23).
var dated_events_done: Array[String] = []
## Decision! scenes already answered (2026-11-21): {scene_id: {"day": day number, "choice": letter}}. A follow-up counts its
## Delay from "day" and may need the earlier "choice" (DecisionScenes.gd).
var decision_log: Dictionary = {}
## What answered Decision! scenes have started but the player has not yet played (2026-11-21, phase 3): [{"kind", "id", "scene_id"}]
## for kinds level, stage and vote. The Office offers the first each time it opens, until its level is begun.
var pending_activations: Array = []
## The one-stage level a stage or vote activation is playing, kept so a save mid-level can rebuild it (DecisionScenes.ad_hoc_level).
var scene_runtime: Dictionary = {}
## Whip scenes (P15, 2026-11-23): who whips the player in a scene picked by Party support, {scene_id: opp_id}, fixed when the scene
## first opens so its card, its stage and a reloaded game agree; and the locks lost whip fights put on a vote,
## {bill_id: [{"choice", "by", "scene_id"}]} (WhipPick.resolve).
var whip_picks: Dictionary = {}
var whip_locks: Dictionary = {}
## Capitol venues (P16, 2026-11-23): the run's own number, which (with the day and the venue) deals each venue's lines so a reload does
## not reshuffle them; per venue the day's dealt set and how many were heard {venue_id: {"day", "dealt", "heard", "dry"}}; the Once lines
## already heard {line_id: true}; and the rhetoric tips held (RhetoricTips.gd). An old save has none of them and starts with none.
var run_seed := 0
var venue_days: Dictionary = {}
var venue_heard_once: Dictionary = {}

## The performers heard on the Sapporo Stage: {character ID: {"day": the last day one of their CDs came out, "cds": [item IDs sold at the
## Marketplace since]}} (RunMusic, 2027-01-01).
var songs_heard: Dictionary = {}
## The performers watched on the Sapporo Stage: {character ID: {"day": the last day watched, "count": days watched}}. A Library page with the
## Unlock "performance" grows with it (Codex, 2027-01-02).
var performances_watched: Dictionary = {}
## The parties' cards (RunPartyCards, 2027-01-01): bill votes cast on each party's side {party ID: votes}, the whip's Directives met, and the
## cards given for good (card IDs; each is given once in a run). party_gifts holds the cards earned and not yet handed over (card IDs, oldest first).
var party_votes: Dictionary = {}
var directives_met: int = 0
var party_cards_given: Array[String] = []
var party_gifts: Array[String] = []
## Costed venue activities (2026-11-24): {activity_id: {"day", "count"}} uses today, {activity_id: uses ever}, and the staff hours the
## Library gave today ({"day", "hours"}; the staff day reads them only while "day" is today).
var venue_activity_log: Dictionary = {}
var venue_activity_totals: Dictionary = {}
## The Library's Codex (P18, 2026-11-24): {doc_id: {"day", "read"}} for the documents found, and the Room files the reference desk made
## ({stage_id: {"day", "level_id", "reading", "read"}}; each shows only while a tip for its stage is held).
## Overheard lines (2026-11-25): moves since the last one, how many have come up (the seed of the next wait), and the last few line IDs.
## Seats and meals (2026-11-25): lunches taken, which makes each visit's three seats and its luck its own and is saved with the run.
var venue_choice_rolls := 0
var overheard_moves := 0
var overheard_fired := 0
var overheard_recent: Array = []
var codex_found: Dictionary = {}
var room_files: Dictionary = {}
var staff_activity_hours: Dictionary = {}
var held_tips: Array = []
## The after-hours trip the staff made for a Mandatory scene when it opened (not saved): {"xp": cost, "place": office}, or {}.
var last_evening_trip: Dictionary = {}
## What the whip stage that just ended did to the vote (not saved): WhipPick.resolve's answer, or {} when it was won or not a whip.
var last_whip_lock: Dictionary = {}
## Promises owed (Promises.gd, 2026-10-31): records made by a choice's
## "Promise ..." commitment, kept from the Office's Promises panel.
var promises: Array = []
## Promises broken since the Office last said so, for its popup.
var promises_broken_unseen: Array = []
## A running number for promise IDs.
var promise_serial := 0
## The clock when the level in progress began, or -1 between levels. Promise
## nothing is broken while it is set, and a promise made during the level starts its clock when the level ends
## (Promises.start_clocks_after_level()); other promises keep counting through the level. Saved.
var level_clock_started := -1
## Why the last patron or drafted level could not start on the calendar, as a
## sentence; "" when the reason was something else. Not saved.
var last_level_start_refusal := ""
## Follow-up events a choice scheduled (2026-10-31): [{event_id, due_at}], each
## shown at the first Office visit on or after its time.
var scheduled_events: Array = []

## The broken promise the event on the Office's card is about (RunBrokenPromises): {org, person, accuser_id, occasion, what}.
var promise_scene: Dictionary = {}
var event_roll_due := false

## A dinner or walking tour in progress (HostedEvent.gd): { hosted_id, org, roster,
## hours, results: {step: [scored]}, tags: {step: [tag lists]} }. Not saved.
var hosted_session: Dictionary = {}

## Special Levels waiting on a countdown or due: { trigger: {"armed_at": clock
## units} } (SpecialLevels.gd). Saved; cleared on a new run. An entry stays
## until that special level has been played, win or lose.
var special_levels: Dictionary = {}

## Set when an ordinary level finishes with a special level due: the Office
## starts it at once the next time it opens (take_forced_special()). Saved, so
## closing the app in between does not lose it.
var special_forced := false

## Same shape, for the Funding Freeze (M32) — tracked here purely to detect
## the edge for the Office alert; the freeze's actual enforcement
## (MetaRules.party_support_modifiers()) is checked live and needs no latch.
var funding_frozen_active := false

## News from the level just finished, for the Office to show once and
## forget. Saved (2026-11-19, Cameron's crisis-level review): it used to be
## left out like last_level_outcome, so closing the app between a stage and
## the Office lost a crisis warning for good; it is cleared the moment the
## Office has shown it. Each entry is
## {"kind": "town_hall"/"steering_committee"/"funding_freeze"/"gaffe_penalty",
## "edge": "entered"/"left"}.
var pending_trigger_alerts: Array[Dictionary] = []

## { stage_id: {"wins": N, "losses": N} }, lazily created per stage_id the
## first time it's played — keying by the real stage_id rather than some
## coarser category is what makes this track a stage type nobody has
## invented yet for free, with no code change needed when it arrives.
var stage_type_results: Dictionary = {}

## Every gaffe made, summed across every stage this run, this run's own
## final gaffe count each time (BattleState.gaffe at finish_stage()) —
## never reset mid-run, unlike a single stage's own gaffe meter.
var lifetime_gaffes := 0

## How many stages this run have been lost specifically to the gaffe
## meter filling, as opposed to the clock or any other loss reason.
var stages_lost_to_gaffes := 0

## Whether the one-time lifetime-gaffe penalty (Balance tab:
## gaffes_lifetime_penalty_threshold/_jiban_delta) has already fired.
## Lifetime gaffes never go back down, so unlike the three triggers above
## this never resets — it is a single event, not a zone.
var gaffe_penalty_applied := false

## Every bill_id the Floor Vote influence swing has flipped (§7.7), in the
## order they happened — "Your Record"'s own list. See record_bill_flip().
var bills_flipped_by_influence: Array[String] = []

## The statute book (2026-10-12): one entry per bill that came to a Floor
## Vote, passed or failed, in the order they were voted. See StatuteBook.gd
## for an entry's shape and record_floor_vote() for where it is written.
var statute_book: Array = []

## Patron Bills (2026-10-19). patron_requests: {patron_bill_id: {"status",
## "components", "amended", "tries"}} (statuses are PatronRequests.*);
## enacted_components: every component that has become law (Option A never
## offers one again); patron_runtime: the level in progress, {"patron_bill_id",
## "level"} ({} when none); patron_composed: {patron_bill_id: the composed bill
## and its components}, kept so the statute book can name a bill after the run
## is saved and reloaded.
var patron_requests: Dictionary = {}
var enacted_components: Array = []
var patron_runtime: Dictionary = {}
## Member visits of workbook levels (2026-12-15): {level_id: {"visit": {...}, "visit_2": {...}}},
## built the first time a level's Member Visit stage is expanded and cleared when a level begins,
## so the questions, rapport and result are saved with the run (see level_visit).
var level_visits: Dictionary = {}
## When each request's countdown began ({patron_bill_id: clock units}); a
## request shows once special_level_delay units have run (step 4).
## What the latest sponsored-bill vote did (empty otherwise); read once by the
## Floor Vote result and never saved.
## The organization/audience changes of the latest visitor answer, for the
## chip row. Not saved.
var last_visitor_effects: Array = []
var last_patron_outcome: Dictionary = {}

## What the vote just cast did to a promise about it, in words ("" when none was made). Read by the vote's result screen.
var last_promise_line := ""
## What the bill just decided did to the alignment bars and the donor groups, for the vote's result.
var last_law_lines: Array[String] = []
## The parties whose seats an election changed, {party_id: seats}; {} is the Assembly of 2018 (test version, 2026-12-27). Saved.
## Only a test start fills it so far (RunTestStart, "seats"); DataDB.seat_the_assembly puts it into the parties and the bills.
var assembly_seats: Dictionary = {}

## Draft a Bill (2026-10-19): the player's own bills as runtime patron rows
## ({id: row}), how many have been drafted, and the clock when the last was
## (-1 for never). Saved.
var patron_drafts: Dictionary = {}
var draft_counter := 0
var last_draft_at := -1
var patron_armed: Dictionary = {}
var patron_composed: Dictionary = {}

## Help and hindrance on the vote in front of the player (BillAssist), cleared
## when the vote has resolved. patron_news: {story key: clock units it runs
## until}; the Office ticker shows a line for each story running.
var bill_assist: Dictionary = BillAssist.empty()
var patron_news: Dictionary = {}

## The stance taken on this level's bill (2026-10-18, BillStance): {} when the
## level has no bill or no lean was picked; otherwise { "bill_id", "lean"
## ("Support"/"Oppose"), "cost": { booster_id: how much the win drift has taken
## from it this level }, "voted": bool }. Saved, so a resumed level keeps it;
## cleared when a level begins, ends or is abandoned.
var bill_stance: Dictionary = {}
## The answer to the level's one offer to amend its bill (2026-12-23), { "bill_id", "state" (Amendment's words) }; {} until it is given.
## Belongs to the level in progress. RunAmendment owns it.
var bill_amendment: Dictionary = {}

## The party whip's Directive for this week (2026-11-29, PartyWeeklyTarget): {} before the week's is rolled; { "week", "none": true } for a
## week with no row to give; otherwise the Directive itself. Saved, so a week in progress keeps its target and its starting standing.
var weekly_directive: Dictionary = {}


func _ready() -> void:
	protagonist_id = str(DataDB.player.get("player_id", ""))
	reset_meta()
	reset_booster_standing()
	RunWeekEnd.reset_segment_favorability(self)
	RunWeekEnd.reset_party_standing(self)


## A fresh run as `player_id`: every number back to its start. False, and
## nothing changes, when there is no such protagonist.
## Rewrites the live Balance and Shop numbers for the current tier.
func _apply_difficulty() -> void:
	Difficulty.apply_balance(DataDB.balance, DataDB.balance_base, difficulty)
	Difficulty.apply_shop(DataDB.shop, DataDB.shop_base, DataDB.balance_base, difficulty)
	RunCapital._sync_petition_price(self)


## Raises the pressure; never lowers it. False (nothing changed) when `tier`
## is not higher than the current one.
func raise_difficulty(tier: String) -> bool:
	if not Difficulty.can_raise_to(difficulty, tier):
		return false
	difficulty = tier
	_apply_difficulty()
	return true


## The Balance number for a Campaign Pressure lever under the current tier.
func pressure(lever: String, fallback: float) -> float:
	return Difficulty.number(DataDB.balance_base, difficulty, lever, fallback)


func start_new_run(player_id: String, pressure: String = "standard") -> bool:
	if not DataDB.use_protagonist(player_id):
		return false
	protagonist_id = player_id
	difficulty = pressure if Difficulty.is_tier(pressure) else Difficulty.STANDARD
	_apply_difficulty()
	_link_carry = {}
	level_runner = null
	last_level_outcome = ""
	mid_stage = false
	stage_checkpoint = {}
	# Left behind by the last run until 2026-12-23 (tests/test_new_run_is_clean.gd sweeps every saved field).
	pending_stage_result = {}
	level_pay_plan = {}
	beginner = {}
	week_overtime = 0
	exhausted = false
	staff_day_blocks_total = 8
	staff_day_max = 0
	vote_read = {}
	bill_stance = {}
	bill_amendment = {}
	level_visits = {}
	assembly_seats = {}
	DataDB.seat_the_assembly(assembly_seats)
	reset_meta()
	reset_booster_standing()
	RunWeekEnd.reset_segment_favorability(self)
	RunWeekEnd.reset_party_standing(self)
	faced_people = {}
	visitor_questions_asked = {}
	met_characters = {}
	run_stats = RunStats.fresh()
	office_location = Offices.normalize(DataDB.get_rule("start_office", Offices.CAPITOL))
	if office_location == Offices.EITHER:
		office_location = Offices.CAPITOL
	level_travel = {}
	awaiting_new_game = false
	run_is_live = true
	party_opinion_week = RunParties.opinions(self)
	grant_default_ui_style()
	RunCodex._codex_start(self)
	return true


## A run with no UI style picked owns and wears the default one free (Rules tab, default_ui_style: Woodblock). Called when a run
## starts and after a save loads; a run that already wears an owned style is left alone. New Game's pick replaces the default.
func grant_default_ui_style() -> void:
	var worn := str(active_cosmetics.get(CosmeticPieces.UI_STYLE, ""))
	if not worn.is_empty() and owned_cosmetic_packages.has(worn):
		return
	var wanted := str(DataDB.get_rule("default_ui_style", UiStyles.WOODBLOCK))
	var package_id := str(UiStyles.package_for(wanted if wanted in UiStyles.ALL else UiStyles.WOODBLOCK, DataDB.cosmetic_packages).get("package_id", ""))
	if package_id.is_empty():
		return
	if not owned_cosmetic_packages.has(package_id):
		owned_cosmetic_packages.append(package_id)
	active_cosmetics[CosmeticPieces.UI_STYLE] = package_id


# ---------------------------------------------------------------------------
# Saving
# ---------------------------------------------------------------------------
# One list of what a run is, used both ways, so a field added to the run and
# forgotten here is forgotten in both directions and caught by the round-trip
# test rather than half-saved.


const _SAVED_FIELDS := [
	"protagonist_id", "difficulty", "gaffe_total", "blunder_count", "blunder_cards", "accusations_pending", "accusation_card", "accusations_open", "claim_history", "accusation_counter", "blunder_rolls", "stage_checkpoint", "pending_stage_result", "level_pay_plan", "beginner", "last_level_outcome", "meta", "xp",
	"owned_cards", "deck", "owned_modifiers",
	"owned_cosmetic_packages", "active_cosmetics",
	"inventory", "item_uses", "shop_bought_this_level", "card_draw",
	"pending_stage_bonuses", "pending_level_bonuses", "level_bonuses", "week_overtime", "exhausted",
	"booster_standing", "segment_favorability", "party_standing", "party_opinion_week", "staff_hired", "staff_extra", "staff_slot_buys", "staff_fired", "staff_loyalty", "staff_invested", "staff_weeks", "staff_quit", "staff_raise_pay", "staff_thanked", "staff_item_gifts", "staff_week_tasks", "staff_last_week", "staff_day_key", "staff_day_blocks_total", "staff_day_pool", "staff_day_plan", "staff_day_confirmed", "staff_day_delegated", "staff_full_days", "staff_week_work", "staff_week_bills", "staff_bill_leans", "staff_day_items", "staff_pool_mods", "staff_office_items", "staff_day_reasons", "staff_day_max", "staff_day_adds", "staff_day_shuffles", "staff_taste_known", "vote_read",
	"levels_unlocked", "levels_completed_count", "level_last_completed_at", "levels_cleared", "level_cleared_units", "timed_bonuses", "modifier_expires", "last_decay_at", "booster_moved_in_period",
	"staff_recruitment_tier", "funds_cap_bonus", "deck_size_bonus", "deck_expansions",
	"town_hall_active", "steering_committee_active", "funding_frozen_active", "time_units", "calendar", "week_funds_earned", "dues_balance", "awareness", "awareness_streaks", "election_strength", "xp_earned_total", "campaign_fund", "campaign_capital", "venues_opened", "campaign_staff_hired", "campaign_staff_unlocked", "campaign_van_tier", "campaign_actions_week", "campaign_staff_weeks", "campaign_howto_seen", "campaign_banners_shown", "campaign_moments_week", "campaign_moment_open", "campaign_draw_day", "scene_cooldowns", "scene_colleagues", "campaign_challenges", "campaign_favors", "van_speech_done", "trims_done", "staff_mentored", "mentoring_uses", "pep_talk_uses", "staff_pepped", "rush_day", "suit_plays", "segment_debits", "decay_holds", "hold_streaks", "cap_calls_done", "awareness_paid_months", "funds_cap_petitions", "selection_results", "campaign_polls", "campaign_last_poll", "campaign_poll_parts", "campaign_poll_late", "campaign_office_opened_on", "rivals", "street", "election_results", "event_last_at", "event_fire_log", "discovered_levels", "dated_events_done", "decision_log", "pending_activations", "scene_runtime", "whip_picks", "whip_locks", "run_seed", "venue_days", "venue_heard_once", "songs_heard", "performances_watched", "party_votes", "directives_met", "party_cards_given", "party_gifts", "venue_activity_log", "venue_activity_totals", "staff_activity_hours", "overheard_moves", "overheard_fired", "overheard_recent", "venue_choice_rolls", "codex_found", "room_files", "held_tips", "special_levels", "special_forced",
	"stage_type_results", "lifetime_gaffes", "stages_lost_to_gaffes",
	"gaffe_penalty_applied", "bills_flipped_by_influence", "statute_book", "faced_people", "visitor_questions_asked", "met_characters", "run_stats",
	"bill_stance", "bill_amendment", "weekly_directive",
	"patron_requests", "enacted_components", "patron_runtime", "level_visits", "patron_composed", "patron_armed",
	"bill_assist", "patron_news", "patron_drafts", "draft_counter", "last_draft_at",
	"promises", "promises_broken_unseen", "promise_serial", "scheduled_events", "promise_scene",
	"level_clock_started", "pending_trigger_alerts", "office_location", "level_travel", "alignment_bars", "bar_moments_seen", "bar_rooms_counted", "bar_extremes",
	"assembly_seats",
]


## The run, as plain data.
func to_save() -> Dictionary:
	var saved := {}
	for field: String in _SAVED_FIELDS:
		var value: Variant = get(field)
		saved[field] = value.duplicate(true) if (value is Dictionary or value is Array) else value
	saved["level_runner"] = level_runner.snapshot() if level_runner != null else null
	return saved


## Puts a run from to_save() back. A field the save lacks (one written by an
## older build) keeps its fresh-run value rather than failing the load.
func load_save(saved: Dictionary) -> void:
	var player_id := str(saved.get("protagonist_id", protagonist_id))
	if not start_new_run(player_id):
		start_new_run(str(DataDB.player.get("player_id", "")))

	# An old save has no run number: one is made from what the save does hold, so its venue lines stay the same on every load.
	if not saved.has("run_seed"):
		run_seed = absi(("%s|%s" % [player_id, str(saved.get("time_units", 0))]).hash())
	for field: String in _SAVED_FIELDS:
		if not saved.has(field) or field == "protagonist_id":
			continue
		var current: Variant = get(field)
		var value: Variant = saved[field]
		if current is Array and value is Array:
			(current as Array).assign(value)   # keeps Array[String] typed
		elif current is Dictionary and value is Dictionary and field in _KEYED_BY_CURRENT_DATA:
			# A save from an older build lacks the newest entries (a new meta
			# variable, a new organisation), and one from a renamed workbook
			# has entries that no longer exist: start from the fresh run's
			# entries and take only the saved values for those.
			for key: Variant in (value as Dictionary):
				# Only a number replaces a number (audit E-05, 2026-11-16): a
				# hand-edited or damaged save once loaded the text "high" as a
				# standing.
				var saved_value: Variant = (value as Dictionary)[key]
				if (current as Dictionary).has(key) and (saved_value is int or saved_value is float):
					(current as Dictionary)[key] = saved_value
		elif typeof(current) == typeof(value):
			set(field, value)
	if not DataDB.seat_the_assembly(assembly_seats):
		assembly_seats = {}   # seats that no longer fit the parties: the workbook's
	calendar = WeekCalendar.normalized(calendar)
	run_stats = RunStats.normalized(run_stats)
	if not Difficulty.is_tier(difficulty):
		difficulty = Difficulty.STANDARD
	# A save from before the Office box had two places holds its one item under the old name.
	if not saved.has("staff_office_items") and not str(saved.get("staff_office_item", "")).is_empty():
		staff_office_items = [str(saved["staff_office_item"])]
	# A save from before the petition's price stepped up: the petitions already bought are what the cap bonus was made of.
	if not saved.has("funds_cap_petitions"):
		var per_petition := int(DataDB.get_shop_item("SH13").get("funds_cap_increase", 0))
		funds_cap_petitions = funds_cap_bonus / per_petition if per_petition > 0 else 0
	# A save from before Blunders had one tally per meter; the District one (the larger count) is the run's total.
	if not saved.has("gaffe_total") and saved.get("awareness_gaffe_tally") is Dictionary:
		gaffe_total = int((saved["awareness_gaffe_tally"] as Dictionary).get("district", 0))
	_apply_difficulty()

	RunPatron._register_saved_patron_bills(self)
	var runner: Variant = saved.get("level_runner")
	level_runner = LevelRunner.restored(runner) if runner is Dictionary else null
	if level_runner != null and level_runner.is_finished():
		level_runner = null
	if level_runner == null:
		patron_runtime = {}
	drop_stale_ids()
	grant_default_ui_style()
	RunPurchases.earn_past_city_looks(self)
	sanitize_loaded_run()


## Puts right whatever a loaded save can get wrong that the data can answer
## (audit E-05 and E-06, 2026-11-16): numbers outside their range, a negative
## clock, a deck of the wrong size. Returns how many things it changed, so a
## test can check it. A fresh, healthy save changes nothing.
##
## Funds over the CURRENT cap are left alone on purpose (see
## MetaRules.clamp_meta: a lowered cap must not take back what you hold); only
## the hard ceiling in the Sanban tab is enforced.
func sanitize_loaded_run() -> int:
	var changed := 0
	for variable: String in meta.keys():
		var row := DataDB.get_sanban(variable)
		if row.is_empty():
			continue
		var fixed := clampi(int(meta[variable]), int(row.get("min", 0)), int(row.get("max", 100)))
		if fixed != int(meta[variable]):
			meta[variable] = fixed
			changed += 1
	for table: Dictionary in [booster_standing, party_standing, awareness]:
		for key: String in table.keys():
			var fixed := clampi(int(table[key]), 0, 100)
			if fixed != int(table[key]):
				table[key] = fixed
				changed += 1
	for scalar: String in ["xp", "xp_earned_total", "time_units"]:
		if int(get(scalar)) < 0:
			set(scalar, 0)
			changed += 1
	# Staff from a save made before wages existed start with the usual
	# Loyalty and the price they cost; stored Loyalty stays inside 0 to 100.
	for member: Dictionary in RunStaffPay.staff_members(self):
		var id := str(member["staff_id"])
		if not staff_loyalty.has(id):
			staff_loyalty[id] = Levers.whole("staff_loyalty_start")
			changed += 1
		else:
			staff_loyalty[id] = clampi(int(staff_loyalty[id]), 0, 100)
		if not staff_invested.has(id):
			staff_invested[id] = StaffLoyalty.invested_for(DataDB.get_staff(id), int(member["tier"]))
			changed += 1
	return changed


## Brings the deck back to its legal size from cards the player owns, then
## from the opening recipe if that is not enough. Only used after a load that
## lost cards, so a saved deck of any other size is never touched.
func _refill_deck() -> void:
	var wanted := RunInventory.deck_size(self)
	if deck.size() > wanted:
		deck.resize(wanted)
	RunPartyCards.fill_deck(self)
	if deck.size() < wanted:
		deck = Ledger.opening_deck(DataDB.cards, DataDB.balance)


## Fields whose keys are fixed by the current workbook (see load_save()).
const _KEYED_BY_CURRENT_DATA := ["meta", "booster_standing", "party_standing"]


## Forgets anything a loaded run names that the current data no longer has:
## a card, modifier, level, staff member, shop item or cosmetic package that
## was renumbered or removed in a workbook update. Without this a stale ID
## reached the screens as a blank name. Returns how many entries were dropped
## (also reported once as a warning), so tests can check it.
func drop_stale_ids() -> int:
	var dropped := 0
	dropped += _keep_known(owned_cards, DataDB.get_card)
	var deck_dropped := _keep_known(deck, DataDB.get_card)
	dropped += deck_dropped
	if deck_dropped > 0 or deck.is_empty():
		_refill_deck()   # a deck that lost cards to a data update must stay a legal size (audit E-05)
	dropped += _keep_known(owned_modifiers, DataDB.get_modifier)
	dropped += _keep_known(owned_cosmetic_packages, DataDB.get_cosmetic_package)
	dropped += _keep_known(levels_unlocked, DataDB.get_level)
	for item_id: String in inventory.keys():
		if DataDB.get_shop_item(item_id).is_empty():
			inventory.erase(item_id)
			dropped += 1
	for role: String in staff_hired.keys():
		var hired: Variant = staff_hired[role]
		if not (hired is Dictionary) or DataDB.get_staff(str((hired as Dictionary).get("staff_id", ""))).is_empty():
			staff_hired.erase(role)
			dropped += 1
	for role: String in staff_extra.keys():
		var kept: Array = []
		for entry: Variant in (staff_extra[role] as Array):
			if entry is Dictionary and not DataDB.get_staff(str((entry as Dictionary).get("staff_id", ""))).is_empty():
				kept.append(entry)
			else:
				dropped += 1
		staff_extra[role] = kept
	for slot: String in active_cosmetics.keys():
		if str(active_cosmetics[slot]) not in owned_cosmetic_packages:
			active_cosmetics.erase(slot)
			dropped += 1
	for level_id: String in level_last_completed_at.keys():
		if DataDB.get_level(level_id).is_empty():
			level_last_completed_at.erase(level_id)
	for level_id: String in levels_cleared.keys():
		if DataDB.get_level(level_id).is_empty():
			levels_cleared.erase(level_id)
	for mod_id: String in modifier_expires.keys():
		if DataDB.get_modifier(mod_id).is_empty():
			modifier_expires.erase(mod_id)
	for level_id: String in level_cleared_units.keys():
		if DataDB.get_level(level_id).is_empty():
			level_cleared_units.erase(level_id)
	if not card_draw.is_empty() and (DataDB.get_card(str(card_draw.get("card_id", ""))).is_empty() \
			or DataDB.get_shop_item(str(card_draw.get("item_id", ""))).is_empty()):
		card_draw = {}
		dropped += 1
	# A deck emptied by the above is rebuilt from what the player still owns.
	if deck.is_empty() and not owned_cards.is_empty():
		var size := int(DataDB.get_balance("starter_deck_size", 15))
		for card_id: String in owned_cards:
			if deck.size() >= size:
				break
			deck.append(card_id)
	if dropped > 0:
		push_warning("GameState: dropped %d saved entries the current data no longer has." % dropped)
	return dropped


## Removes from `ids` every entry `lookup` finds nothing for; returns how
## many were removed.
func _keep_known(ids: Array[String], lookup: Callable) -> int:
	var kept: Array[String] = []
	for id: String in ids:
		if not (lookup.call(id) as Dictionary).is_empty():
			kept.append(id)
	var removed := ids.size() - kept.size()
	if removed > 0:
		ids.assign(kept)
	return removed


## Back to the starting standing in sanban.json.
func reset_meta() -> void:
	meta = BattleSetup.starting_meta()
	last_meta_change = {}
	last_meta_cause = {}
	xp = BattleSetup.starting_xp()
	last_xp_gained = 0
	funds_cap_bonus = 0
	deck_size_bonus = 0
	deck_expansions = 0
	reset_collection()
	reset_staff()
	reset_levels()
	reset_crisis_triggers()


## Every crisis trigger back to its rest state, and the lifetime counters
## back to zero, for a fresh run.
func reset_crisis_triggers() -> void:
	_reset_calendar_and_campaign()
	_reset_capital_uses_and_polls()
	_reset_events_and_venues()
	_reset_promises_and_counters()
	_reset_bills_and_patrons()
	DataDB.clear_runtime()


## The clock, the week, the dues, awareness and the election campaign (its staff, venues, banners and scenes).
func _reset_calendar_and_campaign() -> void:
	town_hall_active = false
	steering_committee_active = false
	time_units = 0
	calendar = WeekCalendar.fresh()
	week_funds_earned = 0
	dues_balance = 0
	RunAwareness.reset(self)
	weekly_directive = {}
	alignment_bars = {}
	bar_moments_seen = {}
	bar_rooms_counted.clear()
	bar_extremes = {}
	election_strength = 0.0
	xp_earned_total = 0
	campaign_fund = 0
	campaign_capital = 0
	venues_opened = []
	campaign_staff_hired = []
	campaign_staff_unlocked = []
	campaign_van_tier = -1
	campaign_actions_week = 0
	campaign_staff_weeks = {}
	campaign_howto_seen = false
	campaign_banners_shown = []
	campaign_moments_week = 0
	campaign_moment_open = ""
	campaign_draw_day = -1
	scene_cooldowns = {}
	scene_colleagues = {}
	campaign_challenges = []
	campaign_favors = []
	van_speech_done = false


## What Political Capital has bought so far (its repeat prices and holds), and the selection, poll and election results.
func _reset_capital_uses_and_polls() -> void:
	trims_done = 0
	staff_mentored = {}
	mentoring_uses = 0
	pep_talk_uses = 0
	staff_pepped = {}
	rush_day = -1
	suit_plays = {}
	segment_debits = {}
	decay_holds = []
	hold_streaks = {}
	cap_calls_done = []
	awareness_paid_months = {}
	funds_cap_petitions = 0
	RunCapital._sync_petition_price(self)
	selection_results = []
	campaign_polls = []
	campaign_last_poll = -1
	campaign_poll_parts = []
	campaign_poll_late = 0
	campaign_office_opened_on = -1
	rivals = {}
	street = {}
	election_results = []


## Events, Decision! scenes, the run's seed, and what the Capitol venues and the Library remember.
func _reset_events_and_venues() -> void:
	event_last_at = {}
	event_fire_log = {}
	discovered_levels = []
	dated_events_done = []
	decision_log = {}
	pending_activations = []
	scene_runtime = {}
	whip_picks = {}
	whip_locks = {}
	last_evening_trip = {}
	run_seed = randi()
	venue_days = {}
	venue_heard_once = {}
	songs_heard = {}
	performances_watched = {}
	party_votes = {}
	directives_met = 0
	party_cards_given = []
	party_gifts = []
	venue_activity_log = {}
	venue_activity_totals = {}
	staff_activity_hours = {}
	venue_choice_rolls = 0
	overheard_moves = 0
	overheard_fired = 0
	overheard_recent = []
	codex_found = {}
	room_files = {}
	held_tips = []


## Promises, timed bonuses, special levels, alerts and the lifetime counters.
func _reset_promises_and_counters() -> void:
	promises = []
	promises_broken_unseen = []
	promise_serial = 0
	level_clock_started = -1
	scheduled_events = []
	promise_scene = {}
	last_promise_line = ""
	last_law_lines = []
	hosted_session = {}
	event_roll_due = false
	last_decay_at = 0
	booster_moved_in_period = {}
	timed_bonuses = []
	modifier_expires = {}
	special_levels = {}
	special_forced = false
	funding_frozen_active = false
	pending_trigger_alerts = []
	stage_type_results = {}
	lifetime_gaffes = 0
	stages_lost_to_gaffes = 0
	gaffe_penalty_applied = false


## Bills passed or influenced, the laws on the books, and everything about patron bills and drafts.
func _reset_bills_and_patrons() -> void:
	bills_flipped_by_influence = []
	statute_book = []
	patron_requests = {}
	enacted_components = []
	patron_runtime = {}
	patron_composed = {}
	patron_armed = {}
	patron_drafts = {}
	draft_counter = 0
	last_draft_at = -1
	bill_assist = BillAssist.empty()
	patron_news = {}


## Every Staff role back to vacant, every firing forgotten, and recruitment
## back to only highest_tier-0 candidates.
func reset_staff() -> void:
	staff_hired = {}
	staff_extra = {}
	staff_slot_buys = 0
	staff_fired = {}
	staff_loyalty = {}
	staff_invested = {}
	staff_weeks = {}
	staff_quit = {}
	staff_raise_pay = {}
	staff_thanked = {}
	staff_item_gifts = {}
	staff_week_tasks = {}
	staff_last_week = {}
	RunStaffDay._staff_clear_day(self)
	staff_pool_mods = []
	staff_office_items = []
	staff_taste_known = {}
	staff_full_days = {}
	staff_week_work = {}
	staff_week_bills = []
	staff_bill_leans = {}
	staff_recruitment_tier = 0


## Every level back to locked-by-its-price and off cooldown.
func reset_levels() -> void:
	levels_unlocked = []
	levels_completed_count = 0
	level_last_completed_at = {}
	level_cleared_units = {}
	levels_cleared = {}


## Back to the opening collection and a freshly rolled opening deck.
##
## A new run needs no decisions before the first battle: the opening deck is
## every Starter card, and the deck screen is where the player changes it.
func reset_collection() -> void:
	owned_cards = []
	owned_cosmetic_packages = []
	active_cosmetics = {}

	# PLAYTEST SETTING, rules.json's own "open_card_collection" (moved off a
	# hardcoded source constant 2026-09-22, so this is a switch like every
	# other open decision rather than a line only a programmer can flip).
	# True hands the player every card in the workbook from the first
	# moment, so a session can try the whole slate without earning it —
	# Cameron asked for the XP and card economy to be left aside while he
	# prices xp_to_unlock by playing. Flip it false and the collection
	# starts at the opening tier again; nothing else changes, because the
	# Ledger still refuses anything unaffordable.
	var open: bool = DataDB.get_rule("open_card_collection", true)
	for card: Dictionary in DataDB.cards:
		if open or str(card.get("tier", "")) == Ledger.OPENING_TIER:
			owned_cards.append(str(card.get("card_id", "")))

	deck = Ledger.opening_deck(DataDB.cards, DataDB.balance)

	# opening_deck() fills past the opening tier from the suits above it (see
	# its own test, "the rest is filled from above") whenever there aren't
	# enough opening-tier cards to fill a deck. Whatever it picked has to be
	# owned too, or the very first deck of a run would contain cards the
	# collection screen says the player doesn't have.
	if not open:
		for card_id: String in deck:
			if not owned_cards.has(card_id):
				owned_cards.append(card_id)
	owned_modifiers = []
	inventory = {}
	item_uses = {}
	# A new run starts with the protagonist's own Starting Items (the Player
	# tab, 2026-10-30: a coupon and some drinks). Starting coupons are listed
	# there too (Cameron, 2026-10-31); the older Balance lever "Starting
	# Training Session Coupons" is no longer read (a cleanup candidate).
	var starting: Variant = DataDB.player.get("starting_items")
	if starting is Dictionary:
		for item_id: String in starting:
			if not DataDB.get_shop_item(item_id).is_empty():
				inventory[item_id] = int(inventory.get(item_id, 0)) + int(starting[item_id])
	shop_bought_this_level = {}
	card_draw = {}
	pending_stage_bonuses = {}
	pending_level_bonuses = {}
	level_bonuses = {}


# ---------------------------------------------------------------------------
# Daily staff tasks (Cameron, 2026-11-16). StaffTasks.gd holds the rules.


## The place an item goes: a person's staff_id, or OFFICE for the Office box.
const OFFICE_BOX := "OFFICE"


## Office items that act the moment they are used (the day's tasks are already
## delivered, so they cannot wait for the day to be confirmed): the Printer, the
## Shredder and the Priority Inbox. Each spends one use when it acts.
const INSTANT_EFFECTS := ["ADD_TASKS", "CLEAR_TASKS", "RESHUFFLE"]


## Replaces the deck, if the new one is legal.
func set_deck(chosen: Array[String]) -> String:
	var refusal := RunInventory.deck_refusal(self, chosen)
	if not refusal.is_empty():
		return refusal

	deck = chosen.duplicate()
	return ""


## Every organisation back to where it starts — its own "Starting Standing"
## column on the workbook's Boosters tab (`boosters.json`'s own
## `starting_standing`, Cameron's to write per organisation), or
## booster_standing.json's flat "start" for any booster that column leaves
## blank (2026-09-28: the flat 50 for every organisation read the same on
## the Backing screen whatever the group, so standing now differs per
## booster). A blank cell exports as JSON null, not 0 — the usual
## <null>-safe check, since a real "start at zero" has to stay possible.
func reset_booster_standing() -> void:
	booster_standing = {}
	last_booster_change = {}
	last_booster_cause = {}

	var start := int(DataDB.booster_standing.get("start", 30))
	for booster: Dictionary in DataDB.boosters:
		var own_start: Variant = booster.get("starting_standing")
		booster_standing[str(booster.get("booster_id"))] = start if own_start == null else int(own_start)


# ---------------------------------------------------------------------------
# The campaign (P20 phase B, 2026-11-26, Cameron). The rules are CampaignOffice, CampaignStaff, ElectionCycle and PartyAlignment; this is the
# run's side: the ledgers, the staff, the van, the week's count, what a button does and what the week's end settles.
# ---------------------------------------------------------------------------


const CAMPAIGN_VENUE := "VN10"


## The campaign staff hired (CampaignStaff members), the chain candidates a Campaign Moment! has found (phase C), the van's tier (-1 none), the
## actions taken this week, the weeks each hire has served, whether the how-to pages were shown, and the phase banners already shown.
var campaign_staff_hired: Array = []
var campaign_staff_unlocked: Array = []
var campaign_van_tier := -1
var campaign_actions_week := 0
var campaign_staff_weeks: Dictionary = {}
var campaign_howto_seen := false
var campaign_banners_shown: Array = []
## Campaign Moment! state (phase C): the Random scenes opened this week, the scene drawn and not yet answered, the day of the last draw, the last day each
## scene came, the colleague each scene's speaker was, the open challenges, the favors colleagues owe (nothing spends them yet) and whether a van speech
## has ever been given.
var campaign_moments_week := 0
var campaign_moment_open := ""
var campaign_draw_day := -1
var scene_cooldowns: Dictionary = {}
var scene_colleagues: Dictionary = {}
var campaign_challenges: Array = []
var campaign_favors: Array = []
var van_speech_done := false
## Phase D: the selection results ({cycle_id, strength, alignment, influence, score, outcome}), the poll history, the day of the last poll, the strength
## parts at the last poll, how many mustering and campaign polls were taken (to rotate the outlets), the day the Campaign Office opened (-1 while it has
## not), and the settled Election Days ({cycle_id, kind, seated}).
var selection_results: Array = []
## P21 phase A: what is held against this week's decay ("meter:<name>" or "org:<id>"), how many weeks in a row each has been held, the cap calls
## used (once each per run), the month each monthly awareness effect last paid, and how many Funds-cap petitions were bought (the price steps up).
## Cards played by suit in each calendar week ({week: {suit: count}}), the credibility spent that still weighs on each segment ({segment_id: debit}) (P21 phase C).
## P21 phase E: cards trimmed from the deck, who was mentored and given a pep talk this week, and the day of the Library's last rush request.
var trims_done := 0
var staff_mentored: Dictionary = {}
## How many mentoring sessions this run has used: each one makes the next cost more (Balance Mentoring Cost Multiplier; 2026-12-23).
var mentoring_uses: int = 0
## The same for pep talks (Balance Pep Talk Cost Multiplier).
var pep_talk_uses: int = 0
var staff_pepped: Dictionary = {}
var rush_day := -1
var suit_plays: Dictionary = {}
var segment_debits: Dictionary = {}
var decay_holds: Array = []
var hold_streaks: Dictionary = {}
var cap_calls_done: Array = []
var awareness_paid_months: Dictionary = {}
var funds_cap_petitions := 0
var campaign_polls: Array = []
var campaign_last_poll := -1
var campaign_poll_parts: Array = []
var campaign_poll_late := 0
var campaign_office_opened_on := -1
## The rivals' strengths (RunRivals) and the street campaign: the areas' warmth and what warmed them (RunStreet), both 2026-12-26.
var rivals: Dictionary = {}
var street: Dictionary = {}
var election_results: Array = []


# --- Ending a run ---


## A run that ends here (Not Selected or stepping aside): the same close as Resign. The save is deleted and nothing saves until a new run.
func end_run() -> void:
	RunLevel.resign_run(self)


# --- Political Capital upkeep (P21 phase A, 2026-11-26) -----------------------------------------------------------------------------------
# What the game calls XP is Political Capital (PC) on screen. At each week's end Political Capital, Party support and both awareness meters fade
# (PcDecay); the player can hold one meter or one organization back for a price, write off dues, and raise the Funds limit past the petition's ceiling.


const HOLD_METERS: Array[String] = ["Party support", "District awareness", "National awareness", "Constituency support", "Reputation"]


# --- Dues relief and the Funds limit -------------------------------------------------------------------------------------------------------


const CAP_PARTY := "party"
const CAP_FINANCE := "finance"


## What the campaign's inputs read right now (ElectionStrength.components()).
func election_inputs() -> Dictionary:
	var cfg := ElectionStrength.settings(DataDB.balance)
	var on_side := 0
	for id: String in booster_standing.keys():
		if int(booster_standing[id]) >= int(cfg["org_standing"]):
			on_side += 1
	var laws := 0
	for law: Dictionary in statute_book:
		if bool(law.get("passed", false)):
			laws += 1
	return {
		"district": int(awareness.get("district", 0)),
		"national": int(awareness.get("national", 0)),
		"constituency": int(meta.get("Constituency support", 0)),
		"org_share": float(on_side) / maxf(1.0, float(booster_standing.size())),
		"campaign_fund": campaign_fund,
		"capital": campaign_capital,
		"laws_passed": laws,
		"party_support": int(meta.get("Party support", 0)),
		"dues_overdue": dues_balance > 0,
	}


## Each input's points and maximum, for the Your Record page.
func election_parts() -> Array:
	return ElectionStrength.components(ElectionStrength.settings(DataDB.balance), election_inputs())


## What the inputs add up to right now (the strength grows toward this).
func election_potential() -> float:
	return ElectionStrength.potential(election_parts())


## At each week end the strength moves toward the potential, by at most the
## weekly cap.
func _update_election_strength() -> void:
	election_strength = ElectionStrength.step(election_strength, election_potential(),
		ElectionStrength.settings(DataDB.balance), election_phase()["phase"])


## Which phase of the election cycle today is in: {cycle_id, phase, player_runs} (ElectionCycle.phase_on).
func election_phase() -> Dictionary:
	return ElectionCycle.phase_on(WeekCalendar.today_number(calendar, RunCalendar.calendar_config(self)), DataDB.election_cycles)


# ---------------------------------------------------------------------------
# Events (2026-10-23, Cameron): bought or arriving on their own.


## Time spent outside a stage (an event): hours off the calendar and onto the clock.
func spend_hours(hours: int) -> void:
	if hours <= 0:
		return
	week_overtime += WeekCalendar.overflow(calendar, hours, RunCalendar.calendar_config(self))
	calendar = WeekCalendar.advance(calendar, hours, RunCalendar.calendar_config(self))
	_advance_clock(hours)


func event_context() -> Dictionary:
	var cfg := RunCalendar.calendar_config(self)
	return {"weekend": RunCalendar.in_weekend(self), "week_full": RunCalendar.work_week_is_full(self),
		"hours_left": WeekCalendar.hours_left(calendar, cfg),
		"funds": int(meta.get("Funds", 0)), "xp": xp, "now": time_units, "last_at": event_last_at, "fired": event_fire_log,
		"today": WeekCalendar.today_number(calendar, cfg),
		"default_cooldown": Levers.whole("event_default_cooldown_hours"),
		"district": int(awareness.get("district", 0)), "national": int(awareness.get("national", 0)), "dues_owed": dues_balance,
		"month": current_month(), "seasons": DataDB.rules.get("seasons", {}), "office": office_location,
		"place_types": DataDB.place_types_for(protagonist_id), "laws": RunStance.law_facts(self)}


## Today's calendar month, 1-12 (for seasonal levels and events).
func current_month() -> int:
	return int(WeekCalendar.civil_from_days(WeekCalendar.today_number(calendar, RunCalendar.calendar_config(self)))[1])


## True when a seasonal level or event (its Seasons cell) may show today.
func in_season(row: Dictionary) -> bool:
	return Seasons.in_season(row, current_month(), DataDB.rules.get("seasons", {}))


## The reserved choice letter a whip scene is remembered under when the player's party has no line on its bill: the scene never
## opens and never comes later.
const WHIP_SKIPPED_LETTER := "S"


# --- Reading a level's and an event choice's own cells ---


## The staff role an event choice hands the job to (its Delegate Role cell), or "".
static func event_delegate_role(choice: Dictionary) -> String:
	var raw: Variant = choice.get("delegate_role")
	return "" if raw == null else str(raw).strip_edges()


## The level an event choice starts (its Starts Level cell), or "" (2026-10-31).
static func event_choice_level(choice: Dictionary) -> String:
	var raw: Variant = choice.get("starts_level")
	return "" if raw == null else str(raw).strip_edges()


## True for a retired level (Levels tab, Retired = Yes, 2026-12-20): the row stays in the workbook but is never offered to the player.
static func is_retired(level: Dictionary) -> bool:
	return str(level.get("retired", "")).strip_edges().to_lower() == "yes"


## True for a level only an event can start (Levels tab, Event Only = Yes):
## it never shows in the Office's list.
static func is_event_only(level: Dictionary) -> bool:
	return str(level.get("event_only", "")).strip_edges().to_lower() == "yes"


# ---------------------------------------------------------------------------
# The week calendar (2026-10-23, Cameron). WeekCalendar.gd holds the rules;
# these are the run's own entry points.


## Time passing with no stage played (hours skipped at a week's end).
func _advance_clock(hours: int) -> void:
	time_units += maxi(0, hours)
	RunPurchases._expire_modifiers(self)
	RunPromises._break_overdue_promises(self)
	RunCrisis.check_crisis_triggers(self)


## The work week is over, finished or ended early on Friday: the weekend starts.
## Unused work hours still count as time passing (cooldowns keep running).
func end_work_week() -> void:
	if RunCalendar.in_weekend(self):
		return
	var moved := WeekCalendar.end_work_week(calendar, RunCalendar.calendar_config(self))
	calendar = moved["state"]
	_advance_clock(int(moved["skipped"]))


## "Pay Party Dues and Go Home": the weekend (played or not) ends and a new
## week begins on Monday. Standing and meta decay run here, once a week.
## Returns what the popup needs: { date }.
func go_home() -> Dictionary:
	if not RunCalendar.in_weekend(self):
		end_work_week()
	var directive_lines := RunDirective.settle_weekly_directive(self)   # first: the week's own work counts, before dues, awareness and decay move anything
	var dues := RunWeekEnd._settle_dues(self)
	RunStaffDay.staff_day_sync(self, true)   # the day being left counts if it was confirmed
	var staff_report := RunStaffDay._settle_staff_week(self)
	var awareness_lines := RunWeekEnd._apply_awareness_week_end(self)
	var bar_reports := RunBars.settle_week(self)   # paid for where each bar stood all week, before the week's decay
	var campaign_lines := RunCampaign._settle_campaign_week(self)
	_update_election_strength()
	RunRivals.step_week(self)   # the five rivals move once a week too, after the player does
	var day_before := RunCampaign.campaign_today(self)
	var moved := WeekCalendar.go_home(calendar, RunCalendar.calendar_config(self))
	calendar = moved["state"]
	_advance_clock(int(moved["skipped"]))
	campaign_lines.append_array(RunCampaign._campaign_after_election(self, day_before, RunCampaign.campaign_today(self)))
	RunWeekEnd._apply_week_decay(self)
	var decay_lines := RunCapital._apply_pc_and_meter_decay(self)
	RunCapital._recover_credibility(self)
	RunAccusations._grow_open_rumors(self)   # a Rumor! still open when its day comes becomes a Scandal! (it waits on a card)
	RunAccusations._fire_accusation_triggers(self)
	RunDirective.ensure_weekly_directive(self)   # the new week's Directive, from where the decay has left every organization
	RunCrisis.check_crisis_triggers(self)
	event_roll_due = true
	# Exhaustion: a week that ran over makes the next week's stages start with less energy; a week that did not clears it.
	exhausted = week_overtime >= Levers.whole("exhaustion_overtime_hours")
	week_overtime = 0
	var party_changes := RunParties.settle_week(self)
	return {"date": RunCalendar.calendar_date_text(self), "exhausted": exhausted, "dues": dues, "awareness": awareness_lines, "staff": staff_report, "campaign": campaign_lines, "decay": decay_lines, "directive": directive_lines, "bars": bar_reports, "parties": party_changes,
		"awareness_standing": awareness_standing_report.duplicate(true)}


# ---------------------------------------------------------------------------
# The party whip's weekly Directive (2026-11-29, Cameron). PartyWeeklyTarget holds the rules; this is the run's side of it.


## What the last week-end name-recognition pass did to standing, for the report to draw by amount: [{"amount", "ids", "line"}].
var awareness_standing_report: Array = []


## One press of Go on the Step out map (or To the tracks), for the statistics.
func record_venue_visit(venue_id: String) -> void:
	RunStats.bump(run_stats, "venues", venue_id)


## Notes that the player has met this opponent or visitor (Characters list).
## Safe to call again and again; blank ids are ignored.
func meet_character(id: String) -> void:
	if not id.is_empty():
		met_characters[id] = true
		# Each meeting counts once per stage in play, however often the person is drawn on screen (RunStats.note_met).
		RunStats.note_met(run_stats, id, RunLevel.stage_checkpoint_key(self) if level_runner != null else "")


# ---------------------------------------------------------------------------
# Standing Links: what is carried between changes (RunMeta follows them)
# ---------------------------------------------------------------------------


## Standing Links (2026-10-18). Leftover fractions of a point, per target, so
## small changes add up instead of vanishing.
var _link_carry: Dictionary = {}
## True while a link's own change is being applied (a followed change never
## starts another link) and during neglect decay.
var _links_suspended := false


# ---------------------------------------------------------------------------
# Reward lists
# ---------------------------------------------------------------------------


## The first organization a reward list raises, or "" (who a promise is owed to
## when its cell does not say).
static func _first_pleased_org(rewards: Variant) -> String:
	if rewards is Array:
		for entry: Variant in rewards:
			if entry is Dictionary and str(entry.get("target", "")).begins_with("BO"):
				var delta: Variant = entry.get("delta")
				var amount := float((delta as Dictionary).get("max", 0)) if delta is Dictionary else float(delta if delta != null else 0)
				if amount > 0:
					return str(entry["target"])
	return ""


# ---------------------------------------------------------------------------
# News on the Office ticker
# ---------------------------------------------------------------------------


## A story about the player's sponsored legislation starts running on the
## Office ticker for `news_ticker_units` clock units.
func record_news(key: String) -> void:
	patron_news[key] = time_units + Levers.whole("news_ticker_units")


## The stories still running (expired ones are dropped).
func active_news() -> Array:
	for key: String in patron_news.keys():
		if int(patron_news[key]) <= time_units:
			patron_news.erase(key)
	return patron_news.keys()


## What ticker rows and Office notices test their conditions against: the
## laws on the books, plus "news:<key>" for each story running.
func ticker_facts() -> Dictionary:
	var facts := RunStance.law_statuses(self)
	for key: Variant in active_news():
		facts["news:%s" % str(key)] = "active"
	# Today, for ticker lines gated to days or dates (OfficeTicker.calendar_met).
	var cfg := RunCalendar.calendar_config(self)
	facts["today"] = WeekCalendar.today_number(calendar, cfg)
	facts["weekday"] = WeekCalendar.weekday_index(calendar, cfg)
	RunTalk.add_facts(self, facts, int(facts["today"]))   # today's topics and undecided bills (2026-12-25)
	facts["office"] = office_location   # a notice or a line can belong to one office (2026-11-20)
	return facts
