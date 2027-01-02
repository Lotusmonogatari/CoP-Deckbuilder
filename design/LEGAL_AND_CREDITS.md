# Credits, licenses, and legal requirements

Written 2026-12-30 for Cameron. The game's own page is **Administration → Help → Credits and Legal** (`scripts/ui/CreditsPanel.gd`; every sentence is a `credits.*` Text row). This file is the full list: what is owed, what is done, and what is still open before a store release. **It is a checklist and not legal advice.** Store rules change: check each one again on the day of the release.

## Summary

| | Count | What |
|---|---|---|
| Done in the game | 7 | Credit and copyright line, how the game was made, fiction notice, privacy text, font notices, Godot's license, Godot's components |
| Pictures to change | 0 | Cameron replaced 18 pictures and cleared the other flagged ones by eye (2026-12-30) |
| Yours to settle before a release | 4 | Privacy page on the web, age ratings, store forms, receipts of the Suno, Midjourney, and Photoroom plans |
| Worth a lawyer's hour | 3 | Game title as a trademark, copyright in AI-made art and music, the fiction notice |

## 1. What the game contains that others made

| Item | License | What it asks for | State |
|---|---|---|---|
| Godot Engine | MIT (the engine calls it "Expat") | Its copyright line and license text in the game | Done: on the page |
| The open-source software inside Godot (FreeType, Mbed TLS, ENet, and others) | One each: MIT, BSD, Apache 2.0, zlib, MPL 2.0, and more | Their notices and licenses | Done: the list comes from the engine itself, so it is right for whatever Godot version builds the game |
| Noto Sans JP, Noto Serif SC, Barlow Condensed, Shippori Mincho B1, Zen Kaku Gothic New, Zen Maru Gothic, Tilt Neon, Cinzel, Bungee | SIL Open Font License 1.1 | Copyright notice and license text. The fonts may not be sold by themselves | Done |
| Antaka Brush Display (from Noto Serif CJK JP Black) | SIL Open Font License 1.1 | The same, and the changed font stays under this license | Done |
| City Engraved (from Playfair Display), City Shophouse (from Righteous) | SIL Open Font License 1.1, with reserved names | The same, and a changed font may not carry the reserved name. Both were renamed | Done |
| Antaka Brush Text (from TeX Gyre Adventor) | GUST Font License | Its license, and a new name is requested for a changed font | Done. The license text was missing from the project until now |
| Background music (14 tracks), one story song, 3 card sounds | Suno. Their tags say 2026.12.01 and 2026.12.09 | Commercial use only for tracks made on a paid plan | Cameron: a paid plan on both dates (2026-12-30). **Keep the receipts** |
| 25 more songs (IR, AK, ZB, CJ, PE, and BO4), added 2027-01-01 | Suno. Their tags say 2026.12.31 | As above | Cameron: a paid plan (2027-01-01). **Keep that receipt too** |
| Pictures | Made with Midjourney and edited by Cameron. Prompt text was taken out of every file, and each names Lotus Monogatari as its creator (2026-12-30, `tools/clean_images.py`). 210 came with a mark that AI made them, and now say in Cameron's words: "Marked as made, edited, or informed by a digital tool with artificial intelligence." | Midjourney's terms. Reported by others, not confirmed: a company above 1,000,000 US dollars a year needs the Pro or Mega plan | Cameron: a paid plan (2026-12-30). **Keep the receipts** |
| Card frames and backs, city drawings, skylines, brand seal, shaders | Drawn for this game with Claude; no outside source found | Nothing found | Done |
| The game's own code (`scripts/`, `tools/`) | Written for this game. No copied code, link to a source, or outside license found in it | Nothing | Done |
| Song lyrics in the Library | From Cameron's Yezo Song Lyrics Compendium. "Sōran, Now" quotes chants of the traditional Sōran-bushi | Nothing for a traditional song | Done |
| Concert video `ne3_concert_1` | Midjourney pictures and Suno sound (Cameron, 2026-12-30) | As above | Done, on the same paid plans |
| Concert video `bo4_concert_1`, added 2027-01-01 | Midjourney images, Suno sound and video (Cameron, 2027-01-01) | As above | Done, on the same paid plans |
| Dance videos `winter_crane_dance_1` to `_3`, added 2027-01-02 | Midjourney only, no sound (Cameron, 2027-01-02) | As above | Done, on the same paid plan |
| GUT (tests) and the other tools in `design/`, `tools/` | MIT and others | Not part of the exported game | Nothing owed |

A new font needs a line on the page: `tests/test_credits.gd` fails until it has one. New music, sounds, or pictures made by someone else need a row here and a credit.

## 2. Protected symbols

| Symbol | Where | Rule | State |
|---|---|---|---|
| The Merlion | None left. Singapore's icon is a lion, the two Singapore backgrounds have lion statues, and Yū Teo's shirt shows lions | Protected by the Singapore Tourism Board Act. Commercial use that suggests a connection needs the board's written approval | Done: Cameron's new pictures (2026-12-30) |
| The red cross on white | None left. The paramedic (`VI132`) wears a green star | Protected by the Geneva Conventions and national laws. Game makers have been told to remove it | Done (2026-12-30) |
| Marks like those of sports brands and carmakers | 7 vans now carry an invented badge (車); 6 characters were redrawn | Trademarks | Done. Cameron looked at the other flagged pictures and cleared them by eye (2026-12-30). The list is in `design/review/ART_NEEDED_2026-12-30.md` |

**How this was checked (2026-12-30).** By eye, on contact sheets: every background (Beijing's other seasons apart), icon, card, van, and character, with every pose of every opponent, and with shoes, chests, and hats enlarged. One likeness to a character of another work was seen (`CA90`); others, and a likeness to a real person, cannot be ruled out this way.

**Reference pictures.** Some pictures were made by giving Midjourney another picture to follow. Cameron (2026-12-30): those are typically other Midjourney base pictures of his own, to keep style and look consistent. Nothing open.

**The other tools on the credits page** (Cameron, 2026-12-30).

| Tool | How it was used | State |
|---|---|---|
| RPG Maker VX Ace | An older game of Cameron's, similar to this one, was built with it. Nothing from it is in this game | Done |
| ComiPo! | Cameron owns it, and used characters of his own making to hold a look or as a base for a picture | Done. Users report that commercial use is allowed; its own terms were not read |
| Photoroom | Only to take out backgrounds. Its help page and terms keep free accounts to personal, non-commercial use; a paid plan allows commercial use (seen in search results) | Done: Cameron will have it on a paid plan (2026-12-30). **Keep the receipt.** Not confirmed: whether a plan bought later also covers pictures cut out before it |

**The project itself.** The GitHub repository is public and has no license file: nobody gets permission to use the work, but everybody can see and copy the art, the music, and the story. A private repository would prevent that.

## 3. What the stores ask for

"Confirmed" means that the store's own page says so. "Check" means that I found it only elsewhere, or from general knowledge.

| Requirement | Apple | Google | State |
|---|---|---|---|
| Privacy policy at a web address | Confirmed | Confirmed, also for a game that collects nothing | **Open**: draft in section 4 |
| Privacy policy inside the game | Check | Confirmed: a link or the text itself | Done: the Privacy card |
| Form on what data is collected | Check (App Privacy) | Confirmed (Data safety), also for "nothing" | **Open.** The true answer today: none collected, none shared |
| Support page or address | Confirmed | Check | Cameron@LotusMonogatari.com (2026-12-30), also on the credits page |
| Age rating questionnaire | Confirmed: new questions, due since 2026.01.31 | Check (IARC) | **Open.** Expect questions on alcohol, gambling as a topic, mature themes, and politics |
| Ads, target age, and other declarations | n/a | Confirmed (App content page) | **Open.** No ads |
| Trader status in the European Union | Confirmed: must be declared; a trader's address, phone, and email are shown on the store page | Check | **Open.** A paid game probably makes you a trader. Consider a business address |
| Encryption question | Check | n/a | **Open** at the first build |
| Reasons for certain system calls (privacy manifest) | Check: Godot's iOS export has fields for them | n/a | **Open** at the first build |
| Made with AI | Sources disagree | Sources disagree | **Open.** See below |
| Licenses for some countries (such as mainland China) | Check | Check | **Open**: decide where the game is sold |

**How much the page says.** Cameron (2027-01-02): this file keeps the line-by-line record, and the page in the game does not credit each song, picture, or video. Notes by category are fine, such as "Videos were made or assisted by Midjourney, Suno, and Claude." The fonts and the engine keep their own lines, because their licenses ask for them.

**On AI.** The page says so in Cameron's words since 2026-12-30: it names Photoroom, WordPress, ProWritingAid, Suno, ComiPo!, Midjourney, RPG Maker VX Ace, Claude, Microsoft Excel and Word, and Paint 3D. If a store form asks whether pictures, music, or text were made with AI, the answer is yes. Steam asks every developer this.

**If the game changes,** the privacy text must change with it: online scores, crash reporting, ads, purchases, or a link that opens a browser. `tests/test_credits.gd` fails if a script starts to use the internet.

## 4. Draft for the privacy page on the web

> **Privacy policy for Coliseum of Parliament.** Lotus Monogatari, [date].
>
> The game collects no personal data. It has no accounts and no ads, and it does not use the internet. Your saves, your settings, and a short record of your last actions stay on your device.
>
> A problem report is made only when you ask for one. It holds a picture of the screen, the model of your device, your save, and your last actions in the game. It is copied to your clipboard and saved on your device, and we receive it only if you send it to us. We use a report only to fix the problem, and we delete it when you ask.
>
> Deleting the game deletes its saves and settings. Reports in your Downloads folder stay there until you delete them.
>
> Questions: Cameron@LotusMonogatari.com

The last sentence of the second paragraph is a promise about what you do with a report. Keep it only if it is true.

## 5. For a lawyer

| Question | Why |
|---|---|
| Is "Coliseum of Parliament" free to use as a title, and worth registering? | No search has been made |
| What is protected in pictures and music made with AI? | In the United States, work without a human author may have no copyright. Your characters, story, text, and edits are a separate matter |
| Is the fiction notice enough? | The game shows real countries, their governments, and disputes in an invented story |

## 6. Sources

| Topic | Source |
|---|---|
| Godot | https://docs.godotengine.org/en/4.2/about/complying_with_licenses.html |
| SIL Open Font License | https://openfontlicense.org/ofl-faq/ |
| GUST Font License | https://www.fontsquirrel.com/license/TeX-Gyre-Adventor |
| Suno | https://help.suno.com/en/articles/2416769 and https://help.suno.com/en/articles/9601601 |
| Midjourney | https://docs.midjourney.com/hc/en-us/articles/27870375276557 |
| Merlion | https://stb.gov.sg/about-stb/stb-brand-assets |
| Red cross | https://opiniojuris.org/2026/08/20/from-medkits-to-punk-rock-pop-culture-and-the-non-negotiable-protection-of-the-red-cross-emblem/ and https://www.pcgamer.com/uk/how-the-prison-architect-developers-broke-the-geneva-conventions/ |
| Photoroom | https://www.photoroom.com/legal/terms-and-conditions and https://help.photoroom.com/en/articles/12523455-free-accounts-and-commercial-use |
| ComiPo! | https://steamcommunity.com/app/262490/discussions/0/558752451480147081 (users, seen only in a search result) |
| Apple | https://developer.apple.com/distribute/app-review, https://developer.apple.com/support/upcoming-requirements/requirement-20260131a, and https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-compliance-information |
| Google Play | https://support.google.com/googleplay/android-developer/answer/10787469 and https://support.google.com/googleplay/android-developer/answer/10144311 |
