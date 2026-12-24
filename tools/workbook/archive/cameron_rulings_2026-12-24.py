#!/usr/bin/env python3
"""Cameron, 2026-12-24 (popup answers): Ainu-language radio is two hour-long broadcasts a week hosted by elderly Ainu speakers (TP70); no real town is
named as having lost its bank (TP109); a thin Ethics Office is a critic's claim (TP108); two Amendment Debate lines in his words; EV153 tidied;
the 42 people in the cities approved. Each edit names the text it replaces, so a second run changes nothing. Wording is Claude's draft but for his two lines."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import wbx

E = {
"Topics": {
 "TP70": {"C": "An Ainu-language radio program airs for a full hour twice a week, hosted by elderly speakers of the language. Public support could train younger Ainu-speaking reporters to gather the news and one day take over the hour.",
          "F": "The hosts cannot carry the program forever, and reporters who speak the language would keep it on the air and bring it news of its own."},
 "TP108": {"G": "A bureau that needs nobody's permission also answers to nobody, and its critics say that more staff for the Ethics Office would do the same work."},
},
"Levels": {
 "LV213": {"BK": "Elderly hosts carry the Ainu-language radio hour twice a week, and few younger speakers are trained to follow them. Some want public money for new reporters, while others want broadcasters to pay. Pick a side, then take it to the committee."},
},
"Level Intro Cues": {"LV213": {"C": "The studio light is on and the hosts are in their chairs. Nobody has been trained to sit there after them. Hear the case first."}},
"Level Intro Thoughts": {"LV213": {"B": "Two hours a week, and the youngest voice on the program is a grandparent's."}},
"Opponent Cues": {
 "OC12230": {"F": "Our hosts have the language and the listeners. We have no trained reporter to send out for the story they will read.", "I": "Open with one plain fact from the studio: two hours a week, elderly hosts and no reporter in training. Facts beat adjectives."},
 "OC12231": {"I": "Say what the training buys in plain words: reporters in the field now, and hosts for later. Do not oversell it."},
 "OC12232": {"E": "Nobody claims that the present program is poor. We say that it needs reporters, and that its hosts need successors."},
 "OC12233": {"E": "The hosts have given their voices to this program for years, and we have not trained one person to sit beside them!", "F": "Two hours a week rest on a few elderly voices! What will we put on the air when they are tired?", "I": "Make them hear that hour without its hosts, then name the trained reporter who could follow them!"},
 "OC12234": {"E": "Give us trained reporters, and two hours a week will be the beginning and not the end!", "F": "A reporter who grew up with that program and joins it is a promise kept to every elder who hosted it!"},
 "OC12236": {"E": "Friends, the hosts know every word and have nobody to teach it to at the studio. Shall we send them a class?", "F": "Friends, can a program last if none of its younger listeners are ever trained to present it?", "I": "Friends, open by thanking the hosts of the program, and then ask who sits in those chairs in ten years."},
 "OC12237": {"I": "Friends, ask the audience who should follow the hosts they know, then let the silence do the work."},
 "OC12239": {"E": "Two hours of broadcast a week are on record. The figure omits the age of the hosts and the number in training to replace them.", "F": "Counts of hours aired do not show how much of the news was gathered by a reporter who speaks the language."},
 "OC12240": {"E": "Measure the program by reporters trained, stories filed in the language and broadcast hours added, reported each season."},
 "OC12242": {"E": "Members who leave those hosts without successors will find their roll call vote read aloud at the next election."},
 "OC12245": {"E": "I hear some members keep praising the elderly hosts while declining to say who is trained to follow them."},
 "OC12246": {"E": "I'm told reporters trained in the language can bring in stories that two hours a week have never had room or hands for.", "F": "I hear the hosts themselves would welcome a younger voice across the table."},
 "OC12247": {"E": "I hear the audience is too small to count, and I'm told the hosts can recognize half of them by their letters.", "F": "I'm told that the hosts will always be there, and I hear that nobody has asked the hosts."},
 "OC14219": {"E": "The program is meant to serve Ainu listeners, and we have heard no mention of consulting them or its hosts from the proponents or their critics."},
 "OC14222": {"E": "You would leave training to the broadcasters. Why, then, are the hosts of the Ainu-language program still without a single trainee?"},
 "OC14224": {"E": "Two hours a week is a modest place on the air for an official language, and trained reporters are a reasonable way to enlarge it."},
 "OC14819": {"E": "Friends, grant that the program needs younger voices, and then ask what the broadcaster has offered to do."},
},
"Player Cues": {
 "PL11484": {"E": "The Ainu-language program has two hours a week and hosts who are well past retirement. Who has been trained to follow them?", "F": "The hosts are on the air, and there is no reporter in the field to bring them the news in Ainu. Is that a newsroom?", "G": "Listeners hear their language on the air for two hours a week. Is that enough for an official language?"},
 "PL11485": {"E": "Pay for training so younger speakers can report the news in the language and take the newsroom desk.", "F": "Begin with the people. A trainee would learn the work beside the hosts, from the first interview to the live hour.", "G": "Train the reporters first, and a program of two hours a week can grow into more."},
 "PL11486": {"E": "Broadcasters could train their own staff, and they have had years to do it. The hosts are still waiting for the first trainee.", "F": "A small audience is still an audience, and it has kept its appointment with this program twice a week."},
 "PL11487": {"E": "Those hosts come in twice a week, at their age, because nobody has been trained to take the chair!", "F": "The microphone is live, the studio light is red, and the hosts have nobody to hand it to!", "G": "Our neighbors deserve news gathered in their own language, and younger voices to carry it on!"},
 "PL11488": {"F": "Train the reporters now, while the hosts are there to teach them!"},
 "PL11490": {"E": "Friends, the hosts have carried this program for years, and we have trained nobody to follow them. Can we call that fair?", "F": "Friends, a microphone, a headset and two patient teachers sit ready. Who will come and learn?"},
 "PL11491": {"F": "Friends, back the training first, and the program will outlast the people who built it."},
 "PL11493": {"E": "Two hours a week are cited as proof of service. That count leaves out how many people are training to take over.", "F": "The opposition measures audience size. It leaves out what happens to that audience when the hosts retire.", "G": "The hours on the air are counted. The tally does not record how much of the news was reported in Ainu in the first place."},
 "PL11494": {"E": "Fund the training, then report reporters completed, stories filed and broadcast hours added, so the Assembly can read the record.", "G": "Tie each payment to a trained reporter on the air, measured by programs presented and stories filed in the language."},
 "PL11495": {"E": "A broadcaster's training budget is cited. The claim does not say whether it has ever trained one speaker of Ainu.", "F": "Cost per listener looks high at first. That figure omits that a trained reporter serves the program for a whole career."},
 "PL11496": {"F": "The roll call will show who left the hosts without successors. Voters tune in, and they keep score until the next election."},
 "PL11497": {"E": "Vote yes on training and put your name beside the first program presented by a new reporter from the community."},
 "PL11498": {"G": "Members who preach fairness should explain why an official language gets two hours a week and no trainees."},
 "PL11499": {"F": "I'm told nobody under sixty has been trained for that program, and that no one across the aisle asked why.", "G": "I hear some members praise the hosts warmly while declining to name who will follow them."},
 "PL11500": {"E": "I'm told the hosts have offered to teach, and that the only thing missing is a class."},
 "PL11501": {"F": "I hear the audience is too small to matter, which is odd, since it notices when the program starts a minute late."},
 "PL11502": {"E": "A handful of reporters would be trained at public expense for a program of two hours a week. Who is that for?"},
 "PL11504": {"E": "Yes, the hosts are getting older, but a public course for a handful of reporters does not promise that one of them will stay."},
 "PL11506": {"G": "Hold the line for the family that pays the tax and never hears the program!"},
 "PL11508": {"F": "Friends, two hours a week reach a small audience. Is training reporters the best use of the money we have?"},
 "PL11510": {"G": "Friends, nobody said the program must fail, only that the broadcaster should carry its own training."},
 "PL11511": {"G": "The supporters' summary counts reporters and hours. It leaves out audience size, which decides the return on public money."},
 "PL11512": {"E": "Require the broadcaster to publish its training budget and the audience for the Ainu-language program before any public money moves."},
 "PL11513": {"E": "The claim that listeners want new voices has no measure behind it. The source does not say what they think of the present hosts."},
 "PL11517": {"F": "I'm told the program draws a modest audience, and I hear supporters would rather not publish the count."},
 "PL11519": {"F": "I'm told the program needs saving, yet I hear it has not missed a broadcast."},
 # TP109: no real town named as having lost its bank
 "PL15668": {"F": "The last branch in one coastal town closed, and the nearest counter is an hour away in good weather. Who has offered to reopen it?"},
 "PL15674": {"G": "Young people in small towns open a business with a notebook and a prayer, because no lender will answer them!"},
 "PL15677": {"E": "Try telling an old couple on the coast that their complaint is important and that their call is number forty!"},
 "PL15692": {"F": "The lenders who object had thirty years to serve these towns. Would they tell us what kept them?"},
},
"Stage Questions": {
 "S11828": {"C": "How would a studio know that trained reporters have made the program better, and what would count as proof?"},
 "S11829": {"C": "What would a younger reporter add to a program that its elderly hosts already present in fluent Ainu?"},
 "S11830": {"C": "How many trained reporters does a regional newsroom need before two hours a week can grow into more?"},
 "S11835": {"C": "What do listeners in a small town lose if the hosts retire before anyone has been trained to follow them?"},
 "S11836": {"C": "Is training new reporters fairer than paying the present hosts for more hours, and who decides?"},
},
"Visitor Questions": {"VQ780": {"C": "Ainu-language radio has an hour twice a week, and the hosts are all elders. Should there be more?"}},
"Events": {"EV153": {"C": None}},
}
OPP_109 = {"OC16008": ("in Wakkanai", "in a town like mine"), "OC16028": ("a branch in Rausu by autumn", "a branch in a town that has none by autumn"), "OC16047": ("a customer in Rausu", "a customer in a town with no bank")}

def main():
    book = wbx.WB("design/Game_Workbook.xlsx")
    changed = 0
    for tab, rows in E.items():
        index = {c.get("A"): (k, c) for k, c in book.rows(tab).items() if k > 1}
        edits = []
        for rid, cells in rows.items():
            row, now = index[rid]
            if rid == "EV153":
                cells = {"C": now["C"].replace("has called the idea overdue, and reporters outside", "has called the idea overdue. Reporters outside")}
            for col, text in cells.items():
                if now.get(col) != text:
                    assert now.get(col), (rid, col)
                    edits.append((row, col, text)); changed += 1
        book.set_cells(tab, edits)
    rows, edits = book.rows("Opponent Cues"), []
    for row, cells in rows.items():
        for rid, (old, new) in OPP_109.items():
            if cells.get("A") == rid:
                for col in "EFGHI":
                    if old in str(cells.get(col)):
                        edits.append((row, col, cells[col].replace(old, new))); changed += 1
        # Cameron's own words for two lines of the Amendment Debate
        for col in "EFGHI":
            if "How can I tell them not yet?" in str(cells.get(col)):
                edits.append((row, col, "Let us move forward. Each day delayed is care denied!")); changed += 1
            if cells.get(col) == "They will ask what you are cutting. Tell them first what stays whole, starting with the nurse or parent in section two.":
                edits.append((row, col, "They will ask what you are cutting. Tell them first what stays whole, starting with the nurses.")); changed += 1
    book.set_cells("Opponent Cues", edits)
    edits = []
    for row, cells in book.rows("Area Characters").items():
        note = str(cells.get("G", ""))
        if note.startswith("Claude draft 2026-12-24, for Cameron to approve. "):
            edits.append((row, "G", note.replace("Claude draft 2026-12-24, for Cameron to approve. ", "Approved by Cameron 2026-12-24. "))); changed += 1
    book.set_cells("Area Characters", edits)
    book.save(); print(changed, "cells changed")
main()
