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


## "Your read of the vote: Fair."
static func read_line(read_points: int, confirmed: bool) -> String:
	var word := ""
	match VoteRead.word(read_points, confirmed, VoteRead.config()):
		VoteRead.CONFIRMED: word = Text.say("floor_vote.read_confirmed")
		VoteRead.GOOD: word = Text.say("floor_vote.read_good")
		VoteRead.FAIR: word = Text.say("floor_vote.read_fair")
		_: word = Text.say("floor_vote.read_weak")
	return Text.say("floor_vote.read_line", {"word": word})
