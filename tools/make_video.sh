#!/usr/bin/env bash
# Turns an mp4 (or any video ffmpeg reads) into the two files the game wants in assets/video/:
#   <name>.ogv  Ogg Theora video with Vorbis sound (the only video format Godot plays on every platform)
#   <name>.png  a poster frame, because a stopped video draws nothing
# Usage: tools/make_video.sh <source video> <name> [quality 0-10, default 4] [poster second, default 30]
# <name> is the plain-ASCII file name without an extension, e.g. ne3_concert_1 (subject_slug_number).
# The source stays OUTSIDE assets/ (or in a folder with a .gdignore file), so Godot never imports it.
# Size is fixed at 540x960 (portrait); change WIDTH and HEIGHT below for a landscape clip.
set -euo pipefail
src="${1:?source video}"; name="${2:?file name without extension}"; q="${3:-4}"; at="${4:-30}"
WIDTH=540; HEIGHT=960
out="$(cd "$(dirname "$0")/.." && pwd)/assets/video"
case "$name" in *[!a-z0-9_]*) echo "Name must be lowercase ASCII letters, digits and underscores: $name" >&2; exit 1;; esac
mkdir -p "$out"
ffmpeg -v error -y -i "$src" -vf "scale=${WIDTH}:${HEIGHT}" -c:v libtheora -q:v "$q" -c:a libvorbis -q:a 3 "$out/$name.ogv"
ffmpeg -v error -y -ss "$at" -i "$out/$name.ogv" -frames:v 1 "$out/$name.png"
ls -l "$out/$name.ogv" "$out/$name.png" | awk '{print $5, $9}'
