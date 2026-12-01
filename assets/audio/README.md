# Sound files

| Folder | What |
|---|---|
| `music/` | The background-music playlist, played in the order `data/sounds.json` lists it (Y1 to Y12, then MH1 and MH2) and looping back to the first. |
| `songs/` | Songs inside the story (BO1, KH1). Not in the playlist. |

Other sounds (effects, button sounds, voice lines) are still empty: drop an `.ogg` in here and name it in
`data/sounds.json` against the moment it belongs to (`card_played`, `gaffe_final`, `battle_won` and the rest).
Nothing in any script needs to change. A blank filename is a no-op, and a filename pointing at a file that is not here
logs one line and is ignored.

File names are plain ASCII (the exporter refuses accents). `.ogg` is the safe choice on both phones.
