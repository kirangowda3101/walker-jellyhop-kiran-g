# CAPTURE: tooling for the A9 film (session 05: tooling, headless validation and one DRY RUN only)

Written by Claude Code, 2026-12-09. **No film take has been recorded.** What exists:
- the tooling;
- a headless validation of the three scenario routes (no video);
- one 5-second windowed **dry run** of scenario 1, which proves the tooling works. **The dry run is not for the film.**
- a validation run of the Try-segment terminal tooling, as a plain transcript.

Every capture here is **scripted input**, not a human playtest.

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
