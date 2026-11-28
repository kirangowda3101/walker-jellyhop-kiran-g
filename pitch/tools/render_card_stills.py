"""Renders one low-resolution still per page of every ClaudeVerdictArtifact card in beat_sheet.json.

    python3 tools/render_card_stills.py [OUT_DIR]          (run from the film folder; default _stills/cards)

Written by Claude Code, 2026-11-28. Read-only on the sheet; writes only OUT_DIR.
Page timing is copied from ClaudeVerdictArtifact.tsx (lectureLayout branch) and Root.tsx:
  fps 30; durationInFrames = ceil(durationSeconds * 30); pages = ceil(lines / 2), two lines per page;
  start = round(1.8 * fps); page = min(pages-1, floor(max(0, frame-start) / ((duration-start) / pages))).
  The lecture layout has no entry animation, so a page is fully shown on every frame it is current.
Each still is taken at the middle of its page's span (page 1: middle of start..first change) and the formula is
checked to give that page at that frame. Rendered with `npx remotion still ... --scale=0.5` (960x540), with the pipeline's browser choice.
Also writes OUT_DIR/pages.json (beat, page, frame, page span, lines). The overflow ink check (dark pixels outside
the card) was run separately on 2026-11-28, not by this script.
"""
import glob
import json
import math
import os
import subprocess
import sys
from pathlib import Path

FILM = Path(__file__).resolve().parent.parent
REMOTION = Path.home() / 'Documents/brutalist.art/runtime/remotion'
FPS, SCALE = 30, 0.5


def browser_flags():
    # Same choice as brutalist.art runtime/scripts/remotion_scenes.py browser_flags(): ART_CHROME, else
    # Playwright's headless shell if installed (Remotion's bundled shell crashes on this Mac per that file).
    chrome = os.environ.get('ART_CHROME')
    if not chrome:
        hits = sorted(glob.glob(os.path.expanduser('~/Library/Caches/ms-playwright/chromium_headless_shell-*/'
                                                   'chrome-headless-shell-*/chrome-headless-shell')))
        chrome = hits[-1] if hits else None
    return [f'--browser-executable={chrome}'] if chrome else []


def page_at(frame, dur, pages):
    start = round(1.8 * FPS)
    return min(pages - 1, math.floor(max(0, frame - start) / max(1, (dur - start) / pages)))


def main():
    out = (FILM / (sys.argv[1] if len(sys.argv) > 1 else '_stills/cards')).resolve()
    out.mkdir(parents=True, exist_ok=True)
    sheet = json.loads((FILM / 'beat_sheet.json').read_text())
    record = []
    for b in sheet['beats']:
        rem = b['shot'].get('remotion') or {}
        if rem.get('pattern') != 'ClaudeVerdictArtifact':
            continue
        props = rem['props']
        if props.get('lectureLayout') is not True or 'brandLabel' in props:
            sys.exit(f'STOPPED: {b["beat_id"]} is not lectureLayout without brandLabel')
        dur = math.ceil(props['durationSeconds'] * FPS)
        pages = max(1, math.ceil(len(props.get('artifactLines', [])) / 2))
        start = round(1.8 * FPS)
        seg = (dur - start) / pages
        pfile = out / f'{b["beat_id"]}_props.json'
        pfile.write_text(json.dumps(props, ensure_ascii=False))
        for p in range(pages):
            lo = 0 if p == 0 else start + math.ceil(p * seg)
            hi = start + math.ceil((p + 1) * seg) - 1 if p < pages - 1 else dur - 1
            frame = (lo + hi) // 2
            if page_at(frame, dur, pages) != p:
                sys.exit(f'STOPPED: {b["beat_id"]} frame {frame} is not page {p + 1}')
            png = out / f'{b["beat_id"]}_p{p + 1}.png'
            r = subprocess.run(['npx', 'remotion', 'still', 'src/index.ts', 'ClaudeVerdictArtifact', str(png),
                                f'--props={pfile}', f'--frame={frame}', f'--scale={SCALE}'] + browser_flags(),
                               cwd=REMOTION, capture_output=True, text=True)
            if r.returncode != 0 or not png.is_file():
                sys.exit(f'STOPPED: still failed for {png.name}\n{r.stderr[-600:]}')
            lines = props['artifactLines'][p * 2:p * 2 + 2]
            record.append({'beat_id': b['beat_id'], 'page': p + 1, 'pages': pages, 'frame': frame,
                           'page_frames': [lo, hi], 'duration_frames': dur, 'lines': lines, 'still': png.name})
            print(f'{png.name}: frame {frame} of {dur} (page frames {lo}-{hi})')
    (out / 'pages.json').write_text(json.dumps(record, indent=1, ensure_ascii=False) + '\n')
    print(f'{len(record)} stills in {out}')


if __name__ == '__main__':
    main()
