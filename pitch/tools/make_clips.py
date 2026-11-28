"""Cuts footage beats for the A8 pitch film from Kiran's screen recordings (run from the film folder).

    python3 tools/make_clips.py REEL BID [BID ...]        e.g.  python3 tools/make_clips.py _pilot B01

Written by Claude Code, 2026-11-28, after the A7 film's make_clips.py (same encoder settings, labels drawn with Pillow).
- The source, in/out times and crop come from the beat's shot.source_media in REEL/beat_sheet.json. The take's
  SHA-256 is checked first; a mismatch stops. The takes are only read.
- Decode: ffmpeg seeks to in_s, stops at out_s, crops 1272x714+4+66 (title bar and window edges removed), scales to
  3840x2160 with Lanczos, and resamples the variable-frame-rate recording to constant 30 fps with the fps filter,
  which repeats or drops whole frames (no interpolation, no blending).
- Every frame gets three burned-in label lines: the footage label, the generated-art notice
  ("In-game art: SDXL-generated") and an excerpt label (take, in/out, content) or, on held frames, "Held frame".
- Hold: if the beat's narration needs more time than the clip (0.4 s lead + Kokoro voice + 0.3 s, the A7 rule), the
  last frame is repeated for the difference, rounded up to a whole frame, labelled "Held frame".
Output: REEL/media/<BID>.mp4 (video only), REEL/media/clips.json; updates each beat's qc.contrast_regions.
"""
import hashlib
import json
import math
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

FILM = Path(__file__).resolve().parent.parent
# Label font: Lato Regular bundled with the Brutalist toolkit (SIL OFL 1.1, Lato-OFL.txt beside it).
# Was /System/Library/Fonts/SFNS.ttf until 2026-11-28 (switched for licensing clarity).
SANS = str(Path.home() / 'Documents/brutalist.art/runtime/remotion/public/fonts/Lato-Regular.ttf')
W, H, FPS = 3840, 2160, 30
CREAM, DARK = (250, 249, 245), (32, 37, 49, 230)
LEFT, TOP, GAP, SIZE = 150, 110, 104, 58
LEAD, TAIL_MIN = 0.4, 0.3
# Generated-art notice (added 2026-11-28): drawn on every frame of every footage clip, under the capture label.
NOTICE = 'In-game art: SDXL-generated'


def sha(p: Path) -> str:
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for chunk in iter(lambda: f.read(1 << 20), b''):
            h.update(chunk)
    return h.hexdigest()


def probe_duration(p: Path) -> float:
    r = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', str(p)],
                       check=True, capture_output=True, text=True)
    return float(r.stdout.strip())


def box(d, x, y, text):
    f = ImageFont.truetype(SANS, SIZE)
    w = int(f.getlength(text)) + 56
    if x + w > W - 150:
        sys.exit(f'STOPPED: label too wide ({w}px): {text}')
    d.rectangle([x, y, x + w, y + SIZE + 40], fill=DARK)
    d.text((x + 28, y + 14), text, font=f, fill=CREAM)
    return [x, y, x + w, y + SIZE + 40]


def draw_labels(d, lines):
    """Draws the label lines top-down (capture label, notice, excerpt or held-frame line); returns their boxes."""
    return [box(d, LEFT, TOP + i * GAP, t) for i, t in enumerate(lines)]


def label_lines(labels, second):
    return [labels[0], NOTICE, second]


def frames(src: Path, t_in: float, t_out: float, crop: str):
    vf = f'{crop},scale={W}:{H}:flags=lanczos,fps={FPS}'
    cmd = ['ffmpeg', '-v', 'error', '-ss', f'{t_in:.3f}', '-to', f'{t_out:.3f}', '-i', str(src), '-an',
           '-vf', vf, '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-']
    p = subprocess.Popen(cmd, stdout=subprocess.PIPE)
    while True:
        buf = p.stdout.read(W * H * 3)
        if not buf:
            break
        if len(buf) != W * H * 3:
            sys.exit('STOPPED: short frame read')
        yield Image.frombytes('RGB', (W, H), buf)
    p.stdout.close()
    if p.wait() != 0:
        sys.exit('STOPPED: ffmpeg decode failed')


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    reel = (FILM / sys.argv[1]).resolve()
    sheet_path = reel / 'beat_sheet.json'
    sheet = json.loads(sheet_path.read_text())
    beats = {b['beat_id']: b for b in sheet['beats']}
    rec_path = reel / 'media/clips.json'
    record = json.loads(rec_path.read_text()) if rec_path.is_file() else {'clips': {}}
    for bid in sys.argv[2:]:
        b = beats[bid]
        sm = b['shot']['source_media']
        # macOS names screen recordings with a narrow no-break space (U+202F) before "AM"; match it as a space.
        want = FILM.parent / sm['file']
        hits = [p for p in want.parent.iterdir() if p.name.replace(' ', ' ') == want.name]
        if len(hits) != 1:
            sys.exit(f'STOPPED: expected one file named {want.name!r}, found {len(hits)}')
        src = hits[0]
        if sha(src) != sm['sha256']:
            sys.exit(f'STOPPED: {src.name} does not match its recorded SHA-256')
        crop = 'crop=' + sm['crop'].split()[0].removeprefix('crop=')
        # Same fallback as make_master.py: an unstamped beat's narration keeps its standard file name.
        audio = reel / (b.get('audio_file') or f'mp3/beat-{bid}.mp3')
        if not audio.is_file():
            sys.exit(f'STOPPED: {bid} has no narration file {audio.name}')
        voice = probe_duration(audio)
        labels = b['shot']['labels']
        out = reel / f'media/{bid}.mp4'
        out.parent.mkdir(parents=True, exist_ok=True)
        enc = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}',
                                '-r', str(FPS), '-i', '-', '-c:v', 'libx264', '-preset', 'medium', '-crf', '14',
                                '-pix_fmt', 'yuv420p', str(out)], stdin=subprocess.PIPE)
        boxes, count, last = [[], [], []], 0, None
        for im in frames(src, sm['in_s'], sm['out_s'], crop):
            last = im
            v = im.copy()
            d = ImageDraw.Draw(v, 'RGBA')
            for i, bx in enumerate(draw_labels(d, label_lines(labels, labels[1]))):
                boxes[i].append(bx)
            enc.stdin.write(v.tobytes())
            count += 1
        clip_frames = count
        need = LEAD + voice + TAIL_MIN
        hold = max(0, math.ceil(need * FPS - 1e-8) - clip_frames)
        if hold:
            v = last.copy()
            d = ImageDraw.Draw(v, 'RGBA')
            for i, bx in enumerate(draw_labels(d, label_lines(labels, f'Held frame · {sm["out_s"]:.2f} s, the last frame shown'))):
                boxes[i].append(bx)
            for _ in range(hold):
                enc.stdin.write(v.tobytes())
                count += 1
        enc.stdin.close()
        if enc.wait() != 0:
            sys.exit('STOPPED: encoder failed')
        r = subprocess.run(['ffprobe', '-v', 'error', '-count_frames', '-select_streams', 'v:0', '-show_entries',
                            'stream=nb_read_frames,width,height,r_frame_rate', '-of', 'json', str(out)],
                           check=True, capture_output=True, text=True)
        s = json.loads(r.stdout)['streams'][0]
        if (s['width'], s['height'], int(s['nb_read_frames']), s['r_frame_rate']) != (W, H, count, f'{FPS}/1'):
            sys.exit(f'STOPPED: {out.name} is {s}')
        regions = []
        for i, name in ((0, 'footage label'), (1, 'generated-art notice'), (2, 'excerpt label')):
            bs = boxes[i]
            regions.append({'label': name, 'box': [round(max(x[0] for x in bs) / W, 4), round(max(x[1] for x in bs) / H, 4),
                                                   round(min(x[2] for x in bs) / W, 4), round(min(x[3] for x in bs) / H, 4)]})
        b.setdefault('qc', {})['contrast_regions'] = regions
        b['qc']['contrast_reason'] = ('The game is a dim dinner table by design. The essential text is the three burned-in '
                                      'label lines; each line\'s region (its box in every frame) is tested instead.')
        sm['clip_frames_30fps'] = clip_frames
        sm['hold_frames_30fps'] = hold
        record['clips'][bid] = {'path': f'media/{bid}.mp4', 'source': sm['file'], 'source_sha256': sm['sha256'],
                                'in_s': sm['in_s'], 'out_s': sm['out_s'], 'crop': crop, 'clip_frames_30fps': clip_frames,
                                'hold_frames_30fps': hold, 'frames_30fps': count, 'duration_s': count / FPS,
                                'voice_s': round(voice, 3), 'sha256': sha(out), 'label_regions': regions, 'notice': NOTICE}
        print(f'{bid}: {clip_frames} clip frames + {hold} held = {count} frames, {count / FPS:.3f} s (voice {voice:.2f} s)')
    rec_path.write_text(json.dumps(record, indent=1, ensure_ascii=False) + '\n')
    sheet_path.write_text(json.dumps(sheet, indent=2, ensure_ascii=False) + '\n')


if __name__ == '__main__':
    main()
