# DEBUGGING — what actually went wrong while building the reactive fork and its exercises

Draft by Claude Code from session logs; Kiran's review: PENDING. Tryout entries: PENDING.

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

Each wrong answer is the teach/solution project with one typical mistake from CHANGE-BRIEF.md §5. Each was copied to `/tmp/a9-wrong-exN/` and checked through the wrapper with `GODOT_PROJECT=/tmp/a9-wrong-exN`.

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
- **Output** (`logs/a9-wrong-ex2_check_telegraph_60fps.log:38–39`), exit 1. Run A (the jelly stays) passes; run B fails:
  ```
  FAIL B-leaves-and-returns-stab-still-on-telegraph-tick-72: Telegraph on T = s+49 for 41 consecutive ticks; first Stab tick T+146 (expected T+72)
    MESSAGE: Leaving range changed the attack time. Finish the committed countdown independently of detection.
  ```
- **Fix:** the countdown reads only `b.ticks`, never `dx` (teach/solution).

### C3. Exercise 3: the fork reacts before its cooldown is over
- **Mistake:** `step_retract` enters Idle but never sets `b.cooldown`.
- **Output** (`logs/a9-wrong-ex3_check_recovery_60fps.log:29–32`), exit 1:
  ```
  FAIL cooldown-idle-48-ticks-ignoring-the-jelly: Idle from I = S+42 for 1 ticks, then TRACK, with the jelly in the strike band (dx <= 125) on Idle ticks 0..47: true
    MESSAGE: The fork reacted before its 48-tick cooldown finished. Keep it Idle until the cooldown expires.
  FAIL reacts-again-on-idle-tick-48: Idle tick 48 (S+90): TELEGRAPH; next Telegraph I+6 (expected I+53)
    MESSAGE: The fork reacted on Idle tick 1; it must react again on Idle tick 48, not before.
  ```
- **Fix:** `b.cooldown = COOLDOWN_TICKS` after `b.enter(Brain.IDLE)` (teach/solution).

## Considered, not included (no failure recorded)
- **R1 "within 1 tick":** session 03 chose to assert each position crossing on the crossing tick itself, because "within 1 tick" would let a one-tick-late fork pass (`sessions/a9/03-build-resume.jsonl:838`). That was a design decision made before running; no run failed because of it.
- **Meaning of the cooldown count:** session 03 defined the Idle entry tick as cooldown tick 0, with `cooldown_left()` reading 47 on entry (`sessions/a9/03-build-resume.jsonl:838`). That was a definition, not a failure. The teach projects count Idle ticks instead (`b.ticks >= b.cooldown`, so the jelly is ignored on Idle ticks 0–47), and their checks assert the same tick, Idle tick 48, as R5.

## Tryout entries
PENDING. No learner tryout has happened yet.
