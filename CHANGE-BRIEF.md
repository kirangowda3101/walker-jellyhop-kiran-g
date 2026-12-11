# CHANGE-BRIEF — Assignment 9: Teach One Game-AI Technique (tag a9)

Written 2026-12-09, before the first Claude Code prompt of this assignment. Starting point: tag a8 (`0e349ea`). The A8 brief stays in history at tag a8. Dated revisions go below the original and do not replace it.

## Authorship

**Kiran's sections.** §2 (the learner), §3 (learning objectives), §5 (exercise plan), §6 (predicted learner challenges) and the last answer in §8 were written by Kiran and given in chat. They are merged here with no wording changes.

Drafting help for those sections: Claude (claude.ai) had pointed out three separate pieces of code a learner could write (the range and aim decision, the committed countdown, and the strike and cooldown transitions). Kiran chose the exercise split and wrote the objectives, exercises, failure messages, challenges and answer.

**Drafted with Claude (claude.ai).** §1, §4, §7 and the first three answers in §8. They are built from Kiran's decisions in that chat and from his read-only inspection of `fork.gd`, `session.gd`, `slice_tuning.gd` and `test_fork_warning.gd`.

**Kiran's decisions:**
- a state machine for the forks (Idle → Track → Telegraph → Stab → Retract) that reacts to the jelly's position with a clear warning;
- an attack that is committed once Telegraph starts;
- no horizontal sliding: the fork stays centred over its plate;
- reactive forks in Level 2 only, with Level 1's fixed cycle unchanged;
- a simple route into Level 2.

**Kiran's review.** He reviewed four drafts in chat and asked for these corrections:
- R6 events observed through the real loop, not through SFX-WARN;
- R7 limited to the checkpoint fork, as `session.gd` does today;
- an R10 guarantee that covers an attack already under way, later simplified to a conservative guarantee (true means raised; false makes no promise), with known-safe cases asserted so that returning false everywhere can't pass;
- 60 physics ticks per second stated explicitly, with the rendered-rate checks kept separate;
- an authorship note that says only what has happened;
- one consistent rule on read-only queries in tests;
- R10 checked by exploring reachable states with identical states merged, not by enumerating input sequences.

## 1. The technique

**A finite state machine for a reactive fork: Idle → Track → Telegraph → Stab → Retract → Idle.**

- **What it is.** Each fork decides for itself when to attack, based on where the jelly is, and always gives a fixed, readable warning first. The player never controls the fork.
- **Why it's worth teaching.** A state machine is the most common first game-AI technique. This one also teaches a design rule that matters for fairness: once the warning starts, the attack is committed. It can't be cancelled, delayed or brought forward.
- **What it replaces today.** Every fork runs a fixed, position-blind cycle, SAFE → SHADOW → DOWN → HOLD → UP (`godot/features/fork/fork.gd:10`, `:121–134`, `:146–164`), advanced once per physics tick by `session.gd:293–302`. The jelly's position only decides whether SFX-WARN plays (`session.gd:300`). It never decides whether a fork strikes.
- **Where it does real work.** Reactive forks are the hazard of **Level 2**, the second level of the two-level final project (A8 pitch). Level 1 keeps its fixed-cycle forks unchanged (§4.1, §4.4).
- **What stays put.** The fork stays centred over its plate and moves only vertically, as it does now. The tines already span the plate's full 200 px width (`slice_tuning.gd:24`), so the fork doesn't aim horizontally.

## 2. The learner

The learner knows basic GDScript, nodes, input handling, and `_physics_process`, but has never built an NPC state machine. They can make objects move but need practice separating what an NPC senses, what it decides, and how that decision appears on screen.

## 3. Learning objectives

1. After the tutorial, the learner can implement distance checks and consecutive-tick counting to decide when a fork prepares an attack. → Exercise 1, `check_detection.gd`.
2. After the tutorial, the learner can implement a committed Telegraph lasting exactly 72 physics ticks, even when the jelly leaves. → Exercise 2, `check_telegraph.gd`.
3. After the tutorial, the learner can implement strike, retract, and cooldown transitions without allowing an early attack. → Exercise 3, `check_recovery.gd`.
4. After the tutorial, the learner can use the debug view to explain a fork's decision and distinguish what automated checks prove from what requires playtesting. → All three exercises, followed by a learner explanation.

## 4. Implementation specification

### 4.1 Coexistence with the fixed cycle

- **Two modes, one fork node.** `fork.gd` gains a mode: `CYCLE` (the default) or `REACTIVE`.
  - `CYCLE` runs the existing code path unchanged: `phase_of`, `advance`, `harmless_in`, `hold_raised`, `restart_at_safe`, `tip_y`, `shadow_amount`, `warning`, `is_warning`.
  - `REACTIVE` runs the new state machine behind the same method names.
- **Same outputs in both modes.** A reactive fork drives the same outputs the session, shader, music and SFX already read:

  | Reactive state | Visuals, as in | `advance()` returns |
  |---|---|---|
  | Idle, Track | SAFE (raised, no shadow, `warning` = 0) | "" |
  | Telegraph | SHADOW (shadow and `warning` ramp over the telegraph) | "shadow" on the Telegraph start tick |
  | Stab | DOWN, then HOLD | "down" on the Stab start tick |
  | Retract | UP | "" |

  So `session.gd`'s SFX-WARN, music-warning and hit logic work unchanged, and the A5 shader, A6 effects and A7 animation are not edited.
- **Read-only input.** A reactive fork reads the jelly's position and the session state each tick. It never writes jelly, session or game state.
- **Level 1 is untouched.** `Game.new()` with no level argument builds Level 1 exactly as at tag a8, with every fork in `CYCLE` mode. Every earlier test builds the game this way, so `test_fork_warning.gd` and the fixed-rhythm helpers that call `harmless_in()` (`tests/route_driver.gd:44`, `tests/trace_audio.gd:46`, `tests/test_land_puff_state.gd:105`) keep working without edits.
- **Level 2 entry route (kept simple).** Level 2 has its own scene that builds the session with `level = 2`. From Level 1's win screen, one key (N) loads it, and every other key on that screen keeps its a8 behaviour. Level 2 can also be opened directly in the editor. The plan step confirms that no earlier test presses N on the win screen. If one does, the plan picks a different single key.

### 4.2 Clock

- **Every rule counts physics ticks.** `project.godot` states `physics/common/physics_ticks_per_second = 60` explicitly, written out if it's only implied today; the value doesn't change.
- **Precondition check.** Every rule test first asserts `Engine.physics_ticks_per_second == 60`, and if that's false it fails on that assertion before measuring anything.
- **Rule tests R1–R11** run at `--fixed-fps 60`: one physics tick per rendered frame.
- **The rendered-rate test is separate (RR).** It runs at `--fixed-fps 30` and `144` and checks that a Telegraph still lasts 72 physics ticks, and 1.2 s of game time within one frame period. It is not mixed into the rule tests.

### 4.3 Observable rules

All values are in physics ticks at 60 per second. `dx` is the horizontal distance from the jelly's centre to the fork's centre. "The jelly is present" means the session state is PLAYING. Defaults live in one tuning block.

| # | Rule |
|---|---|
| R1 Detection | **Idle → Track** on the first tick that the jelly is present, `dx ≤ 220 px` (the plate's half-width of 100 px plus the smallest gap of 120 px) and the cooldown is over. **Track → Idle** on the first tick that `dx > 220 px` or the jelly isn't present. Both happen within 1 tick of the crossing. |
| R2 Aim | **Track → Telegraph** once the jelly is present with `dx ≤ 100 px` (its centre under the tine span) for **6 consecutive ticks** (0.1 s). Leaving the strike band resets the count. |
| R3 Committed telegraph | **Telegraph** lasts exactly **72 ticks** (1.2 s), then becomes **Stab**, whether the jelly stays, leaves, comes back, or splats somewhere else. The only exception is the checkpoint fork on a splat (R7). |
| R4 Strike | **Stab** lasts exactly **25 ticks**: down for `ticks(STRIKE_DOWN)` = 7, hold for `ticks(STRIKE_HOLD)` = 18. Then **Retract** lasts `ticks(STRIKE_UP)` = 17 ticks, then **Idle**. These reuse the existing strike constants. |
| R5 Cooldown | After Retract, the fork stays **Idle for 48 ticks** (0.8 s) and ignores the jelly, even inside the strike band. Then R1 applies again. This is the player's "bait, then cross" window. |
| R6 Events | During Telegraph, `warning` = (k + 1) / 72 on the k-th Telegraph tick (k = 0 … 71), and it's 0 in Idle and Track. Each attack produces exactly one "shadow" event, on the Telegraph start tick, and exactly one "down" event, on the Stab start tick. |
| R7 Respawn (checkpoint fork only) | Matches `session.gd:273–275` and `:241–243`: on a splat, only the fork over the **checkpoint plate** (if it has one, and it's reactive) is held. If it's in Idle, Track or Telegraph, it's held raised at once, and a Telegraph is dropped. If it's in Stab or Retract, it finishes the attack, then holds. When control returns, it enters **Idle with a fresh 48-tick cooldown**. **Every other reactive fork keeps deciding through SPLAT and REFORM**, as fixed-cycle forks keep their rhythm today (`session.gd:294`). The jelly isn't present then, so these forks can't start tracking or aiming (R1, R2), but a Telegraph, Stab or Retract already under way runs to the end (R3, R4). |
| R8 Freeze | While paused, during the intro, or at the win, no reactive state or tick counter changes, because the session doesn't advance forks there. |
| R9 Level 1 unchanged | Every Level 1 fork is in `CYCLE` mode, and every earlier suite reproduces its baseline counts. |
| R10 `harmless_in(k)` guarantee | See below. |
| R11 Debug view | The input action `toggle_ai_debug` (F3, off by default) shows each reactive fork's detection band (220 px), strike band (100 px), state name and ticks-in-state, plus a line to the jelly while in Track. Toggling it doesn't change the state sequence. |

**R10, what `harmless_in(k)` guarantees for a reactive fork (a conservative guarantee).**

- **True** guarantees that the fork is **raised** (Idle, Track or Telegraph, or held) **exactly k ticks from now, whatever the jelly does**.
- **False** makes no safety promise either way.
- For a held fork, the guarantee assumes the hold lasts those k ticks, the same assumption `CYCLE` mode makes for `held`. The session returning control is not a jelly movement.
- The implementation may return false wherever it isn't sure. It must return true at least in these **known-safe cases**, which sit well inside the truly safe windows:

  | Fork state now | Must return true for |
  |---|---|
  | Held, not finishing an attack | every k = 0 … 200 |
  | Telegraph with L ticks left | every k < L (the rest of the committed warning) |
  | Track | every k < 72 (no Stab can start before a full Telegraph) |
  | Idle with c cooldown ticks left | every k ≤ c |
  | Stab or Retract with r ticks left in the attack | every k with r ≤ k < r + 48 (the cooldown after the attack ends) |

- `CYCLE`-mode `harmless_in` is unchanged (§4.1).

### 4.4 Boundaries (must not change)

- Player movement, collision, input handling and existing input actions. Two things are added: the action `toggle_ai_debug`, and the N key on Level 1's win screen (§4.1).
- The A7 game-state authority (`session.gd` states and flow) for Level 1.
- The A5 fork warning shader, A6 particle effects and A7 animation. Their source files are not edited.
- `CYCLE` fork behaviour, `slice_tuning.gd`'s existing values, and every earlier test file. Earlier tests are not edited, weakened or deleted.

### 4.5 Evidence split

**Rule for every headless test:**
- **Allowed:** read-only queries. These are calls that change no state, such as `phase()`, the reactive state and ticks-in-state getters, `warning()` and `harmless_in(k)`.
- **Never:** calling anything that advances or decides AI behaviour (`advance()`, a transition or decision function), or writing fork, jelly or session state.
- The game moves only through the real loop, with the jelly driven by real key events (`Input.parse_input_event`).
- State is recorded by a per-tick sampler at physics priority 1000 (after the player and the session), as `test_fork_warning.gd` does.
- Every rule test first asserts `Engine.physics_ticks_per_second == 60`.
- The plan step confirms that every query the tests use is free of side effects.

| Rule | Evidence |
|---|---|
| R1–R5 | Headless rule tests at `--fixed-fps 60`: state and ticks-in-state logged per tick, and tick counts asserted. R1 includes a one-tick-late control that must fail. |
| R6 | Headless. In `REACTIVE` mode only, the fork emits a signal `ai_event(name)` from inside its own tick, with the same string `advance()` returns ("shadow" or "down"). The `CYCLE` path doesn't emit it. The test connects to the signal and logs `Engine.get_physics_frames()` for each event; the sampler records state and `warning` on the same tick. **Asserts:** "shadow" is logged exactly once per attack, on the tick the state first reads Telegraph and `warning` reads 1/72; "down" is logged exactly once, on the tick the state first reads Stab. The session's SFX-WARN trigger is checked only as a consistency check for "down", when its on-screen and plate conditions hold; it isn't evidence for "shadow". |
| R7 | Headless, real input. (a) Splat with the jelly's checkpoint on a reactive plate, while that fork is in Telegraph: it's held at once, then in Idle with a 48-tick cooldown when control returns. (b) The same with that fork mid-Stab: the Stab finishes, then it holds. (c) A second reactive fork, not the checkpoint fork, mid-Telegraph at the splat: its Stab still starts on Telegraph tick 72, and it doesn't track or aim during SPLAT and REFORM. |
| R8 | Headless: a real Esc press mid-Telegraph; state and counters are frozen, then resume by exactly 1 tick. |
| R9 | Headless: every earlier suite at its pinned rate, counts equal to the baseline, plus one assertion that the Level 1 forks are `CYCLE`. |
| R10 | Headless, by reachable-state exploration. On chosen ticks (fork in Idle, Track, Telegraph, mid-Stab, mid-Retract, and held), the sampler records the fork's full state and `harmless_in(k)` for k = 0 … 200. The test then explores forward from that recorded state, one tick at a time, using a copy of the state machine's transition rules and constants. Each tick, the jelly can be in one of four input classes: absent; present outside the detection band; present inside the detection band but outside the strike band; present in the strike band. The successor states are collected, and **identical states are merged** (same state, ticks-in-state, aim count and remaining cooldown), so each tick holds a small set of reachable states. Input sequences are never enumerated. **Asserts:** (1) **soundness:** for every k where `harmless_in(k)` is true, every reachable state at k is raised; (2) **coverage:** `harmless_in(k)` is true in every known-safe case in §4.3, so an implementation that returns false everywhere fails. |
| RR | Headless, separate runs at `--fixed-fps 30` and `144`: Telegraph lasts 72 physics ticks, and 1.2 s of game time within one frame period. |
| R11 | Headless: F3 via `parse_input_event` flips visibility, and the state-trace MD5 is the same with debug on and off. **Human check:** does the view show the decision the tests assert? |
| Telegraph readability and fairness in play | **Human check only:** several runs of each Level 2 scenario. |

### 4.6 Scenarios (more than one)

1. **Single reactive fork.** Approach, linger (telegraph, then dodge or splat), and bait-then-cross during the cooldown.
2. **Two adjacent reactive forks.** Both track; staggered telegraphs make the crossing a timing decision.
3. **Respawn on a reactive checkpoint plate.** Hold, then cooldown on return, while a neighbouring fork's committed attack plays out (R7).

### 4.7 Budget

- **Agents.** The design allows up to **8 reactive forks** in a level, all tracking at once in the worst case.
- **Clock.** Decisions happen once per **physics tick** at 60 Hz.
- **Budget.** **≤ 0.02 ms (20 µs) CPU per fork per tick**, so ≤ 0.16 ms for 8 forks, about 1% of a 16.7 ms frame.
- **Measurement.** The A6 cost-script method: an empty-scene baseline, 60 warm-up frames, 300 timed frames, three repeats in three fresh processes, `--fixed-fps 60`, 8 forks with the jelly inside every detection band, debug view off.

## 5. Exercise plan

Exercise 1: Detect the jelly

* Starter provides: a greybox scene, player controls, state display, and working update loop.
* Learner writes: detection conditions and the six-consecutive-tick counter.
* Check asserts: correct detection boundaries, Telegraph after six qualifying ticks, and counter reset when the jelly leaves the strike band.
* Typical failure message: `Telegraph started after interrupted contact. Reset the counter when the jelly leaves the strike band.`

Exercise 2: Commit the attack

* Starter provides: working detection and an unfinished Telegraph countdown.
* Learner writes: the countdown and transition to Stab.
* Check asserts: Stab begins exactly 72 physics ticks after Telegraph starts, including when the jelly leaves and returns.
* Typical failure message: `Leaving range changed the attack time. Finish the committed countdown independently of detection.`

Exercise 3: Recover before attacking again

* Starter provides: working detection, Telegraph, and visual helpers.
* Learner writes: seven ticks of descent, eighteen of hold, seventeen of retract, and forty-eight of cooldown.
* Check asserts: each duration and transition, with no tracking or new Telegraph during cooldown.
* Typical failure message: `The fork reacted before its 48-tick cooldown finished. Keep it Idle until the cooldown expires.`

Use separate exercise scenarios within the starter project so unfinished earlier exercises do not block later checks. All learner stubs must parse and run.

## 6. Predicted learner challenges

* Counting rendered frames instead of physics ticks.
* Cancelling Telegraph when the jelly leaves.
* Accumulating six ticks across separate visits instead of consecutive contact.
* Entering or leaving a state one tick early.
* Assuming passing checks prove the warning feels fair.

## 7. Predicted failure cases in the implementation

1. **The telegraph isn't committed.** The fork drops back to Track or Idle when the jelly leaves mid-Telegraph, or restarts the count when it returns. *Caught by* the R3 test: the jelly leaves at Telegraph tick 30, and Stab must still start at tick 72.
2. **Decisions counted in rendered frames or `delta`, not physics ticks.** *Caught by* the RR test: at 30 and 144 fps the Telegraph must still be 72 physics ticks.
3. **Reactive behaviour leaks into Level 1.** A changed default mode, or `harmless_in` changed for `CYCLE` forks. *Caught by* R9: the earlier suites drift from their baseline counts, and the Level 1 mode assertion fails.
4. **Detection reads the jelly's position from the previous tick** (physics priority order), so transitions land 1 tick late. *Caught by* R1's "within 1 tick" assertion, with a one-tick-late control that must fail.
5. **Respawn hold applied to every reactive fork, or to none.** A non-checkpoint fork drops its committed Telegraph on a splat, or the checkpoint fork stabs during re-form. *Caught by* R7 (a) and (c).
6. **`harmless_in` says true when Stab or Retract is reachable at that tick**, for example during an attack under way or just after a Telegraph ends. *Caught by* the R10 soundness assertion at mid-Stab, mid-Retract and Telegraph. The opposite mistake, returning false everywhere, is caught by the R10 coverage assertions.

## 8. Short answers

- **Built into Godot?** No. Godot has no state-machine node for game AI, so the whole technique is our own code, and the tutorial shows all of it.
- **Which clock, and what cost?** Every physics tick, at an explicitly configured 60 per second (§4.2), through the session's existing `_advance_forks()`. That's the same clock the fixed cycle uses, and A7's tick-versus-frame distinction applies. Rendered-rate behaviour is checked separately (RR). At 8 forks the budget is ≤ 0.16 ms per tick; the cost script measures it.
- **What makes it deterministic?** The state machine uses **no randomness**: transitions depend only on integer tick counters, the jelly's position and the session state. On top of that, physics runs at 60 ticks per second (asserted), the frame rate is pinned (`--fixed-fps`), spawn positions and plate layout are fixed, and the jelly is driven by scripted key events. If jitter is ever added, it will come from a seeded `RandomNumberGenerator` per fork.
- **Headless versus learner?** Headless checks verify the observable behavior associated with objectives 1–3. They also verify that toggling the debug view does not change behavior. They cannot prove understanding. Objective 4 requires a learner to explain a trace, diagnose a mistake, and judge the warning during play. Teaching effectiveness remains predicted until a real tryout happens.

---

## Revisions

### Revision 1 — 2026-12-09 (Kiran's decisions after the inspection session, sessions/a9/01-report.md)
- Strike band widened from 100 px to 125 px (R2, R10, R11, §4.5): the jelly can stand on a plate out to 124.5 px from its centre, so 100 px left a rim spot the fork never targeted. The detection band stays 220 px; player movement and collision are unchanged.
- Level 2 entry key is L, not N: N is already mute_music (session.gd:68). On Level 1's win screen, L loads Level 2; N stays mute; Enter and every other key still replay. References to "N" in §4.1 and §4.4 mean L.
- Compatibility: Level 1's win-screen text is unchanged, because test_slice.gd:794 (`hud-text-per-state`) asserts its exact lines and the HUD's `lines()` must stay truthful. The L shortcut is not shown on screen. README.md and the tutorial document it, along with opening Level 2 directly in the editor (godot/game/level2.tscn).
- toggle_ai_debug (F3) is active in Level 2 only; Level 1 input stays as at a8.
- The cost measurement (§4.7) uses a test-only fixture with 8 reactive forks; Level 2 itself has 4.
- The 6-tick aim count includes the Idle → Track tick when the jelly is already in the strike band.
- scripts/run-test.sh replaced by Kiran with the A9 handout version (GODOT_PROJECT project path).

### Revision 2 — 2026-12-09 (Kiran's clarification after session 04, sessions/a9/04-review-bundle.txt)
- Two kinds of starter failure. Each exercise's §5 "typical failure message" is printed when its check sees that specific typical wrong answer (Exercise 1: the count accumulates across separate visits; Exercise 2: the countdown is cancelled when the jelly leaves; Exercise 3: the fork reacts before its 48-tick cooldown). Evidence: logs/a9-wrong-ex1_check_detection_60fps.log, logs/a9-wrong-ex2_check_telegraph_60fps.log, logs/a9-wrong-ex3_check_recovery_60fps.log. An untouched starter stub makes none of those mistakes, so it fails on earlier assertions, each with its own teaching message. Evidence: logs/starter_check_detection_60fps.log, logs/starter_check_telegraph_60fps.log, logs/starter_check_recovery_60fps.log. Both kinds are failures on an assertion, not script errors. No unrelated message is forced onto a stub failure.
- Provided prerequisites. Exercises 2 and 3 provide the earlier steps working, as §5 says. That provided code must not hand the learner an earlier exercise's finished answer in a form they can copy.

### Revision 3 — 2026-12-10 (authorship correction, recorded after implementation; session 14, prompts/a9/14-final-documentation-pass.md)
- Correction to "Authorship" above. The original text says §2 (the learner), §3 (learning objectives), §5 (exercise plan), §6 (predicted learner challenges) and the last answer in §8 were written by Kiran and merged with no wording changes. That claim was inaccurate: the wording of those sections was mixed, with AI drafting assistance, and Kiran reviewed and approved it. The decisions behind them (the learner, the exercise split, the objectives' targets and the predicted challenges) are Kiran's, as recorded above.
- This revision is dated 2026-12-10, after the implementation and the tutorial were built. It does not change the original text above, which stays as committed on 2026-12-09, and it does not pretend to predate the implementation.

### Revision 4 — 2026-12-10 (current objectives and exercise plan; supplied by Kiran after assistant reference drafts, after implementation; session 14)
Kiran supplied the wording below in ChatGPT after reading assistant-written reference drafts; ChatGPT assembled it into the session 14 prompt (prompts/a9/14-final-documentation-pass.md). These are assisted revisions. They replace §3 and §5 as the current objectives and exercise plan; the original §3 and §5 above stay unchanged as the historical version. The checks, values and learner stubs are unchanged.

*Written by Kiran (the objectives and exercise plan below).*

**Learning objectives (current)**
1. After the tutorial, the learner can set up detection boundaries and count consecutive contact ticks, resetting the count whenever contact breaks. → Exercise 1, check_detection.gd.
2. After the tutorial, the learner can make the warning finish after 72 physics ticks, even if the player leaves and comes back. → Exercise 2, check_telegraph.gd.
3. After the tutorial, the learner can implement the descent, hold, retraction, and cooldown stages without letting another attack start too early. → Exercise 3, check_recovery.gd.
4. After the tutorial, the learner can explain the fork's decisions using its debug display and tell the difference between tested behavior, understanding, and fairness. → All exercises, followed by explanation and playtesting.

**Exercise plan (current)**

Exercise 1 (objective 1; check_detection.gd): The starter gives you the scene, movement controls, update loop, and state display. You fill in the detection boundaries and the consecutive-contact counter. The check verifies tracking at the detection boundary, going back to Idle outside it, resetting interrupted contact, and starting Telegraph on the sixth consecutive strike-band tick.
- Typical failure message (unchanged check output): `Telegraph started after interrupted contact. Reset the counter when the jelly leaves the strike band.`

Exercise 2 (objective 2; check_telegraph.gd): A labelled scripted rig gets the fork into Telegraph without needing Exercise 1 finished. You write the countdown and the transition to Stab. The check verifies that Stab starts exactly 72 physics ticks after Telegraph, both when the jelly stays nearby and when it leaves and comes back.
- Typical failure message (unchanged check output): `Leaving range changed the attack time. Finish the committed countdown independently of detection.`

Exercise 3 (objective 3; check_recovery.gd): Scripted scaffolding supplies the earlier stages. You write the descent/hold distinction, the transition to Retract, the return to Idle, and the cooldown gate. The check verifies seven ticks down, eighteen holding, seventeen retracting, and forty-eight Idle ticks before detection resumes.
- Typical failure message (unchanged check output): `The fork reacted before its 48-tick cooldown finished. Keep it Idle until the cooldown expires.`


### Revision 5 — 2026-12-11 (documentation clarification; after implementation)
- Revision 4’s “Written by Kiran” credits the final wording Kiran supplied. Its reference to assistance describes the reference drafts he read and the assembly/insertion work; it does not claim that every part of the teaching package was unaided. The specific division of work remains recorded in SOURCES.md. Revisions 1–4 remain unchanged as history.
- The tutorial’s first-tick explanation now uses sentences Kiran already supplied in his Exercise 1 paragraph, moved without rewording. The numerical table is retained with its drafting credit. Rules, checks, values and learner stubs are unchanged.
