# CAPTURE: the A9 film's gameplay takes and tooling

Written by Claude Code. **Session 06 (2026-12-09) recorded the six film takes** (scenarios 1–3 and the three new beats S4–S6, Kiran's decisions 2 and 3); see "Session 06" at the end. The session 05 sections below are kept as written then (tooling, headless validation, one dry run that is not for the film).

Every capture here is **scripted input** through the real game loop, not a human playtest. Human playtesting is a separate requirement and is still pending (`sessions/a9/A9-HUMAN-RECORD.md`).
## Method (the A7 film's capture contract, reused)

- **Run copy:** `capture/run_captures.sh` exports HEAD's `godot/` with `git archive` into a fresh folder, `/Users/kiran/Documents/jellyhop-a9-film-work/run-copy-<sha>-<stamp>/`. The repository's game is never run or changed. The script stops if tracked files under `godot/` have uncommitted changes, because the capture would not then show HEAD. Untracked import-generated `.uid` files are ignored, since they aren't in the archive.
- **build_id:** SHA-256 of `capture/source-manifest.txt` (SHA-256 of every file in the run copy's `godot/`, `.godot/` excluded, taken before anything is added): `3a4dc17f6f1715ad197ce189ab6a83dd09cdeb1c99fec56640a76a22bde4d4a3`, 196 files, rev `e37cf5fcb9e342f13f523466a8e0b57ad0451213`.
- **Copy-only additions** (never in the repository):
  - `godot/capture/capture_driver.gd`, this folder's driver;
  - for movie modes, `godot/override.cfg` (window 3840 × 2160, so Movie Maker records natively at 4K; the canvas stays 1280 × 720, stretch `canvas_items`).
- **Driver:** `capture/capture_driver.gd` extends the committed rule-test harness `godot/tests/a9_base.gd`, so it uses the tests' exact input path:
  - `Input.parse_input_event` + `flush_buffered_events`, each key sent at the end of the tick before the tick that reads it;
  - the tests' routes (`hop_to_p1_left_side`, `hop_right_to`, `hop_left_to`, `bait_p2_into_sauce`);
  - their read-only sampler at physics priority 1000.

  It also runs the harness's two preconditions: 60 ticks/s, and the brief's values pinned. F3 is pressed during the intro, so the debug view is on throughout. **One disclosed write**, as in the A2–A7 films: `game.test_mode = true` (no pause on focus loss). It never moves the jelly or writes fork or session state.
- **Checks:** each scenario asserts its route and the rules it shows, from the sampled rows. The driver prints `CAPTURE OK` and exits 0 only if all pass. In dry-run mode it stops after `CAPTURE_MAX_TICKS` and prints `DRY RUN STOP`.
- **Script checks** (`run_captures.sh`, `set -Eeuo pipefail` + ERR trap): Godot exit 0; `CAPTURE OK` or `DRY RUN STOP`; no `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading` or `Cannot open file`; for movies, ffprobe `mjpeg,3840,2160,60/1`.
- **Engine:** Godot 4.7.2.stable.official.ed1daf0bf, Compatibility (`OpenGL API 4.1 Metal - 90.5 - Compatibility - Using Device: Apple - Apple M4`). Movie Maker renders offline, so the footage says nothing about real-time frame pacing.

## Results in this session

| Run | Command | Result | Files here |
|---|---|---|---|
| Headless route validation | `bash capture/run_captures.sh validate 1 2 3` | S1 `CAPTURE OK` 7 / 0 (ticks 1–354); S2 `CAPTURE OK` 9 / 0 (1–464); S3 `CAPTURE OK` 7 / 0 (1–363) | `validate-s{1,2,3}-{godot.log,inputs.jsonl}`, `validate.sha256`, `validate-run.txt` |
| **DRY RUN, scenario 1, NOT FOR THE FILM** | `bash capture/run_captures.sh dryrun 1` | windowed, 4K; Godot exit 0; `DRY RUN STOP at tick 301`; checks up to the stop passed (debug view on; Telegraph 108 → Stab 180 = +72); ffprobe `mjpeg,3840,2160,60/1`, 301 frames; about 31 s wall time | `dryrun-s1-{godot.log,inputs.jsonl}`, `dryrun.sha256`, `dryrun-run.txt` |
| Try-segment tooling | `bash capture/try_terminal.sh` | no TTY in the agent's shell, so no timed recording; plain transcript: starter `check_detection` 4 / 4, exit 1, with its messages; diff; fixed 8 / 0, exit 0 | `try-transcript.txt`, `try.sha256` |

- **Dry-run video:** `/Users/kiran/Documents/jellyhop-a9-film-work/dryrun-20261209-231214/dryrun-s1.avi` (124.8 MB, outside git), SHA-256 `5b4733f8a393c51901a13e77fffce06ab103236514d757938deaf42c1fd1d8c0`.
- **Frame check:** one frame (n = 150), extracted to `…/DRYRUN-frame150-not-for-film.png` in the same folder and inspected. It shows the real Level 2 rendering with the debug view drawn: fork 1 labelled "TELEGRAPH 43", "aim 0/6 cooldown 0"; forks 2 and 3 "IDLE 98"; the blue (220 px) and orange (125 px) band lines; the jelly in the air over the gap after the dodge. That is my observation of one still, not a judgement of readability in play.

## Problems met while building the tooling (all in my tooling; the game behaved as specified)

1. **The stop on uncommitted changes fired on an untracked `godot/tests/test_a7_pins.gd.uid`.** Fix: check tracked files only (`--untracked-files=no`).
2. **The Telegraph start was read one or two ticks late.** `wait_until` started while the fork was already in Telegraph, so the driver reported "Stab = Telegraph + 73". The fork's own `shadow` and `down` events (ticks 108 and 180) showed 72. Fix: read every transition tick from the sampled rows (`entered()`).
3. **The scenario 1 cross check was stricter than the brief, and the cross started too late.** Fix: start the run on fork 1's Retract. The check now asserts R5's window (the jelly lands on P1 during the cooldown and is ignored there) instead of "no new Telegraph".
4. **Scenario 2's first route ended on P2 after fork 2's cooldown, and fork 2 struck the jelly (tick 420).** Fix: a second crossing back to P3, the staggered alternation the scenario is about.
5. **Scenario 3's hold check expected "held at once", but fork 1 was mid-Stab at the splat.** R7 says it finishes and then holds (`test_a9_respawn.gd:65` checks "held or finishing"). Fix: align the check with R7.
6. **`script -r` needs a TTY** ("tcgetattr/ioctl: Operation not supported on socket"). Fix: without a TTY, run the same steps with a plain transcript, and say so.

## Still to do (film batch, after the human checks)

- `bash capture/run_captures.sh take 1 2 3` from Terminal: windowed 4K takes. Kiran approves them before use; an AVI stays outside git.
- `bash capture/try_terminal.sh` in Terminal, for the timed terminal recording.
- Then `coverage.json`, `beat_sheet.json`, `RIFF.md`, `SHOTLIST.md`, `FACTCHECK.md`, `PROMPTS.md` and `BUILD-PROMPT.md` per the skill, with measured times and hashes.

## Session 06 (2026-12-09): the film takes

**What changed in the tooling (all copy-only; nothing in `godot/` changed):**
- `capture_driver.gd` has three new scenarios:
  - **4**, L on Level 1's win screen loads Level 2;
  - **5**, Esc pause mid-telegraph;
  - **6**, Level 1's fixed cycle.

  The driver also adds an on-screen label to every frame: `Scripted input — real game, not human play`. It's a `CanvasLayer` in the tree root, outside the game's scenes.
- Scenarios 4 and 6 load Level 1 (`res://game/main.tscn`) and route it with `tests/route_driver.gd`'s read-only `plan()` over the fixed rhythms, as `tests/test_dome_glints_state.gd` does. The route is key events only, decided after each tick and read on the next.
- **A second disclosed write in scenario 4:** `SceneTree.current_scene` is set to the Level 1 node the driver adds. This is a tree setting, not game state. The game's own L handler (`session.gd:436–438`, `change_scene_to_file`) can then replace Level 1, as it does when Level 1 is the main scene. `game.test_mode = true` is also set on the new Level 2 instance (same disclosed write as before).
- `run_captures.sh` accepts scenarios 1–6.

**Headless validation first** (`bash capture/run_captures.sh validate 1 2 3 4 5 6`, rev `18a5abc`):
- every scenario `CAPTURE OK`: S1 7 / 0, S2 9 / 0, S3 7 / 0, S4 4 / 0, S5 7 / 0, S6 7 / 0 (`validate-s{1..6}-godot.log`);
- import attempt 1 exited 134 (an engine abort with a C++ backtrace, in `…/validate-20261209-233903/import-1.log`), and attempt 2 exited 0. The script retries once for exactly this case, which an earlier README notes for fresh-cache imports.

**The takes** (`bash capture/run_captures.sh take 1 2 3 4 5 6`; windowed, Movie Maker, `--fixed-fps 60`; recorded 2026-12-09 23:43 EST):
- rev `18a5abc1eed338cb59aa532826ba8ab68c27a346`; build_id `3a4dc17f6f1715ad197ce189ab6a83dd09cdeb1c99fec56640a76a22bde4d4a3`. This build_id is the same as session 05's, because `godot/` is unchanged since then.
- Godot 4.7.2.stable.official.ed1daf0bf, `OpenGL API 4.1 Metal - 90.5 - Compatibility - Using Device: Apple - Apple M4`.
- Every take: Godot exit 0, `CAPTURE OK`, no error pattern, ffprobe `mjpeg,3840,2160,60/1`.
- **Each take's PASS/FAIL lines are identical to its headless validation** (`diff` of `validate-sN-godot.log` and `take-sN-godot.log`, session 06). The S6 input log is byte-identical to the validation's (same SHA-256).

| Take | File (outside git) | Duration | Frames | Resolution | SHA-256 | Checks | Shows |
|---|---|---|---|---|---|---|---|
| S1 | `take-s1.avi` | 5.967 s | 358 | 3840 × 2160, MJPEG, 60 fps | `27c4e9215199928c4150b7144eccfc4d5ab916f24a1d5f5754b94ac8b7a1f393` | 7 / 0 | Telegraph 108 → Stab 180 on empty P1; cross on cooldown tick 35 |
| S2 | `take-s2.avi` | 7.800 s | 468 | same | `eca13e08d245a52ec98f5ae8c500a6da509883435a4166494559759755da2772` | 9 / 0 | fork 2 Telegraph 174, fork 3 Telegraph 246; fork 2 strikes empty P2 at 413 |
| S3 | `take-s3.avi` | 6.117 s | 367 | same | `62038061f68a68b619d110d2e86c3cb8f5a1d1c3c1933eb8c56b524dd294c18c` | 7 / 0 | splat 194 (checkpoint P1, fork 2 mid-Telegraph); control returns 272 |
| S4 | `take-s4.avi` | 14.183 s | 851 | same | `102c30ab9cf7a27d09eb5a29d19281ed72ee17072983660413866141bff879e4` | 4 / 0 | Level 1 WON 555, 0 splats; prompt 616; L read 662 → `level2.tscn`, 4 reactive forks, INTRO; Level 1 node freed |
| S5 | `take-s5.avi` | 5.850 s | 351 | same | `4be755461f5a250c2a57bfa3185463c194605b845db8e123211d8613b35331d4` | 7 / 0 | Esc on Telegraph tick 20; PAUSED 129..219 (91 ticks), forks unchanged; resume at 21; Stab 271 = 108 + 72 + 91, jelly on P0 |
| S6 | `take-s6.avi` | 11.067 s | 664 | same | `63f142fed6f37fe21819beb3191d2c39bb4ab880ed6765ff0181f27ddb55cdf7` | 7 / 0 | Level 1: F3 → 0 debug views; 5 CYCLE forks, cycle position +1 on all 2875 fork-ticks checked; fork 1 descends at 281 with the jelly on P0; route to P2, no splat |

- Folder: `/Users/kiran/Documents/jellyhop-a9-film-work/take-20261209-233926/`. The SHA-256 of every AVI and input log is also in `capture/take.sha256`.
- Durations are from ffprobe (`format=duration`). Each take starts at the intro: the Level 2 takes press F3 at tick 20 and Enter about tick 52.

**Frames inspected** (extracted with ffmpeg, scaled, looked at; my observations of single stills, not judgements of play):
- S5 frame 170: PAUSED overlay, fork 1 "TELEGRAPH 20", forks 2–3 "IDLE 75", both bands drawn, the label at the bottom left.
- S4 frames 640 and 720: "SAFE! / press any key to play again" with the jelly in the dome, then the "JELLY HOP / Fork From Above" intro after L.
- S6 frame 288: fork 1 down on the empty P1, the jelly on P0, no debug view, the label.

**For Kiran (S4):** Level 2's intro shows the same title card as Level 1's, so the S4 take's last 2.5 s don't show anything that says "Level 2". The checks prove that the scene changed (`level2.tscn`, level 2, 4 reactive forks), but the picture doesn't show it. Options: narrate it; extend scenario 4 to skip the intro and show F3's debug view; or accept it as it is. I haven't changed it.

**Timing against the beat budgets:** every take's action is shorter than its beat (e.g. S2: 7.8 s of footage for a 1:00 beat). The narration window therefore needs labelled replays and held frames outside the real action interval (godot-waikthrough timing contract). The action itself is never slowed.

**Try segment:** `capture/try_terminal.sh` ran for real in this session: starter `check_detection` 4 passed / 4 failed, exit 1 → the fix → 8 / 0, exit 0 (`try-transcript.txt`, SHA-256 `fad0a6e2…55df`; work folder `…/try-20261209-234205/`). This shell has no TTY, so no live terminal recording was possible. `capture/try_reconstruct.py` draws the transcript's lines, unchanged, as three 3840 × 2160 stills labelled `Reconstruction of a real run (log: youtube/claude-liam-jelly-hop-a9/capture/try-transcript.txt)`:

| Still (outside git, `media/try/`) | SHA-256 |
|---|---|
| `T1-reconstruction.png` | `da256713ab1478d370ae2073e3400d43264ee8cbeb24373474ac709db111e237` |
| `T2-reconstruction.png` | `c4f482823f0cbfc3f9eb56d98fee771118220d46b4b298d038199cedd29d5337` |
| `T3-reconstruction.png` | `f3d5869671e3e2e826f3e0b2a3fbf9108e6715c3b1c0577d4d057fdfafbf4522` |

A live recording is still possible: run `bash youtube/claude-liam-jelly-hop-a9/capture/try_terminal.sh` in Terminal.

**Not done (by instruction):** no TTS, no `beat_sheet.json`, no `coverage.json` with times, no render.

## Session 07: draft cut (sessions 07 and 08, 2026-12-10)

**DRAFT — pending human observations. Not final, not for upload.** Built by Claude Code with the godot-waikthrough skill in walker mode, show-tell drawings for Explain and Close, and the your-turn closing block. Session 07 stopped on a usage limit after the first Gate V run; session 08 resumed from there. The reel is outside git: `/Users/kiran/Documents/jellyhop-a9-film-work/film-20261210/`. Its text records are copied to `draft/` here (beat sheet, coverage, clip record, fact check, shot list, prompts, QC reports). No media is in git.

**The file:** `/Users/kiran/Documents/jellyhop-a9-film-work/film-20261210/exports/landscape/claude-liam-jelly-hop-a9-DRAFT-pending-human.mp4`
- 207,047,844 bytes; **557.567 s (9:17.6)**; 3840 × 2160; 30 fps; h264 yuv420p; AAC 48 kHz stereo.
- SHA-256 `6e1e3392242a325a73fe2d605c43af11175367547f3105ec4b01f65b5cf48cd3`.
- Game revision shown: `18a5abc`, build_id `3a4dc17f…d4a3` (the session 06 takes, unchanged).

**Measured segment lengths** (from `draft/beat_sheet.json`; 36 beats):

| Segment | Beats | Length |
|---|---|---|
| Walker opening + summary | B00, B01, B01P | 0:41.4 |
| Explain | E1–E4 | 1:17.9 |
| **Show** (longest) | S1–S6, C1, C1R, C2, C2R, C3, C3R, C4, C4R, C5, C6 | **4:04.1** |
| Try | T1–T4 | 0:58.2 |
| Close | K1, K2, K3, K4, K4P, K5 | 1:26.0 |
| Verdict → Your Turn → outro | BVDT, BHTF, BOUT | 0:49.9 |
| **Total** | | **9:17.6** (limit 15:00) |

The beat sheet's 30 planned beats became 36. C1–C4 are each split into a code card and its result footage (CnR) at a sentence boundary, with no words changed. Three PENDING slots were added: B01P, K4P, and the 8 s of silence inside BVDT.

**Narration:** local Kokoro `am_onyx` ("Liam, in for Bear"), $0.00. 32 voiced beats, every SCRIPT.md line that is not PENDING, copied verbatim. **Not voiced, by rule:** B01's playtest line, K2, K3, K4's own words, and BVDT's playtest and tryout results. Each has a visible card or verdict line, "PENDING: narration after Kiran's checks", and silence of its planned length: B01P 5 s, K2 20 s, K3 15 s, K4P 8 s, BVDT 8 s. No words were written for them.

**Pictures:**
- E1–E4, K1, K4: Manim at 3840 × 2160 by `./art run`. Gate A, Gate W and Gate B are clean for all six. E2's caption first failed strict Gate B (outside the safe area) and was moved inside.
- Twelve Remotion beats: B00, B01, C1–C6, BVDT, BHTF, BOUT.
- Footage from the session 06 takes, checked against `take.sha256` first. Each take is shown at real speed (every second engine frame), then as a labelled replay (every engine frame, 1/2–1/16 speed), then as a labelled held frame. Each clip is exactly its beat's frame count, so it plays at ratio 1.000000 and the compiler reported no retiming. The tool is `tools/make_timeline.py`.
- S4 carries the editorial **"Level 2" film caption** (a cream serif card marked "film caption — not part of the game") from take frame 661. Then it cuts to an excerpt and a replay of take S1 (Level 2, F3 on: TRACK at tick 85, TELEGRAPH at tick 108). The game's HUD is unchanged.

**Defects found and fixed (session 08), after Gate V run 1 (6 BLOCKER, 3 MAJOR; `draft/qc/gate-v-run1-REPORT.md`):**
1. **Black frames.** Every take ends with 5 dark frames after the driver's last sampled row (luma 24 against about 80). S1–S6 had them in their ranges, and S2's held frame was one of them. The ranges now end at the last sampled frame, a guard stops on any dark frame, and S1–S6 were re-cut at the same durations.
2. **T1–T3 edge-bleed.** The session 06 terminal stills put text outside the 5% title-safe inset. They are now scaled to 88% onto their own background colour, with nothing cropped.
3. **S4 caption region.** The caption was declared as a contrast region for the whole beat, but it is on screen only in the Level 2 frames. The region is now recorded in `clips.json` (`caption_box_4k`) and checked by eye: ink on cream.
4. **Run 2: T2 low contrast** (0.29 < 0.30). T2 was redrawn by `capture/try_reconstruct.py` with an opt-in brighter palette (`A9_TRY_BRIGHT=1`), from the same transcript (SHA-256 `fad0a6e2…55df`) with the same 27 lines. The new still is `media/try/T2-reconstruction-s08.png`, SHA-256 `d9dec68f2e8bfdc1cb03a0c971177b4216559aeaf2f5511eee370b6a631a5ba8`. The session 06 PNGs are unchanged.

The replaced clips are kept in the reel's `_superseded/s07/`. Two compatibility notes:
- `art run`'s own review compile refuses beats whose audio file is shorter than the beat. These beats carry lead and tail padding in the master, as A7's did. So the review cut and Gate V were run with the explicit master: `compile.py --review --fps 30 --audio audio/master.wav`. The compiler's default of 24 fps would have re-rounded every beat.
- The outro props now name `handle: "@NikBearBrown"`. The component hardcodes the handle (seen on the card), but `bookend_check.py` reads the props.

**QC on the master (final runs):**

| Check | Result |
|---|---|
| Gate V (strict), review cut | run 3: 72 frames, **0 BLOCKER, 0 MAJOR** (`draft/qc/gate-v-REPORT.md`) |
| GATE T (inside `./art final`, and run directly) | **PASS**, 36 beats, 0 FAILs (`draft/qc/TYPECHECK.md`) |
| `./art final` | written; `…verified.json` receipt (`draft/qc/`) |
| master_check | **PASS** 3840×2160, 30 fps, yuv420p, h264, 557.6 s |
| loudness_check | **PASS** −24.46 LUFS integrated, −2.89 dBTP (window −28 to −18) |
| bookend_check | **PASS**, four bookends |
| `./art godot-waikthrough --check` | **PASS**, 10 implemented features, 14 evidence intervals, 6 captures at 3840×2160 |
| Contact sheet | `_qc/contact_sheet_master.png` in the reel (one frame per beat at 50%), inspected |

**Not done:**
- no whisper transcript check of the narration;
- no human viewing with sound;
- Kiran's script review;
- the PENDING lines;
- the title is still PENDING (Kiran confirms).

**Session 10 (2026-12-10): title confirmed.** Kiran chose "Teach a Fork to Think: a State Machine in Godot 4". SCRIPT.md, BEAT-SHEET.md and `tools/make_reel.py` (`TITLE`) now use it. The DRAFT render above, and its records in `draft/` (`beat_sheet.json`, `SHOTLIST.md`), still show and voice the working title "Teach one game-AI technique: the reactive fork"; they are left as the record of that render. Not re-rendered: the final render, with the BOUT title card and narration re-made, comes after the human lines.

## Session 11: final render (2026-12-10)

**FINAL candidate. Kiran still watches it before upload (checklist 5.10). Not uploaded.**

Built by Claude Code with the same pipeline as the draft. The draft's record above, its reel and its `draft/` folder are unchanged. The final reel is a new folder, `/Users/kiran/Documents/jellyhop-a9-film-work/film-final-20261210/`, cloned from the draft reel (APFS clone). The media of every beat that changed was moved to its `_superseded/draft/`. The final text records are in `final/` here (beat sheet, coverage, clip record, FACTCHECK, SHOTLIST, PROMPTS, and `qc/` reports including WHISPER.md). No media is in git.

**The file:** `/Users/kiran/Documents/jellyhop-a9-film-work/film-final-20261210/exports/landscape/claude-liam-jelly-hop-a9.mp4`

| Field | Value |
|---|---|
| Filename | `claude-liam-jelly-hop-a9.mp4` |
| Size | 212,432,820 bytes |
| Duration | **647.933 s (10:47.9)** |
| Video | 3840 × 2160, 30 fps, h264, yuv420p |
| Audio | AAC 48 kHz stereo |
| SHA-256 | `08eec095fe01b7ab40a4c7267cf5aec30eedfb693ab427608603fc4b81ae5a7c` |

**Revision shown:** "Game source as captured: 18a5abc (unchanged through 83b9bab)", on the K5 slate and the verdict card.
- `git diff --stat 18a5abc HEAD -- godot/game godot/features godot/project.godot godot/ui` was empty at HEAD `83b9bab`.
- `tools/make_timeline.py` reruns that diff and stops on any output.
- Note: the working tree has an uncommitted change to `godot/project.godot` (it drops the explicit `[physics] common/physics_ticks_per_second=60` block; file mtime 2026-12-10 19:53). It isn't in any commit, so it isn't in the film, and this session didn't touch it.

**Measured segment lengths** (`final/beat_sheet.json`, 38 beats, all voiced):

| Segment | Beats | Length |
|---|---|---|
| Walker opening + summary | B00, B01, B01K | 0:48.2 |
| Explain | E1–E4 | 1:17.9 |
| **Show** (longest) | S1–S6, C1, C1R, C2, C2R, C3, C3R, C4, C4R, C5, C6 | **4:04.1** |
| Try | T1, T2, T2W, T3, T4 | 1:30.6 |
| Close | K1, K1B, K2, K3, K4, K4K, K5 | 2:17.2 |
| Verdict → Your Turn → outro | BVDT, BHTF, BOUT | 0:49.9 |
| **Total** | | **10:47.9** (limit 15:00) |

Try comes before Close.

**What changed from the draft.** Narration comes from the record only; quotations are checked verbatim by `tools/make_reel.py`'s `quoted()`. See SCRIPT.md for the final text.
- Pending slots replaced by voiced cards:
  - B01P → B01K, Kiran (a);
  - K4P → K4K, Kiran (d).
- New beats:
  - K1B, Kiran (b);
  - T2W, the tutorial's first-tick worked example.
- Rewritten from the record:
  - K2, the tryout, bounded;
  - K3, Kiran (c), marked future work;
  - T4, typeset from `teach/TUTORIAL.md` §8 with the 0–119 display;
  - K5, the revision, the AI voice and the description line;
  - BVDT, bounded claims only;
  - BOUT, the new title.
- B00 and BHTF were re-rendered for the new title in their props; their audio is unchanged.

**Audio:** Kokoro `am_onyx`, $0.00.
- 10 beats generated: B01K, T2W, T4, K1B, K2, K3, K4K, K5, BVDT, BOUT.
- K5 was regenerated once with the SHAs spelled with commas, because Kokoro read a hyphenated "a" as /ɐ/.
- The other 28 mp3s are the draft's files, unchanged: SHA-256 checked before and after (`final/qc/reused-mp3.sha256`, 28 OK). Their narration is byte-identical to the draft's.

**QC on the master:**

| Check | Result |
|---|---|
| Gate V (strict), review cut | run 1: 76 frames, **0 BLOCKER, 0 MAJOR** (`final/qc/gate-v-REPORT.md`) |
| GATE T (inside `./art final`) | **PASS**, 0 FAILs (`final/qc/TYPECHECK.md`) |
| `./art final` | written; `…verified.json` receipt (`final/qc/`) |
| master_check | **PASS** 3840×2160, 30 fps, yuv420p, h264, 647.9 s |
| loudness_check | **PASS** −24.52 LUFS integrated, −2.89 dBTP; every narration beat has audio |
| bookend_check | **PASS**, four bookends |
| `./art godot-waikthrough --check` | **PASS**, 10 implemented features, 14 evidence intervals, 6 captures at 3840×2160 |
| Whisper transcript (`tools/whisper_check.py`, faster-whisper base.en, local) | 38 beats, 37 ≥ 0.90; **S5 0.865 REVIEW**, inspected: reused draft audio, "Esc" is /ɛsk/ in Kokoro's phonemes (whisper wrote "esque") — ASR artefact, kept, threshold unchanged (`final/qc/WHISPER.md`) |
| Contact sheet | `_qc/contact_sheet_master.png` in the reel (one frame per beat at mid-beat), inspected: no PENDING card; B00, BHTF and BOUT show the new title; labels present |

**Compatibility notes:** both are the same as the draft's.
- `art run` rendered the four Remotion slates, then refused at its own review compile ("narration duration disagrees") because the beats carry lead and tail padding. The review cut and Gate V therefore used `compile.py --review --fps 30 --audio audio/master.wav`.
- `art final` used `--audio audio/master.wav`.

**For Kiran's viewing:**
- Kokoro says "Kiran" as /kɜːɹən/ ("KUR-en") in every beat, including the unchanged draft beats E4 and K4. It was kept consistent; changing it means re-voicing every beat that says the name.
- Whisper also hears "A.N." as "An", although Kokoro's phonemes are the two letters.

## Session 12: greeting fix (2026-12-10)

**Reason:** Kiran's final viewing found "Hallo". The opening card said "Hallo, Liam" and the voice said "Hallo." Kiran asked for "Hello" and a re-render, with nothing else changed. **The re-render needs Kiran's viewing of the changed opening (checklist 5.10, PENDING). Not uploaded.**

**The string came from:** `tools/make_reel.py` lines 124, 131, 135 and 556. It's also the example in the course skill's show-tell rule 6 ("BIDEA opens with a world-language greeting (`Hallo. This is Liam, in for Bear.`)"). No gate checks the greeting.

**Changes:**
- `tools/make_reel.py`: those four lines now say "Hello" (narration, the show event, the card's prop, and the metadata).
- SCRIPT.md: line 17 now says "Hello."
- `draft/` and `final/` are unchanged, as the records of the earlier renders. This render's text records are in **`final-s12/`**.

**Only B00 was regenerated.**
- `make_reel.py` was run into a scratch folder. Its beat sheet differed from the reel's in the greeting fields, and also in K5's narration and BVDT's SOURCE line, because those name HEAD (now `e14414a`). To keep K5 and BVDT unchanged, the reel's beat sheet was patched in exactly the four greeting fields (`metadata.greeting`, B00 `narration_text`, `show[0].event`, `props.greeting`). K5 and BVDT still say "unchanged through 83b9bab". That's still true: the revision diff is empty at `e14414a` (below).
- **B00 audio:** Kokoro `am_onyx`, `--only B00`, 18.30 s, $0.00.
  - New mp3 SHA-256 `1f3c510e52e0465fc83a330f1fb564b7f6bced86d2f1be58356c909f59201a96`.
  - The old one, `6edcee57…2f2`, is kept in the reel's `_superseded/hallo/`.
- **B00 timing:** re-timed with `make_timeline.py`'s own rules (0.4 s lead + voice + 1.2 s tail, rounded up to a frame), 19.967 → **19.933 s** (one frame shorter). `seg-B00.wav` was rebuilt, and `audio/master.wav` re-concatenated from the unchanged `segments.txt`. The helper is in `final-s12/qc/retime_b00.py.txt`.
  - `make_timeline.py` was **not** rerun, because it would redraw K5 with the new HEAD.
- **B00 card:** `remotion_scenes.py --only B00 --force`, 598 frames at 3840 × 2160. It shows "Hello, Liam".
- **Reused, verified by SHA-256 before and after:**
  - the 27 non-B00 entries of `final/qc/reused-mp3.sha256` (27 OK);
  - all 37 other mp3s (37 OK);
  - the 31 other `media/*.mp4` (31 OK);
  - the 39 other segment wavs (39 OK).
- **Superseded files** are kept in the reel's `_superseded/hallo/`: beat_sheet.json, SHOTLIST.md, B00.mp4, beat-B00.mp3, seg-B00.wav, master.wav, timings.json, WHISPER.md and the contact sheet.

**The file:** `/Users/kiran/Documents/jellyhop-a9-film-work/film-final-20261210/exports/landscape/claude-liam-jelly-hop-a9.mp4`

| Field | Value |
|---|---|
| Filename | `claude-liam-jelly-hop-a9.mp4` |
| Size | 212,434,562 bytes |
| Duration | **647.900 s (10:47.9)** |
| Video | 3840 × 2160, 30 fps, h264, yuv420p |
| Audio | AAC 48 kHz stereo |
| SHA-256 | `c698b365140c1569a9c3569432dec2e7c1beabeee13fe1caeab8f9550eae6873` |

**Superseded file**, copied with `cp` before the render (never deleted), in the same folder:
- `claude-liam-jelly-hop-a9.SUPERSEDED-hallo.mp4`: 212,432,820 bytes, SHA-256 `08eec095fe01b7ab40a4c7267cf5aec30eedfb693ab427608603fc4b81ae5a7c` (the session 11 file);
- its receipt, `claude-liam-jelly-hop-a9.SUPERSEDED-hallo.verified.json`.

**Segments:**

| Segment | Length |
|---|---|
| opening | 0:48.20 |
| Explain | 1:17.90 |
| **Show** (longest) | **4:04.10** |
| Try | 1:30.63 |
| Close | 2:17.17 |
| closing block | 0:49.90 |
| **Total** | **10:47.90** (limit 15:00) |

**Revision check:** `git diff --stat 18a5abc HEAD -- godot/game godot/features godot/project.godot godot/ui` is empty at HEAD `e14414a`.

**QC on the new master:**

| Check | Result |
|---|---|
| Gate V (strict), review cut (`compile.py --review --fps 30 --audio audio/master.wav`) | 76 frames, **0 BLOCKER, 0 MAJOR** (`final-s12/qc/gate-v-REPORT.md`) |
| GATE T (inside `./art final`) | **PASS** (`final-s12/qc/TYPECHECK.md`) |
| `./art final` | written, `…verified.json` receipt (`final-s12/qc/`) |
| master_check | **PASS** 3840×2160, 30 fps, yuv420p, h264, 647.9 s |
| loudness_check | **PASS** −24.52 LUFS integrated, −2.97 dBTP; 38 beats checked for silence |
| bookend_check | **PASS**, four bookends |
| `./art godot-waikthrough --check` | **PASS**, 10 implemented features, 14 evidence intervals |
| Whisper, B00 alone | **0.976 ok**, transcript "Hello, this is Liam in For Bear. …". Only difference: `godot` → `go dough`. Session 11's B00: 0.959, `hallo` → `hello` |
| Whisper, master audio 0–20 s | "Hello, this is Liam in For Bear. Here's the kind of request …" |
| Whisper, all 38 beats | 36 ok, 2 REVIEW. **S5 0.865**: as in session 11 (reused audio, "Esc" → "esque"). **C1 0.577**: a hallucinated "… bye bye bye" tail in this batch run. C1's mp3 is unchanged (SHA OK) and scored 0.966 in session 11; rerun alone twice, it scored **0.966 ok** both times. Threshold unchanged (`final-s12/qc/WHISPER.md`) |
| Contact sheet | `_qc/contact_sheet_master.png` (one frame per beat at mid-beat), inspected: B00 shows "Hello, Liam"; K5 and BVDT show "unchanged through 83b9bab", as in session 11; no PENDING card |
