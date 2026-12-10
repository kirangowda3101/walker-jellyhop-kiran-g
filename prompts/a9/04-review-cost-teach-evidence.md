Read CLAUDE.md first, then CHANGE-BRIEF.md (including Revision 1), sessions/a9/01-report.md (the baseline) and sessions/a9/03-review-bundle.txt (your previous report). The Checkpoint 1–3 work is committed. This session does five parts in one batch.

**Standing rule.** When you hit a minor compatibility issue, choose the smallest solution that preserves existing behaviour, note it, and continue. Stop only for a genuine requirement conflict with CHANGE-BRIEF.md, or a blocker you cannot resolve. Never satisfy a check by hiding something from what it observes.

## Part 1 — Review the committed implementation and tests (read first, then fix only real defects)

1. **Earlier tests unchanged.** Run `git diff 0e349ea --stat -- godot/tests/`. It must list only new files (a9_base.gd, test_a9_*.gd). Show the output.
2. **The real loop and read-only queries only.** Grep godot/tests/a9_base.gd and every test_a9_*.gd for:
   - calls to `advance(`, `hold_raised(`, `restart_at_safe(`, `reset_cycle(`, `_apply(`, `_physics_process(`, `_process(`;
   - any assignment to fork, jelly, player or session state (for example `.t =`, `.state =`, `.position =`, `.velocity =`, `level =`, `held =`, `test_mode =`).

   For every hit, give file:line and say whether it is allowed (a sampler's own fields, local test variables) or a violation. Confirm that every test moves the jelly only through `Input.parse_input_event` and the engine's own loop.
3. **No weakened assertions.** Make a table of every rule assertion with its expected value and tolerance. The numbers to check against are 220, 125, 6, 72, 7, 18, 17, 48, (k+1)/72, the 60 Hz precondition, and RR's one-frame-period tolerance. Flag anything looser than CHANGE-BRIEF.md and Revision 1.
4. If you find a real defect, fix the new code or the new test (never an earlier test). Then rerun the affected A9 tests, and every earlier suite if game code changed. Otherwise do not rerun the earlier suites; the committed logs are the baseline evidence.

## Part 2 — CPU cost (CHANGE-BRIEF.md §4.7, Revision 1)

- Write `godot/tests/cost_ai.gd`, reusing the method of `godot/tests/cost_effects.gd`.
- **Three cases:**
  - `empty`: an empty scene, the baseline;
  - `forks_off`: a test-only fixture with the plates and the jelly but no forks;
  - `forks_8`: the same fixture with 8 REACTIVE forks, the jelly inside every detection band, the debug view off.
- **Method:** 60 warm-up frames, then 300 timed frames per case. Measure CPU time of the frame's physics work the way cost_effects.gd does, and say exactly what is timed.
- **Three fresh processes.** Run it 3 times, each a separate `./scripts/run-test.sh cost_ai.gd 60 300` call.
  - Each run writes its own timestamped `evidence/cost-ai-<ts>.json`.
  - After each run, copy the log to `logs/godot_cost_ai_60fps_run<N>.log`, because the wrapper overwrites its log.
- **Report:**
  - `sysctl -n machdep.cpu.brand_string`;
  - the per-case means;
  - per-fork cost = (forks_8 − forks_off) / 8 for each run, with the spread across runs;
  - the verdict against 0.02 ms per fork per tick.

  Use "meets budget" only if every run is under it. Use "not resolved" if the difference sits inside the spread. Do not round a miss into a pass.

## Part 3 — Teaching projects (CHANGE-BRIEF.md §5 is the contract; it is Kiran's text, do not edit it)

**Layout.**
- Build `teach/solution/` first, then `teach/starter/` from it. Each is a standalone Godot 4.7 project with its own project.godot (Compatibility renderer, `physics/common/physics_ticks_per_second=60` stated) and no `res://` path or file outside its own folder.
- Use greybox shapes only (ColorRect, Polygon2D, `_draw`). No art from the game.
- Make one scene per exercise: ex1 detect, ex2 commit, ex3 recover. Each is independent, so an unfinished earlier exercise never blocks a later check. Ex2 provides working detection; ex3 provides working detection and Telegraph.
- Put the learner's code in one clearly marked stub file per exercise. In the starter, each stub parses and runs and does nothing useful (it stays in the current state, with counters at 0). Never put solution code in the starter.

**Checks.**
- Write `tests/check_detection.gd`, `tests/check_telegraph.gd` and `tests/check_recovery.gd` as **byte-identical files** in both projects. Prove it with `cmp`.
- Each check:
  - asserts `Engine.physics_ticks_per_second == 60` first;
  - loads only its own scene and drives the greybox jelly with `Input.parse_input_event` through the real loop;
  - never calls the learner's decision function directly;
  - prints one PASS/FAIL line per assertion, and on failure prints the matching failure message from CHANGE-BRIEF.md §5 word for word;
  - exits 1 on any failure.
- Use detection 220, strike 125, 6 consecutive ticks, Telegraph 72, Stab 7 + 18, Retract 17, cooldown 48.

**Runs.**
- Import each project once with `godot --headless --path teach/<project> --import`.
- Then run all three checks against both projects:
  - `GODOT_PROJECT=teach/solution ./scripts/run-test.sh <check>.gd 60`: every check must PASS;
  - `GODOT_PROJECT=teach/starter ./scripts/run-test.sh <check>.gd 60`: every check must FAIL on an assertion, with exit 1, the teaching message printed, and no SCRIPT ERROR, SHADER ERROR or "Failed loading resource" in the log. A script error is a failure for the wrong reason; fix the starter until it fails for the right reason.

**Typical wrong answers.** For each exercise, copy teach/solution to /tmp/a9-wrong-exN/ and put in the typical wrong answer from §5:
- ex1: the count builds up across separate visits;
- ex2: the countdown is cancelled or restarted when the jelly leaves range;
- ex3: the fork reacts before its cooldown is over.

Run the check with `GODOT_PROJECT=/tmp/a9-wrong-exN`. Show that it fails with exactly the §5 message. Report the real output; it goes into the tutorial and DEBUGGING.md.

Add `teach/*/.godot/` to .gitignore if it isn't covered already.

## Part 4 — Evidence and documentation

- **CLAUDE.md:** update the "Project context (A9)" commands so they match what actually ran (game, teach/starter, teach/solution, cost_ai), each with a file reference. Do not touch the Ownership lines.
- **teach/LICENSE:** the MIT licence, copyright 2026 Kiran Gowda, covering everything in teach/.
- **SOURCES.md:** add an A9 section covering:
  - tools: Godot 4.7.2 and Claude Code, with the model taken from the session logs;
  - assets: the teach/ projects use only code-drawn greybox shapes, with no third-party assets;
  - what AI produced (the implementation, tests, cost script, starter and solution projects, CLAUDE.md drafts, the brief's §1, §4 and §7 drafted with Claude on claude.ai);
  - what Kiran wrote or decided (§2, §3, §5, §6 and the last answer in §8, Revision 1's decisions, the wrapper replacement);
  - a "Commercial-game claims" line: none yet.
- **teach/DEBUGGING.md (draft):** only failures that actually happened, each with the symptom, the check output or observation that revealed it, the fix, and a source (session .jsonl and the step, or log:line). Candidates, include only those you can cite:
  - session 02 stopped at the win-prompt gate (test_slice.gd:794);
  - the R8 pause-indexing off-by-one in the test;
  - the R1 "within 1 tick" being too loose to catch a one-tick-late bug;
  - the meaning of the cooldown count;
  - anything that failed while building teach/ in this session;
  - the three typical-wrong-answer runs.

  Head it "Draft by Claude Code from session logs; Kiran's review: PENDING. Tryout entries: PENDING."
- **sessions/a9/frictional-notes.md:** a factual, timestamped list of what each A9 session was asked, what it did, what failed and what was decided. Cite the prompts/a9/ file and sessions/a9/ file for each. Do **not** edit FRICTIONAL.md; that is Kiran's log, and he will write it from these notes.
- **TEST-REPORT.md:** add an A9 section with the source revision (`git log -1 --format=%h`), the Godot version and the renderer. Include:
  - the baseline counts before and after (from 01-report.md and 03-review-bundle.txt);
  - each A9 rule test's result and mode;
  - the cost result against the budget;
  - every exercise check against the starter (FAIL, with its message) and the solution (PASS), with log paths;
  - the human-check rows (debug view in play, in play in every scenario, fresh-clone walkthrough, tryout) marked **PENDING**, with no result filled in.
- **README.md:** add an A9 section:
  - what this assignment added;
  - how to open Level 2 directly (`godot/game/level2.tscn`, F6) and the L shortcut on Level 1's win screen (not shown on screen, by design);
  - F3 toggling the AI debug view in Level 2;
  - how to open and check teach/starter and teach/solution;
  - known limitations;
  - "Film: PENDING".

  Keep the existing README content.

## Part 5 — What's left

Write `sessions/a9/04-outstanding.md`. List every remaining requirement of the assignment with its owner (Kiran or Claude Code) and status:
- the human checks;
- teach/TUTORIAL.md (Kiran's prose: theory, progression, one section per exercise with its exact command, diagrams, a challenge);
- Kiran's review of DEBUGGING.md;
- the fresh-clone walkthrough;
- the real tryout;
- teach/REPORT.md;
- FRICTIONAL.md;
- the film (Brutalist godot-walkthrough and show-tell, Explain → Show → Try, at most 15 minutes, 4K landscape, the media SHA-256);
- SUBMISSION.md;
- tag a9;
- the fresh-clone verification of the tag.

Mark nothing as done that wasn't done.

## Rules

- Never edit, weaken or delete an earlier test or an expected value.
- Do not edit scripts/run-test.sh, AGENTS.md, FRICTIONAL.md, CHANGE-BRIEF.md, or the shader, effects or animation files. Do not create teach/TUTORIAL.md or teach/REPORT.md; they are Kiran's.
- Do not touch existing untracked files under evidence/, sessions/ (other than the new notes files named above), youtube/ or *.uid.
- Do not run git add, commit, checkout, stash, reset or clean.
- Use the Godot 4.7 API. If unsure, say so and check; do not guess.
- Report only what you observed, with the real output. Never write "expected output" in place of a run.

## Final report, in this order

1. Part 1 review findings, with any fixes and reruns.
2. The cost table and verdict.
3. The exercise-check table: check × project → exit code, the PASS/FAIL line counts, the failure message shown, the log path; plus the three wrong-answer runs.
4. The files added or changed (`git status --short`, excluding pre-existing untracked evidence, sessions and youtube files), and `git diff --stat`.
5. Anything still PENDING and who owns it (a short summary of 04-outstanding.md).
6. Minor compatibility choices made under the standing rule.

Then stop.
