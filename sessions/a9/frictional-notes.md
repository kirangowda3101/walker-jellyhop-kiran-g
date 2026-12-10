# A9 frictional notes (factual record for Kiran's FRICTIONAL.md)

Drafted by Claude Code in session 04 from the prompts, the session transcripts and the commits. This file records only what each session was asked, what it did, what failed and what was decided. It gives no reasons on Kiran's behalf. FRICTIONAL.md itself is Kiran's and was not edited.

Times are the first and last timestamps in each transcript, in UTC; local time (EST) is UTC − 5 h, so all four sessions ran on the evening of 2026-12-09 local. Model `claude-opus-5-5`, Claude Code `2.1.332` (every transcript).

## Before the sessions
- `60ec18a`: CHANGE-BRIEF.md committed before the first Claude Code prompt (commit message).

## Session 01: inspect, baseline, plan
- **When:** 2026-12-10 01:42:29Z – 01:49:17Z.
- **Prompt:** `prompts/a9/01-inspect-baseline-plan.md`. **Transcript:** `sessions/a9/01-inspect-baseline-plan.jsonl`. **Report:** `sessions/a9/01-report.md`; review bundle `sessions/a9/01-review-bundle.txt`.
- **Asked:** inspect the fork, session, input and tests; run the baseline; propose a plan with no edits.
- **Did:**
  - made no repository edits;
  - ran all 26 counted and 5 supplemental earlier runs; every count matched the last recorded one (01-report.md, Part B).
- **Found:**
  - `scripts/run-test.sh` was still the A7 version;
  - `physics_ticks_per_second` was not stated in `project.godot`;
  - N was already `mute_music`;
  - R7(c) might not be reachable with real input;
  - the 100 px strike band left a standable rim spot (01-report.md, opening paragraph and "Open decisions").
- **Decided afterwards (Kiran):**
  - Revision 1 (`a145d36`): strike band 125 px, L key, Level 1 win text unchanged, F3 in Level 2 only, a test-only cost fixture, the aim count includes the Idle → Track tick;
  - the wrapper replaced with the A9 handout version (`565d257`).

## Session 02: build attempt, stopped at a gate
- **When:** 2026-12-10 02:18:42Z – 02:19:16Z.
- **Prompt:** `prompts/a9/02-build-technique-and-rule-tests.md`. **Transcript:** `sessions/a9/02-build-technique-and-rule-tests.jsonl`. **Bundle:** `sessions/a9/02-review-bundle.txt`.
- **Asked:** implement Checkpoints 1–3, with a gate: stop if an earlier test asserts the win-screen prompt.
- **Did:** stopped before editing. `godot/tests/test_slice.gd:794` (`hud-text-per-state`) asserts the exact win-screen lines (transcript line 27; report line 40). The session listed three options and edited no files.
- **Decided afterwards (Kiran):** keep the Level 1 prompt unchanged, with L not shown on screen (CHANGE-BRIEF.md Revision 1, "Compatibility").

## Session 03: build resumed (Checkpoints 1–3)
- **When:** 2026-12-10 02:26:15Z – 02:47:19Z.
- **Prompt:** `prompts/a9/03-build-resume.md`. **Transcript:** `sessions/a9/03-build-resume.jsonl`. **Bundle:** `sessions/a9/03-review-bundle.txt`.
- **Asked:** implement Checkpoints 1–3: CLAUDE.md context, the reactive fork, Level 2, the F3 debug view, and the rule tests R1–R11 and RR.
- **Did:**
  - edited `fork.gd`, `session.gd`, `slice_tuning.gd`, `project.godot` and CLAUDE.md;
  - added `level2.tscn`, `ai_debug_view.gd`, `a9_base.gd` and 12 `test_a9_*.gd`;
  - all 13 A9 runs passed; all 31 earlier runs exited 0 with baseline counts (03-review-bundle.txt, sections 2–3);
  - reached R7(c) with real input (section 4).
- **Failed along the way:**
  - "Cannot infer the type" parse errors in `test_a9_aim.gd`, `test_a9_respawn.gd` and `test_a9_level1.gd` (transcript lines 631, 678, 730); fixed with explicit types;
  - `FAIL R8-pause-frozen` (line 678), a pause-indexing error in the test; fixed by reading the span from the sampled rows (line 708);
  - details in `teach/DEBUGGING.md` A2–A3.
- **Agent's own choices, reported for review (03-review-bundle.txt, section 5):**
  - R1 crossings are asserted on the crossing tick itself;
  - the Idle entry tick is cooldown tick 0 (`cooldown_left()` reads 47);
  - `toggle_ai_debug` exists only in Level 2;
  - extra fields in the debug view;
  - no A9 test sets `test_mode`;
  - a scratch probe was written and deleted.
- **Committed afterwards (Kiran):**
  - `86dba3d`: CLAUDE.md context and explicit 60 Hz physics, "agent draft, not yet reviewed";
  - `ccdc925`: the FSM, Level 2, the F3 view and the tests, "play and debug view not yet checked by eye".

## Session 04: review, cost, teaching projects, evidence (this session)
- **When:** started 2026-12-10 03:15:22Z (transcript `sessions/a9/04-review-cost-teach-evidence.jsonl`).
- **Prompt:** `prompts/a9/04-review-cost-teach-evidence.md`.
- **Asked:** review the committed tests (Part 1); measure CPU cost (Part 2); build `teach/solution` and `teach/starter` with byte-identical checks (Part 3); write the evidence and documents (Part 4); list what is left (Part 5).
- **Did:**
  - **Part 1:**
    - `git diff 0e349ea --stat -- godot/tests/` lists only the 13 new files;
    - the grep for forbidden calls and assignments found only harness-internal definitions and local variables;
    - found that the rule tests compared against the implementation's own tuning constants, and added `brief-values-pinned` to `a9_base.gd`;
    - reran the 13 A9 runs: all pass, each with one more check (transcript line 421);
    - a temporary 200 px mutation failed the pin, then the file was restored (line 427);
    - game code was not changed, so the earlier suites were not rerun.
  - **Part 2:**
    - wrote `cost_ai.gd` and `cost_ai_fixture.gd`;
    - the first run failed its own conditions: a SCRIPT ERROR from freeing a node inside a loop, and engine monitors reading 0 (line 441; probe at line 543); see `teach/DEBUGGING.md` B2–B3;
    - after the fix, three fresh-process runs passed (line 581);
    - per-fork cost was 0.00742–0.01015 ms against the 0.02 ms budget.
  - **Part 3:**
    - built both projects;
    - the solution passes all three checks (line 765 for the last);
    - the starter fails all three on assertions, with exit 1 and no SCRIPT ERROR;
    - each of the three typical wrong answers fails with its §5 message word for word (line 799 and the logs in `teach/DEBUGGING.md` C1–C3).
  - **Tool event:** a shell command containing `rm -rf` of the `/tmp/a9-wrong-exN` folders was blocked by Claude Code's built-in safety check (line 788). The folders did not exist yet; the command was rerun without the removal.
- **Agent's own choices:** listed in the session's final report, "Minor compatibility choices".
