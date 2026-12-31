# Canon Rulings

> **What this is.** Cameron's decisions about Yezo's lore, in one place, newest first. They govern every content batch from Batch Q on and override anything older that disagrees. When a ruling touches game text, the change is listed under "How the game follows it". When a new question about canon comes up, check here first, then ask Cameron (CLAUDE.md section 4). Claude only records rulings here; it never makes them.
>
> **Source:** "CoP Canon Rulings", Cameron's answers of 2026-12-06 and 2026-12-07, handed over with Content Batch Q and logged 2026-12-07. The wording below keeps his words; the columns on the right are Claude's notes.

## 1. How to use sources

| Topic | Ruling | How the game follows it |
|---|---|---|
| Real-world facts | Stable, sourced real facts about places are allowed: geography, nature, landmarks, festival dates. No real people, companies or politics. | Venue lines and Library documents use real places and festival windows (Batches K, O). |
| Master Doc "Unconfirmed" section | Case by case: **ask Cameron before using any item**. LD20 already uses the partition terms. | Library documents use Unconfirmed lore only as background (Batch M check). Never add another item without asking. |
| Manga plot | Backstory before 18.10.15 only. Later plot stays out of the Codex. | LD28 and LD29 (CPTPP) give no vote count or amendment result. |
| Databook | Canon to October 2018; the game diverges after that. No minister changes after 2018-10 are canon. | The record documents (LD97 to LD118) stop at 2018-10. |

## 2. The State

| Topic | Ruling |
|---|---|
| Status | An independent country. A lingering question remains of eventual reunification with Japan and how the two constitutions would merge; if Yezo were folded into Japan, the Ainu quota blocks and the rights tied to them would no longer exist. |
| Reunification sides | Party Values, "Unification with Japan Desire" (value / salience): Country Initiative 21 / 42 (most for); Butsutou 11 / 22; Five Point Independents 5 / 5; Frontier Party −4 / −4; Keizaijiyuutou −12 / −36; Yezo Heritage Party −27 / −81 (most against). |
| Ainu Community Council and Japan | The Council opposes greater cohesion with Japan (Cameron, 2026-12-16): closer ties could dilute the gains the Ainu made from a split Yezo, with its institutional protections and favored policies. This is the reason for its −2 on BI41 (Japan Customs and Border Cooperation Act). |
| Head of state | The Emperor of Japan, as "symbol of the state" in the same way as in Japan. The Prime Minister is head of government. |
| Era names | Shōwa to 1989-01-07; Heisei from 1989-01-08; Reiwa (令和) from 19.05.01. The 2019 abdication carries over. |
| Budō in schools | Occupation forces banned mandated budō in schools (Cameron, 2026-12-16). When the ban ended is not ruled (section 8). |
| Moral education in schools | Occupation forces also banned moral education in Yezo schools (Cameron, 2026-12-16, answering the BI29 question). When the ban ended is not ruled (section 8). |
| Currency | Japanese yen, with active use of the US dollar. |
| Languages | Japanese, English and Ainu are official; Chinese, Korean and Russian are recognized minority languages. Official does not mean required in every setting, so Ainu and, to a lesser degree, English can still need legislation to systematize their use. |

**How the game follows it:** LD21 (the Constitution) now names Reiwa from May 2019 (Batch Q). The Floor Vote's unification positions come from the Party Values tab, which already holds these numbers.

## 3. Territory and defense

| Topic | Ruling | How the game follows it |
|---|---|---|
| Border with Japan | All of Aomori Prefecture is in Yezo; the border follows Aomori's line with Iwate and Akita. | The three prefectures are Hokkaido, Aomori and Chishima (LD21). |
| Chishima Prefecture | The whole Kuril chain, as in the 1875 Treaty of St. Petersburg, matching the Meiji-era Chishima Province. Rishiri and Rebun belong to Hokkaidō. | |
| Chishima and Russia | **Yezo holds all the islands.** Russia tries to assert a claim and disputes them (BI05, BI23). | BI23's description and Case For now say Yezo holds the islands and Russia claims them; its "Flipped to Pass" cue was reworded to drop "won" (Batch Q). Opponent lines that defend "our claim" still fit, since a Yezo speaker defends Yezo's side. |
| Governors | Each prefecture has a governor. **Cameron will name them; until then, title only.** | Open item (section 8). |
| Foreign fishing boats | **Chinese boats may be named outright**, and opponents sometimes say "shadow fleet" (Cameron, 2026-12-14). | BI53's Floor Debate and transition lines use it (the uni act's worry about foreign boats landing cheap uni). |
| Capitol | In Sapporo; never placed more exactly. | |
| Armed forces | A regular conventional military under the Ministry of War: Army, Navy and Air Force, plus the Coast Guard. Yezo has no American-mandated pacifism. | |
| Misawa | **Both US forces and Yezo's own Air Force are at Misawa** (Cameron, 2026-12-28). | A veterans' group there may speak for Yezo's Air Force. |
| Foreign forces | US forces are stationed in Yezo (for example Misawa). BI19 adds consultations and exercises with **no new** permanent bases. | BI19's description, Case For and "Flipped to Pass" cue say "no new permanent bases", "without adding permanent bases" and "hosting more bases" (Batch Q). Stage Questions S11 and S2585 and the Base Burden theme already assume bases exist. |

## 4. Economy

| Topic | Ruling |
|---|---|
| Yezo Rail | A public corporation under the Ministry of Government Administration. |
| Energy companies | Yezo Electric Power, Yezo Gas and the other energy companies are private and regulated. |

## 5. The Codex

| Topic | Ruling | How the game follows it |
|---|---|---|
| Categories | Laws, Organizations, Places and Records join Party platforms, Histories, Minister profiles and ね3 (the `ne3` category: "No member or song data yet."). Each needs a `codex.category_*` Text row. | Law, Record and Organization are live (three Text rows, the exporter's category list, `LibraryController._category_name`). **Places is built (2026-12-25)** and shows once its first page is found. |
| Law documents | One per bill, for passed bills only, found when the bill passes (`BIxx passed`). | LD47 to LD96, one per bill BI01 to BI50. |
| Organization profiles | Built from Cameron's per-organization rulings (section 7), officers and patron bills. | LD120 to LD144, each found through a venue line. |
| District documents | Written now and found through Capital Area lines, so every protagonist can read all four. | Not written yet. |
| Songs | The 17 songs of Cameron's "Yezo Song Lyrics Compendium" (2026-12-08) are Library documents, found from the start for now: the seven ね3 album songs in the ね3 category, the debate-game vocal theme, the standalone single and the eight Sapporo Seasons songs in a new `songs` category (`codex.category_songs`). Each page gives the meaning, then the kanji, kana and English lyrics, in that order (Cameron, 2026-12-09). The ね3 concert video is on the Festival Sound page (祭りの音, まつり の ね). | LD145 to LD161; the ね3 category's "No member or song data yet" note is out of date. |
| Yezo in Japanese | In Japanese lyrics Yezo is written in katakana, エゾ (the compendium's えぞ became エゾ). English text keeps "Yezo". | Two lines in LD147. |
| Abstract groups | Kōenkai, Members of Parliament, Constituency Voters and the four party bodies get no Codex documents. | Seven abstract groups in total (section 7). |

## 6. Government structure (as of October 2018)

### Names to use

| Use | Not | Note |
|---|---|---|
| Ministry of Government Administration (政府行政省) | Ministry of Government Affairs | The home ministry |
| Department of Health | Health Bureau | Under Government Administration |
| Ministry of the National Assembly (国会管理省) | Ministry of Parliament | Run by the President of the National Assembly; "Ministry of Parliament" is outdated or colloquial |
| Cabinet Legislation Bureau | | On paper under the Ministry of the National Assembly; works under the Cabinet Office in 2018 |
| Tsujikonō (Tama Tsujikonō, Yunan Tsujikonō) | Tsujikono, Tsujikonou | Cameron, 2026-12-27: with the macron. It corrects his ruling of 2026-12-07 |

`tests/test_canon_names.gd` fails the build if one of the "Not" names appears anywhere in the game data (Tsujikono and Tsujikonou are retired for both Tama and Yunan; the right spelling is Tsujikonō).

### Ministries and bodies

| Body | Head (2018-10) | Bureaus and offices |
|---|---|---|
| Prime Minister and Cabinet Office | Aki Rono (YHP) | Chairs the Committee on the Cabinet |
| Finance | Kitahime Haibi (FPI) | Budget Bureau; Banking Supervision Bureau |
| Foreign Affairs (leads on trade ports) | Tama Tsujikonō (FP) | Trade Ports and Customs Bureau; Visa and Immigration Bureau; Cultural Exchange Office |
| War | Masanori Shizugata (BU) | Veterans' Affairs Bureau; Coast Guard; Army, Navy and Air Force |
| Agriculture (leads on fisheries harbors) | Imekanu Resu (FP) | Fisheries Harbors Bureau; Fisheries Agency; Farm Prices Office |
| The Environment | Juba Kasumu (BU) | Wildlife Office; Parks Office |
| Government Administration (runs rail and roads; oversees private telecom) | Siatuy Sanota (YHP) | Rail Operations, Roads and Telecommunications Oversight Bureaus; Department of Health; Education, Labor Standards and Consumer Affairs Bureaus; Police Agency |
| Construction and Development (builds rail, roads, public works, telecom) | Kakuei Sato (FPI) | Public Works Bureau; Rail Construction Bureau; Telecom Build-Out Office |
| Ethics and Prosecution | Utemaru Naizen (BU) | Ethics Office |
| The National Assembly | Ichizaki Namu (FP): Speaker, President and Minister | National Assembly Archives; Clerk's Office; Elections Office; Cabinet Legislation Bureau (on paper) |

### The Assembly

| Body | Members |
|---|---|
| Committees | One per ministry, chaired by its minister; plus the Committee on the Cabinet (the Prime Minister) and the Committee of the Whole (the Speaker). |
| Caucuses | Agricultural; Fisheries; Chishima Islands; Rural Towns; Small Business; Ainu Affairs. |
| Party offices | Whip and assistant whip; Candidate Selection Committee. |
| Harbors | A harbor with both wharves answers to Foreign Affairs for trade and to Agriculture for fishing. |

## 7. Organization profiles

Cameron's answers to the per-organization questions. Officers and wants come from the workbook (Accusers, Patron Bills). Seven abstract groups (Kōenkai, Members of Parliament, Constituency Voters, Party Headquarters, Party Faction, Party Activists, Candidate Selection Committee) get no Codex documents. The 25 profiles became LD120 to LD144 (Batch Q).

| Organization | Ruling |
|---|---|
| Agricultural Cooperatives | Occupation-era federation (founded 1948 in the land reform; every farm village co-op belongs; HQ Sapporo; own bank and insurance); merged prefectural unions (Hokkaidō dairy and Aomori apple unions merged 1955; strongest in Tokachi and Tsugaru). Lost ground in the free-trade era, but the early-2000s swing to the CI fueled their protectionist stance. In 2018 closest to the FP's agriculturalist bloc (the FP as it was before the Liberal Party merged into it), led by Resu; affinity with other rural and agricultural district members. |
| Fisheries Cooperative | Harbor co-op federation (founded 1949; each harbor's co-op sets local catch rules; HQ Kushiro); Ainu fishing families among the founders, still on its board. |
| Labor Federation | Mines, ports and steel (founded 1950s from coal, port and steel unions; HQ Muroran); public-sector core (Yezo Rail, post and teachers' unions largest). Fractured bases of influence across sectors. Many hard-core members openly campaign against the Federation when it makes concessions in contract talks. Every bureaucrat and MP eventually has a story of a simple task (hanging a frame, installing a desktop computer, clearing debris from a sidewalk) stymied by militant members inflating work orders through archaic, complex civil service job scoping that splits what a public employee may do. |
| Chamber of Commerce | American-advised founding (national federation of city chambers set up under the occupation); older than the state (grew from the Meiji-era Hakodate chamber of the 1890s); big employers' voice (grew with the free-market years; Yezo Paper, Northern Motors and the power companies now lead it). |
| Financial Industry Association | Dollar desk (its members run Yezo's US-dollar banking; foreign banks and brokers sit on its board). |
| Taxpayers' Alliance | Waste-report watchdog (grassroots, founded in the 1980s; publishes a yearly report of budget waste); born of a tax fight (founded by shop owners in the 1960s against a consumption tax). Roots in the 1960s tax fight; watchdog form from the 1980s. |
| Innovation Society | One body, three eras: a 1990s Sapporo tech founders' club; universities and labs (such as the Teine Institute of Technology) joined in the 2000s; the 2009 push for the ASEAN agreement made it a trade lobby. Also carries a stream of progressivism or liberalism on civil rights. |
| National Media | The publishers' association of the national papers and broadcasters (Sapporo Daily, Yezo News Nightly, Yezo Political Insider); it runs the Capitol press club that controls reporters' access to the Assembly and ministries. |
| Yezo Artisans Guild | Crafts of the three prefectures (founded in the 1950s for craft trades: Nibutani woodcarving, Tsugaru lacquer, kogin-zashi; runs a gallery); brewers and food crafts (sake brewers, miso and kelp makers are its largest members). |
| Our Traditional Society | Classic cultural, nationalist and social conservatives. No ties to Shinto or the Emperor, though members probably like the State Shinto concept. Oppose much of the post-war forced demographic diversification and the American economic, social, political and military footprint. |
| Buddhist Temples Association | Ally, not owner (independent of the Butsutou, with close but formal ties); northern temple network (led by old temples such as Osorezan Bodaiji; runs schools, cemeteries and relief kitchens). |
| Shrine Association | Shrine and temple together (has worked with the Buddhist temples through the Butsutou since 1952, in the old shinbutsu way); above party (officially non-partisan; works with whoever governs). |
| Veterans' Association | Founded 1946 at Asahikawa by Second World War veterans; now includes veterans of Yezo's Army, Navy and Air Force; members include veterans of later deployments alongside the US. |
| Care and Welfare Council | Elder-care providers (grew with the aging of the 1990s; care homes and home-care firms at its core); has added child care, adult home health, caregiver support and disability services. |
| Ainu Community Council | Communities of Ainu preserving their identity. Contributed to the founding of Yezo as an entity, with Ainu support. Backs the YHP and also Ainu members of other parties. |
| Ainu Language and Culture Foundation | Founded by elders (a private foundation started in the 1970s by Nibutani and Biratori elders); runs the language schools (Ainu language classes, dictionaries, broadcast lessons). |
| Mayors' Network | An association of elected mayors, an advocacy and networking body like America's National Association of Counties, League of California Cities or the big-city mayors' groups. Its current leaders, close to the FPI, push the Prefectural Fiscal Devolution Act (BI09). |
| Neighborhood Associations | Revived after the occupation (the wartime chōnaikai were banned and rebuilt as voluntary groups after 1952); town and village backbone (festivals, snow clearing, disaster drills); aging and shrinking (membership falls as young families skip the dues). |
| Urban Neighborhood Alliance | Apartment-tower breakaway (Sapporo apartment residents who broke from the traditional chōnaikai in the 2000s); mixed neighborhoods (founded in American-heritage, Chinese and Korean neighborhoods that felt shut out of the old chōnaikai). |
| Rural Revitalization Council | Town revival network (town-level revival groups networked in the 2010s around tourism and remote work); partner of the Assembly's Rural Towns Caucus. |
| Students United | A federation of each university's student council; quiet and practical. |
| Family Network | Childcare campaigners (parents' groups founded in the 2000s over day-care waiting lists; behind BI47); young-parent clubs (ward-level clubs that joined into one national network); a formalization of the loose groups of parents who gathered at children's playgrounds in the 1970s. |
| Commuter Committee | Internet-empowered groups of public transit riders who came together to push ridership-quality reforms and policies; prefer to reduce reliance on private cars. |
| Small Business Owners' Association | Shōtengai merchants (founded in the 1950s by shopping-street merchants; strongest in the old shōtengai); onsen and ryokan, i.e. domestic tourism, but not foreign tourism. |
| Consumer Advocacy Network | Started in the free-market years (1973–1991) as a counterweight to the flood of cheap goods, planned obsolescence and lightly regulated goods from China and America. |

## 8. Open items

| Item | Status |
|---|---|
| Governors | Cameron to name the governors of Hokkaidō, Aomori and Chishima. Until then, title only. |
| Unconfirmed Master Doc items | Ask item by item before use (partition details beyond LD20, the five blocs, party archetypes, Ainu history, economic sectors). |
| Sapporo Daily | Treated as a national paper in the publishers' association; confirm. |
| Kushiro food recall | Stays in the staff bio only, with no date and no tie to the Consumer Advocacy Network; confirm. |
| Places category | Built 2026-12-25 (Category `place`); waits for the place documents. |
| District documents | To be written and found through Capital Area lines. |
| Budō ban | When the occupation-era ban on mandated budō in schools ended is not ruled; BI56 does not state a year. |
| Moral education ban | When the occupation-era ban on moral education ended is not ruled; BI29 does not state a year. |
| BI51 and BI52 Law Effects | Cameron wants rows for both treaty motions (2026-12-16). Claude drafted LW136 to LW139 and Cameron approved them with edits (2026-12-16): Chamber of Commerce ±5 and Agricultural Cooperatives ±10 (BI51 pass: Agricultural +10, Our Traditional Society +2, Fisheries +2, Innovation −2, Chamber −5; BI52 pass: Innovation +3, Chamber +5, Financial +2, Agricultural −10, Fisheries −2, Our Traditional Society −2; failures the opposite sign, with Chamber and Agricultural at the same size and the rest at 1). |
| BI15 university name | Settled 2026-12-16: "Yezo National University" replaces the real name in six BI15 cue cells. |

## 9. Log

| Date | Entry |
|---|---|
| 2026-12-07 | Rulings of 2026-12-06 and 2026-12-07 recorded from Cameron's "CoP Canon Rulings" document. Content Batch Q imported under them: 98 Library documents (50 laws, 22 records, 25 organizations, "Yezo at a Glance"), 47 venue lines, three Codex headings, and Cameron's BI19 and BI23 wording. |
| 2026-12-09 | Song documents LD145 to LD161 imported from Cameron's Yezo Song Lyrics Compendium, with Yezo as エゾ in the Japanese lyrics and the ね3 concert video on LD152. |
| 2026-12-14 | Ruling recorded: Chinese boats may be named outright and opponents may say "shadow fleet" (section 3), from the BI53 Hokkaidō Uni Promotion Act package. |
| 2026-12-14 | Ruling recorded from the BI54 package question: the Yezo Heritage Party (the governing party, led by the Prime Minister) can still vote against bills on the floor; BI54 has it opposed. |
| 2026-12-14 | YHP written as Neutral on BI55 (Northern Hokkaido Joint Waste Service Act) is approved by Cameron. |
| 2026-12-16 | Section 10 added: the Rishiri, Rebun and Wakkanai route facts, Samui Waves Transit G.K., the 1980 and 2006 ferry acts, the Chishima Islands Caucus and the Ōma spelling ruling, from Cameron's BI61 answers, plus the draft BI61 to BI68 bill table. |
| 2026-12-16 | Ruling recorded: occupation forces banned mandated budō in schools (section 2), from the BI56 canon question. |
| 2026-12-16 | From the BI01–BI52 review: the Ainu Community Council opposes greater cohesion with Japan (reason for BI41's −2); occupation forces also banned moral education in Yezo schools (BI29); BI18's Five Point Independents becomes Neutral with the 4-1-0 split kept; BI51 and BI52 get Law Effects rows (contents open). Placeholders and cost ranges approved as drafts, not canon. |

## 10. Bills, routes, companies and economy facts (added 2026-12-16)

Facts Cameron gave while answering the BI61 knowledge questions (2026-12-16) are **confirmed**. Facts taken from the BI53 to BI68 content packages, or inferred from bill text, are **draft**: they are used in game text but wait for Cameron's check.

### Rishiri, Rebun and the Wakkanai routes (confirmed, BI61)

| Item | Ruling |
|---|---|
| Ports | Wakkanai, Oshidomari (Rishiri), Kafuka (Rebun); Kutsugata on Rishiri is a fourth terminal |
| Crossings | Wakkanai to Oshidomari about 100 minutes, Wakkanai to Kafuka about 115, Oshidomari to Kafuka about 45; two or three round trips a day each way |
| Air | Rishiri Airport flies daily to Sapporo's Okadama Airport. Rebun's scheduled flights to Wakkanai stopped in 2003, so there are no Wakkanai-island flights. The BI61 text says "ferry sailings between Wakkanai and the islands, and the air link from Rishiri to Sapporo" |
| Operator | Samui Waves Transit G.K. |
| Geography | Rishiri and Rebun belong to Hokkaidō, not Chishima. The Port of Wakkanai ("ferries to Rishiri and Rebun") is in the Places tab |
| Names | Both names are Ainu: Rishiri means "high island", Rebun comes from a word meaning "island in the open sea". Use them as place names only |
| Island economy | Tourism and marine products, mainly sea urchin and kelp. A lost sailing means urchin that misses the buyer's day, kelp waiting on the pier, a slipped patient transfer (on Rebun the boat is the only way out), students and teachers stranded, and cancelled inn bookings |
| Subsidy | 50,000円 per rider on the guaranteed routes |
| Earlier acts | 1980 Ferries Privatization Act (passed); 2006 Outer Islands Connections Act (failed) |
| Rival voice | The Chishima Islands Caucus (does not cover Rishiri and Rebun); Okushiri is the example of another island that would ask for the same terms |
| People | Sora Kudo (VI19), Ferry Captain; Saya Shimabuku (VI51), Islander Elder. A quotable islander line: "With over 100,000,000円 spent on plans since I was born we could have a private plane by now." |
| Care | Ainu fishing families sit on the Fisheries Cooperative board: treat respectfully and never make them the face of the subsidy. The 1993 Okushiri earthquake and the 1954 Toya Maru disaster are real tragedies and are not used in bill lines |

### Bills BI61 to BI68 (draft, from the content package)

| Bill | Sponsor | What the text says | Places and organizations named |
|---|---|---|---|
| BI61 Rishiri and Rebun Island Lifeline | Frontier | Guaranteed weekly ferry schedule plus the Rishiri to Sapporo air link; subsidy where routes lose money; the ministry sets the schedule and the national budget pays | see above |
| BI62 Sarobetsu Wetland Reclamation | Keizaijiyuutou | Dairy farms may drain defined parcels for pasture; state fund for ditches and fences; ministry reviews each parcel against a drainage standard | Sarobetsu wetland |
| BI63 Port Security and Foreign Vessel Inspection | Frontier | Ports and the Coast Guard may board, inspect and hold foreign-flagged ships; a port fund compensates shippers after a two-day detention | Yezo's ports, Coast Guard |
| BI64 Foreign Port Operator Lease | Keizaijiyuutou | Container and bulk terminals leased to overseas operators for up to thirty years for cranes, berths and dredging; terminal workers keep jobs for two years | Yezo's terminals |
| BI65 Corporate Farmland Ownership | Keizaijiyuutou | Registered corporations may own up to a fixed area of farmland; they must farm it for ten years and report yields to the prefecture | farm cooperatives |
| BI66 Port Operations Public Corporation | Heritage (PT02) | Ishikari Bay's New Port goes under a public corporation that owns the terminals and sets berth fees; private operators bought out over five years | Ishikari Bay |
| BI67 Ōma and Mutsu Bay Harbor Safety Grants | Country Initiative | Five years of grants for breakwater repairs, harbor lighting and a rescue boat per fishing harbor; yearly loss reports to the coast guard | Ōma, Mutsu Bay |
| BI68 Towada Seasonal Agricultural Worker Visa | Keizaijiyuutou | One-season visa for foreign pickers in Towada's apple and garlic harvest; wage floor, inspected housing, local vacancies posted first | Towada |

Spelling ruling (2026-12-16): write **Ōma** with the macron everywhere, including BI67's name.

### Still open (ask before use)

| Item | Question |
|---|---|
| 1980 Ferries Privatization Act | Did it sell the routes to private operators? Lines say it "left the routes to the market"; confirm |
| Commuter Committee on BI61 | Scored as a winner; urban riders could split |
| BI62 to BI68 places and companies | Real-world check and lore (operators, local organizations, precedents) wait for Cameron's six answers per bill |

## 11. Canon Questions answers approved (2026-12-16)

Cameron approved items 1 to 5 of the BI53 to BI68 Canon Questions workbook ("1-5 approved").

- The 14 placeholder firm names in that workbook's Placeholders tab stand as written (no game text changed; they were already in use).
- The draft cost ranges (Cost Ranges tab) are approved as reference for writing lines. They assume ¥150 per US dollar, a 10% consumption tax and about 150,000 Hokkaidō junior-high students. Treat them as ranges, not exact prices.
- BI53: Taxpayers' Alliance (BO23) gains +2 when the Act passes (LW104) and loses 1 when it fails (LW105).
- BI57: VQ1301 now belongs to VI123 (a District construction worker) in his own voice; ST371 moved from VI179 to VI123.
- Not yet ruled: the year the budō ban ended (item 5 had no year given). Keep lines free of that year until Cameron names it.

## 12. The Aomori Coastal Town Coalition (Cameron, 2026-12-17)

- **Name:** 青森県沿岸都市連合 (English: Aomori Coastal Town Coalition). It is not one of the 32 organizations (not a Boosters row); its accuser tracks the Fisheries Cooperative (BO07).
- **Towns it speaks for:** Hachinohe, Rokkasho, Yomogita, Sotogahama, Imabetsu and Ōmagoshi.
- **Representative:** Umi Sorazami (空座見海), Lobbyist, Aomori Coastal Town Coalition: visitor VI195, opponent OP135 and accuser AC65. Her gender is not stated (the Opponents Gender cell is blank).
- **The chain** is for every protagonist; declining the sponsor decision counts as passing. BI69 (Coastal Shoreline Restoration Act, sponsored by Butsutou) falls short at 47 Yes of 101.

## 13. Nanbu Myōtangaki Collective (Cameron, 2026-12-18)

- Myōtangaki is about **persimmons**: the Nanbu Myōtangaki Collective (owner Fey Ishigani, VI197) grows and sells persimmons. VI197's questions now say so.

## 14. The passenger ferry topic (Cameron, 2026-12-23)

- The island in the ferry topic (TP44, LV185) is **Kunashiri Island**, in Chishima prefecture. It is not one of BI61's islands (Rishiri and Rebun).
- **A boat runs to Kunashiri today, without a dependable timetable (Cameron, 2026-12-24).** The topic is about making it regular, so BI09's lines about "the ferry to Kunashiri" and the topic's lines both stand.

## 15. What to call the government (Cameron, 2026-12-24)

Do not write "the state" for the government of Yezo. Write **"the national government"** or **"the government of Yezo"** ("the government" on a second mention; "government-paid", "a national fund"). It stays only where it means something else: "head of state", "symbol of the state", "separation of religion and state", "a police state", "a state of mind". The export warns about it.

## 16. Two party positions that look inconsistent and are not (Cameron, 2026-12-24)

- **Country Initiative (PT06)** opposes public spending, with an exception: **care, family and harbor spending**. Its support for BI32, BI47, BI67, BI71, BI73 and BI74 stands on that. (BI45, university research funding, is not plainly covered: open.)
- **Keizaijiyuutou (PT05)** opposes wiretaps (BI16) because they are **intrusive**; facial-recognition cameras (BI48) and emergency decrees (BI18) are **passive**, so it can back those.

## 17. Two amendments and two votes (Cameron, 2026-12-24)

- **BI01, amended:** Ainu stays co-official in willing municipalities; only the ancestral land claims process goes.
- **BI08, amended:** a **smaller** consumption tax increase with a tax on the largest incomes beside it (not in its place). No rate is named.
- **BI62:** Butsutou **opposes** draining the Sarobetsu wetland, 2 Aye, 14 Nay, 3 abstaining. The bill now fails on its own (47 Ayes; it passed with 54). Its amended seats (6 / 9 / 4) are Claude's draft.
- **BI63:** Yezo Heritage Party **supports** inspecting foreign ships, 9 Aye, 4 Nay, 1 abstaining. The bill still fails on its own (49 Ayes). Its amended seats (8 / 3 / 3) are Claude's draft.

## 18. Party positions on topics (Cameron, 2026-12-24)

Cameron answered the 20 guesses that took a side. Sixteen stand as drafted: Country Initiative on TP02, TP22, TP39 and TP58 (Opposed), TP38 and TP61 (Supportive); Five Point Independents on TP04, TP06, TP20 and TP23 (Supportive), TP45 (Opposed); Yezo Heritage Party on TP14 (Opposed) and TP34 (Supportive); Frontier Party on TP39 (Supportive); Keizaijiyuutou on TP47 (Supportive) and TP63 (Opposed). Four changed:

| Topic | Party | Position | Why |
|---|---|---|---|
| TP02 Open Play in Neighborhood Parks | Butsutou | Supportive | It stays friendly to families; local communities can discuss and settle any specific issues among themselves. |
| TP41 Who Pays for Harbor Dredging | Butsutou | Neutral | No reason given. |
| TP42 Limits on Students' Part-Time Work | Yezo Heritage Party | Opposed | It wants unlimited hours in traditional crafts, agriculture, fisheries and the like, and a carve-out for Ainu students in Ainu businesses or shops. |
| TP62 Shared Harvest Crews and Farm-Stay Workers | Five Point Independents | Neutral | No reason given. |

## 19. Two amended laws and two party positions (Cameron, 2026-12-24)

| What | Ruling |
|---|---|
| BI06 as amended | A worker may bring family only after five years, and the amendment is for seasonal work only. |
| BI58 as amended | The rule on Yezo-sourced materials ends with the repeal. |
| Butsutou on TP67 and TP70 | Neutral, because it wants the terms agreed with the Ainu community first. |
| Country Initiative on TP54 | Stays Opposed: the payment has no test of need and no limit. |

## 20. Japan–Yezo alignment and the Tokyo trips (Cameron, 2026-12-24)

Everything a topic describes is a **proposal members argue about**. None of it has happened in Yezo.

| Subject | Ruling |
|---|---|
| Ayane Kirihara (桐原彩音), Senior Liaison, Government of Japan | Approved: name, characters and post. She is also an opponent in the Tokyo debates. She never says what she thinks of unification; she may press either side on facts and on Japan's interests. |
| TP71 Unification with Japan | By a vote of both peoples on the same day, after a joint convention where Yezo holds half the seats. The Ainu reserved seats are the main objection. |
| TP72 Unified Court of Appeals | Equal seats from both supreme courts, cross-strait cases only, constitutional questions stay with Yezo's supreme court, a five-year trial. |
| TP73 Japanese requirements and multilingual counters | The matched promise and a small school pilot stand. **No exact figures** ("four percent of the week"). |
| TP77 One cargo tag | The tag and a proposed cold-cargo pilot through Hakodate stand. **No past trial.** |
| TP78 Shared rescue pennant | As written: under each country's flag, pooled patrols and fish surveys, rescue desks in Hakodate and Aomori, no right to board. |
| TP79 A seat on yen policy | As written: a voting seat, matched bank rules, shared inspections. |
| TP74, TP75, TP76 (Kenshin); TP80, TP81, TP82 (Arata); TP83, TP84, TP85 (Jyurou) | Approved for the later build. |
| TP86, TP87 (the extremes) | Approved. **No past trial** (the "one in nine" lines go). |
| BI75 Strategic Disentanglement Act | Proposed by Keizaijiyuutou. Starts at 45 Aye, 43 Nay, 13 abstaining. |
| BI76 Strategic Conformity Act | Proposed by Country Initiative. Starts at **43 Aye, 46 Nay, 12 abstaining**: the Frontier Party is Neutral and splits 13 / 8 / 6; the other parties stay as drafted. |
| Moment MO031 | The Tokyo speech is **critical of how Yezo is handling the northern islands** at that time. (Yezo holds all the islands.) |
| Moments between governments | The leaders' walk in Ōdōri Park, the Aomori squid boats held in Iwate and the patrol lights near Ōma all stay. |
| Tokyo sites | Japanese Parliament, Japan–Yezo Correspondents Headquarters (日エゾ記者本部), Bilateral Alignment Caucus (両国協調議員連盟), Tokyo Station. |
| Tokyo gifts | All eight were approved at the drafted prices; cut later the same day to two for each city (section 21). |

## 21. The five regions (2026-12-24)

The content team's package reports these as Cameron's answers: all 25 topics stay; the local characters debate; the party ranges on the five bars stay as drafted; real disputes may be named, but no real person, party, company or political label.

**Confirmed by Cameron, 2026-12-24 (popup answers):**

| Subject | Ruling |
|---|---|
| US bases today | Yezo pays a share of their upkeep; its courts cannot try off-duty offenses by US personnel; there is no limit on night flights; nobody keeps a record of late flights |
| Chips today | The plants in Chitose and Tomakomai make ordinary chips, many sold to China. No plant in Yezo can make advanced chips without tools the USA controls |
| Muroran and Eniwa | Muroran has a copper refinery that buys Peruvian ore; the rare earths finishing plant there is a proposal. Eniwa has small makers of medical devices |
| Bank branches | About forty towns in Yezo have no branch. **No real town is named** as having lost its bank |
| Boats without names | They enter Yezo's waters off Nemuro and Kushiro and cut about thirty nets a season. China once identified one owner and paid |
| The Ethics Office | That it lacks staff is a **critic's claim** made in debate, not a fact |
| Provision numbers | Speakers keep citing them. What each number means is approved: `design/review/PROVISIONS_FIVE_CITIES_2026-12-24.md` |
| Figures inside the proposals | Kept: 40 protected names, 400 chip jobs, 200 graduates, 40 more investigators |
| Trip stories and news | All stay, including the odd contract in the coalition's own ministry, the Tomakomai offers, the base truck, the spill in Peru and the lender in Sapporo |
| Japanese names | The five city characters and all twenty sites are approved |

**Rulings (Cameron, 2026-12-24):** the cities open two weeks apart in this order: Tokyo, Washington, Lima, Singapore, Rome, Beijing. Each city has two gifts. The city's own character is the main one in every room there except the press rooms.

**Approved (Cameron, 2026-12-24):** the names, titles and looks of the 42 new people in the cities (Area Characters tab, VEN16 to VEN57). **The looks follow the pictures since 2026-12-26** (Cameron: the description is changed to match the picture, for every character without a description of his own).

**Wording (Cameron, 2026-12-24):** never "base towns". Say "communities that host US military bases", and never assume that the player's own district hosts one.

## 22. Older open drafts settled (Cameron, 2026-12-24)

| Subject | Ruling |
|---|---|
| Ainu co-management (TP67) | Stays, as a proposal. No joint board exists today |
| Ainu rangers and craft label (TP68, TP69) | Approved |
| Ainu-language radio (TP70) | **A full hour twice a week, hosted by elderly Ainu speakers.** The topic is about training younger reporters to join and follow them |
| Rokkasho (TP49) | The nuclear fuel facility exists; it is over budget and still debated |
| Amendments to BI71 to BI74 | Their gaps stay: they are honest weak points to argue about |
| BI74, amended | A hospital that chooses direct hiring still pays on the hospital's pay scale |
| Twelve organization members (OP136 to OP147) | Names approved |
| Question Themes | The mapping of themes to organizations is accepted as it is |

## 23. The twelve donor groups (Cameron, 2026-12-24)

A donor group is a group of businesses that gains from a law passed when an alignment bar stood at an extreme, and gives money every week. Cameron chose each name in popups.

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

**The emergency motion.** When a bar comes back to 50 while its extreme law is in force, the government tables an emergency motion to overturn the law. The Prime Minister announces it, the whip works the member, and the house votes with no floor debate. It always passes, with few Nays and abstentions. Donor groups are shown by name only, with no English explanation.

## 24. Tokyo's two trips and the four countries' extremes (Cameron, 2026-12-25)

| Subject | Ruling |
|---|---|
| A common food market (TP80) | Country Initiative is **Supportive** |
| Floor time (TP83) | Five Point Independents are **Supportive**: they support the open debate process |
| Figures in the laws | **None** for the dollar limit (BI77), the ore limit (BI79), the ferry fund (BI75) or the workshop fund (BI82) |
| The arms supplier (BI77) | Stays unnamed |
| BI80, amended | The months kept out of free trade are **December to April**, when Yezo's greenhouses harvest |
| BI82, amended | Exempts workshops with **fewer than five employees** |
| European rules (BI81) | Yezo follows about eleven hundred of them, and the Assembly voted on none |
| Wording | **"Craftspeople"**, not "makers". A named trade keeps its name: a jam maker, a pump maker |
| Manners | Minister Naizen is quiet and patient. Minister Resu is loud and warm. Speaker Namu is decisive and intentional (changed the same day; before, quick with a pencil and strict about time) |

**Facts approved.** *USA:* a crate waits nine days between two inspections at Tomakomai; the two countries' forms share 31 of 40 questions; the Assembly passes about 90 laws a year; government software comes from one American company; the stove rule was written after a fire; the USA borrowed a Yezo laboratory's 1998 roof-ice standard; there is a bakery by a base gate near Misawa; a farmer logs flights and the Ministry of War says it has no record. *Peru:* more than half of Yezo's copper ore comes from Peru; the Muroran refinery employs about 900 and once had nine days of ore left; a third of old copper wire goes to landfill; about 300 heated greenhouses stand in eleven towns, Mukawa and Biratori among them; the squid catch per boat has fallen for six years; a clinic's nursing post has been empty for two winters; a company staked a mine near a village before asking; there is a shop called Lima in Hakodate. *Italy:* four craftspeople in five sell only at home, and about 400 firms export; the food form has eleven pages, six of which apply to nothing in Yezo; sixty people a year are hurt on unguarded machines; eleven inspectors cover nine thousand workshops; no rule stops anyone from selling a customer's address or a patient's file; a worker in Kushiro was hurt on a press; a driver works fourteen hours a day. *Committee trips:* Wakkanai harbor police released a suspect before the report was typed; a youth center needs a boiler; there are eleven cross-strait cases by Japan's count and four by Yezo's; four towns in Japan refused a released person; Japan's co-ops have feed for nineteen days; Japan's last dam guarantee was used in full; an apple grower in Itayanagi sells to Tokyo; a radio host in Noheji asks who has met Jyurou.

**The city people follow their pictures (Cameron, 2026-12-25).** Lin Yuxuan (China) is a **woman**, written **林雨萱** in Japanese. Singapore's liaison is a man, **Yū Teo** (ユウ・テオ), and no longer Adeline Teo. In Tokyo, the gallery regular is a man, **Nobuo Tadokoro** (田所信夫), and Mitsuko Iwasa is now **Mitsuo Iwasa** (岩佐光夫), a tea delivery driver.

## 25. China's and Singapore's extremes, the emergency motions and the echoes (Cameron, 2026-12-25)

| Subject | Ruling |
|---|---|
| BI83, China Exposure Reduction Act | **No figure** for the "set share"; opponents may press on it |
| BI84 and BI85 | Both fail as written and as amended (37 and 44 Aye), as intended |
| BI86, amended | Also drops the rule that applies unless the Assembly objects |
| Emergency motions | **Prime Minister Rono moves all twelve**, for the Yezo Heritage Party. Nothing already built is torn down: contracts run out, licenses stay good, the Muroran recycling plant and the cold-town data centers stay open. When BI92 passes, the two joint offices with Peru close |
| Country Initiative on the motions | Mostly Nay on ending the six laws that stepped back from a country; Aye on ending those that moved closer, except with Japan, where it is mostly Nay on both |
| Large follow-ups | All stand: emergency powers in a storm (BI18), a harmless two-day stop at Tomari (BI24), the Tomakomai casino in a temporary hall (BI25), a day without the national sign-in (BI33). Each belongs only to a game where that bill had that result |
| Relatives and past jobs of Area Characters | Those named in their lines are canon |
| Topics | A topic's lines play only while its level is open to the player |

**China.** Fifty days of rare earths in stock, sixty to replace a supplier; nineteen port cranes run on one Chinese maker's software and one password; nine in ten ambulance motors, two in five port payments and a third of the seafood depend on China; four port leases are held by firms controlled from China; four plants with 11,000 jobs use American tools; a crate takes six signatures and nine days; the ports once ran by hand for eleven hours in a storm.

**Singapore.** Thirty-one of forty agencies keep their files there; twelve faults in six years, one of them made public; three of the last nineteen public computer systems opened on time; a court order takes sixty days to reach a file there; public contracts draw one and a half bids on average; a building permit takes 9 days in Sapporo, 30 in Aomori and 51 in Wakkanai; the contract rules fill 400 pages; two gifts to officials were declared last year.

**The motions.** Rono has a bad knee and is on friendly terms with the Japanese minister; Rono and the Government of China exchanged fourteen letters about scallops; the harbormaster of Tomakomai makes haskap jam; one clerk runs the joint office with Peru in Sapporo.

**Yezo today.** The constitution has a stray comma; party leaders are chosen by a few elders in a side room; minimum pay differs across the strait; universities need the ministry's approval to buy equipment; Kunashiri has a lighthouse keeper; the hosts of the Ainu radio hour joke about their age.

## 26. Library pages, places and the Sapporo Stage (Cameron, 2026-12-25)

| Subject | Ruling |
|---|---|
| Emergency motions (BI87 to BI98) | Each has a Library page that says which law it ended. No vote influence cues, because a flip cannot happen. Whip lines are optional; the general lines serve |
| BI51 and BI52 | Each has a law page. LD28 stays as the history of the CPTPP |
| Place pages | The four districts and 20 landmarks are open in the game. District pages are found through Capital Area lines |
| Lake Towada | The border between Yezo and Japan crosses the lake |
| Ishikari Bay New Port | Much of the heating in Sapporo depends on the Yezo Gas terminal there |
| The Winter Crane (VEN08, Fuyudzuru Fujiwara) | Is a dancer, and a man |
| Akahime (VEN05), Zenbō (VEN04), the Celtic Collective (VEN09) | Musicians. **Not approved:** that Akahime sings, that Zenbō sings, that the Collective plays fiddles |
| Ainu subjects | Approved: the sturgeon as master of the Ishikari River (the shrine's page), the Ainu-language radio hour live, and upopo singing |
| Sapporo Stage | The first 12 months only. A yearly festival needs a row for each year |
| Japanese names of the districts, places and Stage events | The content team's; for Cameron to check |

## 27. The look of the cities abroad (Cameron, 2026-12-25)

| Subject | Ruling |
|---|---|
| During a visit | The city's look fully replaces the player's own style, on every screen. The player's style comes back in Sapporo |
| A city's look at home (2026-12-27) | Free, once alignment with its country reaches 100. A surprise: nothing tells of it before it is earned (Cameron, 2026-12-27). During any visit the visited city's look still takes over |
| What it never changes | Card fronts and backs, rules, numbers, wording, party colors, which facts a screen shows |
| Home base | The city map |
| Signs | Large Japanese or Chinese signs are allowed in the cities only (a place's own name beside its English one) |
| Pictures | The mock-ups' drawings are used now; a painted file with the same name replaces one later |
| Battle figures | Two layouts are compared, chest-up and full |

## 28. Names and genders (Cameron, 2026-12-26)

| Subject | Ruling |
|---|---|
| SF08, Media Spokesperson | Is Nesakyu Suzuki (鈴木ねさきゅ, the first name in hiragana). Aoi Suzuki (鈴木葵) is CA06, the hospitality clerk, and another person |
| Men | CB45 Sione Maivia, CB55 Teppei Māhoe, CB58 Jun Kishimoto, CB59 Ken Ogiwara, CB69 Jikai Doi, DI83 Shigeo Tabuchi, DI85 Soranari Chiba, DI86 Mitsumi Oda, VEN02 Marcus Yutonosona |
| Women | CB46 Sumika Ueno, CB56 Raku Fukui, DI19 Usapte Kamei, DI21 Konrusan Mizushima (also VI191), DI50 Sachiko Wakabayashi, DI64 Noriko Sugita, DI84 Amami Sataka |
| Women (names are right) | VI41 Tomoya Harada, VI52 Kenji Aizawa, VI60 Sannyoaino Masanori, CB05 Takumi Hamada, CB38 Yuma Kuwabara, DI08 Haruo Takagi |
| Men (names are right) | VI32 Yoshiko Tanabe (the Party Elder), VI58 Fumiko Daidoji, VI78 Yui Machida, VI116 Mayumi Hayashi, CB53 Shoko Mizuguchi, DI26 Akari Toda |
| They | DI02 Fuyuka Miyazaki |
| VEN17, Keisuke Hatano | Is a wine reporter |
| VEN28, Caleb Thornbury | Is an international student from Australia |
| OP79 Sikanna Sapanipa, OP69 Pirkaike Tsuki | Wear the mouth tattoo of Ainu women |
| OP44 Kina Kewtum, OP96 Yakuwakka Yayarini (2026-12-30) | Kina is a woman, as drawn. Yakuwakka is a man, so the party keeps nine men and five women |
| VI190 | The spelling is Meridith Tanner |
| The National Assembly after the September 2018 election (2026-12-31) | 62 men and 39 women |
| Heritage of the 101 members (2026-12-31) | 60 Japanese, 11 Ainu, 7 Ainu-Japanese, 7 Chinese, 6 American, 6 Korean, 2 English, 1 American-Japanese, 1 Russian |
| Money in Yezo | Yen and US dollars are both in use |
| VI44, Katsu Mizuhara | Is a pastor who also keeps the campaign's money |
| Ages | When a picture and a written age clearly differ, the picture decides |

## 29. Elections and the street campaign (Cameron, 2026-12-26)

| Topic | Ruling |
|---|---|
| Proportional block members | Arata Ran and Jyurou Nishihara hold proportional block seats, and the committee can still select them for a single-member district |
| Rivals | A bank of rivals rises and falls in strength during the term, in districts and in proportional blocks. Five for each protagonist. Cameron named the parties (below); Claude drafts the names |
| Senkyokā Drive | The name of the campaign van's drive through the district (it was called Hand It Out) |
| Drive length | Each site is half an hour, and a drive rounds up to a whole hour: 1 hour is 2 sites, 2 hours is 4, 3 hours is 6. Each district has two areas of each length |
| Seats | The district is won by beating the strongest rival. A list seat needs a place in the top three of the six. These replace the fixed lines of 55 and 40 |
| Defunct parties | A few candidates still put the name of a party without seats to theirs: usually weak, rarely a threat |
| Pledges | The party names one; the player picks up to two more from bills not yet passed |
| The freeze | During the 12 campaign days no level built around a bill can start |
| The debate | Midway through the campaign, against the strongest rival of the day |
| Staying away from the debate | Costs 1 Momentum on Election Day |
| Van upgrades | 600,000円 and 1,200,000円 |

| Protagonist | The five rivals' parties |
|---|---|
| Kenshin Sako | Butsutou, Yezo Heritage Party, Keizaijiyuutou, Country Initiative, Liberal Democratic Monarchist Prosperity Party |
| Haru Yashi | Yezo Heritage Party, Keizaijiyuutou, Country Initiative, Socialist Party, People's Democratic Hope Party |
| Arata Ran | Frontier Party, Country Initiative, Butsutou, Yezo Heritage Party, Historical Revivalists |
| Jyurou Nishihara | Butsutou, Frontier Party, Keizaijiyuutou, Yezo Heritage Party, Global Fraternity Association |

## 30. What moves a country's bar (Cameron, 2026-12-26)

| Subject | Ruling |
|---|---|
| The semiconductor plant (TP35) | It would make **advanced** chips, so both countries care: in support USA +1 and China -1, in opposition USA -1 and China +1 |
| The surveillance cameras (BI48) | The cameras are by a **Chinese maker**: passed, China +1 and USA -1 |
| Workers from abroad (BI06 visas, BI68 Towada pickers, BI72 inn staff) | They come from Singapore, Peru, and other countries in Southeast Asia and Africa: passed, Singapore +1 and Peru +1 |
| The casino site (BI25, LV187, 2026-12-27) | Several lakeside sites are proposed. **Lake Utonai in Tomakomai** leads |
| The congestion toll (LV165, 2026-12-27) | It would cover **Chūō Ward in Sapporo** and the central streets around **Aomori Station in Aomori City** |
| Carbon storage (LV186, 2026-12-27) | Under Yezo's harbors in general; the player's own harbor is the one the town hall names |
| The currency reserves (TP114, 2026-12-26) | They are held **primarily in US dollars** today (Cameron, 2026-12-27; this replaces his ruling of December 24 that Yezo does not publish the split). The proposal requires **at least half in yen**. Butsutou, Country Initiative and the Five Point Independents support it; Yezo Heritage Party and Frontier Party are neutral; Keizaijiyuutou opposes it. **The amounts are in flux** (2026-12-27): no line states a fixed size, and characters may argue about how much is held |
| The patrols off Nemuro and Kushiro (TP113, 2026-12-27) | Yezo Heritage Party, Frontier Party and Country Initiative support them; Butsutou and the Five Point Independents are neutral; Keizaijiyuutou opposes them |
| Organizations on TP113 and TP114 (2026-12-27) | Confirmed as drafted. Patrols: the Fisheries Cooperative, Veterans' Association and Mayors' Network for; the Chamber of Commerce, Taxpayers' Alliance and Labor Federation against. Yen: the Agricultural Cooperatives, Small Business Owners' Association and Consumer Advocacy Network for; the Financial Industry Association, Chamber of Commerce and Innovation Society against |
| Word for the semiconductor plant (TP35) | **Fabricator**, not plant (2026-12-26) |
| Three rivals' names (2026-12-27) | RV05 Tadahiko Horinouchi, RV14 Shigemasa Tachikawa, RV20 Wataru Sakuraba, chosen by Cameron. The other 17 stay as drafted |

## 31. The political story, 2018 to 2024 (Cameron, 2026-12-27)

**Pending: none of it is in the game, by Cameron's ruling.** The list to work from, with six more beats, is `design/STORY_BEATS_PENDING.md`.

These replace the older note in section 1 that no minister changes after October 2018 are canon. Not in the game yet: `design/proposals/POLITICAL_STORY_PLAN_2026-12-27.md` is the plan, with the open questions.

| When | Ruling |
|---|---|
| November 2018 | Prime Minister Rono is taken down by a scandal: an Indonesian conglomerate, illegal donations, and Yezo funds funneled to certain beneficiaries. It is part of the manga, and Cameron will say more. It becomes events and decisions |
| Until a date in 2019 | Ichizaki Namu, leader of the Frontier Party, is Acting Prime Minister |
| A date in 2019 | Finance Minister Kitahime Haibi becomes Prime Minister of a coalition of the Frontier Party, Butsutou and the Five Point Independents. Kaya Ukor becomes Minister of Finance and Soma Umehori Minister of Government Administration. This lasts until the 2021 election |
| During the 2018 parliament | The Yezo Heritage Party splits into three parties. Members of Keizaijiyuutou defect to the Frontier Party |
| From the 2021 election | Results are decided in the game, by a new system tied to the election, the parties' strengths and popular sentiment |
| After the 2021 election | Ayala Taiyounokage forms a party called Yezo Vitality. Kagami Taiyounokage, former Finance Minister and member of the Five Point Independents, re-enters parliament. More geopolitical and Unification story beats follow, but none forces a change to the roster |
| New members | Up to 20 in total, cycled in at the 2021 and 2024 elections |
| The three Heritage parties | A **rump Yezo Heritage Party led by Rono**; a more **Ainu nationalist, conservative** party, in effect a parallel to Country Initiative; and a more **egalitarian Ainu interests** party, in effect a parallel to the Frontier Party. None of the three is naturally the same as another on the issues |
| Values of all twenty parties | Sent by Cameron on 2026-12-27: `design/reference/party_values_all.tsv`. The six parties of today are the same as in the game. Among the new rows, **First Heritage Alliance** (FHA) and **Democracy Reform Club** (DRC) are the Ainu nationalist and the egalitarian Ainu party (confirmed by Cameron, 2026-12-27) |
| Who goes where | Cameron's list of all 101 members: `design/reference/members_story.tsv` |
| To First Heritage Alliance (4) | Siatuy Sanota (leader), Yakuwakka Yayarini, Minami Okirasnunipa, Pirkaike Tsuki |
| To Democracy Reform Club (4) | Koyki Kurasno (leader; a former admiral), Seta Anramasu, Sikanna Sapanipa, Kisar Masayoshi |
| Stay in the Yezo Heritage Party (6) | Aki Rono (leader), Ani Aman, Aptoas Ahun, Kina Kewtum, Keu Shibatani, Tsukuhito Keri |
| From Keizaijiyuutou to the Frontier Party (8) | Walter Peard, Isoroku Adams, Yoshida Cho, Barclay Brigham, Donald Shibata, Kiyabu Waritai, Shiba Momoe, Yoshimura Hideko |
| "Hamasaki's Rebels" (6, Keizaijiyuutou) | Kenta Hamasaki, Masayoshi Sera, Gavin Ronaldson, Gorou Kon, Miho Shingumi, Namgung Ryung. They stay in the party as a faction that can break with its leader |
| The old Liberal Party | Tama Tsujikonō led it before it merged with the Frontier Party; Tae-jun Jung was a member |
| Yezo Vitality | New and of a different type: a more modernist, progressive party, not a copy of the Five Point Independents |
| How seats are won | Single-member districts, then a proportional allotment to match the nationwide party vote. Capping how far each party can grow can make sense in that system (LD21: 57 district seats, 34 proportional, 10 Ainu quota) |

## 32. Yezo in October 2018 (Cameron, 2026-12-27)

| Subject | Ruling |
|---|---|
| The CPTPP | **Signed in March 2018, not ratified.** The amendment (BI51) lets the Prime Minister decline to *ratify* if Australia ratifies first |
| The Iburi earthquake | **September 2018.** An ongoing political issue in Tomakomai and Sapporo; the story for Haru Yashi and Arata Ran waits in `design/STORY_BEATS_PENDING.md` |
| Port leases | The four leases held by firms controlled from China are for single berths or yards. Running a whole terminal, for up to thirty years, is what the Foreign Port Operator Lease Act (BI64) would allow |
| The compendium's Library pages (LD340 to LD368) | All are found by overhearing a line; none is open from the start. Their text is still a draft |
| The Coast Guard and foreign boats | It boards them **at sea under authorized circumstances, and otherwise mainly at port** |

**Open:** whether Rokkasho ran over its budget. The pages leave it out.

## 33. District casework (Cameron, 2026-12-27)

| Subject | Ruling |
|---|---|
| Gifts and paying for constituents' events | Lawful and ordinary for families, clubs, schools, and community groups. **Only paying for a private business's event is potentially unlawful** (the Chamber of Commerce, or a company that asks for a gift or money for a private event), so only those choices can bring claim H15 |
| Recall | The rule against recall and early elections covers **the National Assembly only**. A mayor may be recalled, and a town council may vote no confidence in one |
| Prices and frequency | Casework asks for 30,000円 at most, and is about one in three of the chance events at the District office |

**Open:** whether the wartime memorial (T17, I01) and the harassment stories (B20, D12) belong in the game. The 100 ideas are sorted in `design/review/CASEWORK_AND_IDEAS_2026-12-27.xlsx`; none is approved to build.

## 34. What the legislature is called (Cameron, 2026-12-28)

The two approved terms are **Parliament** and **(the) National Assembly**. Never "the House" or "this House". The short form "the Assembly" (about 900 places) stays (Cameron, 2026-12-28). **On the floor, Ichizaki Namu is "Speaker Namu"**: the Speaker leads the floor proceedings of Parliament, so a floor vote shows that post and not President of the National Assembly (Cameron, 2026-12-28).

## 35. Shōtengai (Cameron, 2026-12-29)

A shōtengai is called a **shōtengai** or a **shopping street**, never an "arcade". The rule is for Yezo; the shops in a foreign train station are not a shōtengai.

## 36. Local groups (Cameron, 2026-12-29)

Names he approved or wrote in the voice pilot. A person who walks in may come from one of these. A place in brackets is where the group belongs; the others may appear anywhere. All 70 are in the workbook's **Local Groups** tab (2026-12-29).

| Speaks for | Local groups |
|---|---|
| Mayors' Network | Vibrant Villages Alliance; Ryūhyō Mayors Collective (Wakkanai); Shimokita Mayors' Association (Mutsu) |
| Neighborhood Associations | Snow and Lantern Committee; Early Sun Neighbors (Wakkanai); Pacific Winds Neighbors (Tomakomai); Zenibako Shore Neighborhood Association (Teine); Tanabu Lantern Street Association (Mutsu) |
| Fisheries Cooperative | Hokki Boats Co-op (Tomakomai); Ishikari Salmon Run Co-op (Ishikari); Ōma Tuna Boats Circle (Ōma); Tairyō Banner Fishers' Co-op; Sōya Kombu and Scallop Collective (Wakkanai) |
| Labor Federation | Dawn Breakers Work Club; Yezo Rail Station Workers' Local 14 (Wakkanai); Dock and Paper Workers' Local 54 (Tomakomai); Warehouse Workers' Local 4 (Ishikari); Temporary Site Workers' Local 24 (Rokkasho) |
| Agricultural Cooperatives | First Furrow Growers' Circle; Yūfutsu Plain Growers' Co-op (Tomakomai); Teine Market Gardeners' Co-op (Teine); Towada Garlic and Nagaimo Growers (Towada) |
| Students United | Wakkanai Northern College Student Council (Wakkanai); Tomakomai Pacific University Student Council (Tomakomai); Teine Institute of Technology Student Council (Teine); Towada Veterinary College Student Council (Towada) |
| Family Network | First Snow Parents' Club; Cape Winds Family Club (Wakkanai); Harbor Winds Family Club (Tomakomai); Hillside Winds Family Club (Teine); Bay Winds Family Club (Mutsu) |
| Yezo Artisans Guild | Shōwa Shokunin Society |
| Commuter Committee | Midnight Train Riders' Club; Sōya Line Riders' Club (Wakkanai); Harbor Light Riders' Club (Tomakomai); Zenibako Platform Riders' Club (Teine); Ōminato Line Riders' Club (Mutsu) |
| Our Traditional Society | Winter Hearth Society |
| Innovation Society | Sapporo Innovation Space |
| Buddhist Temples Association | Dharma Bell Relief Kitchen |
| Shrine Association | Shrine Volunteers Community |
| Care and Welfare Council | Ochazuke Meal Club; Gentle Hands and Warm Miso Caregivers (Wakkanai); Cityside Health and Welfare Support Group (Teine); Barrier-Free Living Network; Seaside Engawa Day Center (Tomakomai); Shimokita Kotatsu Care Network (Mutsu) |
| Veterans' Association | Dogs of Service Collaborative; Cape Sōya Veterans' Hall Committee (Wakkanai); Misawa Flight Line Veterans (Misawa); Mess Hall Curry Society |
| Small Business Owners' Association | Shōtengai Shopkeepers Society; Okami Association; Tomakomai Tides Market Shopkeepers (Tomakomai); Benten Street Shopkeepers' Club (Ishikari); Wakkanai Central Shōtengai Association (Wakkanai); Towada Asaichi Vendors' Association (Towada) |
| Consumer Advocacy Network | Label Transparency Collective; Fine Print Readers' Circle |
| Urban Neighborhood Alliance | Seven Colors Kitchens; Shirakabacho Tenants' Association (Tomakomai); Shin River Residents (Teine) |
| Rural Revitalization Council | Akiya Revival Association; Cape and Islands Revival Network (Wakkanai); Tarumae Foothill Revival Club (Tomakomai); Sapporo Boundary Hills Network (Ishikari); Shimokita Homecoming Club (Mutsu) |
| Taxpayers' Alliance | Red Pencil Committee; Soroban Ledger Society |
| Financial Industry Association | Overnight Exchange Traders' Alliance |

**Turned down:** Three Bells Neighborhood Association and Elevator Neighbors' Forum. Yezo Rail is the public corporation already in the workbook, not a new company.

## 37. No counties (Cameron, 2026-12-29)

Yezo has no counties. Write prefecture, sub-prefecture, city, town, or village. "District" is for a political geography, such as the constituency a member stands for. The Library page on the Mayors' Network (LD136) keeps its "leagues of cities and counties", because it speaks of the United States.

## 38. The Alliance Caucus building in Washington (Cameron, 2026-12-29)

The building of the Yezo–USA Alliance Caucus in Washington, D.C. (VN17) was originally built to coordinate the American occupation and development of Yezo, until closer eyes were warranted after the Soviet Union withdrew.
