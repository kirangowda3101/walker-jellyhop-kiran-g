Read CLAUDE.md first, then CHANGE-BRIEF.md (committed at 60ec18a). The implementation specification in CHANGE-BRIEF.md §4 is the contract for this assignment. This session inspects, runs the existing checks, and plans. Change nothing.

Rules for this session:
- Do not edit, create, move or delete any file in the repository, and do not run git add, commit, checkout, stash, reset or clean. The many untracked files under evidence/, sessions/, youtube/ and godot/tests/*.uid stay exactly as they are.
- Running the existing tests will write new files under evidence/ and logs/. That is expected. List every new file the runs created at the end, and touch nothing else.
- Use Godot 4 API for the version CLAUDE.md names. If you are unsure whether something exists in that version, say so instead of guessing.
- Report only what you actually observed. If a command is refused or fails, show the real error and say the result is missing. Do not fill in "expected output".

## Part A — Inspect (file and line references for every claim)

1. Environment: `godot --version`, the renderer setting, and whether project.godot sets `physics/common/physics_ticks_per_second` explicitly (quote the line or say it is absent). Also `max_physics_steps_per_frame`, if it is set.
2. scripts/run-test.sh: show its current contents. Does it match the A9 version (GODOT_PROJECT project path, logs named `<project>_<test>_<rate>.log`, SCRIPT ERROR / SHADER ERROR / "Failed loading resource" forcing exit 1)? List the differences. Does `timeout` resolve on this Mac (`command -v timeout gtimeout`)?
3. The forks today: in godot/features/fork/fork.gd and godot/game/session.gd, where the fork is created and advanced, where the splat calls hold_raised() and where control return calls restart_at_safe(), the physics priorities of the player, the session and the forks, and exactly where the jelly's position is readable (node, property, whether the position is the bottom-centre anchor). Confirm whether harmless_in(), phase(), warning() and is_warning() are free of side effects.
4. Level building: how session.gd builds the plates, sauce, forks, dome and checkpoints from slice_tuning.gd, and what would have to become a parameter so `Game.new()` with no argument stays Level 1 exactly while `level = 2` builds a different layout.
5. Win screen and flow: how the WIN state and "press any key to play again" handle keys, and whether any existing test presses N (or any key) on the win screen. Grep every test and helper for the keys they send.
6. Input map: the existing actions in project.godot, and whether F3 or N is already bound.
7. Tests: list every file in godot/tests/, which ones are runnable suites and which are helpers or capture tools, how each builds the game, and the frame rate(s) each is pinned to according to CLAUDE.md and the last TEST-REPORT.md. List every caller of harmless_in() and which level and fork mode it would see after the change.
8. Cost: find the A6 cost script (the empty-scene baseline, 60 warm-up frames, 300 timed frames, 3 repeats in fresh processes) and say how it could be reused for 8 reactive forks.

## Part B — Baseline

Run every runnable existing suite through `./scripts/run-test.sh <test>.gd 60`. Also run it at any other rate that CLAUDE.md or TEST-REPORT.md pins it to. For each run, report the command, the exit code, the summary line with its counts (checks and failures, or PASS and FAIL), and the log path. Then compare the counts with the last recorded counts in TEST-REPORT.md and flag any difference. Do not fix anything that fails. Report it.

## Part C — Plan (do not implement)

Propose the smallest plan that meets CHANGE-BRIEF.md §4. Split it into approval checkpoints that can each be implemented in one batch:

- **Checkpoint 1, context.** The exact text you would add to CLAUDE.md: a "Project context" section with the exact check commands for the game, teach/starter and teach/solution (each with a file reference), and an "Ownership" line saying that the tutorial's prose (teach/TUTORIAL.md) and the learning objectives in CHANGE-BRIEF.md are Kiran's and that agents do not edit them. Also the scripts/run-test.sh update, if one is needed, and the explicit physics_ticks_per_second line in project.godot.
- **Checkpoint 2, the technique in the game.** The REACTIVE mode in fork.gd behind the same method names, with CYCLE unchanged. The reactive state machine and its tuning block, the ai_event signal (REACTIVE only), the level parameter and the Level 2 layout, the Level 2 scene and the N key on Level 1's win screen, and the debug view on the input action toggle_ai_debug (F3). Propose a concrete Level 2 layout (plate count, gaps, sauce, which forks are reactive, checkpoints) that gives the three scenarios in §4.6, and check that the 220 px detection band and 100 px strike band behave sensibly on that layout. Say how the fork reads the jelly's position without writing anything, and on which physics priority, so that R1's "within 1 tick" holds.
- **Checkpoint 3, rule tests.** One headless test per rule R1–R11 plus RR. For each: the file name, which rule each assertion covers, how it drives the jelly with Input.parse_input_event through the real loop, the 60 Hz precondition assertion, and the control that must fail (for example, R1's one-tick-late control). No test may call advance() or any decision or transition function, or write fork, jelly or session state; read-only queries are allowed. For R10, describe the reachable-state exploration (four jelly input classes, identical states merged each tick), the soundness assertion and the known-safe coverage assertions.
- **Checkpoint 4, cost.** The cost script for 8 reactive forks, debug view off, and how per-fork cost is computed against the 0.02 ms per tick budget.
- **Checkpoint 5, teaching projects (outline only).** The teach/solution/ and teach/starter/ layout as standalone Godot projects with greybox shapes, one scene per exercise scenario so an unfinished earlier exercise does not block a later check, where the learner's stubs go so they parse and run, and how check_detection.gd, check_telegraph.gd and check_recovery.gd would fail on the starter on an assertion (never a script error) with the failure messages in CHANGE-BRIEF.md §5.

For every checkpoint, also list the files it adds or changes, the earlier behaviour it must not change, and what only a human at a screen can check.

## Report format

End with one report in this order: Part A findings with file:line references; the Part B baseline table; the Part C plan with its checkpoints; the open decisions that affect scope, requirements or gameplay (keep this list short); and the list of new files your test runs created. Then stop.
