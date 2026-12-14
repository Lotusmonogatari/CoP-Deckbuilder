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
| Head of state | The Emperor of Japan, as "symbol of the state" in the same way as in Japan. The Prime Minister is head of government. |
| Era names | Shōwa to 1989-01-07; Heisei from 1989-01-08; Reiwa (令和) from 19.05.01. The 2019 abdication carries over. |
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
| Foreign forces | US forces are stationed in Yezo (for example Misawa). BI19 adds consultations and exercises with **no new** permanent bases. | BI19's description, Case For and "Flipped to Pass" cue say "no new permanent bases", "without adding permanent bases" and "hosting more bases" (Batch Q). Stage Questions S11 and S2585 and the Base Burden theme already assume bases exist. |

## 4. Economy

| Topic | Ruling |
|---|---|
| Yezo Rail | A public corporation under the Ministry of Government Administration. |
| Energy companies | Yezo Electric Power, Yezo Gas and the other energy companies are private and regulated. |

## 5. The Codex

| Topic | Ruling | How the game follows it |
|---|---|---|
| Categories | Laws, Organizations, Places and Records join Party platforms, Histories, Minister profiles and ね3 (the `ne3` category: "No member or song data yet."). Each needs a `codex.category_*` Text row. | Law, Record and Organization are live (three Text rows, the exporter's category list, `LibraryController._category_name`). **Places is not built yet.** |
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
| Tsujikono (Tama Tsujikono, Yunan Tsujikono) | Tsujikonō, Tsujikonou | Cameron, 2026-12-07, after checking the source data: no macron and no "ou"; the earlier note that it was Tsujikonou was wrong |

`tests/test_canon_names.gd` fails the build if one of the "Not" names appears anywhere in the game data (Tsujikonō and Tsujikonou are retired for both Tama and Yunan; the right spelling is Tsujikono).

### Ministries and bodies

| Body | Head (2018-10) | Bureaus and offices |
|---|---|---|
| Prime Minister and Cabinet Office | Aki Rono (YHP) | Chairs the Committee on the Cabinet |
| Finance | Kitahime Haibi (FPI) | Budget Bureau; Banking Supervision Bureau |
| Foreign Affairs (leads on trade ports) | Tama Tsujikono (FP) | Trade Ports and Customs Bureau; Visa and Immigration Bureau; Cultural Exchange Office |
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
| Small Business Owners' Association | Shōtengai merchants (founded in the 1950s by shopping-street merchants; strongest in the old arcades); onsen and ryokan, i.e. domestic tourism, but not foreign tourism. |
| Consumer Advocacy Network | Started in the free-market years (1973–1991) as a counterweight to the flood of cheap goods, planned obsolescence and lightly regulated goods from China and America. |

## 8. Open items

| Item | Status |
|---|---|
| Governors | Cameron to name the governors of Hokkaidō, Aomori and Chishima. Until then, title only. |
| Unconfirmed Master Doc items | Ask item by item before use (partition details beyond LD20, the five blocs, party archetypes, Ainu history, economic sectors). |
| Sapporo Daily | Treated as a national paper in the publishers' association; confirm. |
| Kushiro food recall | Stays in the staff bio only, with no date and no tie to the Consumer Advocacy Network; confirm. |
| Places category | Named in section 5 but not built; waits for the place documents. |
| District documents | To be written and found through Capital Area lines. |

## 9. Log

| Date | Entry |
|---|---|
| 2026-12-07 | Rulings of 2026-12-06 and 2026-12-07 recorded from Cameron's "CoP Canon Rulings" document. Content Batch Q imported under them: 98 Library documents (50 laws, 22 records, 25 organizations, "Yezo at a Glance"), 47 venue lines, three Codex headings, and Cameron's BI19 and BI23 wording. |
| 2026-12-09 | Song documents LD145 to LD161 imported from Cameron's Yezo Song Lyrics Compendium, with Yezo as エゾ in the Japanese lyrics and the ね3 concert video on LD152. |
| 2026-12-14 | Ruling recorded: Chinese boats may be named outright and opponents may say "shadow fleet" (section 3), from the BI53 Hokkaidō Uni Promotion Act package. |
| 2026-12-14 | Ruling recorded from the BI54 package question: the Yezo Heritage Party (the governing party, led by the Prime Minister) can still vote against bills on the floor; BI54 has it opposed. |
| 2026-12-14 | YHP written as Neutral on BI55 (Northern Hokkaido Joint Waste Service Act) is approved by Cameron. |
