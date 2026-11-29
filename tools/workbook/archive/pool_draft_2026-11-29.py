#!/usr/bin/env python3
"""DRAFT Rumor! and Scandal! pool by Claude (Cameron, 2026-11-29: "Draft the rumor scandal pool"), for Cameron to rewrite.
Creates the three tabs (Accusers, Claims, Outlets) in design/Game_Workbook.xlsx with the headers of P21D_WORKBOOK_TABS.md and fills them.
Names are neutral placeholders ("Representative A"): a person's name is canon and is Cameron's to give. Every accuser and claim is
Status Draft (the two Ainu organizations: Needs community review), so nothing is drawn until Cameron marks rows Approved.
Safe to run once. Then: python3 tools/export_data.py"""
import json
import sys
sys.path.insert(0, "tools/workbook")
from wbx import add_sheet

NOTE = "Claude's draft 2026-11-29"
boosters = {b["booster_id"]: b["name_en"] for b in json.load(open("data/boosters.json"))}

# --- Accusers: two per organization. (title A, title B, manner) ---------------------------------------------------------------------
TITLES = {
 "BO01": ("Secretary", "Press Officer", "Careful and procedural; speaks as if reading minutes"),
 "BO02": ("Faction Secretary", "Faction Spokesperson", "Warm in private, flat in public; keeps a list"),
 "BO03": ("Chair", "Treasurer", "Plain, local, unhurried; remembers every favor"),
 "BO04": ("Chair", "Secretary", "Brisk and practical; speaks for forty towns at once"),
 "BO05": ("President", "Spokesperson", "Polished; numbers first, feelings second"),
 "BO06": ("Chair", "Secretary", "Patient and exact about who said what at which meeting"),
 "BO07": ("Chair", "Spokesperson", "Weathered and blunt; talks about the catch and the price"),
 "BO08": ("Editor", "Columnist", "Dry and quick; asks the question twice"),
 "BO09": ("President", "Secretary-General", "Loud on the floor, careful on the record"),
 "BO10": ("Chair", "Spokesperson", "Slow to speak and slower to forgive"),
 "BO11": ("Chair", "Spokesperson", "Earnest and fast; posts before thinking"),
 "BO12": ("Chair", "Spokesperson", "Gentle voice, firm limits"),
 "BO13": ("Guildmaster", "Secretary", "Proud of the work; hears slights to the craft"),
 "BO14": ("Chair", "Secretary", "Tired and exact; keeps the timetable in their head"),
 "BO15": ("Chair", "Secretary", "Formal and sorrowful; measures everything against the old way"),
 "BO16": ("Director", "Spokesperson", "Excited by ideas, impatient with delay"),
 "BO17": ("Backbencher", "Senior Member", "Courteous in the corridor, sharp in the chamber"),
 "BO18": ("Constituent", "Longtime Voter", "Direct; says what the neighbors say"),
 "BO19": ("Head Priest", "Secretary", "Quiet and unhurried; lets the pause do the work"),
 "BO20": ("Chief Priest", "Secretary", "Courteous and indirect; the point arrives late"),
 "BO21": ("Chair", "Director", "Compassionate and tired; names the person, not the program"),
 "BO22": ("Chair", "Secretary", "Plain and unbending; speaks in short sentences"),
 "BO23": ("Chair", "Spokesperson", "Clipped and certain; keeps a receipt for everything"),
 "BO24": ("Chair", "Spokesperson", "Smooth and unbothered; never raises their voice"),
 "BO25": ("Chair", "Treasurer", "Practical; worries about the rent and the next order"),
 "BO26": ("Director", "Spokesperson", "Persistent; reads the fine print aloud"),
 "BO27": ("Chair", "Organizer", "Quick and funny; knows every block"),
 "BO28": ("Chair", "Elder Advisor", "Measured; speaks for those who are not in the room"),
 "BO29": ("Director", "Program Lead", "Thoughtful; careful with words, and with whose words they are"),
 "BO30": ("Chair", "Secretary", "Patient; thinks in decades, not terms"),
 "BO31": ("Organizer", "Volunteer Coordinator", "Hoarse from the last campaign; takes it personally"),
 "BO32": ("Chair", "Member", "Calm and hard to read; every sentence is on the record"),
}
accusers_headers = ["ID", "Accuser (EN)", "Title", "Group (EN)", "Tracked Org ID", "Name (JP)", "Romaji", "Group (JP)", "Region", "Manner", "Status", "Note"]
accusers = []
n = 0
for org_id, (title_a, title_b, manner) in TITLES.items():
    status = "Needs community review" if org_id in ("BO28", "BO29") else "Draft"
    for letter, title in (("A", title_a), ("B", title_b)):
        n += 1
        accusers.append(["AC%02d" % n, "Representative %s" % letter, title, boosters[org_id], org_id, None, None, None, None, manner, status,
                         "%s. Placeholder name; Cameron names the person and gives the Japanese name." % NOTE])

# --- Claims ---------------------------------------------------------------------------------------------------------------------------
claims_headers = ["ID", "Kind", "Claim (EN)", "Fits", "Target", "Source", "Status", "Note"]
RUMORS = [
 ("any", "{accuser_full} says {player} has left more than one meeting early this month."),
 ("any", "{accuser_full} has heard that {player} stopped returning calls from groups that disagree with {player}."),
 ("any", "People around {accuser_full} are saying {player} reads the briefing notes only on the train."),
 ("finance", "{accuser_full} says the talk at the club is that {player} has been asking about easy terms on a friend's loan."),
 ("spending; tax_cut", "{accuser_full} has heard that {player} plans to raise a spending line after promising to hold it."),
 ("fishing; seafood", "{accuser_full} says the boats are repeating that {player} wants cheaper imported catch at the dock."),
 ("farm; rural", "{accuser_full} has been told {player} skipped the harvest gathering for a better invitation in the city."),
 ("labor; factory", "{accuser_full} says the floor workers hear that {player} sided with the plant owners behind closed doors."),
 ("youth", "{accuser_full} says students are passing around a story that {player} laughed at their petition."),
 ("family; welfare", "{accuser_full} heard that {player} brushed off a family who came to the office for help."),
 ("veterans; security", "{accuser_full} says veterans are repeating that {player} left a memorial early."),
 ("traditional; shrine; heritage", "{accuser_full} has heard that {player} sent an aide to a festival instead of going."),
 ("media", "{accuser_full} says reporters are comparing notes: {player} gave two papers different answers on the same day."),
 ("reform; modern; tech", "{accuser_full} heard that {player} is slow-walking a reform to keep an old ally content."),
 ("luxury", "{accuser_full} says a waiter at an expensive restaurant remembers {player}'s table."),
 ("local; shōtengai; small_business", "{accuser_full} says shop owners hear that {player} wants chain stores in the old arcade."),
 ("trade_open; foreign; isolation", "{accuser_full} says the word is that {player} quietly favors opening the market wider."),
 ("risky; protect", "{accuser_full} says there are whispers that {player} took a gamble with district funds."),
 ("humble", "{accuser_full} says people have noticed {player} no longer rides the local train."),
 ("tourism", "{accuser_full} heard that {player} wants the hot springs district turned into a strip of hotels."),
 ("sake; wine; juice; meat", "{accuser_full} says a brewery owner insists {player} promised something and forgot it."),
 ("tradition_party", "{accuser_full} says old party hands are whispering that {player} has been courting the other side."),
 ("any", "{accuser_full} says someone in {player}'s own office has been talking to the press."),
 ("any", "{accuser_full} heard that {player}'s calendar clashes with a promise made in public last month."),
 ("neighborhood", "{accuser_full} says the block association hears {player} wants the community hall sold."),
 ("industry", "{accuser_full} says plant managers are telling each other that {player} has a favorite among them."),
]
SCANDALS = [
 ("any", "{accuser_full} says {player}'s office billed travel for a trip that, according to the records, never took place."),
 ("finance", "{accuser_full} has records showing {player} voted on a measure that helps a firm where a relative holds shares."),
 ("spending; tax_cut", "{accuser_full} says {player}'s office spent donor money on renovations that were never disclosed."),
 ("labor", "{accuser_full} alleges that {player} promised a union to oppose a plant closure while the party quietly prepared it."),
 ("fishing; seafood", "{accuser_full} says {player}'s staff steered a harbor contract to a supplier with no catch of its own."),
 ("farm; rural", "{accuser_full} says {player} took a hospitality package from a buyer who later won the cooperative's contract."),
 ("media", "{accuser_full} alleges that {player} asked a paper to hold a story in exchange for early access."),
 ("youth", "{accuser_full} says {player}'s office edited a scholarship statement after a student complained."),
 ("family; welfare", "{accuser_full} alleges that {player} pushed a care contract toward a friend's company."),
 ("veterans; security", "{accuser_full} says {player} used a memorial for a fundraising photo without telling the families."),
 ("traditional; shrine; heritage", "{accuser_full} alleges that a heritage grant was redirected after a call from {player}'s office."),
 ("reform; modern; tech", "{accuser_full} says {player} took speaking fees from a firm that benefits from the reform {player} is pushing."),
 ("any", "{accuser_full} says a private message shows {player} describing a coalition partner in unkind terms."),
 ("any", "{accuser_full} claims {player} backdated a form to meet a filing deadline."),
 ("tourism", "{accuser_full} alleges that {player} lobbied for a hotel zone after a developer paid for a campaign event."),
 ("local; small_business; shōtengai", "{accuser_full} says {player}'s office favored one shop owner when festival booths were handed out."),
 ("trade_open; foreign; isolation", "{accuser_full} alleges that {player} told exporters one thing and farmers the opposite."),
 ("risky; protect", "{accuser_full} says {player} moved district money between funds without telling the auditors."),
 ("sake; wine; juice; meat", "{accuser_full} alleges that a brewer received a permit faster after donating to {player}'s group."),
 ("luxury", "{accuser_full} says {player}'s office booked a premium hotel on public funds."),
 ("humble", "{accuser_full} alleges that {player} told a volunteer to keep an expense quiet."),
 ("neighborhood", "{accuser_full} says {player} signed off on a road closure that benefits a donor's building."),
 ("tradition_party", "{accuser_full} alleges that {player} shared an internal party memo with a rival."),
 ("any", "{accuser_full} says {player}'s aide misled a reporter and that {player} knew."),
 ("industry; factory", "{accuser_full} alleges that {player}'s office took a donation from a plant under inspection."),
]
COLLEAGUE_RUMORS = [
 "{accuser_full} says {colleague} has missed three committee sessions in a row.",
 "{accuser_full} heard that {colleague} has stopped speaking to the faction.",
 "{accuser_full} says {colleague} was seen at a dinner nobody will name.",
 "{accuser_full} has been told that {colleague} is looking for another party.",
]
COLLEAGUE_SCANDALS = [
 "{accuser_full} alleges that {colleague} accepted a gift that was never reported.",
 "{accuser_full} says {colleague}'s office billed for an event that did not happen.",
 "{accuser_full} claims {colleague} gave a donor early word of a vote.",
 "{accuser_full} alleges that {colleague} hired a relative through a friend's office.",
]
HAND_MADE = [
 ("Rumor!", "any", "Player", "{accuser_full} says someone on {player}'s staff has been sharing the party's vote count with the other side."),
 ("Scandal!", "any", "Player", "{accuser_full} alleges that {player} knew about the leak and let it run."),
 ("Rumor!", "any", "Colleague", "{accuser_full} says {colleague} has been telling people that the party's line is only for show."),
 ("Scandal!", "any", "Colleague", "{accuser_full} alleges that {colleague} used a party event for a private fundraiser."),
 ("Rumor!", "local; neighborhood", "Player", "{accuser_full} heard that {player} has not set foot in the district office in weeks."),
 ("Scandal!", "any", "Player", "{accuser_full} says {player}'s name appears on a letter that {player} says {player} never signed."),
]
claims = []
for i, (fits, text) in enumerate(RUMORS, 1):
    claims.append(["R%02d" % i, "Rumor!", text, fits, "Player", "Blunder!", "Draft", NOTE])
for i, (fits, text) in enumerate(SCANDALS, 1):
    claims.append(["S%02d" % i, "Scandal!", text, fits, "Player", "Blunder!", "Draft", NOTE])
for j, text in enumerate(COLLEAGUE_RUMORS, len(RUMORS) + 1):
    claims.append(["R%02d" % j, "Rumor!", text, "any", "Colleague", "Blunder!", "Draft", NOTE + "; about a colleague"])
for j, text in enumerate(COLLEAGUE_SCANDALS, len(SCANDALS) + 1):
    claims.append(["S%02d" % j, "Scandal!", text, "any", "Colleague", "Blunder!", "Draft", NOTE + "; about a colleague"])
for k, (kind, fits, target, text) in enumerate(HAND_MADE, 1):
    claims.append(["H%02d" % k, kind, text, fits, target, "Hand-made", "Draft", NOTE + "; fired by an event choice or a Decision! scene"])

# --- Outlets: the six named in the ticker and poll cards. Reach and Lodges are a draft. ------------------------------------------------
outlets_headers = ["ID", "Outlet (EN)", "Reach", "Lodges", "Note"]
outlets = [
 ["PR01", "Yezo Political Insider", "National", "Both", "Named in the poll cards (Text poll.source.pr01). Reach and Lodges: Claude's draft 2026-11-29."],
 ["PR02", "Yezo News Nightly", "National", "Both", "Named in the poll cards (Text poll.source.pr02). Reach and Lodges: Claude's draft 2026-11-29."],
 ["PR03", "Sapporo Broadcasting Center", "District", "Rumor!", "Named in the poll cards (Text poll.source.pr03). Reach and Lodges: Claude's draft 2026-11-29."],
 ["PR04", "Sapporo Digital Networks", "District", "Both", "Named in the Office ticker. Reach and Lodges: Claude's draft 2026-11-29."],
 ["PR05", "Otaru Radio 今日", "District", "Rumor!", "Named in the Office ticker. Reach and Lodges: Claude's draft 2026-11-29."],
 ["PR06", "Aomori's Morning Mori", "District", "Rumor!", "Named in the Office ticker. Reach and Lodges: Claude's draft 2026-11-29."],
 ["PR07", "青森の青空109.9!", "District", "Rumor!", "Named in the Office ticker (Japanese only there). Cameron: an English name, and Reach and Lodges, are yours. Claude's draft 2026-11-29."],
]

path = "design/Game_Workbook.xlsx"
add_sheet(path, "Accusers", accusers_headers, accusers, widths=[8, 20, 22, 34, 14, 14, 14, 16, 14, 52, 22, 52])
add_sheet(path, "Claims", claims_headers, claims, widths=[8, 10, 110, 34, 12, 12, 10, 52])
add_sheet(path, "Outlets", outlets_headers, outlets, widths=[8, 34, 12, 12, 70])
print("accusers", len(accusers), "claims", len(claims), "outlets", len(outlets))
