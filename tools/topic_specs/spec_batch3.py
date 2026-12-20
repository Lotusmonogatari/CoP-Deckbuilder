"""Batch 3: topics 21 to 30 (TP22 to TP31). DRAFT for Cameron."""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from _common import *

SERIES = [
series(21, "LV163", 2, "Seniors and Children Sharing Parks", "A Shared Park for Seniors and Children",
 "Whether a neighborhood park should be shared between seniors and children, or divided into separate quiet and play areas.",
 "Town hall", "BO12+; BO21+; BO06-; BO23-",
 "A shared park brings generations together and makes one good park out of two thin ones.",
 "Seniors need quiet and children need space; mixing them costs more in fixes than separate areas would.",
 "Families, children and older residents who want company.", "Neighbors who want quiet; taxpayers who pay for redesign.",
 "A neighborhood park is crowded with children, and older residents want somewhere quiet. Pick a side, then hear the neighbors.",
 "the shared park plan", "neighbors", [
 (TH, "Town Hall on the Shared Park", [("My grandmother cannot sit through a children's game. Where does she go?", "Care", "e"), ("Why should children give up their pitch?", "Shared space", "b"), ("Could the park be quiet in the morning and open in the afternoon?", "Compromise", "u"), ("When would the benches be built?", "Promises", "p")]),
 (SS, "Study Session on Park Design", [("What does a fenced quiet area cost?", "Cost", "f"), ("How many seniors use the park each day?", "Aging", "f"), ("Do shared parks work in other towns?", "Evidence", "f"), ("Who keeps the equipment safe?", "Safety", "d")]),
 (PC, "Press Conference on the Park", [("Is this a fight between young and old?", "Family support", "d"), ("Who decided this without asking the neighbors?", "Consultation", "b"), ("What will you do if the plan fails?", "Accountability", "p"), ("Whose park is it?", "Local customs", "e")])]),

series(22, "LV164", 2, "Late-Night Shop Hours", "Late-Night Shop Hours",
 "Whether shops should be allowed to stay open late at night, or kept to earlier closing hours.",
 "Lobbyist meeting", "BO25+; BO11+; BO06-; BO09-",
 "Late hours bring customers and jobs, and students and night workers have no other time to shop.",
 "Late hours mean worse jobs for staff and noise for neighbors.",
 "Shop owners, students and night workers.", "Neighbors and shop workers who do the late shifts.",
 "Shop owners want to stay open late. Neighbors and workers say the nights should be quiet. Pick a side, then take the meeting.",
 "the late hours plan", "shopkeepers", [
 (LM, "Lobbyist Meeting on Late Hours", [("How much do shops earn after nine at night?", "Money", "f"), ("Who works those late shifts, and for what pay?", "Wages", "b"), ("Would you pay a premium for night work?", "Workforce", "p"), ("Could a few streets try it first?", "Feasibility", "u")]),
 (TH, "Town Hall on Night Hours", [("My window faces the street. Who protects my sleep?", "Shared space", "e"), ("My shift ends at midnight. How do I get home?", "Safety", "e"), ("Are late shops a danger to children?", "Child safety", "b"), ("Will you check on the noise yourself?", "Promises", "p")]),
 (TV, "TV Debate on Night Shopping", [("Is this a service to the public or a convenience for a few?", "Purpose", "d"), ("Does it add jobs or only shift them?", "Evidence", "f"), ("What do night workers lose?", "Hardship", "b"), ("What would a fair middle look like?", "Compromise", "u")])]),

series(23, "LV165", 2, "Congestion Pricing in the Metro Core", "A Toll to Drive in the Metro Core",
 "Whether drivers should pay a toll to enter the busiest part of the metro core.",
 "Hearing", "BO14+; BO27+; BO25-; BO05-",
 "A toll clears the roads, speeds buses and pays for transit.",
 "A toll taxes shoppers and workers who have no other way to travel, and hurts the shops it drives away.",
 "Commuters on trains and buses; residents of the core.", "Drivers and shops that rely on car customers.",
 "Traffic in the metro core is slow and the air is poor. Some want a toll on cars; others say it will hurt shops and workers. Pick a side, then take it to the committee.",
 "the congestion toll", "commuters", [
 (CON, "Hearing on the Congestion Toll", [("How much does traffic cost the core each year?", "Road congestion", "f"), ("Where will the toll money go?", "Funding", "d"), ("Who pays if the toll is too high for workers?", "Fairness", "b"), ("Will you publish the results after a year?", "Metrics", "p")]),
 (LM, "Lobbyist Meeting on Core Traffic", [("What happened to sales in cities that charged tolls?", "Evidence", "f"), ("Who gains from the toll, besides the city?", "Beneficiaries", "b"), ("Could parking be priced instead?", "Feasibility", "u"), ("What happens to deliveries?", "Supply chains", "d")]),
 (TH, "Town Hall in the Core", [("I drive because the last train is at ten. Now what?", "Transit", "e"), ("My children breathe this air every day.", "Safety", "e"), ("Will the buses really come more often?", "Promises", "p"), ("What do you say to shops that lose customers?", "Livelihood", "b")])]),

series(24, "LV166", 2, "Preserving Old Wooden Townhouses", "Preserving Old Wooden Townhouses",
 "Whether the old wooden townhouses in the town center should be protected from demolition, or freed for new building.",
 "Town hall", "BO15+; BO19+; BO05-; BO16-",
 "The townhouses hold the town's memory; once torn down they cannot return.",
 "Protecting old buildings blocks new homes and shops and leaves owners with costly repairs.",
 "Neighbors, temples and those who value the town's character.", "Owners who want to build or sell; builders and firms.",
 "Old wooden townhouses line the town center, and owners want to sell them for new buildings. Pick a side, then hear the town.",
 "the townhouse protection plan", "owners", [
 (TH, "Town Hall on the Old Townhouses", [("My family has lived here for six generations. Do we have a say?", "Local customs", "e"), ("Who pays for the repairs on a house I cannot change?", "Fairness", "b"), ("Could the front be saved and the inside rebuilt?", "Compromise", "u"), ("When will the list of protected houses be published?", "Transparency", "p")]),
 (SS, "Study Session on Historic Buildings", [("How many townhouses are left, and how many are empty?", "Evidence", "f"), ("What does upkeep cost an owner each year?", "Cost", "f"), ("How have other towns paid for repairs?", "Funding", "f"), ("Who decides what is old enough to protect?", "Definitions", "d")]),
 (ADM, "Hearing on Protected Buildings", [("Does protection raise or lower land values?", "Price", "f"), ("Are the owners being asked to carry the town's memory alone?", "Burden", "b"), ("Is the fire risk in old wood houses acceptable?", "Safety", "d"), ("Will you commit funds for repairs?", "Commitment", "p")])]),

series(25, "LV167", 2, "Faster Permit Approvals", "Faster Building Permit Approvals",
 "Whether building permits should be approved on a short deadline, or kept to the full review.",
 "Hearing", "BO16+; BO05+; BO06-; BO26-",
 "Slow permits raise costs and delay homes; a deadline makes approvals fair and predictable.",
 "A short deadline cuts corners on safety and leaves neighbors with no time to object.",
 "Builders, firms and applicants waiting on a decision.", "Neighbors and buyers who rely on careful review.",
 "Permits can take a year, and builders say the wait drives up costs. Neighbors worry that a short deadline means missed checks. Pick a side, then take it to the committee.",
 "the fast permit rule", "applicants", [
 (CON, "Hearing on Permit Deadlines", [("How long does a permit take now, and why?", "Permit delays", "f"), ("What is checked in a full review that a short one would skip?", "Safety", "d"), ("Who is the authority, the civil service or the firm that pays?", "Accountability", "b"), ("Will you hire the staff the deadline needs?", "Workforce", "p")]),
 (LM, "Lobbyist Meeting with Builders", [("What does one month of delay cost a project?", "Cost", "f"), ("Would builders pay for faster review?", "Money", "d"), ("Who profits from the delay?", "Cronyism", "b"), ("Could simple permits move faster than complex ones?", "Feasibility", "u")]),
 (TH, "Town Hall on Building Permits", [("The building next door went up with no notice. Why?", "Consultation", "e"), ("My home is stuck in review for a year.", "Hardship", "e"), ("Will neighbors still be heard?", "Participation", "p"), ("How would you stop mistakes?", "Oversight", "d")])]),

series(26, "LV168", 1, "Shared Snow-Removal Budgets", "Sharing Snow-Removal Budgets Between Towns",
 "Whether snowy towns should share a snow-removal budget with the state, or each pay for their own roads.",
 "Policy study", "BO04+; BO30+; BO23-; BO27-",
 "Heavy snow is a burden no small town can carry alone; sharing spreads the risk.",
 "Sharing rewards towns that plan poorly and sends city taxes to pay for rural roads.",
 "Snowy towns and their mayors.", "Taxpayers and city residents who would pay.",
 "A hard winter can empty a small town's budget. Mayors want the cost shared; others ask why they should pay for someone else's snow. Pick a side, then follow the study.",
 "the snow-removal budget plan", "mayors", [
 (SS, "Study Session on Snow-Removal Costs", [("What did last winter cost the snowiest towns?", "Cost", "f"), ("How does the budget change in a mild year?", "Risk", "f"), ("Who decides which roads are cleared first?", "Priority", "d"), ("Would you pay a flat share or by snowfall?", "Compromise", "u")]),
 (TH, "Town Hall in a Snowed-In Town", [("The plow reached us on the fourth day. Why?", "Infrastructure", "e"), ("My father waited for an ambulance in the snow.", "Safety", "e"), ("Why should the city pay for our hills?", "Fairness", "b"), ("Will plows be ready before the first snow?", "Promises", "p")]),
 (FIN, "Hearing on Snow Budgets", [("Where will the shared money come from?", "Funding", "b"), ("Will towns be left with a bill the state promised to pay?", "Burden", "d"), ("How will you check the towns spend it well?", "Oversight", "f"), ("Is there a reserve for the worst winter?", "Preparedness", "p")])]),

series(27, "LV169", 2, "Timber Jobs for Young Workers", "Timber-Industry Jobs for Young Workers",
 "Whether the government should fund training and wages to bring young workers into the timber industry.",
 "Town hall", "BO30+; BO09+; BO11-; BO26-",
 "Forestry towns are losing their young people, and training gives them a living at home.",
 "Young workers should be free to choose their own work, and the public should not subsidize a trade that is shrinking.",
 "Forestry towns and the young people who stay.", "Students who want other paths; taxpayers.",
 "Forestry towns are aging, and the mills cannot find young workers. Others say the money is better spent elsewhere. Pick a side, then hear the town.",
 "the timber training plan", "mill workers", [
 (TH, "Town Hall at the Mill", [("My son wants to stay. What can he earn?", "Workforce", "e"), ("Is the work safe?", "Safety", "d"), ("Why subsidize a trade that is shrinking?", "Priority", "b"), ("When will training start?", "Promises", "p")]),
 (SS, "Study Session on Forestry Training", [("How many young workers entered forestry last year?", "Evidence", "f"), ("What does one trainee cost?", "Cost", "f"), ("How many stay after the training?", "Metrics", "f"), ("Could training count toward a degree?", "Graduate jobs", "u")]),
 (LM, "Lobbyist Meeting on Timber Wages", [("What do the mills pay a beginner?", "Wages", "f"), ("Who benefits from cheap training?", "Beneficiaries", "b"), ("Would the mills share the cost?", "Feasibility", "u"), ("What happens if timber prices fall?", "Risk", "d")])]),

series(28, "LV170", 2, "Protecting Family Noodle Shops", "Protecting Family Noodle Shops",
 "Whether family noodle shops should have rent and tax protection against chains and rising costs.",
 "Town hall", "BO03+; BO25+; BO26-; BO05-",
 "Family noodle shops hold neighborhoods together, and without protection the chains will take their place.",
 "Protecting some shops raises prices and keeps chains and newcomers out.",
 "Family shops and the neighbors who eat there.", "Customers who pay higher prices; chains and newer firms.",
 "Family noodle shops are closing as rents rise and chains move in. Some want them protected; others say the market should decide. Pick a side, then hear the neighborhood.",
 "the noodle shop protection plan", "shopkeepers", [
 (TH, "Town Hall at the Noodle Shop", [("My father opened this shop forty years ago. Does that count?", "Traditional crafts", "e"), ("Why should my rent be tied to someone else's shop?", "Fairness", "b"), ("Will my favorite shop still be here next year?", "Promises", "p"), ("Can the shops and chains share the street?", "Competition", "u")]),
 (LM, "Lobbyist Meeting on Shop Rents", [("How much have rents risen in five years?", "Price", "f"), ("Who owns the buildings, and who profits?", "Money", "b"), ("Would a rent limit empty the street of new shops?", "Impact", "d"), ("Could a tax break replace a rent limit?", "Feasibility", "u")]),
 (SS, "Study Session on Neighborhood Shops", [("How many family shops closed this year?", "Evidence", "f"), ("What does a chain bring that a family shop does not?", "Price", "d"), ("Which towns have tried protection?", "Metrics", "f"), ("What would success look like in five years?", "Purpose", "u")])]),

series(29, "LV171", 2, "Rebuilding or Closing Aging Bridges", "Rebuilding or Closing Aging Bridges",
 "Whether aging bridges should be rebuilt at public expense, or closed when the cost of repair is too high.",
 "Hearing", "BO04+; BO14+; BO23-; BO30-",
 "A bridge is a lifeline, and closing it cuts a town off from its work and its hospital.",
 "Rebuilding every old bridge costs more than the state can afford; the least-used should close.",
 "Towns and commuters who cross the bridge every day.", "Taxpayers and rural towns that fear a long wait for repairs.",
 "Dozens of old bridges are near the end of their life. Some towns need them; others say the repair bill is too high. Pick a side, then take it to the committee.",
 "the bridge repair plan", "commuters", [
 (CON, "Hearing on Aging Bridges", [("How many bridges are unsafe, and where?", "Safety", "f"), ("Who decides which bridge closes first?", "Priority", "d"), ("What does a detour cost the town each year?", "Cost", "f"), ("Will you publish the inspection results?", "Transparency", "p")]),
 (TH, "Town Hall at the Bridge", [("The ambulance must go forty minutes around. Is that acceptable?", "Infrastructure", "e"), ("Why spend millions on a bridge few cross?", "Funding", "b"), ("Could a smaller bridge do the job?", "Compromise", "u"), ("When will the repair begin?", "Promises", "p")]),
 (SS, "Study Session on Bridge Costs", [("How long does a bridge last with good care?", "Evidence", "f"), ("Who pays for repair, the state or the town?", "Jurisdiction", "d"), ("What did other regions do with old bridges?", "Metrics", "f"), ("Could tolls pay for repair?", "Feasibility", "u")])]),

series(30, "LV172", 2, "Cross-Party Package for Seafood Processing", "A Cross-Party Package for Seafood Processing",
 "Whether the Assembly should back a cross-party package of loans and training for seafood processing plants.",
 "Floor debate", "BO07+; BO30+; BO23-; BO26-",
 "Seafood plants employ whole coast towns, and a package gives them a way through the lean years.",
 "A package favors one industry, and its cost falls on taxpayers and on shoppers who pay more for fish.",
 "Coast towns, fishers and the workers in the plants.", "Taxpayers and shoppers.",
 "Seafood plants are closing along the coast. A package from several parties would keep them open, but some want no part of it. Pick a side, then take it to the floor.",
 "the seafood package", "plant workers", [
 (FD, "Floor Debate on the Seafood Package", [("How many plants have closed, and how many jobs went with them?", "Workforce", "f"), ("Why should other trades pay for this one?", "Fairness", "b"), ("Which parties are behind the package?", "Cooperation", "d"), ("Will you vote for it as written?", "Position", "p")]),
 (TH, "Town Hall at the Processing Plant", [("I have worked here twenty years. What happens to me?", "Livelihood", "e"), ("Where does the fish go if the plant closes?", "Supply chains", "d"), ("Will the loans be repaid?", "Risk", "b"), ("Will the training lead to work?", "Graduate jobs", "p")]),
 (LM, "Lobbyist Meeting on Seafood Loans", [("Who would receive the first loans?", "Beneficiaries", "f"), ("Is there a limit on any one plant?", "Limits", "d"), ("Who watches the money?", "Oversight", "b"), ("Could the plants share the cost?", "Feasibility", "u")])]),
]
