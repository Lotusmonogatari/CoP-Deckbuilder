Videos for the game (Codex and anywhere else that shows a clip)
================================================================
Each video is TWO files with the same plain-ASCII name:

  ne3_concert_1.ogv   Ogg Theora video + Vorbis sound (the only format Godot plays on every platform)
  ne3_concert_1.png   a poster frame (a stopped video draws nothing)

Name = subject_slug_number, lowercase letters, digits and underscores only.
A Library Documents row shows the video when its "Video" column holds the name WITHOUT the extension.

Make both files from an mp4 (or any video) with:

  tools/make_video.sh "my clip.mp4" ne3_concert_1          (540x960, quality 4)
  tools/make_video.sh "my clip.mp4" ne3_concert_1 6 12     (quality 6, poster at second 12)

A clip of another shape says its size (multiples of 16), and a clip with no sound leaves the game's music playing:

  SIZE=512x768 tools/make_video.sh "dance.mp4" winter_crane_dance_1 9 1.3
  SIZE=720x1280 tools/make_video.sh "concert.mp4" bo4_concert_1 6 20

Give a concert quality 6 or so. A very small file (a low bit rate) drops most of its frames and looks choppy.

Keep the ORIGINAL mp4 outside assets/ (GitHub refuses files over 100 MB, and the project must not import it).
Sizes for one minute at 540x960: quality 3 about 13 MB, 4 about 18 MB, 6 about 30 MB.
The sound plays on the Music bus; the background playlist pauses while a clip plays.
