# Faster start and smaller assets: findings and options (2026-12-18)

Draft for Cameron. Nothing here is built yet; each option says what it costs and what it risks. Numbers are measured on this desktop container, so a phone will be several times slower on the same work.

## What was measured

| Thing | Size or time |
|---|---|
| `data/*.json` | 25 MB; four files are 19 MB of it (`opponent_cues` 7.6, `player_cues` 5.9, `visitor_questions` 2.8, `questions` 2.1) |
| DataDB load at start (read, parse, check, build lookups) | about 1.2 s here, before the title screen can draw |
| Whole game start, headless | about 3.9 s, including the engine |
| PNG art | 1,141 files, 935 MB in the project; 480 MB once imported |
| Import mode | 912 files lossless, 226 lossy, 3 VRAM-compressed. Characters: 775 files, 479 MB. Backgrounds: 115 files, 194 MB. Icons: 132 files, 85 MB (the 20 new dish pictures are 1024 x 1024) |
| Picture sizes | 176 are 1024 x 1024; most characters are 896 x 1344 to 768 x 1536. The screen is 1080 x 2340 |
| Music | 47 MB of ogg, streamed (fine) |
| Fonts | Noto Sans JP is 3 MB; the Antaka fonts are small |
| Title screen itself | light: a 1.8 MB painting, a 46 KB seal, a 26 KB wave strip. The wait before it appears is the data, not the art |

## Options, best value first

| # | Option | Gain | Cost and risk |
|---|---|---|---|
| 1 | **Load the four big cue and question files only when a battle or visit needs them**, in a background thread while the title shows | Cuts about 19 of 25 MB from the start (most of the 1.2 s here, likely 3 to 5 s on a phone) | Medium: DataDB builds lookups from them at start, so those lookups move to a "ready" step with a loading guard. Needs a plan and your go (about 150+ lines) |
| 2 | **Import character art as VRAM-compressed (ASTC)** instead of lossless | Memory per 1024 x 1024 picture falls from about 4 MB to about 1 MB; the exported game shrinks by roughly half or more; pictures decode faster | Low code risk (a setting per folder), but a slight softening on fine line work; check a few pictures first. Backgrounds and the dishes are the best first test |
| 3 | **Shrink pictures to the size they are shown at**: the dish icons (1024) to 256 to 384, characters to about 1.5x their on-screen height | Another large cut in size and load time | Needs your say-so (it changes your art files); keep the originals in a source folder outside `assets/` |
| 4 | **Minify the JSON** (no indentation) | 25 MB down to about 19.6 MB, quicker reads | Very low; `export_data.py` change of one argument. Diffs in git become one long line, so keep a readable copy for review or only minify in the export build |
| 5 | **Preload the next screen's art in a thread** (`ResourceLoader.load_threaded_request`) while the title or the previous screen is showing | The Office opens without a hitch | Low to medium |
| 6 | **Re-encode the music at a lower bitrate** (about 96 kbps Vorbis) | 47 MB down to roughly 25 to 30 MB | Low; audible only to a careful listener |
| 7 | **Cut the unused 3 MB of Noto Sans JP** with `tools/subset_font.py` to the characters the workbook uses | About 2 MB | Already a tool; the font test says when it needs re-cutting |
| 8 | **Show the title first, then finish loading**: draw the title and play the music while DataDB works, and let New Game or Continue wait for it | The first frame appears at once | Medium: autoload order currently makes DataDB first; pairs with option 1 |

## Recommended order

1. Try option 2 on the backgrounds and the dish pictures (a setting, easy to undo), and look at them.
2. Option 4 in the export (cheap).
3. Options 1 and 8 together as one planned piece of work.
4. Options 3, 6 and 7 as housekeeping when you want the smaller download.

Nothing here changes content, canon or rules.
