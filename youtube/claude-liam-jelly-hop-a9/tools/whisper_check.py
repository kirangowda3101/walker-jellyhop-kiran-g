"""Whisper transcript check: does each beat's Kokoro audio say its narration_text?

    A9_REEL=/path/to/reel /opt/anaconda3/bin/python3 -I tools/whisper_check.py [BEAT ...]

Claude Code, session 11 (2026-12-10). The toolkit has no transcript gate of its own; show-tell asks for a whisper check
of acronyms and numbers, and runtime/scripts/align.py already uses faster-whisper. This uses the locally cached
faster-whisper `base.en` model (local_files_only: nothing is downloaded), transcribes each beat's mp3, normalises both
texts (lower case, digits spelled out, punctuation dropped) and prints the word-level similarity and every differing
span. Any beat under 0.90 is listed as REVIEW and the script exits 1, so a mispronunciation is looked at, never hidden.
With no beat ids it checks every voiced beat. Writes <reel>/_qc/WHISPER.md.
"""
import difflib
import json
import os
import re
import sys
from pathlib import Path

from faster_whisper import WhisperModel

REEL = Path(os.environ.get('A9_REEL', ''))
if not REEL.is_absolute() or not (REEL / 'beat_sheet.json').is_file():
    sys.exit('STOPPED: set A9_REEL to the reel folder')
ONES = 'zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen ' \
       'seventeen eighteen nineteen'.split()
TENS = 'twenty thirty forty fifty sixty seventy eighty ninety'.split()


def spell(n):
    n = int(n)
    if n < 20:
        return ONES[n]
    if n < 100:
        return TENS[n // 10 - 2] + ('' if n % 10 == 0 else ' ' + ONES[n % 10])
    if n < 1000:
        return ONES[n // 100] + ' hundred' + ('' if n % 100 == 0 else ' ' + spell(n % 100))
    return ' '.join(ONES[int(c)] for c in str(n))


def norm(text):
    t = text.lower().replace('’', "'").replace('—', ' ').replace('-', ' ').replace('/', ' ')
    t = re.sub(r'(\d+)\.(\d+)', lambda m: spell(m.group(1)) + ' point ' + ' '.join(ONES[int(c)] for c in m.group(2)), t)
    t = re.sub(r'\d+', lambda m: ' ' + spell(m.group(0)) + ' ', t)
    t = re.sub(r"[^a-z' ]", ' ', t)
    return [w.strip("'") for w in t.split() if w.strip("'")]


def main():
    sheet = json.loads((REEL / 'beat_sheet.json').read_text())
    want = set(sys.argv[1:])
    model = WhisperModel('base.en', device='cpu', compute_type='int8', local_files_only=True)
    rows, review = [], []
    for b in sheet['beats']:
        bid, text = b['beat_id'], b.get('narration_text') or ''
        if not text or (want and bid not in want):
            continue
        segs, _ = model.transcribe(str(REEL / b['audio_file']), language='en', beam_size=5)
        heard = ' '.join(s.text.strip() for s in segs)
        a, h = norm(text), norm(heard)
        sm = difflib.SequenceMatcher(a=a, b=h, autojunk=False)
        diffs = [f"`{' '.join(a[i1:i2])}` → `{' '.join(h[j1:j2])}`" for op, i1, i2, j1, j2 in sm.get_opcodes() if op != 'equal']
        r = sm.ratio()
        flag = 'REVIEW' if r < 0.90 else 'ok'
        if flag == 'REVIEW':
            review.append(bid)
        rows.append((bid, r, flag, diffs, heard))
        print(f'{bid:5} {r:.3f} {flag}  ' + ('; '.join(diffs) if diffs else '(identical)'))
    md = ['# WHISPER transcript check', '', f'faster-whisper base.en (local), {len(rows)} beats. Similarity is word-level '
          '(difflib) after normalisation; under 0.90 = REVIEW.', '', '| Beat | Similarity | Result | Differences (script → heard) |',
          '|---|---|---|---|']
    md += [f"| {bid} | {r:.3f} | {flag} | {'; '.join(d) if d else 'identical'} |" for bid, r, flag, d, _ in rows]
    md += ['', '## Transcripts', ''] + [f'- **{bid}**: {heard}' for bid, _, _, _, heard in rows]
    (REEL / '_qc').mkdir(exist_ok=True)
    (REEL / '_qc/WHISPER.md').write_text('\n'.join(md) + '\n')
    print(f'WHISPER: {len(rows)} beats, {len(review)} REVIEW {review}')
    sys.exit(1 if review else 0)


if __name__ == '__main__':
    main()
