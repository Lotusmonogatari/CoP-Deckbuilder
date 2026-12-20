"""Batch 2: topics 11 to 20 (TP12 to TP21). DRAFT for Cameron. Sides are existing organizations only."""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from _common import *

SERIES = [
series(11, "LV153", 1, "Student Housing Costs", "Rent Help for Students",
 "Whether the government should fund rent help and public student housing, or leave the housing market to set student rents.",
 "Policy study", "BO11+; BO12+; BO05-; BO23-",
 "Rents near campuses have outrun student budgets; public help keeps study within reach.",
 "Rent aid mostly lifts rents and public housing is expensive; the market and landlords should respond.",
 "Students and families with a student at university.", "Taxpayers and landlords who face limits.",
 "Rents near the campuses keep rising. Students want help; others say help will only raise the rent. Pick a side, then follow the study.",
 "the student housing plan", "students", [
 (SS, "Study Session on Campus Rents", [("What share of a student's budget goes to rent now?", "Student housing", "f"), ("If aid is paid to students, who really receives it?", "Beneficiaries", "d"), ("What did public dormitories cost to build elsewhere?", "Cost", "f"), ("Would you cap rents near campuses?", "Limits", "p")]),
 (TH, "Town Hall with Students and Landlords", [("I sleep in my car two nights a week. What do I do?", "Hardship", "e"), ("My rent barely covers the repairs. Why am I the problem?", "Fairness", "b"), ("Could the university rent rooms in town?", "Cooperation", "u"), ("When would the first room open?", "Implementation", "p")]),
 (LM, "Lobbyist Meeting on Student Rent Help", [("Would landlords build more if rents were left alone?", "Supply chains", "f"), ("Who lobbies for the rent cap, and who pays them?", "Influence", "b"), ("What happens to part-time workers if rents fall?", "Impact", "f"), ("Would you accept a trial in two towns?", "Feasibility", "u")]),
 (PC, "Press Conference on Student Housing", [("Is this a handout to the young?", "Fairness", "d"), ("Are students really worse off than their parents?", "Generational fairness", "f"), ("Will rents drop next year?", "Promises", "p"), ("What do you say to a family that cannot afford this?", "Hardship", "e")])]),

series(12, "LV154", 1, "School Lunch Funding", "Free School Lunches",
 "Whether every school should serve a free lunch funded by the state, or whether lunches should stay a family cost with help only for those in need.",
 "Town hall", "BO12+; BO21+; BO23-; BO04-",
 "A free lunch ends hunger at school and removes any stigma for children who need help.",
 "Universal lunches cost the public a great deal and spend on families that can pay.",
 "Children, parents and school staff.", "Taxpayers and town budgets that share the cost.",
 "Some children come to school hungry. Parents want a free lunch for everyone; others want help only for those in need. Pick a side, then hear the families.",
 "the free lunch plan", "parents", [
 (TH, "Town Hall on School Lunches", [("How many children skip lunch because of the cost?", "School meals", "f"), ("My child is embarrassed to take the free meal. What then?", "Fairness", "e"), ("Why pay for families who can afford it?", "Benefit targeting", "b"), ("When could the first school start?", "Implementation", "p")]),
 (SS, "Study Session on Lunch Programs", [("What does a free lunch cost per child per year?", "Cost", "f"), ("Does a meal change how children learn?", "Evidence", "f"), ("Could farms near the school supply the food?", "Cooperation", "u"), ("Who inspects the quality of the meals?", "Oversight", "d")]),
 (FIN, "Hearing on Funding School Lunches", [("Where does the money come from, taxes or cuts?", "Funding", "b"), ("Will towns be left with a bill the state promised to pay?", "Burden", "d"), ("Is there a smaller plan that still reaches hungry children?", "Compromise", "u"), ("Will you guarantee funding for five years?", "Commitment", "p")])]),

series(13, "LV155", 1, "Tax Relief for Sake Breweries", "Tax Relief for Small Sake Breweries",
 "Whether small sake breweries should receive a tax break to keep an old craft alive.",
 "Lobbyist meeting", "BO13+; BO10+; BO23-; BO26-",
 "Small breweries carry a craft tradition and local rice markets; tax relief keeps them going.",
 "A tax break for one trade is unfair to others and costs revenue.",
 "Brewers and the farmers who sell them rice.", "Taxpayers and other trades that receive no break.",
 "Small breweries say taxes are closing the old brewers. Critics ask why one trade should get a break. Pick a side, then take the meeting.",
 "the sake tax break", "brewers", [
 (LM, "Lobbyist Meeting on Sake Tax Relief", [("How many breweries have closed in ten years?", "Tax relief", "f"), ("Do you want a break for all brewers or only the small ones?", "Scope", "d"), ("Does the relief reach farmers or only brewers?", "Beneficiaries", "b"), ("Would you accept a time limit?", "Limits", "p")]),
 (SS, "Study Session on Craft Brewing", [("What would the lost revenue be each year?", "Cost", "f"), ("Do export sales grow if the tax is lower?", "Export gains", "f"), ("Could a quality label help more than a break?", "Quality marks", "u"), ("Who keeps the old methods if a brewery closes?", "Master teachers", "e")]),
 (TH, "Town Hall at the Brewery", [("My family's brewery is two hundred years old. Does that count?", "Traditional crafts", "e"), ("Why should my taxes support a drink?", "Fairness", "b"), ("What happens to the rice farmers if breweries close?", "Livelihood", "d"), ("Will you visit the brewery before you vote?", "Promises", "p")])]),

series(14, "LV156", 1, "Support for Domestic Car Making", "Support for Domestic Car Manufacturing",
 "Whether the government should support Yezo's car makers with subsidies and purchasing preference.",
 "Hearing", "BO09+; BO05+; BO26-; BO16-",
 "Car plants employ thousands; support keeps skills and supply chains in Yezo.",
 "Subsidies keep an old industry alive at consumers' expense and slow the move to better products.",
 "Plant workers, parts makers and the towns around the plants.", "Car buyers and taxpayers.",
 "Car plants employ thousands, and the makers say they need help to compete. Critics say the money is better spent elsewhere. Pick a side, then take it to the committee.",
 "the car industry support plan", "plant workers", [
 (CON, "Hearing on the Car Industry", [("How many jobs depend on the plants staying open?", "Workforce", "f"), ("Is the plan to save the plants or to save the owners?", "Cronyism", "b"), ("What do buyers get from a purchasing preference?", "Price", "f"), ("Will you commit to a review after three years?", "Oversight", "p")]),
 (LM, "Lobbyist Meeting with the Car Makers", [("What would the makers invest if support is given?", "Business investment", "f"), ("Who owns the plants, and where do profits go?", "Money", "b"), ("Is support tied to building electric models?", "Energy transition", "d"), ("Could the support be paid per job kept?", "Feasibility", "u")]),
 (TV, "TV Debate on the Car Industry", [("Is it wise to prop up an old industry?", "Priority", "d"), ("What would you tell a worker who is laid off?", "Hardship", "e"), ("Does support help the buyers who pay for it?", "Fairness", "b"), ("What does Yezo make that others cannot?", "Competition", "f")])]),

series(15, "LV157", 1, "Shrine Festival Funding and Modernizing", "Funding the Old Festival or Modernizing It",
 "Whether the public should fund the traditional shrine festival as it is, or help the festival modernize with new crowds, safety and costs.",
 "Town hall", "BO20+; BO15+; BO16-; BO23-",
 "The festival carries a community's identity; public money keeps it as it has always been.",
 "The festival must change to survive, and public money should not freeze it.",
 "Shrines, festival groups and the families who carry the floats.", "Taxpayers and the festival's newer participants who want change.",
 "The shrine festival draws crowds and costs more each year. Some want public support for the old way; others want change. Pick a side, then hear the town out.",
 "the festival funding plan", "festival volunteers", [
 (TH, "Town Hall on the Shrine Festival", [("Who carries the float if the young leave?", "Volunteer value", "e"), ("Why must the festival change at all?", "Local customs", "d"), ("What do the crowds cost the neighbors?", "Festival crowds", "b"), ("Will the festival be safer this year?", "Safety", "p")]),
 (SS, "Study Session on Festival Costs", [("What does the festival cost, line by line?", "Festival economics", "f"), ("What share is paid by visitors?", "Money", "f"), ("Could a small fee fund the safety work?", "Feasibility", "u"), ("Who audits the festival accounts?", "Transparency", "d")]),
 (PC, "Press Conference on the Festival", [("Is this a matter of faith or of money?", "Purpose", "d"), ("Is the shrine asking for a handout?", "Fairness", "b"), ("What happens to the festival if funding stops?", "Stakes", "e"), ("Will you attend the festival?", "Promises", "p")])]),

series(16, "LV158", 1, "Open Data for the Assembly", "Publishing the Assembly's Data in Open Form",
 "Whether the Assembly should publish its votes, spending and committee records as open data anyone can search and reuse.",
 "Hearing", "BO08+; BO16+; BO17-; BO02-",
 "Open data lets voters and reporters see how members vote and spend, and holds everyone to account.",
 "Raw data can be misread and used against members, and it costs the Assembly staff time to clean and publish.",
 "Voters, reporters and researchers.", "Members who prefer less scrutiny; the Assembly's staff time.",
 "Reporters and researchers want every vote and every expense published in a form anyone can search. Some members say it is costly and open to misuse. Pick a side, then take it to the committee.",
 "the open data rules", "voters", [
 (NAT, "Hearing on Open Assembly Data", [("What would publishing every vote cost, and who pays?", "Cost", "f"), ("Which records would stay closed, and why?", "Secrecy", "d"), ("Does openness change how members vote?", "Impact", "f"), ("Will you publish your own records first?", "Transparency", "p")]),
 (MA, "Media Ambush on the Open Data Rules", [("Are you hiding something from the voters?", "Trust", "b"), ("Who decides what gets released?", "Oversight", "d"), ("Would you release your expenses today?", "Honesty", "p"), ("Is this for the public or for the press?", "Motive", "b")]),
 (SS, "Study Session on Government Data", [("How do other legislatures publish their votes?", "Evidence", "f"), ("Can private details be protected in an open file?", "Data privacy", "u"), ("Who will check that the numbers are right?", "Metrics", "d"), ("What would a first year of publishing look like?", "Implementation", "f")])]),

series(17, "LV159", 1, "Remote Work for Rural Towns", "Remote-Work Support for Rural Towns",
 "Whether the government should fund broadband, shared offices and moving grants so city workers can work from rural towns.",
 "Policy study", "BO30+; BO16+; BO14-; BO05-",
 "Remote workers bring income and young families to shrinking towns.",
 "Subsidies attract few workers and the money would do more good in schools, clinics and buses.",
 "Rural towns and people who can work from anywhere.", "Taxpayers and the commuter and city businesses that lose out.",
 "Rural towns say remote workers could keep their schools open. Others say the plan will not bring them. Pick a side, then follow the study.",
 "the remote work plan", "rural families", [
 (SS, "Study Session on Remote Work and Rural Towns", [("How many remote workers have moved to rural towns so far?", "Evidence", "f"), ("What does a shared office cost per desk?", "Cost", "f"), ("Do the newcomers stay after the grant ends?", "Rural incentives", "d"), ("Would you require a minimum stay?", "Limits", "p")]),
 (TH, "Town Hall in a Shrinking Town", [("Our school has twelve children. Will this help?", "Rural schools", "e"), ("Will the newcomers push up our rents?", "Housing", "b"), ("Is the broadband really coming?", "Rural broadband", "p"), ("What would you ask the newcomers to do for the town?", "Community strain", "u")]),
 (LM, "Lobbyist Meeting on Rural Offices", [("Which firms would send workers out of the city?", "Business investment", "f"), ("Who gets the building contracts?", "Cronyism", "b"), ("Could a firm be asked to share the cost?", "Feasibility", "u"), ("What is the plan if the offices stand empty?", "Risk", "d")])]),

series(18, "LV160", 1, "Pedestrian-Only Shopping Streets", "Closing the Shopping Street to Cars",
 "Whether the main shopping street should be closed to cars and opened to pedestrians.",
 "Lobbyist meeting", "BO25+; BO06+; BO14-; BO05-",
 "Walkers spend more and linger; a car-free street makes the town center a place people want to be.",
 "Closing the street cuts deliveries and customers who drive, and pushes traffic into side streets.",
 "Shops that depend on foot traffic; residents who want quiet.", "Drivers, delivery firms and merchants who rely on cars.",
 "The town wants to close the main shopping street to cars. Shops are split and drivers are worried. Pick a side, then take the meeting.",
 "the car-free street plan", "shopkeepers", [
 (LM, "Lobbyist Meeting on the Car-Free Street", [("What happened to sales in towns that closed their streets?", "Evidence", "f"), ("How will deliveries reach the shops?", "Implementation", "d"), ("Who pays for the new paving?", "Cost", "b"), ("Would you try it on weekends first?", "Feasibility", "u")]),
 (TH, "Town Hall on the Main Street", [("My customers drive from far away. Will they come?", "Livelihood", "e"), ("Where will older people park?", "Access", "b"), ("Can children play safely if cars are gone?", "Child safety", "e"), ("When would a trial begin?", "Promises", "p")]),
 (SS, "Study Session on Traffic and Shops", [("Where does the traffic go when the street closes?", "Road congestion", "f"), ("Are the side streets ready?", "Infrastructure", "d"), ("Who counts the pedestrians?", "Metrics", "f"), ("What would count as success after a year?", "Purpose", "u")])]),

series(19, "LV161", 1, "Paper Versus Digital in Town Offices", "Moving Town Office Filing Online",
 "Whether town offices should move to digital filing, or keep paper forms for residents who prefer them.",
 "Hearing", "BO16+; BO23+; BO15-; BO03-",
 "Digital filing is faster and cheaper; towns can serve more people with fewer staff.",
 "Many residents, especially older ones, rely on paper and counter service; going online leaves them behind.",
 "Residents who like convenience; town budgets.", "Residents who cannot use the system; the town clerks.",
 "Town offices want to move forms online. Older residents say they will be left at the counter. Pick a side, then take it to the committee.",
 "the digital filing plan", "residents", [
 (ADM, "Hearing on Digital Filing in Town Offices", [("How much does paper cost the town each year?", "Cost", "f"), ("Who helps a resident who cannot use a computer?", "Digital access", "e"), ("Are residents' files safe online?", "Data security", "d"), ("Will you keep a counter open for everyone?", "Commitment", "p")]),
 (TH, "Town Hall on Going Online", [("My mother has never touched a computer. What does she do?", "Care", "e"), ("Why spend money on a system that may fail?", "Risk", "b"), ("Could volunteers teach people how to use it?", "Cooperation", "u"), ("What will the office do when the system goes down?", "Preparedness", "d")]),
 (SS, "Study Session on Digital Town Offices", [("Which towns moved online and how did it go?", "Evidence", "f"), ("How long until the savings pay for the system?", "Metrics", "f"), ("Who owns the data the town collects?", "Data privacy", "b"), ("Could both systems run together for a few years?", "Flexibility", "u")])]),

series(20, "LV162", 2, "Pay for Student Internships", "Paying Student Interns",
 "Whether student interns should have to be paid at least a minimum wage.",
 "Floor debate", "BO09+; BO11+; BO05-; BO25-",
 "Unpaid internships favor families who can afford to work for nothing; pay opens careers to everyone.",
 "Small firms cannot afford to pay interns and will offer fewer places, leaving students with nothing.",
 "Students and families who cannot support unpaid work.", "Small employers who may offer fewer internships.",
 "Many internships pay nothing and favor students whose families can cover the cost. Employers say pay will end places. Pick a side, then take it to the floor.",
 "the paid internship rule", "interns", [
 (FD, "Floor Debate on Paid Internships", [("Are interns workers or are they students?", "Internship rules", "d"), ("How many places would vanish if pay were required?", "Evidence", "f"), ("What do you say to a student who cannot afford to work free?", "Hardship", "e"), ("Will you vote for it without exceptions?", "Position", "p")]),
 (LM, "Lobbyist Meeting on Internship Pay", [("What would pay cost a small firm in a year?", "Cost", "f"), ("Does the rule apply to non-profits too?", "Scope", "d"), ("Who benefits if interns are cheap labor?", "Beneficiaries", "b"), ("Would a wage subsidy help firms hire?", "Feasibility", "u")]),
 (TV, "TV Debate on Unpaid Work", [("Is an unpaid internship a ladder or a gate?", "Fairness", "d"), ("Does experience count as pay?", "Wages", "b"), ("What would the first year look like?", "Implementation", "f"), ("What is a fair stipend for a student?", "Money", "u")])]),
]
