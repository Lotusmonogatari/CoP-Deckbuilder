"""Shorthand for the series specs. A stage is (base, name, [(question, theme, kind)]), kind f/e/b/u/d/p. DRAFT for Cameron."""
TH, SS, LM, MA, PC, TV, CA, FD = "ST05", "ST21", "ST20", "ST19", "ST04", "ST06", "ST03", "ST02"
ENV, AGR, FOR, CON, FIN, ADM, NAT, CAB, SPC = "ST10", "ST13", "ST14", "ST15", "ST16", "ST17", "ST12", "ST18", "ST01"


def series(n, level, tier, title, topic_name, description, room, sides, case_for, case_against, gains, pays, purpose, issue, who, stages):
    """n is the topic's number in the review list; its Topics id is TP(n+1)."""
    return {"topic": "TP%02d" % (n + 1), "level": level, "tier": tier, "level_name": title, "topic_name": topic_name, "description": description,
            "room": room, "sides": sides, "case_for": case_for, "case_against": case_against, "gains": gains, "pays": pays,
            "purpose": purpose, "issue": issue, "who": who,
            "stages": [{"base": b, "name": nm, "questions": qs} for b, nm, qs in stages]}
