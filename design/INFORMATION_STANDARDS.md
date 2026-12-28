# How the Player Must Receive Information

*The standards for everything the game tells the player: wording, units, what must be shown before and after a choice, who may say what, and how it is laid out. Written 2026-11-06 by collecting the decisions Cameron made over the Sept–Nov 2026 builds, and brought up to date on 2026-11-30 with everything decided since (the Directive, Blunders!, Rumor! and Scandal!, venue activities and milestones, the Market and Reputation names, "None", in-place screens; the detail is summarized in `design/CHANGELOG.md`). Where a standard is enforced by a test or the exporter, the check is named. For how the mechanics work see `design/GAME_SYSTEMS.md`; for how to write content see `design/CONTENT_GUIDE.md`.*

## The short version

| # | Standard |
|---|---|
| 1 | **Say what a choice costs and gives before it is made, and what it did after.** Nothing the player pays or earns may be a surprise. |
| 2 | **Refuse with a reason.** A button the player cannot press shows why on the button, never silence. |
| 3 | **One idea, one name.** Use the terms in section 2 everywhere; never show an internal ID, a romaji name or a code word. |
| 4 | **Every sentence is a row in the Text tab** (or a workbook cell), asked for by a literal key. No sentence in a script. |
| 5 | **No character ever talks about the game's machinery** ("this level", "next stage", "win", "turns", numbers of energy). |
| 6 | **Choices are honest.** Every option is a sincere position of similar length; none is the only thoughtful one; every cost promised is the cost charged. |
| 7 | **English first; Japanese only as a small muted accent beside English, never alone** (the six Japanese-only ticker lines are Cameron's deliberate exception). |
| 8 | **The hidden clock stays hidden.** The player sees hours, days and dates, never `time_units`. |
| 9 | **Portrait, safe areas, wrapping, and a text-size setting.** Nothing may run off the right edge or hide under a notch. |
| 10 | **All text is a draft for Cameron.** Claude never decides canon, names or political positions. A drafted person is a neutral placeholder ("Representative A") until he names them; only rows he has marked Approved reach the player where a tab has a Status. |
| 11 | **A part that costs or gives nothing says "None"; an amount says "##円".** Never "0", "0円" or a dash beside a "None" (Cameron, 2026-11-29). |
| 12 | **A screen that changes after a tap changes where it stands.** The scroll place, the tab and every unchanged card stay as they were; nothing flashes or jumps back to the top. |
| 13 | **Text about someone the player has not been told about uses no gendered word.** A line tied to a named character may use that character's own pronouns. |
| 14 | **The character art is the hero of the scene.** Keep the people unobstructed as much as possible; cards, bars, cues and buttons go in the lower third, where they may cover the art for as long as a cue is speaking. Look at the venue visitors and Office Hours layouts (Cameron, 2026-12-07). |

## 1. What the player is told, and when

| Moment | Must show | Where it is built |
|---|---|---|
| **Before entering a level** | A level briefing (P12, 2026-11-19), the same in all three UI styles: the level's name, its tier and room count, the purpose line, an hours badge, and the week's hours (a bar and "N left after this level"). A **totals card**, "If you win every room": a tile for each meter in the fixed order Reputation, Constituency support, Party support, anything else, then XP Growth and Funds (the Funds after the Campaign Pressure), each with the level bonus in small type beneath it, and a note that each room pays when you win it and **the bonus is paid when you win the level** (never "win all": a room whose loss lets the level carry on does not cost the bonus). An **Organizations, if you win** card: icon, name and range, only when the level has organization changes. **Rooms, in order**: a timeline with one block per room (number, name, kind and hours, its reward chips, and "Losing this stage costs you, but the level carries on." where that is true), ending in a marker for the level bonus. **The "If you lose" costs are no longer shown (Cameron, 2026-11-19, a decision for now)**; the rule that a choice shows its cost still holds for every choice the player makes, and a loss cost is charged by the room, not offered as a choice. A level badge says where it starts (Capitol, District office; none for Either), and a **mixed level** says its trips between the offices are in its hours ("Includes 14 h of travel by rail pass"; the hours badge, the week bar and Go in all count them; 2026-11-20). A one-room level shows only its totals; a room whose "Reveal In Briefing" is No is not named, but its hours count. **Back** and **Go in · N hours** are fixed at the foot while the middle scrolls; when the level cannot start (not enough hours in the week, a crisis, a cooldown) Go in is greyed and says why, with the game's own reason. The Funds shown are the full amount even when it is more than the Funds ceiling can hold: the excess is lost, by design, and that is part of the choice of which levels to take and when. | `LevelBriefing.gd`, `LevelBriefingView.gd`, `LevelBriefingStyles.gd`, `LevelBriefingPanel.gd`, `BriefingSummary.gd`, `LevelBonus.gd`, `OfficeScreen._show_briefing` |
| **Before taking a trip** (two offices, 2026-11-20) | The Office's trip button says where it goes, how long and by what before it is pressed ("To Noheji · 7 h · Rail pass"); the popup repeats it with what it costs and the hours left after it, and names a crisis level waiting at the other office. The button is greyed with the reason when a level is in progress, at the weekend or with too few hours left. | `OfficeScreen._show_travel`, `RunOffices.travel_refusal()`, `TravelText.gd` |
| **Why a level cannot be started** | The reason on the button: too long for the hours left, week over, not a weekend level, cooling down, or the XP price | `RunCalendar.level_calendar_refusal()`, `OfficeScreen._level_row()` |
| **Level Intro** | The level's **purpose** first (spoken by the role named in Purpose Speaker, else the first hired staff, else the player's own thought), then staff lines; for a bill level, the **bill card** (name, description, sponsor and party line, "For it / Against it" organization chips), a **Read the Bill** page (what it does, who gains, who pays, the case for, the case against, the main risk, a middle ground, where each party stands), and the stakes line: "Each stage you win: +2 with your side, −2 with the other. Your vote: +2 with your side. Changing your vote costs 5 standing." (numbers read from Balance) | `LevelPurpose.gd`, `BillDossier.gd`, `LevelIntroScreen` |
| **Before a card is played** | The card zoom gives what the card will do in this room ("In this room: ...", the numbers after the room's affinity and the question's grade). It does not name the grade or the affinity: those lines were taken off on 2026-10-28 and, asked again on 2026-11-17, Cameron left them off | card zoom |
| **Before the opponent moves** | The opponent's intent a turn ahead ("Attacking · −2 to −4", "Gaining", "Guarding"), including a press conference's reporters; the Details panel says who a question is about | `OpponentPresenter.show_state()` |
| **During a spoken line** | The cue banner, with a name tag and what the move did underneath. Press conference replies always show the move, since a reporter's line never says what it did. Lines queue; a tap skips; the banner never blocks the hand. | `CueBanner.gd` |
| **After a stage** | A result panel: what each number moved by and **why** (the cause is filed with the change), each organization's change as a small icon chip, a card's or answer's effect | `OutcomePresenter.gd`, `CauseLines` |
| **Before a vote** | What each choice would do (a preview), whether the influence swing is ready and what is still needed, the vote's requirement ("Majority Vote to Pass: 51 of 101 Aye votes needed. Abstentions count against a bill.") | `FloorVoteScreen` |
| **After a vote** | The tally as three tiles (Aye, Abstain, Nay) with a mark where the Aye votes needed end; two headed rows of chips, **"Your vote:"** and **"Because the bill passed / failed:"**; the bill goes into Legislative Work | `FloorVoteScreen._show_outcome_chips()` |
| **A law, later** | The pop-up for each bill in Legislative Work: PASSED or FAILED, requirement, tally, how you voted, whether your influence turned it, your vote's effects, then what the law did once and does at the end of each later level; a bill you carried says so and shows the organization's comment | `OfficeScreen._show_law()` |
| **On an Office screen, why a thing cannot be bought or arranged** (P13, 2026-11-20) | A Market item, an event or a backing that cannot be had shows the rules' own reason as a **red line on its card** and its button stays greyed, still reading what it does ("Buy", "Arrange it"). A dated event (a Decision!) is a red banner with no price and no button: it is set by the calendar, not bought. | `MarketView`, `EventsView`, `MarketModel`, `EventsModel` |
| **On an Office screen, what moved a number** (P13, 2026-11-20) | A change in standing or in one of the four numbers is a **button that shows only the signed number**; the reasons ("because of ...") are never in a list, only in the pop-up the button opens, which starts with where an organization's standing went ("Standing 52 → 58"). The "Biggest moves" heading says **last level**, because that is what the game measures. | `ReputationView`, `ReputationModel`, `OfficeScreen._open_factors` |
| **A cost on the spot** | The cost is on the choice's button (hours, Funds, an item); when it cannot be paid the button is greyed out with the reason ("Insufficient Work Hours", "Not enough Funds", "Needs: …") | `Commitments.gd`, `RunInventory.commitment_label()` |
| **A promise** | What is owed and when, in the Promises panel; the pop-up when one breaks | `Promises.gd` |
| **Learning a card** | The card is shown, front and back, **before** anything is paid; Pass costs nothing | Rhetoric Training |
| **Hiring staff** | A full profile: picture, name, cost, role, biography, what each rank gives | Staff Profile |
| **The calendar** | Date (YYYY.MM.DD) with the weekday, **"N Work Hours Left Today"** (weekends too; "1 Work Hour Left Today" for one) and hours left this week; the Office says when a week is over and offers the choice again from a button if the pop-up was missed | `WeekCalendar`, `OfficeScreen` |
| **Week end (End of Week Payments)** | One total of the party dues and the staff wages, its two parts (each reads **None** or **##円**: "Dues None · Staff wages 5,000円"), each person's wage (raised pay marked), what is still owed, Funds after paying, and, when Funds are short, who goes unpaid and what that costs; the same breakdown on a tap on the Office box and in the week-over pop-up before the choice (the pop-up opens on the breakdown itself, with no title, heading or explanatory line, 2026-12-03) | `WeekPayments`, `WeekPaymentsView`, `DuesBox`, `tests/test_week_payments.gd` |

| **The whip's Directive** (2026-11-29) | At a week's start, in two steps: the whip's picture with the cue (their own voice), then an information card: the one organization, the movement wanted (up or down, by how much), **what meeting it pays and what missing it costs** (always standing with Party Headquarters), and the standing at the start. It is not shown again once read; the result is told when the week ends, with the cause "The whip's Directive". | `OfficeScreen._show_directive_if_unseen`, `PartyWeeklyTarget`, `tests/test_party_weekly_target.gd` |
| **A Blunder!** (P21) | A card that says what it takes (District and National awareness, never below the floor, or that your name was already quiet), and, if a Media Spokesperson is free, the **price in PC to cancel it**; a grey cancel says why (no spokesperson, not enough PC). What happened is told on the same card. | `OfficeScreen._show_blunder_if_any` |
| **A Rumor! or Scandal!** (P21 phase D, 2026-11-29) | A card with who is accusing, in which paper, and the sentence; **what it costs if it stands** (Reputation, standing with the accuser's organization, and for a Scandal! Constituency support); and **every way to answer, each with its price in credibility or PC** (a half answer says it halves the damage; a favor names the colleague). A grey button says why. A Rumor! let stand stays on the Events screen and the Office report with its days left. After the choice the same card says what came of it and each loss or spend. | `OfficeScreen._show_accusation_if_any`, `RunAccusations.accusation_view`, `tests/test_accusation_run.gd` |
| **Before and after a venue activity** (P16 onward) | The button names the hours and Funds it takes and what it gives (standing, awareness, a gift); a limit says why when reached ("Not today"). **After**, the result sentence, each effect as a line, and **any milestone gift's sentence and its effects** (a gift is never given without being shown). | `VenuesController`, `RunVenues.do_activity` |

**Rewards and penalties are shown together.** A player who leans on a bill must be able to see, at the start (the stakes line), at the vote (your vote versus the outcome) and afterwards (Legislative Work), every standing change that was caused and by what: a stage won, the vote, and the bill passing or failing. A change must never read as a penalty for the wrong cause (a failed bill's effect is labelled "Because the bill failed", not "Reactions to your vote").

**Hidden by design:** the clock (`time_units`); how Standing Links propagate; the number of turns a cooldown has left (the player is told "not available yet", never the count); a level's hidden stage names; levels that need discovery until they are found.

## 2. Terms: one idea, one name

| Say | Never say | Notes |
|---|---|---|
| **Constituency support** | Jiban | One of the four meta numbers (they are lookup keys: never rename in one place) |
| **Reputation** | Kanban, Chimeido | |
| **Funds**, an amount written **100,000円** (thousands commas) | Kaban, Yen, Donors | An amount of money carries 円; Funds is the category |
| **Party support** | | |
| **organization** (in sentences); **Boosters** only as the panel name; **Important Stakeholders** only as the standing screen's name | booster, stakeholder in sentences | Scope headings: Party Bodies, Constituency, National |
| **standing** (an organization's feeling toward you); **opinion** (a party's) | sentiment, mood, favourability | Staff bonuses for audience groups read "approval among …" |
| **backing** | modifier | Something an organization lets you buy |
| **Aye / Nay / Abstain** | Yes / No | In every player-facing vote text |
| **Legislative Work** | Statute book | The internal name stays in code |
| **threshold** (the win line) | the line, win mark, target | |
| **Support** (shared bar), **Seats** (a vote), **Tone** (a single bar), **Viewer Interest** (TV) | other bar names | |
| **gauntlet** (the whole chain; in a city abroad, **expedition**), **arena** (a card fight), **meeting** (Office Hours, a member visit, a lobbyist trade), **stop** (any of them, where both are counted), **vote** (Cameron, 2026-12-26; replaces level, stage and room) | level, stage, room, module, battle (as a heading) | Code, data and IDs still say level and stage. The swap to expedition is made by `Phrase` from the Text row `grammar.abroad_words`. "Room" stays for a real room and for "room for". Characters may say "arena" in heated lines, never gauntlet; see section 3 |
| **gravitas** (the power to sway other parties in a Floor Vote; Cameron, 2026-12-26) | influence, for that power | Ordinary uses ("foreign influence") stay |
| **Staff Rank** | staff tier | Card tier, level tier and column headers keep "Tier" |
| **gaffe** | slip, failure | |
| **Hours**, singular "1 Hour" | time units, ticks | |
| **Training Session** (Rhetoric Training) | gacha, card draw | |
| **Convince <member>** (fallback **Convince Your Colleague**) | Win Over a Member as a stage title | The fight with a visiting member |
| **Market** (the panel's button and title; "Marketplace" before 2026-11-29), **Supplies** (its heading); **Reputation** (the Office button for the Reputation and Results screen; "Reputation and Results" before 2026-11-29) | Shop | Deliberate |
| **Political Capital**, short **PC** (the XP of the code) | XP, experience, points | A price is "75 PC"; the internal name `xp` never shows |
| **Credibility** (how far the five groups who watch you take your word; spending it is a cost) | trust, believability | Phase C of P21 |
| **Blunder!**, **Rumor!**, **Scandal!**, **Decision!**, **Campaign Moment!** | Gaffe event, Controversy | System names: the exclamation mark is part of the name |
| **The Whip's Directive** (tag DIRECTIVE) | weekly target, goal | The Party Weekly Targets tab's player-facing name |
| **Work Hours** ("N Work Hours Left Today"); **hours** for a week or a trip | work time, AP | |

**The Oxford comma** is used in every list of three or more (Cameron, 2026-12-27). **Spelling is American** everywhere (favor, neighbor, defense, organization, harbor). **Exclamation marks** appear only in the system names above, never in a line a person says in a venue. A part that is zero reads **None** (see standard 11): a list never mixes "0円" and "None" for the same kind of thing. **Dates are YYYY.MM.DD** everywhere (calendar square, Events "On Date", ticker dates); `WeekCalendar.parse_date()` is the one parser. **Placeholders that hold money** are named `cost`, `price`, `count` or `yen_…` so they get commas. No stat, ID, key or file name may appear on screen (the raw-ID leak fixes of 2026-09-30 are the precedent); a missing picture shows a labelled placeholder only in development.

## 3. Who may say what

| Rule | Why | Enforced by |
|---|---|---|
| **Characters never mention levels, stages, turns, energy, winning, thresholds or numbers of the machinery.** Say "the vote", "the hearing", "this week". Ordinary English (a festival's stage, "at this stage" as a hedge) is fine. | Immersion; Cameron's rule 2026-11-04 | `tests/test_spoken_no_game_terms.gd` |
| **Opponents argue their own party's side of a bill**, never the opposite of the party's position; a leader also says the party's Floor Vote line. Someone on the player's own side challenges as a demanding ally ("If you back it, defend it properly"), never "I agree with you". | A leader contradicting their party breaks the political model | `MemberStance.gd`, `test_member_stance.gd` |
| **No opponent line repeats inside a level while unused lines remain** | 30 turns must not repeat | `OpponentCues.pick_unused()`, `tools/cue_coverage.py` |
| **No invented canon.** Character names, parties, committees, places and political positions come only from the data; real offices use their canon names (there is no "President of Yezo"; a party's head is its party leader; where a line meant a party official it names the party's Secretary-General; "the university president" for a university). Where a name is missing use a neutral placeholder. | Canon is Cameron's | the Canon review (`design/review/CANON_REVIEW_2026-11-04.md`) |
| **Each side argues its strongest honest case**, with no strawman; a bill's opposition speaks for a principled constituency, not only insiders who lose out | Intellectual honesty | the bill facets README (`design/reference/`) |
| **A person who is not in the data is a placeholder, not an invention.** A drafted accuser, speaker or outlet gets a neutral name ("Representative A", "Visitor A") and a Status that keeps it out of play until Cameron approves it; names, titles and groups for real organizations come from the data (a claim's group is the organization's own name). A group's name takes "the" like any organization (Local Kōenkai and Our Traditional Society are the exceptions). | Names and positions are canon | Status columns on the Accusers, Claims and Stage Events tabs; the exporter |
| **Text about an unnamed person is genderless** (no he, she, his, her, man, woman, grandmother, sir): "the visitor", "a shop owner", "they" only for one person who is not named. A named character may take their own pronouns. A visitor's reaction lines use the `{they}`/`{their}` slots, filled from the Visitors or Area Characters Gender (M, F, G or blank; 2026-12-17). | Cameron, 2026-11-25 | `tests/test_events_genderless.gd` |
| **Scope decides what a line may assume**: a universal line names no venue, audience, party, post, date or past event; a stage line may name the room's business; an opponent line their party's line and their organization's interest; a bill line the bill's subject | A wide line appears everywhere | `design/CONTENT_GUIDE.md` section 7.1 |

**Length limits** (so a line fits the banner and a phone): universal cues about nine words, opponent-scoped and stage-scoped cues up to twelve (Cameron, 2026-11-30); bill lines 20 words (`test_bill_player_cues.gd` and the component content test); a transition line about 18 words and its reply 8; a level intro cue about 12; a visitor's response 14; a Floor Vote party cue about 12. Spoken lines take no time words (now, today, again, still, already, always, never) unless the room is explicitly about time.

**Slot rules for generated text** (bill phrases; `design/reference/bill_facets.json` README): *gain* and *hurt* are plural people; *cost* only after "falls on" or "who pays"; *local* is a noun phrase; *alt* contains no "instead" (the frame adds it); no verb directly after *risk*.

## 4. Honest choices

| Standard | How it is checked |
|---|---|
| **No right answer in a dilemma.** Each of the four choices carries its own effects; each is worth 2 to 7 points counting minus signs as plus; any choice that gains more than 1 also costs something somewhere; at least one choice is free to take | `tests/test_office_hours_engine.gd` on every real question |
| **Sincere positions of similar length.** No choice is padded, sarcastic or the only thoughtful one | The choice audit (`tools/choice_audit.py`) |
| **A choice costs what it promises.** Hours, Funds or an item named on the button are what is taken; a choice promising something later creates a promise with a deadline | `Commitments.gd`, `Promises.gd`, `test_promises.gd` |
| **A promise says what keeping it looks like** and what breaking it costs (default −5 standing and −2 Reputation; kept +2 standing) | Promise terms on the choice row |
| **At least one choice per event or question costs nothing** | The exporter errors otherwise |
| **A Decline exists on Random events** and costs 1.5× the shortfall of sending staff | The rule in `design/CONTENT_GUIDE.md` section 9.1 |
| **An option that needs staff says so and greys out** when nobody is hired ("No staff hired") | `StaffDelegation.gd` |

## 5. Layout and presentation

| Standard | Detail |
|---|---|
| **Portrait, 1080 × 2340 base**, stretch `canvas_items`, aspect `expand`; every full-screen container is named "Safe" or "Margin" and keeps clear of the device's safe area (notch, rounded corners, home bar) | `Layout.gd`, `SafeArea.gd` |
| **Text wraps; nothing runs off the right edge.** A control that wraps text must have a real width: a zero width makes word-wrap stack one word per line. In a narrow column set the line's minimum width to 0 (`UiKit.line()` forces a full-column minimum) | |
| **Text size is the player's** (Small 90%, Normal, Large 120% of every font size), in Administration. **No small print** (Cameron, 2026-12-28): no English text is drawn under Balance `text_size_smallest` (32 at Normal, more at Large, never less at Small); only the muted Japanese accents may be smaller | `TextScale.gd` (`readable`), Balance `text_scale_*`, `text_size_smallest` |
| **A short page is filled, and a long one says it goes on** (Cameron, 2026-12-28): text grows first, then the page's pictures, so a page is not half empty; the buttons sit under them, near the thumb. Text longer than a card fades at the foot with an arrow, never a line cut in half | `ComfortFit.gd`, `RoomFill.gd`, `EdgeFade.gd`, Balance `page_picture_tallest`, `briefing_picture_shortest` |
| **A person not drawn yet** is a dark figure in the party's color with the name under it, never a file name (only a test build shows that) (Cameron, 2026-12-28) | `StandInFigure.gd`, `PlaceholderArt.gd` |
| **A turn ended with energy that could still be used is asked once** (Cameron, 2026-12-28): End turn names the energy left, the first press asks, the second ends the turn; "Warn about unused energy" in Administration turns it off | `BattleScreen.gd`, `BattleEngine.would_waste_energy` |
| **A long list can be narrowed**: a search box, and on the Gauntlets list the filters Fits my hours, Bills, Topics, and Not yet won, kept between visits (Cameron, 2026-12-28). What is due and what an organization asks for is never hidden | `ListSearch.gd`, `Layout.level_filters` |
| **Touch first.** Buttons 90 px or taller (`UiKit.action_button` defaults to 90); scroll bars 36 px wide; every list drags with a finger and a drag that starts on a button scrolls instead of pressing it; a card dragged up out of the hand plays it, a short pull drops it back | `DragScroll.gd` |
| **Gold is the game's accent**: the cue band's edge, the title screen's button outlines, the Broadcast briefing's rules, the hand's scroll bar. One constant: `CueBanner.EDGE_COLOUR`. The score bars (support, vote result, party votes) lean at the cue band's angle (`SlantBar.SLANT`, 0.18) with thin gold top and bottom edges | |
| **The characters are the hero** (Cameron, 2026-12-07): a new screen or card never sits over a face or a body. Information goes in the lower third (the Office Hours and venue visitor screens are the models), a cue band may rest there too, and a cue may cover the art only while it is speaking. The vote briefing's card rests above Continue and its cue band drops to the lower third (`StageTransitionScreen.BRIEFING_BAND_CENTRE`). The ordinary stage transitions put their cue band there too (2026-12-08). | `CueBanner.set_centre` |
| **Characters are large**: full-height cutouts fill their half of a battle's art box; a visitor, member or lobbyist portrait is 420 × 760. A reply band is cleared when Continue is pressed so it never covers the next choices | |
| **Fonts**: cards use Antaka Brush Display; everything else Antaka Brush Text with Noto Sans JP as its fallback for Japanese and the symbols Antaka lacks (ō, −, ×, •, →). Antaka has one weight and small caps: size alone carries hierarchy | `tools/build_theme.gd` |
| **Japanese** appears only as a small muted accent beside English (stage headers, card names), never alone | |
| **Art falls back, never blocks**: a missing picture shows a labelled placeholder; a missing face uses the neutral one; the portrait of the player's outfit and the Office background follow the equipped cosmetic | `ArtLoader`, `PlaceholderArt` |
| **Money, long numbers and hours read naturally**: thousands commas, 円 on yen, "1 Hour"/"2 Hours" | `Phrase.meta_amount()` |
| **Saving is visible**: a brief "Saved" flash; two save files (the main on every save, the second on every other save), both loadable in Administration | `SaveManager` |
| **A screen updates where it stands** (2026-11-29): after a purchase, an assignment, a hire or an arrangement only the cards whose data changed are replaced (`OfficeScreenFrame.sync_rows`, compared by row signature), the chips are renewed, and the scroll place stays; the Market, Staff Assignments, Office Management and Events do this, every other frame screen at least keeps its scroll place. A tab change or another screen starts at the top. | `OfficeScreen._sync_frame`, `tests/test_frame_sync.gd`, the `assign_in_place`, `panels_in_place` and `market_in_place` click tests |
| **Back and Confirm are a pinned foot** on every panel: they sit below the scrolling list, never at the end of a long one, and the list's bottom margin leaves room for them | `Overlay`, `Layout.set_designed_margin` |
| **A long name never pushes a button off the screen**: an opponent's name and title keeps to two lines (the font shrinks to 70%, then an ellipsis); an arena's name keeps to one and scrolls inside its plate when it is longer (`TitleScroll`); every screen is checked at Small, Normal and Large text and in three screen shapes | `LineFit`, the text sweep |
| **A pop-up's choices are all real buttons at touch height** and none is drawn as the preferred one when the choices are a judgment (the Rumor! card has no filled button) | `PopupCard` |

| **Pop-ups say what kind they are** (P14, 2026-11-20): every Office pop-up is a card with a kind tag (DECISION! for a calendar event, SOMETHING COMES UP, YOUR EVENT n OF 3, WEEK'S END, PROMISES, PROMISE BROKEN, LEVEL IN PROGRESS, STAGE WON or LOST). A Decision! card is never priced or bought. A held Continue says "Hold for 2 seconds". | `PopupCard`, `tests/test_group1_popups.gd` |

**Signs in the cities abroad (2026-12-25, Cameron):** a place's own name in Japanese or Chinese may stand large on its sign on the city map and under the city's name, always with the English name on the same card.

**One deliberate exception to "Japanese only beside English":** the Characters list (Administration) labels a person the player has not met yet with **誰ですか。** alone, Cameron's own wording (Text row `characters.unmet_name`).

**Icons, blocks, and yen (Cameron, 2026-12-28).** An icon for an organization, party, audience, or country is drawn at a size a player can read (`IconSize`: the Balance row Icon Size: Smallest, times the text-size setting), with nothing over the picture: a change is written **under** it (`OrgChip.clear`). Text has **no white block** behind it; a see-through card behind a group of lines is fine. Yen is **30,000円**, never with the yen sign. A way to pay or travel that is shown can be used, or says why not.

## 6. Wording is data

- **Every sentence the game says is a row in the workbook's Text tab**, asked for by a literal key (`Text.say("a.b")`, never a built-up key). The exporter errors for a key the code asks for and the tab lacks, and notes a row nothing asks for. `design/EDITING_TEXT.md` is the guide to changing each kind of prose.
- **No design number lives in a script**: it is a Balance-tab row read with `DataDB.balance.get(...)` (or `Levers` from a rules file); `tests/test_balance_keys.gd` fails the build if a script asks for a key the workbook lacks.
- `effect_text` on a card is for the player to read; the game never parses it.
- Text edited on purpose is accepted with `python3 tools/export_data.py --accept-wording`, which refreshes `tests/wording_snapshot.json`.
- **Button and title names come from the workbook too**, including those a scene file used to fix (they are set in `OfficeScreen._build`). A test compares with `Text.say(...)` or the loaded rows, never a typed name, sentence or count, so Cameron can reword anything without breaking the build (`tools/audit_test_content.py` lists tests that type content).
- A Text row may say "None" (the exporter treats the Text tab's English column as a sentence column; "None" in any other tab is an empty cell).
- **File names are plain ASCII** (an icon, a background, a picture); the accent belongs in the display name ("Dried Hokkaidō Scallops"). The exporter refuses an accent in a file name.
- A sentence about a drafted pool (claims, accusers, outlets) stays in its own tab, not the Text tab, because a Text row per claim would need a built-up key.
