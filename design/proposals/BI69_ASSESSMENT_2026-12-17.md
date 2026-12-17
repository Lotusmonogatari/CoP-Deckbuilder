# BI69 package assessment (2026-12-17, a draft for Cameron)

Package: `CoP_BI69_Coastal_Shoreline_Restoration_Act_Package_2026-12-17.xlsx`. Assessed on a scratch copy of the repo (package and chain rows imported, nothing in `main` or the dev branch changed except two test fixes below). **Tier: quick.**

## Result

| Check | Result |
|---|---|
| Export, package + chain rows together | "No errors" (after the two chain fixes below) |
| `tools/content_tests.sh` | 1,158 pass, 7 groups fail (all listed below; none is a game-code fault except the VI195 test crash, already fixed) |
| `bill_voice_audit.py BI69` | 778 lines, 23 hits and 93 near-duplicates (BI68: 4 hits, 1 near) |
| Not run | click tests, a bot trial, the full gate, a playthrough |

## Decisions honored (not questioned)

Tier 1 (costs and bonus from LV125), cooldown 1248, Office Hours first, Needs Discovery Yes, Capitol, Butsutou sponsors, the bill falls short at 47 Yes and the player persuades, 47 / 37 / 17 = 101, ST434 outside the level.

## Defects

| # | Where | Problem | Fix |
|---|---|---|---|
| 1 | Stage Questions, Opponent Cues, Player Cues, Transition Dialogue, Transition Cast, Transition Backgrounds | **Every ID clashes with a row already in the workbook** (S3093.., OC9456.., PL7099.., TD3963.., TC524.., TB109..). The importer would skip those tabs silently. The cause is mine: the "next free IDs" in the team prompt were out of date. | Renumbered mechanically, content untouched: S3217 to S3223, OC10466 to OC10532, PL8719 to PL8790, TD4166 to TD4200, TC646 to TC656, TB158 to TB165. Next free after the package: BI70, ST443, LV142, LW142, LD179, VQ1353, VI196, EV152, H11. |
| 2 | LV141 rooms ST437 and ST441 | Two hand-cloned "Convince Your Colleague" rooms (family ST261) fail `test_bill_stages` (the clone copies Background ST03, so it is compared with the Caucus) and 13 transition checks (ST261 shows no transition, but the package sends transition rows for them). Every bill since BI60 does colleague persuasion as a **Visit pair**: generic ST260 plus ST261, with the Levels columns **Visit Members** and **Visit Topic** (BI68: OP46 and OP98 on ST260/ST261 twice). The package's master copy was stale (its Q5), so it could not see this. | Replace ST437 and ST441 with two ST260/ST261 pairs and fill Visit Members (OP70 and OP32) and Visit Topic; drop the colleague transition rows. **A pair takes two slots, so two pairs make 11 parts and a level holds 10: see decision A.** |
| 3 | ST442 Floor Debate | Loss Ends Level is blank (must be No: a loss lets the level go on), and no question carries the Stage ID ST442 (`test_floor_debate_stages` needs two of its own). | Set Loss Ends Level No; add two floor-debate questions with Stage ID ST442 (Claude drafts them, as for earlier bills). |
| 4 | Stage Questions S3217 to S3223 | Their Theme has no row in **Question Themes**, so they name no organization to please. The importer does not add it. | Add a Question Themes row for the BI69 theme (BO07, BO18, BO23 proposed; the mapping is a draft for you). |
| 5 | Transition Dialogue: OP135 and OP23 | OP135's three lines carry Bill ID BI69 and a line with a Bill ID does not count as fitting the room; OP23 has one line (needs two). | Clear Bill ID on OP135's three ST434 lines (the room is the bill's own); give OP23 a second ST436 line. |
| 6 | Voice | The package says its voice scan passed; the project audit disagrees: "today" ×11, "win" ×2, "still" ×9 in room cues, one over-long line (OC10523), and 93 player lines that nearly repeat an opponent line (for example PL8722 and OC10467 differ by three words). | Candidates for you; I do not rewrite your text. The near-duplicates should be rewritten by the team. |
| 7 | My side: VI195 | The visitor I added on 2026-12-17 broke one test (`test_offices_content`: it pinned 16 Either visitors, and it crashed on a visitor with no rooms). | Fixed in the repo today (17, and the null-rooms guard). |
| 8 | My side: chain draft | Importing the chain with the package exposed two defects in my draft: the Accusers tab used wrong headers, and EV150 A and C lacked the Event Choices column **Unlocks Level** = LV141 (the exporter requires it for a Needs Discovery level; the scene's `unlock:` word alone is not enough). | Fixed in the draft workbook. |

## Decisions for Cameron

| | Decision | Recommendation |
|---|---|---|
| A | With two Visit pairs the level has 11 parts. Drop one room, or have one pair only? | Drop ST440 (Lobbyist Meeting): the chain already gives the player a lobbyist debate with Umi in ST434. |
| B | Umi's gender: the package set Female in Opponents; no canon gives it. Her Opponents Role reads "Aomori Coastal Town Coalition Lobbyist"; you gave the title "Lobbyist, Aomori Coastal Town Coalition". | Leave Gender blank if the column allows, else your call; set Title Lobbyist. |
| C | The party split (47/37/17), the bill's title, sections, Law Effects numbers and VI195's standing are the team's proposals. | Approve, or give numbers. |
| D | Still open from before: the Coalition's Japanese name and its towns (the package invented neither, as asked) and the chain's scene dates. | |

## Next step

On your answer to A (and B, C), Claude applies fixes 2 to 5 to the package copy, imports it into the dev branch (about 3 minutes now), imports the chain rows, runs `tools/content_tests.sh` and reports. Nothing is imported yet.
