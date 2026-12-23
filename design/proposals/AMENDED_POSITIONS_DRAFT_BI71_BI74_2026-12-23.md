# Draft amended party positions for BI71 to BI74 (Claude's draft for Cameron, 2026-12-23)

Nothing is in the workbook. These are numbers for Cameron to correct before any "Amended Party Positions" rows exist (that is a new tab or columns, a schema change that needs his approval).

## How the draft was made (one rule, so it can be changed in one place)

A compromise moves members out of Nay. How many move depends on the party's original stance and on **salience** (how much the party cares: the higher it is, the less a compromise moves them).

| Original stance | Share of Nay members who move | Where they go |
|---|---|---|
| **Opposed** | (0.55 x (1 - salience/100) + 0.10) x 0.8 | one third to Aye, two thirds to Abstain |
| **Neutral** | (0.60 x (1 - salience/100) + 0.15) x 0.65 | half to Aye, half to Abstain |
| **Supportive** | none move, but a compromise dilutes the bill: 12% x salience/100 of their Aye go to Abstain | to Abstain |

Stance labels follow the new numbers: an Opposed party whose Nay no longer outnumbers Aye plus Abstain becomes Neutral; a Neutral party whose Aye leads Nay by 4 or more becomes Supportive. Seat totals per party never change.

The rule was tuned against Cameron's decision that **an amended bill does not pass by default**: the amended Aye total stays at or under 50, so the player's own seat plus the whipped or convinced votes still decide it.

**BI71 Regulation on Video Visits for Children**

| Party | Salience | Original (Aye/Nay/Abstain) | Original stance | Amended (Aye/Nay/Abstain) | Amended stance |
|---|---|---|---|---|---|
| PT01 | 55 | 12/4/3 | Supportive | 11/4/4 | Supportive |
| PT02 | 50 | 3/9/2 | Opposed | 4/6/4 | Neutral (changed) |
| PT03 | 45 | 10/11/6 | Neutral | 12/8/7 | Supportive (changed) |
| PT04 | 60 | 2/2/1 | Neutral | 2/1/2 | Neutral |
| PT05 | 35 | 9/12/4 | Neutral | 11/8/6 | Neutral |
| PT06 | 70 | 10/0/1 | Supportive | 9/0/2 | Supportive |
| **Total** | | **46** Aye / 38 Nay | | **49** Aye / 27 Nay | |

**BI72 Regulation on Seasonal Work Visas for Inns and Hotels**

| Party | Salience | Original (Aye/Nay/Abstain) | Original stance | Amended (Aye/Nay/Abstain) | Amended stance |
|---|---|---|---|---|---|
| PT01 | 40 | 8/8/3 | Neutral | 10/5/4 | Supportive (changed) |
| PT02 | 75 | 1/12/1 | Opposed | 2/10/2 | Opposed |
| PT03 | 45 | 14/8/5 | Neutral | 15/6/6 | Supportive (changed) |
| PT04 | 50 | 3/1/1 | Supportive | 3/1/1 | Supportive |
| PT05 | 60 | 21/2/2 | Supportive | 19/2/4 | Supportive |
| PT06 | 35 | 7/3/1 | Supportive | 7/3/1 | Supportive |
| **Total** | | **54** Aye / 34 Nay | | **56** Aye / 27 Nay | |

**BI73 Regulation on Health Coverage for Seasonal Inn and Hotel Staff**

| Party | Salience | Original (Aye/Nay/Abstain) | Original stance | Amended (Aye/Nay/Abstain) | Amended stance |
|---|---|---|---|---|---|
| PT01 | 65 | 12/4/3 | Supportive | 11/4/4 | Supportive |
| PT02 | 40 | 2/9/3 | Opposed | 3/6/5 | Neutral (changed) |
| PT03 | 50 | 12/9/6 | Neutral | 14/6/7 | Supportive (changed) |
| PT04 | 55 | 1/3/1 | Opposed | 1/2/2 | Neutral (changed) |
| PT05 | 60 | 7/14/4 | Neutral | 9/10/6 | Neutral |
| PT06 | 35 | 10/0/1 | Supportive | 10/0/1 | Supportive |
| **Total** | | **44** Aye / 39 Nay | | **48** Aye / 28 Nay | |

**BI74 Regulation Ending the Hospital Cleaning Contract Rule**

| Party | Salience | Original (Aye/Nay/Abstain) | Original stance | Amended (Aye/Nay/Abstain) | Amended stance |
|---|---|---|---|---|---|
| PT01 | 70 | 14/2/3 | Supportive | 13/2/4 | Supportive |
| PT02 | 45 | 3/8/3 | Neutral | 4/6/4 | Neutral |
| PT03 | 50 | 12/9/6 | Neutral | 14/6/7 | Supportive (changed) |
| PT04 | 60 | 2/2/1 | Neutral | 2/1/2 | Neutral |
| PT05 | 55 | 5/17/3 | Opposed | 7/12/6 | Neutral (changed) |
| PT06 | 40 | 11/0/0 | Supportive | 10/0/1 | Supportive |
| **Total** | | **47** Aye / 38 Nay | | **50** Aye / 27 Nay | |


## Things to look at

| Point | Detail |
|---|---|
| **BI72 already passes** | It has 54 Aye before any amendment (and 56 after). An amendment gives the player nothing to win there. Options: skip BI72, make it a supermajority bill, or let the amendment shrink the Nay side only. |
| **BI74 lands on 50** | One vote short, so it fits Tier 0 (one whipped or convinced vote plus the player) exactly. BI71 (49) and BI73 (48) need two or three. |
| **Supportive parties lose a seat or two** | A deliberate cost, so an amendment is not pure gain. Cameron may prefer none. |
| **Salience is read as stubbornness** | The same field also weights the vote read; using it twice is a design choice for Cameron. |
| **Cue text** | Each amended position would also need a new party cue line (6 per bill); none drafted. |
