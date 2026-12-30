class_name BeginnerOffice
extends RefCounted
## Which Office buttons a beginner's run has earned so far (2026-12-30, Cameron: the buttons are hidden until they arrive).
## Pure: facts in, names out. RunBeginner gathers the facts and keeps what has arrived; the numbers are Balance rows ("Beginner: ...").
##
## A button that something needs early arrives with that thing, so nothing ever waits behind a hidden button.

const RESULTS := "results"
const STAFF := "staff"
const MARKET := "marketplace"
const EVENTS := "events"
const PROMISES := "promises"
const STEP_OUT := "step"
const PAPERWORK := "paperwork"

## Every button that arrives, in the order the Office tells of them.
const ALL: Array[String] = [RESULTS, EVENTS, PROMISES, STAFF, MARKET, STEP_OUT, PAPERWORK]


## `facts`: gauntlets (finished), week (0 is the first), weekend, funds, funds_limit, event, promise, request, hired.
## `numbers`: results_after, staff_after, market_after, market_share, whole_week (1 is the first week).
static func earned(facts: Dictionary, numbers: Dictionary) -> Array[String]:
	if int(facts.get("week", 0)) + 1 >= int(numbers["whole_week"]):
		return ALL.duplicate()
	var done := int(facts.get("gauntlets", 0))
	var out: Array[String] = []
	if done >= int(numbers["results_after"]) or bool(facts.get("request", false)):
		out.append(RESULTS)
	if bool(facts.get("event", false)):
		out.append(EVENTS)
	if bool(facts.get("promise", false)):
		out.append(PROMISES)
	if done >= int(numbers["staff_after"]) or bool(facts.get("hired", false)):
		out.append(STAFF)
	if done >= int(numbers["market_after"]) or (done > 0 and near_limit(facts, numbers)):
		out.append(MARKET)
	if bool(facts.get("weekend", false)):
		out.append(STEP_OUT)
	return out


## True when the Funds are close enough to their limit that rewards may soon be turned away.
static func near_limit(facts: Dictionary, numbers: Dictionary) -> bool:
	var limit := float(facts.get("funds_limit", 0))
	return limit > 0.0 and float(facts.get("funds", 0)) >= limit * float(numbers["market_share"])
