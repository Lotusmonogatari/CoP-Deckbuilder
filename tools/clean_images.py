#!/usr/bin/env python3
"""Clean the hidden text out of the project's pictures and give each one the same file information.

Cameron, 2026-12-30: no prompt text in any picture, now or later, and "Creator: Lotus Monogatari" on all of them.

    python3 tools/clean_images.py            clean every picture that needs it
    python3 tools/clean_images.py --check    change nothing; list what needs it (tools/verify.sh runs this)
    python3 tools/clean_images.py --selftest

RUN IT WHENEVER NEW PICTURES COME IN. A picture that is already clean is left untouched, so it costs nothing.

What it does to a PNG or JPG: it takes out the notes that programs leave inside the file (Midjourney's prompt,
job number, and date, editor data, anything after the end of the picture) and writes Creator, Author, and
Copyright. The picture itself is copied byte for byte and never saved again, so its quality cannot change.

A picture that comes with a mark saying AI made it (Midjourney adds one) gets Cameron's own sentence in its place,
under "Comment": see AI_SENTENCE.

Left alone: other people's work (addons/, design/reference/), and SVG drawings, which carry no such text.
"""
import binascii
import os
import re
import struct
import subprocess
import sys

CREATOR = "Lotus Monogatari"
INFO = [("Creator", CREATOR), ("Author", CREATOR), ("Copyright", "© 2026 " + CREATOR + ". All rights reserved.")]
NOT_OURS = ("addons/", "design/reference/")
PNG_START = b"\x89PNG\r\n\x1a\n"

# The parts of a PNG that decide how it looks. Every other part is a note and is taken out.
PICTURE_PARTS = {b"IHDR", b"PLTE", b"IDAT", b"IEND", b"tRNS", b"gAMA", b"cHRM", b"sRGB", b"iCCP", b"cICP", b"mDCV",
                 b"cLLI", b"sBIT", b"bKGD", b"pHYs", b"hIST", b"sPLT", b"acTL", b"fcTL", b"fdAT"}

AI_MARK = b"digitalsourcetype/trainedAlgorithmicMedia"  # the standard mark (IPTC) that programs write
AI_SENTENCE = "Marked as made, edited, or informed by a digital tool with artificial intelligence."  # Cameron's wording


def _part(kind: bytes, body: bytes) -> bytes:
    return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", binascii.crc32(kind + body) & 0xFFFFFFFF)


def clean_png(data: bytes) -> bytes:
    """The same picture with only our own notes. Raises ValueError on a damaged file."""
    ours = b"".join(_part(b"tEXt", key.encode() + b"\0" + value.encode("latin-1")) for key, value in INFO)
    head, rest, at, ai, ended = b"", [], len(PNG_START), False, False
    while at < len(data) and not ended:
        if at + 12 > len(data):
            raise ValueError("the file stops in the middle")
        size, kind = struct.unpack(">I4s", data[at:at + 8])
        whole = data[at:at + 12 + size]
        if len(whole) != 12 + size:
            raise ValueError("the file stops in the middle")
        at += 12 + size
        if kind == b"IHDR":
            head = whole
        elif kind in PICTURE_PARTS:
            rest.append(whole)
        elif kind[:1].isupper():
            raise ValueError("an unknown part the picture needs: %r" % kind)
        elif AI_MARK in whole or AI_SENTENCE.encode() in whole:
            ai = True
        ended = kind == b"IEND"
    if not head or not ended:
        raise ValueError("the file stops in the middle")
    if ai:
        ours += _part(b"tEXt", b"Comment\0" + AI_SENTENCE.encode())
    return PNG_START + head + ours + b"".join(rest)


def _exif(ai: bool) -> bytes:
    """The smallest Exif note that holds Artist (0x013B, what most programs show as the creator) and Copyright, with
    the AI sentence as the description (0x010E) where it belongs. The numbers must stand in rising order."""
    entries = [(0x013B, CREATOR.encode() + b"\0"), (0x8298, INFO[2][1].replace("©", "(c)").encode() + b"\0")]
    if ai:
        entries.insert(0, (0x010E, AI_SENTENCE.encode() + b"\0"))
    table, texts, start = b"", b"", 8 + 2 + 12 * len(entries) + 4
    for tag, text in entries:
        table += struct.pack(">HHII", tag, 2, len(text), start + len(texts))
        texts += text
    return b"Exif\0\0MM\0*\0\0\0\x08" + struct.pack(">H", len(entries)) + table + b"\0\0\0\0" + texts


def clean_jpg(data: bytes) -> bytes:
    if data[:2] != b"\xff\xd8":
        raise ValueError("not a JPG")
    at, start, rest, ai = 2, b"", b"", False
    while data[at + 1] != 0xDA:  # up to where the picture data begins
        size = struct.unpack(">H", data[at + 2:at + 4])[0]
        mark, whole, body = data[at + 1], data[at:at + 2 + size], data[at + 4:at + 2 + size]
        at += 2 + size
        if mark == 0xE1 and body.startswith(b"Exif") and _turned(body):
            raise ValueError("it is stored on its side: save it upright first")
        ai = ai or AI_MARK in body or AI_SENTENCE.encode() in body
        if mark == 0xE0:
            start += whole
        elif mark not in (0xE1, 0xED, 0xFE):  # Exif and XMP, Photoshop's notes, comments
            rest += whole
    note = _exif(ai)
    return data[:2] + start + b"\xff\xe1" + struct.pack(">H", len(note) + 2) + note + rest + data[at:]


def _turned(body: bytes) -> bool:
    order = ">" if body[6:8] == b"MM" else "<"
    found = re.search(re.escape(struct.pack(order + "HHI", 0x0112, 3, 1)) + b"(..)", body, re.S)
    return bool(found) and struct.unpack(order + "H", found.group(1))[0] not in (0, 1)


def clean(data: bytes) -> bytes:
    """Goes by what the file is, not by its name."""
    return clean_png(data) if data.startswith(PNG_START) else clean_jpg(data)


def pictures() -> list:
    listed = subprocess.run(["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"],
                            capture_output=True, text=True, check=True).stdout.split("\0")
    return sorted({f for f in listed if f.lower().endswith((".png", ".jpg", ".jpeg"))
                   and not f.startswith(NOT_OURS) and os.path.exists(f)})


def main(check: bool) -> int:
    changed, broken, saved, files = [], [], 0, pictures()
    for name in files:
        with open(name, "rb") as handle:
            before = handle.read()
        try:
            after = clean(before)
        except (ValueError, IndexError, struct.error) as why:
            broken.append("%s: %s" % (name, why))
            continue
        if after == before:
            continue
        changed.append(name)
        saved += len(before) - len(after)
        if not check:
            with open(name + ".tmp", "wb") as handle:
                handle.write(after)
            os.replace(name + ".tmp", name)
    for line in broken:
        print("Could not read " + line)
    if check:
        for name in changed[:20]:
            print("Needs cleaning: " + name)
        print("%d pictures, %d need cleaning." % (len(files), len(changed)))
        return 1 if changed or broken else 0
    print("%d pictures, %d cleaned, %d bytes smaller in all." % (len(files), len(changed), saved))
    return 1 if broken else 0


def selftest() -> int:
    idat = _part(b"IDAT", b"picture data")
    head = _part(b"IHDR", b"\0" * 13)
    end = _part(b"IEND", b"")
    prompt = _part(b"tEXt", b"Description\0a legislator --sref https://example.com Job ID: 1")
    raw = PNG_START + head + prompt + _part(b"iTXt", b"XML:com.adobe.xmp\0" + AI_MARK) + _part(b"pHYs", b"\0" * 9) + idat + end
    done = clean(raw + b"left over")
    assert b"legislator" not in done and b"left over" not in done, "the prompt or the leftovers stayed"
    assert idat in done and b"Creator\0" + CREATOR.encode() in done and AI_SENTENCE.encode() in done and b"pHYs" in done
    assert clean(done) == done, "cleaning twice changed the file again"
    assert AI_MARK not in done, "the old mark stayed beside the sentence"
    assert AI_SENTENCE.encode() not in clean(PNG_START + head + idat + end), "a picture without the mark got the sentence"
    try:
        clean(raw[:-6])
        raise AssertionError("a damaged file was accepted")
    except ValueError:
        pass
    scan = b"\xff\xda\0\x04\0\0picture\xff\xd9"
    jpg = b"\xff\xd8\xff\xe0\0\x04ab\xff\xfe\0\x08prompt\xff\xe1" + struct.pack(">H", len(AI_MARK) + 2) + AI_MARK + b"\xff\xdb\0\x04qt" + scan
    done = clean(jpg)
    assert b"prompt" not in done and done.endswith(b"\xff\xdb\0\x04qt" + scan) and clean(done) == done
    assert AI_SENTENCE.encode() in done
    print("clean_images: self-test passed")
    return 0


if __name__ == "__main__":
    os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    sys.exit(selftest() if "--selftest" in sys.argv else main("--check" in sys.argv))
