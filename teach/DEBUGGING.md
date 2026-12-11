# DEBUGGING — what actually went wrong while building the reactive fork and its exercises

Draft by Claude Code from session logs; Kiran's review: done 2026-12-10 (accurate; one stale line about the tryout corrected). Tryout entries: see T1 and T2 (participant AN, 2026-12-10).

Each entry has the symptom, the output or observation that revealed it, the fix and a source. Sources are a session transcript in `sessions/a9/` with its line number (`file.jsonl:line`) or a log with its line number. Session lines carry UTC timestamps. Only failures that happened are listed; nothing here is predicted.

## A. Building the game technique (sessions 02 and 03)

### A1. The planned "L: Level 2" hint would have broken an earlier test
- **Symptom:** session 02 was going to show the Level 2 shortcut on Level 1's win screen. It stopped before editing anything.
- **Revealed by:** an earlier test asserts the exact win-screen lines. `godot/tests/test_slice.gd:794` (`hud-text-per-state`) requires `["SAFE!", "press any key to play again"]` from `hud.lines()`. The session found this by reading, before any run (`sessions/a9/02-build-technique-and-rule-tests.jsonl:27`, report at `:40`).
- **Fix:** Kiran's Revision 1 (`a145d36`). Level 1's win-screen text stays unchanged. L loads Level 2 but is not shown on screen. README.md documents it. The earlier test is unchanged.

### A2. "Cannot infer the type" parse errors in three new test files
- **Symptom:** a test file failed to load, and the run exited 1.
- **Revealed by:**
  - `SCRIPT ERROR: Parse Error: Cannot infer the type of "end" variable because the value doesn't have a set type.` in `test_a9_aim.gd` (`sessions/a9/03-build-resume.jsonl:631`);
  - the same error for `reached` in `test_a9_respawn.gd` (`:678`);
  - the same error for `centres_ok` in `test_a9_level1.gd` (`:730`).
  In each case `:=` was given a value whose type GDScript cannot infer.
- **Fix:** an explicit type, for example `var reached: bool = sc > 0` (`:679`) and `var centres_ok: bool = ...` (`:736`).

### A3. R8: the pause test indexed the pause one tick off (the test was wrong, the game was right)
- **Symptom:** `FAIL R8-pause-frozen: PAUSED ticks 168..208 (41), every reactive fork's state, n, aim, cooldown and hold flags equal to tick 167: false` (`sessions/a9/03-build-resume.jsonl:678`).
- **Cause:** the Esc event is handled when it is flushed at the end of a tick, after that tick's sample. The test took the pause span from the live state, not from the sampled rows, so its first "paused" tick still showed the last playing tick's advance.
- **Fix:** read the span from the sampled rows: the first row sampled in PAUSED, then the first PLAYING row after it (`:708`). The test now passes: `PASS R8-pause-frozen: PAUSED ticks 169..209 (41)` (`logs/godot_test_a9_freeze_60fps.log:281`). The game code was not changed.

## B. Reviewing and measuring (session 04)

### B1. The rule tests checked the bands against the implementation's own constants
- **Symptom:** none at run time. That was the problem.
- **Revealed by:** review. R1–R5, R8 and RR compare against `T.AI_DETECT_PX`, `T.AI_STRIKE_PX`, `T.AI_AIM_TICKS`, `T.AI_TELEGRAPH_TICKS` and `T.AI_COOLDOWN_TICKS` from `godot/game/slice_tuning.gd`. A drifted value would have moved the tests with it. Some values were already pinned: R4 pinned 7, 18 and 17 (`godot/tests/test_a9_strike.gd:10`), and R10's model held 6, 72, 48, 25 and 17 as literals (`godot/tests/test_a9_harmless.gd:25–29`, checked at `:35`). Nothing pinned 220 or 125.
- **Fix:** `brief-values-pinned` in `godot/tests/a9_base.gd`, right after the 60 Hz precondition. It checks the eight values against the brief's literals.
- **Proof:** a temporary edit to 200 px. Result: `FAIL brief-values-pinned: detect 200.0 (220) ...`, exit 1 (`logs/godot_test_a9_detection_60fps_mutation_detect200.log:4`). The edit was then restored, and `A9 DETECTION: 10 checks / 0 failures` followed (`sessions/a9/04-review-cost-teach-evidence.jsonl:427`).

### B2. Cost script: a freed node inside a loop silently skipped the intro skip
- **Symptom:** in the first cost run, the forks_8 case failed its own condition. All 8 forks read `TRACK/119` after 300 measured ticks; they should have read at least 300 (`logs/godot_cost_ai_60fps_attempt1.log:23–24`). The JSON is `evidence/cost-ai-1796872988.64068.json`, with `"conditions_held": false`.
- **Revealed by:** `SCRIPT ERROR: Cannot call method 'get_script' on a previously freed instance.` (`logs/godot_cost_ai_60fps_attempt1.log:7` and `:16`). The script freed the dome-glints node, which is also a child of the session, while iterating the session's children. The error aborted the setup function before its Enter key event. The intro pan then ran on its own, and the forks started tracking late. A scratch probe found the error (`sessions/a9/04-review-cost-teach-evidence.jsonl:543`).
- **Fix:** find the driver first and free it after the loop, as `cost_effects.gd` does (`godot/tests/cost_ai.gd`, `setup_game`). The three real runs then held their conditions (`logs/godot_cost_ai_60fps_run1.log`, `run2`, `run3`).

### B3. Engine performance monitors read 0 headless
- **Symptom:** `engine physics 0.0000 ms` and `engine process 0.0000 ms` in every case (`logs/godot_cost_ai_60fps_attempt1.log:6`, `:15`, `:28`).
- **Revealed by:** the same run. Also, `cost_effects.gd`'s log shows one constant value for every case (`logs/godot_cost_effects_60fps.log`), so these monitors don't separate cases headless.
- **Fix:** wall time per frame is the primary measure, as `cost_effects.gd`'s verdicts use. The monitors stay in the JSON for reference.

## C. The exercise checks against typical wrong answers (session 04)

Each wrong answer is the teach/solution project with one typical mistake from CHANGE-BRIEF.md §5. Each was copied to `/tmp/a9-wrong-exN/` and checked through the wrapper with `GODOT_PROJECT=/tmp/a9-wrong-exN`. Session 05 rebuilt them from the updated solution in `/tmp/a9s05/a9-wrong-exN/` (D4) and reran them: the PASS/FAIL lines are unchanged, and the line numbers below are those of the session 05 logs.

### C1. Exercise 1: the count builds up across separate visits
- **Mistake:** in `ex1_your_code.gd`, Track adds 1 on a strike-band tick but has no `else: b.aim = 0`.
- **Output** (`logs/a9-wrong-ex1_check_detection_60fps.log:20–23`), exit 1:
  ```
  FAIL no-telegraph-after-interrupted-contact: first Telegraph tick: s+70; visits of 5 band ticks on s+60..64 and s+70..74, each followed by a step out; aim on s+65 (out): 5
    MESSAGE: Telegraph started after interrupted contact. Reset the counter when the jelly leaves the strike band.
  FAIL telegraph-on-6th-consecutive-strike-band-tick: visit 3 starts on s+80 and stays; first Telegraph tick s+70 (expected s+85)
    MESSAGE: Telegraph started on tick s+70, before the jelly had 6 consecutive ticks in the strike band (expected s+85).
  ```
- **Fix:** reset `b.aim` to 0 on any Track tick with dx > 125 (teach/solution).

### C2. Exercise 2: the countdown is cancelled when the jelly leaves range
- **Mistake:** `step_telegraph` starts with `if dx > DETECT_PX: b.enter(Brain.IDLE); return`.
- **Output** (`logs/a9-wrong-ex2_check_telegraph_60fps.log:23–24`), exit 1. Run A (the jelly stays) passes; run B fails:
  ```
  FAIL B-leaves-and-returns-stab-still-on-telegraph-tick-72: Telegraph on T = s+49 for 41 consecutive ticks; first Stab tick T+146 (expected T+72)
    MESSAGE: Leaving range changed the attack time. Finish the committed countdown independently of detection.
  ```
- **Fix:** the countdown reads only `b.ticks`, never `dx` (teach/solution).

### C3. Exercise 3: the fork reacts before its cooldown is over
- **Mistake:** `step_retract` enters Idle but never sets `b.cooldown`.
- **Output** (`logs/a9-wrong-ex3_check_recovery_60fps.log:20–23`), exit 1:
  ```
  FAIL cooldown-idle-48-ticks-ignoring-the-jelly: Idle from I = S+42 for 1 ticks, then TRACK, with the jelly in the strike band (dx <= 125) on Idle ticks 0..47: true
    MESSAGE: The fork reacted before its 48-tick cooldown finished. Keep it Idle until the cooldown expires.
  FAIL reacts-again-on-idle-tick-48: Idle tick 48 (S+90): TELEGRAPH; next Telegraph I+6 (expected I+53)
    MESSAGE: The fork reacted on Idle tick 1; it must react again on Idle tick 48, not before.
  ```
- **Fix:** `b.cooldown = COOLDOWN_TICKS` after `b.enter(Brain.IDLE)` (teach/solution).

## D. Session 05 additions

### D1. The failed first benchmark attempt (summary of B2 and B3)
- **Symptom:** the first `cost_ai.gd` run measured forks that were not tracking for the whole measurement: `COST forks_8 check: state PLAYING, 8 reactive forks, all in Track through 300 measured ticks: false ... "TRACK/119 dx 210.0" ...` (`logs/godot_cost_ai_60fps_attempt1.log:23`), then `ERROR: COST case forks_8 did not hold its conditions during measurement` (`:24`) and `COST AI: 3 cases x 300 frames after 60 warm-up; conditions held: false` (`:32`).
- **Output:** two causes, both in that log:
  - `SCRIPT ERROR: Cannot call method 'get_script' on a previously freed instance.` at `setup_game (res://tests/cost_ai.gd:113)` (`:7`, `:16`). The error aborted the setup before its Enter key event, so the intro skip never happened (B2).
  - `engine physics 0.0000 ms ... engine process 0.0000 ms` in every case (`:6`, `:15`, `:28`): Godot's timing monitors read 0 headless, so they could not have measured the forks anyway (B3).
- **Fix:** free the effects driver after the loop over the session's children, not inside it (B2), and use wall time per frame as the primary measure (B3). The run's JSON is kept and marked failed: `evidence/cost-ai-1796872988.64068.json` has `"conditions_held": false`. It is not used for the verdict (TEST-REPORT.md, A9 cost, "Failed first attempt").
- **Source:** `logs/godot_cost_ai_60fps_attempt1.log`. Through the wrapper, the run exited 1 (`ERR: command failed: ./scripts/run-test.sh cost_ai.gd 60 300` / `run1 exit=1`, `sessions/a9/04-review-cost-teach-evidence.jsonl:441`; excerpt `sessions/a9/04-review-cost-teach-evidence.excerpt.md`, Tool errors). The error was located at `:550–551`.

### D2. Session 04: a folder removal was blocked by a permission check
- **Symptom:** the command that built the three wrong-answer copies started with `rm -rf "/tmp/a9-wrong-ex$n"` and was not run.
- **Output:** the session 04 result event lists it under `permission_denials` (tool `Bash`, `tool_use_id` `toolu_01THphJ5dj3vDQnuZ3AD1QCg`) (`sessions/a9/04-review-bundle.txt`, "RESULT EVENT"). The transcript records `"subtype":"permission_denied"`, `"decision_reason_type":"safetyCheck"`, `"decision_reason":"Dangerous rm operation not ruled out — the shell may read this command differently than it was parsed"` (`sessions/a9/04-review-cost-teach-evidence.jsonl:787`). The tool result says the command "was NOT run" (`:788`).
- **Fix:** the folders did not exist yet, so session 04 reran the command without the removal. It first stopped if any `/tmp/a9-wrong-exN` already existed (`:794`), then ran the checks (`:796`). Session 05 found those folders still present, so it built fresh copies under a new, empty parent, `/tmp/a9s05/a9-wrong-exN`, again without `rm -rf`. The folder basenames, and so the log names, are unchanged.

### D3. Session 05: a status command ran in the wrong directory
- **Symptom:** after the Part B edits, `git status --short teach/` exited 128.
- **Output:** `warning: could not open directory 'teach/teach/': No such file or directory` / `fatal: ambiguous argument 'teach/': unknown revision or path not in the working tree.`
- **Cause:** the same shell command had started with `cd teach`, so the relative path pointed at `teach/teach/`. The edits earlier in that command had already completed.
- **Fix:** rerun from the repository root with `git status --short teach/`, which listed the expected 12 changes. My (Claude Code's) mistake, not a project fault. Source: session 05 transcript (`sessions/a9/05-fixes-excerpts-report-film-prep.jsonl`).

### D4. Session 05: the provided prerequisites contained earlier answers (Revision 2)
- **Symptom:** no check failed. The problem was found by reading the code, against CHANGE-BRIEF.md Revision 2.
- **Observation:** the starter's `common/provided.gd` (session 04) held Exercise 1's whole answer (`detect()`: both bands, Idle ↔ Track, the consecutive counter with its reset, Telegraph on the 6th tick) and Exercise 2's answer (`telegraph()`: `if b.ticks >= 72: b.enter(Brain.STAB)`). `ex2_fork.gd` and `ex3_fork.gd` called them.
- **Fix:** `provided.gd` was removed from both projects. Each scene's fork script now runs its own fixed rig. Ex2: Track on the first strike-band tick, Telegraph 5 ticks later. Ex3: the same, plus the Stab scheduled 72 ticks after the Telegraph on the fork's own clock. Neither uses the detection band or a consecutive count. All 9 PASS/FAIL result lines and counts match session 04 (`logs/{solution,starter}_check_*_60fps.log`, `logs/a9-wrong-ex*_60fps.log`).
- **Control:** the Ex2 rig's logic, pasted into the Exercise 1 stub, fails `check_detection` 3 / 5 (`logs/a9-rigcopy-ex1_check_detection_60fps.log`), so it can't be used as the Exercise 1 answer.

### D5. Session 05: film capture tooling, five failed validation runs (my driver, not the game)
- **Symptom:** the first headless validations of `youtube/claude-liam-jelly-hop-a9/capture/capture_driver.gd` printed `CAPTURE FAILED`, and `run_captures.sh` stopped.
- **Output:**
  - `STOPPED: godot/ has uncommitted changes` (an untracked, import-generated `godot/tests/test_a7_pins.gd.uid`);
  - `FAIL s1-committed-stab-on-telegraph-tick-72: Stab from 183 = Telegraph + 73`;
  - `FAIL s1-crossed-p1-during-cooldown-no-new-telegraph: ... on P1 274 (cooldown tick 52)`;
  - `FAIL no-splat: first SPLAT/REFORM tick: 420` (scenario 2);
  - `FAIL s3-checkpoint-fork-held-through-splat-and-reform: ... false`;
  - `script: tcgetattr/ioctl: Operation not supported on socket` (the Try tooling, with no TTY).
- **Cause and fix:** in every case the game was right and the driver was wrong.
  - The Telegraph start was read late: the fork's own events were 108 and 180, exactly 72 apart. The driver now reads transitions from the sampled rows.
  - The crossing check was stricter than R5: the cross now starts on the Retract, and the check asserts the cooldown window.
  - The scenario 2 route stood on P2 after fork 2's cooldown: it now alternates plates.
  - The scenario 3 check ignored R7's "finish, then hold": it now matches `test_a9_respawn.gd:65`.
  - The source check now looks at tracked files only, and the Try script falls back to a plain transcript without a TTY.

  After the fixes, all three scenarios printed `CAPTURE OK` (7 / 0, 9 / 0, 7 / 0).
- **Source:** `youtube/claude-liam-jelly-hop-a9/CAPTURE.md`, "Problems met"; `capture/validate-s{1,2,3}-godot.log`; session 05 transcript.

## E. Session 06 additions (2026-12-09)

### E1. Session 06: a header comment made the packet's line references wrong (my mistake)
- **Symptom:** after Part 2 added an 11-line header to `ex2_fork.gd` and a 12-line header to `ex3_fork.gd`, the line references to those files in `sessions/a9/TUTORIAL-PACKET.md`, written just before, all pointed 11 or 12 lines too early.
- **Revealed by:** reading the files with line numbers after the edit (`cat -n`) and listing every `ex2_fork.gd:` / `ex3_fork.gd:` reference in the packet.
- **Fix:** I remapped each reference (+11 for Ex2, +12 for Ex3). My first remap also got two range starts wrong (`21–39` and `22–48`, which should be `22–39` and `23–48`); I fixed those and listed the references again. Lesson: write line references after the edits that move them. Source: session 06 transcript.

### E2. Session 06: the web fetch returned the Orkin PDF as raw bytes
- **Symptom:** a fetch agent asked to verify four quotes from the Orkin GDC 2006 PDF reported every quote "NOT VERIFIED": the tool had returned the compressed PDF byte stream, not text.
- **Fix:** the tool had saved the bytes to a local file. I copied it to an empty folder, extracted the text with `pdftotext -layout` and searched it. All four quotes are verbatim, on pages 1 and 2 of 18 (`youtube/claude-liam-jelly-hop-a9/sources.md` §1). No quote was used before that check.

### E3. Session 06: the first Godot import of a fresh capture copy aborted
- **Symptom:** `import attempt 1: exit 134`, then `Abort trap: 6` with a C++ backtrace (`/Users/kiran/Documents/jellyhop-a9-film-work/validate-20261209-233903/import-1.log`).
- **Fix:** none needed. `run_captures.sh` retries the import once for this case, and `import attempt 2: exit 0` followed. The next fresh copy (the takes) imported on the first attempt. Not investigated further. It matches the A5 note that a fresh-cache import can need a second run (A9-CHECKLIST.md 9.1).

### E4. Session 06: an Explain drawing overlapped its own label
- **Symptom:** in the first still of `E3_Committed`, the final check mark sat on top of the label "our choice", and the fork wasn't over its plate.
- **Revealed by:** looking at the contact sheet of the four Explain stills (the show-tell "stills first" step).
- **Fix:** I moved the label under the bar, the fork over the plate and the jelly's end point to the right, then re-rendered and looked again (`youtube/claude-liam-jelly-hop-a9/explain/PICTURES.md`).

### E5. Session 06: the transcript excerpt's credential scan matched its own search command
- **Symptom:** `scan hits 8, redactions 2` for `sessions/a9/05-fixes-excerpts-report-film-prep.excerpt.md`.
- **Revealed by:** the hit list. All 8 hits are on excerpt line 239: session 05's own `grep` command that searched the earlier excerpts for `sk-`, `api_key`, `token=` and `Authorization`. The 2 redactions changed that grep pattern's text (`token=…` became `token=[REDACTED]`). No credential was found.
- **Fix:** none made. The excerpt keeps the redacted command, and its hit list says what happened. I'm reporting it so nobody reads it as a leaked key.

## F. Session 12 (2026-12-10)

### F1. Session 12: the film's opening said "Hallo" instead of "Hello"
- **Symptom:** the opening card read "Hallo, Liam" and the voice said "Hallo." in B00 of the final film (`claude-liam-jelly-hop-a9.mp4`, SHA-256 `08eec095…5a7c`).
- **Revealed by:** Kiran's final viewing of the film.
- **Fix:** I changed the greeting string in `youtube/claude-liam-jelly-hop-a9/tools/make_reel.py` (lines 124, 131, 135, 556) and SCRIPT.md to "Hello". Only B00 was regenerated (card, Kokoro voice, timing), and the film was re-rendered (new SHA-256 `c698b365…6873`). Whisper now hears "Hello, this is Liam". The old file is kept as `claude-liam-jelly-hop-a9.SUPERSEDED-hallo.mp4`. Source: `youtube/claude-liam-jelly-hop-a9/CAPTURE.md`, "Session 12: greeting fix".

## Considered, not included (no failure recorded)
- **R1 "within 1 tick":** session 03 chose to assert each position crossing on the crossing tick itself, because "within 1 tick" would let a one-tick-late fork pass (`sessions/a9/03-build-resume.jsonl:838`). That was a design decision made before running; no run failed because of it.
- **Meaning of the cooldown count:** session 03 defined the Idle entry tick as cooldown tick 0, with `cooldown_left()` reading 47 on entry (`sessions/a9/03-build-resume.jsonl:838`). That was a definition, not a failure. The teach projects count Idle ticks instead (`b.ticks >= b.cooldown`, so the jelly is ignored on Idle ticks 0–47), and their checks assert the same tick, Idle tick 48, as R5.

## Tryout entries
PENDING. A learner tryout has since happened (participant AN, 2026-12-10; sessions/a9/A9-TRYOUT-AN.md); its findings are T1 and T2 below.


## Tryout findings (participant AN, 2026-12-10, Exercise 1; details in sessions/a9/A9-TRYOUT-AN.md)

**T1: Is exactly 220 px inside detection?**
- Symptom: the learner asked "Does exactly 220 pixels count as inside detection?"
- Observation: one hint pointed to the `<=` in the Idle to Track rule; the learner then said `<=` includes 220.
- Fix: none needed in the rules; the check's message already says "(<=, not <)".

**T2: First-tick aim and `enter()` resets**
- Symptom: the learner had to think twice about counting the first aim tick, because entering Track resets aim, and asked whether aim should read 0 on entering Telegraph.
- Observation: debrief answer 3 ("A small example showing the state and counter before and after that tick would make it easier to follow.").
- Fix: TUTORIAL.md Exercise 1 now has a worked example of the substeps inside one tick, and of aim reading 0 after Telegraph starts. The rules and checks are unchanged.

- Note on F1 (Kiran, 2026-12-10): "Hallo" was the course show-tell skill's example world-language greeting, not a code error; Kiran chose an English greeting and approved the re-render.
