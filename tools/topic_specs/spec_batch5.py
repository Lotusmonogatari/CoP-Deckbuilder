"""Batch 5: topics 41 to 51 (TP42 to TP52 minus TP01 already built). DRAFT for Cameron.
Topics 43 (ferry) and 48 (nuclear fuel) touch canon: Cameron said build normally; flagged for review."""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from _common import *

SERIES = [
series(41, "LV183", 0, "Part-Time Work Limits for Students", "Limits on Students' Part-Time Work",
 "Whether students should be limited in how many hours they may work part-time, or free to work as much as they need.",
 "Town hall", "BO11+; BO09+; BO25-; BO05-",
 "Long shifts cut into study and health; a limit protects students from being used as cheap labor.",
 "Many students need every hour to pay for school, and employers need their help.",
 "Students who work and the unions that speak for them.", "Small shops and firms that rely on student shifts.",
 "Many students work long shifts to pay for school. Some want a limit on their hours; others say a limit takes money from those who need it. Pick a side, then hear the students.",
 "the work hours limit", "students", [
 (TH, "Town Hall with Students", [("I work thirty hours a week to pay rent. What do I give up?", "Hardship", "e"), ("Why should anyone tell me how much I may earn?", "Fairness", "b"), ("Could study time be protected without a cap?", "Compromise", "u"), ("Will you hear from students again?", "Promises", "p")]),
 (LM, "Lobbyist Meeting with Shop Owners", [("How many shifts are covered by students?", "Workforce", "f"), ("Who pays if the shifts disappear?", "Impact", "d"), ("Are students paid fairly?", "Wages", "b"), ("Would owners agree to a schedule that fits classes?", "Feasibility", "u")]),
 (SS, "Study Session on Student Work", [("How do grades change with hours worked?", "Evidence", "f"), ("How many students work more than twenty hours?", "Metrics", "f"), ("Do students from poorer families work more?", "Student housing", "f"), ("What would a limit cost a student in a year?", "Cost", "d")])]),

series(42, "LV184", 1, "Keeping the Soya Rail Line Running", "Keeping the Sōya Rail Line Running",
 "Whether the state should keep the loss-making Sōya line running, or close it and replace it with buses.",
 "Hearing", "BO04+; BO14+; BO23-; BO05-",
 "The line is a lifeline for towns in the far north; closing it takes away what is left of their connection.",
 "The line loses money every year and buses can do the job at a fraction of the cost.",
 "Northern towns and those who ride the line.", "Taxpayers who pay the loss.",
 "The Sōya line carries few riders and loses money. Northern towns say it is their lifeline. Pick a side, then take it to the committee.",
 "the Sōya line", "riders", [
 (CON, "Hearing on the Sōya Line", [("How many riders a day, and how many a year ago?", "Metrics", "f"), ("What does the line cost the state each year?", "Cost", "f"), ("Would buses reach every station?", "Transit", "d"), ("Will you commit to a review before any closing?", "Commitment", "p")]),
 (TH, "Town Hall at the Last Station", [("My mother takes this train to the hospital.", "Care", "e"), ("Why keep an empty train running?", "Priority", "b"), ("Could the line run on fewer days?", "Compromise", "u"), ("When will the next timetable be set?", "Promises", "p")]),
 (SS, "Study Session on Northern Transit", [("What happens to a town after its line closes?", "Rural decline", "f"), ("How do tourists reach the north?", "Tourism", "f"), ("Who owns the track?", "Jurisdiction", "d"), ("Could the towns share the cost?", "Funding", "u")])]),

series(43, "LV185", 2, "Passenger Ferry to the Northern Island", "A Passenger Ferry to the Northern Island",
 "Whether the state should fund a regular passenger ferry to the northern island.",
 "Hearing", "BO04+; BO07+; BO22-; BO23-",
 "A regular ferry ties the island to the mainland for work, care and trade.",
 "A ferry is costly and carries few riders, and an island link is a matter of security as well as money.",
 "Island and port towns, and the fishers who sail the route.", "Taxpayers and those who raise security concerns.",
 "Islanders want a regular ferry to the mainland. Others question the cost and the questions it raises. Pick a side, then take it to the committee.",
 "the ferry plan", "islanders", [
 (CON, "Hearing on the Island Ferry", [("How many passengers would use the ferry each year?", "Metrics", "f"), ("Who would run it, the state or a firm?", "Accountability", "d"), ("What does it cost to run in winter?", "Cost", "f"), ("Will you commit to the winter schedule?", "Commitment", "p")]),
 (TH, "Town Hall at the Pier", [("My children go to school on the mainland. How do they get there?", "Care", "e"), ("Why should the whole country pay for the island?", "Fairness", "b"), ("Could cargo help pay for the ferry?", "Feasibility", "u"), ("When would the first crossing be?", "Promises", "p")]),
 (SS, "Study Session on Sea Routes", [("How often are the seas too rough to cross?", "Safety", "f"), ("What do other regions pay for island ferries?", "Evidence", "f"), ("Which port would the ferry use?", "Infrastructure", "d"), ("Would it carry visitors too?", "Tourism", "u")])]),

series(44, "LV186", 1, "Carbon Storage Under the Harbor", "Carbon Storage Under the Harbor",
 "Whether carbon dioxide from industry should be stored in rock under the harbor.",
 "Policy study", "BO16+; BO05+; BO07-; BO06-",
 "Storage keeps industry running and cuts emissions, and the rock under the harbor is suited to it.",
 "Storage under a fishing harbor risks leaks that fall on fishers and neighbors, and delays real cuts.",
 "Industrial firms and those who want lower emissions.", "Fishers and neighbors beside the harbor.",
 "A plan would store carbon dioxide in rock under the harbor. Fishers and neighbors fear a leak. Pick a side, then follow the study.",
 "the carbon storage plan", "neighbors", [
 (SS, "Study Session on Carbon Storage", [("How likely is a leak, and who measured it?", "Risk", "f"), ("What does storage cost for each ton?", "Cost", "f"), ("Who monitors the site for decades?", "Oversight", "d"), ("Would you accept an independent review?", "Credibility", "u")]),
 (TH, "Town Hall at the Harbor", [("My boat works over that rock. Who pays if it leaks?", "Compensation", "e"), ("Why should we carry the risk for the factories?", "Fairness", "b"), ("What will the plan do for local jobs?", "Workforce", "f"), ("Will the results be shared?", "Transparency", "p")]),
 (ENV, "Hearing on Underground Storage", [("What does storage do to the fish?", "Wildlife", "f"), ("Is this a delay in cutting emissions?", "Motive", "b"), ("Who owns the stored carbon?", "Jurisdiction", "d"), ("Will you require a bond from the firms?", "Accountability", "p")])]),

series(45, "LV187", 2, "Casino Resort by the Lake", "A Casino Resort by the Lake",
 "Whether a casino resort should be allowed on the shore of the lake.",
 "Town hall", "BO05+; BO25+; BO06-; BO19-",
 "A resort brings visitors, jobs and tax revenue to a lakeside town in decline.",
 "A casino brings crowds, debt and crime, and the lake belongs to the neighbors, not an investor.",
 "Business owners and workers who want the jobs.", "Neighbors, temples and families who fear the harm.",
 "A developer wants to build a casino resort on the lake. Some see jobs; others see harm to the town. Pick a side, then hear the town.",
 "the casino resort", "neighbors", [
 (TH, "Town Hall by the Lake", [("The resort will bring work for my children.", "Workforce", "e"), ("Who helps the families that gamble away their money?", "Hardship", "b"), ("Could the resort be smaller?", "Compromise", "u"), ("Will the town have a vote?", "Participation", "p")]),
 (LM, "Lobbyist Meeting with the Developer", [("Who owns the resort, and where do the profits go?", "Money", "b"), ("How many local people will be hired?", "Workforce", "f"), ("What will you pay for the roads?", "Infrastructure", "d"), ("Would you accept limits on gambling hours?", "Limits", "u")]),
 (SS, "Study Session on Resort Towns", [("What happened in towns that opened a casino?", "Evidence", "f"), ("What are the costs of gambling harm?", "Cost", "f"), ("How many visitors will come?", "Tourism", "f"), ("Who supervises the casino?", "Oversight", "d")])]),

series(46, "LV188", 1, "Offshore Wind in Ishikari Bay", "Offshore Wind in Ishikari Bay",
 "Whether wind turbines should be built offshore in Ishikari Bay.",
 "Policy study", "BO16+; BO05+; BO07-; BO06-",
 "Wind gives clean power and jobs, and the bay is windy and close to demand.",
 "Turbines will disrupt the fishing grounds and the view, and the benefits go to distant firms.",
 "Firms and workers who want clean energy jobs.", "Fishers and coast neighbors.",
 "A wind project would put turbines in Ishikari Bay. Fishers say it will cut into their grounds. Pick a side, then follow the study.",
 "the offshore wind project", "fishers", [
 (SS, "Study Session on Offshore Wind", [("How much power will the turbines make?", "Energy", "f"), ("What happens to the fishing grounds?", "Wildlife", "f"), ("Who pays for the cable to shore?", "Cost", "d"), ("Would the fishers be paid for lost grounds?", "Compensation", "u")]),
 (TH, "Town Hall at the Harbor", [("My grandfather fished that bay. Where do I fish now?", "Livelihood", "e"), ("Will the turbines spoil the view?", "Tourism", "b"), ("Will local firms get the work?", "Workforce", "d"), ("Will the fishers be asked before the site is chosen?", "Consultation", "p")]),
 (LM, "Lobbyist Meeting with the Wind Firm", [("Who owns the turbines?", "Beneficiaries", "b"), ("What will the firm pay the town?", "Funding", "f"), ("What happens at the end of the project?", "Succession", "d"), ("Would the firm guarantee compensation?", "Commitment", "p")])]),

series(47, "LV189", 2, "Rail Tunnel Under Teine", "A Rail Tunnel Under Teine",
 "Whether the state should build a rail tunnel under Teine to speed the line to the city.",
 "Hearing", "BO14+; BO04+; BO23-; BO06-",
 "A tunnel would cut the trip and open the western towns to the city.",
 "The tunnel is the costliest option, and neighbors above it will live with years of digging.",
 "Commuters and the towns along the line.", "Taxpayers and neighbors above the tunnel.",
 "A tunnel under Teine would shorten the trip to the city by half an hour. The cost is large and the digging will take years. Pick a side, then take it to the committee.",
 "the Teine tunnel", "commuters", [
 (CON, "Hearing on the Teine Tunnel", [("What will the tunnel cost, and what could the money do instead?", "Cost", "f"), ("Who decided the tunnel was the best option?", "Accountability", "b"), ("How many riders will use it?", "Metrics", "f"), ("Will you publish the cost plan?", "Transparency", "p")]),
 (TH, "Town Hall in Teine", [("The digging will go under my house. Is it safe?", "Safety", "e"), ("How long will the noise last?", "Community strain", "d"), ("Will my commute really be shorter?", "Transit", "p"), ("Could a bus lane do the job?", "Compromise", "u")]),
 (SS, "Study Session on Tunnel Building", [("How often do tunnels run over budget?", "Risk", "f"), ("What does the ground under Teine look like?", "Evidence", "f"), ("Who pays if costs rise?", "Funding", "d"), ("Could the work be done in stages?", "Feasibility", "u")])]),

series(48, "LV190", 2, "Rokkasho Nuclear Fuel Question", "The Rokkasho Nuclear Fuel Question",
 "Whether the Rokkasho fuel facility should continue, with its cost and risk, or be wound down.",
 "Hearing", "BO05+; BO17+; BO26-; BO06-",
 "The facility holds energy and technical capacity that would be hard to rebuild.",
 "The facility has cost far more than planned and the risk falls on neighbors and the public.",
 "Energy firms and members who value the capacity.", "Consumers and neighbors who carry the risk and cost.",
 "The Rokkasho fuel facility has cost far more than planned. Some say it is worth keeping; others want it wound down. Pick a side, then take it to the committee.",
 "the Rokkasho facility", "neighbors", [
 (CON, "Hearing on Rokkasho", [("How much has been spent, and how much more is planned?", "Cost", "f"), ("Who is accountable for the delays?", "Accountability", "b"), ("What happens to the stored material if it closes?", "Safety", "d"), ("Will you require a public review?", "Oversight", "p")]),
 (TH, "Town Hall near the Facility", [("My family lives within ten kilometers. Are we safe?", "Safety", "e"), ("Who pays if there is an accident?", "Compensation", "b"), ("What will the town do for work if it closes?", "Workforce", "d"), ("Will the town be told first?", "Transparency", "p")]),
 (PC, "Press Conference on Rokkasho", [("Is this about energy or about pride?", "Motive", "b"), ("Is the price worth it for consumers?", "Price", "f"), ("Who decides when it is finished?", "Metrics", "d"), ("What would you tell the neighbors?", "Trust", "e")])]),

series(49, "LV191", 1, "Bluefin Tuna Quota", "The Bluefin Tuna Quota",
 "Whether the bluefin tuna quota should be raised for fishers, or kept strict to protect the stock.",
 "Lobbyist meeting", "BO07+; BO30+; BO26-; BO05-",
 "Fishers have followed the rules and the stock has recovered; the quota should reflect that.",
 "The stock is still fragile, and a higher quota risks the next collapse and the price of every fish.",
 "Fishers and coast towns.", "Those who want a strict quota and the buyers who pay higher prices.",
 "Bluefin tuna are returning, and fishers want a higher quota. Others say the stock is still fragile. Pick a side, then take the meeting.",
 "the tuna quota", "fishers", [
 (LM, "Lobbyist Meeting on the Tuna Quota", [("How many bluefin were counted this year?", "Evidence", "f"), ("Who sets the quota, and who audits it?", "Oversight", "d"), ("Who benefits from a higher quota?", "Beneficiaries", "b"), ("Would you accept a limit that rises slowly?", "Limits", "u")]),
 (TH, "Town Hall at the Fish Market", [("My boat sits in port while others catch the fish.", "Livelihood", "e"), ("What will we tell our children about empty seas?", "Wildlife", "e"), ("Will rule-breakers be punished?", "Fairness", "d"), ("Will the quota be reviewed each year?", "Promises", "p")]),
 (ENV, "Hearing on the Tuna Stock", [("What does the science say about the stock?", "Wildlife", "f"), ("Who paid for the study?", "Credibility", "b"), ("Do other nations follow the same quota?", "Jurisdiction", "d"), ("Will you publish the counts?", "Transparency", "p")])]),

series(50, "LV192", 1, "Housing for Seasonal Workers", "Housing for Seasonal Workers",
 "Whether the state should fund housing for seasonal farm and resort workers, or leave it to the employers and the market.",
 "Town hall", "BO10+; BO09+; BO06-; BO23-",
 "Farms and resorts cannot hire without housing, and workers should not sleep in vans.",
 "Housing for seasonal workers is the employers' cost, and neighbors should not carry the strain on their streets.",
 "Seasonal workers and the farms that need them.", "Neighbors and taxpayers.",
 "Farms and resorts cannot find workers because there is nowhere to sleep. Pick a side, then hear the town.",
 "the seasonal worker housing", "seasonal workers", [
 (TH, "Town Hall on Seasonal Workers", [("We need pickers, but there is nowhere to put them.", "Workforce", "e"), ("Why should my taxes house another man's workers?", "Fairness", "b"), ("Could employers share the cost?", "Cooperation", "u"), ("When will the first beds be ready?", "Promises", "p")]),
 (LM, "Lobbyist Meeting with Growers", [("How many workers do the farms need?", "Evidence", "f"), ("What do the workers pay for a bed now?", "Housing", "f"), ("Who inspects the housing?", "Oversight", "d"), ("Would growers pay for the housing?", "Funding", "b")]),
 (SS, "Study Session on Seasonal Housing", [("How many workers sleep in vehicles?", "Safety", "f"), ("Where could the housing be built?", "Zoning", "d"), ("What is the cost per bed?", "Cost", "f"), ("Could empty homes be used?", "Feasibility", "u")])]),

series(51, "LV193", 2, "Disaster-Preparedness Funding", "Disaster-Preparedness Funding",
 "Whether the state should fund a large preparedness program for earthquakes, snow and floods, or leave it to the towns.",
 "Hearing", "BO04+; BO21+; BO23-; BO05-",
 "Preparing costs less than recovering, and small towns cannot afford it alone.",
 "A large program spends today's money on a risk that may not arrive, and towns know their own needs.",
 "Mayors, care workers and families who live with the risk.", "Taxpayers and firms that pay for the program.",
 "Earthquakes, snow and floods strike Yezo every few years, and the towns are unevenly ready. Pick a side, then take it to the committee.",
 "the preparedness program", "residents", [
 (CON, "Hearing on Preparedness", [("What did the last disaster cost, and what would preparing have saved?", "Evidence", "f"), ("Who decides which towns come first?", "Priority", "d"), ("Where does the money come from?", "Funding", "b"), ("Will you publish the readiness of each town?", "Transparency", "p")]),
 (TH, "Town Hall on Disaster Plans", [("My mother cannot leave her bed. What is her plan?", "Care", "e"), ("Where is the nearest shelter?", "Safety", "e"), ("Will drills be held every year?", "Preparedness", "p"), ("Why should the cities pay for a rural flood?", "Fairness", "b")]),
 (SS, "Study Session on Disaster Readiness", [("How many shelters have supplies today?", "Metrics", "f"), ("Who runs the drills?", "Implementation", "d"), ("What did other regions learn after their last disaster?", "Cooperation", "u"), ("What would one year of the program cost?", "Cost", "f")])]),
]
