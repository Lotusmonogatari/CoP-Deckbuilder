"""Batch 4: topics 31 to 40 (TP32 to TP41). DRAFT for Cameron."""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from _common import *

SERIES = [
series(31, "LV173", 1, "Commuter Rail Fares and Timetables", "Commuter Rail Fares and Timetables",
 "Whether commuter rail fares should be held down and timetables expanded with public money, or fares set to cover the cost.",
 "Hearing", "BO14+; BO26+; BO23-; BO05-",
 "Cheap, frequent trains keep workers moving and cars off the road.",
 "Holding fares down means taxpayers cover the loss, and more trains empty out when the riders are few.",
 "Commuters and the families who depend on trains.", "Taxpayers and firms that pay the bill.",
 "Rail fares are rising and late trains leave commuters stranded. Others say the rail line cannot keep losing money. Pick a side, then take it to the committee.",
 "the rail fare plan", "commuters", [
 (CON, "Hearing on Rail Fares", [("What share of the cost do fares cover now?", "Cost", "f"), ("Who decides the timetable, and on what evidence?", "Accountability", "d"), ("Why should drivers pay for trains?", "Fairness", "b"), ("Will you commit to a fare freeze for a year?", "Commitment", "p")]),
 (TH, "Town Hall at the Station", [("The last train leaves at ten. How do I get home?", "Transit", "e"), ("Are crowded trains safe?", "Safety", "e"), ("Could off-peak fares be lower?", "Compromise", "u"), ("When will the timetable change?", "Promises", "p")]),
 (SS, "Study Session on Rail Service", [("How many riders did we lose after the last increase?", "Evidence", "f"), ("What does one extra train cost?", "Money", "f"), ("Which lines lose the most?", "Metrics", "f"), ("Could the line be run by a private firm?", "Feasibility", "d")])]),

series(32, "LV174", 1, "Fishery Management Study", "Fishery Management: Habitat Versus Overuse",
 "Whether the fishing grounds should be protected with stricter limits to restore the habitat, or fished at the current rate to protect livelihoods.",
 "Policy study", "BO07+; BO30+; BO05-; BO26-",
 "Healthy fishing grounds are what the fleet depends on; limits now protect the catch for later.",
 "Strict limits cost fishers their living now, on science that remains uncertain.",
 "Fishers and coast towns that rely on the grounds.", "Processors and buyers who need steady supply; consumers who pay more.",
 "Catches are shrinking, and scientists disagree on why. Pick a side, then follow the study.",
 "the fishery plan", "fishers", [
 (SS, "Study Session on the Fishing Grounds", [("What does the count of fish show over twenty years?", "Evidence", "f"), ("Who did the count, and who paid for it?", "Credibility", "b"), ("What would a limit cost a boat each season?", "Cost", "f"), ("Could the limits be reviewed each year?", "Limits", "u")]),
 (TH, "Town Hall at the Harbor", [("My boat has fished here for three generations.", "Livelihood", "e"), ("What do I tell my crew if the grounds close?", "Hardship", "e"), ("Who checks that others obey the limits?", "Oversight", "d"), ("Will compensation be paid on time?", "Compensation", "p")]),
 (ENV, "Hearing on the Fishing Grounds", [("Which species are most at risk?", "Wildlife", "f"), ("Are limits applied to foreign boats too?", "Jurisdiction", "d"), ("Is science being used to close the grounds, or to justify it?", "Motive", "b"), ("Will you publish the catch data?", "Transparency", "p")])]),

series(33, "LV175", 0, "Domestic Film Production", "A Subsidy for Domestic Film Production",
 "Whether the state should subsidize film made in Yezo, or leave film to private money.",
 "Lobbyist meeting", "BO13+; BO16+; BO23-; BO26-",
 "Film brings tourism, jobs and the country's stories to a world audience.",
 "Subsidies pay for films that private money would not back, and few earn their cost back.",
 "Filmmakers, crews and the towns that host a shoot.", "Taxpayers and viewers who pay for films they do not watch.",
 "Film crews say a subsidy would bring shoots to Yezo. Critics ask why the public should pay. Pick a side, then take the meeting.",
 "the film subsidy", "crews", [
 (LM, "Lobbyist Meeting on Film Subsidies", [("How much did the last subsidized film earn back?", "Money", "f"), ("Who chooses which films are funded?", "Cronyism", "b"), ("Would the film be shot here without the money?", "Business investment", "d"), ("Could the subsidy be paid after the film is shown?", "Feasibility", "u")]),
 (PC, "Press Conference on Film Money", [("Are you paying for films you like?", "Motive", "b"), ("How many jobs did the last shoot create?", "Workforce", "f"), ("Will towns see any return?", "Tourism", "p"), ("Is film worth more than a school?", "Priority", "d")]),
 (SS, "Study Session on the Film Trade", [("What do other countries pay to bring shoots in?", "Evidence", "f"), ("How many viewers did the last release draw?", "Metrics", "f"), ("Who owns the film in the end?", "Beneficiaries", "d"), ("Would a small fund do the job?", "Compromise", "u")])]),

series(34, "LV176", 0, "Semiconductor Plant Siting", "Siting a Semiconductor Plant",
 "Whether a large semiconductor plant should be built on farmland near the town, or sited elsewhere.",
 "Hearing", "BO16+; BO05+; BO10-; BO06-",
 "A plant brings jobs, tax revenue and a place in a strategic industry.",
 "The plant would take farmland and strain water and roads, and neighbors would carry the burden.",
 "Firms, workers and the region that wants the jobs.", "Farmers and neighbors who live beside the site.",
 "A chip maker wants to build a large plant near the town. Farmers and neighbors say it will cost them their land and water. Pick a side, then take it to the committee.",
 "the semiconductor plant", "neighbors", [
 (ENV, "Hearing on the Plant Site", [("How much water will the plant draw each day?", "Conservation", "f"), ("What happens to the farmland?", "Zoning", "d"), ("Who pays for the new road?", "Infrastructure", "b"), ("Will you require a review before work begins?", "Oversight", "p")]),
 (LM, "Lobbyist Meeting with the Chip Maker", [("How many jobs will go to people from this town?", "Workforce", "f"), ("What did the firm pay for the land?", "Money", "b"), ("Will the firm promise to stay?", "Commitment", "p"), ("Could a smaller plant do?", "Compromise", "u")]),
 (TH, "Town Hall on the Plant", [("My family has farmed this land for generations.", "Livelihood", "e"), ("Will the plant be safe next to our homes?", "Safety", "e"), ("Will our children find work there?", "Graduate jobs", "u"), ("Who answers if the water fails?", "Accountability", "d")])]),

series(35, "LV177", 0, "Stray Dogs and Cats in Town", "Stray Dogs and Cats in Town",
 "Whether the town should fund a program to catch, neuter and rehome stray animals, or leave the strays to neighbors and shelters.",
 "Town hall", "BO06+; BO12+; BO23-; BO04-",
 "Strays are a safety and health problem, and a program is cheaper than the damage they do.",
 "The program is costly and the town has more urgent needs; neighbors and shelters already manage.",
 "Neighbors and families who worry about strays.", "Taxpayers and town budgets.",
 "Strays are a growing problem in some neighborhoods. Some want a town program; others say it is not worth the cost. Pick a side, then hear the neighbors.",
 "the stray animal program", "neighbors", [
 (TH, "Town Hall on Stray Animals", [("A stray bit my child. Who is responsible?", "Safety", "e"), ("Why spend money on animals before people?", "Priority", "b"), ("Could volunteers do the work?", "Cooperation", "u"), ("When would the program start?", "Promises", "p")]),
 (SS, "Study Session on Animal Programs", [("How many strays are in the town?", "Evidence", "f"), ("What does one animal cost to neuter and rehome?", "Cost", "f"), ("How do shelters manage now?", "Community strain", "f"), ("Who would run the program?", "Implementation", "d")]),
 (PC, "Press Conference on Strays", [("Is this a serious matter or a distraction?", "Purpose", "d"), ("Will the town catch animals that belong to someone?", "Fairness", "b"), ("What is the plan for animals no one will adopt?", "Care", "e"), ("How will you report on the results?", "Metrics", "p")])]),

series(36, "LV178", 0, "Health Device Maker Incentives", "Incentives for Health-Device Makers",
 "Whether the state should offer incentives to firms that make health devices in Yezo.",
 "Lobbyist meeting", "BO16+; BO21+; BO23-; BO26-",
 "Home health devices help care workers and patients, and Yezo should make them.",
 "Incentives favor a few firms and push up costs for the patients who need the devices.",
 "Device makers, patients and the care workers who use the devices.", "Taxpayers and patients who pay the prices.",
 "Device makers say incentives would bring factories and better home care. Critics see a subsidy for a few firms. Pick a side, then take the meeting.",
 "the device incentives", "patients", [
 (LM, "Lobbyist Meeting with Device Makers", [("How many devices would be made here, and where do they sell?", "Export gains", "f"), ("Do prices fall for patients if the state helps?", "Price", "d"), ("Which firms get the money first?", "Cronyism", "b"), ("Would you accept a cap on prices?", "Limits", "u")]),
 (TH, "Town Hall with Care Workers", [("A good device would save my back and my patient's pride.", "Care", "e"), ("Who teaches us to use the devices?", "Workforce", "d"), ("Are devices safe in the home?", "Safety", "b"), ("When would we see them?", "Promises", "p")]),
 (SS, "Study Session on Health Devices", [("What does a device cost against a care visit?", "Cost", "f"), ("Who approves the devices?", "Oversight", "d"), ("Do devices cut hospital stays?", "Evidence", "f"), ("Could a pilot show the results?", "Feasibility", "u")])]),

series(37, "LV179", 0, "Layoffs at an Electronics Plant", "Layoffs at an Electronics Plant",
 "Whether the state should help a plant avoid layoffs with a rescue package, or let the firm adjust and support the workers who lose jobs.",
 "Town hall", "BO09+; BO04+; BO05-; BO23-",
 "A plant closing empties a town, and a rescue buys time to find a new owner.",
 "A rescue props up a firm that failed and leaves taxpayers with the bill; help should go to the workers.",
 "Plant workers and the town around the plant.", "Taxpayers and the firm's creditors.",
 "An electronics plant plans to lay off hundreds of workers. Some want a rescue; others want help for the workers instead. Pick a side, then hear the town.",
 "the plant rescue", "plant workers", [
 (TH, "Town Hall at the Plant Gate", [("I have worked here twenty years. What happens to me?", "Livelihood", "e"), ("Why should taxpayers save a firm that failed?", "Fairness", "b"), ("Could the plant be sold to a new owner?", "Succession", "u"), ("Will you visit the plant before you decide?", "Promises", "p")]),
 (LM, "Lobbyist Meeting with the Owners", [("Why did the firm let this happen?", "Accountability", "b"), ("How much would a rescue cost?", "Money", "f"), ("What will the firm promise in return?", "Commitment", "d"), ("Would the firm share the cost of retraining?", "Cooperation", "u")]),
 (CON, "Hearing on the Layoffs", [("How many jobs depend on the plant, directly and not?", "Workforce", "f"), ("What do laid-off workers earn in the first year?", "Wages", "f"), ("Is there another buyer?", "Succession", "d"), ("Will you publish the terms?", "Transparency", "p")])]),

series(38, "LV180", 0, "Live-Music Venue Licensing", "Licensing Live-Music Venues",
 "Whether small live-music venues should have a simpler license and later hours, or the current noise and safety rules.",
 "Town hall", "BO13+; BO11+; BO06-; BO05-",
 "Small venues are where musicians start, and the license rules treat them like large clubs.",
 "Venues are noisy and crowded late at night, and the rules protect neighbors and safety.",
 "Musicians, students and the fans of small venues.", "Neighbors and the owners who follow the current rules.",
 "Small live-music venues say the license rules are too heavy. Neighbors worry about noise and crowds. Pick a side, then hear the town.",
 "the venue license", "musicians", [
 (TH, "Town Hall on Live Music", [("My band has nowhere to play. Where do we go?", "Livelihood", "e"), ("Who will pay for the noise at my window?", "Safety", "b"), ("Could the venue close at eleven on weeknights?", "Compromise", "u"), ("Will you visit a show?", "Promises", "p")]),
 (LM, "Lobbyist Meeting with Venue Owners", [("How many venues have closed in five years?", "Evidence", "f"), ("What does the license cost a small venue?", "Cost", "f"), ("Who inspects the exits?", "Oversight", "d"), ("Would owners pay for soundproofing?", "Feasibility", "u")]),
 (SS, "Study Session on Night Venues", [("How do other towns license small venues?", "Metrics", "f"), ("Do venues draw visitors to the street?", "Impact", "f"), ("Where do the complaints come from?", "Participation", "d"), ("What would a fair rule look like?", "Fairness", "u")])]),

series(39, "LV181", 0, "Gasoline Prices", "Gasoline Prices",
 "Whether the state should cap or reduce the gasoline tax to ease prices at the pump.",
 "Press conference", "BO26+; BO14+; BO05-; BO23-",
 "Drivers in rural areas have no other way to travel, and a price cap protects their budget.",
 "Holding prices down costs the state revenue, encourages driving and helps drivers who can afford more.",
 "Drivers, households and delivery workers.", "Taxpayers and the budget that pays for roads and transit.",
 "Gasoline prices keep rising and households feel it. Some want a tax cut; others say it costs too much and helps the wrong people. Pick a side, then face the press.",
 "the gasoline tax cut", "drivers", [
 (PC, "Press Conference on Gasoline Prices", [("How much will the cut save a household?", "Cost of living", "f"), ("Who pays for the lost revenue?", "Funding", "b"), ("Will the cut last or end after the election?", "Promises", "p"), ("Is this help for families or for the oil firms?", "Beneficiaries", "d")]),
 (TH, "Town Hall at the Gas Station", [("I drive an hour to work. What do I do?", "Hardship", "e"), ("Why not use the train?", "Transit", "b"), ("Could help go to those who need it?", "Compromise", "u"), ("Will the price fall by winter?", "Price", "p")]),
 (LM, "Lobbyist Meeting on Fuel", [("What share of the price is tax?", "Evidence", "f"), ("Do dealers pass savings on?", "Competition", "d"), ("Who profits from high prices?", "Cronyism", "b"), ("Could a cap be tied to the market price?", "Feasibility", "u")])]),

series(40, "LV182", 0, "Harbor Dredging Costs", "Who Pays for Harbor Dredging",
 "Whether the state should pay for dredging the harbor, or the towns and shipping firms that use it.",
 "Hearing", "BO07+; BO04+; BO23-; BO26-",
 "A silted harbor stops boats and trade, and the cost is too high for a small town.",
 "Dredging mostly serves the shipping firms and the cost should fall on them, not the public.",
 "Fishers, harbor towns and their mayors.", "Taxpayers and shoppers.",
 "The harbor is silting up and boats are running aground. Who should pay for dredging? Pick a side, then take it to the committee.",
 "the dredging plan", "fishers", [
 (CON, "Hearing on Harbor Dredging", [("How deep is the channel now, and how deep must it be?", "Evidence", "f"), ("Who benefits most from the dredging?", "Beneficiaries", "b"), ("What does one dredging cost?", "Cost", "f"), ("Will you require shippers to share?", "Fairness", "p")]),
 (TH, "Town Hall at the Harbor", [("Our boats wait for the tide to leave.", "Livelihood", "e"), ("Where will the dredged mud go?", "Conservation", "d"), ("Why should the whole country pay for one harbor?", "Priority", "b"), ("When will the dredging start?", "Promises", "p")]),
 (SS, "Study Session on Harbor Costs", [("How often must a harbor like this be dredged?", "Metrics", "f"), ("Does silt harm the fish?", "Wildlife", "f"), ("Who owns the harbor?", "Jurisdiction", "d"), ("Could the cost be shared by use?", "Compromise", "u")])]),
]
