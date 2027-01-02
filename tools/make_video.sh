#!/usr/bin/env bash
# Turns an mp4 (or any video ffmpeg reads) into the two files the game wants in assets/video/:
#   <name>.ogv  Ogg Theora video with Vorbis sound (the only video format Godot plays on every platform)
#   <name>.png  a poster frame, because a stopped video draws nothing
# Usage: tools/make_video.sh <source video> <name> [quality 0-10, default 4] [poster second, default 30]
# <name> is the plain-ASCII file name without an extension, e.g. ne3_concert_1 (subject_slug_number).
# The source stays OUTSIDE assets/ (or in a folder with a .gdignore file), so Godot never imports it.
# Size is 540x960 (portrait) unless SIZE says otherwise, for a clip of another shape (both numbers multiples of 16):
#   SIZE=512x768 tools/make_video.sh "my clip.mp4" winter_crane_dance_1 8 1.3
# A clip with no sound gets none, and the game's music then plays on behind it (CodexVideo).
set -euo pipefail
src="${1:?source video}"; name="${2:?file name without extension}"; q="${3:-4}"; at="${4:-30}"
WIDTH="${SIZE:-540x960}"; HEIGHT="${WIDTH#*x}"; WIDTH="${WIDTH%x*}"
out="$(cd "$(dirname "$0")/.." && pwd)/assets/video"
case "$name" in *[!a-z0-9_]*) echo "Name must be lowercase ASCII letters, digits and underscores: $name" >&2; exit 1;; esac
mkdir -p "$out"
ffmpeg -v error -y -i "$src" -vf "scale=${WIDTH}:${HEIGHT}" -c:v libtheora -q:v "$q" -c:a libvorbis -q:a 3 "$out/$name.ogv"
ffmpeg -v error -y -ss "$at" -i "$out/$name.ogv" -frames:v 1 "$out/$name.png"
ls -l "$out/$name.ogv" "$out/$name.png" | awk '{print $5, $9}'
