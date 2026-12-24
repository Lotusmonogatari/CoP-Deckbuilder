#!/usr/bin/env python3
"""Cameron, 2026-12-24: nine people for each city's Office Hours, so a second trip brings new faces. Twenty people from Yezo who are already in
the game (four for each city) each get a question on that room's topic and may come to that room. All Claude's drafts. Safe to run twice."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import wbx

book = wbx.WB("design/Game_Workbook.xlsx")
ROOM = {"TP90": "ST796", "TP93": "ST810", "TP100": "ST832", "TP105": "ST850", "TP110": "ST868"}

# (visitor, topic, question, best letter, worst letter, {letter: (answer, effects, reply, reaction)})
QUESTIONS = [
# --- Washington: Accepting American Approval of Medicines ---
("VI172", "TP90", "I give the injections at the kitchen table, with nobody to ask. If a label was written for America, who will write mine?", "B", "C", {
 "A": ("The maker, in our language, before the first box is sold.", "BO21 +1; BO26 +1; BO05 -1", "In our language and in a decent size, please. I read them by the light over the stove.", "Holds an imaginary box at arm's length."),
 "B": ("Our Department, with a visiting nurse in the room.", "BO21 +3; BO23 -1", "In the room! I would bring the box that nearly caught me out, and we could start with that.", "Takes a small box out of {their} bag."),
 "C": ("The dose is a number, and numbers are the same everywhere.", "BO05 +1; BO21 -2", "The number is. The spoon that it is measured with is not.", "Shuts the bag quietly."),
 "D": ("I would keep such medicines in hospitals to begin with.", "BO26 +2; BO21 -1", "That would be safer. It is also a long drive for the people I see.", "Looks at {their} car keys.")}),
("VI132", "TP90", "My ambulance carries what the list allows. If the list grows, who will teach the crews what the new things do?", "A", "D", {
 "A": ("The review should pay for training before the first use.", "BO21 +3; BO23 -2", "Then we would open the box knowing what is in it. You would be surprised how pleasant that is.", "Breathes out and nods."),
 "B": ("Each hospital could teach the crews that it works with.", "BO21 +1; BO04 +1; BO30 -1", "Ours would. I am thinking of the crew two valleys over, whose hospital is a room.", "Draws a road on the desk with one finger."),
 "C": ("The makers should send someone, at their own cost.", "BO23 +1; BO21 +1; BO05 -1", "They will send somebody cheerful. I would like somebody who has worked at night.", "Smiles with one side of {their} mouth."),
 "D": ("The instructions are usually printed on the inside of the lid.", "BO05 +1; BO21 -2", "They are. I have read a lid by flashlight, on a curve.", "Puts {their} cap back on.")}),
("VI137", "TP90", "I put the boxes on the shelf, and people ask me if the foreign ones are safe. What may I tell them in one sentence?", "C", "B", {
 "A": ("That both countries have tested it, one after the other.", "BO12 +2; BO26 -1", "It is short, and I can say it while I wrap. I hope that it is as true as it is short.", "Practices the sentence without a sound."),
 "B": ("That they should ask the pharmacist, and not the assistant.", "BO26 +1; BO12 -1; BO21 -1", "They do ask the pharmacist. Then they come back and ask me if the pharmacist meant it.", "Straightens a row that is not there."),
 "C": ("That it was checked, and that the date is on the box.", "BO26 +2; BO12 +1; BO05 -1", "I can point at a date. It is much easier than pointing at a country.", "Points at the air, delighted."),
 "D": ("That nothing is quite safe, and that we watch it closely.", "BO21 +2; BO12 -1", "It is honest. I shall say the second half first.", "Tilts {their} head one way, and then the other.")}),
("VI77", "TP90", "The families I speak for have a child with a condition that has no name in our forms. Where would they stand in this line?", "A", "D", {
 "A": ("At the front. The rarest conditions should go first.", "BO12 +2; BO21 +1; BO23 -1", "At the front. I would like to be the one who tells them, if you do not mind.", "Presses a folder flat with both hands."),
 "B": ("Beside the others, with a person who knows their file.", "BO21 +2; BO12 +1; BO23 -1", "A person who knows the file would change their week. They have told the story eleven times.", "Writes down the words one person."),
 "C": ("In the full review, which I would ask to be quicker.", "BO26 +2; BO12 -1", "They have waited well so far. I will not tell them that you said quicker until it is.", "Nods without smiling."),
 "D": ("We need a name for the condition before we can begin.", "BO26 +1; BO12 -3", "So do they. It was the first thing that they asked us for.", "Gathers {their} papers slowly.")}),
# --- Lima: Copper from Peru ---
("VI188", "TP93", "Our ships would carry this copper north, and a ship hates an empty hold. What will Yezo send back to Callao?", "B", "C", {
 "A": ("Machine parts, if the makers will promise the space.", "BO05 +2; BO23 -1", "A promise from a maker is a fine thing. I would like it with a date and a weight.", "Opens a small notebook ruled in columns."),
 "B": ("Whatever the two harbors agree on. I would bring them together.", "BO05 +1; BO07 +1; BO17 -1", "Two harbors at one table. We have wanted that for a long time, and we would pay for the lunch.", "Bows, and then bows again."),
 "C": ("The return trip is the shipping company's own affair.", "BO23 +1; BO05 -2", "It is, and we put it in the price. You will find it there, on the second page.", "Closes the notebook with a snap."),
 "D": ("Let us settle the mines first and speak of ships later.", "BO26 +2; BO05 -1", "As you like. The ship is patient. The people who own it are a little less so.", "Checks {their} watch, politely.")}),
("VI55", "TP93", "When the copper is late, my line stops and I send forty people home at noon. Would this contract keep them until five?", "D", "A", {
 "A": ("No contract can promise that. Stoppages are part of the trade.", "BO23 +1; BO09 -2", "I know that they are. I was hoping for someone who would mind.", "Folds {their} gloves together."),
 "B": ("It should, if the mines have their neighbors' consent.", "BO05 +2; BO23 -1", "So a quarrel over there is a short day over here. I will put it to them in that way.", "Nods as though a sum had come out."),
 "C": ("I would ask for a store of ore that lasts a month.", "BO05 +1; BO09 +1; BO23 -2", "A month in the yard! I could look at it from the window when I am worried.", "Looks toward the window."),
 "D": ("I would write their pay for short days into the bill.", "BO09 +3; BO05 -1", "Then I could send them home and look at them while I do it. Thank you.", "Lets {their} shoulders drop.")}),
("VI52", "TP93", "I sell our cable abroad, and customers now ask where the copper was born. What paper will you give me to show them?", "A", "D", {
 "A": ("One with the mine's name and the date of the vote.", "BO26 +2; BO05 +1; BO23 -1", "A name and a date! I can sell with that. I have sold with a good deal less.", "Rubs {their} hands together."),
 "B": ("A certificate from Peru, which we would check each year.", "BO17 +1; BO05 +1; BO26 -1", "They will ask who checks. I shall say that you do, and you must then do it.", "Raises one finger, cheerfully."),
 "C": ("Your own word, and an inspector if they doubt it.", "BO23 +2; BO26 -1", "My word is good in four ports. I would need something for the others.", "Counts four fingers and stops."),
 "D": ("Tell them that copper is copper wherever it comes from.", "BO05 +1; BO26 -2", "I have told them so for years. They have begun to buy from someone who says something else.", "Slides {their} sample case shut.")}),
("VI69", "TP93", "Our members melt this ore, and theirs dig it. Would the consent that you speak of include the people with the shovels?", "C", "B", {
 "A": ("The valley first. The miners' own union can speak for them.", "BO30 +1; BO09 +1; BO05 -1", "They can speak, and loudly. They would like to be asked before the ink is dry.", "Leans back and folds {their} arms."),
 "B": ("Consent is about land. Wages are another conversation.", "BO05 +2; BO09 -2", "It always is another conversation. We have never been told on which day.", "Puts {their} pin straight."),
 "C": ("Yes. I would ask for both signatures, side by side.", "BO09 +3; BO05 -2", "Side by side. I will take that home, and they will read it aloud at the furnace.", "Offers a very firm handshake."),
 "D": ("I would ask their labor office to certify the mines.", "BO17 +1; BO09 +1; BO05 -1", "Good. We will ring their members on the same day and compare what we hear.", "Makes a note in block capitals.")}),
# --- Rome: A Power-Chip Line with Catania ---
("VI54", "TP100", "My laboratory can test these chips, and so can Catania's. If the two results disagree, whose do you believe?", "D", "A", {
 "A": ("Ours. We are the ones who will be paying for it.", "BO23 +1; BO16 -2", "I would like to be believed for a better reason than that.", "Takes off {their} glasses and cleans them."),
 "B": ("Neither, until a third laboratory has looked.", "BO26 +2; BO16 -1", "It is slow, and it is correct. I have a third one in mind, and they will be insufferable.", "Smiles in spite of {their} own objection."),
 "C": ("Whichever has published the way that it tested.", "BO16 +2; BO05 -1", "Then we should both publish. I wonder which of us will tidy up first.", "Glances at {their} own folder with some guilt."),
 "D": ("Both. A disagreement is where I would send the money next.", "BO16 +3; BO23 -2", "You have no idea how seldom I hear that. May I have it on a card?", "Holds out a pen at once.")}),
("VI72", "TP100", "Half of my engineering class is learning Italian from songs. Will there be places for us in Catania, or only for people with degrees?", "B", "C", {
 "A": ("Places for graduates, and a summer for the rest of you.", "BO11 +1; BO16 +1; BO23 -1", "A summer is not nothing. By August we would know the second verse.", "Hums one line and stops."),
 "B": ("Thirty places a year, and the fare written into the pact.", "BO11 +3; BO23 -2", "The fare as well! Nobody ever remembers the fare. I am going to stand up now, sorry.", "Stands up, and sits down again."),
 "C": ("Finish your studies here first, and then we shall see.", "BO23 +1; BO11 -2", "We shall see is what my grandparents say about the car.", "Pulls {their} sleeves over {their} hands."),
 "D": ("I would rather bring their teachers to your college.", "BO11 +1; BO30 +1; BO16 -1", "Then more of us could go to class. Fewer of us could go to the beach. It is fair.", "Laughs and writes it down.")}),
("VI23", "TP100", "I was asked to put money into this line, and I said that I would wait to see what the government does. What will it do?", "A", "D", {
 "A": ("It pays last, after your money has passed the first test.", "BO23 +2; BO05 -1", "Ha! You want me to jump first. It is what I would have asked for in your chair.", "Laughs loudly and points at you."),
 "B": ("It pays half, and it sits on the board to see how it is spent.", "BO16 +1; BO09 +1; BO05 -1", "On the board! Send someone who reads the papers before the meeting. We have enough of the other kind.", "Taps the desk with one ring."),
 "C": ("It pays first, because somebody has to begin.", "BO05 +2; BO16 +1; BO23 -3", "I like that very much. I expect that the taxpayers will like it rather less.", "Smooths {their} tie."),
 "D": ("It is waiting to see what you do, as it happens.", "BO17 +1; BO16 -2", "Then we shall both wait, and somebody in another country will send us the bill for the chips.", "Looks at the clock and stands.")}),
("VI119", "TP100", "My next cab will be electric, they tell me, and I hear that the chip decides how far it goes in the cold. Is that so?", "C", "A", {
 "A": ("I am told that the technology improves every year.", "BO16 +1; BO14 -2", "So does the bus. I was hoping to stay ahead of it.", "Turns the meter off in {their} head."),
 "B": ("It is. I would ask that the first tests are done in January.", "BO14 +2; BO16 -1", "January, at the station, at five in the morning. I will bring the passenger.", "Grins and zips up {their} jacket."),
 "C": ("It is, and I want drivers on the committee that tests them.", "BO14 +2; BO25 +1; BO23 -1", "Drivers! We would tell you things about the heater that no engineer has the heart to say.", "Leans forward with both elbows on the desk."),
 "D": ("Partly. The rest is the battery, and that is another bill.", "BO26 +2; BO14 -1", "Two bills for one cab. It sounds like my garage.", "Shakes {their} head, amused.")}),
# --- Beijing: One Register for Fishing Fleets ---
("VI02", "TP105", "I paint my boat's name every spring, big enough to read from a cliff. Why should I sign a list because others paint over theirs?", "B", "C", {
 "A": ("Because the list is how we would find the others.", "BO07 +1; BO22 +1; BO17 -1", "All right. I will sign, and I will look down the list for a gap.", "Rubs paint from {their} thumb."),
 "B": ("You would sign once, and the Coast Guard would do the rest.", "BO07 +3; BO23 -1", "Once is good. I have a drawer at home of things that I was to sign only once.", "Laughs from deep down."),
 "C": ("The rules have to be the same for every boat.", "BO17 +1; BO07 -2", "They are the same. It is only that I am the one who keeps them.", "Puts {their} cap on and looks at the door."),
 "D": ("You are right. I would start with the boats that hide.", "BO22 +2; BO17 -1", "Then start early in the morning. They are gone by six.", "Nods toward the window, and the sea beyond it.")}),
("VI68", "TP105", "The crews I speak for share their fishing grounds with no one. If both patrols see one map, who else will see it?", "A", "D", {
 "A": ("No one. Positions go to the patrols, and catches stay private.", "BO07 +2; BO26 -1", "Good. A good fishing ground is a family matter, and some of the families are not speaking.", "Moves {their} chair a little closer."),
 "B": ("The harbors would see their own boats, and nothing more.", "BO07 +1; BO04 +1; BO22 -1", "The harbor always knows already. It is the next harbor that I worry about.", "Lowers {their} voice for the last part."),
 "C": ("I would publish it after a season, when it is no use to rivals.", "BO26 +2; BO07 -1", "A season late. They might live with that. I will not tell them that it was my idea.", "Taps {their} nose."),
 "D": ("An honest crew should not mind who sees it.", "BO26 +1; BO07 -3", "I will let you explain that on the pier. I would stand a little back from the edge.", "Folds the chart in four.")}),
("VI182", "TP105", "My buyers want to know which boat caught the salmon. If there is one register, could I print its number on the box?", "D", "B", {
 "A": ("Yes, once a boat has kept to the rules for a year.", "BO07 +1; BO26 +1; BO05 -1", "A year is one salmon season and a long winter. We could have the boxes ready.", "Measures a box in the air."),
 "B": ("The register is for the patrols and not for shops.", "BO22 +1; BO05 -2", "I understand. The buyers will go on asking, and I will go on saying that it was a nice boat.", "Puts the sample label away."),
 "C": ("If the crew agrees. It is their number and their name.", "BO07 +2; BO05 -1", "I would ask each of them. Most would say yes, and one would ask for a larger font.", "Smiles at the thought of someone."),
 "D": ("Yes, and the same on both sides, so that a number means a boat.", "BO05 +2; BO26 +1; BO22 -1", "A number that means a boat! It is the simplest thing that anyone has said to me this week.", "Writes a number on {their} palm.")}),
("VI160", "TP105", "My seaweed lines are cut at night by boats that I never see. Would a hotline ring before the lines are cut, or after?", "C", "D", {
 "A": ("After, I am afraid. But it would ring in the right office.", "BO26 +1; BO07 +1; BO22 -1", "The right office would be new. I have been explaining kelp to the wrong one since spring.", "Pulls a frayed end of rope from a pocket."),
 "B": ("Before, if your lines are marked on the shared chart.", "BO07 +2; BO26 -1", "Then I will mark them. It feels odd to draw a map for people who might have a knife.", "Turns the rope over in {their} hands."),
 "C": ("Before, and I would have the patrol pass there each night.", "BO07 +3; BO23 -2", "Each night. I may sleep through one of them, just to see what it is like.", "Laughs, and rubs {their} eyes."),
 "D": ("The damage has to be reported before anyone can act.", "BO23 +1; BO07 -2", "I report it every time. I could do it by heart, if that is quicker.", "Winds the rope back up.")}),
# --- Singapore: Making Medical Devices for Two Markets ---
("VI125", "TP110", "At three in the morning the pump beeps, and I must know why before the patient wakes. Will anyone ask a nurse how it should beep?", "A", "B", {
 "A": ("Yes. I would put night nurses on the inspection.", "BO21 +3; BO16 -1", "Then please ask the ones who are tired. The rested ones will tell you that it is fine.", "Laughs, and covers a yawn."),
 "B": ("That is a matter of design, and designers know best.", "BO16 +1; BO21 -2", "I am sure that they do. They go home at six.", "Rubs the back of {their} neck."),
 "C": ("The maker should send you one to try for a month.", "BO21 +1; BO16 +1; BO23 -1", "A month would do it. By the second week I would have a list, and by the third a longer one.", "Counts the weeks on a badge clip."),
 "D": ("Every pump sold in both countries should beep the same way.", "BO26 +2; BO16 -1", "The same way! I have worked with four kinds, and one of them sounds like the elevator.", "Imitates it, very softly.")}),
("VI133", "TP110", "I buy my drills from abroad and wait half a year for a part. If a factory opened in Eniwa, would it make small things for small rooms?", "D", "C", {
 "A": ("If enough of you ask. I would help you ask together.", "BO21 +1; BO25 +1; BO05 -1", "Together! You have not met many dentists. But I will write to them.", "Smiles with excellent teeth."),
 "B": ("Not at first. The loans would go to the largest needs.", "BO23 +2; BO25 -1", "I understand. A tooth is a small thing, until it is yours.", "Tilts the lamp away from {their} eyes."),
 "C": ("Large orders are what keep a factory open.", "BO05 +1; BO21 -1; BO25 -1", "So I am told. I shall go on being very careful with the drill.", "Puts a tiny part back into its envelope."),
 "D": ("Yes. Part of each loan would be for parts and repairs.", "BO21 +2; BO25 +1; BO23 -2", "Parts and repairs! Those are the two loveliest words in my profession.", "Holds a tiny part up to the light.")}),
("VI123", "TP110", "I poured the floor for one of those clean factories. Nobody could tell me if I would be allowed back in when it was finished. Would I?", "B", "A", {
 "A": ("Those jobs need training that takes some years.", "BO16 +1; BO09 -2", "So did the floor. Nobody asks about it, because it is level.", "Brushes the dust from {their} knees."),
 "B": ("The loan should come with training for people nearby.", "BO09 +2; BO30 +1; BO05 -1", "Then I might walk on it in the white shoes. My children would want a photograph.", "Looks down at {their} boots and grins."),
 "C": ("There will be another floor. I want three such plants.", "BO09 +1; BO05 +1; BO23 -2", "Three floors is good work. I would still like to know what goes on inside.", "Holds up three fingers and nods."),
 "D": ("I would open the doors to the town once a year.", "BO27 +2; BO05 -1", "Once a year is a start. I will show everybody which corner was mine.", "Points at a corner of the office floor.")}),
("VI184", "TP110", "Our investors like a loan that the public stands behind. If a maker fails, do you want us to lose something as well?", "A", "D", {
 "A": ("Yes. You should lose first, and the public last.", "BO23 +3; BO24 -2", "It is a hard answer, and a clear one. I can work with clear. They will want a better rate.", "Writes a figure and circles it."),
 "B": ("An equal share, in good years as well as in bad ones.", "BO23 +1; BO24 +1; BO16 -1", "Equal in the good years too? I had hoped that you would forget to mention those.", "Laughs and offers a card with both hands."),
 "C": ("A small share, so that the money still comes.", "BO16 +2; BO23 -2", "The money would come. I would be happy to tell you when.", "Nods and turns a page."),
 "D": ("That is a question for the banks and not for me.", "BO24 +1; BO23 -1; BO16 -1", "The banks said that it was a question for you. I see that we have a circle.", "Draws a small circle on the folder.")}),
]
rows = book.rows("Visitor Questions")
asked = {c.get("C") for c in rows.values()}
number = max(int(str(c["A"])[2:]) for c in rows.values() if str(c.get("A", "")).startswith("VQ") and str(c["A"])[2:].isdigit()) + 1
stage_col = {v: k for k, v in book.rows("Visitors")[1].items()}
stage_col = next(k for name, k in stage_col.items() if str(name).strip().lower().startswith("stage"))
new = []
for visitor, topic, question, best, worst, answers in QUESTIONS:
    line = book.find_row("Visitors", visitor)
    held = [s.strip() for s in str(book.rows("Visitors")[line].get(stage_col) or "").split(";") if s.strip()]
    if ROOM[topic] not in held:
        book.set_cell("Visitors", line, stage_col, "; ".join(held + [ROOM[topic]]))
    if question in asked:
        continue
    row = {"A": "VQ%04d" % number, "B": visitor, "C": question, "H": best, "I": answers[best][2], "J": answers[worst][2],
           "K": answers[best][3], "L": answers[worst][3], "AH": topic}
    for letter, choice, effects, reply, reaction in zip("ABCD", "DEFG", "MNOP", "QRST", "UVWX"):
        row[choice], row[effects], row[reply], row[reaction] = answers[letter]
    new.append(row)
    number += 1
if new:
    book.append_rows("Visitor Questions", new)
book.save()
print(len(new), "questions")
