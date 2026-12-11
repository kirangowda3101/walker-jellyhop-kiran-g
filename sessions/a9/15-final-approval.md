# Session 15: final approval packet (A9)

Written by Claude Code in session 15 (`prompts/a9/15-finish-and-rerun.md`), 2026-12-11. Nothing here is approved yet. Nothing was staged, committed, tagged, pushed or uploaded.

## A. For one final approval (verbatim, copied from the files by script)

### A.1 `SUBMISSION.md`, Assignment 9 (lines 57–59)

````markdown
DRAFT — Kiran approves or edits before tagging
Summary of my work: I made the design decisions for the technique (a reactive fork state machine, a committed attack once Telegraph starts, no horizontal sliding, reactive forks in Level 2 only, a simple route into Level 2) and committed the brief before the first Claude Code prompt. Its learner, objectives, exercise plan, predicted learner challenges and last short answer are my decisions; their wording was mixed, with AI drafting assistance that I reviewed and approved (corrected in CHANGE-BRIEF.md Revision 3). I asked for corrections over four drafts, including R10 simplified to a conservative guarantee. After the inspection session I decided Revision 1 (strike band 125 px, L instead of N, Level 1's win text unchanged, F3 in Level 2 only) and Revision 2 (the two kinds of starter failure), chose and approved the labelled Exercise 2–3 scaffolding rigs, reviewed CLAUDE.md (d32245d), and replaced the test wrapper with the A9 handout version. I checked the game in two gameplay passes, ran an assisted fresh-clone walkthrough of all three exercises, ran the tryout with AN (Exercise 1, 8/8, one hint), approved the tutorial fixes that followed (the setup step and the first-tick worked example), reviewed DEBUGGING.md, watched the final film, asked for the greeting change, uploaded it and checked reviewer access logged out. On 2026-12-10, after reading assistant-written reference drafts from ChatGPT, I wrote the final wording of the tutorial's explanations, the current objectives and exercise plan (Revision 4), the report's learner, progression and scaffolding rationale, and four FRICTIONAL accounts; ChatGPT assembled that packet and Claude Code inserted it. Claude Code built the reactive mode in fork.gd, Level 2, the F3 debug view, the rule tests R1–R11 and RR, the cost script, the starter and solution projects with their checks and replacement rigs, the film captures, assembly and render, and drafted TEST-REPORT, README, SOURCES, the teach/REPORT analysis and DEBUGGING. Claude in chat drafted brief §1, §4, §7 and three short answers, and gave substantial drafting help for the tutorial's prose, structure, state diagram and worked example. The film's "in Kiran's words" quotations also had mixed wording, reviewed and approved by me; I kept the film with that disclosure. Details: SOURCES.md and FRICTIONAL.md (A9).
Known limitations: I checked the game by eye in two gameplay passes (the warning read clearly without the debug view, and the debug view matched the behaviour); these are one person's judgements, not a wider playtest. The cost result (≤ 0.0102 ms per fork per tick, budget 0.02 ms) is from headless runs on one machine (Apple M4) with a dummy renderer, so it covers CPU time only. The automated checks prove the tick-level behaviour, not that a learner understood it; one learner (AN) worked Exercise 1 (8/8, with one hint), and Exercises 2 and 3 have not been tried by a learner. teach/TUTORIAL.md was tested by one assisted fresh-clone walkthrough and one learner tryout, and revised after both; its explanatory wording was revised again later on 2026-12-10 (sessions 14–15), and that revised text has not been tried by a learner; a wider group of learners has not used it. The L shortcut works only on Level 1's win screen; on Level 2's win screen, every key replays Level 2. (Matches README.md, Assignment 9, "Known limitations".)
````

### A.2 `teach/REPORT.md`: §1 learner and progression, and §2.5 rationale with its contribution note

````markdown
### Learner and progression (written by Kiran)

This tutorial is for someone who knows basic GDScript and how Godot updates a scene, but hasn't built an NPC state machine before. I split the work into detection, commitment, and recovery because each exercise adds one responsibility. The learner first decides when an attack should start, then makes the warning reliable, and finally stops the fork from attacking again too quickly.

- **Why I chose scripted scaffolding (written by Kiran):**

  Exercises 2 and 3 need the fork to reach a particular starting state without making the learner finish every earlier exercise. The original shared helper gave away earlier answers, so I replaced it with labelled scripted rigs. That way each exercise runs on its own without spoiling the detection and countdown implementations.

- **Contribution note:** Claude Code implemented the replacement rigs (session 05; labels in session 06); Kiran chose and approved that change (2026-12-09, decision 1).
````

### A.3 `FRICTIONAL.md`: the four A9 retrospective accounts (lines 1080–1106)

````markdown
## A9 retrospective accounts (Kiran, 2026-12-10; pending Kiran's final review)

These four accounts were written after the events, on 2026-12-10, not during the original attempts. The wording is mixed: Kiran supplied it after reading reference drafts. The observations and decisions are his reported facts. Each keeps its source reference.

### Reflection 1: finding the correct Terminal folder

During the fresh-clone walkthrough, I needed help figuring out which Terminal window and folder to use. Once I ran the commands from the cloned repository, both imports went through fine. I updated the tutorial with a step to enter the cloned folder and verify it with pwd. I reported the setup difficulty; Claude proposed the documentation change, and I approved it.

Source: assisted walkthrough record and commit f335466.

### Reflection 2: checking the plate's rim

The inspection found that the jelly could stand beyond the original 100-pixel strike band while still being on the plate. I went with the wider 125-pixel band, then checked the behavior in play. The fork still warned while I stood on the rim. Claude identified and implemented the boundary change; I made the decision and did the gameplay check.

Source: Revision 1, commit a145d36, gameplay pass 2.

### Reflection 3: the learner tryout

AN worked on Exercise 1 in person for about eighteen minutes. I helped him locate the files and gave one hint when he asked whether exactly 220 pixels counted as inside detection. His final check passed all eight assertions. His question about counting the first aim tick led to a worked example showing the state and counter changes within a single tick. This was one participant and one exercise, so I can't generalize the result to all learners.

Source: sessions/a9/A9-TRYOUT-AN.md and its evidence files.

### Reflection 4: the film greeting

During my final viewing, I noticed the opening used "Hallo" and asked for "Hello." We first treated it as a mistake, but the later inspection found that "Hallo" came from the course template's example. I kept the change as a presentation preference. Claude regenerated the opening and checked the revised film; I watched it and didn't spot any further issues.

Source: CAPTURE Session 12 and the final-viewing record.
````

## B. Files changed in session 15

Documentation (session 15 edits on top of session 14's uncommitted edits):
- `teach/TUTORIAL.md`: the long status and provenance comment at the top replaced with one line: "Explanations, objectives and exercise descriptions: written by Kiran. Drafting history: SOURCES.md (Assignment 9)." Kiran's passages are unchanged.
- `teach/REPORT.md`: one-line pointer to SOURCES.md at the top; headings "Learner and progression (written by Kiran)" and "Why I chose scripted scaffolding (written by Kiran)"; the "Authorship: the wording below is mixed…" paragraph removed; objectives heading shortened; §3 now opens "The predictions are Kiran's (CHANGE-BRIEF.md §6)." The contribution note is kept. The file has no DRAFT marker.
- `CHANGE-BRIEF.md`: one label line in Revision 4, "*Written by Kiran (the objectives and exercise plan below).*"; Revisions 1–4 otherwise unchanged.
- `FRICTIONAL.md`: the retrospective section heading shortened to "A9 retrospective accounts (Kiran, 2026-12-10; pending Kiran's final review)", so the provenance label appears once (in the paragraph under it). The accounts are unchanged.
- `SOURCES.md`: the "own-words requirement … for the instructor to assess" sentence removed; Kiran's final passages recorded as written by Kiran, applied in sessions 14–15 without wording changes; the tutorial line and the REPORT line updated to match; the session 14 early end recorded; prompts range 01–15 and the model for sessions 14–15.
- `A9-CHECKLIST.md`: a "Session 14 ended early" status-legend entry beside the session 07 one; "Last updated" set to session 15, without the instructor sentence; rows 1.4, 1.9, 2.19, 6.4, 6.6, 6.8, 6.9, 7.1–7.5, 8.1, 9.2, 9.3 and 9.6 updated (approval rows read PENDING (final approval); 9.1–9.8 stay PENDING).
- `README.md`: one limitation line now says "sessions 14–15, explanations written by Kiran; drafting history in SOURCES.md".
- `SUBMISSION.md` (inside the DRAFT block): "I supplied revised wording for" became "I wrote the final wording of"; the limitations say "sessions 14–15", matching README.
- `TEST-REPORT.md`: one dated line, "Session 15 rerun after the interrupted session 14 (2026-12-11): all counts match.", after the session 05 rerun record.
- `.gitignore`: `sessions/a9/15-finish-and-rerun.jsonl` added (the transcript is over 1 MB; see E).
- `sessions/a9/15-final-approval.md`: this file (new).

Changed by the check runs (left as they are, not restored):
- 21 tracked logs under `logs/`. The only differences are the exit-time `ObjectDB instances were leaked` and `resources still in use` lines, one object ID in `godot_test_slice_60fps.log`, and the timing figures in `godot_cost_effects_60fps.log` and `godot_cost_ai_60fps.log`. No PASS/FAIL line or summary count changed, and the added lines come after each summary line, so the log:line citations in TEST-REPORT.md still hold.
- New: `logs/godot_cost_ai_60fps_s15_run{1,2,3}.log`. The committed `_run1–3` cost logs were not overwritten. There are also new untracked `evidence/*-1796965*.json` files written by the tests.
- The six teach logs (`logs/{starter,solution}_check_*_60fps.log`) came out byte-identical to the committed ones.
- No `project.godot` changed, so nothing was restored. The 25 untracked `*.gd.uid` files under `godot/` predate this session (dated 2026-12-10) and were left alone.

## C. Fact-check of Kiran's passages

No factual mismatches found.

Checked against `teach/starter/common/brain.gd`, `fork_base.gd`, the solution's three learner files and the three checks:
- `enter()` resets ticks, aim and cooldown (`brain.gd:17–22`), and the fork adds 1 to `ticks` before deciding (`fork_base.gd:31`).
- Telegraph covers ticks 0–71 and Stab starts on tick 72. Stab is 7 DOWN + 18 HOLD, Retract is 17, and Idle ticks 0–47 ignore the jelly, with a reaction at 48. The cooldown is set after `enter(IDLE)`. 72 ticks at 60/s = 1.2 s, and both teach projects state `physics_ticks_per_second=60`.
- The challenge's Track ticks 0–119, then Idle at tick 0 with a 30-tick rest, match the tutorial's own "Check it by eye" lines.
- The objective → exercise → check mapping is correct.

Notes (not mismatches in the passages):
- `check_detection.gd` visits dx = 220 and dx = 125, Idle beyond 220, the interrupted-contact reset and Telegraph on the 6th consecutive tick. It does **not** check that the first Track tick counts when the jelly is already in the strike band: its route enters detection at dx 220, outside the strike band. Kiran's passage states that rule but doesn't claim the check covers it, so there is no mismatch. That case is covered by `check_recovery.gd` (Track on I+48, Telegraph on I+53), where the rig does the tracking, and by the game test `test_a9_aim.gd` (Revision 1).
- Three formatting differences from the supplied text, made by session 14 and left unchanged: in the tutorial and report objectives, the check names are in backticks (`check_detection.gd`); tutorial objective 4 ends "→ All exercises, followed by explanation and playtesting (the questions at the end)." (the parenthesis was added); and the challenge paragraph has "ticks 0–119" where the supplied text has "ticks 0 -119". Every other supplied sentence appears word for word (script check, session 15).

## D. Check reruns (session 15, 2026-12-11, working tree at `0304bda` plus uncommitted documentation)

| Suite @ rate | Expected (TEST-REPORT.md / CLAUDE.md) | Observed | Match |
|---|---|---|---|
| test_game @60 | 25/0 | 25/0 | yes |
| test_slice @60 | 61/0 | 61/0 | yes |
| test_keyboard @60 | 12/0 | 12/0 | yes |
| test_a3_assets @60 | 36/0 | 36/0 | yes |
| test_fork_warning @30/60/144 | 29/0 ×3 | 29/0 ×3 | yes |
| test_materials @30/60/144 | 108/0 ×3 | 108/0 ×3 | yes |
| test_land_puff_config / _state @60 | 51/0, 24/0 | 51/0, 24/0 | yes |
| test_dome_glints_config / _state @60 | 45/0, 27/0 | 45/0, 27/0 | yes |
| test_a7_pins @30/60/144 | 31/0 ×3 | 31/0 ×3 | yes |
| test_a7_scoot_readback / land_readback @60 | 62/0, 135/0 | 62/0, 135/0 | yes |
| test_a7_visual_structure @60 | 29/0 | 29/0 | yes |
| test_a7_visual_state @30/60/144 | 132/0 ×3 | 132/0 ×3 | yes |
| test_a7_edges @30/60/144 | 397/0 ×3 | 397/0 ×3 | yes |
| cost_effects @60 (supplemental) | control separates; effects not distinguishable within spread | control separates: true; effects vs game_off not distinguishable within spread | yes |
| check_lifecycle_peak @60 (supplemental) | peak 2; 24 created / 24 left | peak 2; 24 / 24 | yes |
| probe_a7_entry_order @30/60/144 (supplemental) | 96 runs | 96 runs; H3VERDICT pass=yes | yes |
| test_a9_detection @60 | 10/0 | 10/0 | yes |
| test_a9_aim @60 | 7/0 | 7/0 | yes |
| test_a9_commit @60 | 20/0 | 20/0 | yes |
| test_a9_strike @60 | 18/0 | 18/0 | yes |
| test_a9_cooldown @60 | 9/0 | 9/0 | yes |
| test_a9_events @60 | 33/0 | 33/0 | yes |
| test_a9_respawn @60 | 19/0 | 19/0 | yes |
| test_a9_freeze @60 | 8/0 | 8/0 | yes |
| test_a9_level1 @60 | 12/0 | 12/0 | yes |
| test_a9_harmless @60 | 62/0 | 62/0 | yes |
| test_a9_debug @60 | 8/0 | 8/0 | yes |
| test_a9_rates @30 / @144 | 5/0, 5/0 | 5/0, 5/0 | yes |
| starter check_detection / telegraph / recovery @60 | FAIL 4/4, 4/2, 2/5, exit 1 | 4/4, 4/2, 2/5, exit 1 | yes |
| solution check_detection / telegraph / recovery @60 | PASS 8/0, 6/0, 7/0, exit 0 | 8/0, 6/0, 7/0, exit 0 | yes |

- **Totals:** 31 earlier runs (26 counted + 5 supplemental) and 13/13 A9 runs exited 0 with the expected counts. The 6 teach checks gave the expected results: the starter fails on assertions only, with no `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` in any of the 53 logs.
- **Cost** (`cost_ai.gd`, three fresh processes, 8 forks all in Track, conditions held): 0.00925, 0.00895 and 0.01001 ms per fork per tick, against a budget of 0.02 ms. This is within budget, and similar to the committed 0.0074–0.0102 ms. Logs: `logs/godot_cost_ai_60fps_s15_run{1,2,3}.log`; evidence: `evidence/cost-ai-1796965442.31602.json`, `…442.87834.json`, `…443.43657.json`.

## E. Interrupted-session record

- **Session 14 transcript:** `sessions/a9/14-final-documentation-pass.jsonl`, 701,220 bytes, kept raw (under ~1 MB, as with 01, 02 and 13) and not git-ignored. It ends with `"terminal_reason":"aborted_streaming"`, `"subtype":"error_during_execution"`, after 43 turns. Session 14 also left `sessions/a9/14-partial-review.txt` (78,435 bytes, a diff dump), which was kept.
- **Neither file existed:** `sessions/a9/14-review.md` and `sessions/a9/A9-REVISED-EXPLANATIONS.md`.
- **Session 15 transcript:** `sessions/a9/15-finish-and-rerun.jsonl` was 1,439,252 bytes during this session, so it was added to `.gitignore`. Its labelled excerpt has to be made after the session ends (see F).
- **Where the session 14 note was added:** the session 07 early stop is recorded in the `A9-CHECKLIST.md` status legend (line 7) and in `youtube/claude-liam-jelly-hop-a9/CAPTURE.md:107`. The session 14 entry was added in the same place and style in `A9-CHECKLIST.md` (legend, line 9), and also in SOURCES.md's ChatGPT/Claude Code line. It was not added to CAPTURE.md, because session 14 did not touch the film.

## F. Remaining confirmations from Kiran

1. **Approval of section A as written:** the SUBMISSION summary and limitations, REPORT §1 and §2.5, and the four FRICTIONAL accounts.
2. **YouTube description:** was the film disclosure (the narration's "in Kiran's words" quotations had mixed wording) saved in the YouTube description? The repository has no record of it. Answer yes or no; SOURCES.md says it is unrecorded.
3. **Revision 4 label:** Revision 4's own introduction (written in session 14) calls the text "assisted revisions" and says Kiran supplied it after reading reference drafts. Session 15 added the label "Written by Kiran" as instructed. Confirm that both should stand together, or say which wording you want.
4. **The three formatting differences in C:** keep them, or have them changed back to the exact supplied text.
5. **Session 15 transcript:** after this session ends, make `sessions/a9/15-finish-and-rerun.excerpt.md` with `scripts/excerpt_session.py` (it is already ignored). Commit `14-final-documentation-pass.jsonl` raw.
6. **Rerun logs:** commit or restore the 21 tracked logs the reruns rewrote (leak-count and timing lines only; see B). Restoring them (`git restore logs/<file>`) would not affect any count.
7. **SOURCES.md review (row 8.1):** its A9 header still reads "Status: **not yet reviewed by Kiran.**" Change it only after you have reviewed it.

## G. After approval, not yet applied

When Kiran approves section A, these edits would follow. None has been applied.
1. `SUBMISSION.md` line 57: delete the line `DRAFT — Kiran approves or edits before tagging`.
2. `FRICTIONAL.md`: change the heading `## A9 retrospective accounts (Kiran, 2026-12-10; pending Kiran's final review)` to `## A9 retrospective accounts (Kiran, 2026-12-10)`.
3. `A9-CHECKLIST.md`:
   - 6.4 status `DONE except §1 and §2.5: PENDING (final approval)` → `DONE (Kiran approved §1 and §2.5, <date>)`; remaining action → `—`.
   - 6.6 status `DONE except the FRICTIONAL retrospective: PENDING (final approval)` → `DONE (Kiran approved the retrospective accounts, <date>)`; remaining action → `Kiran confirms or updates the SOURCES review status` only.
   - 7.1–7.5 status `APPLIED (S14); PENDING (final approval)` → `DONE (Kiran approved, <date>)`.
   - 9.6 evidence: `S14 rewrote the A9 summary (still DRAFT: PENDING (final approval), …)` → `S14 rewrote the A9 summary; Kiran approved it on <date> and the DRAFT marker was removed`. Status stays `PENDING (final audit)`.
   - "Last updated": drop the approval items from the list of open rows.
4. `SOURCES.md`: if Kiran also reviews it (F7), change `Status: **not yet reviewed by Kiran.**` to `Status: reviewed by Kiran, <date>.`, and set checklist 8.1 to DONE.
5. Rows 9.1–9.8 stay PENDING until the final audit on tag a9 and the Canvas note.
