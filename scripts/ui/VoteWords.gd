class_name VoteWords
extends RefCounted
## The two phrases a Floor Vote's requirement is called in play (2026-10-15).


## "Majority Vote to Pass" or "Supermajority Vote to Pass".
static func requirement_label(requirement: String) -> String:
	return Text.say("floor_vote.req_supermajority" if requirement == FloorVoteEngine.SUPERMAJORITY
		else "floor_vote.req_majority")


## How the player voted, in words: "Yes" is Aye, "No" is Nay, anything else an abstention.
static func vote_word(vote: String) -> String:
	match vote:
		"Yes":
			return Text.say("office.record_vote_yes")
		"No":
			return Text.say("office.record_vote_no")
	return Text.say("office.record_vote_abstain")
