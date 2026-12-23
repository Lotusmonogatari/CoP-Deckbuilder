class_name VoteProjectionBars
extends RefCounted
## The projection bars and the words that go with them, shared by the Floor Vote screen and the Read the Bill page (2026-12-07, Cameron).
## A bar is Aye, Nay and Abstain seats, a lighter block for votes the player whipped (certain), and a black slice for what is still in
## doubt (VoteRead draws it). A white line marks the Aye votes the bill needs.

const AYE := Color(0.30, 0.62, 0.40)
const NAY := Color(0.75, 0.28, 0.28)
const ABSTAIN := Color(0.55, 0.55, 0.60)
const UNKNOWN := Color(0.0, 0.0, 0.0)
const WHIPPED_LIGHTEN := 0.45


## The bar's parts, left to right: Aye, Nay, Abstain, then the doubt. A whipped block sits just before its own bucket.
static func segments(shown: Dictionary) -> Array[Dictionary]:
	var parts: Array[Dictionary] = []
	for bucket: Array in [["Yes", AYE], ["No", NAY], ["Abstain", ABSTAIN]]:
		var color: Color = bucket[1]
		if str(shown.get("WhippedChoice", "")) == str(bucket[0]) and int(shown.get("Whipped", 0)) > 0:
			parts.append({"color": color.lightened(WHIPPED_LIGHTEN), "votes": int(shown["Whipped"]), "label": ""})
		parts.append({"color": color, "votes": int(shown.get(bucket[0], 0)), "label": ""})
	parts.append({"color": UNKNOWN, "votes": int(shown.get("Unknown", 0)), "label": ""})
	return parts


## One bar. `needed` = the Aye votes the bill needs; the white line sits where they end.
static func bar(shown: Dictionary, needed: int) -> PartyVoteBar:
	var bar_node := PartyVoteBar.new()
	bar_node.name = "ProjectionBar"
	bar_node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var house := 0
	for part: Dictionary in segments(shown):
		house += int(part["votes"])
	bar_node.show_segments(segments(shown), float(needed) / float(house) if house > 0 and needed > 0 else -1.0)
	return bar_node


## The word on the right of a bar: whether the bill looks to pass, in the best guess.
static func verdict_text(shown: Dictionary, half: int, needed: int) -> String:
	var verdict := VoteRead.verdict(int((shown["estimate"] as Dictionary).get("Yes", 0)), half, needed)
	if half <= 0:
		return Text.say("floor_vote.projection_settled_passes" if verdict == VoteRead.PASSES else "floor_vote.projection_settled_fails")
	match verdict:
		VoteRead.PASSES: return Text.say("floor_vote.projection_result", {"result": Text.say("floor_vote.projection_passes")})
		VoteRead.FAILS: return Text.say("floor_vote.projection_result", {"result": Text.say("floor_vote.projection_fails")})
	return Text.say("floor_vote.projection_close")


## Whether the best guess reads as a pass (for the colour of the word beside the bar); a close one is neither.
static func verdict_kind(shown: Dictionary, half: int, needed: int) -> String:
	return VoteRead.verdict(int((shown["estimate"] as Dictionary).get("Yes", 0)), half, needed)


## The vote as the player can read it right now, as rows for a card (VoteRead, 2026-12-07): the house as the parties stand, a best guess with the
## black band of doubt, no verdict (the player has not chosen yet). `with_note` adds the line that says why the band is wide while nothing is read.
static func house_rows(bill: Dictionary, with_note: bool) -> Array[Control]:
	var out: Array[Control] = []
	var totals := {"Yes": 0, "No": 0, "Abstain": 0}
	for position: Dictionary in bill.get("positions", []):
		totals["Yes"] += int(position.get("votes_yes", 0))
		totals["No"] += int(position.get("votes_no", 0))
		totals["Abstain"] += int(position.get("votes_abstain", 0))
	if int(totals["Yes"]) + int(totals["No"]) + int(totals["Abstain"]) <= 0:
		return out
	var read_points := RunVoteRead.vote_read_points(GameState)
	var half := VoteRead.half_width(read_points, false, VoteRead.config())
	var needed := FloorVoteEngine.yes_needed(totals, FloorVoteEngine.requirement_of(bill),
		Levers.whole("supermajority_percent_of_house"))
	var shown := VoteRead.display(totals, "", 0, half, RunVoteRead.vote_read_draw(GameState))
	out.append(UiKit.line(read_line(read_points, false)))
	out.append(UiKit.line(Text.say("dossier.vote_house"), "SmallLabel"))
	var bar_node := bar(shown, needed)
	bar_node.name = "HouseProjectionBar"
	out.append(bar_node)
	out.append(UiKit.line(Text.say("floor_vote.projection_marker", {"needed": needed}), "SmallLabel"))
	out.append(UiKit.line(Text.say("floor_vote.projection_black"), "SmallLabel"))
	if with_note and read_points <= 0:
		out.append(UiKit.line(Text.say("dossier.vote_note"), "SmallLabel"))
	return out


## "Your read of the vote: Fair."
static func read_line(read_points: int, confirmed: bool) -> String:
	var word := ""
	match VoteRead.word(read_points, confirmed, VoteRead.config()):
		VoteRead.CONFIRMED: word = Text.say("floor_vote.read_confirmed")
		VoteRead.GOOD: word = Text.say("floor_vote.read_good")
		VoteRead.FAIR: word = Text.say("floor_vote.read_fair")
		_: word = Text.say("floor_vote.read_weak")
	return Text.say("floor_vote.read_line", {"word": word})
