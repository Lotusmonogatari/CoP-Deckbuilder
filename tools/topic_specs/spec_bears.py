"""Bear Population Management: the pilot series (TP01), the worked example. DRAFT for Cameron."""
SERIES = [{
    "extend": True,
    "topic": "TP01", "level": "LV142", "tier": 0,
    "topic_name": "A Regulated Bear Cull Near Towns",
    "description": "Whether towns should be allowed a regulated cull of bears that keep entering streets, or should rely on fences, patrols and patience.",
    "room": "Town hall",
    "sides": "BO30+; BO10+; BO04+; BO06+; BO12+; BO11-; BO27-; BO26-",
    "case_for": "Bears at the edge of town are a danger now; a regulated cull is the quickest way to protect residents.",
    "case_against": "A cull is cruel and short-lived; fences, patrols and food management fix the cause.",
    "gains": "Residents near the forest edge; farmers; mayors who want a clear tool.",
    "pays": "Wildlife groups; taxpayers who fund the permits; the bears.",
    "level_name": "Bear Population Management",
    "purpose": "Residents say bears are walking the streets at dusk. Some want a cull; others want fences and patience. Pick a side, then hear the town out, from the hall to the hearing.",
    "issue": "the bear problem", "who": "residents",
    "stages": [
        {"id": "ST443"},
        {"base": "ST21", "name": "Study Session on Bear Counts", "questions": [
            ("How many bears live in the district, and who counted them?", "Evidence", "fact"),
            ("What does a cull change if the bears come for the food, not the forest?", "Wildlife", "fact"),
            ("If the numbers are guesses, why should anyone vote on them?", "Metrics", "dodge"),
            ("Which town did fences work in, and what did it cost?", "Cost", "fact"),
            ("Would you pay for a study before you act?", "Priority", "promise")]},
        {"base": "ST10", "name": "Hearing on Wildlife and Town Safety", "questions": [
            ("Who is accountable if a permitted hunt goes wrong?", "Accountability", "blame"),
            ("Is the prefecture ready to fund patrols in every town?", "Implementation", "dodge"),
            ("What happens to the bear that is not a problem bear?", "Conservation", "feel"),
            ("Will you set a limit and keep to it?", "Limits", "promise"),
            ("A farmer lost a season's crop. Is that not enough for action?", "Livelihood", "feel")]},
        {"base": "ST04", "name": "Press Conference on the Bear Cull", "questions": [
            ("Are you for the cull or against it? A plain answer, please.", "Position", "dodge"),
            ("Who benefits if the cull goes ahead?", "Motive", "blame"),
            ("Residents say nobody asked them. What do you say?", "Consultation", "unite"),
            ("Will you promise a bear never reaches a school gate?", "Promises", "promise"),
            ("Is this really about bears, or about the next election?", "Motive", "dodge")]},
    ],
}]
