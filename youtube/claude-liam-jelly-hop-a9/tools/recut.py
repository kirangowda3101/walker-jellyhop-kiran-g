"""Re-cuts only the named broken clips, at the durations already in beat_sheet.json (the master audio is unchanged).

    A9_REEL=/path/to/reel /opt/anaconda3/bin/python3 -I tools/recut.py S1 S2 ... T1 T2 T3

Claude Code, session 08 (2026-12-10). Uses make_timeline.py's own cut() and title_safe() so the rules are identical.
"""
import hashlib
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import make_timeline as mt   # noqa: E402

TRY = {'T1': 'da256713ab1478d370ae2073e3400d43264ee8cbeb24373474ac709db111e237',
       'T2': 'd9dec68f2e8bfdc1cb03a0c971177b4216559aeaf2f5511eee370b6a631a5ba8',
       'T3': 'f3d5869671e3e2e826f3e0b2a3fbf9108e6715c3b1c0577d4d057fdfafbf4522'}


def main():
    ids = sys.argv[1:]
    sheet_path = mt.REEL / 'beat_sheet.json'
    sheet = json.loads(sheet_path.read_text())
    by = {b['beat_id']: b for b in sheet['beats']}
    clips_path = mt.REEL / 'media/clips.json'
    clips = json.loads(clips_path.read_text())
    for bid in ids:
        frames = round(by[bid]['render_duration_s'] * mt.FPS)
        out = mt.REEL / f'media/{bid}.mp4'
        old = mt.sha(out) if out.exists() else None
        if bid in mt.CLIPS:
            rec = mt.cut(bid, frames, by[bid])
            rec['replaces_sha256'] = old
            clips['clips'][bid] = rec
        elif bid in TRY:
            png = mt.FILM / f'media/try/{bid}-reconstruction{"-s08" if bid == "T2" else ""}.png'   # T2: session 08 bright redraw
            if mt.sha(png) != TRY[bid]:
                sys.exit(f'STOPPED: {png.name} does not match CAPTURE.md')
            mt.still_to_mp4(mt.title_safe(png, mt.REEL / f'_work/cards/{bid}-safe.png'), out, frames)
        else:
            sys.exit(f'STOPPED: no recut rule for {bid}')
        print(bid, frames, 'frames', 'old', (old or '-')[:12], 'new', mt.sha(out)[:12])
    clips_path.write_text(json.dumps(clips, indent=1, ensure_ascii=False) + '\n')
    sheet_path.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + '\n')


if __name__ == '__main__':
    main()
