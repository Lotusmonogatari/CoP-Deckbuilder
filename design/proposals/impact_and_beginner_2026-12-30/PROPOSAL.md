# Impact pass and beginner section: mock-ups (2026-12-30)

**Status (Cameron, 2026-12-30): both parts are built.** The films and screens are on a private page Cameron has the link to; the throwaway scripts behind them are kept here as text (`impact_prototype.gd.txt`, `beginner_prototype.gd.txt`, and `lesson_prototype_2.gd.txt`, the trimmed lesson). All new wording is a draft.

Already ruled: the spoken line may cover the support bar and the top of the result card (Cameron, 2026-12-30: "1 is not a problem"). The mock-ups leave the line where it is.

## 1. Impact pass

| Moment | Today | Proposed | Time before the line or card |
|---|---|---|---|
| A card lands | The card vanishes, the bar jumps, and the line covers it | The card rises and flies at its target, who is knocked back; the amount appears; the bar moves | About 1.3 s |
| Their attack | The line appears | The warning plate swells, the opponent lunges, one red flash, the amount, the bar | About 1.3 s |
| Opponent argued down | The next opponent replaces them in one frame | An "Argued down" stamp, they leave, the next one walks in | About 2.4 s |
| Winning the arena | The result card at once | The victory pose and a stamp, then the card | About 2.3 s |
| Losing the arena | The result card at once | The light goes down, the defeated pose, a stamp, then the card | About 2.6 s |

To build with it: a tap skips to the end of any move; a setting (Full, Short, Off); every time and size a Balance row; every stamp a Text row; colors for each of the nine looks; the same in the TV debate and the press conference, whose bars differ. Sounds can be added at the same moments later.

## 2. Beginner section

| Part | What it is |
|---|---|
| Story | Three pages before the first Office: Yezo in October 2018, the protagonist (Cameron's own blurb), and how votes are won. Facts from LD01 and LD107. The page about 51 votes is gone |
| Guided fight | Five short steps in the first arena, which is a real one: the bar, Gain, the two sides meeting, Opponent, and the opponent's turn |
| Office | Buttons arrive one at a time, each with a card that says what it is for |

| When | Arrives |
|---|---|
| First day | Choose a gauntlet, Administration |
| After the first gauntlet | Reputation |
| After the second gauntlet | Office Management |
| Near the Funds limit, or after the third gauntlet | Market |
| With the first event | Events |
| With the first promise | Promises |
| Start of the second week | Step out, Catch Up on Paperwork |

Rules: New Game asks once (on or off); story and lesson can be skipped and read again from How to Play; a button the game needs early arrives with the thing that needs it; costs, rewards, and the calendar do not change.

Settled while building: the lesson's arena is the first one of LV04 (Rules row `first_gauntlet`); an older save has every button; several buttons that arrive together share one card; the weekend brings Step out early if the player stays for it.

## 3. Cameron's rulings (2026-12-30)

| Question | Ruling |
|---|---|
| Speed | The mock-up's **Half speed**: about 2.7 seconds for a card or an attack, 5 to 7 for a stamp. One Balance row, `Impact: Speed` |
| Stamps | Keep all three |
| Buttons that have not arrived | **Hidden** until they unlock |
| Which first | The impact pass. The beginner section gets a new mock-up before any building |
| The lesson | Core, universal facts only. No seat counts, since not every arena is about seats. Gain wins the undecided until it collides with the opponent's part of the bar, and an attack lowers the opponent's bar |

The five steps, as mocked up (draft wording), checked against `BarModel`:

| Step | It teaches | The player |
|---|---|---|
| The bar | Your support from the left, theirs from the right, the undecided between, and the mark to reach | Continue |
| Gain | It wins over the undecided; the number in a card's corner is its energy | Plays a Gain card |
| When the two sides meet | With nobody undecided, Gain runs into the opponent's side; each person there can take more (1 to 3 points) | Continue, with an example bar |
| Opponent | It lowers the opponent's side, and those people become undecided | Plays an Opponent card |
| Your opponent's turn | The plate names their next move; an attack lowers your side; end your turn | Continue |

Left out of the lesson, each taught by one small card the first time it matters: gaffes, and the press conference, whose bar has no opponent (an Opponent card does nothing there, nor in a caucus where only your own total is scored).
