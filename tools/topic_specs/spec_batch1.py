"""Batch 1: topics 1 to 10 (TP02 to TP11). DRAFT for Cameron. Sides are existing organizations only."""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from _common import *

SERIES = [
series(1, "LV144", 0, "Open Play in Neighborhood Parks", "Open Play in Neighborhood Parks",
 "Whether neighborhood parks should stay open to children's play at any hour of the day, or carry posted quiet hours for the sake of nearby seniors.",
 "Town hall", "BO12+; BO11+; BO06-; BO21-",
 "Parks are the one place children can play near home; posted quiet hours would push them indoors.",
 "Seniors who live beside a park need rest, and quiet hours are a modest, fair limit.",
 "Families with young children; students who use parks to meet.", "Nearby seniors, who lose their quiet afternoons.",
 "Seniors say the park next door is too loud; parents say there is nowhere else for children to play. Pick a side, then hear the neighborhood out.",
 "the park noise dispute", "neighbors", [
 (TH, "Town Hall on Park Noise", [("How loud is too loud for a park?", "Shared space", "f"), ("My grandchild plays there. Where else should the children go?", "Family support", "e"), ("Who decides when quiet hours begin?", "Jurisdiction", "d"), ("Would you ban ball games or only after dark?", "Limits", "p")]),
 (SS, "Study Session on Shared Park Use", [("Have other towns solved this without a ban?", "Evidence", "f"), ("What did posted hours cost to enforce?", "Cost", "f"), ("Could play areas be moved away from homes?", "Feasibility", "u"), ("Do you trust a noise survey the neighbors did themselves?", "Metrics", "d")]),
 (PC, "Press Conference on the Park Rules", [("Are you taking the side of children or the side of seniors?", "Position", "d"), ("Is this really about one angry neighbor?", "Motive", "b"), ("Will you promise nobody is fined for a child's laughter?", "Promises", "p"), ("What do you say to a senior who cannot sleep?", "Hardship", "e")])]),

series(2, "LV145", 0, "Domestic Timber and the Lumber Trade", "Buying Domestic Timber First",
 "Whether public buyers should prefer timber from Yezo's own forests over cheaper imported lumber.",
 "Lobbyist meeting", "BO30+; BO10+; BO05-; BO26-",
 "Buying local timber keeps mills, forest jobs and rural towns alive.",
 "Preferring domestic timber raises building costs for everyone and shuts out cheaper supply.",
 "Forest towns, mills and loggers.", "Builders and buyers who pay more for lumber.",
 "The forest towns want public buyers to take Yezo timber first. Builders and shoppers say that means higher prices. Pick a side, then take the meeting.",
 "the domestic timber rule", "mill towns", [
 (LM, "Lobbyist Meeting on Timber Buying", [("What does a domestic timber rule add to the price of a house?", "Cost", "f"), ("How many mill jobs depend on public orders?", "Workforce", "f"), ("Is this support, or a quiet subsidy?", "Cronyism", "b"), ("Would you accept a sunset date?", "Limits", "p")]),
 (SS, "Study Session on Forest Supply", [("Can Yezo's forests supply what the market needs?", "Supply chains", "f"), ("Who replants what is cut?", "Conservation", "b"), ("What do other countries do with public timber orders?", "Evidence", "f"), ("Would a quota be better than a price rule?", "Feasibility", "u")]),
 (PC, "Press Conference on the Timber Rule", [("Are you for the loggers or for the builders?", "Position", "d"), ("Will home prices rise next year because of this?", "Price", "f"), ("Who wrote the rule, and who funded the study?", "Transparency", "b"), ("Can you promise no mill closes?", "Promises", "p")])]),

series(3, "LV146", 0, "Subsidies for the Video Game Industry", "Public Support for Yezo's Video Game Makers",
 "Whether the government should fund and give tax relief to Yezo's video game studios.",
 "Policy study", "BO16+; BO11+; BO23-; BO26-",
 "Games are a growing export and a first job for young creators; public support helps studios stay in Yezo.",
 "Public money for a private industry is a gamble, and the studios that need it least ask for it first.",
 "Studios, young developers and students.", "Taxpayers who fund the support.",
 "Young studios say Yezo games can sell around the world if the government helps them start. Critics say it is a gamble with public money. Pick a side, then hear the study.",
 "the game industry support plan", "developers", [
 (SS, "Study Session on Game Industry Support", [("How many studios would actually move to Yezo for this?", "Evidence", "f"), ("What did similar support cost in other countries?", "Cost", "f"), ("Who checks that the money is spent on games?", "Oversight", "b"), ("Could tax relief work better than grants?", "Feasibility", "u")]),
 (TH, "Town Hall on Game Studios in Town", [("Will these jobs stay here or leave when the grant ends?", "Workforce", "d"), ("My son makes games in his room. Does this help him?", "Graduate jobs", "e"), ("Why help games and not the family shop?", "Fairness", "b"), ("Would you ask studios to hire locally?", "Promises", "p")]),
 (TV, "TV Debate on Public Money for Games", [("Is a video game a public good?", "Purpose", "d"), ("Who benefits most, the studios or the public?", "Beneficiaries", "b"), ("Is this about jobs or about being fashionable?", "Motive", "d"), ("How will anyone know it worked?", "Metrics", "f")])]),

series(4, "LV147", 0, "Wildlife Damage on Farmland", "Compensation and Control for Farm Wildlife Damage",
 "Whether farmers should be paid for crops lost to wildlife and be allowed wider control of deer and foxes, or whether the response should stay protective of wildlife.",
 "Committee hearing", "BO10+; BO30+; BO27-; BO11-",
 "Farmers lose crops every season; they need prompt compensation and the right to manage the animals that eat them.",
 "Wider culls and payouts treat wildlife as a pest and put the cost on the public.",
 "Farm households.", "Taxpayers and wildlife.",
 "Deer and foxes are taking whole harvests. Farmers want pay and control; others want the animals protected. Pick a side, then take the case to the committees.",
 "the farm wildlife damage plan", "farmers", [
 (AGR, "Hearing on Farm Wildlife Damage", [("How much was lost last season, and who measured it?", "Metrics", "f"), ("Is compensation paid fast enough to save a small farm?", "Compensation", "e"), ("Who pays when the claims double?", "Cost", "b"), ("Will you commit to paying within a season?", "Promises", "p")]),
 (ENV, "Hearing on Wildlife Control", [("What does a wider cull do to the herds that remain?", "Conservation", "f"), ("Are fences cheaper than payouts?", "Cost", "f"), ("Who is accountable if a cull goes too far?", "Accountability", "b"), ("Could farmers and rangers manage this together?", "Cooperation", "u")]),
 (PC, "Press Conference on Wildlife Damage", [("Are farmers more important than wildlife?", "Position", "d"), ("Is this relief or a handout?", "Fairness", "b"), ("What do you tell a family that lost its harvest?", "Hardship", "e"), ("Will payouts be audited?", "Oversight", "p")])]),

series(6, "LV148", 0, "Apple Orchards and the Export Push", "Succession and Exports for the Apple Orchards",
 "Whether the government should fund young orchard successors and an export campaign for Yezo apples.",
 "Policy study", "BO10+; BO30+; BO23-; BO26-",
 "Orchards are aging out; support for successors and export markets keeps a signature crop alive.",
 "Subsidies to growers raise taxes and may not change who takes over a farm.",
 "Orchard families and rural towns.", "Taxpayers and shoppers who pay for the support.",
 "Orchard families are aging and young people hesitate to take over. A support plan promises successors and export markets. Pick a side, then hear the study.",
 "the orchard support plan", "growers", [
 (SS, "Study Session on Orchard Succession", [("How many orchards will have no successor in ten years?", "Succession", "f"), ("Why is a young person afraid to take an orchard over?", "Rural decline", "e"), ("Does support keep an orchard in the family or just in business?", "Beneficiaries", "d"), ("What would you do to help a first-year grower?", "Support", "p")]),
 (LM, "Lobbyist Meeting on Apple Exports", [("Which markets want Yezo apples and at what price?", "Export gains", "f"), ("Who gets the export subsidy first?", "Cronyism", "b"), ("What happens to local prices if more goes abroad?", "Price", "f"), ("Would you tie support to a quality mark?", "Feasibility", "u")]),
 (TH, "Town Hall at the Orchard", [("My grandchildren do not want the work. What can you do?", "Succession", "e"), ("Is the plan for big growers or for families like mine?", "Fairness", "b"), ("What is the first thing that would change this year?", "Implementation", "p"), ("Who will pick when the pickers are gone?", "Workforce", "d")])]),

series(7, "LV149", 0, "Expanding the Port Beside the Coast Town", "Port Expansion Beside a Coastal Town",
 "Whether to expand the commercial port next to a coastal town, or to protect the town's coastline and fishing from industrial growth.",
 "Hearing", "BO05+; BO04+; BO07-; BO06-",
 "A bigger port brings ships, trade and jobs that the whole region needs.",
 "The expansion crowds out fishing, noise and traffic fall on the town, and the coastline is changed for good.",
 "Shippers, port workers and the businesses that serve them.", "Fishers and neighbors who live beside the port.",
 "The port wants a bigger harbor. The town beside it wants to keep its fishing and its quiet. Pick a side, then take it to the hearing.",
 "the port expansion plan", "townspeople", [
 (CON, "Hearing on the Port Expansion", [("How many jobs does expansion actually add?", "Workforce", "f"), ("Who pays to dredge, the port or the public?", "Cost", "b"), ("What happens to the fishing boats' moorings?", "Livelihood", "e"), ("Will you require a harbor impact review?", "Oversight", "p")]),
 (TH, "Town Hall at the Harbor", [("Trucks run past our school all day. What changes?", "Safety", "e"), ("Will local people get the new jobs?", "Workforce", "d"), ("Did anyone ask the town before planning this?", "Consultation", "b"), ("Is there a version the town could live with?", "Compromise", "u")]),
 (PC, "Press Conference on the Port Plan", [("Are you siding with the shippers or the fishers?", "Position", "d"), ("Who benefits if the port wins?", "Beneficiaries", "b"), ("Can the coast be restored afterwards?", "Conservation", "f"), ("Will you promise to protect fishing waters?", "Promises", "p")])]),

series(8, "LV150", 0, "Public Money for the Ski Industry", "Public Support for the Ski Industry",
 "Whether the government should help ski resorts with lift upgrades, snow-making and promotion.",
 "Lobbyist meeting", "BO25+; BO04+; BO23-; BO11-",
 "Skiing fills inns and shops through the winter; upgrades keep resorts competitive.",
 "Resorts are private businesses and a warming climate makes the support a poor long-term bet.",
 "Resort towns, inns and seasonal workers.", "Taxpayers and the climate.",
 "Resort towns say winter tourism will fade without new lifts and snow-making. Critics ask why the public should pay. Pick a side, then take the meeting.",
 "the ski industry support plan", "resort towns", [
 (LM, "Lobbyist Meeting on Ski Resort Support", [("How many winter jobs depend on the lifts?", "Workforce", "f"), ("Would the resorts invest without public money?", "Evidence", "b"), ("What do you give the public in return?", "Support", "p"), ("Who decides which resorts qualify?", "Fairness", "d")]),
 (TH, "Town Hall on the Winter Season", [("Our inn is empty in a poor snow year. Can you help?", "Livelihood", "e"), ("Is snow-making a good use of power and water?", "Energy", "f"), ("Why help resorts and not the bus line?", "Priority", "b"), ("Could the resorts offer something to residents?", "Cooperation", "u")]),
 (SS, "Study Session on Winter Tourism", [("What do models say about snow in thirty years?", "Risk", "f"), ("How much of the money would leave with owners?", "Money", "b"), ("Could summer use replace winter income?", "Feasibility", "u"), ("What would you cut if the plan fails?", "Limits", "d")])]),

series(9, "LV151", 0, "Hot Spring Water Rights", "Who Controls the Hot Spring Water",
 "Whether the water of the local hot springs should stay under the control of the existing inns or be shared under a town-wide management plan.",
 "Town hall", "BO03+; BO25+; BO06-; BO10-",
 "Inns built the springs' reputation and their water rights should stay with them.",
 "The springs are a shared resource; wells that run dry hurt neighbors and farms.",
 "Established inns and their workers.", "Neighbors and farmers who share the water table.",
 "The old inns say the hot springs are theirs. Neighbors and farmers say the water is everyone's. Pick a side, then hear the town out.",
 "the hot spring water dispute", "innkeepers", [
 (TH, "Town Hall on the Hot Spring Water", [("Has the spring flow dropped, and who measured it?", "Evidence", "f"), ("My family has run this inn for five generations. Why should that change?", "Local customs", "e"), ("Why does a new inn get a well when we waited years?", "Fairness", "b"), ("Could the town share the water by a fair schedule?", "Compromise", "u")]),
 (SS, "Study Session on the Water Table", [("How far do the wells reach under the neighbors' fields?", "Impact", "f"), ("Who owns water under private land?", "Jurisdiction", "d"), ("What would a town plan cost to run?", "Cost", "f"), ("Would you set a limit on new wells?", "Limits", "p")]),
 (PC, "Press Conference on Hot Spring Rights", [("Are you for the inns or the neighbors?", "Position", "d"), ("Is this a plan to take the springs from the old families?", "Motive", "b"), ("What do you say to a farmer whose well is dry?", "Hardship", "e"), ("Can you promise the springs will be here for our grandchildren?", "Conservation", "p")])]),

series(10, "LV152", 1, "Protecting Shopping-Street Markets", "Shopping-Street Markets Against Big Stores",
 "Whether to limit large stores near old shopping streets to protect small merchants.",
 "Lobbyist meeting", "BO25+; BO03+; BO05-; BO26-",
 "Old shopping streets give a town its life; limits on big stores keep small merchants in business.",
 "Limits raise prices and protect owners from competition that shoppers benefit from.",
 "Small merchants and the streets around them.", "Shoppers who pay more and big retailers.",
 "Small merchants say big stores are emptying the old shopping street. Shoppers like the low prices. Pick a side, then face the lobbyists.",
 "the big-store limits", "merchants", [
 (LM, "Lobbyist Meeting on Big-Store Limits", [("How many shops have closed since the big store opened?", "Competition", "f"), ("Will a limit just raise prices on shoppers?", "Price", "b"), ("Who decides what counts as a big store?", "Definitions", "d"), ("Would you pair limits with help for old shops to improve?", "Support", "u")]),
 (TH, "Town Hall on the Shopping Street", [("My shop has been here forty years. Is that worth anything?", "Local customs", "e"), ("I shop at the big store because it is cheap. Why punish me?", "Cost of living", "b"), ("Could the street hold events to bring people back?", "Priority", "u"), ("What is the first thing you would do?", "Implementation", "p")]),
 (SS, "Study Session on Town Centers", [("What happened in towns that blocked big stores?", "Evidence", "f"), ("Do limits create jobs or only keep old ones?", "Workforce", "f"), ("Who pays for the street improvements?", "Money", "b"), ("Is this an ordinance or a national rule?", "Jurisdiction", "d")]),
 (PC, "Press Conference on the Shopping Street", [("Is this protecting merchants or blocking progress?", "Motive", "d"), ("Will you promise lower prices as well?", "Promises", "p"), ("Who gains if the street dies?", "Beneficiaries", "b"), ("What do you tell a shopper short of money?", "Hardship", "e")])]),
]
