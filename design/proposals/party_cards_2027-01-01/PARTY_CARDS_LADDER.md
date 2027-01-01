# Party cards: the ladder (2027-01-01, second version)

**Built on 2027-01-01** with Cameron's answers (80 for the opinion, the whip's weekly Directives, a new one every five). How it works now is in `design/GAME_SYSTEMS.md` section 7. The rest of this page is the paper he approved. It puts Cameron's answers to `PARTY_CARDS.md` together. Names, numbers, and wording are drafts.

## Executive summary

| Step | Who gives it | Earned by | The player gets |
|---|---|---|---|
| **1. Small card** | The player's own party | Meeting 5 of the party whip's weekly Directives | A small card, one use |
| **2. Favor** | Any party | Voting on the same side as that party on 5 bills | A strong card, one use |
| **3. Permanent card** | Any party | A very high opinion (80 or 90, see below) | The party's strongest card, for the deck, for good |

| Also settled | |
|---|---|
| Party cards in one deck | Three at most. One-use cards are items, so they do not count |
| Suits | KJT Earnest, Country Initiative Divisive, Frontier Party Appeal, Butsutou Data Driven, Yezo Heritage Party Emotional, Five Point Independents Duplicitous |
| Cards to draw | 15: three small, six favors, and six permanent |

### What I found

| Finding | Detail |
|---|---|
| **Five votes is a good distance** | The first party is reached around gauntlet 20 to 38, and the sixth around gauntlet 76 to 80 |
| **Nobody reached an opinion of 90** | In four campaigns of 80 gauntlets, the highest was 86 (Five Point Independents). The player's own party stopped at 74 to 79, because Party support shrinks by itself each week above 50, and faster above 75 |
| **Three permanent cards make fights easy** | The three strongest in one deck won 97 of 100 fights, two won 94, and the opening deck 81. Three is fine if they come late. If playtests show fights too easy, I suggest two |

## 1. The small card: five Directives met

Only the player's own party has a whip over the player, so this is the protagonist's card. One use, in the player's inventory, like Word Kept.

| Card | Party, suit | Cost | What the card says | Test |
|---|---|---|---|---|
| **Clear the Path** (Arata Ran) | KJT, Earnest | 0 | Gain 3. Opponent −6. Ignores all of the opponent's Guard. One use. | +5 |
| **On Our Own Ground** (Jyurou Nishihara) | CI, Divisive | 0 | Gain 7. Gaffe +2. One use. | +6 |
| **From the Edge of the Map** (Kenshin Sako, Haru Yashi) | FP, Appeal | 0 | Discard 1 card. Gain 3. Draw 2. One use. | +5 |

The first Directive comes at least a week after the CPTPP vote, and there is one a week. So the first small card comes five weeks later at the earliest.

## 2. The favor: five votes on the party's side

A vote counts when the player votes Aye and the party supports the bill, or Nay and the party opposes it. Abstaining never counts, and a neutral party has no side to share.

| Card | Party, suit | Cost | What the card says | New rule? | Test |
|---|---|---|---|---|---|
| **Open to the World** | KJT, Earnest | 0 | Gain 6. Opponent −10. Ignores all of the opponent's Guard. One use. | No | +10 |
| **Our Industries, Our Customs** | CI, Divisive | 0 | Gain 16. Gaffe +3. One use. | No | +9 |
| **Farms and Fisheries First** | FP, Appeal | 0 | Discard 3 cards. Gain 4. Draw 5. One use. | No | +9 |
| **A Cautious Hand** | BU, Data Driven | 0 | Gain 4. The opponent's announced move does not happen. Reduce your gaffe meter by 2. One use. | Yes | +8 |
| **At the Center of Public Life** | YHP, Emotional | 0 | Close half the distance to the opponent's support (at least 6, at most 16). One use. | Yes | +7 |
| **Power Close to Home** | FPI, Duplicitous | 0 | Draw 2. Your next card this turn costs nothing. One use. | No | +6 |

## 3. The permanent card: a very high opinion

| Card | Party, suit | Cost | What the card says | New rule? | Test |
|---|---|---|---|---|---|
| **Growth First** | KJT, Earnest | 2 | Gain 6. Opponent −9. Ignores all of the opponent's Guard. | No | +9 |
| **Yezo First** | CI, Divisive | 2 | Gain 18. Gaffe +3. | No | +4 |
| **Every Valley, Every Port** | FP, Appeal | 0 | Discard 2 cards. Gain 1. Draw 3. Once a turn. | Once a turn | +8 |
| **Conscience in Public Life** | BU, Data Driven | 2 | Gain 7. Guard 3. Draw 1. Empties your gaffe meter. | Wording only | +5 |
| **Here First, Here Still** | YHP, Emotional | 2 | Gain 5. Stays in your hand until played. +2 more to gain for each turn it waits (up to +6). | Yes | +7 |
| **No Party to Ask** | FPI, Duplicitous | 2 | Gain 6. Opponent −6. Draw 1. Gaffe +1. Counts as the suit this arena favors most. | Yes | +10 |

Once earned, the card is the player's. It **rests** (it cannot be in a deck) while that party's opinion is under 60, and comes back when it recovers.

## 80 or 90?

Cameron's answers gave both numbers. Five and a half months of play, one campaign for each protagonist:

| Opinion needed | What the player gets in about 80 gauntlets |
|---|---|
| 75 | Five of the six by gauntlet 33 to 51 |
| **80 (recommended)** | One to three: Five Point Independents around gauntlet 32, then Yezo Heritage Party and sometimes Frontier Party around 55 to 62. Never the player's own party |
| 90 | None |

The program does not chase any party, so a player who tries will do better. 90 would still need Party support to shrink more slowly for the player's own party.

## How to read the tests

The number is how many more fights in 100 the opening deck won with the card than without it (81), over 640 fights against Tier 2 opponents. Gaps under about 3 may be chance.

- **One-use cards** were in the hand at the start of every fight, so this is the value of the one fight they are used in. Word Kept scores +7 on the same test.
- **Permanent cards** were in the deck twice, to make small differences visible. One copy is worth about half.
- The program avoids gaffes more than a person would, so the Country Initiative's cards score too low.
- Only Kenshin Sako with the opening deck was tested, and no person has played any of this.

## What the build would need

| Part | What changes | Size |
|---|---|---|
| **Workbook** | 15 rows in Cards, and 9 items in Shop that carry the one-use cards, as Word Kept does. Cards needs new columns for the party, for "Once a turn", and for the opinion needed. Four Balance rows: 5 Directives, 5 votes, the opinion, and 3 in a deck | Rows and columns |
| **Rules** | Four new effects: the opponent's move does not happen, close half the distance, a card that waits, and a card that takes the arena's suit. Also the once-a-turn limit. Each gets a test | Medium |
| **The run** | Count Directives met. Count votes shared with each party from the law book. Give the cards. Let a card rest under 60. Keep it all in the save | Medium |
| **Screens** | The Parties page shows each step and how far along it is ("3 of 5 votes together"). The vote screen and the week report say when a card is earned. The deck page shows the limit and why a card rests | Medium |
| **Pictures** | 15 cards. Placeholders until drawn | Cameron |

## Decisions for Cameron

| | Question | Recommendation |
|---|---|---|
| 1 | 80 or 90 for the permanent card? | 80 |
| 2 | Are "whip missions" the weekly Directives, or the whip fights before a vote? | Directives |
| 3 | Do steps 1 and 2 repeat, at 10, 15, and so on? | Yes |
| 4 | Build it? | |
