Read CLAUDE.md first, then CHANGE-BRIEF.md (the contract) and sessions/a9/01-report.md (your own inspection, baseline and plan from the previous session). This session implements plan Checkpoints 1, 2 and 3 in one batch. Kiran has approved the plan with the decisions below.

This resumes the batch from prompts/a9/02-build-technique-and-rule-tests.md. That session stopped before editing because test_slice.gd:794 (`hud-text-per-state`) asserts the exact Level 1 win-screen lines. Kiran has decided (decision 2 below): the Level 1 win-screen text stays exactly as it is.

**Standing rule for this session.** When you hit a minor compatibility issue (new code would change something an earlier test observes, and a smaller solution keeps the existing behaviour), choose the smallest solution that preserves existing behaviour, note it in the report, and carry on. Stop only for a genuine requirement conflict with CHANGE-BRIEF.md, or a blocker you cannot resolve. Never satisfy a test by hiding something from what it observes. For example, `hud.lines()` must keep listing everything the HUD shows.

## Approved decisions (Kiran, 2026-12-09)

1. **Strike band = 125 px**, not 100. It covers the whole standable plate (124.5 px from the centre). The detection band stays 220 px. Player movement and collision are unchanged. Use 125 consistently: the tuning block, R2, the debug view, the R10 model, and the rule tests.
2. **Level 2 key = L**, on Level 1's win screen once the prompt is shown. N stays mute_music. Enter, Space and every other key keep replaying exactly as at a8. **The Level 1 win-screen text stays exactly as it is.** No new HUD text anywhere in Level 1, and `hud.lines()` stays truthful. You already confirmed that no earlier test presses L. The shortcut and how to open level2.tscn in the editor will be documented in README.md and the tutorial later. Do not write either now; teach/TUTORIAL.md is Kiran's.
3. **F3 / toggle_ai_debug works in Level 2 only.** Level 1's input handling stays exactly as at a8, including F3 counting as "any key" there.
4. **Cost fixture:** a test-only layout with 8 reactive forks is fine. That is Checkpoint 4, a later session. Do not build it now.
5. **The 6-tick aim count includes the Idle → Track tick** when the jelly is already in the strike band on that tick.
6. **R7(c):** set up a deterministic scripted-input route for it (pinned --fixed-fps 60, so a route that works once works every time). If no route works after reasonable attempts, implement and pass R7(a) and R7(b), leave R7(c) out of the test, and report the routes you tried with their observed tick counts. Do not reword or weaken the rule. That is Kiran's decision.
7. **The wrapper** is now the A9 version, with GODOT_PROJECT and logs named logs/<project>_<test>_<rate>.log. Kiran replaced it himself. Never edit scripts/run-test.sh.

## Work, in this order

**A. Brief revision.** In CHANGE-BRIEF.md, replace the line "(none yet)" under "## Revisions" with exactly the text between the markers below. Change nothing else in CHANGE-BRIEF.md.

<<<REVISION
### Revision 1 — 2026-12-09 (Kiran's decisions after the inspection session, sessions/a9/01-report.md)
- Strike band widened from 100 px to 125 px (R2, R10, R11, §4.5): the jelly can stand on a plate out to 124.5 px from its centre, so 100 px left a rim spot the fork never targeted. The detection band stays 220 px; player movement and collision are unchanged.
- Level 2 entry key is L, not N: N is already mute_music (session.gd:68). On Level 1's win screen, L loads Level 2; N stays mute; Enter and every other key still replay. References to "N" in §4.1 and §4.4 mean L.
- Compatibility: Level 1's win-screen text is unchanged, because test_slice.gd:794 (`hud-text-per-state`) asserts its exact lines and the HUD's `lines()` must stay truthful. The L shortcut is not shown on screen. README.md and the tutorial document it, along with opening Level 2 directly in the editor (godot/game/level2.tscn).
- toggle_ai_debug (F3) is active in Level 2 only; Level 1 input stays as at a8.
- The cost measurement (§4.7) uses a test-only fixture with 8 reactive forks; Level 2 itself has 4.
- The 6-tick aim count includes the Idle → Track tick when the jelly is already in the strike band.
- scripts/run-test.sh replaced by Kiran with the A9 handout version (GODOT_PROJECT project path).
REVISION>>>

**B. Checkpoint 1, context.**
- Add the "Project context (A9)" and "Ownership (A9)" sections to CLAUDE.md, as in your plan. Use the real command form `GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_detection.gd 60`, and give each command a file reference. Change nothing else in CLAUDE.md.
- Add `[physics]` with `common/physics_ticks_per_second=60` to godot/project.godot.

**C. Checkpoint 2, the technique in the game.** Implement it as in your plan, with the decisions above:
- REACTIVE mode in fork.gd, with the CYCLE path byte-for-byte unchanged in behaviour;
- the tuning block (additions only to slice_tuning.gd);
- the ai_event signal, on the REACTIVE path only;
- the read-only getters;
- reactive `harmless_in` per CHANGE-BRIEF.md §4.3 (conservative; true only inside known-safe windows);
- `level` on session.gd (default 1 = Level 1 exactly) and the Level 2 layout;
- godot/game/level2.tscn;
- the L key, with no change to any Level 1 HUD text;
- the debug view (F3, Level 2 only).

Do not touch the shader, effects or animation files. Keep test_a7_visual_structure.gd's scan in mind, so new scripts must not name the visual nodes.

**D. Checkpoint 3, rule tests.** The 12 test_a9_*.gd files from your plan, with these rules:
- every test asserts `Engine.physics_ticks_per_second == 60` first;
- the jelly is driven only by `Input.parse_input_event` through the real loop;
- the sampler runs at physics priority 1000;
- read-only queries only; never call advance, hold_raised, restart_at_safe or reset_cycle, and never assign fork, jelly or session state;
- tests build Level 2 by instantiating level2.tscn.

Each test prints one PASS/FAIL line per assertion and exits 1 on any failure. Include the controls your plan lists. For R10: reachable-state exploration with the four jelly input classes and identical states merged per tick, the soundness assertion, the coverage assertions for every known-safe row in §4.3, and the false-everywhere mutation control.

**E. Run everything** through the wrapper and show the real output:
- every test_a9_* at 60, and test_a9_rates at 30 and at 144;
- then every earlier suite and supplemental run from your baseline table, at the same rates.

Compare every earlier count with the baseline in sessions/a9/01-report.md. Grep every new log for SHADER ERROR, SCRIPT ERROR and "Failed loading resource".

## Rules

- Never edit, weaken or delete an earlier test, and never change an expected value to get a pass. If an earlier suite's count changes or it fails, find the cause in the new code and fix the new code. If you cannot, stop and report.
- Do not edit scripts/run-test.sh, AGENTS.md, the shader, effects or animation files, or any learner-owned text (CHANGE-BRIEF.md §2, §3, §5, §6 and the last answer in §8; teach/TUTORIAL.md).
- Do not touch the untracked files under evidence/, sessions/, youtube/ or godot/tests/*.uid. New evidence and log files from runs are expected; list them.
- Do not run git add, commit, checkout, stash, reset or clean. Do not commit.
- Use the Godot 4.7 API. If you are unsure something exists, say so and check the class reference rather than guessing.
- Report only what you observed. If a command is refused or fails, show the real error. Never write an "expected output" table in place of a run.

## Final report, in this order

1. `git status --short` (tracked changes only) and `git diff --stat`.
2. A table of every test_a9_* run: command, exit code, the summary line with its counts, the log path, and which rule each covers.
3. A table of every earlier suite: count now against the baseline. All must match.
4. R7(c): reached or not, and the routes and tick counts if not.
5. Any place the implementation departs from CHANGE-BRIEF.md and Revision 1, with the reason, and every minor compatibility choice you made under the standing rule.
6. What only a human at a screen can check now (debug view, Telegraph readability, bait-and-cross, the L key from the win screen), with the exact steps to check each in the editor.
7. New files created by test runs.

Then stop.
