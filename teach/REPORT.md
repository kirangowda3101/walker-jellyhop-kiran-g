# REPORT — Teaching a reactive fork state machine (A9)

Section headings say who wrote each part. Drafting history: SOURCES.md (Assignment 9).

## 1. Learner, objectives and rationale

### Learner and progression (written by Kiran)

This tutorial is for someone who knows basic GDScript and how Godot updates a scene, but hasn't built an NPC state machine before. I split the work into detection, commitment, and recovery because each exercise adds one responsibility. The learner first decides when an attack should start, then makes the warning reliable, and finally stops the fork from attacking again too quickly.

### Learning objectives (current list: CHANGE-BRIEF.md Revision 4)

1. After the tutorial, the learner can set up detection boundaries and count consecutive contact ticks, resetting the count whenever contact breaks. → Exercise 1, `check_detection.gd`.
2. After the tutorial, the learner can make the warning finish after 72 physics ticks, even if the player leaves and comes back. → Exercise 2, `check_telegraph.gd`.
3. After the tutorial, the learner can implement the descent, hold, retraction, and cooldown stages without letting another attack start too early. → Exercise 3, `check_recovery.gd`.
4. After the tutorial, the learner can explain the fork's decisions using its debug display and tell the difference between tested behavior, understanding, and fairness. → All exercises, followed by explanation and playtesting.

## 2. Implementation analysis (Claude Code's draft)

### 2.1 Architecture

**Two modes, one fork node.** `godot/features/fork/fork.gd` has `enum Mode { CYCLE, REACTIVE }` (`fork.gd:13`), and the default is `CYCLE` (`fork.gd:38`). Every public method the session, shader, music and SFX already use (`phase()`, `harmless_in()`, `advance()`, `hold_raised()`, `restart_at_safe()`, `tip_y()`, `shadow_amount()`, `warning()`) starts with `if mode == Mode.REACTIVE:` and otherwise runs the a8 code unchanged (`fork.gd:165–236`). A reactive fork maps its states onto the existing phases (`_ai_phase()`, `fork.gd:360–368`): Idle and Track show SAFE, Telegraph shows SHADOW, Stab shows DOWN and then HOLD, and Retract shows UP. So the A5 warning shader, the A6 effects, the A7 animation and the session's SFX and music logic read a reactive fork exactly as they read a fixed-cycle one, and none of their files was edited.

**The state machine.** `_ai_advance()` (`fork.gd:370–417`) runs once per tick:
- Idle: count down the cooldown, then Idle → Track when the jelly is present and `dx ≤ 220` (`:377–384`);
- Track: back to Idle when `dx > 220` or the jelly isn't present (`:386–387`), otherwise count consecutive strike-band ticks (`dx ≤ 125`) and reset the count on leaving (`:390`);
- Track → Telegraph on the 6th consecutive tick (`:410–413`);
- Telegraph → Stab after 72 ticks, with no reference to the jelly (`:391–395`, "R3: committed");
- Stab (7 down + 18 hold) → Retract (17) → Idle with a 48-tick cooldown (`:396–409`).

The fork emits `ai_event("shadow")` and `ai_event("down")` on the start ticks, with the same strings `advance()` returns (`fork.gd:16`, `:414–416`).

**Sensing is read-only.** A reactive fork gets two read-only inputs from the session: a `presence` callable that returns `state == State.PLAYING` (`session.gd:141`), and the jelly node as `target`, from which it reads only `global_position.x` (`jelly_dx()`, `fork.gd:348–352`). It writes no jelly or session state. The fork has no `_physics_process` of its own. The session, at physics priority 10 (`session.gd:45`), calls `advance()` on every fork in `_advance_forks()` (`session.gd:317–326`, called from `_physics_process` at `:353–355`). The player runs at the default priority 0, so a fork always reads the position from the current tick, after the jelly has moved (CHANGE-BRIEF.md §7, failure case 4).

**Clock.** Every rule counts physics ticks: integer counters (`ai_n`, `ai_aim`, `ai_cool`), never `delta` and never rendered frames. `godot/project.godot` states `physics/common/physics_ticks_per_second=60`, and every A9 rule test asserts it first (`godot/tests/a9_base.gd`). The forks advance only in PLAYING, SPLAT and REFORM (`session.gd:354`), so pause, intro and win freeze them (R8). The rendered-rate test runs at `--fixed-fps 30` and `144` and still measures a 72-tick Telegraph: 1.200000 s and 1.201389 s, each within one frame period (`logs/godot_test_a9_rates_30fps.log:176–178`, `logs/godot_test_a9_rates_144fps.log:176–178`).

**Level 2 and the scenarios.** `godot/game/level2.tscn` is the same session script with `level = 2`. It has six plates with gaps of 150, 150, 120, 150 and 170 px and reactive forks on plates 2–5 (`slice_tuning.gd:97–99`). Level 1, built by `Game.new()` with no level argument, keeps every fork in CYCLE mode (R9: `logs/godot_test_a9_level1_60fps.log`). Level 1's win screen loads Level 2 on L (`session.gd:436–437`). Headless coverage of the CHANGE-BRIEF.md §4.6 scenarios:
1. **A single reactive fork** (approach, linger, bait then cross): R1–R5, on plate 2's fork.
2. **Two adjacent reactive forks: partly.** R7 (c) has a second reactive fork (fork 2) telegraph and strike while fork 1 is the checkpoint fork (`godot/tests/test_a9_respawn.gd:6–7`), and `test_a9_commit.gd:62` drives fork 2. No rule test asserts two adjacent forks tracking at once with staggered telegraphs, or uses the 120 px gap between plates 3 and 4. Since session 06, the film's scripted-input take of scenario 2 asserts it in its own capture checks (`s2-both-forks-active-together`, `s2-staggered`: fork 2 Telegraph 174, fork 3 Telegraph 246; `youtube/claude-liam-jelly-hop-a9/capture/take-s2-godot.log`). That is a capture-driver check, not one of the counted rule tests. How it plays is still left to a person.
3. **Respawn on a reactive checkpoint plate** while a neighbour's committed attack finishes: R7 (a)–(c) (`logs/godot_test_a9_respawn_60fps.log`).

**Debug view.** `godot/features/fork/ai_debug_view.gd`: one node per reactive fork, hidden by default and toggled by `toggle_ai_debug` (F3, Level 2 only; `session.gd:77–78`, `:423–427`). It draws the 220 px and 125 px bands, the state name and ticks in state, the aim count and cooldown, the held flag, and a line to the jelly with `dx` while in Track. It reads the fork only through its getters. `test_a9_debug` checks that F3 flips its visibility and that the state-trace MD5 is the same with the view on and off (`logs/godot_test_a9_debug_60fps.log`).

**Teaching projects.** `teach/starter/` and `teach/solution/` are standalone greybox projects. Their check files are byte-identical. Each exercise's learner code is in its own file (`exN_*/exN_your_code.gd`), and each scene gets its prerequisites from its own fork script, so an unfinished earlier exercise doesn't block a later check. Since session 05 (CHANGE-BRIEF.md Revision 2), Exercises 2 and 3 reach their starting state through a fixed rig in `ex2_commit/ex2_fork.gd` and `ex3_recover/ex3_fork.gd`, not through a copy of the earlier answers (`teach/DEBUGGING.md` D4).

### 2.2 Determinism

The state machine uses no randomness. Its transitions depend only on integer tick counters, the jelly's x position and whether the session is in PLAYING. Physics is pinned at 60 ticks/s and asserted. The tests pin the frame rate with `--fixed-fps`. Spawn positions and plate layout are constants in `slice_tuning.gd`, and the tests drive the jelly only with key events (`Input.parse_input_event`) through the real loop. A sampler at physics priority 1000 makes only read-only queries. R11's equal state-trace MD5 with the debug view on and off shows that the view doesn't perturb the sequence.

### 2.3 Measured cost

- **Method** (A6 cost-script method, CHANGE-BRIEF.md §4.7): `godot/tests/cost_ai.gd` with a test-only fixture, `godot/tests/cost_ai_fixture.gd`. The fixture is the real session with only its level builder overridden.
- **Cases:** empty, forks_off, and forks_8. In forks_8, 8 reactive forks sit 135–210 px from the jelly, so all 8 track every tick, with the debug view off.
- **Runs:** 60 warm-up frames and 300 timed frames per case, `--fixed-fps 60`, in three fresh processes.
- **Machine:** Apple M4.

| Run | forks_8 − forks_off | Per fork per tick | Log |
|---|---|---|---|
| 1 | 0.0812 ms | 0.01015 ms | `logs/godot_cost_ai_60fps_run1.log` |
| 2 | 0.0736 ms | 0.00921 ms | `logs/godot_cost_ai_60fps_run2.log` |
| 3 | 0.0593 ms | 0.00742 ms | `logs/godot_cost_ai_60fps_run3.log` |

- **Verdict:** every run is under the 0.02 ms per fork per tick budget. The highest, 0.01015 ms, is about half of it.
- **Resolution:** the 8-fork difference (0.059–0.081 ms) is larger than the run-to-run spread of either case (0.0138 ms and 0.0081 ms).
- **Evidence:** `evidence/cost-ai-1796873192.6552.json`, `-1796873193.19657.json`, `-1796873193.65203.json`; TEST-REPORT.md, A9, "CPU cost".
- **What wall time per frame includes:** the time between consecutive process frames. That is one whole engine frame: its physics tick (where `_advance_forks()` calls each fork's `advance()`), the player and the rest of the session, the idle step and the headless dummy render. It isn't the forks' code alone. The forks' share is estimated as the forks_8 − forks_off difference.
- **Monitors:** Godot's `TIME_PHYSICS_PROCESS` and `TIME_PROCESS` read 0.0000 ms headless, so they are recorded but not used.
- **Failed first attempt:** kept and labelled (`logs/godot_cost_ai_60fps_attempt1.log`; `teach/DEBUGGING.md` B2, B3, D1).

### 2.4 Limits

- **Horizontal distance only.** Detection uses `dx`, the horizontal distance between centres. A jelly high above a plate in mid-jump counts as "in the strike band". The fork never aims horizontally; its tines span the plate (CHANGE-BRIEF.md §1).
- **No randomness.** The forks are fully predictable by design. If jitter is added later, it would need a seeded `RandomNumberGenerator` per fork (CHANGE-BRIEF.md §8).
- **`harmless_in(k)` is conservative.** True guarantees the fork is raised k ticks from now. False makes no promise, so it may say false where the fork would in fact stay raised (CHANGE-BRIEF.md §4.3, R10). R10 checks soundness by reachable-state exploration and checks coverage of the known-safe cases (`logs/godot_test_a9_harmless_60fps.log`).
- **The L key isn't shown on screen.** Level 1's win-screen text is unchanged, because `test_slice.gd:794` asserts its exact lines. README.md documents the shortcut (CHANGE-BRIEF.md Revision 1).
- **The cost fixture is test-only.** Level 2 has 4 reactive forks; the 8-fork measurement uses `cost_ai_fixture.gd`, which isn't part of the game.
- **Wall-time caveat.** The cost is a difference of whole-frame wall times, on one machine (Apple M4), headless. It isn't a profiler measurement of `advance()` alone, and it doesn't cover a windowed or GPU-bound frame.
- **Checked by eye by one person.** The scenarios are checked by the headless rule tests, with scenario 2 only partly covered (2.1), and in six scripted-input film takes, rendered by Godot (2.6); neither is a human judgement. Kiran then checked the game in two gameplay passes (2026-12-10): the warning was clear without the debug view and allowed enough time to dodge, and the debug view matched the behaviour he observed (TEST-REPORT.md, A9 human checks; `sessions/a9/A9-HUMAN-RECORD.md`). These are one person's judgements, not a wider playtest.

### 2.5 The Ex2 and Ex3 scaffolding (session 05 design; labelled in session 06)

- **The problem it solves.** §5 asks for separate exercise scenarios, "so unfinished earlier exercises do not block later checks". Revision 2 adds that the provided prerequisites "must not hand the learner an earlier exercise's finished answer in a form they can copy". Session 04's shared `common/provided.gd` broke the second rule: it held Exercise 1's whole answer and Exercise 2's (`teach/DEBUGGING.md` D4).
- **The design.** Each later scene's own fork script reaches its starting state through a fixed rig, not through the technique:
  - Ex2 (`ex2_commit/ex2_fork.gd:22–39`): Track on the first tick the jelly is inside 125 px, then Telegraph exactly 5 ticks later on the fork's own `clock`, whatever the jelly does.
  - Ex3 (`ex3_recover/ex3_fork.gd:23–48`): the same, with the Stab scheduled 72 ticks after the Telegraph on that clock, and Idle gated by the learner's `cooldown_over()`.
  - Neither rig has the 220 px band, a Track → Idle rule, a consecutive count or a `b.ticks >= 72` countdown.
- **Why the timing still matches.** Track + 5 is the 6th strike-band tick when the jelly walks straight in and stays, the same tick Exercise 1's rule gives (Revision 1: the Idle → Track tick counts). The Telegraph starts on `s+49` in every Ex2 and Ex3 run, as in session 04, and all PASS/FAIL lines are unchanged (`logs/{starter,solution}_check_{telegraph,recovery}_60fps.log`).
- **What a learner sees differently from Exercise 1.**
  - Track starts at the orange strike band, not the blue detection band: tick 50 at dx 125, against tick 31 at dx 220 in Exercise 1 (`logs/starter_check_telegraph_60fps.log:6`, `logs/solution_check_detection_60fps.log:6`).
  - The aim display stays 0, because the rig never writes `b.aim`.
- **Control.** The Ex2 rig's logic in the Ex1 stub fails `check_detection` 3 passed / 5 failed (`logs/a9-rigcopy-ex1_check_detection_60fps.log:20`), so it can't serve as Exercise 1's answer.
- **Labelling** (Kiran's decision 1, 2026-12-09: the rigs are approved, labelled clearly). Session 06 added a `SCRIPTED SCAFFOLDING - not part of the technique` header to both rig files in both projects, giving the two reasons above. It also added a small `scripted setup` line under the on-screen state display while the rig drives the state: Ex2 in Idle and Track, Ex3 in Track and Telegraph. Exercise 1 and the check files are unchanged. After the change, the six checks give the same results as session 05, the check files still `cmp` identical, and the logs are byte-identical to the committed ones.
- **Why I chose scripted scaffolding (written by Kiran):**

  Exercises 2 and 3 need the fork to reach a particular starting state without making the learner finish every earlier exercise. The original shared helper gave away earlier answers, so I replaced it with labelled scripted rigs. That way each exercise runs on its own without spoiling the detection and countdown implementations.

- **Contribution note:** Claude Code implemented the replacement rigs (session 05; labels in session 06); Kiran chose and approved that change (2026-12-09, decision 1).

### 2.6 Film coverage (session 06)

- The film's Show segment uses **actual Godot gameplay captures** (Kiran's decision 3). These are six scripted-input takes of the real game at rev `18a5abc`, recorded natively at 3840 × 2160 by Movie Maker. Each carries `Scripted input — real game, not human play` on every frame. Each take asserts its own route and rules, and passed both headless and while recording (`youtube/claude-liam-jelly-hop-a9/CAPTURE.md`, Session 06).
- The takes cover the three §4.6 scenarios, plus the three short beats in Kiran's decision 2:
  - **L loads Level 2** from Level 1's win screen (Level 1 won by key events, 0 splats);
  - **Esc freezes the forks mid-telegraph** (91 paused ticks, every counter unchanged, resume by exactly 1 tick, Stab after 72 playing ticks);
  - **Level 1 keeps its fixed cycle** (all 5 forks CYCLE; cycle position +1 on every one of 2875 fork-ticks checked; fork 1 strikes its empty plate with the jelly on P0; F3 shows nothing).
- These are scripted runs, not playtests. Kiran's own play is recorded separately (gameplay passes 1 and 2, 2026-12-10, `sessions/a9/A9-HUMAN-RECORD.md`); the film quotes his words and does not show his play as footage.
- **One limit seen in the footage:** Level 2's intro looks like Level 1's, so the L take doesn't visibly say "Level 2". The scene change is proven by the take's checks, not by the picture.

## 3. Predicted vs observed

The predictions are Kiran's (CHANGE-BRIEF.md §6). The observed columns are filled only from a recorded fresh-clone walkthrough and a recorded tryout.

| # | Predicted learner challenge (§6) | Where a check would show it | Fresh-clone walkthrough (assisted, 2026-12-10) | Tryout (AN, 2026-12-10, Exercise 1) |
|---|---|---|---|---|
| 1 | Counting rendered frames instead of physics ticks. | the tick counts in all three checks, which assert exact physics ticks | not testable (assisted) | not reported; one pass doesn't prove mastery of the two clocks |
| 2 | Cancelling Telegraph when the jelly leaves. | `check_telegraph.gd`, run B (message: "Leaving range changed the attack time. …") | not testable (assisted) | not tested (Exercise 1 only) |
| 3 | Accumulating six ticks across separate visits instead of consecutive contact. | `check_detection.gd`, `no-telegraph-after-interrupted-contact` (message: "Telegraph started after interrupted contact. …") | not testable (assisted) | not seen; AN described the reset and the check passed |
| 4 | Entering or leaving a state one tick early. | exact-tick assertions in each check (e.g. `track-on-first-tick-within-220`, `reacts-again-on-idle-tick-48`) | not testable (assisted) | uncertainty about the first aim tick; the final code passed |
| 5 | Assuming passing checks prove the warning feels fair. | no check can show it; objective 4 (learner explanation) and play | not testable (assisted) | not seen; AN separated tested scenarios from fairness in play |

The "where a check would show it" column records only which check is designed to catch each mistake; three of those mistakes were reproduced as typical wrong answers (`teach/DEBUGGING.md` C1–C3). That is evidence about the checks, not about learners.

**One real tryout is recorded** (participant AN, Exercise 1, below). Every effectiveness claim beyond that one participant and that one exercise is still predicted.

### Fresh-clone walkthrough observations (assisted, 2026-12-10)
- None of the five predicted learner challenges could be tested properly, because the walkthrough was assisted. They were compared against the real tryout instead (participant AN, below).
- **Not predicted:** a setup problem. The tutorial didn't say which Terminal and folder to run the commands from. Fixed in TUTORIAL.md ("Getting started": cd to the cloned folder, then pwd). Also not predicted: Fn + F3 was needed on the tested Mac laptop (noted beside the shortcut).
- The assisted run of all three exercises from the clone passed (8/0, 6/0, 7/0; logs/a9-walkthrough-assisted_*), so the tutorial's commands, paths and expected outputs are correct as written.

### Real tryout: participant AN (2026-12-10, Exercise 1). One participant; findings are not generalized.
| Predicted challenge | Evidence from this attempt |
|---|---|
| Counting rendered frames instead of physics ticks | No such error was reported. One passing check doesn't prove mastery of the two clocks. |
| Cancelling Telegraph when the jelly leaves | Not tested (Exercise 1 only). |
| Accumulating ticks across separate visits | No error; AN described resetting on leaving the band, and the check passed. |
| Entering or leaving a state one tick early | First-tick and reset ordering caused uncertainty ("I had to think twice about counting the first aim tick…"). The final code passed. |
| Assuming a passing check proves fairness | AN distinguished the tested scenarios from fairness in play in the debrief. |

- Not predicted: whether exactly 220 px counts as inside detection. One hint was given, and AN then read `<=` correctly.
- Assistance: help locating and opening files, plus one hint. The debrief used the trace, not the live debug view.
- Tutorial change in response: a first-tick worked example in Exercise 1. The rules and checks are unchanged.

### Next step (Kiran; future work, not part of A9)
Next, I plan to introduce two or three new challenges. A fork with a different pause-and-strike pattern would change when the player jumps, while a moving landing spot would change where they aim.
