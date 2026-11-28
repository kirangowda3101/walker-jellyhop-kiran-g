"""Pilot reel for the A8 pitch film: copies three beats from ../beat_sheet.json into _pilot/beat_sheet.json.

    python3 tools/make_pilot_sheet.py B01 B04A BEND [--prop BID:key=JSON ...]     (run from the film folder)
    e.g. --prop B04A:lectureLayout=true

Written by Claude Code, 2026-11-28. The pilot is a separate reel folder so that the toolkit's writes
(Kokoro audio_file stamps, Remotion provenance) never touch the main draft sheet. Beats are copied unchanged,
except for any --prop, which sets one key in that beat's shot.remotion.props (pilot only; recorded in
metadata.pilot_props).
"""
import json
import sys
from pathlib import Path

FILM = Path(__file__).resolve().parent.parent
PILOT = FILM / '_pilot'


def main():
    args, ids, props = sys.argv[1:], [], []
    while args:
        if args[0] == '--prop' and len(args) > 1:
            bid, kv = args[1].split(':', 1)
            k, v = kv.split('=', 1)
            props.append((bid, k, json.loads(v)))
            args = args[2:]
        else:
            ids.append(args.pop(0))
    if not ids:
        sys.exit(__doc__)
    sheet = json.loads((FILM / 'beat_sheet.json').read_text())
    beats = {b['beat_id']: b for b in sheet['beats']}
    missing = [i for i in ids if i not in beats]
    if missing:
        sys.exit(f'STOPPED: not in the main sheet: {missing}')
    for bid, k, v in props:
        if bid not in ids:
            sys.exit(f'STOPPED: --prop for {bid}, which is not in the pilot')
        beats[bid]['shot']['remotion']['props'][k] = v
    meta = dict(sheet['metadata'])
    meta['slug'] = meta['slug'] + '-pilot'
    meta['title'] = meta['title'] + ' (pilot)'
    meta['pilot_of'] = 'film/beat_sheet.json'
    meta['pilot_props'] = [{'beat_id': b, 'key': k, 'value': v} for b, k, v in props]
    meta['estimated_total_s'] = round(sum(beats[i]['estimated_duration_s'] for i in ids), 1)
    PILOT.mkdir(exist_ok=True)
    out = PILOT / 'beat_sheet.json'
    out.write_text(json.dumps({'metadata': meta, 'beats': [beats[i] for i in ids]}, indent=2, ensure_ascii=False) + '\n')
    print(f'{out}: {len(ids)} beats, est {meta["estimated_total_s"]} s')


if __name__ == '__main__':
    main()
