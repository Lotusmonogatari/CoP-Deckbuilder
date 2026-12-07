class_name VoteRead
extends RefCounted
## How well the player can read a bill's Floor Vote (2026-12-07, Cameron). The projection on the Floor Vote screen is a best guess with a band of doubt
## around it, and the band narrows as the player earns a Read (0 to 100):
##   * winning a Committee, Caucus or Floor Debate stage in the bill's level (a lost stage adds nothing and costs nothing),
##   * commissioning the Vote Intention Research (the Policy Research Assistant's tier decides how much).
## The doubt never closes by itself: the vote is Confirmed only with the research done, the top staff tier and at least one whipped vote.
## A whipped vote is a certain seat, so it is drawn apart from the doubt.
##
## Pure arithmetic: no screens, no autoloads, no files. Every number comes in through `config()` (Balance rows) so tests can pass their own.

const COMMITTEE := "Committee"
const CAUCUS := "Caucus"
const FLOOR_DEBATE := "Floor Debate"

const WEAK := "weak"
const FAIR := "fair"
const GOOD := "good"
const CONFIRMED := "confirmed"

const PASSES := "passes"
const FAILS := "fails"
const CLOSE := "close"


## The Balance rows this class reads, as one dictionary (so the arithmetic below can be tested with any numbers).
static func config() -> Dictionary:
	return {
		"half_unread": Levers.whole("vote_read_band_half_width_unread"),
		"half_full": Levers.whole("vote_read_band_half_width_read"),
		"max_committee": Levers.whole("vote_read_committee_max"),
		"max_caucus": Levers.whole("vote_read_caucus_max"),
		"max_floor_debate": Levers.whole("vote_read_floor_debate_max"),
		"bare_percent": Levers.whole("vote_read_bare_win_percent"),
		"research": [Levers.whole("vote_read_research_tier_0"), Levers.whole("vote_read_research_tier_1"),
			Levers.whole("vote_read_research_tier_2")],
		"fair_from": Levers.whole("vote_read_fair_from"),
		"good_from": Levers.whole("vote_read_good_from"),
		"confirm_tier": Levers.whole("vote_read_confirm_staff_tier"),
		"confirm_whips": Levers.whole("vote_read_confirm_whips"),
	}


## A won Committee or Caucus is followed by a briefing on where the vote stands (a Floor Debate is followed by the vote itself).
static func earns_a_briefing(kind: String) -> bool:
	return kind == COMMITTEE or kind == CAUCUS


## The most a stage of this kind can add; 0 for a stage with no kind (a visit, a trade, the vote itself).
static func stage_max(kind: String, cfg: Dictionary) -> int:
	match kind:
		COMMITTEE:
			return int(cfg.get("max_committee", 0))
		CAUCUS:
			return int(cfg.get("max_caucus", 0))
		FLOOR_DEBATE:
			return int(cfg.get("max_floor_debate", 0))
	return 0


## What one WON stage adds. `margins` has one number from 0 to 1 per opponent beaten: the turns that were left when the opponent was beaten,
## as a share of the stage's own turn limit (never the turns an item added). A bare win earns the bare-win share of the maximum; the rest scales
## with the average margin. No margins (a stage that was not won) earns nothing.
static func stage_points(kind: String, margins: Array, cfg: Dictionary) -> int:
	var most := stage_max(kind, cfg)
	if most <= 0 or margins.is_empty():
		return 0
	var total := 0.0
	for margin: Variant in margins:
		total += clampf(float(margin), 0.0, 1.0)
	var average := total / margins.size()
	var bare := clampf(float(cfg.get("bare_percent", 0)) / 100.0, 0.0, 1.0)
	return roundi(most * (bare + (1.0 - bare) * average))


## One opponent's margin: the turns left when they were beaten over the stage's own turn limit. A stage with no limit gives 0 (a bare win).
static func margin(turn_won_on: int, base_turn_limit: int) -> float:
	if base_turn_limit <= 0:
		return 0.0
	return clampf(float(base_turn_limit - turn_won_on) / float(base_turn_limit), 0.0, 1.0)


## The Read from the stages won (`points_by_stage` = { stage id: points }) and the research (points; 0 when not commissioned), 0 to 100.
static func read(points_by_stage: Dictionary, research_points: int) -> int:
	var total := maxi(research_points, 0)
	for points: Variant in points_by_stage.values():
		total += maxi(int(points), 0)
	return clampi(total, 0, 100)


## Read added by the research at the primary assistant's tier (-1 = nobody hired: 0).
static func research_points(tier: int, cfg: Dictionary) -> int:
	if tier < 0:
		return 0
	var by_tier: Array = cfg.get("research", [])
	return 0 if by_tier.is_empty() else int(by_tier[mini(tier, by_tier.size() - 1)])


## True when nothing is left in doubt: research done, the top staff tier, and enough whipped votes.
static func is_confirmed(research_done: bool, staff_tier: int, whips: int, cfg: Dictionary) -> bool:
	return research_done and staff_tier >= int(cfg.get("confirm_tier", 2)) and whips >= int(cfg.get("confirm_whips", 1))


## Seats either side of the best guess that are still in doubt. 0 when Confirmed.
static func half_width(read_points: int, confirmed: bool, cfg: Dictionary) -> int:
	if confirmed:
		return 0
	var share := clampf(float(read_points) / 100.0, 0.0, 1.0)
	return roundi(lerpf(float(cfg.get("half_unread", 0)), float(cfg.get("half_full", 0)), share))


## The word for a Read: "weak", "fair", "good", or "confirmed". (Text.say("floor_vote.read_" + word) says it.)
static func word(read_points: int, confirmed: bool, cfg: Dictionary) -> String:
	if confirmed:
		return CONFIRMED
	if read_points >= int(cfg.get("good_from", 50)):
		return GOOD
	if read_points >= int(cfg.get("fair_from", 25)):
		return FAIR
	return WEAK


## One choice's projection as the player sees it.
##   `totals` = the true { Yes, No, Abstain } if this choice were made (whips included); `choice` = Yes, No or Abstain;
##   `whipped` = how many of those seats are whipped (certain); `half` = the band's half-width; `draw` = the hidden draw, -100 to 100 (percent of the
##   half-width the best guess is off by, saved so reopening the screen cannot reroll it).
## Returns { Yes, No, Abstain, Unknown, Whipped, WhippedChoice, estimate = { Yes, No, Abstain } }: whole seats that add up to the house. Yes, No and
## Abstain are the seats shown as settled, Unknown is the band (twice the half-width), Whipped sits in the bucket of `choice`. `estimate` is the best
## guess with every seat assigned, whipped ones included: what the label and the pass or fail words are judged on.
static func display(totals: Dictionary, choice: String, whipped: int, half: int, draw: int) -> Dictionary:
	var left := {"Yes": maxi(int(totals.get("Yes", 0)), 0), "No": maxi(int(totals.get("No", 0)), 0),
		"Abstain": maxi(int(totals.get("Abstain", 0)), 0)}
	var certain := clampi(whipped, 0, int(left.get(choice, 0)))
	if left.has(choice):
		left[choice] = int(left[choice]) - certain
	var guess := left.duplicate()
	if half > 0:
		# The best guess is off by some share of the half-width, either way, moved between Aye and Nay (Abstain is the quiet middle).
		var off := roundi(half * clampi(draw, -100, 100) / 100.0)
		var pair := int(left["Yes"]) + int(left["No"])
		guess["Yes"] = clampi(int(left["Yes"]) + off, 0, pair)
		guess["No"] = pair - int(guess["Yes"])
	var out := VoteProjection.split_seats(guess, 2 * half)
	out["Whipped"] = certain
	out["WhippedChoice"] = choice
	var estimate := guess.duplicate()
	if estimate.has(choice):
		estimate[choice] = int(estimate[choice]) + certain
	out["estimate"] = estimate
	return out


## "passes", "fails" or "close". `estimate_yes` is the best guess at the Aye seats, `half` the band's half-width, `needed` the Aye seats the bill
## needs. With no doubt left it is plain; otherwise a bill whose needed mark lies inside the band is "close", and one outside it is judged on the
## best guess.
static func verdict(estimate_yes: int, half: int, needed: int) -> String:
	if half <= 0:
		return PASSES if estimate_yes >= needed else FAILS
	if estimate_yes - half >= needed:
		return PASSES
	if estimate_yes + half < needed:
		return FAILS
	return CLOSE
