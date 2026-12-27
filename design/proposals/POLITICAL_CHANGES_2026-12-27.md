# Political changes: models and dependencies (2026-12-27)

Asked for by Cameron. **An outline only. Nothing here is built or decided.** Cameron answered it with a story baseline: `POLITICAL_STORY_PLAN_2026-12-27.md` has the current models, phases and rulings. This paper is kept for its lists of what each change touches.

## Summary

| Question | Answer |
|---|---|
| What can change? | Ministers, the Prime Minister, party leaders, the parties' seats, and who sits in the Assembly |
| What must come first? | One record, saved with each game, of who holds each post and how many seats each party has. Every other step needs it |
| What decides a change? | Three models: a fixed script, election results, or conditions. The recommendation joins the last two |
| Where to start? | Ministers, then the Prime Minister. Both use members who already exist, so neither needs art |
| What is the largest cost? | Writing. About 200 lines belong to each party leader, and about 215 mentions of the Prime Minister or Aki Rono stand in the data, half of them in the Library |

## 1. What canon and history already allow

| Source | What it says | What it means here |
|---|---|---|
| Canon rulings | Canon stops in October 2018 and the game diverges after it | Changes after that are allowed, but they are the game's own and not canon |
| Canon rulings | No early elections | Seats and members can move only on Election Day: 21.12.12, 24.12.08 and 27.12.12 |
| Library LD34 | In 1964 the Assembly chose a Prime Minister with no general election | A Prime Minister can be replaced between elections |
| Library LD106 | In December 2012 the Prime Minister came from a party that was not the largest | The largest party does not have to lead |
| Library LD106 | Governments have held as few as 33 seats | A minority government is possible |
| Today | The coalition has 65 of 101 seats: Frontier 27, Butsutou 19, Yezo Heritage 14, Five Point Independents 5 | Losing Frontier or Butsutou would end its majority (38 or 46 left). Losing Yezo Heritage would leave exactly 51 |

## 2. Models of change

| Model | How it works | For | Against |
|---|---|---|---|
| **A. Fixed script** | The same change on the same date in every game | Easiest to write and test | The player has no part in it, and a second game holds no surprise |
| **B. Election result** | On Election Day the seats move, then a government is formed | Fits canon, and the date is already in the game | Nothing happens until December 2021, and it needs a ruling on seats |
| **C. Conditions** | A minister or the Prime Minister falls when something in the game goes wrong | The player's work matters between elections | Harder to test, and it needs limits so that it stays rare |
| **D. B and C together (recommended)** | Seats, members and party leaders move at elections. Ministers, and once in a while the Prime Minister, move on conditions | Each change happens where it would happen in Yezo | The most rules to agree on |

### Conditions that the game can already read

| Condition | Example |
|---|---|
| A bill passed, failed or was amended | A minister whose own ministry's bill failed |
| How the player voted on it | The member who sank the bill hears about it afterwards |
| A topic was argued, and on which side | The Construction Minister after the fast-track remark (LV143) |
| A country's bar at Friction or Conformity | The Foreign Minister |
| A date or a season | Never in the last weeks before an election |

**Suggested limits:** at most one minister a year, at most one new Prime Minister between two elections, and nothing during a campaign.

## 3. What each change depends on

Read down: each step needs every step above it, except where the last column says otherwise.

| Step | Change | Needs | Can stand alone? |
|---|---|---|---|
| 0 | **The record of posts and seats** | Saved with each game. Titles, committee chairs and leaders are read from it, not from the Opponents tab | No visible change by itself |
| 1 | **A minister is replaced** | Step 0, a list of who may succeed whom, and an event that tells the player | Yes |
| 2 | **The Prime Minister steps down, staying on as party leader** | Steps 0 and 1. A slot in the texts that name the Prime Minister | Yes |
| 3 | **Parties gain and lose seats** | Step 0 and an election formula | Yes, but it calls for step 4 soon after |
| 4 | **A new government is formed** | Steps 0 to 3, and a rule for who joins the coalition | No |
| 5 | **A party has a new leader** | Step 0 and lines for the successor | Yes |
| 6 | **Members leave and arrive** | Steps 0 and 3, and new people | No |

## 4. What each change touches

| Change | Rules and screens | Writing | Art | Rulings from Cameron |
|---|---|---|---|---|
| Minister | Name plates, Characters list, committee chair | 10 posts: an announcement, a farewell and a first line each. Events and their choices mention ministers 54 times | None | Who may succeed; does the chair always follow the ministry? |
| Prime Minister | The same, and the twelve emergency motions, which Rono moves today | 36 mentions in events, 57 in spoken and overheard lines, 13 in the news. The Library's pages are records and stay | None | Who succeeds; does Rono stay leader of the Yezo Heritage Party? |
| Seats | Every Floor Vote, the whip's count, the party screens | An election night report and news | None | The formula; how far a party can swing |
| Government | Which parties the whips treat as partners | Each party in and out of government | None | Which parties would never sit together |
| Party leader | Stance screen, whip visits, party cues | About 200 lines for each leader, 1,265 for all six | A full set of faces if the successor has none | A successor for each party |
| Members | Room draws, member visits, Floor Vote names | A name, biography and lines for each | One picture each | How many new faces, and who leaves |

**Three things already follow the title by themselves.** Fourteen events are spoken by "the Speaker" and two by "the Prime Minister", whoever holds the post. The name plate reads the title. The party screens read the leader from the Parties tab.

**One count to settle.** The Opponents tab names 101 members, which is the whole Assembly, and the four protagonists are among them (OP40, OP22, OP06, OP35). An earlier version of this paper said that they were not.

## 5. Suggested phases

| Phase | What the player gets | Steps | Size |
|---|---|---|---|
| 1 | A minister can fall, and a colleague takes the post and the committee's chair | 0, 1 | Medium |
| 2 | The Prime Minister can step down and remain a party leader | 2 | Medium, mostly text slots |
| 3 | Election night moves the parties' seats and may change the government | 3, 4 | Large |
| 4 | A beaten party can choose a new leader | 5 | Medium code, much writing |
| 5 | New members take seats | 6 | Large, with art |

Each phase can be the last one: the game works after any of them.

## 6. Rulings needed

| # | Question | Needed for | Recommendation |
|---|---|---|---|
| 1 | Which model? | All | D: elections and conditions together |
| 2 | May ministers fall between elections? | Phase 1 | Yes, at most one a year |
| 3 | Does a new minister also take the committee's chair? | Phase 1 | Yes, as all of them do today |
| 4 | Who may succeed a minister? | Phase 1 | A member of the same party who sits on that committee. Three ministers have no such colleague (Sato, Haibi and Shizugata): there, any member of their party |
| 5 | How does a Prime Minister fall? | Phase 2 | After an election loss, or after two government bills fail in one year |
| 6 | Who becomes Prime Minister? | Phase 2 | A leader of another coalition party |
| 7 | Do elections move the parties' seats? (open since 2026-12-26) | Phase 3 | Yes, by at most 6 for one party in one election |
| 8 | What moves them? | Phase 3 | The laws passed since the last election, and how each party's supporters took them |
| 9 | Which coalitions are impossible? | Phase 3 | Cameron's list |
| 10 | Is the player one of the 101? | Phases 3 and 5 | Settled: yes, the data already has it so |
