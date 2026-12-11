"""Writes the A9 film's beat_sheet.json and its paperwork (FACTCHECK.md, SHOTLIST.md, PROMPTS.md) into the reel.

    A9_REEL=/path/to/reel python3 -I tools/make_reel.py

Claude Code, session 07 (2026-12-10). Same chassis as the A7 film's tools (youtube/claude-liam-jelly-hop-a7/tools/),
for a DRAFT cut that waits for Kiran's human observations:
- Narration is copied verbatim from SCRIPT.md. Only lines that are not PENDING are voiced. A beat whose code card
  is followed by its result footage (C1-C4) is split in two (Cn, CnR) at a sentence boundary; no words change.
- Every PENDING (human) line becomes a silent PENDING card ("PENDING: narration after Kiran's checks") of the
  planned length (audio_policy "silence"), or, inside BVDT, a visible PENDING line plus the same planned silence.
  No words are invented for them.
- Code on screen is read from git revision 18a5abc (the revision the takes show) by line range, never retyped.
- Footage, stills and cards are made after Kokoro by tools/make_timeline.py, which also sets every duration.

Session 11 (2026-12-10), the FINAL render: every PENDING (human) slot is filled from the record, and nothing else:
- B01K, K1B, K3, K4K quote Kiran's "Short answers" (a)-(d) word for word (sessions/a9/A9-HUMAN-RECORD.md); K2 states
  the tryout's bounded facts (sessions/a9/A9-TRYOUT-AN.md); BVDT carries only the bounded verdict. quoted() stops the
  build if a quotation is not found verbatim in its record file.
- T2W (new) typesets the tutorial's first-tick worked example; T4 is typeset from teach/TUTORIAL.md section 8.
- K5 states "Game source as captured: 18a5abc (unchanged through <HEAD>)", that the narration is an AI voice, and that
  the repository and film details are linked in the description. No PENDING card or planned silence remains.
"""
import json
import os
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
REEL = Path(os.environ.get('A9_REEL', ''))
if not REEL.is_absolute() or not REEL.is_dir():
    sys.exit('STOPPED: set A9_REEL to an existing absolute reel folder (outside git)')
REV = '18a5abc'
REV_FULL = '18a5abc1eed338cb59aa532826ba8ab68c27a346'
TITLE = 'Teach a Fork to Think: a State Machine in Godot 4'   # Kiran's decision, 2026-12-10 (the session 07/08 draft used the working title 'Teach one game-AI technique: the reactive fork')
SLUG = 'claude-liam-jelly-hop-a9'   # session 11: final render (the draft was 'claude-liam-jelly-hop-a9-DRAFT-pending-human')
TOPIC = 'JELLY HOP · GAME AI'
PENDING_CARD = "PENDING: narration after Kiran's checks"
WPS = 2.6
REC = 'Godot editor reconstruction, not a screenshot'


RECORD = REPO / 'sessions/a9/A9-HUMAN-RECORD.md'
TRYOUT = REPO / 'sessions/a9/A9-TRYOUT-AN.md'
TUTORIAL = REPO / 'teach/TUTORIAL.md'
HEAD = subprocess.run(['git', '-C', str(REPO), 'rev-parse', '--short', 'HEAD'], check=True, capture_output=True,
                      text=True).stdout.strip()


def quoted(path, text):
    """Stops the build unless `text` appears word for word in the record file (no invented or edited quotations)."""
    if text not in path.read_text():
        sys.exit(f'STOPPED: not found verbatim in {path.name}: {text!r}')
    return text


def git_lines(rel, a, z):
    text = subprocess.run(['git', '-C', str(REPO), 'show', f'{REV_FULL}:{rel}'], check=True, capture_output=True,
                          text=True).stdout
    return '\n'.join(text.splitlines()[a - 1:z])


def est(text, lead=0.4):
    return round(lead + len(text.split()) / WPS + 1.2, 1)


def code(bid, act, n, title, rel, a, z, notes, cues, phrases, size=24):
    return {'beat_id': bid, 'act': act, 'narration_text': n, 'estimated_duration_s': est(n),
            'shot': {'type': 'REMOTION', 'lane': 'body',
                     'show': [{'at': p, 'event': f'line {c[0]} highlighted'} for p, c in zip(phrases, cues)],
                     'remotion': {'pattern': 'GodotDevWorkbench', 'props': {
                         'mode': 'code', 'title': title, 'project': 'Jelly Hop', 'path': f'res://{rel[6:]}',
                         'source': f'{rel} lines {a}–{z} · rev {REV} · {REC}',
                         'code': git_lines(rel, a, z), 'startLine': a, 'codeFontSize': size,
                         'inspectorLabel': 'Source notes — not Inspector values',
                         'notes': [{'label': k, 'value': v} for k, v in notes],
                         'cues': [{'at': 0.0, 'line': l, 'label': t} for l, t in cues],
                         'output': [f'{rel} lines {a}–{z} · rev {REV}']}}},
            'cue_phrases': phrases}


def footage(bid, act, n, show):
    """A gameplay beat. make_timeline.py cuts media/<bid>.mp4 from the takes and fills `qc`."""
    return {'beat_id': bid, 'act': act, 'narration_text': n, 'estimated_duration_s': est(n), 'capture': 'takes',
            'shot': {'type': 'VIDEO', 'lane': 'capture', 'source': 'own', 'treatment': 'none',
                     'evidence_media': f'media/{bid}.mp4', 'show': show}}


def still(bid, act, n, what, label):
    return {'beat_id': bid, 'act': act, 'narration_text': n, 'estimated_duration_s': est(n),
            'shot': {'type': 'VIDEO', 'lane': 'card', 'source': 'own', 'treatment': 'none',
                     'evidence_media': f'media/{bid}.mp4', 'label': label, 'show': [{'at': '0.0', 'event': what}]}}


def drawing(bid, act, n, cls, show):
    return {'beat_id': bid, 'act': act, 'narration_text': n, 'estimated_duration_s': est(n),
            'qc': {'sparse_by_design': True,
                   'sparse_reason': 'show-tell drawing: one isometric picture on cream by design (show-tell law 1); '
                                    'the waiver covers underfill only.'},
            'shot': {'type': 'MANIM', 'lane': 'manim', 'manim': {'class': cls}, 'show': show}}


def qcard(bid, act, n, heading, lines, foot, what, mono=False):
    """A voiced typeset card (Pillow, drawn by make_timeline.py from shot.card). Session 11."""
    return {'beat_id': bid, 'act': act, 'narration_text': n, 'estimated_duration_s': est(n),
            'shot': {'type': 'VIDEO', 'lane': 'card', 'source': 'own', 'treatment': 'none',
                     'evidence_media': f'media/{bid}.mp4', 'label': foot,
                     'card': {'heading': heading, 'lines': lines, 'foot': foot, 'mono': mono},
                     'show': [{'at': '0.0', 'event': what}]}}


def pending(bid, act, planned_s, what):
    return {'beat_id': bid, 'act': act, 'narration_text': '', 'audio_policy': 'silence', 'pending_human': True,
            'planned_silence_s': planned_s, 'estimated_duration_s': planned_s,
            'shot': {'type': 'VIDEO', 'lane': 'card', 'source': 'own', 'treatment': 'none',
                     'evidence_media': f'media/{bid}.mp4', 'pending_line': what,
                     'show': [{'at': '0.0', 'event': f'card "{PENDING_CARD}" — {what}; silence {planned_s:.0f} s'}]}}


def beats():
    b = []
    command = ('Please use Walker to convert my game design document about a jelly hopping across plates, where forks '
               'watch the jelly and always give a fixed warning before they strike, into a playable Godot level.')
    n = ('Hallo. This is Liam, in for Bear. Here\'s the kind of request this project started from: "Please use Walker to '
         'convert my game design document about a jelly hopping across plates, where forks watch the jelly and always '
         'give a fixed warning before they strike, into a playable Godot level." That prompt is a reconstruction for '
         'this film, not a transcript.')
    b.append({'beat_id': 'B00', 'act': 'Walker opening (illustrative reconstruction)', 'narration_text': n,
              'estimated_duration_s': est(n),
              'shot': {'type': 'REMOTION', 'lane': 'ask', 'show': [
                  {'at': '0.0', 'event': "composer, greeting 'Hallo, Liam'"},
                  {'at': '0.2', 'event': 'the Walker prompt types itself'},
                  {'at': '0.75', 'event': 'output lines; the first labels the prompt an illustrative reconstruction'}],
                  'remotion': {'pattern': 'ClaudeComposerAsk', 'props': {
                      'greeting': 'Hallo, Liam', 'topic': TOPIC, 'segment': TITLE, 'command': command,
                      'runningText': 'reading CHANGE-BRIEF.md…',
                      'output': ['Illustrative reconstruction of the ask, worded from CHANGE-BRIEF.md §1 (A9). Not a saved transcript.',
                                 'Built: REACTIVE forks in Level 2 · rule tests R1–R11, RR · teach/starter and teach/solution',
                                 f'Shown at revision {REV} · Godot 4.7.2 · Compatibility renderer'],
                      'folderLabel': '@NikBearBrown'}}}})
    n = ('What got built is Level 2 of Jelly Hop: six plates and four forks. Each fork watches the jelly, warns, then '
         'strikes. Not smart forks: forks that follow a few rules you can read. Level 1 still has its old fixed rhythm. '
         'Every rule is checked by automated tests.')
    b.append({'beat_id': 'B01', 'act': 'what was built (hesitant writer)', 'narration_text': n, 'lead_silence_s': 0.8,
              'estimated_duration_s': est(n, 0.8),
              'qc': {'sparse_by_design': True, 'sparse_reason': 'BrutalistHesitantWriter types its lines token by token, '
                     'so mid-beat frames are mostly cream by design.'},
              'shot': {'type': 'REMOTION', 'lane': 'bookend', 'show': [
                  {'at': '0.1', 'event': "'Level 2: four forks.' types out"},
                  {'at': '0.4', 'event': "'They watch, warn, then strike.' types out"},
                  {'at': '0.7', 'event': "'They are smart forks' — corrected to 'forks that follow rules'"}],
                  'remotion': {'pattern': 'BrutalistHesitantWriter', 'props': {
                      'text': 'Level 2: four forks.\nThey watch, warn, then strike.\nThey are smart forks',
                      'triggerWords': 'smart forks', 'replacementWords': 'forks that follow rules',
                      'face': 'serif', 'fontSize': 96, 'lineSpacing': 1.25, 'align': 'center',
                      'seed': 'jelly-hop-a9-2026', 'mistakeRate': 0, 'hesitateWithin': 0,
                      'hesitateBetween': 3, 'charMs': 26, 'jitter': 15}}}})
    qa = quoted(RECORD, 'The warning was clear without debug and allowed enough time to dodge.')
    b.append(qcard('B01K', 'B01: fairness in play (Kiran\'s playtest, his words)',
                   f'Does the warning feel fair in play? Only a person can judge that, so Kiran played Level 2 himself. '
                   f'In his words: "{qa}"',
                   'In play: Kiran\'s playtest',
                   [f'"{qa}"', '', '— Kiran, Level 2 gameplay pass (2026-12-10)',
                    'Human play, not a check. The footage in this film is scripted input.'],
                   'Kiran\'s words · sessions/a9/A9-HUMAN-RECORD.md, Short answers (a)',
                   'quote card: Kiran\'s answer (a), verbatim'))

    # ---------------- Explain (show-tell drawings)
    b.append(drawing('E1', 'Explain: what a finite state machine is',
                     'The technique is a finite state machine. The fork is always in exactly one state: Idle, Track, '
                     'Telegraph, Stab or Retract. It\'s in one state at a time, and simple rules say when to switch. Every '
                     'physics tick, the fork senses where the jelly is, decides whether a rule fires, and acts: it moves its '
                     'tines and draws its shadow.', 'E1_StateLoop',
                     [{'at': '0.0', 'event': 'five kraft states, arrows draw'}, {'at': 'one state at a time', 'event': 'a terracotta dot steps state to state'}]))
    b.append(drawing('E2', 'Explain: why games use it (Orkin, GDC 2006)',
                     'Why this technique? Because games really use it. Jeff Orkin, who built the A.I. of F.E.A.R., said at '
                     'the Game Developers Conference in 2006 that nearly every game with any A.I. at all uses some form of a '
                     'state machine. F.E.A.R.\'s soldiers had only three states, with a planner on top choosing what to do. '
                     'Ours is the small end of the same idea, and it has no planner.', 'E2_FearFSM',
                     [{'at': '0.0', 'event': 'three dark state blocks, caption "per Orkin, GDC 2006"'}, {'at': 'planner', 'event': 'planner page lands above'}]))
    b.append(drawing('E3', 'Explain: the committed telegraph (our design choice)',
                     'One rule here is our own design choice, not something we took from another game: once the warning '
                     'starts, the attack is committed. Seventy-two ticks, 1.2 seconds, whatever the jelly does. It can '
                     'leave, come back or splat, and the strike still lands on tick seventy-two. The warning is a promise.',
                     'E3_Committed', [{'at': 'leaves', 'event': 'the 72-tick bar fills while the jelly leaves; the fork strikes the empty plate'}]))
    b.append(drawing('E4', 'Explain: the learner and the objectives',
                     'The tutorial is for someone who can make things move in Godot but has never built an NPC state '
                     'machine. Kiran wrote its objectives. There are three exercises, each with its own check: detect the '
                     'jelly, commit the attack, recover before attacking again. A fourth objective, explaining a decision '
                     'with the debug view, needs a person, not a check.', 'E4_Exercises',
                     [{'at': 'check', 'event': 'a check draws over each crate'}]))

    # ---------------- Show
    b.append(footage('S1', 'Show: single reactive fork (scripted input)',
                     'This is the real game, driven by a script, with the debug view on. The blue band is detection, 220 '
                     'pixels; the orange band is the strike band, 125. The jelly lands on plate one and the fork switches to '
                     'Track. Its aim count climbs, one to six, and on the sixth tick it starts the Telegraph, on tick 108. '
                     'Now the jelly runs back. The fork doesn\'t care: the warning is committed, and the Stab lands on tick '
                     '180, exactly 72 later, on an empty plate. Then the bait pays off. While the fork retracts and cools '
                     'down, the jelly crosses right under it. It lands on plate one on cooldown tick 35, and the fork '
                     'ignores it, because for 48 ticks it ignores everything.',
                     [{'at': '0.0', 'event': 'take S1 at real speed, then a labelled replay and a held frame'}]))
    b.append(footage('S2', 'Show: two adjacent forks (scripted input)',
                     'Two forks side by side. Fork two starts its warning on tick 174 while the jelly stands under it. The '
                     'jelly crosses to plate three, so fork three starts tracking, and its warning starts later, on tick '
                     '246. The warnings are staggered, so crossing becomes a timing decision. Fork two strikes its empty '
                     'plate, the jelly hops back into fork two\'s cooldown before fork three strikes, then crosses again '
                     'while fork three recovers.', [{'at': '0.0', 'event': 'take S2 at real speed, then a labelled replay'}]))
    b.append(footage('S3', 'Show: respawn on a reactive checkpoint (scripted input)',
                     'Now a failure on purpose. The jelly\'s checkpoint is plate one. It falls into the sauce while fork two '
                     'is mid-warning. Fork two keeps its promise: its Stab still lands 72 ticks after its warning began, '
                     'during the splat. The checkpoint fork is different. It finishes the attack it had under way, then '
                     'holds still, raised, so the jelly can re-form safely. When control comes back on tick 272, it starts '
                     'again in Idle with a fresh cooldown.', [{'at': '0.0', 'event': 'take S3 at real speed, then a labelled replay'}]))
    b.append(footage('S4', 'Show: L loads Level 2 (scripted input), film caption, Level 2 footage',
                     'How do you get to Level 2? Finish Level 1, wait for "press any key to play again", and press L. Level '
                     '2 loads. The L shortcut isn\'t written on that screen on purpose, because an earlier test checks the '
                     'exact win-screen text. It\'s in the README and the tutorial instead. Here\'s Level 2 with the debug '
                     'view on: the jelly comes into range, the fork switches to Track, then to Telegraph.',
                     [{'at': '0.0', 'event': 'take S4 at real speed; editorial film caption "Level 2" from take frame 661'},
                      {'at': 'Here\'s Level 2', 'event': 'cut: excerpt of take S1 (Level 2, F3 on), IDLE → TRACK → TELEGRAPH'}]))
    b.append(footage('S5', 'Show: pause freezes the forks (scripted input)',
                     'Pause in the middle of a warning. Esc on Telegraph tick 20, and every fork freezes: state, tick count, '
                     'cooldown, all unchanged for 91 ticks. Press Esc again and the count reads 21, exactly one tick on. The '
                     'Stab still comes after 72 playing ticks. Paused time doesn\'t count.',
                     [{'at': '0.0', 'event': 'take S5 at real speed, then a labelled replay'}]))
    b.append(footage('S6', 'Show: Level 1 unchanged (scripted input)',
                     'And Level 1? Unchanged. F3 does nothing here, because there\'s no debug view in Level 1. The jelly '
                     'stands on the first plate, and fork one still strikes its own empty plate on schedule. These forks '
                     'don\'t watch the jelly at all. They keep the fixed rhythm they\'ve always had, tick by tick, whatever '
                     'the jelly does.', [{'at': '0.0', 'event': 'take S6 at real speed, then a labelled replay'}]))

    F = 'godot/features/fork/fork.gd'
    b.append(code('C1', 'code: detection (R1)', 'Here\'s the detection rule in the fork\'s code. In Idle, once the cooldown '
                  'is over, if the jelly is present and within 220 pixels, switch to Track.',
                  'Detection: Idle → Track', F, 377, 384,
                  [('Rule', 'R1 · CHANGE-BRIEF.md §4.3'), ('Tuning', 'AI_DETECT_PX = 220.0 · slice_tuning.gd')],
                  [(379, 'cooldown first'), (381, 'present and dx ≤ 220'), (383, 'switch to Track')],
                  ['once the cooldown', 'if the jelly is present', 'switch to Track']))
    b.append(footage('C1R', 'result: the first TRACK tick (held frame of S1)',
                     'On screen, that\'s the tick the label changes to TRACK.',
                     [{'at': '0.0', 'event': 'take S1 ticks 80–90 at real speed, then a held frame at tick 85, the first TRACK tick'}]))
    b.append(code('C2', 'code: the consecutive aim count (R2)', 'In Track, the aim count goes up by one on every tick the '
                  'jelly is inside 125 pixels, and back to zero the moment it leaves. On the sixth consecutive tick, Telegraph.',
                  'Aim: six consecutive ticks', F, 385, 390,
                  [('Lines 410–412', 'if ai == TRACK and ai_aim >= AI_AIM_TICKS: Telegraph, event "shadow"'),
                   ('Tuning', 'AI_STRIKE_PX = 125.0 · AI_AIM_TICKS = 6')],
                  [(390, '+1 inside 125, else 0'), (387, 'outside 220: back to Idle')],
                  ['goes up by one', 'back to zero']))
    b.append(footage('C2R', 'result: aim 1…6 (replay of S1)', 'Consecutive is the point: six separate visits don\'t add up.',
                     [{'at': '0.0', 'event': 'replay of take S1 ticks 100–110: aim 1/6 … 5/6, then TELEGRAPH at tick 108'}]))
    b.append(code('C3', 'code: the committed countdown (R3)', 'This is the whole Telegraph branch. Look at what it doesn\'t '
                  'read: the jelly. It only counts ticks, and on tick 72 it switches to Stab.',
                  'Telegraph: committed', F, 391, 395,
                  [('Not read here', 'present, dx: no jelly input in this branch'), ('Tuning', 'AI_TELEGRAPH_TICKS = 72')],
                  [(391, 'the Telegraph branch'), (393, 'only counts ticks'), (394, 'Stab on tick 72')],
                  ['the whole Telegraph branch', 'It only counts ticks', 'on tick 72']))
    b.append(footage('C3R', 'result: Stab on tick 72 though the jelly left (S1) or splatted (S3)',
                     'That\'s why the Stab landed on time when the jelly ran away, and when it splatted.',
                     [{'at': '0.0', 'event': 'take S1 ticks 170–190: Stab at 180 on the empty plate'},
                      {'at': 'when it splatted', 'event': 'take S3 ticks 236–256: fork 2 Stab at 246 during REFORM'}]))
    b.append(code('C4', 'code: strike, retract, cooldown (R4, R5)', 'Stab is seven ticks down and eighteen held, Retract is '
                  'seventeen up, and then Idle with a 48-tick cooldown. The tick it enters Idle is cooldown tick zero.',
                  'Strike, retract, cooldown', F, 396, 409,
                  [('Tuning', 'STRIKE_DOWN 7 + STRIKE_HOLD 18 · STRIKE_UP 17 · AI_COOLDOWN_TICKS 48'),
                   ('R7', 'hold_pending: the checkpoint fork holds after its attack')],
                  [(398, 'Stab: down + hold'), (402, 'Retract: up'), (409, 'Idle, cooldown 48 − 1')],
                  ['Stab is seven', 'Retract is', 'cooldown tick zero']))
    b.append(footage('C4R', 'result: the bait-then-cross window (S1)', 'Those 48 ticks are the window the jelly used to cross.',
                     [{'at': '0.0', 'event': 'take S1 ticks 205–330: Retract, Idle with cooldown, the cross onto plate 1'}]))
    b.append(code('C5', 'code: respawn hold and harmless_in (R7, R10)', 'Two safety pieces. On a splat, only the checkpoint '
                  'fork holds, and it finishes an attack first. And harmless-in-k, the question "will this fork be raised k '
                  'ticks from now?", is conservative: true is a guarantee, and false promises nothing. A test explores every '
                  'state the fork could reach, to check that true is never wrong.',
                  'harmless_in(k): conservative', F, 419, 432,
                  [('hold_raised(), lines 201–211', 'Idle, Track, Telegraph → held at once; Stab, Retract finish first (R7)'),
                   ('Test', 'test_a9_harmless: reachable-state exploration, 62 / 0')],
                  [(420, 'true guarantees raised'), (421, 'false promises nothing'), (424, 'held → true')],
                  ['true is a guarantee', 'false promises nothing', 'A test explores']))
    logs = ('# logs/godot_test_a9_rates_30fps.log:176–178\n' +
            '\n'.join((REPO / 'logs/godot_test_a9_rates_30fps.log').read_text().splitlines()[175:178]) +
            '\n\n# logs/godot_test_a9_rates_144fps.log:176–178\n' +
            '\n'.join((REPO / 'logs/godot_test_a9_rates_144fps.log').read_text().splitlines()[175:178]))
    n = ('Every rule counts physics ticks, not rendered frames. The same test run at 30 and at 144 frames per second gives a '
         'Telegraph of exactly 72 ticks both times.')
    b.append({'beat_id': 'C6', 'act': 'physics ticks, not frames (RR)', 'narration_text': n, 'estimated_duration_s': est(n),
              'shot': {'type': 'REMOTION', 'lane': 'body', 'show': [{'at': '0.0', 'event': 're-typeset log lines, labelled'}],
                       'remotion': {'pattern': 'GodotDevWorkbench', 'props': {
                           'mode': 'code', 'title': 'Ticks, not frames (RR)', 'project': 'Jelly Hop',
                           'path': 'logs/godot_test_a9_rates_{30,144}fps.log',
                           'source': 'Reconstruction of log lines · logs/godot_test_a9_rates_30fps.log and _144fps.log, lines 176–178',
                           'code': logs, 'startLine': 1, 'codeFontSize': 24,
                           'inspectorLabel': 'Source notes — not Inspector values',
                           'notes': [{'label': 'Reconstruction', 'value': 'log lines re-typeset, unchanged'},
                                     {'label': 'Rates', 'value': '--fixed-fps 30 and 144; physics 60 ticks/s'}],
                           'cues': [{'at': 0.0, 'line': 2, 'label': '72 ticks at 30 fps'}, {'at': 0.0, 'line': 7, 'label': '72 ticks at 144 fps'}],
                           'output': ['Reconstruction of log lines — not a live terminal']}}},
              'cue_phrases': ['at 30', 'at 144']})

    # ---------------- Try
    lab = 'Reconstruction of a real run (log: youtube/claude-liam-jelly-hop-a9/capture/try-transcript.txt)'
    b.append(still('T1', 'Try: the untouched stub fails', 'Your turn with the starter project. Run Exercise 1\'s check on the '
                   'untouched stub and it fails, on purpose, on four assertions. Each failure prints a message that says what '
                   'to fix: start tracking when the distance is at most 220, less-than-or-equal, not less-than. This screen is '
                   'rebuilt from a real run\'s log, not recorded live.', 'still T1-reconstruction.png', lab))
    b.append(still('T2', 'Try: the fix', 'Here\'s the fix: Idle to Track inside 220, back to Idle outside it, and in Track a '
                   'counter that adds one inside 125 and resets to zero outside, with Telegraph on the sixth tick.',
                   'still T2-reconstruction.png', lab))
    tut = TUTORIAL.read_text()
    for frag in ('#### Worked example: the first tick in the strike band', '| Before your decision code runs, with dx = 125 | Idle | 0 |',
                 '| After `b.enter(Brain.TRACK)` | Track | 0 |', '| After counting this tick\'s contact | Track | 1 |',
                 'These are substeps of one tick, not three separate ticks.',
                 '`b.enter(Brain.TELEGRAPH)` resets the displayed aim to 0, so the display shows Telegraph with aim 0/6.'):
        quoted(TUTORIAL, frag)
    b.append(qcard('T2W', 'Try: the first-tick worked example (teach/TUTORIAL.md section 3)',
                   'The tutorial has a worked example for the trickiest moment: the first tick in the strike band. '
                   'Everything happens inside one physics tick. Before your code runs, the fork is in Idle with aim zero. '
                   'It enters Track, and enter resets aim to zero. Then it counts this tick\'s contact, so aim reads one. '
                   'Enter first, then count. And on the sixth consecutive tick, aim reaches six, and entering Telegraph '
                   'resets the display to zero.',
                   'Worked example: the first tick in the strike band',
                   ['Everything below happens inside one physics tick, in this order:', '',
                    'Substep in the same tick                       State   Aim',
                    'Before your decision code runs, with dx = 125  Idle      0',
                    'After b.enter(Brain.TRACK)                     Track     0',
                    'After counting this tick\'s contact             Track     1', '',
                    'These are substeps of one tick, not three separate ticks.',
                    'On the 6th consecutive strike-band tick, aim reaches 6 and',
                    'b.enter(Brain.TELEGRAPH) resets the displayed aim to 0 (Telegraph, aim 0/6).'],
                   'Typeset from teach/TUTORIAL.md §3, worked example — not a screenshot',
                   'typeset card of the tutorial\'s first-tick worked example', mono=True))
    b.append(still('T3', 'Try: the check passes', 'Run the same command again: eight checks, eight passed, exit code zero.',
                   'still T3-reconstruction.png', lab))
    for frag in ('## 8. Challenge: a "lost track" timeout', '**Track for 120 ticks** without starting a Telegraph',
                 'it ignores the jelly for **30 Idle ticks** before it can track again',
                 '`LOST_TICKS = 120`, `REST_TICKS = 30`', 'your own `ex1_detect/ex1_your_code.gd` (after Exercise 1 passes)',
                 '`TRACK tick` count up to 119, then, on the next tick, `IDLE tick 0 … cooldown 30`, then TRACK again when `tick` reaches 30',
                 'the check\'s longest Track lasts 44 ticks before its Telegraph',
                 'it does not verify the new 120/30 behavior'):
        quoted(TUTORIAL, frag)
    b.append(qcard('T4', 'Try: the challenge (Option A, chosen by Kiran; teach/TUTORIAL.md section 8)',
                   'Then try a challenge with no check of its own: a lost-track timeout. If the fork has tracked for 120 '
                   'ticks without starting a warning, it gives up, goes back to Idle and rests for 30 ticks before it can '
                   'track again. On the state display, the Track tick count climbs to 119, and on the next tick it reads '
                   'Idle, tick zero, cooldown 30. Then run Exercise 1\'s check again: it should still pass, but it doesn\'t '
                   'test the timeout itself. You judge that by eye.',
                   'Challenge: a "lost track" timeout (optional)',
                   ['Goal: if the fork has been in Track for 120 ticks without starting a Telegraph,',
                    'it gives up: back to Idle, and it ignores the jelly for 30 Idle ticks before it can track again.', '',
                    'Values: LOST_TICKS = 120 · REST_TICKS = 30   (Option A, chosen by Kiran, 2026-12-09)',
                    'Edit: your own ex1_detect/ex1_your_code.gd (after Exercise 1 passes)',
                    'By eye: TRACK tick counts up to 119, then on the next tick IDLE tick 0 … cooldown 30,',
                    'then TRACK again when tick reaches 30.',
                    'Rerun check_detection.gd: it still passes (its longest Track lasts 44 ticks),',
                    'but it does not verify the new 120/30 behavior.'],
                   'Typeset from teach/TUTORIAL.md §8 — not a screenshot',
                   'typeset card of the tutorial\'s challenge (section 8), Option A, 120/30'))

    # ---------------- Close
    b.append(drawing('K1', 'Close: what the checks prove, and what they don\'t',
                     'What do the checks prove? Every rule, tick by tick, through the real game loop, at three frame rates, '
                     'plus the cost: about a hundredth of a millisecond per fork per tick, on one machine. What they can\'t '
                     'prove is whether the warning feels fair, whether it reads well in play, or whether a learner '
                     'understood it. That takes people.', 'K1_ProveJudge',
                     [{'at': '0.0', 'event': 'two columns: "checks prove" and "eyes judge"'}, {'at': 'What they can', 'event': 'the second column fills'}]))
    qb = quoted(RECORD, 'The display matched the behavior I observed: tracking appeared in range, warnings preceded '
                        'attacks, and state/tick counters froze during pause.')
    b.append(qcard('K1B', 'Close: the debug view against play (Kiran\'s words)',
                   f'Kiran also compared the debug view with what he saw in play. In his words: "{qb}"',
                   'The debug view, judged in play',
                   ['"The display matched the behavior I observed:', 'tracking appeared in range, warnings preceded attacks,',
                    'and state/tick counters froze during pause."', '', '— Kiran (2026-12-10)'],
                   'Kiran\'s words · sessions/a9/A9-HUMAN-RECORD.md, Short answers (b)',
                   'quote card: Kiran\'s answer (b), verbatim'))
    for path, frag in ((TRYOUT, '| Participant | AN; use initials in the repository and film |'),
                       (TRYOUT, '| Exercise | Exercise 1: Detect the jelly |'),
                       (TRYOUT, '| Total attempt duration | Approximately 18 minutes |'),
                       (TRYOUT, 'Kiran helped locate/open the tutorial and exercise file in the new tryout clone.'),
                       (RECORD, 'one boundary hint (220 px and `<=`)'),
                       (TRYOUT, 'CHECK DETECTION (Exercise 1): 8 checks, 8 passed, 0 failed'),
                       (TRYOUT, '| Format | In person, using Kiran\'s Mac |'),
                       (TRYOUT, 'The main thing I’m watching is that `enter()` resets the counters.'),
                       (RECORD, 'Tutorial change made in response: a first-tick worked example in Exercise 1.')):
        quoted(path, frag)
    b.append(qcard('K2', 'Close: what the tryout showed (bounded)',
                   'What did the tryout show? One participant, A.N., worked Exercise 1 in person, from a fresh clone, in '
                   'about 18 minutes. Kiran helped locate the files and gave one hint about the boundary: 220 pixels, and '
                   'less-than-or-equal. The check passed, eight checks out of eight. A.N. was unsure about the first aim '
                   'tick, because the enter function resets the counters, and that led to a worked example in the tutorial. '
                   'That\'s one person and one exercise, not evidence about all learners. Exercises 2 and 3 haven\'t been '
                   'tried by a learner.',
                   'What the tryout showed',
                   ['One participant, AN (initials, with consent) · Exercise 1 · in person, fresh clone',
                    'About 18 minutes · help locating the files · one boundary hint (220 px and <=)',
                    'check_detection: 8 checks, 8 passed, 0 failed · RESULT: PASS',
                    'AN was unsure about the first aim tick: enter() resets the counters',
                    '→ the tutorial now has a first-tick worked example (Exercise 1)', '',
                    'One person, one exercise: not evidence about all learners.',
                    'Exercises 2 and 3 have not been tried by a learner.'],
                   'From sessions/a9/A9-TRYOUT-AN.md · evidence/a9-tryout-AN/check_detection_60fps.log',
                   'card: the tryout\'s bounded facts'))
    qc = quoted(RECORD, 'Next, I plan to introduce two or three new challenges. A fork with a different pause-and-strike '
                        'pattern would change when the player jumps, while a moving landing spot would change where they aim.')
    b.append(qcard('K3', 'Close: one next step (future work, Kiran\'s words)',
                   f'One next step, and it\'s future work, not part of this assignment. In Kiran\'s words: "{qc}"',
                   'Next step — future work, not part of A9',
                   ['"Next, I plan to introduce two or three new challenges.', 'A fork with a different pause-and-strike pattern '
                    'would change when', 'the player jumps, while a moving landing spot would change where they aim."', '',
                    '— Kiran (confirmed 2026-12-10)'],
                   'Kiran\'s words · sessions/a9/A9-HUMAN-RECORD.md, Short answers (c)',
                   'quote card: Kiran\'s next step (c), verbatim, marked future work'))
    b.append(drawing('K4', 'Close: who did what',
                     'Who did what: Kiran decided the design, the committed warning, the strike band and the Level 2 route. '
                     'He wrote the learner, the objectives, the exercise plan and the failure messages, and reviewed every '
                     'draft. Claude Code wrote the fork\'s code, the tests, the teaching projects and these drafts.',
                     'K4_HumanAI', [{'at': '0.0', 'event': 'two crates, "Kiran" and "Claude Code"'}, {'at': 'Claude Code wrote', 'event': 'the second crate fills'}]))
    qd = quoted(RECORD, 'I reviewed and approved design decisions, performed gameplay checks, and ran the fresh-clone '
                        'walkthrough with implementation assistance. Claude Code built the implementation, tests, benchmark, '
                        'teaching projects, and film tooling. Documentation drafts also received assistance and were '
                        'reviewed by me.')
    b.append(qcard('K4K', 'Close: who did what, in Kiran\'s own words',
                   f'And in Kiran\'s own words: "{qd}"',
                   'Who did what — in Kiran\'s words',
                   ['"I reviewed and approved design decisions, performed gameplay checks,',
                    'and ran the fresh-clone walkthrough with implementation assistance.',
                    'Claude Code built the implementation, tests, benchmark, teaching projects,',
                    'and film tooling. Documentation drafts also received assistance',
                    'and were reviewed by me."', '', '— Kiran (2026-12-10)'],
                   'Kiran\'s words · sessions/a9/A9-HUMAN-RECORD.md, Short answers (d)',
                   'quote card: Kiran\'s answer (d), verbatim'))
    digits = dict(zip('0123456789', ('zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine')))
    def spoken(sha):   # comma-separated: Kokoro reads a hyphenated 'a' as the article (/ɐ/); a lone 'A' is the letter
        return ', '.join(digits.get(ch, ch.upper()) for ch in sha)
    b.append(still('K5', 'Close: the revision shown, the AI voice, the description',
                   f'Everything you saw is the game source as captured at revision {spoken(REV)}. It\'s unchanged '
                   f'through {spoken(HEAD)}, the latest commit when this film was rendered, and the source fingerprint is on '
                   'screen. The repository and this film\'s details are linked in the description. And the narration '
                   'you\'ve been hearing is an AI voice, made with Kokoro text to speech.', 'revision slate',
                   'Revision slate · capture/take-run.txt'))

    # ---------------- Verdict → Your Turn → outro
    n = ('Let\'s recap with Claude. The checks prove the rules hold in the scenarios they test: detection, the six-tick '
         'aim, the committed 72-tick warning, the strike and the cooldown, the respawn hold, pause, and Level 1 unchanged. '
         'Kiran\'s own play found the warning readable and dodgeable. And one learner passed Exercise 1. That\'s the '
         'verdict, and it claims nothing beyond that.')
    b.append({'beat_id': 'BVDT', 'act': 'verdict (bounded: checks, Kiran\'s play, one learner)', 'narration_text': n,
              'lead_silence_s': 0.5, 'estimated_duration_s': est(n, 0.5),
              'shot': {'type': 'REMOTION', 'lane': 'bookend', 'show': [
                  {'at': '0.05', 'event': "artifact page 'Jelly Hop — reactive forks at 18a5abc'"},
                  {'at': '0.1', 'event': 'lines land: checks, Kiran\'s play, one learner, the limits, the source'}],
                  'remotion': {'pattern': 'ClaudeVerdictArtifact', 'props': {
                      'artifactTitle': 'Verdict', 'artifactHeading': f'Jelly Hop — reactive forks at {REV}',
                      'brandLabel': '@NikBearBrown',
                      'artifactLines': [
                          'CHECKS — the rules hold in the tested scenarios (R1–R11 at 60 fps, RR at 30 and 144 fps)',
                          'RULES TESTED — detection · 6-tick aim · committed 72-tick Telegraph · strike · cooldown · respawn hold · pause · Level 1 unchanged',
                          'KIRAN\'S PLAY — the warning was readable and dodgeable',
                          'ONE LEARNER — AN passed Exercise 1 (8 of 8 checks), with one hint',
                          'NOT CLAIMED — fairness for every player · learning for all learners · Exercises 2 and 3 with a learner',
                          f'SOURCE — game source as captured {REV} (unchanged through {HEAD}) · Godot 4.7.2 · Compatibility']}}}})
    prompt = ("I'm learning game A.I. in Godot. I have a fork that moves through Idle, Track, Telegraph, Stab and Retract, "
              "counting physics ticks. Before I change anything, help me predict: if I change the aim count from 6 to 3 "
              "consecutive ticks, (1) on which tick of my check's route will the Telegraph now start, (2) which assertion "
              "will fail and what will it print, and (3) does the change make the fork feel fairer or less fair, and how "
              "would I find out?")
    n = f'"{prompt}"'
    b.append({'beat_id': 'BHTF', 'act': 'Your Turn', 'narration_text': n, 'estimated_duration_s': est(n),
              'shot': {'type': 'REMOTION', 'lane': 'ask', 'show': [
                  {'at': '0.0', 'event': "composer returns, greeting 'Your turn.'"},
                  {'at': '0.1', 'event': 'the prompt types itself as the voice reads it'}],
                  'remotion': {'pattern': 'ClaudeComposerAsk', 'props': {
                      'greeting': 'Your turn.', 'topic': 'YOUR TURN · ' + TOPIC, 'segment': TITLE,
                      'command': prompt, 'runningText': 'paste this into Claude…',
                      'output': ['Write your prediction down before you run the check.',
                                 'Then run it and compare.'],
                      'folderLabel': '@NikBearBrown'}}}})
    n = f'{TITLE}. At Nik Bear Brown.'
    b.append({'beat_id': 'BOUT', 'act': 'outro', 'kind': 'outro_voice', 'narration_text': n, 'estimated_duration_s': 5.0,
              'tail_hold_s': 1.0,
              'shot': {'type': 'REMOTION', 'lane': 'bookend', 'show': [{'at': '0.0', 'event': f"title card '{TITLE}'"}],
                       'remotion': {'pattern': 'ClaudeTitleOutro', 'props': {'title': TITLE, 'slug': SLUG, 'handle': '@NikBearBrown'}}}})
    for x in b:
        if x.get('audio_policy') != 'silence':
            x.setdefault('voice', 'am_onyx')
            x.setdefault('engine', 'kokoro')
    return b


SEGMENTS = {'opening': ['B00', 'B01', 'B01K'], 'explain': ['E1', 'E2', 'E3', 'E4'],
            'show': ['S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'C1', 'C1R', 'C2', 'C2R', 'C3', 'C3R', 'C4', 'C4R', 'C5', 'C6'],
            'try': ['T1', 'T2', 'T2W', 'T3', 'T4'], 'close': ['K1', 'K1B', 'K2', 'K3', 'K4', 'K4K', 'K5'],
            'closing block': ['BVDT', 'BHTF', 'BOUT']}


def paperwork(sheet):
    rows = [
        ('B00', 'The ask is an illustrative reconstruction, not a transcript', 'EXEMPT', 'labelled on screen and in narration', ''),
        ('B01', 'Level 2: six plates, four forks; Level 1 keeps its fixed rhythm', 'PASS', 'godot/game/level2.tscn; take-s4 check "4 reactive forks"; R9 test 12/0', ''),
        ('B01K', 'Kiran (a), quoted: "The warning was clear without debug and allowed enough time to dodge."', 'PASS', 'sessions/a9/A9-HUMAN-RECORD.md, Short answers (a); gameplay pass 1 (verbatim, checked by quoted())', ''),
        ('E2', 'Orkin (GDC 2006): nearly every game with AI uses some form of FSM; F.E.A.R.\'s FSM has three states, with A* planning', 'PASS', 'sources.md §1 (pp. 1–2, verbatim)', ''),
        ('E3', 'The committed telegraph is our design choice', 'PASS', 'CHANGE-BRIEF.md §1 (Kiran\'s decision)', ''),
        ('E4', 'Learner and objectives are Kiran\'s', 'PASS', 'CHANGE-BRIEF.md §2, §3, Authorship', ''),
        ('S1', 'Telegraph 108 → Stab 180; cross on cooldown tick 35', 'PASS', 'capture/take-s1-godot.log (7/0)', ''),
        ('S2', 'fork 2 Telegraph 174, fork 3 Telegraph 246', 'PASS', 'capture/take-s2-godot.log (9/0)', ''),
        ('S3', 'fork 2 Stab 72 after its Telegraph during SPLAT/REFORM; control returns 272', 'PASS', 'capture/take-s3-godot.log (7/0); take-s3-inputs.jsonl', ''),
        ('S4', 'L on Level 1\'s win screen loads level2.tscn; the shortcut is not on screen', 'PASS', 'capture/take-s4-godot.log (4/0); CHANGE-BRIEF Revision 1', ''),
        ('S5', 'Esc on Telegraph tick 20, 91 paused ticks, resume at 21', 'PASS', 'capture/take-s5-godot.log (7/0)', ''),
        ('S6', 'Level 1: F3 shows nothing; fork 1 strikes empty P1', 'PASS', 'capture/take-s6-godot.log (7/0)', ''),
        ('C1–C5', 'Code excerpts are fork.gd lines at 18a5abc', 'PASS', 'read by line range with git show', ''),
        ('C6', 'Telegraph 72 physics ticks at 30 and 144 fps', 'PASS', 'logs/godot_test_a9_rates_{30,144}fps.log:176–178', ''),
        ('T1–T3', 'starter 4/4 exit 1 → fixed 8/0 exit 0', 'PASS', 'capture/try-transcript.txt (real run, session 06)', ''),
        ('T2W', 'First-tick worked example: Idle 0 → enter Track 0 → count 1, one tick; 6th tick → Telegraph, aim shown 0', 'PASS', 'teach/TUTORIAL.md §3, "Worked example" (fragments checked verbatim)', ''),
        ('T4', 'Option A, 120/30; TRACK tick to 119, then IDLE tick 0, cooldown 30; check still passes but does not test the timeout', 'PASS', 'teach/TUTORIAL.md §8 (fragments checked verbatim); logs/a9-ext-lost120_check_detection_60fps.log (8/0)', ''),
        ('K1', 'about a hundredth of a millisecond per fork per tick, one machine', 'PASS', 'TEST-REPORT.md A9 CPU cost (0.0074–0.0102 ms)', ''),
        ('K1B', 'Kiran (b), quoted: the display matched the behaviour he observed', 'PASS', 'sessions/a9/A9-HUMAN-RECORD.md, Short answers (b) (verbatim)', ''),
        ('K2', 'One participant (AN), Exercise 1, in person, fresh clone, ~18 min, help locating files, one boundary hint, 8/8; first-tick uncertainty → worked example; one person, one exercise; Ex 2–3 not tried', 'PASS', 'sessions/a9/A9-TRYOUT-AN.md; A9-HUMAN-RECORD.md section 7; evidence/a9-tryout-AN/check_detection_60fps.log', ''),
        ('K3', 'Kiran (c), quoted; future work, not part of A9', 'PASS', 'sessions/a9/A9-HUMAN-RECORD.md, Short answers (c) (verbatim; confirmed 2026-12-10)', ''),
        ('K4', 'Who did what', 'PASS', 'CHANGE-BRIEF.md Authorship; SOURCES.md', ''),
        ('K4K', 'Kiran (d), quoted', 'PASS', 'sessions/a9/A9-HUMAN-RECORD.md, Short answers (d) (verbatim)', ''),
        ('K5', f'Game source as captured 18a5abc, unchanged through {HEAD}; build_id 3a4dc17f…d4a3; narration is an AI voice (Kokoro)', 'PASS', f'capture/take-run.txt; git diff --stat 18a5abc {HEAD} -- godot/game godot/features godot/project.godot godot/ui (empty, checked by make_timeline.py)', ''),
        ('K5', 'The repository and this film\'s details are linked in the description', 'EXEMPT', 'neutral pointer; no access claim is made', 'link checks are 5.12 / 9.9 (Kiran)'),
        ('BVDT', 'Checks: rules hold in tested scenarios; Kiran\'s play: readable, dodgeable; one learner passed Exercise 1', 'PASS', 'TEST-REPORT.md A9; A9-HUMAN-RECORD.md (gameplay passes 1–2, Short answers (a)); A9-TRYOUT-AN.md', ''),
    ]
    fc = ['# FACTCHECK — A9 film, final render', '',
          'Claude Code, session 07 (2026-12-10); session 11 (2026-12-10) filled the human lines from the record. Every '
          'claim in the voiced narration, with its source in the repository.', '',
          '| # | Beat | Claim | Verdict | Source | Fix |', '|---|---|---|---|---|---|']
    fc += [f'| {i} | {a} | {c} | {v} | {s} | {f} |' for i, (a, c, v, s, f) in enumerate(rows, 1)]
    (REEL / 'FACTCHECK.md').write_text('\n'.join(fc) + '\n')
    sl = ['# SHOTLIST — A9 film, final render', '', 'Typed work order (Claude Code, sessions 07 and 11). Every slot is filled by the '
          'pipeline from committed evidence or the session 06 takes; nothing is generated.', '',
          '| Beat | Type | Slot | What | Why a card |', '|---|---|---|---|---|']
    for x in sheet['beats']:
        sh = x['shot']
        kind = sh.get('remotion', {}).get('pattern') or (sh.get('manim') or {}).get('class') or sh['type']
        why = ''
        if x.get('pending_human'):
            why = 'PENDING (human) placeholder: a visible notice, not content'
        elif x['beat_id'] in ('T4', 'T2W', 'K5'):
            why = 'the idea is a text artefact (the tutorial\'s text / the revision); typeset, labelled'
        elif x['shot'].get('card'):
            why = 'a human\'s recorded words or facts; typeset, sourced in the footer'
        sl.append(f"| {x['beat_id']} | {kind} | media or manim/{x['beat_id']}.mp4 | "
                  f"{'; '.join(e['event'] for e in sh.get('show', []))} | {why} |")
    (REEL / 'SHOTLIST.md').write_text('\n'.join(sl) + '\n')
    (REEL / 'PROMPTS.md').write_text('# PROMPTS — A9 film, final render\n\nNo generation prompts. Every picture is a '
                                     'Godot capture, a Manim drawing (scenes.py), a Remotion house component, or a '
                                     'Pillow card drawn from committed text.\n')


def main():
    sheet = {'metadata': {
        'title': TITLE, 'slug': SLUG, 'topic': TOPIC, 'register': 'Teardown', 'audience': 'Claude',
        'brand': 'claude-liam', 'channel': 'claude-liam', 'persona': 'Liam (in for Bear)', 'voice': 'am_onyx',
        'engine': 'kokoro', 'voice_kokoro': 'am_onyx', 'palette': 'claude', 'style_preset': 'claude',
        'ground': '#FAF9F5', 'greeting': 'Hallo, Liam', 'folderLabel': '@NikBearBrown', 'in_for_bear': True,
        'aspect_ratio': '16:9', 'fps': 30, 'fit': 'crop', 'skill': 'godot-waikthrough', 'modifier': 'walker',
        'explain_skill': 'show-tell', 'closing_skill': 'your-turn',
        'game': 'walker-jellyhop-kiran-g', 'game_revision': REV_FULL,
        'final_candidate': 'FINAL render (session 11): every human line filled from the record; Kiran still watches it '
                           'before upload (checklist 5.10)',
        'game_source_as_captured': f'{REV} (unchanged through {HEAD})',
        'capture_method': 'six scripted-input Movie Maker takes (session 06, CAPTURE.md) from a git-archive copy of '
                          f'{REV}; real game, not human play',
        'approvals': {}},
        'beats': beats(), 'segments': SEGMENTS}
    ids = [x['beat_id'] for x in sheet['beats']]
    if sorted(ids) != sorted(sum(SEGMENTS.values(), [])) or len(set(ids)) != len(ids):
        sys.exit('STOPPED: segments do not cover the beats exactly once')
    left = [x['beat_id'] for x in sheet['beats'] if x.get('pending_human') or not x.get('narration_text')
            or 'PENDING' in json.dumps(x)]
    if left:   # session 11: the final render carries no PENDING card, silence slot or unvoiced beat
        sys.exit(f'STOPPED: PENDING or unvoiced beats remain: {left}')
    (REEL / 'beat_sheet.json').write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + '\n')
    paperwork(sheet)
    print(f"beats {len(ids)} · voiced {sum(1 for x in sheet['beats'] if x['narration_text'])} · "
          f"pending {sum(1 for x in sheet['beats'] if x.get('pending_human'))} · est "
          f"{sum(x['estimated_duration_s'] for x in sheet['beats']):.0f} s")


if __name__ == '__main__':
    main()
