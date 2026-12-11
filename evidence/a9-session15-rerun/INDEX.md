# Session 15 rerun logs: index (A9)

Written by Claude Code in session 16 (`prompts/a9/16-finalize-docs.md`), 2026-12-11, from the log files on disk. No test was run in session 16. The summary lines below were copied from the logs by script, with no edits. The session 15 results table is in `sessions/a9/15-final-approval.md`, section D, and TEST-REPORT.md has the dated summary line ("Session 15 rerun after the interrupted session 14").

- **Runs:** 53 = 31 earlier runs (26 counted, plus 5 supplemental: `cost_effects`, `check_lifecycle_peak` and `probe_a7_entry_order` at 30, 60 and 144), 13 A9 rule runs, 3 `cost_ai.gd` runs and 6 teach checks. Every log was written on 2026-12-11 between 00:03:10 and 00:04:04 (file modification times). **Missing logs: none.** Each expected run has its log at the path shown.
- **Where they are kept:**
  - **Tracked logs** stay in `logs/`, and the commit driver commits them in place. 20 of them were rewritten by the reruns ("tracked, rewritten" below). Per `sessions/a9/15-final-approval.md`, section B, only the exit-time leak lines, one object ID in `godot_test_slice_60fps.log`, and the cost timing figures differ. The other 30 tracked logs came out byte-identical to the committed ones. Section B says "21 tracked logs"; `git diff --name-only -- logs` lists 20 in session 16.
  - **Untracked logs:** `logs/godot_cost_ai_60fps_s15_run{1,2,3}.log` are copied here byte for byte (SHA-256 below), because `logs/` is not changed by session 16.
- **Wrapper log for the last cost run:** `logs/godot_cost_ai_60fps.log` (tracked, rewritten) is that run's wrapper output. It is byte-identical to `godot_cost_ai_60fps_s15_run3.log` (SHA-256 `4badf169…f613833`).
- **Cost, per fork per tick** (line 12 of each run log; budget 0.02 ms): run 1 +0.00925 ms, run 2 +0.00895 ms, run 3 +0.01001 ms. Evidence JSON written by the runs: `evidence/cost-ai-1796965442.31602.json`, `evidence/cost-ai-1796965442.87834.json` and `evidence/cost-ai-1796965443.43657.json`. These stay outside this folder and are not committed by the session 16 manifest.

## Copies in this folder

| File | Source | SHA-256 (source and copy identical) |
|---|---|---|
| `godot_cost_ai_60fps_s15_run1.log` | `logs/godot_cost_ai_60fps_s15_run1.log` (untracked) | `27d2f70312089072ca5060a27b122c54b779aa43a597eaa65b552cf2ff6e950d` |
| `godot_cost_ai_60fps_s15_run2.log` | `logs/godot_cost_ai_60fps_s15_run2.log` (untracked) | `47365ebdcca21d10dde33d7e77ebae93f455a12b613c6c6ab53c7068a8b50ce6` |
| `godot_cost_ai_60fps_s15_run3.log` | `logs/godot_cost_ai_60fps_s15_run3.log` (untracked) | `4badf1691d49118c9c75825fe61987071de364ae7b4849ef5fe91d0f4f613833` |

## Every session 15 rerun log

The final result line is the suite's summary line (for the teach checks, the summary line and the `RESULT:` line). Its line number is in the log.

| Log | Project | Test | Rate | Kind | Git status (session 16) | Final result line |
|---|---|---|---|---|---|---|
| `logs/godot_test_game_60fps.log` | godot | test_game | 60 fps | counted | tracked, rewritten (in place) | line 28: `WALKER TESTS: 25 checks / 0 failures` |
| `logs/godot_test_slice_60fps.log` | godot | test_slice | 60 fps | counted | tracked, rewritten (in place) | line 64: `SLICE TESTS: 61 checks / 0 failures` |
| `logs/godot_test_keyboard_60fps.log` | godot | test_keyboard | 60 fps | counted | tracked, byte-identical to committed | line 15: `KEYBOARD TESTS: 12 checks / 0 failures` |
| `logs/godot_test_a3_assets_60fps.log` | godot | test_a3_assets | 60 fps | counted | tracked, byte-identical to committed | line 45: `A3 ASSET CHECKS: 36 checks / 0 failures` |
| `logs/godot_test_fork_warning_30fps.log` | godot | test_fork_warning | 30 fps | counted | tracked, rewritten (in place) | line 33: `FORK WARNING TESTS: 29 checks / 0 failures` |
| `logs/godot_test_fork_warning_60fps.log` | godot | test_fork_warning | 60 fps | counted | tracked, rewritten (in place) | line 33: `FORK WARNING TESTS: 29 checks / 0 failures` |
| `logs/godot_test_fork_warning_144fps.log` | godot | test_fork_warning | 144 fps | counted | tracked, rewritten (in place) | line 33: `FORK WARNING TESTS: 29 checks / 0 failures` |
| `logs/godot_test_materials_30fps.log` | godot | test_materials | 30 fps | counted | tracked, byte-identical to committed | line 146: `MATERIAL CHECKS: 108 checks / 0 failures` |
| `logs/godot_test_materials_60fps.log` | godot | test_materials | 60 fps | counted | tracked, byte-identical to committed | line 146: `MATERIAL CHECKS: 108 checks / 0 failures` |
| `logs/godot_test_materials_144fps.log` | godot | test_materials | 144 fps | counted | tracked, byte-identical to committed | line 146: `MATERIAL CHECKS: 108 checks / 0 failures` |
| `logs/godot_test_land_puff_config_60fps.log` | godot | test_land_puff_config | 60 fps | counted | tracked, byte-identical to committed | line 54: `LAND PUFF CONFIG: 51 checks / 0 failures` |
| `logs/godot_test_land_puff_state_60fps.log` | godot | test_land_puff_state | 60 fps | counted | tracked, rewritten (in place) | line 28: `LAND PUFF STATE TESTS: 24 checks / 0 failures` |
| `logs/godot_test_dome_glints_config_60fps.log` | godot | test_dome_glints_config | 60 fps | counted | tracked, byte-identical to committed | line 48: `DOME GLINTS CONFIG: 45 checks / 0 failures` |
| `logs/godot_test_dome_glints_state_60fps.log` | godot | test_dome_glints_state | 60 fps | counted | tracked, rewritten (in place) | line 30: `DOME GLINTS STATE TESTS: 27 checks / 0 failures` |
| `logs/godot_test_a7_pins_30fps.log` | godot | test_a7_pins | 30 fps | counted | tracked, rewritten (in place) | line 3727: `A7 PINS: 31 checks / 0 failures` |
| `logs/godot_test_a7_pins_60fps.log` | godot | test_a7_pins | 60 fps | counted | tracked, byte-identical to committed | line 3727: `A7 PINS: 31 checks / 0 failures` |
| `logs/godot_test_a7_pins_144fps.log` | godot | test_a7_pins | 144 fps | counted | tracked, byte-identical to committed | line 3727: `A7 PINS: 31 checks / 0 failures` |
| `logs/godot_test_a7_scoot_readback_60fps.log` | godot | test_a7_scoot_readback | 60 fps | counted | tracked, byte-identical to committed | line 67: `A7 SCOOT READBACK: 62 checks / 0 failures` |
| `logs/godot_test_a7_land_readback_60fps.log` | godot | test_a7_land_readback | 60 fps | counted | tracked, byte-identical to committed | line 144: `A7 LAND READBACK: 135 checks / 0 failures` |
| `logs/godot_test_a7_visual_structure_60fps.log` | godot | test_a7_visual_structure | 60 fps | counted | tracked, byte-identical to committed | line 33: `A7 VISUAL STRUCTURE: 29 checks / 0 failures` |
| `logs/godot_test_a7_visual_state_30fps.log` | godot | test_a7_visual_state | 30 fps | counted | tracked, rewritten (in place) | line 6162: `A7 VISUAL STATE: 132 checks / 0 failures` |
| `logs/godot_test_a7_visual_state_60fps.log` | godot | test_a7_visual_state | 60 fps | counted | tracked, rewritten (in place) | line 6162: `A7 VISUAL STATE: 132 checks / 0 failures` |
| `logs/godot_test_a7_visual_state_144fps.log` | godot | test_a7_visual_state | 144 fps | counted | tracked, rewritten (in place) | line 6162: `A7 VISUAL STATE: 132 checks / 0 failures` |
| `logs/godot_test_a7_edges_30fps.log` | godot | test_a7_edges | 30 fps | counted | tracked, byte-identical to committed | line 4612: `A7 EDGES: 397 checks / 0 failures` |
| `logs/godot_test_a7_edges_60fps.log` | godot | test_a7_edges | 60 fps | counted | tracked, byte-identical to committed | line 4612: `A7 EDGES: 397 checks / 0 failures` |
| `logs/godot_test_a7_edges_144fps.log` | godot | test_a7_edges | 144 fps | counted | tracked, rewritten (in place) | line 4612: `A7 EDGES: 397 checks / 0 failures` |
| `logs/godot_cost_effects_60fps.log` | godot | cost_effects | 60 fps | supplemental | tracked, rewritten (in place) | line 28: `COST EFFECTS: 5 cases x 5 rounds x 300 frames; control separates: true` |
| `logs/godot_check_lifecycle_peak_60fps.log` | godot | check_lifecycle_peak | 60 fps | supplemental | tracked, rewritten (in place) | line 7: `PEAK created during counted frames: 24 \| left the tree during counted frames: 24` |
| `logs/godot_probe_a7_entry_order_30fps.log` | godot | probe_a7_entry_order | 30 fps | supplemental | tracked, byte-identical to committed | line 5532: `A7 PROBE: 96 runs, 3033 ticks logged` |
| `logs/godot_probe_a7_entry_order_60fps.log` | godot | probe_a7_entry_order | 60 fps | supplemental | tracked, byte-identical to committed | line 5532: `A7 PROBE: 96 runs, 3033 ticks logged` |
| `logs/godot_probe_a7_entry_order_144fps.log` | godot | probe_a7_entry_order | 144 fps | supplemental | tracked, byte-identical to committed | line 5532: `A7 PROBE: 96 runs, 3033 ticks logged` |
| `logs/godot_test_a9_detection_60fps.log` | godot | test_a9_detection | 60 fps | counted | tracked, byte-identical to committed | line 267: `A9 DETECTION: 10 checks / 0 failures` |
| `logs/godot_test_a9_aim_60fps.log` | godot | test_a9_aim | 60 fps | counted | tracked, byte-identical to committed | line 175: `A9 AIM: 7 checks / 0 failures` |
| `logs/godot_test_a9_commit_60fps.log` | godot | test_a9_commit | 60 fps | counted | tracked, rewritten (in place) | line 667: `A9 COMMIT: 20 checks / 0 failures` |
| `logs/godot_test_a9_strike_60fps.log` | godot | test_a9_strike | 60 fps | counted | tracked, byte-identical to committed | line 393: `A9 STRIKE: 18 checks / 0 failures` |
| `logs/godot_test_a9_cooldown_60fps.log` | godot | test_a9_cooldown | 60 fps | counted | tracked, rewritten (in place) | line 258: `A9 COOLDOWN: 9 checks / 0 failures` |
| `logs/godot_test_a9_events_60fps.log` | godot | test_a9_events | 60 fps | counted | tracked, byte-identical to committed | line 1305: `A9 EVENTS: 33 checks / 0 failures` |
| `logs/godot_test_a9_respawn_60fps.log` | godot | test_a9_respawn | 60 fps | counted | tracked, rewritten (in place) | line 798: `A9 RESPAWN: 19 checks / 0 failures` |
| `logs/godot_test_a9_freeze_60fps.log` | godot | test_a9_freeze | 60 fps | counted | tracked, rewritten (in place) | line 309: `A9 FREEZE: 8 checks / 0 failures` |
| `logs/godot_test_a9_level1_60fps.log` | godot | test_a9_level1 | 60 fps | counted | tracked, byte-identical to committed | line 21: `A9 LEVEL1: 12 checks / 0 failures` |
| `logs/godot_test_a9_harmless_60fps.log` | godot | test_a9_harmless | 60 fps | counted | tracked, byte-identical to committed | line 113: `A9 HARMLESS: 62 checks / 0 failures` |
| `logs/godot_test_a9_debug_60fps.log` | godot | test_a9_debug | 60 fps | counted | tracked, rewritten (in place) | line 875: `A9 DEBUG: 8 checks / 0 failures` |
| `logs/godot_test_a9_rates_30fps.log` | godot | test_a9_rates | 30 fps | counted | tracked, byte-identical to committed | line 178: `A9 RATES: 5 checks / 0 failures` |
| `logs/godot_test_a9_rates_144fps.log` | godot | test_a9_rates | 144 fps | counted | tracked, byte-identical to committed | line 178: `A9 RATES: 5 checks / 0 failures` |
| `logs/starter_check_detection_60fps.log` | starter | check_detection | 60 fps | teach check | tracked, byte-identical to committed | line 17: `CHECK DETECTION (Exercise 1): 8 checks, 4 passed, 4 failed`; line 18: `RESULT: FAIL` |
| `logs/starter_check_telegraph_60fps.log` | starter | check_telegraph | 60 fps | teach check | tracked, byte-identical to committed | line 21: `CHECK TELEGRAPH (Exercise 2): 6 checks, 4 passed, 2 failed`; line 22: `RESULT: FAIL` |
| `logs/starter_check_recovery_60fps.log` | starter | check_recovery | 60 fps | teach check | tracked, byte-identical to committed | line 20: `CHECK RECOVERY (Exercise 3): 7 checks, 2 passed, 5 failed`; line 21: `RESULT: FAIL` |
| `logs/solution_check_detection_60fps.log` | solution | check_detection | 60 fps | teach check | tracked, byte-identical to committed | line 34: `CHECK DETECTION (Exercise 1): 8 checks, 8 passed, 0 failed`; line 35: `RESULT: PASS` |
| `logs/solution_check_telegraph_60fps.log` | solution | check_telegraph | 60 fps | teach check | tracked, byte-identical to committed | line 21: `CHECK TELEGRAPH (Exercise 2): 6 checks, 6 passed, 0 failed`; line 22: `RESULT: PASS` |
| `logs/solution_check_recovery_60fps.log` | solution | check_recovery | 60 fps | teach check | tracked, byte-identical to committed | line 20: `CHECK RECOVERY (Exercise 3): 7 checks, 7 passed, 0 failed`; line 21: `RESULT: PASS` |
| `logs/godot_cost_ai_60fps_s15_run1.log` (copy: `evidence/a9-session15-rerun/godot_cost_ai_60fps_s15_run1.log`) | godot | cost_ai (run 1) | 60 fps | supplemental | untracked | line 14: `COST AI: 3 cases x 300 frames after 60 warm-up; conditions held: true` |
| `logs/godot_cost_ai_60fps_s15_run2.log` (copy: `evidence/a9-session15-rerun/godot_cost_ai_60fps_s15_run2.log`) | godot | cost_ai (run 2) | 60 fps | supplemental | untracked | line 14: `COST AI: 3 cases x 300 frames after 60 warm-up; conditions held: true` |
| `logs/godot_cost_ai_60fps_s15_run3.log` (copy: `evidence/a9-session15-rerun/godot_cost_ai_60fps_s15_run3.log`) | godot | cost_ai (run 3) | 60 fps | supplemental | untracked | line 14: `COST AI: 3 cases x 300 frames after 60 warm-up; conditions held: true` |
