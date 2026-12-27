# Card mechanics: the panel's proposals, tested (2026-12-27)

Tested before any card changed; **section 7 says what was then approved and built.** Sources: `CoP_Card_Panel_Report.md` and `CoP_Card_Panel_Review.xlsx`. The earlier look is in `HELD_DOCUMENTS_2026-12-27.md`.

## Executive summary

| Question | Answer |
|---|---|
| Is the panel right about what is wrong? | Partly. Gaffes do hold decks down. It missed the larger cause: **a point taken from the opponent is worth much less than a point gained** |
| Is Cool off a good rule? | **Yes.** It helps gaffe decks and leaves clean ones alone |
| Do the card repairs work? | **Six of twelve do** (C01, C03, C11, C12, C52, C54). The other six stay bad cards |
| Do the seven trims matter? | **No.** Players would notice the cuts, and the results barely move |
| Is "Answer the Accusation" ready to build? | **No.** As written, a mixed deck clears a Rumor! free about nine times in ten |

## How it was tested

The game's own engine, 300 fights for each line, drawn from the 786 card fights in live levels. Each comparison uses the same decks, opponents, and dice. A card was tested with **three copies** in the opening deck, so one copy moves results by about a third as much. The key results were repeated with a second test player that values attack less, and they held.

**Limits:** the player is a simple bot, the opponents are the usual ones without the late-level bonuses, and a gap under about 5 points may be chance. The bot judges draw and "next card" effects poorly, so C11 and C12 are less certain.

## 1. The cause the panel missed

| Same card, same cost (C17, 1 energy) | Fights won |
|---|---|
| As it is: Opponent −3 | 68% |
| If it read: Gain 3 | 87% |

- In every shared-pool arena except the committees, there are enough undecided people to win on gains alone. Taking support from the opponent mostly frees people you do not need.
- In 78 of the 786 fights (press conferences), it does nothing at all.
- Divisive puts 77% of its points into attack, and Data Driven 88%. No other suit passes 14%.
- The rooms add to it: the average room bonus is 1.22 for Appeal and 1.10 for Earnest, and 0.92 or 0.93 for the four others.

## 2. The packages

Fights won by 15-card decks, in percent.

| Deck | Today | Panel's package and Cool off | My alternative and Cool off |
|---|---|---|---|
| Opening deck | 79 | 91 | 96 |
| All Tier 1 | 89 | 94 | 98 |
| All Tier 2 | 68 | 86 | 89 |
| Earnest and Appeal | 92 | 95 | 95 |
| Emotional and Duplicitous | 41 | 80 | 83 |
| Data Driven and Divisive | 64 | 66 | 73 |
| Divisive and Duplicitous | 15 | 38 | 41 |

**My alternative:** the repairs that work, no trims, and every card that takes 3 or more also gains 1 for each 3 points. It is a little better for attack decks, and not clearly better anywhere else. It also makes the game easier still. So the honest reading is that **Cool off and a few repairs do most of the work**, and attack is a separate question for you (section 6).

Both packages make the game easier, and opponents would have to be raised after either.

## 3. Card by card

Points added to or taken from the opening deck's win rate by three copies, with Cool off on. Zero is an ordinary card.

| Card | Proposed | Today | As proposed | Verdict |
|---|---|---|---|---|
| C12 Ask Who's With You | Gain 0 to 1 | −31 | −9 | **Approve.** The largest gain of all |
| C11 Work the Crowd First | Cost 1 to 0 | −7 | +3 | **Approve** |
| C03 Formal Apology | Cost 3 to 2 | −11 | −4 | **Approve** |
| C01 Record of Service | Gain 4 to 5 | +1 | +6 | **Approve** |
| C54 Off the Record | Gaffe 1 to 0 | −1 | +5 | **Approve** |
| C52 Drown Them in Detail | Gaffe 1 to 0 | −3 | −1 | **Approve.** Small with Cool off, larger without it |
| C18 Drawing Battle Lines | Opponent −3 to −4 | −5 | −4 | **Does not repair it.** Gain 3 to 5 with it does (+1) |
| C20 Loyalty Test | Gaffe 2 to 1 | −11 | −7 | **Not enough.** Gain 1 to 3 with it: −4 |
| C31 Righteous Anger | Gaffe 2 to 1 | −10 | −11 | **Does not repair it.** Gain 1 to 4 with it does (−1) |
| C47 Question Their Loyalty | Gaffe 3 to 2 | −10 | −8 | **Not enough.** Gain 2 to 4 with it: −2 |
| C49 Declare Them Unfit | Gaffe 3 to 2 | −10 | −14 | **Does not repair it.** Gain 0 to 4 with it: −7, still weak for Tier 3 |
| C51 Feed the Press a Line | Opponent −4 to −5 | −8 | −4 | **Not enough.** Gain 1 to 3 with it: −3 |
| C29 Appeal to Conscience | Opponent −2 to −1 | +11 | +11 | **Skip the trim.** No effect |
| C37 Call for Common Cause | Opponent −2 to −1 | +13 | +10 | **Skip the trim** |
| C39 We Have the Votes | Gain 9 to 8 | +13 | +11 | **Skip the trim** |
| C67 Give Everything | Gain 8 to 7 | +9 | +7 | **Skip the trim** |
| C68 Words from the Soul | Gain 12 to 10 | +9 | +6 | **Skip the trim.** The new name is good: Let Your Voice Break |
| C63 Compile the Dossier | Opponent −6 to −5 | +1 | 0 | **Skip.** Not a runaway card in the real engine |
| C64 The Full Audit | Opponent −9 to −8 | −5 | −5 | **Skip.** Below average already |
| C15, C43 | New rule: more if the opponent is about to gain | | | **Hold.** Not tested, and a new rule. It adds more attack, which is the weak kind of point |
| C44 | Delete a leftover number | | | **Approve.** Clean-up; it does nothing |
| 7 cards | Audience "50%" to "30%" | | | **Approve.** Party Members reach 50% in 17% of fights and 30% in 31%; Press 17% and 22% |
| 15 cards | Remove an audience label that does nothing | | | **Approve.** Confirmed in the code |

"With it" means that the panel's change and the extra Gain were tested together, on the same 300 fights.

## 4. Cool off

*A turn in which you play at least one card, and none that adds gaffes, lowers your gaffe meter by 1.*

| Check | Result |
|---|---|
| Opening deck | 79% to 84% of fights won |
| Divisive and Duplicitous | 15% to 24% |
| Earnest and Appeal | No gaffes to cool, so no change |
| Leftover gaffes, which feed Blunders!, Rumors!, and Scandals! | 14% fewer for the opening deck, 7% fewer for the gaffe deck. **Small**, so that system keeps working |
| Can a player stall with it? | Not tested. A cheap clean card each turn cools for free, and the turn limit is the only brake |

**Verdict: approve**, with the wording on screen before the turn ends.

## 5. The other rules and ideas

| Idea | Verdict | Why |
|---|---|---|
| Raise opponents by 40% | **Not as a flat number** | Most opponents' moves are 1 to 3, so 40% is mostly rounding. Set it by measurement after the cards are in |
| Vary the Floor Debate's favored suit | **Agree, after the cards** | All 172 share one table: Appeal 1.5, Duplicitous 0.5 |
| Let players aim their training | **Hold** | Earnest and Appeal wins 92%. Aiming would only send players there faster |
| Retire the Power Score | **Agree** | It did not predict these results either |
| Answer the Accusation | **Redesign first** | It grades your suit by what the organization likes, and 30 of 32 like Earnest. A mixed deck holds a liked suit 89% of the time, and a Divisive and Duplicitous deck 3%. That is a free pass for clean players, and no help for the ones who get accused |
| The Law You Carried | **The best next build** | It uses parts that exist (Word Kept cards, the halls that remember your votes). Outline first |
| Last Word | **Hold** | Gravitas and whipping already move votes |
| The Rival Has Your Number | **Later** | The debate it changes is built and has not been played yet |
| The Local Phrase | **Later** | A good small extra |
| Signature Card, Staff Coach, Opening Statement | **Hold all three** | A chosen opening card helps the strongest decks most |
| Kin Follow-Up, Trade a Line, Bill Pitch, Toast, Office Hours Hand | **Agree with the panel: hold or drop** | |

**A better Answer the Accusation (draft):** let the *claim* choose the right suit. Receipts and money ask for Data Driven, a broken promise for Earnest, a rumor about conduct for Emotional or Appeal. The right suit halves the damage and never clears it for free. That needs one new column on the Claims tab, so it is your decision.

## 6. Decisions for Cameron

1. Approve the first batch: Cool off, the six repairs that work, the 30% conditions, the label clean-up, and C68's name.
2. What an attack should be worth: leave it, let attack cards win over a few people too, or move points on the six weak cards only.
3. Skip the seven trims.
4. Whether to outline The Law You Carried next.

## 7. What was built (2026-12-27, Cameron's answers)

| Question | Answer |
|---|---|
| First batch | Build it, without the trims |
| Attacks | Leave them alone. The six cards that stay weak stay as they are |
| Answer the Accusation | Outline a redesign: `design/proposals/ANSWER_THE_ACCUSATION_2026-12-27.md` |
| The Law You Carried | No. The Word Kept cards already do this |

**Tuning the opponents.** The batch alone took the opening deck from 79% to 92% of fights won. Tried on the same 300 fights:

| Change to the opponents | Opening deck | Tier 2 deck | Divisive and Duplicitous |
|---|---|---|---|
| None | 92 | 85 | 37 |
| Start with 4 more support | 91 | 83 | 35 |
| Attacks and gains 1 bigger | 85 | 83 | 34 |
| **Attacks and gains 2 bigger (built)** | **82** | **78** | **31** |
| The player starts 5 lower | 85 | 78 | 34 |
| One turn fewer | 87 | 80 | 35 |

**Checked on 480 other fights**, before and after everything:

| Deck | Before | After |
|---|---|---|
| Opening deck | 80 | 82 |
| Earnest and Appeal | 92 | 92 |
| All Tier 2 | 62 | 73 |
| Emotional and Duplicitous | 38 | 77 |
| Data Driven and Divisive | 59 | 56 |
| Divisive and Duplicitous | 16 | 31 |
| All Tier 2, in Tier 2 rooms (240 fights) | 40 | 51 |
| Leftover gaffes per fight, opening deck | 3.3 | 2.6 |

Data Driven and Divisive is the one pair that gained nothing: its trouble is attack, not gaffes. The bonus is one Balance row, **Opponent Move Bonus**.

## 8. Do the suits have an identity?

Measured over the 70 cards with the batch in. Points are per energy spent.

| Suit | Gain | Attack | Guard | Cards that add a gaffe | Identity |
|---|---|---|---|---|---|
| Earnest | 1.9 | 0.2 | 0.2 | 0 of 9 | Clear: steady, lowers gaffes, rewards a clean record |
| Emotional | 3.2 | 0.3 | 0 | 8 of 13 | Half: the biggest gains, no trick of its own |
| Appeal | 2.3 | 0.3 | 0 | 0 of 9 | Weak: a smaller, safer Emotional with three set-up cards. Its strength is the rooms (1.22 on average) |
| Data Driven | 0.4 | 2.7 | 0.1 | 0 of 13 | Strong: tears down cleanly, cuts through Guard |
| Divisive | 0.9 | 2.9 | 0 | 10 of 13 | Strong, but close to Data Driven with a gaffe price |
| Duplicitous | 2.9 | 0.5 | 1.3 | 11 of 13 | Strong: Guard and gains, paid for in gaffes |

**Ideas that use only effects the game already has (not approved, not tested):**

| Suit | Idea |
|---|---|
| Appeal | The set-up suit: two or three plain gain cards also help the next card, as Work the Crowd First does |
| Emotional | The comeback suit: two or three cards gain more while you are behind, as one does now |
| Divisive | The crowd suit: it already has five cards that grow with an audience. Lean on that so it differs from Data Driven |

## 9. Cameron's identities, roughly tested (2026-12-27; nothing built)

Cameron's map: Earnest attacks. Appeal gains. Data Driven has low gain and attack, and manages cards and gaffes. Divisive gains strongly with gaffes and manages them. Duplicitous attacks strongly, and manages gaffes and cards. Emotional was not named.

**The rough version:** gain and attack swapped on Earnest, Divisive, and Duplicitous; Data Driven's numbers cut to 70% and split evenly, with one more card drawn and a gaffe removed on its larger cards; Appeal and Emotional as they are. Decks hold seven cards of the suit and eight others. 300 fights each, so gaps under about 5 points may be chance.

| Suit | Today (this branch) | Cameron's map | Map, Earnest and Duplicitous attacks 50% bigger |
|---|---|---|---|
| Earnest | 84 | 70 | 78 |
| Appeal | 90 | 83 | 89 |
| Data Driven | 68 | 71 | 74 |
| Divisive | 61 | 78 | 85 |
| Duplicitous | 71 | 68 | 78 |
| Emotional | 83 | 83 | 86 |
| **Strongest to weakest** | **29 points** | **15 points** | **15 points** |

**Open:** what Emotional is, and who holds Guard (8 of its 11 cards are Duplicitous today). About 45 of the 70 cards would change numbers.

## 10. Sample cards for the new identities (2026-12-27; nothing built)

Cameron's answers: Emotional is the comeback suit, and the other suits get rooms and conditions too. Guard goes to Earnest (more) and Divisive (less). A card's name and picture are linked, so cards keep both, and some may break their suit to give a small edge to players who use only a few suits. Show a few samples first.

The 18 samples are in `SUIT_SAMPLES_2026-12-27.png`, three for each suit, one of them a breaker.

| Suit | Job | Condition | Home rooms (draft, not tested) |
|---|---|---|---|
| Earnest | Attack, Guard | A gaffe meter at 0 | Town Hall, Policy Study (as today) |
| Appeal | Gain | Party Members at 30% or more | Floor Debate, Caucus (as today); lower its bonus in the Press Conference, TV Debate, and Lobbyist Meeting |
| Data Driven | Cards, fewer gaffes, small numbers | The opponent's Guard, which it cuts through | Committee, Policy Study (as today) |
| Divisive | Big gains with gaffes, a little Guard | A crowd of Constituents | Caucus (as today), TV Debate |
| Duplicitous | Big attacks, cards, fewer gaffes | Bureaucrats in the stands | Lobbyist Meeting (as today), Committee |
| Emotional | Gains while behind | Trailing the opponent | Media Ambush, Town Hall (as today) |

**What the tests showed**

- **An attack has to be about 8 to 10 for 2 energy** to equal a gain of about 5.
- **The breakers work once their gaffes go.** Righteous Anger goes from the worst card tested (−17) to ordinary (0).
- **"Trailing" is true at the start of 84% of fights but in only 26% of all turns** (measured in section 11), so it needs no stricter rule. Cameron: any time you trail.
- **Trailing never happens in a Press Conference or a TV Debate**, which have no opponent's support to trail.
- **Attack does nothing in a Press Conference** (10% of fights), so Earnest and Duplicitous would be weak there.
- An attack that grows with a condition needs a small new effect (about 10 lines). Today's conditions add only to gains.

## 11. How the conditions line up (2026-12-27; nothing built)

Cameron's answers to section 10: Emotional is stronger any time you trail. Cards first, rooms later. Earnest and Duplicitous get a few gains for the Press Conference.

**Today, 27 of the 70 cards have a special effect, and they are scattered.**

| Condition or effect | Turns it is on | Cards today |
|---|---|---|
| Party Members at 30% | 31% | Appeal C09, C38; Emotional C30; Divisive C18, C47 |
| Party Members at 50% | 17% | Appeal C39 |
| Constituents at 30% or 50% (the same turns) | 28% | Earnest C04; Divisive C19, C46; Emotional C34, C06 (doubles) |
| Grows with Constituents | | Earnest C28; Appeal C10 |
| Press at 30% | 21% | Divisive C48; Duplicitous C51 |
| Grows with Bureaucrats | 20% at 30% or more | Duplicitous C52 |
| Grows with Boosters | 6% at 30% or more | Duplicitous C24 |
| Gaffe meter at 0 | 26%; 53% with an Earnest deck | Earnest C25, C29 |
| Trailing | 26% | Emotional C33; Duplicitous C53 |
| Ignores the opponent's Guard | Opponent has Guard 25% of turns, 2.4 on average | Data Driven C16, C42; Divisive C49 |
| Next card stronger, next card cheaper, see the next move | Always | Appeal C11, C36, C12 |

Turns are counted over 240 fights with the opening deck, and with decks of seven cards from one suit.

**Proposed: one signature condition for each suit.**

| Suit | Signature | Adds to | On | Known before the fight? |
|---|---|---|---|---|
| Earnest | Gaffe meter at 0 | Attack, 3 to 4 | 53% with an Earnest deck | No: you earn it |
| Appeal | Party Members at 30% | Gain, 2 to 3 | 31% | Yes |
| Data Driven | Bureaucrats at 30% | Gain, 2 | 20% | Yes |
| Divisive | Constituents at 30% | Gain, 2 to 3 | 28% | Yes |
| Duplicitous | Ignores 2 to 3 Guard | Attack | 25% | No: watch the opponent |
| Emotional | Trailing | Gain, 4 to 5 | 26% | No: it fades once you lead |

- **Guard-cutting moves from Data Driven to Duplicitous.** It only helps attacks, and Data Driven's attacks become small. It also suits slipping past a defense. This changes the samples in section 10, which gave Duplicitous the Bureaucrats.
- **About half of each suit carries its signature.** The rest stay plain, or are breakers.
- **Size.** A condition that is on a quarter of the time is worth a quarter of its bonus: +4 adds about 1 a play. Such a card starts about 1 below a plain one.
- **Appeal keeps its three set-up cards** (C11, C12, C36) as a second trick.
- **Press and Boosters belong to no suit.** The few cards that use them would be breakers. The Boosters card (C24) almost never gets its full bonus.

## 12. The draft of all 70 cards (2026-12-27; nothing built)

Cameron approved the signatures in section 11, with fewer breakers. The draft is `CARD_DRAFT_2026-12-27.xlsx`: every card with its picture, today's text, the draft, yellow cells to edit, and its test. Nine cards are breakers.

| Deck with seven cards of the suit | Fights won, today | Draft | Press Conference, today | Draft |
|---|---|---|---|---|
| Earnest | 81 | 85 | 72 | 70 |
| Appeal | 88 | 88 | 82 | 74 |
| Data Driven | 71 | 84 | 27 | 37 |
| Divisive | 54 | 78 | 26 | 62 |
| Duplicitous | 76 | 77 | 49 | 30 |
| Emotional | 84 | 91 | 92 | 77 |
| Opening deck | 82 | 89 | | |

- **Still open:** Duplicitous is the weakest suit, and its Guard-cutting cards score lowest. The game gets easier, and the opponents would need tuning again. Raising them all by 1 brought an earlier version of the draft back to 82%, but it made the Press Conference much harder. Leftover gaffes fall from 2.6 to 1.7 a fight.
- **New code:** one effect, an attack that grows when the gaffe meter is 0.
- **A card's bonus is not multiplied by the room**, so a signature pays in full where the suit is weak.
