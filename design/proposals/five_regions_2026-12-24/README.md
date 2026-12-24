# Five regions: the package, what is in the game and what waits

*2026-12-24. `CoP_Five_Regions_Content_Package.xlsx` is the content team's file, kept as it was sent.*

## Summary

| Part | State |
|---|---|
| The 15 trip topics (TP88 to TP90, TP93 to TP95, TP98 to TP100, TP103 to TP105, TP108 to TP110) with their levels, rooms and lines | **In the game** |
| 30 trip scenes, 20 sites, 10 of the 20 gifts, 5 local characters, 60 moments | **In the game** |
| The 10 extreme topics (TP91, TP92, TP96, TP97, TP101, TP102, TP106, TP107, TP111, TP112) with levels, rooms and 10 scenes | **Waiting**: no lines yet, and the game cannot yet start something when a bar reaches an extreme |
| The 10 bills (BI77 to BI86) with their laws, documents, cues, ticker lines and modifiers M61 to M80 | **Waiting**: the same two reasons |

The IDs of everything that waits stay reserved. `tools/workbook/archive/five_regions_2026-12-24.py` shows exactly what was taken and what was changed.

## Changed on the way in

| Item | Why |
|---|---|
| The 15 levels need no discovery | Nothing in the package would ever reveal them. The ticket is the key |
| Arata Ran (OP06) out of ST828, Kenshin (OP22) out of ST847 | The four protagonists are never seated in a room any protagonist can enter |
| Visit Members and Visit Topic left blank on the 15 levels | Neither of their two rooms is a member visit |
| Each level's own bar point added to its last room | One column (on Stages) holds everything a bar gets from a level. The totals are unchanged |
| The 15 home visitors with a topic question can now come to that room | The package gave them questions but not the room |
| EV237 "Two weeks later" became "Three weeks later" | It comes when the other four letters do |
| EV209, first choice | Its promise is kept at the Capitol, not in Lima |
| Five Promise Kept texts added (EV205, EV209, EV221, EV229, EV237) | They were missing. Claude's drafts |
| OC15690 "a rich man's plumbing" became "a rich owner's plumbing" | Unnamed people have no gender |
| The five press halls (VN16, VN20, VN24, VN28, VN32) got one activity each (VA51 to VA55) | They had overheard lines but nothing to do, so the map showed them as Coming soon. Claude's drafts |
| Twelve Office Hours answers now cost somebody 1 (one costs 2) | Every answer that pleases somebody has to cost something |
| XP bonuses of the 15 levels set to a tenth of their rooms' XP | The rule for tier 1 levels |
| OC15864 "a foreign ministry" became "another government" | Ministries are named the way the canon names them |
| MO098 "licence" became "license" | American spelling |
| Condition `moment` became `news`; Unlock `trip` and Region ID left out of Venues | How the game already says the same thing |
| Two gifts for each city (Cameron): SH65, SH66, SH70, SH72, SH73, SH75, SH78, SH79, SH82, SH84 cut, and Tokyo's SH58, SH60 to SH64 | They are in this folder's workbook and in git history |
| The local character now has the first seat in every room that is not a press room (Cameron) | They had no seat in nine of them. Their 405 lines there are Claude's drafts |

## For the next package

| # | Send |
|---|---|
| 1 | Lines for the 10 extreme topics and the 10 bills, as planned |
| 2 | **Seven new Area Characters for each city, Tokyo too** (table below). The Office Hours rooms now have nine people each, so no more visitors are needed there |
| 3 | Promise Kept texts whenever a choice makes a promise |
| 4 | The local character in Room Cast, with lines, for every room that is not a press room; and way-in lines for a press room from its reporters only. The local characters' lines before ST793, ST814 and ST848 are never heard, since only people who sit in a room speak before it |
| 5 | At least one activity for every site |
| 6 | Never a protagonist (OP06, OP22, OP35, OP40) on a Room Cast |

### The new Area Characters (Cameron's target, 2026-12-24: eight people in each city, so one trip never shows them all)

| City | IDs | Site | Pictures |
|---|---|---|---|
| Tokyo | VEN16 to VEN22 | VN11; VN12; VN13; VN14 | `assets/characters/area/VEN16.png` and so on, one for each person |
| Washington, D.C. | VEN23 to VEN29 | VN15; VN16; VN17; VN18 | |
| Lima | VEN30 to VEN36 | VN19; VN20; VN21; VN22 | |
| Rome | VEN37 to VEN43 | VN23; VN24; VN25; VN26 | |
| Beijing | VEN44 to VEN50 | VN27; VN28; VN29; VN30 | |
| Singapore | VEN51 to VEN57 | VN31; VN32; VN33; VN34 | |

For each person: Character ID, name in English, Japanese name and romaji, title, gender (M, F or G), Site, and a line on how they look for the artist. Leave Days and Months blank. No new lines are needed: each city's overheard lines are already written for "somebody at this place", so the new people take them over at once. The lines are heard at every kind of place, so give roles that could be met at a legislature, a press hall, a friendship hall and a station or market alike (a courier, a tour guide, a photographer, a student).
