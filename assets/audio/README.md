# Sound files

| Folder | What |
|---|---|
| `music/` | The background-music playlist, played in the order `data/sounds.json` lists it (Y1 to Y12, MH1, MH2, then BO4) and looping back to the first, and the songs on CD (IR, AK, ZB, CJ, PE), which join it once bought. File name: `<group><number>_<title>.ogg`, 96 kbps. |
| `songs/` | Songs inside the story (BO1, KH1). Not in the playlist. |

Other sounds (effects, button sounds, voice lines) are still empty: drop an `.ogg` in here and name it in
`data/sounds.json` against the moment it belongs to (`card_played`, `gaffe_final`, `battle_won` and the rest).

**Card sounds are tiered by strength** (2026-12-09): a played card sounds from the stem `card_played_low`, `card_played_mid` or `card_played_high`, chosen by what the card did in the room (support gained plus opposition lost); the limits are the Balance rows `Card Sound: Low Max` (4) and `Card Sound: Mid Max` (9). **Each stem is read with a number on the end** (`card_played_low_1`, `card_played_low_2`, `card_played_low_3` ...): to add a sound, add a row with the next number in `data/sounds.json` and drop the file in; no code change. One is picked at random, never the same twice running. A tier with no file anywhere plays the plain `card_played` stem (also numbered), and a card the room ignores plays `card_useless` (also numbered).
Nothing in any script needs to change. A blank filename is a no-op, and a filename pointing at a file that is not here
logs one line and is ignored.

File names are plain ASCII (the exporter refuses accents). `.ogg` is the safe choice on both phones.

**Card sound files (2026-12-09):** `effects/Card_Sound_Low_1.ogg`, `Card_Sound_Mid_1.ogg` and `Card_Sound_High_1.ogg` are wired to `card_played_low_1`, `card_played_mid_1` and `card_played_high_1`. The matching `.wav` files are the sources and are not read by the game.
