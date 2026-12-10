#!/usr/bin/env python3
"""A9 film, Try segment: terminal-style stills built from the REAL transcript of a real run (Claude Code, session 06).

Usage (from the repository root): python3 -I youtube/claude-liam-jelly-hop-a9/capture/try_reconstruct.py OUT_DIR

The agent's shell has no TTY, so `script -r` could not record the run live (CAPTURE.md). This script takes the
plain transcript that try_terminal.sh wrote from that run (capture/try-transcript.txt), splits it into its three
steps, and draws each step's lines, unchanged, as a 3840x2160 terminal still:
  T1  the untouched Exercise 1 stub: check_detection fails (exit 1) with its messages;
  T2  the fix, as the diff;
  T3  the rerun: 8 / 0, exit 0.
Every still carries the label "Reconstruction of a real run (log: ...)". No text is added to the terminal lines
except that label and a step title. It stops on anything unexpected (a missing file or step, a missing exit line).
"""
import hashlib
import os
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = pathlib.Path(__file__).resolve().parent
TRANSCRIPT = HERE / "try-transcript.txt"
LABEL = "Reconstruction of a real run (log: youtube/claude-liam-jelly-hop-a9/capture/try-transcript.txt)"
W, H = 3840, 2160
BG, FG, DIMC, RED, GREEN, LABEL_BG = (24, 22, 21), (236, 231, 220), (150, 146, 138), (232, 120, 100), (130, 200, 140), (60, 54, 50)
FONT = "/System/Library/Fonts/Menlo.ttc"
if os.environ.get("A9_TRY_BRIGHT") == "1":   # session 08: brighter text for Gate V contrast (T2 measured 0.29 < 0.30); same lines
    DIMC, RED, GREEN = (200, 196, 188), (250, 160, 140), (170, 230, 180)


def die(msg: str) -> None:
    sys.exit(f"try_reconstruct.py: ERROR: {msg}")


def steps(text: str) -> list:
    lines = text.splitlines()
    starts = [i for i, l in enumerate(lines) if l.startswith("$ ")]
    if len(starts) != 4:
        die(f"expected 4 commands in the transcript, found {len(starts)}")
    # starts: import, check (fail), diff, check (pass)
    t1 = lines[starts[1]:starts[2]]
    t2 = lines[starts[2]:starts[3]]
    t3 = lines[starts[3]:]
    if "(exit 1)" not in t1 or "(exit 0)" not in t3:
        die("the transcript does not show exit 1 then exit 0")
    return [("T1  the untouched stub fails on assertions", t1), ("T2  the fix", t2), ("T3  the rerun passes", t3)]


def colour(line: str):
    if line.startswith("FAIL") or line.startswith("RESULT: FAIL") or line == "(exit 1)" or (line.startswith("-") and not line.startswith("---")):
        return RED
    if line.startswith("PASS") or line.startswith("RESULT: PASS") or line == "(exit 0)" or (line.startswith("+") and not line.startswith("+++")):
        return GREEN
    if line.startswith("  MESSAGE"):
        return FG
    if line.startswith("$ "):
        return FG
    return DIMC


def wrap(line: str, n: int) -> list:
    out = []
    while len(line) > n:
        out.append(line[:n])
        line = "    " + line[n:]
    out.append(line)
    return out


def draw(title: str, lines: list, path: pathlib.Path) -> None:
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    size = 34 if len(lines) <= 30 else 30
    font = ImageFont.truetype(FONT, size)
    big = ImageFont.truetype(FONT, 52)
    d.text((120, 90), title, font=big, fill=FG)
    cols = int((W - 240) / (size * 0.602))
    y = 220
    for raw in lines:
        for part in wrap(raw.rstrip("\n"), cols):
            if y > H - 220:
                die(f"{path.name}: text does not fit")
            d.text((120, y), part, font=font, fill=colour(raw))
            y += int(size * 1.32)
    lab = ImageFont.truetype(FONT, 40)
    tw = d.textlength(LABEL, font=lab)
    d.rectangle([100, H - 150, 140 + tw, H - 80], fill=LABEL_BG)
    d.text((120, H - 140), LABEL, font=lab, fill=FG)
    img.save(path)


def main() -> None:
    if len(sys.argv) != 2:
        die("usage: try_reconstruct.py OUT_DIR")
    out = pathlib.Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    if not TRANSCRIPT.is_file():
        die(f"missing {TRANSCRIPT}")
    text = TRANSCRIPT.read_text()
    print(f"transcript sha256 {hashlib.sha256(text.encode()).hexdigest()}")
    for i, (title, lines) in enumerate(steps(text), 1):
        p = out / f"T{i}-reconstruction.png"
        draw(title, lines, p)
        print(f"{p.name} {hashlib.sha256(p.read_bytes()).hexdigest()} lines={len(lines)}")


if __name__ == "__main__":
    main()
