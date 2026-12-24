#!/usr/bin/env python3
"""Cameron, 2026-12-24: a second trip to a city should bring something new. A second Office Hours question for each city's own character and
ten more watching lines (narration, nobody named) for each gallery and street. All Claude's drafts. Safe to run twice."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import wbx

book = wbx.WB("design/Game_Workbook.xlsx")

# (visitor, topic, question, the answer they like best, {letter: (answer, effects, reply, reaction)}); D is the one that disappoints them.
QUESTIONS = [
("VI200", "TP90", "Suppose that Yezo turns down a medicine that we have approved. The maker will ask me why. How much of the reason would you share?", "A", {
 "A": ("The whole file, once the patients' names are out of it.", "BO26 +2; BO16 -1", "Then I'll tell them to expect a thick envelope. It's what I would want in their place.", "Nods, and writes down the word file."),
 "B": ("A short summary that both of our offices have agreed on.", "BO17 +1; BO21 +1; BO26 -1", "That would work. The agreeing will take longer than the summary.", "Smiles a little and makes a note."),
 "C": ("Only the part that the maker has to put right.", "BO16 +2; BO26 -1", "They'll be glad of it. A patients' group will ask me for the rest.", "Turns the pen over twice."),
 "D": ("The answer is no, and that ought to be enough.", "BO23 +1; BO17 -2", "I can pass that on. I'd expect them to ask again next week.", "Caps the pen.")}),
("VI201", "TP93", "Every month the mines will test the river, and the result will come in an envelope. Who should open it first, your refinery or our valley?", "B", {
 "A": ("The valley. It is their water, and we can wait a day.", "BO26 +2; BO05 -1", "They will not believe me when I tell them. Then they will open it, very slowly, in front of everyone.", "Puts a hand on {their} heart."),
 "B": ("Both, on the same morning, with the same figures.", "BO09 +1; BO26 +1; BO23 -1", "The same morning! Yes. Then nobody has to telephone anybody and pretend to be surprised.", "Laughs and claps once."),
 "C": ("Our refinery, because it is paying for the test.", "BO05 +2; BO26 -1", "It is true that you pay. I only ask that the envelope does not become heavy on the way to the valley.", "Tilts {their} head."),
 "D": ("If the copper is good, nobody needs to open it.", "BO05 +1; BO26 -2; BO09 -1", "The copper is always good. It is the river that has had some difficult years.", "Looks down at {their} hands.")}),
("VI202", "TP100", "When the line in Catania makes its first good chip, there will be a design, and a design has parents. Whose names do we write on it?", "B", {
 "A": ("Both countries, in the order of the alphabet.", "BO17 +2; BO16 -1", "In which language? No, do not answer. We would be here until Easter.", "Counts letters on {their} fingers."),
 "B": ("The engineers who drew it, wherever they come from.", "BO16 +2; BO05 -1", "They will frame it! They will send it to their mothers! I must go and telephone them.", "Reaches for the telephone, beaming."),
 "C": ("Yezo's taxpayers, for the share that they paid.", "BO23 +2; BO16 -1", "It is a long name for a small chip. But it is fair, and I shall say so in Catania.", "Nods slowly."),
 "D": ("Let the lawyers settle that after it is sold.", "BO24 +1; BO16 -2", "The lawyers! They are the only ones who will be rich, and they have never held a chip.", "Throws {their} scarf over one shoulder.")}),
("VI203", "TP105", "The patrols would share a telephone line. If it rings at three in the morning, who will answer it in Yezo? I have been asked for a name.", "A", {
 "A": ("The Coast Guard officer on duty, with power to act.", "BO07 +2; BO23 -1", "An officer who can act. Then the call will be short, and I shall write that down as an advantage.", "Writes one line and closes the pen."),
 "B": ("An interpreter first, and then whoever is needed.", "BO17 +1; BO07 +1; BO22 -1", "That is considerate. I will ask our side to speak slowly and to begin with the position of the boat.", "Inclines {their} head."),
 "C": ("The patrol will be at sea, so ring the ship itself.", "BO22 +2; BO17 -1", "It is direct. I shall have to explain to our side why there is wind on the line.", "Raises one eyebrow by a very small amount."),
 "D": ("We would prefer that it did not ring at night.", "BO23 +1; BO07 -2", "So would we. I will ask the boats to keep office hours.", "Closes the folder with care.")}),
("VI204", "TP110", "Suppose that we have approved a pump together, and one ward finds a fault in it. Who should be able to stop the sales?", "C", {
 "A": ("The country where the fault was found, that same day.", "BO21 +1; BO17 +1; BO16 -1", "The same day is good. I would only ask that the other country hears of it before lunch.", "Writes a time in the margin."),
 "B": ("The maker, who knows the pump better than we do.", "BO16 +2; BO26 -2", "The maker does know it best. I find that the maker is also the last to be sure.", "Looks over the top of {their} glasses."),
 "C": ("Either country, at once, and it counts for both.", "BO21 +2; BO16 -1", "One telephone call, and both markets are safe. That is the sentence that I was hoping to take back.", "Puts a small tick beside the question."),
 "D": ("Nobody, until a second ward has the same trouble.", "BO23 +1; BO21 -2", "I would not like to be the second ward. I will record your answer.", "Rules a line under the page.")}),
]
rows = book.rows("Visitor Questions")
asked = {c.get("C") for c in rows.values()}
number = max(int(str(c["A"])[2:]) for c in rows.values() if str(c.get("A", "")).startswith("VQ") and str(c["A"])[2:].isdigit()) + 1
new = []
for visitor, topic, question, best, answers in QUESTIONS:
    if question in asked:
        continue
    row = {"A": "VQ%04d" % number, "B": visitor, "C": question, "H": best, "I": answers[best][2], "J": answers["D"][2],
           "K": answers[best][3], "L": answers["D"][3], "AH": topic}
    for letter, choice, effects, reply, reaction in zip("ABCD", "DEFG", "MNOP", "QRST", "UVWX"):
        row[choice], row[effects], row[reply], row[reaction] = answers[letter]
    new.append(row)
    number += 1
if new:
    book.append_rows("Visitor Questions", new)

WATCH = {
("washington_legislature", "washington"): [
 "Three members share one microphone. Each of them adjusts it to a different height.",
 "A witness spells a very short surname twice, and the name card is still wrong.",
 "The chart on the easel is upside down for eleven minutes. The testimony agrees with it either way.",
 "Someone in the back row has brought knitting. By the second hour there is a sleeve.",
 "A member leaves for a vote and comes back out of breath to finish the same sentence.",
 "The clerk swears in four witnesses at once. One of them raises both hands to be safe.",
 "Two reporters compare spellings of Hokkaidō and agree to ask you.",
 "A page delivers water to the dais without a sound, and then the door squeaks.",
 "The chair allows one more minute. The room settles in for five.",
 "An aide holds up a sign that says two minutes. The member thanks the aide by name and keeps going."],
("washington_street", "washington"): [
 "A tour guide with a yellow flag loses the group and gains a different one.",
 "Someone asleep on a bench is holding a sign for a rally that was yesterday.",
 "The departures board changes, and forty people pick up their coffee at once.",
 "A family photographs the ceiling for so long that strangers begin to look up too.",
 "A person in running shoes and a formal suit passes you twice in opposite directions.",
 "The flower stall has sold out of everything except lilies, and is recommending lilies.",
 "Two people with the same briefcase meet at a counter and check, very politely, which is which.",
 "A conductor tells a small child that the train can't leave without a wave. The child takes the job seriously.",
 "A map of the city has been touched so often in one place that the river is gone.",
 "Someone is rehearsing a speech to a vending machine. It appears to be a good speech."],
("lima_legislature", "lima"): [
 "The interpreter for Quechua receives longer applause than the member who was speaking.",
 "A member borrows a pen from the other side of the aisle, and returns it at the end of a very angry speech.",
 "The bell rings for silence. The person ringing it is also talking.",
 "Someone in the gallery has brought a baby, and three parties wave at it.",
 "A speech about the price of rice is interrupted by a delivery of rice pudding.",
 "Two ushers carry in a map of the coast that is wider than the door.",
 "A student in the gallery sketches the chair. The chair sits up a little straighter.",
 "The vote is counted by hand, and then by a different hand.",
 "A member stands on a point of order, forgets the point and is helped by the opposition.",
 "The fan turns, the papers lift, and nine people put down nine palms."],
("lima_street", "lima"): [
 "A vendor peels a pineapple in one long ribbon while discussing the football.",
 "A dog in a knitted sweater inspects each stall and is greeted at all of them.",
 "Someone is buying one egg. The conversation about the egg has reached its second cousin.",
 "The juice stall has forty fruits on its sign. You recognize six, and one of those is a guess.",
 "A delivery cart stops for a cat. The cat finishes washing.",
 "A visitor asks for something not very spicy, and the whole stall confers.",
 "A radio plays a waltz, and the fish seller weighs in time to it.",
 "Someone has written the day's prices in chalk, and the rain has made an offer of its own.",
 "Two schoolchildren share a cup of purple corn drink and compare tongues.",
 "A grandparent chooses an avocado for today and another for Thursday, and is right about both."],
("rome_legislature", "rome"): [
 "A member asks for calm so loudly that the chandelier answers.",
 "The clerk reads the title of a law, turns the page and is still reading the title.",
 "Someone passes a bag of almonds along the row. It crosses two party lines and comes back empty.",
 "A member who has just resigned from a committee asks where the committee is meeting.",
 "An usher closes a window. Three members object, and it is opened by a vote of eyebrows.",
 "The speaker's glasses are on the speaker's head. The search for them is entered in the record.",
 "Two members have worn the same tie. They sit as far apart as the room allows.",
 "The interpreter pauses, looks at the glass and says that the member has used a proverb about a goat.",
 "A long silence falls. Everybody looks up to see who has died, and it is only the microphone.",
 "The sitting is suspended for ten minutes. A person near you opens a novel at the first page."],
("rome_street", "rome"): [
 "A person in a splendid coat is running, slowly enough for the coat.",
 "Two strangers help a third with a suitcase, and then all three argue about how it was carried.",
 "A child drops an ice cream. Four adults make the same sound.",
 "The clock over the platform is six minutes fast. Everyone here appears to have forgiven it.",
 "Somebody buys a newspaper, reads the front page and buys a second coffee.",
 "A priest and a skateboarder wait for the same elevator and discuss the elevator.",
 "The announcement is made in three languages, and the shrug is the same in all of them.",
 "A tourist photographs a sandwich from above, from the side and then from memory.",
 "An accordion player stops to let a train arrive, and then finishes the note.",
 "Someone is explaining the ticket machine to it."],
("beijing_legislature", "beijing"): [
 "Two hundred pages turn at the same moment. It sounds like a flock of birds leaving.",
 "A delegate moves a name card one finger to the left. An attendant moves it back.",
 "The applause begins in the front row and reaches you just as the front row stops.",
 "The microphones have small red lights. When one comes on, the whole row stops breathing.",
 "An aide straightens a line of forty cups with a length of string.",
 "A photographer waits a full hour for one handshake, and then somebody walks in front of it.",
 "The person beside you underlines a sentence, considers it and underlines it again more lightly.",
 "The program lists a pause of four minutes. It lasts four minutes.",
 "Someone sneezes in the third section. Three people offer a tissue without turning their heads.",
 "The map behind the podium is so large that the speaker has to walk to reach the coast."],
("beijing_street", "beijing"): [
 "A cook pulls one lump of dough into a hundred noodles and looks at the traffic the whole time.",
 "Two people play chess on a crate. Eleven others are playing the same game out loud.",
 "A bicycle goes by with a birdcage on the front and a cake on the back.",
 "A shopkeeper sweeps the step, looks at the wind and sweeps it again.",
 "Someone has tied a red ribbon to an umbrella so that nobody will take it. Four umbrellas have red ribbons.",
 "A child is teaching a grandparent to take photographs. The lesson has reached thumbs.",
 "The candied fruit seller gives you the stick with the largest piece at the top and says nothing about it.",
 "A person walks backward down the street for exercise, and the crowd parts with practice.",
 "Two students quiz each other on characters. The loser carries both bags.",
 "The dumpling shop has nine tables and a line of thirty. Nobody in the line looks worried."],
("singapore_legislature", "singapore"): [
 "The bell rings, and everybody is already seated. The bell seems a little hurt.",
 "A member asks for a figure to two decimal places and is given three.",
 "The interpreters change places in the middle of a sentence, and the sentence does not notice.",
 "A member raises a finger, reads the clock and lowers it again.",
 "Someone's telephone hums once. Forty people check their own.",
 "The minister thanks the member for the question and appears to mean it.",
 "A visitor whispers. An usher offers a small card on which whispering is described.",
 "The papers for the afternoon are collected at noon by somebody with a trolley and white gloves.",
 "Two members disagree about a drain. Each has brought a photograph of it.",
 "The sitting ends eleven minutes early, and nobody knows what to do with their hands."],
("singapore_street", "singapore"): [
 "A drinks seller pours tea from one arm's length to another and loses none of it.",
 "Someone in office shoes carries six bowls on one tray through a crowd that never looks up.",
 "The rain arrives all at once. The umbrellas were open a moment before it.",
 "Three generations share a fish. The best part has been moved between plates four times.",
 "A person photographs the menu, enlarges it and orders what the next table is having.",
 "The dessert seller tells you that you are too thin, and charges you for two.",
 "The cleaner stacks forty plates by color without appearing to choose.",
 "A child eats rice one grain at a time while the family discusses real estate.",
 "Two cooks trade a bag of limes for a bucket of ice. It is plainly an old treaty.",
 "The fan above your table turns just slowly enough to be counted."],
}
lines = book.rows("Venue Lines")
said = {c.get("E") for c in lines.values()}
number = max(int(str(c["A"])[2:]) for c in lines.values() if str(c.get("A", "")).startswith("VL") and str(c["A"])[2:].isdigit()) + 1
more = []
for (pool, topic), texts in WATCH.items():
    assert len(texts) == 10, pool
    for text in texts:
        if text not in said:
            more.append({"A": "VL%04d" % number, "B": pool, "C": topic, "E": text, "O": 1, "U": "Claude draft 2026-12-24"})
            number += 1
if more:
    book.append_rows("Venue Lines", more)
book.save()
print(len(new), "questions,", len(more), "watching lines")
