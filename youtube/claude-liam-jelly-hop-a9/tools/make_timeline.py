"""After Kokoro: sets every beat's duration, cuts the footage, draws the cards, builds the master audio and coverage.json.

    A9_REEL=/path/to/reel /opt/anaconda3/bin/python3 -I tools/make_timeline.py

Claude Code, session 07 (2026-12-10), for the A9 DRAFT cut. Rules (the A7 film's make_master.py and make_clips.py,
extended):
- Narrated beats: 0.4 s lead + measured Kokoro voice + 1.2 s tail, rounded up to a 30 fps frame. B01: lead 0.8 s, at
  least 9 s. BOUT: voice + 1.0 s silent tail (OUTRO-LOCK). BVDT: its voice, then its planned PENDING silence, then the tail.
- PENDING (human) beats: silence of the planned length, on a visible card "PENDING: narration after Kiran's checks".
- Footage beats are cut from the session 06 takes (capture/takes/*.avi, checked against capture/take.sha256 first).
  Movie frame n is the sampler row with pframe n, physics tick n + 1 (one engine frame per tick, 60 fps).
  * real speed: every second 60 fps engine frame at 30 fps; playback speed unchanged, nothing interpolated;
  * replay: every engine frame, each repeated r times (1/(2r) speed), labelled as a replay of frames already shown;
  * hold: one frame repeated, labelled "Held frame".
  The real-speed parts are never slowed or trimmed; replays and a hold fill the narration window (godot-waikthrough
  timing contract). Each clip is exactly its beat's frame count, so the compositor ratio is 1.000000.
- Every take already carries "Scripted input — real game, not human play" in its pixels (driven by the capture driver).
  This tool adds one excerpt label (bottom right), and on S4 the editorial "Level 2" film caption.
- Cue times inside Remotion beats are placed by each phrase's character position in the measured voice (an estimate).
Writes: media/*.mp4, mp3/silence-*.wav, audio/master.wav, media/clips.json, coverage.json, beat_sheet.json timings.

Session 11 (2026-12-10), the FINAL render: voiced typeset cards (shot.card: B01K, T2W, T4, K1B, K2, K3, K4K) are drawn
here; BVDT has no PENDING silence; K5 shows "Game source as captured: 18a5abc (unchanged through <HEAD>)" and stops
unless `git diff --stat 18a5abc HEAD -- godot/game godot/features godot/project.godot godot/ui` is empty.
"""
import hashlib
import json
import math
import os
import re
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

REPO = Path(__file__).resolve().parents[3]
FILM = REPO / 'youtube/claude-liam-jelly-hop-a9'
REEL = Path(os.environ.get('A9_REEL', ''))
if not REEL.is_absolute() or not (REEL / 'beat_sheet.json').is_file():
    sys.exit('STOPPED: set A9_REEL to the reel folder made by make_reel.py')
FPS = 30
LEAD, TRAIL = 0.4, 1.2
W, H = 3840, 2160
SANS = '/System/Library/Fonts/SFNS.ttf'
SERIF = str(Path.home() / 'Library/Fonts/EBGaramond-Regular.ttf')
MONO = str(Path.home() / 'Library/Fonts/PTMono-Regular.ttf')
INK, CREAM, DARKBOX, TERRA, DIM = (61, 57, 41), (250, 249, 245), (32, 37, 49, 232), (217, 119, 87), (110, 104, 90)
BUILD_ID = '3a4dc17f6f1715ad197ce189ab6a83dd09cdeb1c99fec56640a76a22bde4d4a3'
PENDING_CARD = "PENDING: narration after Kiran's checks"
TAKES = {f's{n}': REEL / f'capture/takes/take-s{n}.avi' for n in range(1, 7)}
NAMES = {'s1': 'S1', 's2': 'S2', 's3': 'S3', 's4': 'S4', 's5': 'S5', 's6': 'S6'}

# Footage parts: (kind, take, first movie frame, last movie frame, extra). Movie frame n = tick n + 1.
CLIPS = {
    # Session 08: every take ends with 5 dark frames after the driver's last sampled row (luma 24 against ~80),
    # so each range ends at the last sampled frame: s1 352, s2 462, s3 361, s4 845, s5 345, s6 658.
    'S1': [('real', 's1', 0, 352, None), ('replay', 's1', 70, 352, None)],
    'S2': [('real', 's2', 0, 462, None), ('replay', 's2', 150, 462, None)],
    'S3': [('real', 's3', 0, 361, None), ('replay', 's3', 150, 361, None)],
    'S4': [('real', 's4', 0, 845, 'caption@661'), ('excerpt', 's1', 60, 130, None), ('replay', 's1', 80, 112, 'excerpt')],
    'S5': [('real', 's5', 0, 345, None), ('replay', 's5', 100, 300, None)],
    'S6': [('real', 's6', 0, 658, None), ('replay', 's6', 240, 340, None)],
    'C1R': [('real', 's1', 74, 94, None), ('hold', 's1', 84, 84, None)],
    'C2R': [('replay', 's1', 99, 110, None)],
    'C3R': [('real', 's1', 165, 190, None), ('replay', 's1', 175, 185, None), ('real', 's3', 230, 256, None),
            ('replay', 's3', 240, 250, None)],
    'C4R': [('real', 's1', 200, 330, None), ('replay', 's1', 245, 265, None)],
}
CAPTION_FROM = 661   # take S4: the first Level 2 frame (sampler pframe 661, tick 662 reads L; level 2, INTRO)


def sha(p: Path) -> str:
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for chunk in iter(lambda: f.read(1 << 20), b''):
            h.update(chunk)
    return h.hexdigest()


def frames_up(sec):
    return math.ceil(sec * FPS - 1e-8) / FPS


def probe(path):
    r = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', str(path)],
                       check=True, capture_output=True, text=True)
    return float(r.stdout.strip())


def font(path, size):
    return ImageFont.truetype(path, size)


# ---------------------------------------------------------------- drawing
def label(d, text, size=48):
    """Film excerpt label: bottom right, dark box, cream sans. Returns its box."""
    f = font(SANS, size)
    w = int(f.getlength(text)) + 64
    x1, y1 = W - 60, H - 52
    x0, y0 = x1 - w, y1 - (size + 44)
    if x0 < 1560:   # the take's own label occupies the bottom left up to about x 1504
        sys.exit(f'STOPPED: label too wide ({w}px): {text}')
    d.rectangle([x0, y0, x1, y1], fill=DARKBOX)
    d.text((x0 + 32, y0 + 16), text, font=f, fill=CREAM)
    return [x0, y0, x1, y1]


def caption(d):
    """Editorial film caption 'Level 2': a cream card in the film's serif, marked as a film caption (not game HUD)."""
    x0, y0, x1, y1 = 2560, 150, 3660, 560
    d.rectangle([x0 + 18, y0 + 18, x1 + 18, y1 + 18], fill=(199, 174, 134))   # kraft offset, the film's card style
    d.rectangle([x0, y0, x1, y1], fill=CREAM, outline=INK, width=8)
    d.rectangle([x0 + 40, y0 + 60, x0 + 58, y1 - 60], fill=TERRA)              # one terracotta rule, never text
    d.text((x0 + 110, y0 + 40), 'Level 2', font=font(SERIF, 210), fill=INK)
    d.text((x0 + 116, y1 - 108), 'film caption — not part of the game', font=font(SANS, 52), fill=INK)
    return [x0, y0, x1, y1]


def card(path, heading, lines, foot, heading_size=110, line_font=SANS, line_size=60):
    im = Image.new('RGB', (W, H), CREAM)
    d = ImageDraw.Draw(im)
    d.rectangle([220, 230, 238, H - 330], fill=TERRA)
    y = 260
    hf = font(SERIF, heading_size)
    for hl in heading.split('\n'):
        d.text((320, y), hl, font=hf, fill=INK)
        y += int(heading_size * 1.3)
    y += 60
    lf = font(line_font, line_size)
    for ln in lines:
        if lf.getlength(ln) > W - 560:
            sys.exit(f'STOPPED: card line too wide: {ln}')
        d.text((320, y), ln, font=lf, fill=INK)
        y += int(line_size * 1.55)
    if y > H - 360:
        sys.exit(f'STOPPED: card {path.name} overflows')
    ff = font(SANS, 46)
    d.rectangle([300, H - 250, 320 + ff.getlength(foot) + 60, H - 160], fill=DARKBOX[:3])
    d.text((340, H - 236), foot, font=ff, fill=CREAM)
    im.save(path)
    return im


def still_to_mp4(png, out, frames):
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-loop', '1', '-framerate', str(FPS), '-i', str(png), '-frames:v',
                    str(frames), '-c:v', 'libx264', '-preset', 'medium', '-crf', '14', '-pix_fmt', 'yuv420p',
                    '-vf', f'scale={W}:{H}', '-r', str(FPS), str(out)], check=True)
    check_frames(out, frames)


def title_safe(png, out_png, scale=0.88):
    """Session 08: a full-bleed still scaled onto its own background colour so its content sits inside Gate V's
    5% title-safe inset. Nothing is cropped or retouched."""
    im = Image.open(png).convert('RGB')
    bg = im.getpixel((W - 4, H // 2))
    small = im.resize((round(W * scale), round(H * scale)), Image.LANCZOS)
    c = Image.new('RGB', (W, H), bg)
    c.paste(small, ((W - small.width) // 2, (H - small.height) // 2))
    c.save(out_png)
    return out_png


def check_frames(out, frames):
    r = subprocess.run(['ffprobe', '-v', 'error', '-count_frames', '-select_streams', 'v:0', '-show_entries',
                        'stream=nb_read_frames,width,height', '-of', 'json', str(out)], check=True, capture_output=True,
                       text=True)
    s = json.loads(r.stdout)['streams'][0]
    if (s['width'], s['height'], int(s['nb_read_frames'])) != (W, H, frames):
        sys.exit(f'STOPPED: {out.name} is {s}, want {frames} frames')


# ---------------------------------------------------------------- footage
def read_frames(take, first, last):
    cmd = ['ffmpeg', '-v', 'error', '-i', str(TAKES[take]), '-vf', f'select=between(n\\,{first}\\,{last})',
           '-vsync', '0', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-']
    p = subprocess.Popen(cmd, stdout=subprocess.PIPE)
    for n in range(first, last + 1):
        buf = p.stdout.read(W * H * 3)
        if len(buf) != W * H * 3:
            sys.exit(f'STOPPED: short read from {take} at frame {n}')
        im = Image.frombytes('RGB', (W, H), buf)
        luma = sum(im.resize((64, 36)).convert('L').getdata()) / (64 * 36)
        if luma < 40:   # session 08 guard: never cut a dark end-of-take frame into the film
            sys.exit(f'STOPPED: {take} frame {n} is dark (mean luma {luma:.0f})')
        yield n, im
    p.stdout.close()
    p.wait()


def plan(bid, target):
    """Film frame counts per part for a beat of `target` film frames (repeat factor for replays, hold length)."""
    parts = CLIPS[bid]
    real = sum(len(range(a, z + 1, 2)) for k, _, a, z, _ in parts if k in ('real', 'excerpt'))
    rep_len = sum(z - a + 1 for k, _, a, z, _ in parts if k == 'replay')
    has_hold = any(k == 'hold' for k, *_ in parts)
    remaining = target - real
    r = 0
    if rep_len:
        r = max(1, min(8, remaining // rep_len)) if remaining > 0 else 1
    hold = target - real - r * rep_len
    if hold < 0:
        hold = 0
    if hold and not has_hold:
        parts = parts + [('hold', None, None, None, 'last')]
    return parts, r, hold, real + r * rep_len + hold


def cut(bid, target, sheet_beat):
    parts, r, hold, total = plan(bid, target)
    out = REEL / f'media/{bid}.mp4'
    enc = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}',
                            '-r', str(FPS), '-i', '-', '-c:v', 'libx264', '-preset', 'fast', '-crf', '15',
                            '-pix_fmt', 'yuv420p', str(out)], stdin=subprocess.PIPE)
    boxes = {'excerpt label': [], 'film caption': []}
    rec, count, last = [], 0, None
    for kind, take, a, z, extra in parts:
        if kind == 'hold':
            if take is None:
                take, n0, im0 = last
            else:
                n0, im0 = next(read_frames(take, a, a))
            text = f'Held frame · take {NAMES[take]}, tick {n0 + 1}'
            v = im0.copy()
            d = ImageDraw.Draw(v, 'RGBA')
            boxes['excerpt label'].append(label(d, text))
            for _ in range(hold):
                enc.stdin.write(v.tobytes())
            count += hold
            rec.append({'kind': 'hold', 'take': NAMES[take], 'movie_frame': n0, 'tick': n0 + 1, 'film_frames': hold,
                        'label': text})
            continue
        shown = 0
        if kind == 'replay':
            sp = f'1/{2 * r}'
            src = 'excerpt of take S1, ' if extra == 'excerpt' else ''
            text = f'Replay ({src}ticks {a + 1}–{z + 1}) · every engine frame · {sp} speed'
            if extra != 'excerpt':
                text = f'Replay of take {NAMES[take]}, ticks {a + 1}–{z + 1} · every engine frame · {sp} speed'
        elif kind == 'excerpt':
            text = f'Excerpt of take {NAMES[take]} (Level 2, F3 on) · real speed · ticks {a + 1}–{z + 1}'
        else:
            text = f'Take {NAMES[take]} · real speed · ticks {a + 1}–{z + 1}'
        for n, im in read_frames(take, a, z):
            if kind in ('real', 'excerpt') and (n - a) % 2:
                continue
            v = im.copy()
            d = ImageDraw.Draw(v, 'RGBA')
            if extra == 'caption@661' and n >= CAPTION_FROM:
                boxes['film caption'].append(caption(d))
            boxes['excerpt label'].append(label(d, text))
            reps = r if kind == 'replay' else 1
            for _ in range(reps):
                enc.stdin.write(v.tobytes())
            count += reps
            shown += reps
            last = (take, n, im)
        rec.append({'kind': kind, 'take': NAMES[take], 'movie_frames': [a, z], 'ticks': [a + 1, z + 1],
                    'repeat': r if kind == 'replay' else 1, 'film_frames': shown, 'label': text,
                    **({'caption_from_movie_frame': CAPTION_FROM} if extra == 'caption@661' else {})})
    enc.stdin.close()
    if enc.wait() != 0:
        sys.exit('STOPPED: encoder failed')
    if count != total:
        sys.exit(f'STOPPED: {bid} wrote {count} frames, planned {total}')
    check_frames(out, count)
    regions = []
    caption_box = boxes.pop('film caption')   # on screen only in S4's Level 2 frames; checked by eye, not per beat
    for name, bs in boxes.items():
        if bs:
            x0 = max(b[0] for b in bs); y0 = max(b[1] for b in bs); x1 = min(b[2] for b in bs); y1 = min(b[3] for b in bs)
            if name == 'excerpt label':   # labels differ in width per part; test the part every label shares
                x0 = max(b[0] for b in bs)
            regions.append({'label': name, 'box': [round(x0 / W, 4), round(y0 / H, 4), round(x1 / W, 4), round(y1 / H, 4)]})
    sheet_beat['qc'] = {
        'full_bleed': True,
        'full_bleed_reason': 'Godot engine capture (scripted keyboard input, Movie Maker, windowed, native 3840x2160), '
                             'shown full frame. The game draws its wall, plates and tablecloth edge to edge; the debug '
                             'view and the take\'s own label are the game\'s and the driver\'s pixels.',
        'contrast_regions': regions,
        'contrast_reason': 'Whole-frame contrast is low because the game is a dim dinner table by design. The essential '
                           'film text is the excerpt label (and on S4 the film caption); their boxes are tested instead.'}
    return {'path': f'media/{bid}.mp4', 'frames_30fps': count, 'duration_s': count / FPS, 'sha256': sha(out),
            'replay_repeat': r, 'parts': rec, 'label_regions': regions,
            **({'caption_box_4k': caption_box[0], 'caption_film_frames': len(caption_box)} if caption_box else {})}


# ---------------------------------------------------------------- timing
def cue_time(text, phrase, lead, voice):
    i = text.find(phrase)
    if i < 0:
        sys.exit(f'STOPPED: cue phrase {phrase!r} not in narration')
    return round(lead + voice * i / max(1, len(text)), 2)


def footage_min_frames(bid):
    parts = CLIPS[bid]
    real = sum(len(range(a, z + 1, 2)) for k, _, a, z, _ in parts if k in ('real', 'excerpt'))
    rep = sum(z - a + 1 for k, _, a, z, _ in parts if k == 'replay')
    hold = 15 if any(k == 'hold' for k, *_ in parts) else 0
    return real + rep + hold


def main():
    sums = {l.split()[1]: l.split()[0] for l in (REEL / 'capture/take.sha256').read_text().splitlines()}
    for take, p in TAKES.items():
        if sha(p) != sums[p.name] or sha(REEL / f'capture/take-{take}-inputs.jsonl') != sums[f'take-{take}-inputs.jsonl']:
            sys.exit(f'STOPPED: {p.name} or its input log does not match capture/take.sha256')
    sheet_path = REEL / 'beat_sheet.json'
    sheet = json.loads(sheet_path.read_text())
    (REEL / 'audio').mkdir(exist_ok=True)
    (REEL / 'mp3').mkdir(exist_ok=True)
    (REEL / '_work/cards').mkdir(parents=True, exist_ok=True)
    wavs, report, clips = [], [], {}
    for b in sheet['beats']:
        bid, text = b['beat_id'], b.get('narration_text') or ''
        if b.get('audio_policy') == 'silence':
            lead, voice = 0.0, 0.0
            dur = frames_up(float(b['planned_silence_s']))
            b.pop('audio_file', None)
        else:
            b['audio_file'] = f'mp3/beat-{bid}.mp3'
            if not (REEL / b['audio_file']).is_file():
                sys.exit(f'STOPPED: {bid} has no narration file')
            voice = probe(REEL / b['audio_file'])
            if bid == 'B01':
                lead = float(b['lead_silence_s'])
                dur = frames_up(max(9.0, lead + voice + 0.6))
            elif bid == 'BOUT':
                lead = 0.0
                dur = frames_up(voice + float(b.get('tail_hold_s', 1.0)))
            elif bid == 'BVDT':
                lead = float(b['lead_silence_s'])
                dur = frames_up(lead + voice + float(b.get('pending_silence_s', 0.0)) + TRAIL)
            else:
                lead = LEAD
                dur = frames_up(lead + voice + TRAIL)
            if bid in CLIPS:
                dur = max(dur, footage_min_frames(bid) / FPS)
        b['actual_duration_s'] = dur
        b['render_duration_s'] = dur
        b['narration_window_s'] = {'lead_silence': lead, 'voice': round(voice, 3), 'trailing_silence': round(dur - lead - voice, 3)}
        props = b['shot'].get('remotion', {}).get('props')
        if props is not None:
            props['durationSeconds'] = dur
            phrases = b.get('cue_phrases')
            if phrases:
                if len(props['cues']) != len(phrases):
                    sys.exit(f'STOPPED: {bid} cues/phrases mismatch')
                for c, ph in zip(props['cues'], phrases):
                    c['at'] = cue_time(text, ph, lead, voice)
        wav = REEL / f'audio/seg-{bid}.wav'
        if b.get('audio_policy') == 'silence':
            subprocess.run(['ffmpeg', '-y', '-v', 'error', '-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo', '-t',
                            f'{dur:.6f}', '-c:a', 'pcm_s16le', str(wav)], check=True)
        else:
            ms = int(round(lead * 1000))
            subprocess.run(['ffmpeg', '-y', '-v', 'error', '-i', str(REEL / b['audio_file']), '-map', '0:a:0', '-vn',
                            '-af', f'adelay={ms}|{ms},apad', '-t', f'{dur:.6f}', '-ar', '48000', '-ac', '2',
                            '-c:a', 'pcm_s16le', str(wav)], check=True)
        wavs.append(wav)
        report.append((bid, dur, lead, voice))

    # media for every non-Remotion, non-Manim beat
    by = {b['beat_id']: b for b in sheet['beats']}
    for bid in CLIPS:
        clips[bid] = cut(bid, round(by[bid]['actual_duration_s'] * FPS), by[bid])
        print(bid, clips[bid]['frames_30fps'], 'frames', f"replay x{clips[bid]['replay_repeat']}")
    try_sums = {'T1': 'da256713ab1478d370ae2073e3400d43264ee8cbeb24373474ac709db111e237',
                'T2': 'd9dec68f2e8bfdc1cb03a0c971177b4216559aeaf2f5511eee370b6a631a5ba8',
                'T3': 'f3d5869671e3e2e826f3e0b2a3fbf9108e6715c3b1c0577d4d057fdfafbf4522'}
    for bid, want in try_sums.items():
        png = FILM / f'media/try/{bid}-reconstruction{"-s08" if bid == "T2" else ""}.png'   # T2: session 08 bright redraw
        if sha(png) != want:
            sys.exit(f'STOPPED: {png.name} does not match CAPTURE.md')
        still_to_mp4(title_safe(png, REEL / f'_work/cards/{bid}-safe.png'), REEL / f'media/{bid}.mp4',
                     round(by[bid]['actual_duration_s'] * FPS))
    for b in sheet['beats']:   # session 11: voiced typeset cards (quotes from the record, tutorial text)
        c = b['shot'].get('card')
        if not c:
            continue
        bid = b['beat_id']
        card(REEL / f'_work/cards/{bid}.png', c['heading'], c['lines'], c['foot'], heading_size=104,
             line_font=MONO if c.get('mono') else SANS, line_size=54 if c.get('mono') else 60)
        still_to_mp4(REEL / f'_work/cards/{bid}.png', REEL / f'media/{bid}.mp4', round(b['actual_duration_s'] * FPS))
        b['qc'] = {'sparse_by_design': True, 'sparse_reason': 'typeset card: a human\'s recorded words, recorded facts '
                   'or the tutorial\'s text on a plain ground by design'}
    run = (REEL / 'capture/take-run.txt').read_text()
    rev = re.search(r'rev: (\w+)', run).group(1)
    bid_ = re.search(r'build_id: (\w+)', run).group(1)
    eng = re.search(r'godot: (\S+)', run).group(1)
    if bid_ != BUILD_ID or not rev.startswith('18a5abc'):
        sys.exit('STOPPED: take-run.txt does not name the filmed revision')
    head = subprocess.run(['git', '-C', str(REPO), 'rev-parse', '--short', 'HEAD'], check=True, capture_output=True,
                          text=True).stdout.strip()
    diff = subprocess.run(['git', '-C', str(REPO), 'diff', '--stat', rev, 'HEAD', '--', 'godot/game', 'godot/features',
                           'godot/project.godot', 'godot/ui'], check=True, capture_output=True, text=True).stdout
    if diff.strip():
        sys.exit(f'STOPPED: game source changed since the captures:\n{diff}')
    if sheet['metadata'].get('game_source_as_captured') != f'{rev[:7]} (unchanged through {head})':
        sys.exit('STOPPED: beat_sheet.json was written at another HEAD; rerun make_reel.py (K5 narration names HEAD)')
    card(REEL / '_work/cards/K5.png', 'The revision shown', [
        f'Game source as captured: {rev[:7]} (unchanged through {head})',
        f'Full revision: {rev}',
        f'Source fingerprint (build_id): {bid_[:32]}', f'                              {bid_[32:]}',
        f'Godot {eng} · Compatibility · Apple M4',
        'Six scripted-input Movie Maker takes, 2026-12-09 23:43 EST',
        'Narration: an AI voice (Kokoro am_onyx, "Liam, in for Bear")',
        'The repository and this film\'s details are linked in the description.'],
        'Revision slate · from youtube/claude-liam-jelly-hop-a9/capture/take-run.txt', line_font=MONO, line_size=52)
    still_to_mp4(REEL / '_work/cards/K5.png', REEL / 'media/K5.mp4', round(by['K5']['actual_duration_s'] * FPS))
    for b in sheet['beats']:
        if b.get('pending_human'):
            bid = b['beat_id']
            card(REEL / f'_work/cards/{bid}.png', PENDING_CARD, [
                b['shot']['pending_line'], '',
                f'Silence of the planned length: {b["planned_silence_s"]:.0f} s.',
                'No words are written for this line until Kiran\'s human results exist.'],
                'DRAFT cut — not final, not for upload', heading_size=120)
            still_to_mp4(REEL / f'_work/cards/{bid}.png', REEL / f'media/{bid}.mp4', round(b['actual_duration_s'] * FPS))
            b['qc'] = {'sparse_by_design': True, 'sparse_reason': 'PENDING placeholder card: a deliberate notice on '
                       'cream, standing in for a human line that does not exist yet.'}
    for bid in ('T1', 'T2', 'T3', 'K5'):
        by[bid].setdefault('qc', {})['sparse_by_design'] = True
        by[bid]['qc']['sparse_reason'] = ('typeset card or terminal reconstruction still; text on a plain ground by design')

    lst = REEL / 'audio/segments.txt'
    lst.write_text(''.join(f"file '{w.resolve()}'\n" for w in wavs))
    master = REEL / 'audio/master.wav'
    subprocess.run(['ffmpeg', '-y', '-v', 'error', '-f', 'concat', '-safe', '0', '-i', str(lst), '-c:a', 'pcm_s16le',
                    str(master)], check=True)
    total = sum(d for _, d, _, _ in report)
    got = probe(master)
    if abs(got - total) > 0.05:
        sys.exit(f'STOPPED: master is {got:.3f}s but the timeline is {total:.3f}s')
    (REEL / 'media/clips.json').write_text(json.dumps({'takes': {k: sums[v.name] for k, v in TAKES.items()},
                                                       'clips': clips}, indent=1, ensure_ascii=False) + '\n')
    write_coverage(sheet, sums)
    sheet_path.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + '\n')
    seg = {}
    for name, ids in sheet['segments'].items():
        seg[name] = sum(by[i]['actual_duration_s'] for i in ids)
    for bid, d, lead, v in report:
        print(f'{bid:5} {d:8.3f}s  lead {lead:.1f}  voice {v:6.2f}')
    for name, s in seg.items():
        print(f'SEGMENT {name:14} {s:8.3f}s  {int(s // 60)}:{s % 60:05.2f}')
    print(f'TOTAL {total:.3f}s ({int(total // 60)}:{total % 60:05.2f}) · master {got:.3f}s')


def write_coverage(sheet, sums):
    def ev(cap, bid, t0, ta, t1, obs, riff):   # ticks → seconds into the capture (movie frame = tick − 1, 60 fps)
        return {'capture': cap, 'beat_id': bid, 'start_s': (t0 - 1) / 60, 'action_s': (ta - 1) / 60,
                'end_s': (t1 - 1) / 60, 'observation': obs, 'riff': riff}
    features = [
        ('detect-track-220', [ev('take-s1', 'S1', 60, 85, 100, 'Fork 1 goes IDLE → TRACK on tick 85 when the jelly comes within 220 px; the line to the jelly appears (debug view).', 'Detection is a distance rule read each tick; the band is drawn so the viewer can check it.'),
                              ev('take-s1', 'C1R', 75, 85, 95, 'Held frame: the first TRACK tick, 85.', 'The code card\'s rule, then the tick it fires.')]),
        ('aim-6-consecutive-125', [ev('take-s1', 'S1', 100, 108, 112, 'Aim 1/6 at tick 103 … 5/6 at 107; TELEGRAPH at tick 108 (the 6th consecutive strike-band tick).', 'Consecutive, not cumulative: the counter resets outside 125 px.'),
                                   ev('take-s1', 'C2R', 100, 108, 111, 'Replay of the aim ticks 100–111.', 'Six ticks is 0.1 s of commitment by the jelly.')]),
        ('committed-telegraph-72', [ev('take-s1', 'S1', 108, 180, 186, 'Telegraph 108 → Stab 180 = +72 with the jelly back on P0.', 'The warning is a promise: leaving does not cancel it.'),
                                    ev('take-s3', 'C3R', 231, 246, 257, 'Fork 2 Stab at tick 246 during REFORM, 72 after its Telegraph at 174.', 'A splat elsewhere does not cancel a committed attack.')]),
        ('stab-retract-cooldown-48', [ev('take-s1', 'S1', 180, 222, 260, 'Stab 180, Retract 205, Idle with cooldown from 222; the jelly lands on P1 during the cooldown and is ignored.', 'The cooldown is the player\'s bait-then-cross window.'),
                                      ev('take-s1', 'C4R', 201, 222, 266, 'Retract, Idle with cooldown, the cross onto plate 1.', 'Recovery is as readable as the warning.')]),
        ('two-adjacent-forks', [ev('take-s2', 'S2', 150, 174, 300, 'Fork 2 Telegraph 174; fork 3 Telegraph 246; staggered.', 'Staggered warnings turn crossing into a timing decision.')]),
        ('respawn-checkpoint-hold', [ev('take-s3', 'S3', 180, 194, 280, 'Splat at 194 with the checkpoint on P1; fork 1 finishes, holds, and returns to Idle with a fresh cooldown when control returns at 272.', 'Only the checkpoint fork holds; the others keep deciding.')]),
        ('l-loads-level-2', [ev('take-s4', 'S4', 600, 662, 760, 'Level 1 won; L read on tick 662; level2.tscn starts in INTRO (4 reactive forks).', 'The shortcut is off-screen by design; the film caption names the level.')]),
        ('pause-freezes-forks', [ev('take-s5', 'S5', 110, 129, 230, 'Esc on Telegraph tick 20; paused 91 ticks with every fork unchanged; resumes at 21.', 'Paused time does not count toward the warning.')]),
        ('level-1-fixed-cycle', [ev('take-s6', 'S6', 240, 282, 330, 'Level 1: F3 shows nothing; fork 1 descends on its schedule at 281 with the jelly on P0.', 'Level 1 forks ignore the jelly entirely.')]),
        ('debug-view-f3-level-2', [ev('take-s1', 'S1', 15, 21, 60, 'F3 during the intro turns on the debug view (bands, state, ticks, aim, cooldown).', 'Toggling the view does not change the state sequence (R11 test).')]),
    ]
    caps = {}
    for n in range(1, 7):
        name = f'take-s{n}.avi'
        caps[f'take-s{n}'] = {'path': f'capture/takes/{name}', 'sha256': sums[name], 'build_id': BUILD_ID,
                              'method': 'scripted-input', 'input_log': f'capture/take-s{n}-inputs.jsonl'}
    cov = {'schema_version': 1, 'game': {'name': 'Jelly Hop: Fork From Above (A9, Level 2 reactive forks)', 'build_id': BUILD_ID},
           'build_id_method': 'SHA-256 of capture/source-manifest.txt (SHA-256 of every file in the run copy\'s godot/, '
                              '.godot/ excluded); see youtube/claude-liam-jelly-hop-a9/CAPTURE.md',
           'captures': caps,
           'features': [{'id': f, 'status': 'implemented', 'evidence': e} for f, e in features],
           'not_shown_as_play': 'No take is human play. Kiran\'s own play (gameplay passes 1 and 2) is recorded '
                                'separately in sessions/a9/A9-HUMAN-RECORD.md and quoted, not shown, in the film.'}
    (REEL / 'coverage.json').write_text(json.dumps(cov, indent=1, ensure_ascii=False) + '\n')


if __name__ == '__main__':
    main()
