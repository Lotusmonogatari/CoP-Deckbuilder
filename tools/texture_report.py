#!/usr/bin/env python3
"""How much video memory the game's pictures would take on a phone (2026-12-06).

    python3 tools/texture_report.py            totals per folder, the 20 biggest pictures, and what a few typical screens hold
    python3 tools/texture_report.py --all      every picture, biggest first

A picture imported "Lossless" (or "Lossy") is decoded to raw pixels on the graphics card: 4 bytes per pixel, so a
736 x 1648 portrait takes about 4.6 MB however small its PNG file is. A picture imported "VRAM Compressed" stays
compressed on the card (ASTC 4x4 on current phones: 1 byte per pixel, a quarter). The sizes below are estimates from
each file's width, height and its .import setting; tools/bench.sh measures the real number on a desktop.
"""
import os
import re
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets")
MIB = 1024.0 * 1024.0


def png_size(path):
    """Width and height of a PNG without decoding it (the IHDR chunk is always the first one)."""
    with open(path, "rb") as handle:
        head = handle.read(24)
    if head[:8] != b"\x89PNG\r\n\x1a\n":
        return None
    return struct.unpack(">II", head[16:24])


def import_settings(path):
    """compress/mode (0 lossless, 1 lossy, 2 VRAM compressed, 3 basis), whether mipmaps are made, and the size limit (the import shrinks a picture whose longer side is over it; 0 = none)."""
    mode, mipmaps, limit = 0, False, 0
    try:
        with open(path + ".import", encoding="utf-8") as handle:
            text = handle.read()
    except OSError:
        return None, False, 0
    found = re.search(r"^compress/mode=(\d+)", text, re.M)
    if found:
        mode = int(found.group(1))
    found = re.search(r"^mipmaps/generate=(true|false)", text, re.M)
    if found:
        mipmaps = found.group(1) == "true"
    found = re.search(r"^process/size_limit=(\d+)", text, re.M)
    if found:
        limit = int(found.group(1))
    return mode, mipmaps, limit


def video_bytes(width, height, mode, mipmaps, limit=0):
    """Estimated bytes on the graphics card."""
    if limit and max(width, height) > limit:
        scale = limit / float(max(width, height))
        width, height = int(width * scale), int(height * scale)
    base = width * height * (1 if mode in (2, 3) else 4)
    return int(base * (4.0 / 3.0)) if mipmaps else base


def collect():
    rows = []
    for folder, _dirs, files in os.walk(ASSETS):
        for name in files:
            if not name.lower().endswith(".png"):
                continue
            path = os.path.join(folder, name)
            size = png_size(path)
            if size is None:
                continue
            mode, mipmaps, limit = import_settings(path)
            if mode is None:
                continue
            rows.append({
                "path": os.path.relpath(path, ROOT),
                "w": size[0], "h": size[1], "mode": mode,
                "file": os.path.getsize(path),
                "video": video_bytes(size[0], size[1], mode, mipmaps, limit),
            })
    return rows


def main(argv):
    rows = collect()
    if not rows:
        print("no pictures found")
        return 1
    mode_names = {0: "lossless", 1: "lossy", 2: "VRAM", 3: "basis"}
    total = sum(r["video"] for r in rows)
    print("%d pictures; if every one were loaded at once they would take about %.0f MB of video memory." % (len(rows), total / MIB))
    print()
    print("%-34s %6s %10s %12s" % ("folder", "files", "PNG on disk", "video memory"))
    by_folder = {}
    for r in rows:
        parts = r["path"].split(os.sep)
        key = os.sep.join(parts[:3]) if parts[1] == "characters" and len(parts) > 3 else os.sep.join(parts[:2])
        entry = by_folder.setdefault(key, [0, 0, 0])
        entry[0] += 1
        entry[1] += r["file"]
        entry[2] += r["video"]
    for key, (count, disk, video) in sorted(by_folder.items(), key=lambda item: -item[1][2]):
        print("%-34s %6d %8.1f MB %9.1f MB" % (key, count, disk / MIB, video / MIB))
    print()
    modes = {}
    for r in rows:
        modes[r["mode"]] = modes.get(r["mode"], 0) + 1
    print("import settings: " + ", ".join("%s %d" % (mode_names.get(m, m), n) for m, n in sorted(modes.items())))
    print()
    show = rows if "--all" in argv else sorted(rows, key=lambda r: -r["video"])[:20]
    print("%-52s %11s %9s %9s" % ("picture", "size", "import", "video MB"))
    for r in sorted(show, key=lambda r: -r["video"]):
        print("%-52s %5d x %-4d %9s %9.1f" % (r["path"][-52:], r["w"], r["h"], mode_names.get(r["mode"], r["mode"]), r["video"] / MIB))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
