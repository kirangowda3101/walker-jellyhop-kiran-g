"""After Kokoro and make_clips.py: sets each beat's timing and builds the premixed master audio track.

    python3 tools/make_master.py REEL          e.g.  python3 tools/make_master.py _pilot   (run from the film folder)

Written by Claude Code, 2026-11-28, from the A7 film's make_master.py (same rules, footage found by shot.type):
- Remotion beats: 0.4 s lead + measured Kokoro voice + 1.2 s tail, rounded UP to a 30 fps frame;
  durationSeconds in the props is set to the same value.
- Footage beats (shot.type VIDEO): exactly the clip's counted frames (media/clips.json), so the clip plays at ratio
  1.000 (no retiming); the narration must fit inside the clip (0.4 s lead + voice + 0.3 s) or the script stops.
- No BOUT, no outro tail rule: this film has no ClaudeTitleOutro.
Master: REEL/audio/master.wav, 48 kHz stereo PCM, each beat's narration padded to its duration and concatenated.
"""
import json
import math
import re
import subprocess
import sys
from pathlib import Path

FILM = Path(__file__).resolve().parent.parent
FPS = 30
LEAD, TRAIL = 0.4, 1.2


def frames_up(sec):
    return math.ceil(sec * FPS - 1e-8) / FPS


def probe(path):
    r = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', str(path)],
                       check=True, capture_output=True, text=True)
    return float(r.stdout.strip())


def volume(path):
    r = subprocess.run(['ffmpeg', '-hide_banner', '-nostats', '-i', str(path), '-vn', '-af', 'volumedetect', '-f', 'null', '-'],
                       capture_output=True, text=True)
    return (float(re.search(r'mean_volume:\s*([-\d.]+)', r.stderr).group(1)),
            float(re.search(r'max_volume:\s*([-\d.]+)', r.stderr).group(1)))


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    reel = (FILM / sys.argv[1]).resolve()
    sheet_path = reel / 'beat_sheet.json'
    sheet = json.loads(sheet_path.read_text())
    clips_path = reel / 'media/clips.json'
    clips = json.loads(clips_path.read_text())['clips'] if clips_path.is_file() else {}
    work = reel / 'audio'
    work.mkdir(exist_ok=True)
    wavs, report = [], []
    for b in sheet['beats']:
        bid, text = b['beat_id'], b.get('narration_text') or ''
        if not text:
            sys.exit(f'STOPPED: {bid} has no narration')
        # Fallback (as the A7 film's make_master.py): regenerating the sheet from make_a8_sheet_v2.py drops Kokoro's
        # audio_file stamp; the narration file keeps its standard name. Checked 2026-11-28 that every unstamped beat's
        # narration_text is identical to the text it was voiced from.
        b.setdefault('audio_file', f'mp3/beat-{bid}.mp3')
        if not (reel / b['audio_file']).is_file():
            sys.exit(f'STOPPED: {bid} has no narration file')
        voice = probe(reel / b['audio_file'])
        lead = LEAD
        if b.get('shot', {}).get('type') == 'VIDEO':
            if bid not in clips:
                sys.exit(f'STOPPED: {bid} has no cut clip in media/clips.json')
            dur = clips[bid]['frames_30fps'] / FPS
            if lead + voice + 0.3 > dur + 1e-6:
                sys.exit(f'STOPPED: {bid} narration ({voice:.2f}s) does not fit its {dur:.3f}s clip')
        else:
            dur = frames_up(lead + voice + TRAIL)
        b['actual_duration_s'] = dur
        b['render_duration_s'] = dur
        b['narration_window_s'] = {'lead_silence': lead, 'voice': round(voice, 3), 'trailing_silence': round(dur - lead - voice, 3)}
        props = b['shot'].get('remotion', {}).get('props')
        if props is not None:
            props['durationSeconds'] = dur
        wav = work / f'seg-{bid}.wav'
        ms = int(round(lead * 1000))
        subprocess.run(['ffmpeg', '-y', '-v', 'error', '-i', str(reel / b['audio_file']), '-map', '0:a:0', '-vn',
                        '-af', f'adelay={ms}|{ms},apad', '-t', f'{dur:.6f}', '-ar', '48000', '-ac', '2',
                        '-c:a', 'pcm_s16le', str(wav)], check=True)
        wavs.append(wav)
        report.append((bid, dur, lead, voice, b.get('estimated_duration_s')))
    lst = work / 'segments.txt'
    lst.write_text(''.join(f"file '{w.resolve()}'\n" for w in wavs))
    master = work / 'master.wav'
    subprocess.run(['ffmpeg', '-y', '-v', 'error', '-f', 'concat', '-safe', '0', '-i', str(lst), '-c:a', 'pcm_s16le', str(master)],
                   check=True)
    total = sum(r[1] for r in report)
    got = probe(master)
    if abs(got - total) > 0.05:
        sys.exit(f'STOPPED: master is {got:.3f}s but the timeline is {total:.3f}s')
    sheet_path.write_text(json.dumps(sheet, indent=2, ensure_ascii=False) + '\n')
    for bid, d, lead, v, est in report:
        print(f'{bid:5} beat {d:7.3f}s  lead {lead:.1f}  voice {v:6.2f}s  (estimate {est}s)')
    m, p = volume(master)
    print(f'total {total:.3f}s · master {got:.3f}s · mean {m} dB · peak {p} dB')


if __name__ == '__main__':
    main()
