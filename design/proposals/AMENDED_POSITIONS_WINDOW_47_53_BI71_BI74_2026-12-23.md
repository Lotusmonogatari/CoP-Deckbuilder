# Amended party positions, version 3: window 47 to 53, per-bill variance (Claude's draft for Cameron, 2026-12-23)

Replaces the close-vote draft of the same day (`AMENDED_POSITIONS_CLOSE_VOTE_BI71_BI74_2026-12-23.md`, which stays as history). Nothing is in the workbook.

## Cameron's rules applied

| Rule | How it is met |
|---|---|
| Window 47 to 53 Aye | Targets are 49, 52, 47 and 50. |
| Hard bills come up, bills that pass by default go down | BI71 46 to 49, BI73 44 to 47, BI74 47 to 50 (all up); BI72 54 to 52 (down). |
| BI72 kept | Yes: it still passes, but by one vote instead of three, so the player has to defend a lead instead of having one. |
| No three counts identical, ideally none | Aye 49 / 52 / 47 / 50, Nay 30 / 24 / 34 / 27, Abstain 22 / 25 / 20 / 24: **all four bills differ in every column.** |

## Method

1. **Salience step:** Nay members move by stance and salience (Opposed: (0.55 x (1 - salience/100) + 0.10) x 0.8; Neutral: (0.60 x (1 - salience/100) + 0.15) x 0.65), a third (Opposed) or half (Neutral) to Aye, the rest to Abstain; Supportive parties lose 12% x salience/100 of Aye to Abstain.
2. **Manual step 1, the Aye target:** Aye to Abstain from Supportive parties in rotation, least salient first (to lower); Nay to Aye in the least salient non-Supportive party (to raise).
3. **Manual step 2, the Nay target:** Nay and Abstain traded in the least salient non-Supportive parties, so each bill gets its own Nay and Abstain count without moving Aye.

Seats per party never change.

**BI71 Regulation on Video Visits for Children**  (original 46 Aye; after the salience step 49; target 49)

| Party | Salience | Original A/N/Ab | After salience step | Final A/N/Ab | Aye change | Stance | Manual changes |
|---|---|---|---|---|---|---|---|
| PT01 | 55 | 12/4/3 | 11/4/4 | 11/4/4 | Aye -1, Nay +0 | Supportive → Supportive | — |
| PT02 | 50 | 3/9/2 | 4/6/4 | 4/6/4 | Aye +1, Nay -3 | Opposed → Neutral | — |
| PT03 | 45 | 10/11/6 | 12/8/7 | 12/8/7 | Aye +2, Nay -3 | Neutral → Supportive | — |
| PT04 | 60 | 2/2/1 | 2/1/2 | 2/1/2 | Aye +0, Nay -1 | Neutral → Neutral | — |
| PT05 | 35 | 9/12/4 | 11/8/6 | 11/11/3 | Aye +2, Nay -1 | Neutral → Neutral | 3x +1 Nay from Abstain |
| PT06 | 70 | 10/0/1 | 9/0/2 | 9/0/2 | Aye -1, Nay +0 | Supportive → Supportive | — |

Final: **49 Aye**, 30 Nay, 22 Abstain (Aye needs 51). Original: 46 / 38.

**BI72 Regulation on Seasonal Work Visas for Inns and Hotels**  (original 54 Aye; after the salience step 56; target 52)

| Party | Salience | Original A/N/Ab | After salience step | Final A/N/Ab | Aye change | Stance | Manual changes |
|---|---|---|---|---|---|---|---|
| PT01 | 40 | 8/8/3 | 10/5/4 | 10/2/7 | Aye +2, Nay -6 **LARGE** | Neutral → Supportive | 3x -1 Nay to Abstain |
| PT02 | 75 | 1/12/1 | 2/10/2 | 2/10/2 | Aye +1, Nay -2 | Opposed → Opposed | — |
| PT03 | 45 | 14/8/5 | 15/6/6 | 15/6/6 | Aye +1, Nay -2 | Neutral → Supportive | — |
| PT04 | 50 | 3/1/1 | 3/1/1 | 2/1/2 | Aye -1, Nay +0 | Supportive → Supportive | 1x -1 Aye to Abstain |
| PT05 | 60 | 21/2/2 | 19/2/4 | 18/2/5 | Aye -3, Nay +0 | Supportive → Supportive | 1x -1 Aye to Abstain |
| PT06 | 35 | 7/3/1 | 7/3/1 | 5/3/3 | Aye -2, Nay +0 | Supportive → Supportive | 2x -1 Aye to Abstain |

Final: **52 Aye**, 24 Nay, 25 Abstain (Aye needs 51). Original: 54 / 34.

**BI73 Regulation on Health Coverage for Seasonal Inn and Hotel Staff**  (original 44 Aye; after the salience step 48; target 47)

| Party | Salience | Original A/N/Ab | After salience step | Final A/N/Ab | Aye change | Stance | Manual changes |
|---|---|---|---|---|---|---|---|
| PT01 | 65 | 12/4/3 | 11/4/4 | 11/4/4 | Aye -1, Nay +0 | Supportive → Supportive | — |
| PT02 | 40 | 2/9/3 | 3/6/5 | 3/11/0 | Aye +1, Nay +2 | Opposed → Opposed | 5x +1 Nay from Abstain |
| PT03 | 50 | 12/9/6 | 14/6/7 | 14/7/6 | Aye +2, Nay -2 | Neutral → Supportive | 1x +1 Nay from Abstain |
| PT04 | 55 | 1/3/1 | 1/2/2 | 1/2/2 | Aye +0, Nay -1 | Opposed → Neutral | — |
| PT05 | 60 | 7/14/4 | 9/10/6 | 9/10/6 | Aye +2, Nay -4 | Neutral → Neutral | — |
| PT06 | 35 | 10/0/1 | 10/0/1 | 9/0/2 | Aye -1, Nay +0 | Supportive → Supportive | 1x -1 Aye to Abstain |

Final: **47 Aye**, 34 Nay, 20 Abstain (Aye needs 51). Original: 44 / 39.

**BI74 Regulation Ending the Hospital Cleaning Contract Rule**  (original 47 Aye; after the salience step 50; target 50)

| Party | Salience | Original A/N/Ab | After salience step | Final A/N/Ab | Aye change | Stance | Manual changes |
|---|---|---|---|---|---|---|---|
| PT01 | 70 | 14/2/3 | 13/2/4 | 13/2/4 | Aye -1, Nay +0 | Supportive → Supportive | — |
| PT02 | 45 | 3/8/3 | 4/6/4 | 4/6/4 | Aye +1, Nay -2 | Neutral → Neutral | — |
| PT03 | 50 | 12/9/6 | 14/6/7 | 14/6/7 | Aye +2, Nay -3 | Neutral → Supportive | — |
| PT04 | 60 | 2/2/1 | 2/1/2 | 2/1/2 | Aye +0, Nay -1 | Neutral → Neutral | — |
| PT05 | 55 | 5/17/3 | 7/12/6 | 7/12/6 | Aye +2, Nay -5 | Opposed → Neutral | — |
| PT06 | 40 | 11/0/0 | 10/0/1 | 10/0/1 | Aye -1, Nay +0 | Supportive → Supportive | — |

Final: **50 Aye**, 27 Nay, 24 Abstain (Aye needs 51). Original: 47 / 38.


## Large swings and oddities

| Where | What | Comment |
|---|---|---|
| **BI72 PT01 Butsutou** | Nay 8 to 2 (-6); Aye 8 to 10 | The largest swing: a Neutral party nearly empties its Nay side. Most of it is the manual Nay target. |
| **BI73 PT02 Yezo Heritage** | Opposed party's Abstain 3 to 0 and Nay 9 to 11 | The Nay target for BI73 (34, the highest) was reached by hardening an Opposed party, which reads oddly after an amendment. Lowering BI73's Nay target to about 31 would remove this. |
| **BI72 PT05 Keizaijiyuutou** | Aye 21 to 18 (-3) | The proponent loses three supporters for the bill to land at 52. |
| **PT03 Frontier** | Neutral to Supportive in BI71, BI72, BI74 | The same flip three times; Cameron may want a different response per bill. |
| **BI72 and BI74 stay marginal** | 52 passes by default (+1); 50 is one short | Per your decision, an amended bill can pass without help; BI72 is the only one that does. |
| **Stance label for PT05 in BI71** | Neutral with 11 Aye and 11 Nay | Truly split party; no flip. |

## For Cameron

1. BI72 now passes at 52 with no help. Is that what you want, or should it land at 51 or lower?
2. Should I lower BI73's Nay target (34) so the Opposed party is not hardened by the amendment?
3. Cue lines for each amended position (six per bill) are not drafted.
