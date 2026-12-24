# When a bar reaches an extreme: build outline

**Status: Cameron said go on 2026-12-24, with the changes in "Cameron's answers" below. Built the same day and switched off until the content is in.** This is the "step 5" that `ALIGNMENT_BARS_TOKYO_OUTLINE_2026-12-24.md` left for later. Where the sections below differ from the answers, the answers hold; `design/GAME_SYSTEMS.md` says how it works now.

## Cameron's answers (2026-12-24)

| # | Question | Answer |
|---|---|---|
| 1 | A folder before the first visit | Yes |
| 2 | The player's vote | The law stops the drift however the player voted. The donor group pays only a player who voted Aye: a Nay, an abstention or a missed vote earns nothing |
| 3 | When the bar comes back to 50 while an extreme law is in force | The government tables an emergency motion to overturn it: the Prime Minister's announcement, a whip who can lock the player in, then the vote, with no floor debate. It always passes, with few Nays and abstentions |
| 4 | After the overturning | The country's general levels are available again. The two extreme levels are held back until the bar reaches the extreme again |
| 5 | Folders | One a week |
| 6 | Japan's bar stopped at Friction | Leave the party's reward as it is |
| 7 | Where the names and numbers go | The new Bar Extremes tab |
| | Names | Donor groups, by name only, with no English explanation. The stopped drift has no name of its own on screen |
| | Emergency motions | One set of scenes for each of the twelve laws |

Because a bar has to pass 50 on its way from one extreme to the other, the first law is always overturned before the second can come. No separate rule for "the later law replaces the earlier one" was needed.

## Summary

| Question | Answer |
|---|---|
| What the player gets | When a country's bar falls to Friction or rises to Conformity, a folder lands on the desk. Taking it up opens a topic and a bill. Passing the bill stops that bar's weekly drift and starts a **donor group**, businesses that gain from the law and give 15,000円 in Funds and 15,000円 for the campaign every week |
| What drift alone does | It brings the folder. Nothing else (Cameron's ruling) |
| How often | About one bar in six reaches an extreme in the first year if the player does nothing; the first comes around week 33 to 36 (mid-May 2019) in a typical run |
| New code | About 580 lines, plus about 330 lines of tests |
| Workbook | One new tab (Bar Extremes, 12 rows), one new column on Law Effects, one new event trigger, about 15 Text rows |
| Art | None needed |
| Can start now? | The code, yes. The folders stay closed for each country until the content team's batch 2 for it is in |
| Needed from Cameron | A "go", and answers to the seven questions in section 7 |

## 1. What is already decided

| Subject | Ruling |
|---|---|
| The unlock | "Drift can reach the unlock threshold but player action, passing the bill, has to activate it" |
| Bars | They move from day one. They pay only after the first visit |
| Where it happens | The topics and bills are played in Yezo, not abroad |
| The name | **Donor Group** (Cameron, 2026-12-24), in place of the package's "Circle". The twelve names are in section 5 |
| Japan's pair | TP86, TP87, BI75 and BI76 are approved, with their counts |

## 2. What the player sees

| Step | What happens |
|---|---|
| 1. A warning | On the International page, a country within 5 points of an extreme says so: how far away it is and what would open |
| 2. The folder | The bar enters the range at a week's end, or because of something the player did. The next working day at home, the folder scene opens by itself, one hour long. If the player is abroad, it waits |
| 3. The choice | "Take up the question" opens the topic level and the bill level. The other answers leave the folder closed. Before choosing, the player reads which two levels open |
| 4. The topic | A normal topic level on either side. Winning its rooms moves the bar as the other topics about countries do |
| 5. The bill | A normal bill level with its floor vote. The briefing and the vote screen say what passing does: the bar's move, the end of the weekly drift, and the weekly money |
| 6. After the vote | The result screen says what happened. A scene follows a few days later, one for a passed bill and one for a failed bill |
| 7. From then on | The country's page shows "No weekly drift" with the law's name. The new-week card lists the donor group's payment |

**The two levels are bought as others are**: 60 to 120 XP for the topic and up to 50 for the bill, depending on the Policy Research Assistant. The folder opens them; it does not pay for them.

## 3. The rules

| Case | Rule |
|---|---|
| The bar leaves the extreme before the player acts | The folder and both levels stay. A bar left alone stays at an extreme for only 3 weeks in the typical case, and a third of the stays last a single week, so an offer that vanished with the bar would often be gone before it could be used |
| The player leaves the folder closed | The way-back scene brings it once more. If that is declined too, the next folder comes when the bar enters the extreme again |
| The player takes it up | That extreme never comes again in the run |
| Several bars at once | One folder a week. The others wait in line |
| The bill passes | The bar moves 5 points further toward its extreme (the package's number), then stops drifting |
| "Stops drifting" | Only the small weekly step stops. Topics, scenes, activities abroad and international news still move the bar |
| The bill fails | The bar moves 2 points back. The usual rule applies: with fewer than 51 Nays the bill can be tried again after six months; with 51 or more it is finished |
| The bill is amended | It counts as passed. The bar's move shrinks the way the other effects of an amended law do; the drift still stops and the donor group still pays |
| Funds limit | The weekly 15,000円 obeys the Funds limit, like all income |
| Older saves | A bar already at an extreme gets its folder at the next week's end |

## 4. The pieces

| Piece | What it does | Where | Lines, about |
|---|---|---|---|
| Rules | Which extreme a bar has entered, which folder is next, whether a bar's drift is stopped, what the donor groups pay | `scripts/rules/BarExtremes.gd` (new, pure) | 100 |
| The run's side | Notes the crossing, holds the line of folders, reads the passed laws, pays each week, saves | `scripts/run/RunExtremes.gd` (new) | 150 |
| Week's end | The drift step is skipped for a stopped bar; donor groups pay | `RunBars.settle_week` | 20 |
| The folder | The scene opens by itself; one answer can open two levels (today it can open only one) | `RunScenes.gd`, `RunEvents.gd` | 45 |
| Laws move bars | A Bar Effects column on Law Effects, with the smaller move for an amended law | `RunStance.gd`, `StatuteBook.gd` | 25 |
| International page | The warning, the "No weekly drift" line, the donor group, and a card showing each country's two extremes | `InternationalModel.gd`, `InternationalView.gd` | 100 |
| Other screens | The briefing, the vote screen, the vote result and the new-week card | their presenters | 50 |
| Exporter | The new tab and columns, and checks: every topic, bill, scene and level exists, and the range matches Bar Bands | `tools/export_data.py` | 90 |
| **Total** | | | **580** |

Two parts need no new code: the "bill passed" and "bill failed" scenes use the After Law column, and the way-back scene is an ordinary follow-up.

## 5. The workbook

**A new tab, Bar Extremes, with one row for each extreme (12).**

| Column | Example (Japan, Friction) |
|---|---|
| Bar ID, Band | BR01, Friction |
| Event ID | the folder scene |
| Topic ID, Bill ID | TP86, BI75 |
| Standing Name | Own Course (what the stopped drift is called) |
| Donor Group Name | Yezo Workshops Donor Group (the group that pays) |
| Weekly Funds, Weekly Campaign Fund | 15,000 and 15,000 |
| Active | No until that country's content is in |

**The twelve donor groups (Cameron, 2026-12-24).** These replace the package's names. Their full Japanese names are still to be drafted.

| Country | Extreme | Bill | Name in the package | **Name** | Japanese word in it |
|---|---|---|---|---|---|
| Japan | Friction | BI75 | Second Supplier Circle | **Yezo Workshops Donor Group** |  |
| Japan | Conformity | BI76 | Shared Standards Circle | **United Archipelago Donor Group** |  |
| USA | Friction | BI77 | Home Suppliers Circle | **Defense Suppliers Donor Group** |  |
| USA | Conformity | BI78 | Exporters Circle | **Nichibei Trade Donor Group** | 日米 |
| Peru | Friction | BI79 | Recyclers Circle | **Yezo Kinzoku Collective Donor Group** |  |
| Peru | Conformity | BI80 | Pacific Friends Circle | **Pacific Rim Donor Group** |  |
| Italy | Friction | BI81 | Small Makers Circle | **Gōnō Donor Group** | 豪農 |
| Italy | Conformity | BI82 | European Trade Circle | **Wayō Collective Donor Group** | 和洋 |
| China | Friction | BI83 | New Suppliers Circle | **Jiritsu Donor Group** | 自立 |
| China | Conformity | BI84 | Continental Traders Circle | **Kitamaebune Donor Group** | 北前船 |
| Singapore | Friction | BI85 | Home Records Circle | **Kōtta Hori Donor Group** | 凍った堀 |
| Singapore | Conformity | BI86 | Open Contracts Circle | **Clean Government Donor Group** |  |

**One change from the package.** It lists these as 24 rows in the Modifiers tab (M57 to M80). That tab holds **backings**, which a player picks for a level and pays for. These cannot be picked, cost nothing and are always on, so in that tab they would show up as backings no one can use. I would keep the names of the stopped drifts and every number, use the new donor group names, and put them in the new tab.

**Small repairs when the content is imported:** "base towns" in the USA folder (EV206) becomes "communities that host US military bases", and the Japan package's room numbers move up, as already planned.

## 6. Balance

I ran the game's own weekly rules for all six bars, with a player who does nothing (400 runs):

| After | Bars that have reached Friction | Bars that have reached Conformity |
|---|---|---|
| Half a year | 0.4 of 6 | almost none |
| One year | 1.2 of 6 | almost none |
| Two years | 2.2 of 6 | 0.3 of 6 |
| Four years | 3.2 of 6 | 1.0 of 6 |
| Nine years | 4.2 of 6 | 2.0 of 6 |

In one run of ten the first extreme comes by week 15; in nine of ten, by about week 80. A player who pushes a bar on purpose gets there sooner; I did not measure that for all six countries.

| What to watch | Size | My view |
|---|---|---|
| One donor group | 15,000円 a week, about 7% of what a standard week of levels earns (224,000円) | Fine |
| Six donor groups | 90,000円 a week, about 40% | Only late in a long run, after six bills. Fine, but the number is in the workbook if it is too much |
| Friction is easier than Conformity | Friction starts 20 points away from the middle, Conformity 40 | Conformity then has to be earned, which suits it. No change |
| **Japan's bar stopped at Friction** | The Yezo Heritage Party and Keizaijiyuutou want Japan at 0 to 30. A Keizaijiyuutou player who passes BI75 would collect the party's reward nearly every week: 5 Party support, 5 points with each of two organizations, and 5,000円 | The one real risk. See question 6 |

## 7. Questions for Cameron

| # | Question | Recommendation |
|---|---|---|
| 1 | Can a folder come before the player has visited the country? The package says no; your later ruling started the bars on day one | **Yes.** The bar is on the page from day one, so the folder should follow it. The donor group's money comes from the law at home, so it does not wait for a visit either |
| 2 | Must the player have voted Aye? A bill can pass with the player voting Nay, or after a lost level | **Split it.** The law stops the drift however the player voted. The donor group pays only a player who voted Aye |
| 3 | Can both extremes of the same country happen in one run? | **Yes, but the later law replaces the earlier one**, so a country never has two donor groups |
| 4 | Do the levels stay if the bar drifts back? | **Yes, for the rest of the run** |
| 5 | Is one folder a week right when several bars arrive together? | **Yes** |
| 6 | What about Japan's bar stopped at Friction, paying 5 points a week for years? | **While Japan's drift is stopped, its party reward falls to the size of the other countries' (1 point and 1,000円).** The other choice is to leave it and watch it in play |
| 7 | Put the names and numbers in the new Bar Extremes tab instead of the Modifiers tab? | **Yes** |

## 8. Order of work and checks

| Step | Ends with |
|---|---|
| 1. The tab, the exporter, the rules | Unit tests: entering and leaving a range, the line of folders, stopped drift, the later law replacing the earlier |
| 2. The run's side and saving | Unit tests: the folder comes once, waits while abroad, survives a save; a passed, amended and failed bill each do the right thing |
| 3. The screens | A click test from the folder to the open levels, and screenshots in the three looks for Cameron |
| 4. Japan's content | When the content team's batch 2A arrives: content tests, voice audit, and one played-through bill. Then Japan's rows are set to Active |
| 5. The other five countries | As batch 2B arrives. No new code |

Each step is its own commit on the branch. Steps 1 to 3 change nothing a player can see until step 4 turns Japan on. They touch the week's end and saving, so I would ask about a full gate before that merge.
