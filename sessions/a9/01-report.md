I made no repository edits and ran no git commands that change anything. Every existing runnable suite passed at its pinned rates, and all counts match the last recorded ones. Five findings change the plan: the wrapper is the A7 version, not A9; `physics_ticks_per_second` isn't set in `project.godot`; N is already the music-mute key; R7(c) may not be reachable with real input on any normal layout; and the 100 px strike band leaves a safe standing spot on each plate's rim.

## Part A — Inspection

**1. Environment**
- `godot --version` printed `4.7.2.stable.official.ed1daf0bf`.
- The renderer is Compatibility: `renderer/rendering_method="gl_compatibility"` and `.mobile` the same (`godot/project.godot:32–33`).
- **`physics/common/physics_ticks_per_second` is absent.** `project.godot` has only the sections `[application]`, `[display]`, `[layer_names]` and `[rendering]` (lines 11–34). The running value is 60, which is Godot's default (`logs/cost_effects_60fps.log:6`: `COST physics ticks/s: 60`).
- `max_physics_steps_per_frame` is also absent, so Godot's default applies.

**2. `scripts/run-test.sh` is the A7 handout version, not A9**
- Contents: `scripts/run-test.sh:1–14`, last changed in `cb0e5e9`.
- Differences from the A9 version you describe:
  - **Project path:** it has no `GODOT_PROJECT`; the path is hard-coded as `--path godot` (line 11).
  - **Log name:** `logs/<test>_<rate>.log` (line 10), with no `<project>_` prefix.
  - **Error patterns:** it already fails a run on `SHADER ERROR|SCRIPT ERROR|Failed loading resource` (line 13). This part matches.
- `command -v timeout gtimeout` found both: `/opt/homebrew/bin/timeout` and `/opt/homebrew/bin/gtimeout`.
- There is no A9 copy of the wrapper anywhere in the repository. AGENTS.md says agents never edit it, so the A9 file has to come from you.

**3. The forks today**
- **Created:** `session.gd:125–133`. `Fork.new()` is placed at `(plate centre, plate_landing_y)`, added as a child of the session, then `setup(i, cycle)` is called.
- **Advanced:**
  - `_physics_process` calls `_advance_forks()` first, but only in PLAYING, SPLAT or REFORM (`session.gd:330–331`).
  - Each fork's `advance()` returns `"shadow"` or `"down"` (`fork.gd:146–164`). Only `"down"` matters to the session, for SFX-WARN (`session.gd:296–302`).
- **Splat:** `forks[checkpoint].hold_raised()` (`session.gd:273–275`; `fork.gd:166–175`).
- **Control returns:** `forks[checkpoint].restart_at_safe()` in `_begin_play` (`session.gd:241–243`; `fork.gd:177–183`).
- **Replay:** `reset_cycle()` on every fork (`session.gd:227–229`).
- **Physics priorities:**
  - player: 0 (none is set in `player.gd`);
  - session: 10 (`session.gd:40`);
  - effects driver: 20 (`effects_driver.gd:12`);
  - forks: no `_physics_process` of their own, so they run inside the session's tick at 10;
  - test samplers: 1000 (for example `test_fork_warning.gd:30`).
- **Same-tick order:** `_advance_forks()` runs before the session's own state changes in that tick. The splat is at line 372, the REFORM → PLAYING switch at line 359, and the checkpoint update at lines 373–378.
- **The jelly's position:**
  - It is `game.player.position`, on a `CharacterBody2D` that is a direct child of the session.
  - It is the **bottom-centre anchor**. The collider sits at `(0, -size.y/2)` (`player.gd:64–67`), and the sprite offset is `-JELLY_ANCHOR` (`player.gd:56–58`).
  - `position.x` is the jelly's horizontal centre. The session reads it the same way (`session.gd:197`, `:388`).
- **Side effects (read-only check):**
  - `phase()` (`fork.gd:136`), `harmless_in()` (`:139–144`), `is_warning()` (`:217–219`) and `warning()` (`:221–225`) only read `t`, `held` and constants, and assign nothing.
  - `phase_of`, `shadow_amount`, `tip_y` and `shadow_rect` also only read.
  - The functions that write state are `advance`, `hold_raised`, `restart_at_safe`, `reset_cycle` and `_apply`.

**4. How the level is built**
- `_build_level()` (`session.gd:87–154`) builds:
  - the room and table;
  - the floor and end walls, both from `T.level_width()`;
  - the plates, from `T.plate_lefts()`, which comes from `FIRST_PLATE_LEFT` and `PLATE_GAPS` (`slice_tuning.gd:29–30`, `:89–93`);
  - the forks, from `T.FORK_CYCLES[i]`;
  - the sauce, from `T.SAUCE_IN_GAP` and `T.PLATE_GAPS`;
  - the dome and goal, from `T.dome_left()` and `T.dome_width()`.
- **Checkpoints are not built.** One is set whenever the jelly lands on a plate (`session.gd:373–378`).
- **Other code that reads Level 1 layout:**
  - `camera_target_x` (197), the intro (211, 336) and the win slide (344) in `session.gd`;
  - `effects_driver.gd:15`, which places the glints at `T.dome_left()`. That file must not change.
- **What has to become a parameter:**
  - the plate gaps, the sauce gaps and the per-plate fork spec;
  - read in `session.gd` lines 111, 125–133 and 135–138, through a `level` value that defaults to 1.
- If Level 2's plates, gaps and dome gap add up to the same width as Level 1's, the dome and level width stay the same. Then `dome_left()`, `level_width()` and the effects driver need no change.

**5. Win screen and the N key**
- `_unhandled_input` (`session.gd:396–409`) handles keys in this order:
  1. M and N toggle mute and return, in **every** state (lines 399–402).
  2. In INTRO, any key skips the pan.
  3. In WON, any key plays again once the prompt is shown (405–407).
  4. Otherwise Esc pauses.
- **N is already bound to `mute_music`** (`session.gd:68`). Its a8 behaviour on the win screen is to mute music, not to play again.
- **Keys tests send on the win screen:**
  - Space: `test_slice.gd:405` (ignored before the prompt) and `:416` (replay).
  - Enter: `test_keyboard.gd:82`, `test_dome_glints_state.gd:146`.
  - Space, then D held, before the prompt: `test_dome_glints_state.gd:127–131`.
- **No test presses N on the win screen.** `test_keyboard.gd:89–92` presses N only in PLAYING, as the mute check.

**6. The input map**
- `project.godot` has no `[input]` section. Every action is added in code by `session.gd:66–76`: `move_left` (A, ←), `move_right` (D, →), `jump` (Space, ↑, W), `pause` (Esc), `mute_all` (M), `mute_music` (N).
- **F3 is not bound.** **N is bound** (`mute_music`).

**7. Tests**

| File | Kind | How it builds the game | Pinned rate(s) |
|---|---|---|---|
| test_game | suite | `Game.new()` + `start_session()` (`:30–33`) | 60 |
| test_slice | suite | `Game.new()`, test_mode (`:29–32`) | 60 |
| test_keyboard | suite | `Game.new()` (`:53`) | 60 |
| test_a3_assets | suite | showcase scene, no game | 60 |
| test_fork_warning | suite | `Game.new()` (`:152`) | 30, 60, 144 |
| test_materials | suite | resources only | 30, 60, 144 |
| test_land_puff_config / test_dome_glints_config | suite | effect `.tscn` only | 60 |
| test_land_puff_state / test_dome_glints_state | suite | `main.tscn` instantiated (`:125` / `:158`) | 60 |
| test_a7_pins / test_a7_visual_state / test_a7_edges | suite | `Game.new()` | 30, 60, 144 |
| test_a7_scoot_readback / test_a7_land_readback | suite | `player_visuals.tscn` only | 60 |
| test_a7_visual_structure | suite | `Game.new()` (`:83`) | 60 |
| cost_effects, check_lifecycle_peak | supplemental | `main.tscn` | 60 (cost with a 300 s timeout) |
| probe_a7_entry_order | supplemental probe | own `player_visuals.tscn`, no game | 30, 60, 144 |
| route_driver.gd | helper (RefCounted) | used by test_game and test_dome_glints_state | – |
| trace_audio, capture_slice, capture_poses | trace and capture tools (captures need a window) | `Game.new()` | not counted |
| probe_headless, calibrate_normal_check, normal_map_check | probes and handout tools | – | not counted |

- **Callers of `harmless_in()`:**
  - `tests/route_driver.gd:44`
  - `tests/trace_audio.gd:46`
  - `tests/test_land_puff_state.gd:105`
- All three build Level 1 (`Game.new()` or `main.tscn`), so after the change they would see only CYCLE forks and the unchanged code path.

**8. Cost script**
- `godot/tests/cost_effects.gd` matches the "60 warm-up / 300 timed frames, empty-scene control" part: `WARMUP_FRAMES 60`, `MEASURE_FRAMES 300` and an `empty` case (`:35–38`).
- It does **not** match "three repeats in three fresh processes". It runs 5 rounds with the case order rotated, all in **one** process (`:35`, `:62–65`).
- How to reuse it:
  - Copy its frame loop and spread comparison into a new script.
  - Run that script three times, one fresh wrapper call each.
  - Each run writes its own timestamped JSON. This matters because the wrapper overwrites `logs/<name>_60fps.log` on every run.

## Part B — Baseline

Every command was `./scripts/run-test.sh <test>.gd <rate>`, plus `300` as the timeout for cost_effects. The runs went through a helper script I kept in `/tmp`, outside the repository.

| Test @ rate | Exit | Summary line (log:line) | Last recorded (TEST-REPORT / CLAUDE.md) | Diff |
|---|---|---|---|---|
| test_game @60 | 0 | WALKER TESTS: 25 checks / 0 failures (`logs/test_game_60fps.log:28`) | 25/0 | – |
| test_slice @60 | 0 | SLICE TESTS: 61 / 0 (`:64`) | 61/0 | – |
| test_keyboard @60 | 0 | KEYBOARD TESTS: 12 / 0 (`:15`) | 12/0 | – |
| test_a3_assets @60 | 0 | A3 ASSET CHECKS: 36 / 0 (`:45`) | 36/0 | – |
| test_fork_warning @30/60/144 | 0/0/0 | FORK WARNING TESTS: 29 / 0 each (`:33`) | 29/0 | – |
| test_materials @30/60/144 | 0/0/0 | MATERIAL CHECKS: 108 / 0 each (`:146`) | 108/0 | – |
| test_land_puff_config @60 | 0 | LAND PUFF CONFIG: 51 / 0 (`:54`) | 51/0 | – |
| test_land_puff_state @60 | 0 | LAND PUFF STATE TESTS: 24 / 0 (`:28`) | 24/0 | – |
| test_dome_glints_config @60 | 0 | DOME GLINTS CONFIG: 45 / 0 (`:48`) | 45/0 | – |
| test_dome_glints_state @60 | 0 | DOME GLINTS STATE TESTS: 27 / 0 (`:30`) | 27/0 | – |
| test_a7_pins @30/60/144 | 0/0/0 | A7 PINS: 31 / 0 each (`:3727`) | 31/0 | – |
| test_a7_scoot_readback @60 | 0 | A7 SCOOT READBACK: 62 / 0 (`:67`) | 62/0 | – |
| test_a7_land_readback @60 | 0 | A7 LAND READBACK: 135 / 0 (`:144`) | 135/0 | – |
| test_a7_visual_structure @60 | 0 | A7 VISUAL STRUCTURE: 29 / 0 (`:33`) | 29/0 | – |
| test_a7_visual_state @30/60/144 | 0/0/0 | A7 VISUAL STATE: 132 / 0 each (`:6162`) | 132/0 | – |
| test_a7_edges @30/60/144 | 0/0/0 | A7 EDGES: 397 / 0 each (`:4612`) | 397/0 | – |
| cost_effects @60 (300 s) | 0 | control separates (game_off vs empty +0.2079 ms, `:18`); 120/120 puffs (`:17`); all three effects not distinguishable within spread (`:22–24`) | same verdicts | none in the verdicts |
| check_lifecycle_peak @60 | 0 | peak 2 in all 300 frames; 24 created / 24 left; state 1 → 1 (`:3–9`) | same | – |
| probe_a7_entry_order @30/60/144 | 0/0/0 | A7 PROBE: 96 runs, 3033 ticks logged (`:5532`) | 96 runs | – |

- All 26 counted runs and all 5 supplemental runs exited 0, and every count matches.
- None of the logs these runs wrote contains `SHADER ERROR`, `SCRIPT ERROR` or `Failed loading resource`.
- Four older logs do contain `SHADER ERROR`: `logs/probe_headless_*fps.log` and `logs/mutation-1-semicolon_60fps.log`, dated Oct 27. They are intentional fixtures from earlier work, and these runs did not touch them.
- One note for the cost budget: this run's `game_off` round-mean spread was 0.0256 ms. A6 recorded 0.0047 ms.

## Part C — Plan (not implemented)

### Checkpoint 1: context

**Text to add to CLAUDE.md:**
```
## Project context (A9)
- Physics: 60 ticks/s, stated in godot/project.godot ([physics] common/physics_ticks_per_second=60).
- Game checks (repo root): scripts/run-test.sh <test>.gd <rate>; A9 rule tests at 60, RR at 30 and 144
  (CHANGE-BRIEF.md §4.2, §4.5). Earlier suites at their pinned rates (list above).
- Teaching projects (CHANGE-BRIEF.md §5): GODOT_PROJECT=teach/starter scripts/run-test.sh check_detection.gd 60
  (likewise check_telegraph.gd, check_recovery.gd); the same three with GODOT_PROJECT=teach/solution.
  The starter must fail each on an assertion; the solution must pass all three.
## Ownership (A9)
- teach/TUTORIAL.md prose and CHANGE-BRIEF.md §2, §3, §5, §6 and the last answer in §8 are Kiran's. Agents do not edit them.
```
- The `GODOT_PROJECT=` command form is a guess. I can't confirm it until I see the A9 wrapper.
- **Wrapper:** you replace `scripts/run-test.sh` with the A9 handout version yourself. I don't edit it.
- **`project.godot`:** add `[physics]` with `common/physics_ticks_per_second=60`.
- **Unsure:** I don't know whether the Godot editor drops a setting that equals its default the next time it saves `project.godot`. So the precondition test will check both `Engine.physics_ticks_per_second == 60` and that the line is present in the file.
- **Must not change:** all 26 counts.
- **Human check:** none.

### Checkpoint 2: the technique in the game

**`fork.gd`**
- Add `enum Mode {CYCLE, REACTIVE}`, default `CYCLE`, and `enum AiState {IDLE, TRACK, TELEGRAPH, STAB, RETRACT}`.
- Add `signal ai_event(name)`, emitted only on the REACTIVE path.
- Every existing method checks the mode first. For `CYCLE` it runs today's code, unchanged.
- **For REACTIVE:**
  - `phase()` maps the reactive state onto the existing phases: Idle and Track → SAFE, Telegraph → SHADOW, Stab → DOWN then HOLD, Retract → UP. The session's `worried` check (`session.gd:391`), `is_warning()` and the shader keep working.
  - `warning()` is (k+1)/72 during Telegraph.
  - `hold_raised()` holds at once in Idle, Track or Telegraph, dropping a Telegraph. In Stab or Retract it finishes the attack, then holds.
  - `restart_at_safe()` → Idle with a fresh 48-tick cooldown.
  - `reset_cycle()` → Idle with cooldown 0. The jelly spawns 350 px from fork 1, outside its band.
- **New read-only getters:** `ai_state()`, `ticks_in_state()`, `aim_count()`, `cooldown_left()`, `is_held()`, `is_hold_pending()`.
- **Tuning block:** a new section in `slice_tuning.gd` holding 220, 100, 6, 72 and 48. Stab and Retract reuse `STRIKE_*`. No existing value changes.

**How the fork senses the jelly**
- The session sets two references once, at build time: `fork.target = player` and `fork.presence = func(): return state == State.PLAYING`.
- Each tick, `advance()` reads `dx = absf(target.global_position.x - global_position.x)` and calls `presence`. It writes neither.
- It runs inside `_advance_forks()` at priority 10, after the player (priority 0) has moved that tick. Detection therefore uses the position from the same tick, which gives R1's "within 1 tick".
- Splat and control return happen later in the session's tick (lines 372 and 359). So presence switches off on the tick after the splat and on again on the tick after control returns. That is still within 1 tick.
- **One definition for you to approve:** the 6-tick aim count includes the tick of the Idle → Track change, if the jelly is already in the strike band then.

**`harmless_in(k)` for REACTIVE**
- From the current state, work out exactly the earliest tick a Stab could start, `e`:
  - Idle with c ticks of cooldown left: e = c + 1 + 5 + 72.
  - Track with aim count a: e = (6 − a) + 72.
  - Telegraph with L ticks left: e = L.
  - Held: never.
- In Stab or Retract with r ticks of the attack left, the fork is unsafe for k < r, and the next start is r + 48 + 78.
- Return `k < e`, or in Stab or Retract `r ≤ k < next start`. This covers every row of the brief's known-safe table, and it is sound by construction.

**Level 2**
- **Plumbing:** `@export var level := 1` on `session.gd`. Plates, gaps, sauce and fork specs come from a per-level table, and Level 1 reads exactly today's constants.
- **Proposed layout:** 6 plates from x = 160 and gaps `[150, 150, 120, 150, 170]`. That adds up to Level 1's width, so `dome_left()` stays at 2249.9 and the effects driver's glints still land on the dome.

  | Plate | Fork | Gap to the next plate | Role |
  |---|---|---|---|
  | P0 | none | 150, no sauce | start |
  | P1 | reactive | 150, sauce | scenario 1 |
  | P2 | reactive | 120, no sauce | scenario 2 pair, checkpoint for scenario 3 |
  | P3 | reactive | 150, sauce | scenario 2 pair |
  | P4 | reactive | 170, sauce | |
  | P5 | none | dome gap 150 | before the dome |

- **How the bands fit this layout** (worked out by hand from the code, not measured in the game):
  - The jelly stays on a plate while its centre is within 98.5 + 26 = 124.5 px of the plate's centre.
  - **Start plate:** from P0 the jelly is at least 225.5 px from P1, so nothing tracks at the start.
  - **Wide gaps:** with gaps of 150 or more, no plate's rim is inside a neighbour's 220 px band.
  - **The 120 px gap:** standing on P2's far rim is 195.5 px from P3, so P3 tracks but can't telegraph. That's what scenario 2 needs.
  - **Strike band:** the 100 px band only covers ground on the fork's own plate.
  - **Bait-then-cross (scenario 1):** the cooldown is 48 ticks; at 320 px/s that's about 256 px of movement, enough to cross P1.
- **Level 2 scene:** `godot/game/level2.tscn` = the session script with `level = 2`. Tests instantiate this scene, so they never write `level` themselves.
- **Entry key:** from Level 1's win screen, the entry key calls `change_scene_to_file`. **N conflicts with mute** (open decision 1).

**Debug view**
- One `ai_debug_view.gd` child per reactive fork, hidden by default. Its `_draw` shows:
  - both bands;
  - the state name and ticks-in-state (`ThemeDB.fallback_font`);
  - while in Track, a line to the jelly.
- `toggle_ai_debug` (F3) is added in `_setup_input`. It is handled with an early return, like mute (open decision 3).

**Files:** `fork.gd`, `session.gd`, `slice_tuning.gd` (additions only), new `godot/game/level2.tscn`, new `godot/features/fork/ai_debug_view.gd`.

**Must not change:**
- CYCLE behaviour, every Level 1 count, and the shader, effect and animation files.
- `test_a7_visual_structure.gd` scans game scripts for writes to the visual nodes, so the new scripts must not name them.

**Human checks:**
- whether the Telegraph is readable;
- whether the bait-and-cross feels fair;
- whether the debug view shows the decision.

### Checkpoint 3: rule tests (`godot/tests/test_a9_*.gd`)

**Shared harness**
- The input code is copied from `test_a7_pins.gd`: `Input.parse_input_event` plus a flush, scheduled by tick.
- A sampler at priority 1000 logs per tick: state, ticks-in-state, aim count, cooldown, `warning()`, `phase()` and session state.
- The first assertion is that ticks per second == 60.
- Tests call only the read-only getters, `phase()`, `warning()` and `harmless_in()`. They never call `advance`, `hold_raised`, `restart_at_safe` or `reset_cycle`, and never assign anything.

**One test per rule**

| File | Rule | What it does | Must-fail control |
|---|---|---|---|
| `test_a9_detection.gd` | R1 | walk into and out of 220 on P1; Idle↔Track on the crossing tick | the same checker run on the real trace shifted one tick late |
| `test_a9_aim.gd` | R2 | Telegraph on the 6th band tick; an interrupted run of 5 + 5 doesn't telegraph | a checker allowing counts across visits |
| `test_a9_commit.gd` | R3 | the jelly leaves at Telegraph tick 30 and returns; also a splat elsewhere | – |
| `test_a9_strike.gd` | R4 | 7 / 18 / 17 tick lengths | – |
| `test_a9_cooldown.gd` | R5 | Idle for 48 ticks while the jelly is in the strike band | – |
| `test_a9_events.gd` | R6 | `ai_event` with the tick it fires on; once per attack; matches the sampler | – |
| `test_a9_respawn.gd` | R7 | (a) and (b) on P2 as the checkpoint; (c) see open decision 2 | – |
| `test_a9_freeze.gd` | R8 | real Esc mid-Telegraph, plus intro and win | – |
| `test_a9_level1.gd` | R9 | every Level 1 fork is CYCLE (the suites themselves are re-run as R9) | – |
| `test_a9_harmless.gd` | R10 | see below | – |
| `test_a9_debug.gd` | R11 | F3 flips visibility; state-trace MD5 the same with debug on and off | – |
| `test_a9_rates.gd` | RR | 72 physics ticks, and 1.2 s ± one frame period, at 30 and 144 | – |

**R10 in detail**
- On chosen ticks (Idle, Track, Telegraph, mid-Stab, mid-Retract, held), record the fork's full state and `harmless_in(k)` for k = 0…200.
- Explore forward from that state, one tick at a time, using a copy of the transition rules and constants kept in the test.
- Each tick the jelly is in one of four input classes: absent; outside the detection band; inside detection but outside the strike band; inside the strike band.
- Successor states are collected into a set and identical states are merged (same state, ticks-in-state, aim count, cooldown and hold flags). Input sequences are never enumerated.
- **Soundness:** wherever `harmless_in(k)` is true, every reachable state at k is raised.
- **Coverage:** `harmless_in(k)` is true in every known-safe case of §4.3.
- **Mutation control:** a stub that returns false everywhere must fail coverage.

**Files:** the 12 new tests. **Must not change:** existing tests. **Human check:** none beyond the debug view.

### Checkpoint 4: cost

- **New script:** `godot/tests/cost_ai.gd`, the `cost_effects` loop restricted to two cases:
  - `forks_off`: a fixture with 8 fork-free plates;
  - `forks_8`: the same fixture with 8 reactive forks, all 8 bands overlapping the jelly, and the debug view off.
- **Runs:** 3 separate wrapper calls of 300 frames after 60 warm-up frames, each writing timestamped evidence JSON.
- **Per-fork cost:** (mean `forks_8` − mean `forks_off`) / 8, reported with the spread across the three runs.
- **Verdicts:**
  - meets the 0.02 ms budget, only if the whole spread is under 0.02 ms;
  - not resolved, if the difference is inside the spread.
- The 0.16 ms total is well above today's 0.026 ms spread, so it should be measurable.
- **Fixture:** a test-only layout. Overlapping plates can't come from the Level 2 layout (open decision 4).
- **Human check:** none.

### Checkpoint 5: teaching projects (outline)

- **Projects:** `teach/solution/` and `teach/starter/`, each a standalone Godot project with its own `project.godot` (60 ticks/s explicit, Compatibility renderer) and greybox `ColorRect` and `Polygon2D` shapes.
- **Scenes, one per exercise:**
  - `ex1_detect.tscn`
  - `ex2_commit.tscn`, with working detection provided
  - `ex3_recover.tscn`, with detection and Telegraph provided
- **Starter stubs:** in `ai/fork_brain_exN.gd`. Each stub returns a valid "do nothing" value (stay in the current state, counter 0), so it parses and runs.
- **Checks:** each of `check_detection.gd`, `check_telegraph.gd` and `check_recovery.gd` loads only its own scene and drives a greybox jelly with `parse_input_event`.
  - It asserts tick counts and prints the matching §5 failure message on the first failing assertion, then exits 1.
  - On the starter that's an assertion failure, not a script error.
  - The solution passes all three.
- **Human checks:**
  - the learner tryout;
  - objective 4, the explanation;
  - whether the tutorial reads well.

## Open decisions (affect scope or gameplay)

1. **The Level 2 key.** N is `mute_music` and is handled before the win-screen branch (`session.gd:68`, `:400`). Using N on Level 1's win screen would change its a8 mute behaviour there. Any other letter would instead lose "play again" on that one key. No test presses N or any other letter there. Which key?
2. **R7(c) may not be reachable with real input.** I worked this out by hand from the tuning values and have not tried it in the game.
   - The jump is fixed: 640 / 1920 gives about 40 ticks in the air and about 213 px of horizontal travel. So every route into a fork's 100 px band lands on that fork's plate, and that plate becomes the checkpoint (`session.gd:373–378`).
   - The best route I found is: bait fork B, hop back to plate A, step off into sauce. That comes to about 66 ticks, against B's 72-tick Telegraph. It's too tight to rely on.
   - Options: run a quick probe first, change a gap in the layout, or reword R7(c).
3. **F3 in Level 1.** Today F3 counts as "any key" (skip the intro, play again). Should the toggle apply only in Level 2, so that Level 1's input stays exactly as at a8?
4. **Cost fixture.** Eight overlapping bands need a test-only layout, not Level 2. Is that acceptable?
5. **Edge-standing gap.** The strike band is 100 px, but the jelly stays on the plate out to 124.5 px and is still under the tines out to about 126 px. A jelly on the rim is never targeted, but can still be hit by an attack that is already under way. Keep 100 as the brief says, or change it?

## Files the test runs created or rewrote

- **New** (12 files, `evidence/`):
  - `a3-assets-1796867003.json`
  - `cost-effects-1796867039.50293.json`
  - `dome-glints-config-1796867004.json`
  - `dome-glints-state-1796867005.03185.json`
  - `fork-warning-30fps-1796867006.json`
  - `fork-warning-60fps-1796867007.json`
  - `fork-warning-144fps-1796867008.json`
  - `keyboard-1796867003.45037.json`
  - `land-puff-config-1796867003.json`
  - `land-puff-state-1796867004.23794.json`
  - `mechanics-1796866999.56537.json`
  - `slice-1796867002.97933.json`
- **Overwritten** (31 existing logs in `logs/`, no new log files): one per run, named in the table above.
  - 10 of these are tracked in git and now show as modified:
    - `cost_effects_60fps.log`
    - `probe_a7_entry_order_{30,60,144}fps.log`
    - `test_a7_visual_state_{60,144}fps.log`
    - `test_dome_glints_state_60fps.log`
    - `test_fork_warning_60fps.log`
    - `test_land_puff_state_60fps.log`
    - `test_slice_60fps.log`
  - The other 21 rewrites have identical content, so git shows no change.
- **Outside the repository:** I wrote my run helper and the file snapshots to `/tmp` only.
