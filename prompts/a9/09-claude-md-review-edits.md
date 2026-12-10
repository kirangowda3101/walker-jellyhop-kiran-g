Kiran has reviewed CLAUDE.md. Apply his review edits below to **CLAUDE.md only**, then stop. These edits are Kiran's decisions; you're only applying them. They will be committed separately as his review.

## Kiran's review edits (2026-12-10)

1. **Older sections are historical.** Mark the A7 (and any earlier assignment) sections as historical records of earlier assignments. For example, add one line at the start of each: "Historical (A7). For A9, the committed CHANGE-BRIEF.md and its dated revisions govern the current scope." Also add one sentence at the top of the A9 section: "For A9, CHANGE-BRIEF.md (with Revisions 1 and 2) governs scope; older sections are historical." Do not delete or rewrite the older sections' content.
2. **Keep the protections.** Make sure the A9 section states that existing player behaviour (movement, collision, input), the shaders, the effects and animation, and every earlier test stay unchanged, and that earlier tests are never edited, weakened or deleted. If the file already says this, keep it and don't duplicate it.
3. **Every command must be directly runnable**, with no placeholders:
   - List the rate checks explicitly, one command per line, including the 144 fps run. For example:
     ```
     ./scripts/run-test.sh test_a9_rates.gd 30
     ./scripts/run-test.sh test_a9_rates.gd 144
     ```
     Do the same for every earlier suite pinned to 30/60/144, if the section lists them by pattern.
   - Replace the cost-log `<N>` placeholder with the actual commands for runs 1, 2 and 3:
     ```
     ./scripts/run-test.sh cost_ai.gd 60 300 && cp logs/godot_cost_ai_60fps.log logs/godot_cost_ai_60fps_run1.log
     ```
     and the same for run2 and run3, matching how the committed run logs were made.
   - Any other `<…>` placeholder in the A9 commands gets the same treatment, or is reported if it can't be made concrete.

## Verify

- Every file path the A9 section names exists (`ls` each one).
- Run these two from the edited text, exactly as written, and show their real output and exit codes:
  - `./scripts/run-test.sh test_a9_rates.gd 144`
  - `GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_detection.gd 60` (expected: exit 1 on an assertion; it's the starter)
- Do **not** run the cost benchmark.

## Rules

- Edit CLAUDE.md only. Don't touch any other file.
- Do not run git add, commit, checkout, stash, reset or clean.

## Report

- `git diff CLAUDE.md` in full.
- The two verification runs (exit code and summary line).
- Any placeholder you couldn't make concrete.

Then stop.
