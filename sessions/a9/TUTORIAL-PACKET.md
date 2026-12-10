# A9 tutorial packet: facts for teach/TUTORIAL.md

Compiled by Claude Code, session 06, 2026-12-09. **Facts only, not tutorial prose.** Kiran writes teach/TUTORIAL.md from this. Every item comes from a file or log in the repository, with its `file:line`. Where something is my reading rather than a quoted fact, it says "(my reading)". Paths under `teach/<p>/` are the same in `teach/starter/` and `teach/solution/` unless marked otherwise.

Sections:
1. Opening the projects
2. Per exercise (ex1, ex2, ex3)
3. Clock conventions
4. Check commands
5. Expected outputs (quoted from real logs)
6. The Ex2/Ex3 scaffolding
7. The state display in the teaching scenes
8. Extension challenge options (one verified)
9. Level 2 entry routes in the game
10. Wording mismatches Kiran may want to know about

---

## 1. Opening the projects

- **Engine:** Godot 4.7.2 (`godot --version` on this machine prints `4.7.2.stable.official.ed1daf0bf`; every teach log starts with `Godot Engine v4.7.2.stable.official.ed1daf0bf`, e.g. `logs/starter_check_detection_60fps.log:1`).
- **Two standalone projects**, each with its own `project.godot`:
  - `teach/starter/project.godot`, name `"Jelly Hop AI Exercises (starter)"` (`teach/starter/project.godot:8`);
  - `teach/solution/project.godot`, name `"Jelly Hop AI Exercises (solution)"` (`teach/solution/project.godot:8`). The name is the only line that differs (`diff`, this session).
- **Settings in both** (`teach/starter/project.godot`):
  - main scene `res://ex1_detect/ex1_detect.tscn` (`:9`), so F5 (Run Project) opens Exercise 1;
  - features `"4.7", "GL Compatibility"` (`:10`); renderer `gl_compatibility` (`:24–25`);
  - viewport 1280 × 720, stretch `canvas_items` (`:14–16`);
  - `common/physics_ticks_per_second=60` (`:20`).
- **Import step** (the `.godot/` cache is not in git: `.gitignore` has `.godot/`). From the repository root, once per fresh clone, for each project:
  ```sh
  godot --headless --path teach/starter --import
  godot --headless --path teach/solution --import
  ```
  Source: CLAUDE.md, "Teaching projects" block; README.md:365. This session ran it on two fresh copies under `/tmp/a9s06/` before their checks (section 8).
- **In the editor:** Project Manager → Import → choose `teach/starter/project.godot` (or the solution's). This step is the Godot editor's own UI, not a repository file; README.md:359 says "Open `teach/starter/project.godot` (or `teach/solution/project.godot`) in the editor."
- **Running one exercise scene:** open its `.tscn` and press F6 (Run Current Scene) (README.md:361). Controls in every scene: A / D or the arrow keys move the jelly; R restarts the scene (`teach/<p>/common/jelly.gd:3`, `:13–15`, `:31–33`; each scene's Help label, e.g. `ex1_detect/ex1_detect.tscn:20–23`).
- **Scene layout, identical in all three scenes:** the fork at (640, 500), the jelly at (295, 500), so the jelly starts with dx = 345 (`ex1_detect.tscn:26`, `:31`; same lines in `ex2_commit.tscn` and `ex3_recover.tscn`). The floor starts at y = 500 (`:9`).

## 2. Per exercise

### Shared pieces (provided, "you don't edit this file")

- `common/brain.gd`: the fork's memory (`:2`).
- `common/fork_base.gd`: the update loop (SENSE → DECIDE → ACT) and the drawing (`:2–7`).
- `common/jelly.gd`: the greybox jelly; it moves exactly 5 px per physics tick while a key is held (`:3–6`, `:29`); `HALF_WIDTH` 26 and `HEIGHT` 44 (`:7–8`); clamped to x 40…1240 (`:9–10`).

### `Brain` fields and states (`teach/<p>/common/brain.gd`)

| Name | Line | Meaning (from the file's own comments) |
|---|---|---|
| `IDLE, TRACK, TELEGRAPH, STAB, RETRACT` | `:5` | the five states; `NAMES` (`:6`) holds their display strings |
| `state` | `:8` | the current state, starts `IDLE` |
| `ticks` | `:9–11` | "Ticks in the current state: 0 on the tick the state is entered. The fork adds 1 at the start of every physics tick, before it calls the decision code, so on the k-th tick of a state `ticks` reads k." |
| `aim` | `:12–13` | "Consecutive ticks with the jelly in the strike band, while tracking (Exercise 1)." |
| `cooldown` | `:14–15` | "How many Idle ticks to ignore the jelly for after an attack (Exercise 3)." |
| `enter(new_state)` | `:17–22` | sets `state`, and resets `ticks`, `aim` **and** `cooldown` to 0. "set any of them after calling this if you need to." |

### Exercise 1: Detect the jelly → Objective 1 (CHANGE-BRIEF.md §3, item 1; §5)

- **Scene:** `res://ex1_detect/ex1_detect.tscn` (also the main scene).
- **Learner file:** `teach/<p>/ex1_detect/ex1_your_code.gd`.
- **Function to fill in** (`teach/starter/ex1_detect/ex1_your_code.gd:23–26`), stub as it is now:
  ```gdscript
  @warning_ignore("unused_parameter")
  static func detect(b: Brain, dx: float) -> void:
  	# TODO (Exercise 1): write the detection rules above. Until you do, the fork stays in Idle and b.aim stays 0.
  	pass
  ```
- **Constants given** (`:19–21`): `DETECT_PX := 220.0`, `STRIKE_PX := 125.0`, `AIM_TICKS := 6`.
- **The rules as the header states them** (`:10–15`): Idle → Track on the first tick `dx <= DETECT_PX`; Track → Idle on the first tick `dx > DETECT_PX`; in Track, count consecutive ticks with `dx <= STRIKE_PX`, and leaving the strike band resets the count; the Idle → Track tick already counts as 1 if the jelly is in the strike band on that tick; Track → Telegraph on the 6th consecutive strike-band tick.
- **Brain fields used:** `b.state`, `b.aim`, `b.enter(s)` (header `:7–9`).
- **When it's called:** once per physics tick while the fork is in IDLE or TRACK, after the jelly has moved in that tick (`ex1_your_code.gd:5–6`; `ex1_fork.gd:8–10`).
- **What the scene provides:** the jelly and its controls, the update loop, the drawing and state display (section 7). Telegraph is where this exercise ends: the fork then stays in Telegraph (`ex1_fork.gd:3–4`).

### Exercise 2: Commit the attack → Objective 2 (§3 item 2; §5)

- **Scene:** `res://ex2_commit/ex2_commit.tscn`.
- **Learner file:** `teach/<p>/ex2_commit/ex2_your_code.gd`.
- **Function to fill in** (`teach/starter/ex2_commit/ex2_your_code.gd:19–22`):
  ```gdscript
  @warning_ignore("unused_parameter")
  static func step_telegraph(b: Brain, dx: float) -> void:
  	# TODO (Exercise 2): finish the countdown and switch to Stab. Until you do, the fork stays in Telegraph.
  	pass
  ```
- **Constants given** (`:16–17`): `DETECT_PX := 220.0`, `TELEGRAPH_TICKS := 72`.
- **The rule** (`:11–12`): "the Telegraph lasts exactly TELEGRAPH_TICKS (72) physics ticks, ticks 0 to 71, and the Stab starts on tick 72, whatever the jelly does: it may stay, leave, or come back. The warning is a promise."
- **Brain fields used:** `b.ticks`, `b.enter(s)`; `dx` is passed in (`:7–10`).
- **When it's called:** once per physics tick while in TELEGRAPH, "not on the tick the Telegraph starts" (`:5–6`; `ex2_fork.gd:38–39`).
- **What the scene provides:** a scripted rig that reaches Telegraph (section 6). Stab is where this exercise ends: the fork then stays down (`ex2_fork.gd:14–15`).

### Exercise 3: Recover before attacking again → Objective 3 (§3 item 3; §5)

- **Scene:** `res://ex3_recover/ex3_recover.tscn`.
- **Learner file:** `teach/<p>/ex3_recover/ex3_your_code.gd`.
- **Four functions to fill in** (`teach/starter/ex3_recover/ex3_your_code.gd:26–44`):
  ```gdscript
  @warning_ignore("unused_parameter")
  static func step_stab(b: Brain) -> void:
  	# TODO (Exercise 3): switch to Retract after 7 + 18 Stab ticks. Until you do, the fork stays in Stab.
  	pass

  @warning_ignore("unused_parameter")
  static func stab_part(b: Brain) -> String:
  	# TODO (Exercise 3): return "DOWN" for the first 7 Stab ticks, then "HOLD".
  	return "STAB"

  @warning_ignore("unused_parameter")
  static func step_retract(b: Brain) -> void:
  	# TODO (Exercise 3): switch to Idle after 17 Retract ticks, and start the 48-tick cooldown.
  	pass

  @warning_ignore("unused_parameter")
  static func cooldown_over(b: Brain) -> bool:
  	# TODO (Exercise 3): return false while the cooldown is running. Until you do, there is no cooldown.
  	return true
  ```
- **Constants given** (`:21–24`): `DOWN_TICKS := 7`, `HOLD_TICKS := 18`, `UP_TICKS := 17`, `COOLDOWN_TICKS := 48`.
- **When each is called** (`:5–9`): `step_stab` while in STAB (not on its start tick); `stab_part` during STAB, for the display; `step_retract` while in RETRACT (not on its start tick); `cooldown_over` on each IDLE tick (not on the tick Idle starts), and "detection runs only if it returns true". Wiring: `ex3_fork.gd:34–48`, `:50–53`.
- **Brain fields used:** `b.ticks`, `b.cooldown`, `b.enter(s)`; "b.enter() resets it to 0" for `cooldown` (`:10–12`).
- **The rules** (`:13–17`): Stab is 7 ticks DOWN then 18 HOLD, 25 ticks, then Retract; Retract 17 ticks, then Idle; then Idle ticks 0 to 47 ignore the jelly even inside the strike band; on Idle tick 48 detection runs again.
- **What the scene provides:** a scripted rig that plays Track and Telegraph and starts the Stab (section 6), plus the drawing (tines going down and up, the shadow; `fork_base.gd:65–76`, `:88–96`).

### Objective 4

Objective 4 (use the debug view to explain a decision; distinguish what checks prove from what needs playtesting) is "All three exercises, followed by a learner explanation" (CHANGE-BRIEF.md §3 item 4). No check file covers it (CHANGE-BRIEF.md §8, last answer).

### The solution answers (for Kiran's reference, `teach/solution/`)

- Ex1: `teach/solution/ex1_detect/ex1_your_code.gd:23–38`.
- Ex2: `teach/solution/ex2_commit/ex2_your_code.gd:20–23` (`if b.ticks >= TELEGRAPH_TICKS: b.enter(Brain.STAB)`; comment "Committed: dx is deliberately not used").
- Ex3: `teach/solution/ex3_recover/ex3_your_code.gd:26–39` (`b.ticks >= DOWN_TICKS + HOLD_TICKS`; `"DOWN" if b.ticks < DOWN_TICKS else "HOLD"`; `b.ticks >= UP_TICKS` then `b.enter(Brain.IDLE)` and `b.cooldown = COOLDOWN_TICKS`; `return b.ticks >= b.cooldown`).

## 3. Clock conventions

- **When the counter increments:** `fork_base.gd:30–35`, every `_physics_process`: (1) `dx` is read (`:31`), (2) `brain.ticks += 1` (`:32`), (3) `decide(brain, dx)` (`:33`), (4) `describe` and redraw (`:34–35`). So the increment happens before the decision code, every physics tick.
- **What tick 0 means:** `enter()` sets `ticks = 0` (`brain.gd:20`). The tick on which a state is entered is that state's tick 0; the next tick reads 1. The checks' sampler runs at physics priority 1000, after the fork at 10 (`check_base.gd:7–9`, `:33`; `fork_base.gd:27`), so on the entry tick the sampler records the new state with `ticks` 0. Example: `TRACE tick 55: dx=120 TELEGRAPH aim=0 cooldown=0 (ticks in state 0)` (`logs/starter_check_telegraph_60fps.log:7`).
- **Order inside one tick:** the jelly (priority 0) moves first, then the fork (priority 10) senses it (`jelly.gd:27`; `fork_base.gd:27`). So the fork sees this tick's position, not last tick's.
- **Why `>=` against 6, 72, 25, 17 and 48** (my reading of the code, consistent with every PASS line in section 5):
  - A state entered on tick 0 that must last N ticks occupies ticks 0 … N−1. On tick N, `ticks` first reads N, so `ticks >= N` switches on exactly that tick. Telegraph: ticks 0–71, Stab on 72 (`ex2_your_code.gd:11`). Stab: ticks 0–24 (7 + 18 = 25), Retract on 25. Retract: 0–16, Idle on 17. Idle after an attack: 0–47 ignore the jelly, detection on 48.
  - For the aim count, `aim` reads 1 on the first strike-band tick, so `aim >= 6` is true on the 6th consecutive tick (`teach/solution/ex1_detect/ex1_your_code.gd:37`).
  - Because the counter goes up by exactly 1 per tick and the code runs every tick, `>=` and `==` switch on the same tick here. `>=` still switches if the count is ever past N. `>` would be one tick late, and comparing against N−1 one tick early (the off-by-one in CHANGE-BRIEF.md §6, "Entering or leaving a state one tick early").
  - `stab_part` uses `<`: `ticks < 7` is DOWN on Stab ticks 0–6, HOLD on 7–24 (`teach/solution/ex3_recover/ex3_your_code.gd:31`; check expectation at `check_recovery.gd:9`, `:36`).
- **How the cooldown ignores the jelly on Idle ticks 0–47:**
  - Idle tick 0 is the tick `step_retract` calls `b.enter(Brain.IDLE)` and sets `b.cooldown = 48`. That tick's decision ran in the RETRACT branch, so `cooldown_over` is not called on it (`ex3_your_code.gd:9`; `ex3_fork.gd:47–48`).
  - On Idle ticks 1–47, `cooldown_over` returns `b.ticks >= b.cooldown` = false, so the rig's detection doesn't run (`ex3_fork.gd:35`).
  - On Idle tick 48 it returns true; the jelly is standing in the strike band, so the rig enters Track on Idle tick 48 and Telegraph 5 ticks later, I+53 (`check_recovery.gd:9–11`; PASS line `logs/solution_check_recovery_60fps.log:19`).
  - `b.cooldown` holds the length (48), not a countdown; it stays 48 on screen through the cooldown.
- **Physics ticks at 60 per second, never frames or `delta`:**
  - `project.godot:20` sets 60; every check first asserts `Engine.physics_ticks_per_second == 60` (`check_base.gd:36–38`).
  - `fork_base._physics_process(_delta)` ignores `delta` (`:30`); the jelly moves a fixed 5 px per tick, not per second (`jelly.gd:6`, `:29`).
  - The checks count `Engine.get_physics_frames()` (`check_base.gd:60–61`) and wait with `await physics_frame` (`:63–65`).
  - Every check is run at `--fixed-fps 60` (section 4), so one rendered frame is one physics tick there; the rule itself is in ticks.

## 4. The check commands (from the repository root)

The wrapper takes the project from `GODOT_PROJECT` (`scripts/run-test.sh:5`) and writes `logs/<project folder name>_<check>_<rate>.log` (`:12`).

```sh
# once per fresh clone
godot --headless --path teach/starter --import
godot --headless --path teach/solution --import

# starter: each must FAIL on an assertion (exit 1)
GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_detection.gd 60   # Exercise 1 -> logs/starter_check_detection_60fps.log
GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_telegraph.gd 60   # Exercise 2 -> logs/starter_check_telegraph_60fps.log
GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_recovery.gd 60    # Exercise 3 -> logs/starter_check_recovery_60fps.log

# solution: each must PASS (exit 0)
GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_detection.gd 60  # -> logs/solution_check_detection_60fps.log
GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_telegraph.gd 60  # -> logs/solution_check_telegraph_60fps.log
GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_recovery.gd 60   # -> logs/solution_check_recovery_60fps.log
```

Sources: CLAUDE.md, "Teaching projects" block; the header of each check (`check_detection.gd:4–6`, `check_telegraph.gd:4–6`, `check_recovery.gd:4–6`); the learner files' last header line (`ex1_your_code.gd:16`, `ex2_your_code.gd:13`, `ex3_your_code.gd:18`, written as `GODOT_PROJECT=teach/<project>`).

- Each check prints one PASS or FAIL line per assertion, a `  MESSAGE:` line after each FAIL, a summary line and `RESULT: PASS` or `RESULT: FAIL`, and exits 1 on any failure (`check_base.gd:10–11`, `:41–42`, `:47`, `:52–58`).
- The wrapper also exits 1 if the log contains `SHADER ERROR`, `SCRIPT ERROR` or `Failed loading resource` (`scripts/run-test.sh:15`).
- `TRACE` lines print whenever what the fork shows changes (`check_base.gd:100–103`); they are not assertions.

## 5. Expected outputs (quoted from the real logs)

The logs below are the session 06 reruns (Part 2 of this session; same PASS/FAIL lines and counts as session 05). Line numbers are of these logs.

### Exercise 1, `check_detection.gd`

**Starter** (`logs/starter_check_detection_60fps.log`), exit 1:
```
PASS physics-ticks-per-second-is-60: Engine.physics_ticks_per_second = 60
PASS route-ran-as-planned: dx on s+25 220, s+28 225, s+41 220, s+60 125, s+65 130, s+70 125, s+75 130, s+85 125
PASS idle-while-farther-than-220: ticks s..s+24 (dx 345 down to 225): IDLE
FAIL track-on-first-tick-within-220: tick s+25, dx 220: IDLE
  MESSAGE: The fork did not start tracking on the first tick the jelly was within 220 px (dx = 220). Switch Idle -> Track when dx <= 220 (<=, not <).
FAIL idle-on-first-tick-beyond-220: tick s+27, dx 220: IDLE; tick s+28, dx 225: IDLE
  MESSAGE: The fork did not go back to Idle on the first tick the jelly was farther than 220 px (dx = 225). Switch Track -> Idle when dx > 220.
FAIL aim-counts-consecutive-strike-band-ticks: visit 1 (dx 125 on ticks s+60..s+64): aim [0, 0, 0, 0, 0], states IDLE
  MESSAGE: aim did not count the consecutive ticks with dx <= 125 (expected 1, 2, 3, 4, 5). Add 1 on each tick the jelly is in the strike band (<=, not <).
PASS no-telegraph-after-interrupted-contact: first Telegraph tick: none; visits of 5 band ticks on s+60..64 and s+70..74, each followed by a step out; aim on s+65 (out): 0
FAIL telegraph-on-6th-consecutive-strike-band-tick: visit 3 starts on s+80 and stays; first Telegraph tick none (expected s+85)
  MESSAGE: The fork never started Telegraph. Switch Track -> Telegraph on the 6th consecutive tick with dx <= 125.
CHECK DETECTION (Exercise 1): 8 checks, 4 passed, 4 failed
RESULT: FAIL
```
First failure message: "The fork did not start tracking on the first tick the jelly was within 220 px (dx = 220). Switch Idle -> Track when dx <= 220 (<=, not <)."

**Solution** (`logs/solution_check_detection_60fps.log`), exit 0: `CHECK DETECTION (Exercise 1): 8 checks, 8 passed, 0 failed` then `RESULT: PASS`.

**The route** the check drives (`check_detection.gd:7–13`): s+25 dx 220 (Track expected), s+28 dx 225 (Idle expected), s+41 dx 220 (Track), two 5-tick visits to dx 125 on s+60..64 and s+70..74, each followed by one step out to dx 130, then visit 3 from s+80; Telegraph expected on s+85.

### Exercise 2, `check_telegraph.gd`

**Starter** (`logs/starter_check_telegraph_60fps.log`), exit 1:
```
PASS physics-ticks-per-second-is-60: Engine.physics_ticks_per_second = 60
PASS A-provided-detection-starts-telegraph: first Telegraph tick s+49
FAIL A-stays-stab-on-telegraph-tick-72: Telegraph on T = s+49 for 171 consecutive ticks; first Stab tick none (expected T+72)
  MESSAGE: Stab never started. Count the Telegraph ticks and switch to Stab when 72 have passed (Telegraph ticks 0 to 71, Stab on tick 72).
PASS B-provided-detection-starts-telegraph: first Telegraph tick s+49
PASS B-route-left-and-returned: Telegraph ticks with the jelly outside 220 px: 9; dx on T+72: 120
FAIL B-leaves-and-returns-stab-still-on-telegraph-tick-72: Telegraph on T = s+49 for 171 consecutive ticks; first Stab tick none (expected T+72)
  MESSAGE: Stab never started. Count the Telegraph ticks and switch to Stab when 72 have passed (Telegraph ticks 0 to 71, Stab on tick 72).
CHECK TELEGRAPH (Exercise 2): 6 checks, 4 passed, 2 failed
RESULT: FAIL
```
First failure message: "Stab never started. Count the Telegraph ticks and switch to Stab when 72 have passed (Telegraph ticks 0 to 71, Stab on tick 72)."

**Solution** (`logs/solution_check_telegraph_60fps.log`), exit 0: `CHECK TELEGRAPH (Exercise 2): 6 checks, 6 passed, 0 failed`, `RESULT: PASS`.

**The routes** (`check_telegraph.gd:7–10`): run A, the jelly walks to dx 120 and stays; run B, the same until Telegraph tick T, then from T+21 it walks out to dx 245 (outside 220 from T+41) and back to dx 120 by T+70. In both, Telegraph on T..T+71 and Stab on T+72.

### Exercise 3, `check_recovery.gd`

**Starter** (`logs/starter_check_recovery_60fps.log`), exit 1:
```
PASS physics-ticks-per-second-is-60: Engine.physics_ticks_per_second = 60
PASS provided-detection-and-telegraph-reach-stab: Telegraph from s+49, Stab from s+121 (expected Telegraph + 72)
FAIL stab-7-ticks-down-then-18-ticks-hold: Stab ticks S..S+24 show STAB x25 (expected DOWN x7, HOLD x18)
  MESSAGE: The Stab must show 7 ticks going down (DOWN), then 18 ticks held down (HOLD). stab_part() decides which, from the ticks in Stab.
FAIL stab-lasts-25-ticks-then-retract: Stab for 129 ticks from S = s+121; then -
  MESSAGE: The fork never left Stab. After 25 Stab ticks (7 down + 18 hold), switch to Retract.
FAIL retract-lasts-17-ticks-then-idle: Retract for 0 ticks from none; then -
  MESSAGE: The fork never reached Retract, so the Retract could not be checked.
FAIL cooldown-idle-48-ticks-ignoring-the-jelly: Idle from I = none for 0 ticks, then -, with the jelly in the strike band (dx <= 125) on Idle ticks 0..47: true
  MESSAGE: The fork never went back to Idle after the attack, so the cooldown could not be checked.
FAIL reacts-again-on-idle-tick-48: Idle tick 48 (-): -; next Telegraph - (expected I+53)
  MESSAGE: The fork never went back to Idle after the attack, so the end of the cooldown could not be checked.
CHECK RECOVERY (Exercise 3): 7 checks, 2 passed, 5 failed
RESULT: FAIL
```
First failure message: "The Stab must show 7 ticks going down (DOWN), then 18 ticks held down (HOLD). stab_part() decides which, from the ticks in Stab."

**Solution** (`logs/solution_check_recovery_60fps.log`), exit 0: `CHECK RECOVERY (Exercise 3): 7 checks, 7 passed, 0 failed`, `RESULT: PASS`.

**Expected timeline** (`check_recovery.gd:7–11`): from Stab start S, DOWN S..S+6, HOLD S+7..S+24, Retract S+25..S+41, Idle I = S+42 for 48 ticks, Track on I+48, Telegraph on I+53.

### The three typical wrong answers (CHANGE-BRIEF.md Revision 2 evidence)

Each is the solution project with one typical mistake (teach/DEBUGGING.md C1–C3), rebuilt in session 05 under `/tmp/a9s05/a9-wrong-exN`. Logs are as committed after session 05; this session did not rerun them.

- **Ex1, the count builds up across separate visits** (no `else: b.aim = 0` in Track). `logs/a9-wrong-ex1_check_detection_60fps.log:20–25`, exit 1, 6 passed / 2 failed:
  ```
  FAIL no-telegraph-after-interrupted-contact: first Telegraph tick: s+70; visits of 5 band ticks on s+60..64 and s+70..74, each followed by a step out; aim on s+65 (out): 5
    MESSAGE: Telegraph started after interrupted contact. Reset the counter when the jelly leaves the strike band.
  FAIL telegraph-on-6th-consecutive-strike-band-tick: visit 3 starts on s+80 and stays; first Telegraph tick s+70 (expected s+85)
    MESSAGE: Telegraph started on tick s+70, before the jelly had 6 consecutive ticks in the strike band (expected s+85).
  ```
- **Ex2, the countdown is cancelled when the jelly leaves** (`if dx > DETECT_PX: b.enter(Brain.IDLE); return` at the top of `step_telegraph`). `logs/a9-wrong-ex2_check_telegraph_60fps.log:23–26`, exit 1, 5 passed / 1 failed (run A passes):
  ```
  FAIL B-leaves-and-returns-stab-still-on-telegraph-tick-72: Telegraph on T = s+49 for 41 consecutive ticks; first Stab tick T+146 (expected T+72)
    MESSAGE: Leaving range changed the attack time. Finish the committed countdown independently of detection.
  ```
- **Ex3, the fork reacts before its cooldown** (`step_retract` enters Idle but never sets `b.cooldown`). `logs/a9-wrong-ex3_check_recovery_60fps.log:20–25`, exit 1, 5 passed / 2 failed:
  ```
  FAIL cooldown-idle-48-ticks-ignoring-the-jelly: Idle from I = S+42 for 1 ticks, then TRACK, with the jelly in the strike band (dx <= 125) on Idle ticks 0..47: true
    MESSAGE: The fork reacted before its 48-tick cooldown finished. Keep it Idle until the cooldown expires.
  FAIL reacts-again-on-idle-tick-48: Idle tick 48 (S+90): TELEGRAPH; next Telegraph I+6 (expected I+53)
    MESSAGE: The fork reacted on Idle tick 1; it must react again on Idle tick 48, not before.
  ```
- These three messages match CHANGE-BRIEF.md §5 word for word. An untouched stub makes none of these mistakes, so it fails earlier assertions with their own messages (Revision 2, first paragraph).

## 6. The Ex2/Ex3 scaffolding (scripted rigs)

- **What the Ex2 rig does** (`ex2_commit/ex2_fork.gd:22–39`):
  - a fork-local `clock`, +1 every decision (`:25`, `:29`);
  - in IDLE: on the first tick with `dx <= RIG_BAND_PX` (125), enter TRACK and schedule the Telegraph for `clock + RIG_TRACK_TICKS` (5) (`:31–34`);
  - in TRACK: on exactly that clock tick, enter TELEGRAPH (`:35–37`), whatever the jelly does;
  - in TELEGRAPH: call the learner's `step_telegraph` (`:38–39`).
- **What the Ex3 rig does** (`ex3_recover/ex3_fork.gd:23–48`): the same, except that IDLE first asks the learner's `cooldown_over(b)` (`:35`), and on entering Track it also schedules the Stab for `telegraph_on + RIG_TELEGRAPH_TICKS` (72) (`:38`); in TELEGRAPH it enters STAB on exactly that clock tick (`:42–44`); STAB and RETRACT call the learner's code (`:45–48`); `describe` asks `stab_part` during STAB (`:50–53`).
- **Why Track starts at the strike band:** the rig enters Track only when `dx <= 125` (`ex2_fork.gd:32`, `ex3_fork.gd:35`); it has no 220 px band. On the check route, Ex1's solution enters Track at dx 220 (`TRACE tick 31: dx=220 TRACK`, `logs/solution_check_detection_60fps.log:6`); the Ex2 rig enters Track at dx 125 (`TRACE tick 50: dx=125 TRACK`, `logs/starter_check_telegraph_60fps.log:6`).
- **Why the aim display stays 0 there:** the rig never writes `b.aim`, and `enter()` resets it to 0 (`brain.gd:21`). The display reads `aim 0/6` through Track (`logs/starter_check_telegraph_60fps.log:6–7`: `aim=0` on both lines).
- **Why the Telegraph still starts on the same tick:** Track tick + 5 = the 6th tick in the strike band, the same tick the Ex1 rule gives when the Idle → Track tick is already in the band (Revision 1, "The 6-tick aim count includes the Idle → Track tick"). In the logs: Track tick 50, Telegraph tick 55 (`logs/starter_check_telegraph_60fps.log:6–7`); first Telegraph `s+49` in every Ex2 and Ex3 run, the same as in session 04 (section 5).
- **Why the rig doesn't reveal Exercise 1's answer:**
  - It has no detection band, never goes Track → Idle, and has no consecutive counter or reset (`ex2_fork.gd:17–19`).
  - Control: the Ex2 rig's logic pasted into the Ex1 stub fails `check_detection` 3 passed / 5 failed (`logs/a9-rigcopy-ex1_check_detection_60fps.log:20`), including `FAIL no-telegraph-after-interrupted-contact: first Telegraph tick: s+65` (`:16`).
  - The Ex3 rig starts the Stab from a schedule on its own `clock` (`clock == stab_on`), not from `b.ticks` in Telegraph, so it isn't Exercise 2's `b.ticks >= 72` line (`ex3_fork.gd:42–44`).
- **Labelling** (session 06, Part 2): a "SCRIPTED SCAFFOLDING - not part of the technique" header at the top of `ex2_fork.gd` and `ex3_fork.gd` in both projects, giving both reasons above. Also a small yellow `scripted setup` line drawn under the state display while the rig is in control: Ex2 in IDLE and TRACK, Ex3 in TRACK and TELEGRAPH (the `_draw()` override at the end of each file). Ex1 is unchanged. Seen in a rendered frame of the Ex2 scene (`IDLE   tick 30` / `dx 345   aim 0/6   cooldown 0` / `scripted setup`; frame kept outside the repository, `/tmp/a9s06/ex2tag00000029.png`). Kiran's decision 1 (2026-12-09): the rigs are approved.

## 7. The state display in the teaching scenes

- **Always on.** The teaching scenes have no F3 toggle and no separate debug view; the fork draws its bands and state every tick (`fork_base.gd:78–114`). (The game's F3 view is section 9.)
- **What's on screen** (`fork_base.gd:78–114`):
  - **blue band**, ±220 px from the fork's centre: detection (`:80`, `:82–83`);
  - **orange band**, ±125 px: strike (`:81`, `:84–85`);
  - the **plate**, 200 px wide (`:87`);
  - the **shadow**, growing through the Telegraph, from (k + 1) / 72 of full on Telegraph tick k, full during the Stab (`:88–96`);
  - the **fork**, four tines and a handle; reddish during the Telegraph (`:100`); lowered by the Stab and raised by the Retract (`_tip_y`, `:65–76`);
  - a **yellow line** from the fork to the jelly while in Track (`:106–108`);
  - **line 1:** `<part>   tick <ticks>`, where `<part>` is the state name, or DOWN / HOLD during the Stab in Ex3 (`:111`; `describe`, `:40–41`, `ex3_fork.gd:50–53`);
  - **line 2:** `dx <dx>   aim <aim>/6   cooldown <cooldown>` (`:112`);
  - each scene's **Help** text at the bottom: exercise name, controls, the learner file, the band colours (`ex1_detect.tscn:20–23`);
  - **Ex2 and Ex3 only:** a yellow `scripted setup` line under line 2 while the rig drives the state (section 6).
- **The jelly** shows a thin vertical line at its centre, "its centre: dx is measured from here" (`jelly.gd:40`).
- **How to read it** (facts from the code above):
  - `tick` is ticks in the current state; it starts at 0 when the state changes.
  - `aim` counts up 1, 2, … only while the jelly's centre line is inside the orange band during Track (Ex1); it shows 0 in Ex2 and Ex3 (section 6).
  - `cooldown` shows the length set after the Retract (48), not a countdown. Idle `tick` counts 0 → 48 against it. In Ex1 it is always 0. In the game's debug view, `cooldown` is a countdown instead (`ai_debug_view.gd:51`, `fork.cooldown_left()`; it reads 47 on Idle entry, teach/DEBUGGING.md "Considered, not included").
  - Before Exercise 3 is done, the Stab shows as `STAB` and the tines stop halfway (`fork_base.gd:72`).

## 8. Extension challenge options (optional; no new check required)

All three are optional and go beyond the exercises. None needs a new check file. Option A was tried in session 06; B and C were not.

**Chosen by Kiran (2026-12-09): Option A, with `LOST_TICKS = 120` and `REST_TICKS = 30`** (the values verified in `logs/a9-ext-lost120_check_detection_60fps.log`). The tutorial (Kiran's) and the film's Try beat T4 use exactly these values. Options B and C stay listed below as alternatives.

### Option A (chosen by Kiran): a "lost track" timeout, in `ex1_detect/ex1_your_code.gd`

- **Spec.** If the fork has been in Track for `LOST_TICKS` ticks without starting a Telegraph, it gives up: back to Idle, and it ignores the jelly for `REST_TICKS` Idle ticks before it can track again. Without the rest, a jelly still in the detection band would be re-tracked on the very next tick. Everything stays in the learner's own file. It uses only `b.ticks` (ticks in Track), `b.enter()` and `b.cooldown` (`brain.gd:14–22`), plus an Idle-branch guard `if b.ticks < b.cooldown: return`.
- **Verify by eye.** Ex1 scene (F6): stand inside the blue band but outside the orange one. The display should show `TRACK tick` counting to `LOST_TICKS`, then `IDLE tick 0 … cooldown <REST_TICKS>`, then TRACK again once `tick` reaches `REST_TICKS`.
- **Verify the existing rules still hold.** Rerun `check_detection.gd`. On the check's route, the longest Track lasts 44 ticks before its Telegraph (s+41 to s+85, `check_detection.gd:10–13`), so `LOST_TICKS` must be at least 45 for the check to still pass.
- **Tried this session** (fresh copies of teach/solution under `/tmp/a9s06/`, imported, run through the wrapper; this sketch is not in the repository's projects):
  - `LOST_TICKS = 120`, `REST_TICKS = 30`: exit 0, `CHECK DETECTION (Exercise 1): 8 checks, 8 passed, 0 failed` (`logs/a9-ext-lost120_check_detection_60fps.log:34`).
  - `LOST_TICKS = 40`: exit 1, 7 passed / 1 failed; the timeout fired on Track tick 40 (`TRACE tick 87: dx=125 IDLE aim=0 cooldown=30 (ticks in state 0)`, `logs/a9-ext-lost40_check_detection_60fps.log:22`) and `FAIL telegraph-on-6th-consecutive-strike-band-tick: ... first Telegraph tick none (expected s+85)` (`:29`).
  - Neither log has an error pattern.
- **Why I recommend it** (my reasoning): it extends the learner's own Exercise 1 file with the same tools (tick counting, `>=`, `enter()` resets), it's visible on the existing display, and the existing check doubles as a regression check with a threshold the learner can work out from the route.

### Option B (alternative, not chosen): no telegraph while the neighbour is striking (two forks)

- **Spec.** Add a second fork to a copy of the Ex1 scene, e.g. 260 px to the right. A fork in Track may not enter Telegraph while the other fork is in Stab or Retract; it keeps counting aim, and starts its Telegraph on the first tick the neighbour is not attacking. The learner edits a copy of `ex1_detect.tscn` (add a `Fork2` node with the same script) and a copy of `ex1_fork.gd`, because `detect(b, dx)` sees only its own fork's Brain. The neighbour's state is readable through its read-only `state_name()` (`fork_base.gd:45–46`).
- **Verify by eye:** each fork's own display (`<state>   tick`) side by side. The existing `check_detection.gd` loads only `Fork` and still applies to it (`check_base.gd:79`).
- **Not tried this session.** It also needs the Ex2 and Ex3 behaviour for the neighbour to ever be in Stab, so it fits after Exercise 3, in the solution project or a learner's finished copy.

### Option C (alternative, not chosen): a seeded random telegraph length

- **Spec.** In `ex2_commit/ex2_your_code.gd`, choose each Telegraph's length from a range (e.g. 60–84 ticks) with a `RandomNumberGenerator` given a fixed `seed`, so every run produces the same sequence of lengths.
- **Determinism note:** the brief's state machine "uses no randomness", and "if jitter is ever added, it will come from a seeded `RandomNumberGenerator` per fork" (CHANGE-BRIEF.md §8, third answer). A fixed seed keeps each run repeatable, but a learner can no longer read the warning's length off a fixed number. That trades away the "fixed, readable warning" of §1.
- **Verify by eye:** the display's `TELEGRAPH tick` reaches a different number before `STAB` on each attack. `check_telegraph.gd` will fail for any length other than 72, by design. That makes it a deliberate departure, not a regression check.
- **Not tried this session.** Open question: where the generator lives. `step_telegraph` is `static`, and the Brain has no spare field for the chosen length. I have not checked whether a `static var` in the learner file survives the scene reload on R.

## 9. Level 2 entry routes in the game (`godot/`)

- **Directly:** open `godot/` in Godot 4.7.2, open `res://game/level2.tscn` and press F6 (README.md:354). `level2.tscn` is a `Node2D` with `session.gd` and `level = 2` (`godot/game/level2.tscn:5–7`). From a terminal: `godot --path godot res://game/level2.tscn` (README.md:354).
- **From Level 1's win screen:** once the prompt is shown, L loads Level 2: `if level == 1 and event.physical_keycode == KEY_L: get_tree().change_scene_to_file(LEVEL2_SCENE)` (`godot/game/session.gd:436–438`; `LEVEL2_SCENE` at `:13`). N still mutes the music (`:76`, `:429–431`) and every other key replays (`:439`).
- **Not shown on screen, by design:** Level 1's win-screen text stays as at a8, because `test_slice.gd:794` asserts its exact lines (CHANGE-BRIEF.md Revision 1; README.md:355).
- **F3 debug view, Level 2 only:** `toggle_ai_debug` is added only when `level == 2` (`session.gd:77–78`), and F3 flips each debug view's visibility (`:423–427`). The view shows both bands, `<STATE> <ticks>` (plus "(held)" or "(hold after attack)"), `aim n/6   cooldown n`, and a line to the jelly with `dx` while in Track (`godot/features/fork/ai_debug_view.gd:39–54`).
- On Level 2's win screen every key replays Level 2 (README.md:382).

## 10. Wording mismatches Kiran may want to know about

These are facts about the files as they are now. The check files may not be edited (CLAUDE.md; this session's rules), so they are only reported.
- `check_telegraph.gd:7` says "the provided detection starts the Telegraph", and the check ids are `A-provided-detection-starts-telegraph` / `B-provided-detection-starts-telegraph` (`:27`, `:49`). `check_recovery.gd` has `provided-detection-and-telegraph-reach-stab` (`:28`). Since session 05, what starts the Telegraph is the scripted rig, not detection code.
- README.md:363 still says "Exercise 2 provides working detection; Exercise 3 provides detection and the Telegraph." That was true of session 04's `provided.gd`; it now means the scripted rig. I did not edit README.md this session.

**Session 07 update (2026-12-09 decision 2, Kiran):**
- **The check IDs stay unchanged, by decision.** `A-provided-detection-starts-telegraph`, `B-provided-detection-starts-telegraph` and `provided-detection-and-telegraph-reach-stab` keep their names; the check files are not edited. The scripted-scaffolding labels in the rig files explain what "provided" now means.
- README.md:363 was fixed in session 07: it now describes the Exercise 2 and 3 setup as the scripted scaffolding rig, with real detection in Exercise 1.
