# Guidance prompt for the content team: the BI69 package (Aomori Coastal Town Coalition)

*Prepared 2026-12-17 from Cameron's decisions. Paste everything below the line to the team. Everything the team writes is a draft for Cameron.*

---

You are writing the content package for a new bill, **BI69**, and its level **LV141**, for *Coliseum of Parliament* (Yezo, a unicameral parliament of 101 seats; a floor majority is 51; Yezo has no early elections). Follow the **Checklist for a content package** in `CONTENT_GUIDE.md` (rules 1 to 35 and the checks table), `CANON_RULINGS.md`, the Voice and Tone Guide and the Content Expansion Template v1.5. Build every room for the bill, copying only from the **generic family room**, never from another bill. Send the package in the usual form (one tab per table with the workbook's exact headers, plus Room Cast, Attach List with visitor rows only, README and QA).

## 1. The story (Cameron's brief)

The **Aomori Coastal Town Coalition** asks the legislator for a meeting about **coastal nourishment** (new sand for eroding beaches) and **living habitats** along the shore. A short debate with the Coalition's representative follows. Then the player sponsors the bill or passes. Sponsoring unlocks the bill's level, LV141, and starts a **three-month deadline**; if the level is not played in time, the Coalition lodges a Scandal!. Passing (or not answering) makes the Coalition lodge a Rumor!. The bill itself is a full new bill with its own level and Floor Vote.

**The representative is Umi Sorazami (空座見海), Lobbyist, Aomori Coastal Town Coalition.** She is already in the workbook as visitor **VI195** (no rooms or questions yet). She is also the debate opponent **OP135** and the accuser **AC65**: one person in three tabs, so a name change goes in all three. The Coalition is not one of the 32 organizations; its Scandal! and Rumor! track the Fisheries Cooperative (BO07). The chain is for every protagonist.

## 2. What already exists (do not re-send it)

| Already in the workbook | Detail |
|---|---|
| VI195 Umi Sorazami | Visitors row and Assets row; Location Either; standing BO07 +1-2 and BO18 +1, penalty BO07 -2 (drafts) |
| The chain code | Follow If `level_not_played`, the Event Choices columns Accusation, Staff Loyalty and Staff Loyalty Who, the "Move this bill by {date}" line |
| The chain rows (draft) | `CoP_Aomori_Coastal_Chain_Draft_2026-12-17.xlsx`: Events EV149 to EV151, Decision Scenes DS31 to DS33, Claims H09 and H10, Accuser AC65, Text rows. **Claude imports these after your package lands, because they need BI69, LV141, ST434 and OP135 to exist. Do not send them.** |

## 3. What you send

| Piece | Requirements |
|---|---|
| **Bill BI69** | A working title is "Coastal Shoreline Restoration Act" (change it if the team has a better one). Facts, sponsor and party positions are for Cameron to confirm: list them as questions where a canon fact is needed. |
| **Floor Vote baseline** | State the direction (passes on its own, or falls short) and the Yes / No / Abstain per party with the total and what the player must change (rule 29). Cameron decides; the brief below is silent, so **ask**. |
| **Law Effects** | Passed and Failed rows. Candidate organizations: BO07 Fisheries Cooperative, BO18 Constituency Voters, BO23 Taxpayers' Alliance (cost). Numbers are Cameron's: send drafts and mark them. |
| **Level LV141** | A bill level with the standard stages (patron visit, hearing or committee, member visit via the Visit Members and Visit Topic columns, floor debate, vote). **Needs Discovery = Yes** and the level starts hidden: scene **DS32** unlocks it (`unlock:LV141`), as DS26 does for LV129. It must obey the gating count rule (`test_gated_levels`). Tier, room order, Location, Travel Trips and cooldown: state them (rules 21 and 22; cooldown defaults to 1248). |
| **Debate stage ST434 and opponent OP135** | One stage that DS31 starts (`stage:ST434@A`), a clone of its generic family room (a Town Hall or Press Conference) named "{Room} on {Topic}", with Umi Sorazami as the seated opponent. Opponents rows need the six-expression Assets rows; her cast is set by the Room Cast tab. She never appears in the Floor Debate (members of parliament only, rules 14 and 18). Give her at least two room-scoped transition lines (rule 15). |
| **Visitors** | About ten themed visitors by Location (rule 6). **VI195 needs a Stage cell for the bill's rooms and six questions**, each with four choices that obey the Office Hours rules (`CONTENT_GUIDE.md` section 9.3). She asks about nourishment, habitats, cost and the towns; questions that name the bill carry the Bill ID. |
| **Cues** | The bill's room cues, 36 bill-wide Player Cue rows (rule 33), opponent cues, transitions, ticker rows, a Library document, Level Intro Cues and Thoughts, Vote Influence Cues. |
| **Text rows** | Any new key (`event.decline.EVxxx` for discovery events, rule 16). |

## 4. Decisions the brief has not made: answer these in the README first

State, as a decision (not a guess): **Tier (0 or 1)**, **room order**, **Floor Vote baseline direction and party positions**, **Location and Travel Trips**, **cooldown**, and **who sponsors the bill**. Anything the documents do not answer goes in the README as a **question** after you list what you searched (rule 25).

## 5. Canon and style guards

- Characters, parties, committees and places come only from the data files; ministries and committees use the names in `CANON_RULINGS.md` section 6 (a test fails on a made-up one).
- The Coalition's Japanese name and the towns it speaks for are **open questions for Cameron**. Do not invent either; use "the Coalition" and Aomori's coast in general terms.
- American spelling; dates YY.MM.DD; no character mentions levels, turns, thresholds or numbers; events and cues avoid he, she, mother and grandmother for unnamed people; Antaka lacks −, ×, • and →.
- Never edit already-integrated rows; report a problem with its row ID instead (rule 26). Never reverse a decision the brief states.
- **Next free IDs (check the workbook first):** BI69, LV141, ST434, OP135, LW140, LD178, OC9456, PL7099, S3093, TD3963, VQ1338 onward, VI196 for any extra visitor, EV152 onward for discovery events, H11. Reserved already: EV149 to EV151, DS31 to DS33, H09, H10, AC65, VI195.

## 6. How it will be checked

Claude assesses the package on a scratch copy (export, `test_canon_names`, `test_bill_stages`, `test_bill_content`, `test_bill_visitors`, `test_visitor_question_bills`, `test_stage_transition`, `test_spoken_no_game_terms`, British-spelling search), lists **Decisions** (honored), **Defects** (fixed or sent back) and **Questions** (to Cameron), then imports with `tools/workbook/import_bill_package.py` and imports the chain rows. Run the Voice and Tone audit on your own lines first and list anything 65 to 70 percent similar to existing lines.
