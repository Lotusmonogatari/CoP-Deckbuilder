"""Topic 5: the fallout from a minister's remark (an event opens it). DRAFT for Cameron."""
SERIES = [{
    "topic": "TP06", "level": "LV143", "tier": 1, "event_only": True,
    "topic_name": "Exploring a Fast-Track Permit System",
    "description": "Whether the Ministry of Construction and Development should keep exploring a fast-track permit system for developers who pay into a Project Acceleration Fund, or shut the idea down.",
    "room": "Press conference",
    "sides": "BO04+; BO05+; BO16+; BO17+; BO08-; BO26-; BO27-; BO06-",
    "case_for": "The ministry says the idea is one of many it is weighing. Exploring it in the open, with communities at the table, costs nothing and may speed honest building.",
    "case_against": "Letting developers pay for speed puts permits up for sale. The idea should be condemned now, before it becomes policy.",
    "gains": "Builders who wait months for permits; towns that want housing built.",
    "pays": "Ordinary applicants who wait behind those who pay; neighbors with no seat at the table.",
    "level_name": "Fallout from the Minister's Remark",
    "purpose": "The Minister of Construction and Development is said to have told a fundraising crowd that the ministry is building a fast-track permit system for developers who pay into a Project Acceleration Fund. The minister denies it. Leaked ministry files show it as one of many ideas under discussion. Pick a side, then face the cameras.",
    "issue": "the fast-track permit idea", "who": "applicants",
    "event": {"id": "EV152", "title": "The Minister's Remark Reaches the Press",
        "flavor": "National Media has the story: at a fundraising dinner the Minister of Construction and Development is said to have promised a fast-track permit system for developers who pay into a Project Acceleration Fund. The minister's office denies it. Leaked ministry files list it as one of many ideas being discussed. The reporters want members to say, on the record, whether the idea should be condemned or whether the ministry should be left to work it through with the public.",
        "choices": [
            {"letter": "A", "text": "Condemn the idea and demand the minister explain", "result": "You tell the reporters that permits are not for sale and ask the minister to answer in the Assembly. National Media runs your words under its lead story.", "rewards": "BO08 +1", "starts": True},
            {"letter": "B", "text": "Back an open process with community engagement", "result": "You say that ideas should be tested in public, with the affected towns and neighbors heard before anything is decided. The ministry's staff thank you, and National Media asks whether that is a dodge.", "rewards": "BO04 +1", "starts": True},
            {"letter": "C", "text": "Decline to comment", "result": "You tell the reporters you have not seen the files. The story runs without you."}]},
    "stages": [
        {"base": "ST19", "name": "Media Ambush Over the Fast-Track Remark", "questions": [
            ("Did you know about the Project Acceleration Fund before today?", "Transparency", "dodge"),
            ("Is a permit that can be paid for still a permit?", "Fairness", "blame"),
            ("The ministry says it is only an idea. Why should anyone believe that?", "Trust", "dodge"),
            ("Who donated to the fundraising dinner, and what did they ask for?", "Influence", "blame"),
            ("Would you accept the idea if the fund were public and audited?", "Oversight", "fact")]},
        {"base": "ST04", "name": "Press Conference on the Project Acceleration Fund", "questions": [
            ("Condemn it or defend it. Which is it?", "Position", "dodge"),
            ("What does an honest builder get from this that they do not get today?", "Permit delays", "fact"),
            ("Residents were not asked. Should they have been?", "Consultation", "unite"),
            ("Will you promise that no permit is ever sold?", "Promises", "promise"),
            ("Is this a scandal or a leak that the opposition wants to be one?", "Motive", "dodge")]},
        {"base": "ST15", "name": "Hearing on Fast-Track Permits", "questions": [
            ("How long does an ordinary permit take now, and why?", "Permit delays", "fact"),
            ("Where does the money in the fund go, and who checks?", "Oversight", "fact"),
            ("What would stop a rich developer from always going first?", "Fairness", "blame"),
            ("Can local towns refuse a project that paid its way to the front?", "Local autonomy", "unite"),
            ("Would you support faster permits for everyone instead?", "Feasibility", "promise")]},
        {"base": "ST06", "name": "TV Debate on Permit Fairness", "questions": [
            ("Voters want homes built and permits fair. Can both be true?", "Fairness", "unite"),
            ("If the files are leaked, what else is in them?", "Secrecy", "dodge"),
            ("Is the minister the problem, or the system?", "Accountability", "blame"),
            ("What would you say to a family that waits two years for a permit?", "Hardship", "feel"),
            ("Is open consultation just a slower way of saying no?", "Participation", "dodge")]},
    ],
}]
