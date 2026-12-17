# The Aomori Coastal Town Coalition chain: package brief (a draft for Cameron, 2026-12-17)

*Cameron's brief (2026-12-17): the Coalition asks for a meeting about coastal nourishment and living habitats; a small debate with its representative; then the player sponsors the bill or passes. Pass: the Coalition grows angry and lodges a Rumor!. Sponsor: a new level unlocks and the bill must advance within three months; if the level is not played, a Scandal!. Cameron chose a **full new bill, BI69**, and the Fisheries Cooperative (BO07) as the accuser's tracked organization.*

## The chain (rows are in the draft workbook `CoP_Aomori_Coastal_Chain_Draft_2026-12-17.xlsx`)

| Step | Row | Rule |
|---|---|---|
| Meeting request | DS31 / EV149 (Optional, District) | A: debate stage ST434; B: a deputy; D: decline |
| Sponsor or pass | DS32 / EV150 (Follows DS31, Delay 1, Follow If A) | A: sponsor and draft it yourself (2 hours); C: sponsor and ask the staff to draft it on their own time (Staff Loyalty -4, shown only when someone is hired; the extra work is flavor text, no wage is withheld); A and C `unlock:LV141`. B and the decline carry the Accusation `H09` |
| Deadline | DS33 / EV151 (Follows DS32, Delay 90, Follow If `A; C; level_not_played`) | EV151's choice carries the Accusation `H10`; never comes once LV141 has been played |

The code the chain needs is built (2026-12-17): Follow If `level_not_played`, the Event Choices columns Accusation and Staff Loyalty (also on Law Effects and charged when a Rumor! or Scandal! stands), the Needs word `office_staff_hired`, and a "Move this bill by {date}" line on the level's row. The chain **cannot be imported until the BI69 package exists**, because LV141, ST434, OP135 and BI69 must resolve.

## What the BI69 package needs (the importer's tabs, the template v1.5 rules, `NEW_CHAT_STARTUP.md` section 5)

| Piece | Notes / canon asks |
|---|---|
| Bill BI69 | Working title "Coastal Shoreline Restoration Act" (placeholder). Facts for Cameron to set: who sponsors it, which party backs it, vote requirement, cost range |
| Party positions (6 parties) | Canon; Cameron decides each party's Yes/No/Abstain and disposition |
| Law Effects (Passed and Failed) | Numbers are Cameron's; BO07 and BO18 are the obvious organizations, others (Environment-minded, Taxpayers' Alliance BO23) are asks |
| Level LV141 | A bill level (patron visit, hearing, member visit, floor debate, vote). **Gating:** it must start hidden (the scene unlocks it) and obey the gating count rule (`test_gated_levels`) |
| Debate stage ST434 | One stage against the Coalition representative (OP135, **Umi Sorazami 空座見海, Lobbyist, Aomori Coastal Town Coalition**, named by Cameron 2026-12-17; the same person is visitor VI195 and the accuser AC65); a Town Hall or Press Conference clone with the Coalition as the room's opponent |
| Opponent OP135 and the accuser AC65 | Both are Umi Sorazami (name, 空座見海, title Lobbyist, group Aomori Coastal Town Coalition), the same person as visitor VI195. Opponent needs six expressions of art and a stage seat; the accuser's Manner note is still a draft |
| Cues | Opponent, player and bill-wide Player Cues (36 rows), transitions, ticker rows, a Library page, venue lines |
| The chain rows | The draft workbook's Events, Event Choices, Decision Scenes, Claims, Accusers and Text rows |

## Decisions (Cameron, 2026-12-17) and what is still open

| Question | Answer |
|---|---|
| Who gets the chain | **Every protagonist** (no Noheji-only gate) |
| The representative | **Umi Sorazami (空座見海), Lobbyist, Aomori Coastal Town Coalition.** Added as visitor **VI195** (Visitors tab, Role "Lobbyist, Aomori Coastal Town Coalition", Location Either, placeholder standing BO07 +1-2 and BO18 +1, penalty BO07 -2: drafts to tune; Assets row, art not drawn). No Stage cell yet, so she is not offered anywhere; her rooms and her six questions arrive with the BI69 package |
| Declining the sponsor decision | **Counts as passing** (the Rumor! H09) |
| Who writes BI69 | **Cameron's content team**; Claude imports it when it arrives |
| Scene dates | **Still open.** 19.05.06 to 19.05.20 are placeholders |
| The Coalition's own Japanese name, and which Aomori towns it speaks for | **Still open.** The Coalition is not a Boosters row, so the accuser tracks BO07 |

**One person, three tabs.** Umi Sorazami will be the visitor VI195, the debate opponent OP135 and the accuser AC65. The whips (VI175/OP133, VI176/OP134) are the precedent: a name, Japanese name or romaji change has to be made in each tab. **Handover for the content team:** import with `tools/workbook/import_bill_package.py` and the template v1.5; BI69, LV141 (starts hidden, unlocked by DS32), ST434 and OP135 must exist before the draft chain rows can be imported; give VI195 a Stage cell of the BI69 rooms and six questions.
