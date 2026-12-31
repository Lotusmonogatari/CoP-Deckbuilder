# Card revision proposal (saved 2026-12-28)

**In the game since 2026-12-31** (Cameron: "Revise existing cards. Hold on new ones. Merge so i can play test"). The 70 cards, the opponents' moves, and the higher starts are as in
`design/review/CARD_DRAFT_2026-12-31.xlsx`, with Cool Off. New cards beyond the 70 stay on hold. The rest of this page is the record of how the draft came about.

## Executive summary

| Part | State |
|---|---|
| Suit identities, one signature condition each | **Approved by Cameron** |
| All 70 cards redrafted to fit them | **Draft, waiting for Cameron's edits.** Not in the game |
| First card batch (Cool Off, six repairs, opponents +2) | **Built, tested, then set aside** (2026-12-28, Cameron). Whole in commit `4cced799`; its code and data are in `test_kit/first_batch.patch` |
| Favored rooms for each suit | Later, at Cameron's word |
| Answer an accusation with a card | Outline only, "not now" |
| The Law You Carried | Dropped: the Word Kept cards already do it |

**Read first when picking this up:** `design/review/CARD_MECHANICS_REVIEW_2026-12-31.md`. It tested this draft again and suggests cards that get ahead of the opponent's
announced move, and opponents whose moves vary more (section 9), before Cameron edits the 70 cards (not approved yet).

**The draft to edit is now `design/review/CARD_DRAFT_2026-12-31.xlsx`** (Cameron's go, 2026-12-31): the same 70 cards, 12 of them with a bonus for getting ahead of an announced attack or gain, opponents whose highest
Attack and Gain bonus is 2 more in Tier 1 and Tier 2, and opponents who begin 10 higher in Committees, Lobbyist Meetings, and Policy Studies. Turns stay as they are.
The first batch's 2 more for every opponent is dropped. Nothing is in the game. Known before his edits: the first gauntlets are too easy (96 of 100), and Press
Conferences fall well below today in Tier 2.

## The identities

| Suit | Job | Signature | Adds to |
|---|---|---|---|
| Earnest | Attack, and most of the Guard | Gaffe meter at 0 | Attack |
| Appeal | Gain | Party Members at 30% | Gain |
| Data Driven | Small numbers, new cards, fewer gaffes | Bureaucrats at 30% | Gain |
| Divisive | Big gains with gaffes, a little Guard | Constituents at 30% | Gain |
| Duplicitous | Big attacks and new cards, with gaffes to manage | Cuts through the opponent's Guard | Attack |
| Emotional | Gains while behind | Trailing the opponent, at any time | Gain |

## Cameron's rulings

| Subject | Ruling |
|---|---|
| Name and picture | Linked. A card keeps both, and its suit |
| Cards that break their suit | Allowed, one or two in each suit, to give players who use few suits a small edge |
| Guard | Earnest more, Divisive less |
| Press Conference | Attacks still do nothing there. Earnest and Duplicitous get a few gains |
| Rooms | Cards first, rooms later |
| Attack cards in the first batch | Left alone (before the identities were drawn) |
| The panel's seven trims | Skipped |

## What the draft does

Fights won in percent, in decks with seven cards of the suit. Gaps under about 5 points may be chance.

| Suit | Today | Draft |
|---|---|---|
| Earnest | 81 | 85 |
| Appeal | 88 | 88 |
| Data Driven | 71 | 84 |
| Divisive | 54 | 78 |
| Duplicitous | 76 | 77 |
| Emotional | 84 | 91 |
| Opening deck | 82 | 89 |

"Today" here means the game **with the first batch in it**. The game itself no longer has the batch: its opening deck wins about 80.

## Still to solve

1. **Duplicitous** is the weakest suit. Its Guard-cutting cards need bigger attacks, and it wins 30% of Press Conferences (49% today).
2. **The game gets easier.** Tune the opponents after the cards are settled. Raising them all by 1 more hurts the Press Conference badly.
3. **Fewer leftover gaffes** (1.7 a fight, from 2.6). Blunders!, Rumors!, and Scandals! would come less often unless their trigger is lowered.
4. **Two cards are nearly twins:** Document Request and Trim the Appendix.
5. **Stalling with Cool Off** has not been tested.

## To pick it up again

0. Bring the first batch back from commit `4cced799`: the code, and its workbook rows by ID (never the whole workbook file, which will have moved on). The draft and its tests stand on it.
1. Take Cameron's edits from the yellow cells of `CARD_DRAFT_2026-12-31.xlsx` (tabs 1, 3, and 4), **matching cards by ID**.
2. Fix the Duplicitous cards, test, and tune the opponents. Show the numbers.
3. After a "go": add the one new effect (`test_kit/attack_condition.patch`, about 10 lines, with a test and the card-back wording), put the cards in the workbook, and update How to Play and `GAME_SYSTEMS.md`.
4. Then the favored rooms.

## Files

| File | What |
|---|---|
| `design/review/CARD_DRAFT_2026-12-27.xlsx` | All 70 cards, with yellow cells to edit |
| `design/review/SUIT_SAMPLES_2026-12-27.png` | The 18 samples Cameron judged first. The numbers have changed since |
| `design/review/CARD_REVIEW_2026-12-27.md` | Every test and its result, sections 1 to 12 |
| `design/proposals/ANSWER_THE_ACCUSATION_2026-12-27.md` | The accusation outline |
| `test_kit/` | The draft as data, the test scene's script, its rooms, and the results. The scripts name a scratch folder that no longer exists: change those paths before running them |
