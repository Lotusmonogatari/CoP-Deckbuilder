# Coliseum of Parliament: Voice and Tone Guide

Version 1.4 · January 2, 2027 · Approved for merging by Cameron, with his three answers in section 10

# Quick reference

**The voice in two sentences**

> Plain, active sentences that name who acts and what they want, with the problem stated outright and one clear complaint from each side. No riddles, clever last clauses, or narrator jokes; results stay realistic and unfinished.

**The ten rules that matter most**

| # | Rule | Where |
|---|---|---|
| 1 | Say who acts and what they want. Use active verbs | 2B |
| 2 | State the problem outright, and name who is responsible | 2B |
| 3 | Stop when the thing is said. No clever second half, riddle, moral, or slogan | 2A, 2B |
| 4 | Claude writes no humor. Cameron adds it | 2B |
| 5 | In a debate, argue from the bill: one fact from this bill in each line | 2A |
| 6 | Vary the length and the sentence shape. About half of the attack lines are questions | 2A |
| 7 | Make a reply answer the choice and give a reason. It never repeats the choice | 2B |
| 8 | Leave results unfinished: a request is filed, money starts to be raised, somebody is still unhappy | 2B |
| 9 | Keep the game's rules out of every character's mouth | 2 |
| 10 | Never invent canon: no new named person, place, party position, or past event | 2 |

**How long each text is**

| Text | Words |
|---|---|
| Card cue | 9 at most |
| Floor Debate line | Uneven, 4 to 30; most are 9 to 21 |
| Stock player line for a whole bill | 20 at most |
| Whip line, and the player's reply | About 18, and about 8 |
| Staff line before a debate, and the player's reply | 10 to 18, and 2 to 6 |
| Staff line at the start of a gauntlet | About 12 |
| Event setup | 40 to 60 |
| Event result | 60 to 80 |
| Decision! scene result | 70 to 95 |
| Result of declining | 25 to 45 |
| Visitor's question | 10 to 25 |
| Visitor's reply | 15 to 35 |
| Kept promise | 55 to 80 |
| Dinner or tour answer | 28 to 55 |
| Claim story | 60 to 80 |
| News line | 15 to 35 |
| Hallway line with a complaint or worry | 18 to 32 |
| Hallway line overheard in passing | 8 to 25 |
| Protest line after a vote | Under 20 |
| Place or milestone | 15 to 40 |

**What is new in 1.4**

| Change | Before | Now |
|---|---|---|
| Humor | Allowed in a setup, or from a person in the scene | Claude writes none; Cameron adds it (ruled 2026-12-29) |
| One set of suit rules | Three tables that partly disagreed | One table, section 3 |
| One set of lengths | Spread over five sections | The table above |
| Words to use and avoid | Spread over several documents | One table, section 2 |
| Surprises | Not in the guide | Section 2B: a few rewards are never announced |
| Protesters, party voices, allies, the Speech Coach, and card givers | Not in the guide | Section 4 |
| Old notes, retired models, and finished to-do lists | Mixed in with the rules | Taken out. Version 1.3 is in the project's history at commit `585ce5cc` |

**Which source wins:** a line Cameron wrote or marked comes first (`design/VOICE_EVIDENCE.md`), then this guide, then any checking tool. Anything Cameron edits is allowed, except for a real slip of grammar or agreement.

# 1. Scope

| Kind of text | Rules |
|---|---|
| Floor Debate lines: opponents, the player, and party leaders | 2, 2A, 3, 4, 5 |
| Staff and whip lines before a debate | 2, 2A, 4 |
| Card cues | 2, 6 |
| Events, Decision! scenes, visitors, dinners, and tours | 2, 2B, 2C |
| Claims, news, hallway lines, places, and milestones | 2, 2B, 2C |
| Debate lines for bills the player writes | 2, 7 |

# 2. Rules for all text

| Rule | Detail |
|---|---|
| Spelling | American English |
| Oxford comma | A comma before the last "and" or "or" in a list of three or more: "clean water, sewers, and safety". Not between two things, and not inside a name (Committee on Ethics and Prosecution) |
| Game words | No character speaks of the game's rules: win, turn, level, stage, energy, threshold, or points. The same word is fine when it means what it says: "win the election", "talking points", "room for one more" |
| People without a name | No he, she, mother, or grandmother for one unnamed person. General references are fine: "Think of your own mother" |
| Vague people | Use the role: a member, a constituent, a farmer. In debate lines, no "someone" or "somebody"; "anyone" is fine |
| Party names | In debate lines, never name Frontier Party, Keizaijiyuutou, or Country Initiative. Say the sponsors, the members opposite, this side, or my party. Butsutou, Yezo Heritage Party, and the Five Point Independents may be named, but **a speaker never names their own party** |
| Exclamation marks | The Emotional suit only, and system names such as Decision! and Rumor! |
| Ellipses | None in the middle of a line. A Duplicitous card cue may end on one |
| Time | Debate and transition lines: no tomorrow, tonight, or this morning. "Today" is fine on the floor and from a whip. Card cues use no time words. Events may use them |
| Dark humor | Only Cameron writes it, and only on safety, disaster, security, and health bills |
| Canon bodies | Only the ministries and committees in `CANON_RULINGS.md` section 6, by their full names: "Ministry of Foreign Affairs", "Committee on Finance" |
| Numbers | 30,000円, with the comma. Dates are 2018.10.15 |
| Japanese | English first. Japanese only as a small accent beside it |

## Words to use and words to avoid

| Say | Not |
|---|---|
| the national government, the government of Yezo | the state |
| Parliament, the National Assembly, the Assembly | the house, this house, the Diet |
| sides, my party, my fellow members | benches |
| prefecture, sub-prefecture, city, town, village | county |
| district, for the area a member stands for | district, for any other area |
| shōtengai, shopping street | arcade |
| communities that host US military bases | base towns |
| craftspeople, or the trade: a jam maker | makers |
| semiconductor fabricator | semiconductor plant |
| health insurance | health cover, the cover |
| your constituents, the voters in your constituency | Constituency Voters |
| your staff member, Assembly staff | your assistant |
| boats dock | boats tie up |
| arena (a card fight), meeting, gauntlet, expedition (abroad) | room, stage, level |
| gravitas, for the power to sway votes | influence |
| gets ahead of an announced attack or gain | answers an attack or gain |

**Arena and crowd.** Heated lines may say "arena" or "crowd"; quiet lines do not. In a small private place, such as a lobbyist's office or a whip's meeting, there is no crowd. The Private Wordings tab swaps the stock crowd sentences there, so a new one needs a row in that tab.

**Arena names.** A town hall is "Town Hall on [the subject], [the place]", with a real place or one in the player's own district. Every other arena names its subject in full. Never "the town", "the lake", or "the harbor".

# 2A. Cameron's debate voice

## What his lines do

| Do this | Not this |
|---|---|
| Open on the bill's own provision and say how it fails the claim: "The Section Five provisions do not line up with the promise to cap local cost sharing." | Open on a scene: "I walked the Aomori coast after the last storm and saw a seawall standing in the surf." |
| Argue from the bill's text and the opponents' claims | Invent a visit, a letter, a memory, or a witness |
| Use one sentence, sometimes a concession and a turn: "I cannot guarantee the beaches we lost will return but, please listen, we can hold the sea back for beaches that remain." | Add a second sentence that is a slogan: "The sea does not hear that, and neither do I." |
| Use formal, professional words: provisions, proponents, presumption, endorse, entertain an amendment | Folksy or poetic words |
| Speak to the member directly: "You put your name to this today" | Speak about the member from the outside |
| Ask pointed questions: "Why were the proponents speaking behind closed doors with beachside developers?" | Ask "Does the member...?" on every attack |
| Use a list when the content is a list: "clean water, sewers, and safety" | Matched pairs and triples for decoration |

## Rules for debate lines

- **One bill fact in each line.** A section, a group, a cost, or a habitat. A line that fits any bill says nothing.
- **A second sentence follows from the first.** It answers it, presses it, or turns it.
- **Say what is at stake in a way that can be seen:** children "stuck indoors and on screens", not "children lose out".
- **Say who is responsible:** "Who are the sponsors seeking to evade?", not "What are the rules seeking to avoid?"
- **Attack the conduct or the choice:** "These replies are not answers, you deny and delay answers and action!"
- **Give the reason beside the cost,** and keep the scope exact: "comparable traditional Ainu practices", not "their traditions".
- **Questions:** about half of new attack lines. Gains and blocks suit statements.
- **Names for the other side:** the proponents, the opponents, the sponsors, the member.

## Witnesses and the past

| Allowed | Not allowed |
|---|---|
| Unnamed people from a large group: "care workers say", "families tell me", "ministry staff" | Somebody from a small group whose members all have names: "a minister told me" |
| The member's own work on this bill: a question to the Ministry, a meeting in committee | A new named person, place, vote, or event that other text would have to honor |
| An Emotional line about the people whom the bill touches | An Emotional line about one invented person |

## How often to use his patterns

| Pattern | Share of a bill's lines |
|---|---|
| Opens on a provision, or argues from the bill's text and the opponents' claims | About 30% |
| A concession and a turn, or markedly formal words | About 10% |
| Speaks to the member directly | About 10% |
| Any other plain, connected line in the suit's manner | About 50% |

This is a guide for a batch, not a test for each line. A bill whose lines all use one pattern has missed the point.

# 2B. Everything outside the debate

## Rules from Cameron's marks

| Rule | Not this | This |
|---|---|---|
| A quote says plainly who speaks and what they mean | "The driver asked if I had done this before," says the one who never had | "The parents asked if I had done this before," says the ambulance driver |
| No clever second half | "Half an hour is long enough to put the armor on, and to take it off again" | "Half an hour is long enough to put the armor on" |
| The player starts something and seldom finishes it on the spot | You get a second ambulance | You file a request for a second ambulance |
| A sharp quote states the principle and who it applies to | "If it is bad for us, it is bad for you" | "No distractions from class. That applies to teachers and our parents tracking our every move" |
| People react in a way that can be seen | Some parents had wanted an adult to say no | A dozen angry-faced parents want you to tell their children "no", but the principal sighs in relief |
| A deed has a size | The supporter carried your posters in the rain | This supporter carried your election posters to thirty houses during a blizzard |
| Name the policy | It signed its letter because it expected one | It signed its letter expecting a fierce debate over cost sharing, liability, and coordination |
| Cause comes before effect | Sand alone would wash out again | A sand bank alone would simply wash away again, which is why the towns are asking for nature-based solutions |

**Claude writes no humor, jokes, irony, or wordplay, in the narrator's voice or in anyone's mouth.** Where an older text or a mark of Cameron's is funny, it stays.

## Events and Decision! scenes

| Part | Rule |
|---|---|
| Title | Names the thing in dispute: "A Dog at the Restaurant Door", not "The Grace Period" |
| Setup | Who wants what, and why each side minds |
| Choice | The plain action, who the player speaks to, and what they ask for: "Tell reporters which words are yours". No moral. Say here what happens if the player declines |
| Result | Answers this choice: what the player does, who answers and how, what is different now, and what stays behind |
| One conversation | Setup, choice, and result have the same people and the same place, and read as one exchange |
| Declining | What happens to the people who asked. It has a consequence, too |
| Quotes | The person with something at stake speaks in about half of the results |
| Endings | Vary them. End on what a person does, more often than on an organization that "asks" or "would like to know" |
| Effects | Every organization whose standing moves is seen in the setup or the result |
| Follow-ups | They may not play the same moment as the event, contradict it, or call the same people by different names |
| Time | What the player does fits the hours charged. One short look at what came later is fine. No exact clock times |
| Staff | Never a number of staff, and never as if there must be some. Use `{staff}` or "Assembly staff" |
| People | Name only somebody who is certain to be there. Otherwise use the role |
| Groups | A local group speaks, not the national organization. Use the chip `{group:BO06}`. Names come from the workbook or Cameron's approval |
| Japanese group words | Fine where they carry the idea (okami, akiya, shokunin). Explain the word once: "an innkeeper from the Okami Association" |

**A model Cameron approved** (EV903 B, *Take a shovel, and move it to the park*):

> You start with the end nearest the road and get very little of it moved. One neighbor comes over to show you how to lift, and the other brings a better shovel. The three of you pull four loads to the park. By the last one they are planning where next week's snow will go, and members of the Snow and Lantern Committee have their sidewalk back.

## Visitors in Office Hours

- **Each speaks from their own trade and worry.** Residents talk plainly about one concrete problem, then ask the question. Lobbyists, officials, and people who speak for groups are more formal.
- **The reply responds to the choice.** It answers what the choice means, or puts it into a larger sentence. It never repeats it as a label ("Cash. That's useful.").
- **The reply gives the visitor's reason:** "At least cash doesn't have technical issues or lose power."
- **A choice that promises an action has a cost beside it:** hours, a promise, or Funds.
- **A visitor never quotes themselves by name.**
- **Reactions** ("Nods.", "Frowns.") show a mood and stay short.

## Promises, dinners, tours, and claims

| Text | Rule |
|---|---|
| Kept promise | Say what was promised, who is there, the difficulty in a new way, what the player does, and what comes of it. Something may still be open. Do not always begin with "You promised" |
| Dinner or tour answer | What happens at the table or on the walk, with somebody who is sure to be there (a server, a resident, a shop owner) and a second side that minds. Never "the guest from" an organization: the player picks the guests |
| Claim | Names the document, the signature, the date, or the place. No name-calling |
| Claim story | Who saw it, how it spread, and how it reached the Assembly. It is what people say, and it never states that it is true |

## News, hallway lines, places, and milestones

| Text | Rule |
|---|---|
| News line | A fact and who says so, in the outlet's manner. Use a verb for what the person does (warns, objects, plans, asks); "says that" is rare |
| Hallway line with a complaint or worry | One person, in the first person, with one plain complaint, worry, or experience that fits their job |
| Overheard in passing | A glimpse, not a story: "I saw two ministers share an umbrella." |
| Place | What it is, what it is for or how it came to be, and what goes on there now |
| Milestone | What the player can do or see now, said plainly |

**Not this:** "The report on the blackout is on a shelf near the window, in case the lights go."

**This:** "We wrote a good report on the blackout. The bill failed, and the report says that it will happen again."

**Each outlet has its manner** (approved by Cameron, 2027-01-02; in the Outlets tab):

| Outlet | Manner |
|---|---|
| Yezo Political Insider | Dry and well-sourced; who said what |
| Yezo News Nightly | Plain broadcast; the main fact first |
| Sapporo Broadcasting Center | Cautious and official; slow to accuse |
| Sapporo Digital Networks | Fast and online; short lines |
| Otaru Radio 今日 | Chatty and warm, like a local host |
| Aomori's Morning Mori | Plain local daily; names the town, the street, and the shop |
| Aomori Blue Sky 109.9 | Upbeat radio that teases and never accuses outright |

## Surprises

The player is told the cost and the gain of a choice before making it. A few rewards are surprises on purpose: the look of a city abroad, a card given by a party, and the Winter Crane's dances. No text hints at them beforehand.

# 2C. What is fixed, what is free, and how to judge it

| Level | What it means | Where |
|---|---|---|
| **Fixed** | The exact words, every time | Names of systems, people, parties, organizations, and ministries; costs, rewards, amounts, and dates; what a law says; button names; **any line Cameron wrote** |
| **Set shape** | The parts are required; the wording is free | Choices, claims, kept promises, whip lines, and staff lines before a debate |
| **Free** | Only the purpose is set | Setups, results, visitors' questions and replies, hallway lines, and news |

**Eight questions.** Read the text in its place, with the setup, the choice, and the effects beside it.

| # | Question | It fails when |
|---|---|---|
| 1 | What happens? Could you retell it? | There is a mood and no event |
| 2 | Does it answer this choice? | It would fit another choice as well |
| 3 | Do the sentences lead into each other? | They could be shuffled |
| 4 | Is the reason there? | Someone reacts, and we never learn why |
| 5 | Does the story match the effects? | An organization's standing moves, and it is nowhere in the scene |
| 6 | Does it sound like this speaker, here, on this day? | A farmer, a lobbyist, and a clerk could swap lines |
| 7 | Is the detail doing work? | It is only there to be charming |
| 8 | Does the ending land on a person or a consequence? | It ends on a punchline, a riddle, or a moral |

Failing question 1 or 2 means a rewrite. Failing one or two of the others means a touch-up. Text that passes is left alone.

## What Cameron's edits do

| He takes out | He puts in |
|---|---|
| A riddle: "Is a permit that can be paid for still a permit?" | The real question: "Who is the authority doing the permitting?" |
| Vague harm: "costs us another season" | The exact harm: "pushes out planning beyond the next building season" |
| The clever second half of a sentence | Nothing; the sentence stops |
| A slogan: "Our own path." | What it does and why |
| Storybook phrases: "asked for you by name" | Plain speech: "asked for time with you" |
| A bare action: "Pay for the tables and chairs" | The action and its motive: "and ask for pictures" |

# 3. Suits

| Suit | Register | What the line does | Cameron's example |
|---|---|---|---|
| **Earnest** | Plain, accountable, steady | Sets a provision against what was promised | "The Section Five provisions do not line up with the promise to cap local cost sharing." |
| **Emotional** | Sincere and overwhelmed, never calculating | A plea, often with a concession first. The only suit with "!" | "I cannot guarantee the beaches we lost will return but, please listen, we can hold the sea back for beaches that remain." |
| **Appeal** | Warm, collegial | Ends on an offer or a bridge to the other side. Most lines open "Friends," or "Friends and colleagues," | "Friends and colleagues, we have time to entertain an amendment ensuring balance and care to manage costs." |
| **Data Driven** | Cool, exact | Asks how a figure was counted, what it leaves out, and what it assumes | "Looking closely at the figures opponents raise we see Section Two ignored and a presumption that every town must opt-in and absorb costs." |
| **Divisive** | Cutting | A direct accusation that ties the member to the vote and its cost | "You put your name to this today and you endorse draining towns of their money for clean water, sewers, and safety." |
| **Duplicitous** | Polite, warm on the surface, deniable | False concern and insinuation. Quiet, with a hook | "Sand and eelgrass are nice for fish who do not pay for groceries. Surely, you think this bill can help with grocery costs for those living on land, too?" |

Hearsay ("I hear", "I am told") suits Duplicitous lines, if it points to a large, unnamed group and is not on every line.

# 4. Speakers

| Speaker | Voice |
|---|---|
| For | The sponsors' case, with the supporting parties' concerns |
| Against | The opponents' case, with the opposing parties' concerns. Its strongest honest case, never a strawman |
| Undecided | Bargains for the middle ground, a divided district, or a missing figure. Open to offers |
| Ally on the player's own side | A demanding ally: "If you back it, defend it properly". Never "I agree with you" |
| The player | First person. May hedge ("I think") and use contractions |
| Party leader | Firm and in control. States what the party requires or will not accept, and asks for a clear answer. Does not plead, hedge, or bargain. No stock opening such as "My party votes as one" |
| Whip | Calm, short, and procedural. What leadership wants, then a clear question: "The party does not want a surprise today. Are you going to flip or remain steady?" No digits |
| The player's reply to a whip | Firm and independent. Answers to constituents, not to the party |
| Staff | Reassuring and helpful, never pressing. Names the attack to expect, then the exact answer or offer: "A no will be called hostile to peace. Offer a fishing agreement without tourism." |
| Protesters | Speak for the side that lost the vote, whichever it was. Plain and short, about this bill |
| Speech Coach | Speaks in person, in his own room, about speaking well and the player's work. Never names a game rule |
| A whip or leader who gives a card | Thanks the player for the work done, in a sentence or two |

## The six parties

| Party | What its members argue from |
|---|---|
| Butsutou | Consensus and a Buddhist conscience: environment, peace, balanced budgets, stable government |
| Yezo Heritage Party | Ainu and local autonomy, rural life, heritage, and the land |
| Frontier Party | Roads, rail, and innovation for rural areas; controlled global ties |
| Five Point Independents | Localism, transparency, and distrust of elites |
| Keizaijiyuutou | Growth, deregulation, and foreign investment |
| Country Initiative | Domestic industry, national identity, and strong planning |

A member's own profile comes before the party's leaning. When an undecided party speaks, it says what is still missing.

## The party leaders

**A leader speaks in their own suits, from the Opponents tab of the workbook.** They may differ from the party's usual manner. New lines use one of the three. The suit in bold is the one that most of the leader's debate lines are in today.

| Leader | Party | Suits | What they speak of |
|---|---|---|---|
| Utemaru Naizen (OP91) | Butsutou | Emotional, Appeal, **Earnest** | Temples and generations |
| Aki Rono (OP10) | Yezo Heritage Party | Earnest, Emotional, **Divisive** | Ancestors and conscience |
| Ichizaki Namu (OP27) | Frontier Party | Emotional, **Appeal** | Farm towns and the inaka |
| Soma Umehori (OP80) | Five Point Independents | **Earnest**, Duplicitous, Data Driven | Regional towns, and holding ministries to account |
| Teinei Macmillan (OP83) | Keizaijiyuutou | **Appeal**, Emotional, Data Driven | Business and investors |
| Okabe Hideriai (OP67) | Country Initiative | Appeal, **Earnest**, Emotional | Nation and order |

## Lines before a Floor Debate

| Speaker | If the player supports the bill | If the player opposes it |
|---|---|---|
| Policy Research Assistant | The attack to expect, and the bill's own fact against it | The weak point to press: a section or a figure |
| Media Spokesperson | Who is in the gallery, and the one line they need | What a no will be called, and the alternative to offer |
| The player's own thought | Why the bill matters | What it costs |
| Whip | Pressure, then the player's reply | Pressure, then the player's reply |

Staff replies never repeat across bills.

# 5. Floor Debate content

- **One debate, one set of specifics.** Each bill has its own places, institutions, section numbers, and figures. Use the same numbers in every line of that bill.
- **Name the concrete thing:** the water main, the nursery waiting list, the drying racks. Never a bare "the issue".
- **No copies.** No line may be 85% or more like any other line in the game, and there are no exact duplicates.
- **New sentence shapes for each bill.** Do not swap the nouns in the last bill's lines. The ones that repeat most often are Duplicitous lines, Undecided lines, whip exchanges, and leaders' closing lines.
- **One opening may not appear on every bill.**

| Set for each bill | Rows | Lines |
|---|---|---|
| Opponents (3 stances, 6 suits, and attack, gain, or block) | 54 | 5 each |
| Party leaders, for parties with a position | 0 to 6 | 5 each |
| Player (support or oppose, 6 suits, and attack, gain, or block) | 36 | 5 each |
| Whips (3 whips, support and oppose) | 6 | 1 and the player's reply |

# 6. Card cues

- Nine words at most.
- They fit anywhere: no Minister, colleagues, floor, cameras, or show of hands.
- No time words: now, today, again, already, still, before, always, never.
- No invented history: no earlier vote, statement, or meeting.
- They never depend on what the opponent just did.
- Card names are not bound by these rules ("Back-Room Bargain" stays). A card's name and its picture belong together.

# 7. Bills the player writes

A new set of debate lines for these bills is paused, at Cameron's direction. When it resumes:

- The player is the author: "I wrote this bill". Opponents say "the member's bill", never "the sponsors".
- No policy area and no assumed past events. Use the committee report, the costing, and the amendment sheet.
- One token in a line. `{bill}` brings its own article. `{patron}` takes no "the", "my", or "our", and no pronoun points back to it.
- Our Traditional Society takes no article. Local Kōenkai belongs to the player: "my local kōenkai".
- No dark humor.

# 8. Checklist before delivery

| Check | Passes when |
|---|---|
| The eight questions (2C) | Every scene has been read in its place |
| Humor | There is none in Claude's drafts |
| Own words | Any line Cameron wrote is unchanged |
| Words to avoid (section 2) | None, unless the context makes one right |
| Exclamation marks | Only in Emotional lines and system names |
| "Friends," | On most Appeal lines, not all |
| Ellipses | None in the middle of a line |
| Copies | None at 85% or more, across all bills |
| Canon names | Only bodies, people, and groups in the data |
| Lengths | Inside the table at the front |
| Drafts | Everything Claude wrote is listed for Cameron's review |

# 9. Notes for the tools

| Tool | What it does |
|---|---|
| `tools/voice_audit.py`, `tools/bill_voice_audit.py` | List debate, whip, and card lines that disagree with this guide. Each hit is for Cameron to judge, never an automatic edit |
| `tools/voice_batch.py` | Shows, checks, and applies event results |
| `tools/reply_batch.py` | The same for visitors' replies |
| `tools/story_batch.py` | The same for claim stories, and dinner and tour answers |
| `tools/line_batch.py` | The same for news, hallway lines, places, and milestones |
| `tools/stock_batch.py`, `tools/fill_batch.py` | The same for debate lines |

A row with both a Stage ID and a Bill ID plays only in that Floor Debate. Whips speak before a debate, never in it.

# 10. Settled questions (Cameron, 2027-01-02)

| Question | Answer |
|---|---|
| Which suits do the party leaders speak in? | Their own, from the Opponents tab. They can differ from the party |
| How long is a visitor's kept promise? | 55 to 80 words |
| Are the seven outlet manners right? | Yes |

# 11. Change log

| Date | Version | Change |
|---|---|---|
| 2026-12-08 | 1.0, 1.1 | Cameron's Master Voice and Tone Guide, with his clarifications |
| 2026-12-17 | 1.2 | Cameron's sample lines (2A) and the rules for text outside the debate (2B) |
| 2026-12-28 | 1.3 | Results became scenes; the three levels and the eight questions (2C) |
| 2026-12-29 | 1.3 | Cameron's marks on the pilot and on ten results: the plain voice, and no humor from Claude |
| 2026-12-30 | 1.3 | Cameron's 54 marks on short lines |
| 2027-01-02 | 1.4 | One clean version: replaced rules taken out, later rulings added, lengths and word choices each in one table |
