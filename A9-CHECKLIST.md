# A9 completion checklist: Teach One Game-AI Technique (tag a9)

One row per handout requirement, plus the rubric and the submission instructions. Updated after every batch. Nothing is marked DONE without the evidence named in its row.

**Status values:**
- **DONE**: the evidence exists at the path given.
- **IN PROGRESS (S05)**: session 05 (`prompts/a9/05-fixes-excerpts-report-film-prep.md`) is working on it. It stays in progress until its results have been reviewed.
- Session 04's results were reviewed on 2026-12-09 (`sessions/a9/04-review-bundle.txt`).
- **CC**: still to do; Claude Code batch.
- **KIRAN**: still to do; Kiran (human check, own writing, or a decision).
- **AUDIT**: verified only in the final audit of the a9 tag.

Last updated: 2026-12-09, after reviewing session 04. Session 04's work is committed after `ccdc925` (see `git log`).

---

## 1. Predict: CHANGE-BRIEF.md (rubric "Brief before building", 6 pts)

| # | Requirement | Status | Artifact / evidence | Remaining action |
|---|---|---|---|---|
| 1.1 | Brief replaced and committed **before the first prompt** | DONE | `60ec18a`, before `prompts/a9/01-*` (session 01 ran after it) | none |
| 1.2 | Technique: what it is, why it's worth teaching, where it works, what it replaces | DONE | CHANGE-BRIEF.md §1 | none |
| 1.3 | Learner: who they are, what they know, what they don't | DONE (Kiran) | §2 | none |
| 1.4 | 3–5 objectives, "after the tutorial…", each mapped to an exercise and its check | DONE (Kiran) | §3 | none |
| 1.5 | Spec: observable, measurable rules | DONE | §4.3, R1–R11 + RR | none |
| 1.6 | Spec: boundaries | DONE | §4.4 | none |
| 1.7 | Spec: evidence split (headless or eyes, per rule) | DONE | §4.5 | none |
| 1.8 | Spec: budget (CPU per agent per frame at max agents) | DONE | §4.7: ≤0.02 ms per fork per tick, 8 forks | none |
| 1.9 | Exercise plan (provides / writes / asserts / failure message) | DONE (Kiran) | §5 | none |
| 1.10 | ≥3 predicted learner challenges | DONE (Kiran) | §6 (5 listed) | compare with the tryout (see 6.4) |
| 1.11 | ≥3 predicted implementation failure cases, each with its check | DONE | §7 (6 listed) | none |
| 1.12 | Four short answers (built-in? clock and cost? determinism? headless or learner?) | DONE | §8 | none |
| 1.13 | Original kept; dated revisions below it | DONE | Revision 1, `a145d36` | add Revision 2 only if a later decision changes the spec |

## 2. Build it

| # | Requirement | Status | Artifact / evidence | Remaining action |
|---|---|---|---|---|
| 2.1 | Every existing test run before any change; counts recorded (baseline) | DONE | `sessions/a9/01-report.md` Part B (26 counted + 5 supplemental, all match) | goes into TEST-REPORT (S04) |
| 2.2 | All checks through the course wrapper (the A9 version with GODOT_PROJECT) | DONE | `565d257` (Kiran replaced it himself) | none |
| 2.3 | Result event read after every agent session; git status and diff checked | DONE so far | `sessions/a9/0N-review-bundle.txt` | repeat for session 04 and every later one |
| 2.4 | CLAUDE.md "Project context" with exact commands for the game, starter and solution, each with a file reference | DONE (agent); Kiran's review pending (2.6) | `86dba3d` + session 04 commit | — |
| 2.5 | CLAUDE.md "Ownership" line (tutorial prose and objectives are Kiran's; agents don't edit them) | DONE (draft) | `86dba3d` | — |
| 2.6 | Agent's CLAUDE.md draft and **Kiran's review committed separately** | KIRAN | sheet: `A9-HUMAN-CHECKS.md` §A | read CLAUDE.md, edit if needed, commit "CLAUDE.md review (Kiran)" |
| 2.7 | Technique doing real work in the game, not a side demo | DONE | `ccdc925`: reactive forks in Level 2 (`godot/game/level2.tscn`, `fork.gd`) | — |
| 2.8 | Existing behaviour pinned, change kept apart from re-pin | DONE | Level 1 stays in CYCLE mode; R9 plus 31 earlier runs match the baseline | — |
| 2.9 | Behaviour tests drive the real loop, with deterministic input and timing | DONE | S04 audit: no decision calls or state writes; input only through `Input.parse_input_event`; `brief-values-pinned` check added (control: detection 200 → fail, `logs/godot_test_a9_detection_60fps_mutation_detect200.log`); 13/13 reruns pass | S04 Part 1 audits the tests for direct decision calls, state writes and loosened values |
| 2.10 | CPU cost measured (A6 method, max agents, debug off, 3 fresh processes) | DONE | Apple M4: 0.0102 / 0.0092 / 0.0074 ms per fork per tick in 3 fresh processes, under the 0.02 budget; `logs/godot_cost_ai_60fps_run{1,2,3}.log`, `evidence/cost-ai-*.json` (failed attempt kept and labelled) | — |
| 2.11 | Debug visualization toggled by an input action | DONE | `ai_debug_view.gd`, `toggle_ai_debug` (F3, Level 2); `test_a9_debug` 7/0 | human check 4.5 |
| 2.12 | Runs in more than one scenario | DONE (headless) | 3 scenarios, CHANGE-BRIEF §4.6; R7 test | human check 4.6 |
| 2.13 | teach/solution and teach/starter, standalone, greybox | DONE (leak check in S05) | `teach/solution/`, `teach/starter/`, greybox, own project.godot each | — |
| 2.14 | ≥3 exercises, each mapped to an objective | DONE | ex1 ↔ obj 1 `check_detection.gd`; ex2 ↔ obj 2 `check_telegraph.gd`; ex3 ↔ obj 3 `check_recovery.gd` | — |
| 2.15 | Each check fails on the starter **on an assertion** with a teaching message, not a script error | DONE | starter: detection 4 PASS / 4 FAIL, telegraph 4/2, recovery 2/5, all exit 1, no error patterns; `logs/starter_check_*_60fps.log`. The §5 messages show on the typical wrong answers (`logs/a9-wrong-ex{1,2,3}_*.log`); the clarification goes in Revision 2 (S05) | — |
| 2.16 | Each check passes on the solution | DONE | solution: 8/0, 6/0, 7/0, exit 0; `logs/solution_check_*_60fps.log` | — |
| 2.17 | Identical check file in both projects | DONE | `cmp` identical, in S04 report §3 | — |
| 2.18 | No solution code in the starter | IN PROGRESS (S05) → AUDIT | `teach/starter/common/provided.gd` shows Exercise 1's answer (S04 report §6) | S05: smallest scenario-specific change so it doesn't; final audit re-checks |
| 2.19 | teach/TUTORIAL.md, **written by Kiran**: theory at the learner's level, progression from the starter, one section per exercise with its objective and the exact check command, diagrams (image or Mermaid), a challenge beyond the exercises; the L key and opening Level 2 directly | KIRAN | — | write it; any Claude edits you adopt go in SOURCES.md |
| 2.20 | teach/DEBUGGING.md from **real** failures (symptom, check output or observation, fix) | DRAFT (S04) + S05 additions → KIRAN review | `teach/DEBUGGING.md` (draft, cited to sessions and logs) | Kiran reviews; add tryout and fresh-clone entries |
| 2.21 | Fresh clone, follow the tutorial exactly as written, record every break | KIRAN | — | after the tutorial is written: record in TEST-REPORT and DEBUGGING, fix the tutorial |
| 2.22 | Real tryout: date, attempt, where stuck, what the check said, **actual words**, the tutorial change made | KIRAN | kit: `A9-TRYOUT-KIT.md` | **Required for full marks (4/4); without one the rubric caps it at 1/4.** Book a person now; run it only after TUTORIAL.md exists; never invent it |

## 3. Agent-mistake watch list (from the handout)

| # | Mistake | Status | Evidence | Action |
|---|---|---|---|---|
| 3.1 | A test calls the decision function directly | DONE | S04 Part 1 grep audit | — |
| 3.2 | A check sets a value and reads it back | DONE | starter runs FAIL; the pin control fails on drift | — |
| 3.3 | Counting instead of watching | KIRAN | — | debug view in play (4.5) |
| 3.4 | Godot 3 API | DONE so far | 0 SCRIPT ERROR in the A9 logs | final audit greps again |
| 3.5 | A refused command followed by an invented "expected output" | DONE so far | `permission_denials: []` in sessions 01–03 | check session 04 and later |
| 3.6 | Solution code copied into the starter | IN PROGRESS (S05) → AUDIT | see 2.18 | — |

## 4. Use it: TEST-REPORT.md (source revision, Godot version, renderer)

| # | Requirement | Status | Artifact / evidence | Remaining action |
|---|---|---|---|---|
| 4.1 | Baseline: every earlier test before and after, pinned rate, counts | DONE | TEST-REPORT A9 section | — |
| 4.2 | Technique behaviour: each rule's test output and mode | DONE | TEST-REPORT A9; `logs/godot_test_a9_*` | — |
| 4.3 | Price: baseline and per-agent cost at max agents against the budget | DONE | TEST-REPORT A9; cost runs | — |
| 4.4 | Exercise checks: starter FAIL (on an assertion) and solution PASS, with both logs | DONE | TEST-REPORT A9; teach logs | — |
| 4.5 | **HUMAN:** debug view toggled in play; does it show the asserted decision? | KIRAN | sheet: `A9-HUMAN-CHECKS.md` §C | Level 2 (F6 on `level2.tscn`), F3; steps in `sessions/a9/03-review-bundle.txt` §6 |
| 4.6 | **HUMAN:** in play, every scenario, several times; does it do its job, and do the boundaries hold? | KIRAN | sheet: `A9-HUMAN-CHECKS.md` §B, §D | scenarios 1–3, the L key from Level 1's win screen, N mutes, Enter replays |
| 4.7 | **HUMAN:** fresh-clone walkthrough of the tutorial | KIRAN | — | see 2.21 |
| 4.8 | **HUMAN:** tryout (who, when, which exercise, where stuck, actual words, change made) | KIRAN | — | see 2.22 |
| 4.9 | ≥1 inspect-and-revise cycle driven by an observation (a misread check message, or a wrong decision seen in the debug view) | KIRAN → CC | — | record what you observe in 4.5, 4.6 or 4.8; Claude Code applies the fix; log it in FRICTIONAL |
| 4.10 | No failing assertion deleted and no expected value weakened | DONE → AUDIT | S04 Part 1: no value looser than the brief; values pinned | final audit |

## 5. Ship it: film (rubric "Show-and-tell film", 12 pts)

| # | Requirement | Status | Artifact / evidence | Remaining action |
|---|---|---|---|---|
| 5.1 | Brutalist **godot-walkthrough** workflow with the walker modifier (Show needs real captured play) | CC + KIRAN | — | film batch after the human checks; Kiran plays or approves the captures |
| 5.2 | show-tell skill for Explain (one drawn picture per beat), if it's in the checkout | CC | — | check the installed skills; otherwise request the course version |
| 5.3 | One landscape film, **≤ 15 min**, Explain (short) → Show (longest) → Try | CC | — | — |
| 5.4 | Explain: the concept, why games use it, real examples **with sources** (or "my own reading"), the learner and objectives | CC + KIRAN | — | choose one or two cited examples (talk, postmortem or interview); record them in SOURCES.md |
| 5.5 | Show: the technique in more than one scenario with the debug view on, then key lines each followed by the behaviour they produce | CC | — | — |
| 5.6 | Try: an exercise from the starter, the check failing with its message, the fix, the check passing, a challenge from the repository | CC | — | — |
| 5.7 | Close: what the checks prove and don't, what the tryout showed (or that there wasn't one), one next step, human and AI contributions, the revision shown | CC + KIRAN | — | — |
| 5.8 | Walker opening and summary; Verdict → Your Turn → outro | CC | — | — |
| 5.9 | Reconstructed views, scripted-input captures and held frames labelled | CC | — | — |
| 5.10 | Native 4K landscape render and the skill's QC checks; **Kiran watches the final export** | CC + KIRAN | — | — |
| 5.11 | Beat sheet, script and prompts, evidence and coverage records committed | CC | — | — |
| 5.12 | No MP4 or MP3 or file over 25 MB in GitHub; film in course media storage; filename + SHA-256 | PLANNED | the route is **YouTube, Unlisted**: per TA Zuoyu Wang relaying the professor (2026-09-23), films go on YouTube or in the Canvas ZIP; A3, A5 and A8 were all submitted unlisted on YouTube | keep the original MP4 filename and SHA-256 in README and SUBMISSION.md; test the link in a private window. **Flag:** the A9 page says "designated course media storage" without naming it, and that public YouTube publication is not required. Unlisted is consistent with both, so there's no explicit conflict. |

## 6. Ship it: source and documentation (rubric "GitHub posting", 10 pts)

| # | Requirement | Status | Artifact / evidence | Remaining action |
|---|---|---|---|---|
| 6.1 | Game with technique, tests and debug view; teach/ projects each open on their own; no .godot cache, no credentials | DONE (teach/*/.godot covered by `.godot/`) → AUDIT | .gitignore covers `teach/*/.godot/` | final audit: `git ls-files \| grep -E '\.godot/\|\.env\|key'` |
| 6.2 | README: name, starting point, engine and renderer, run instructions, controls, debug toggle, what A9 added, known limitations, **film link** | DONE except film link | README A9 section (S04) | film link after the upload |
| 6.3 | teach/TUTORIAL.md | KIRAN | — | see 2.19 |
| 6.4 | teach/REPORT.md: learner, objectives, rationale; implementation analysis (architecture, measured cost, limits); **predicted challenges against the tryout and fresh-clone findings** | KIRAN (CC can draft the analysis section) | — | after the tryout; the analysis section can be drafted from TEST-REPORT |
| 6.5 | Licence for teach/ | DONE | `teach/LICENSE` (MIT) | — |
| 6.6 | CLAUDE.md, CHANGE-BRIEF.md, TEST-REPORT.md, FRICTIONAL.md, SOURCES.md | partly | FRICTIONAL: KIRAN (from `sessions/a9/frictional-notes.md`); SOURCES: S04 draft | — |
| 6.7 | Tests, cost script, cited logs for **both** starter and solution, prompts | DONE | `godot/tests/cost_ai.gd`, starter and solution logs, `prompts/a9/` | — |
| 6.8 | claude -p transcripts < ~1 MB, otherwise a **labelled excerpt** | IN PROGRESS (S05) | 01 (516 KB) and 02 (198 KB) committed; **03 (1.8 MB) not committed**; 04 probably large | labelled excerpts of 03 (1.8 MB) and 04 (1.7 MB); the full files are kept locally and ignored |
| 6.9 | Commits in the order the work happened, messages saying what was checked | DONE so far | `60ec18a` → `ccdc925` | keep it up |
| 6.10 | Tag **a9** on the final submission commit | AUDIT | — | after everything else |

## 7. Frictional, honest log (10 pts)

| # | Requirement | Status | Remaining action |
|---|---|---|---|
| 7.1 | Specific, honest accounts of what was tried and what happened (3) | KIRAN | write FRICTIONAL.md from `sessions/a9/frictional-notes.md` plus your own experience (for example the Terminal freeze and the gate stop in session 02) |
| 7.2 | What you checked, changed or learned, including unresolved questions (3) | KIRAN | — |
| 7.3 | Explicit human/AI split: accepted, modified, rejected (2) | KIRAN | your corrections to the brief, R10 simplified, the 125 px band, option 1 for the prompt |
| 7.4 | Traceable to commits, prompts, tests and observations (2) | KIRAN | cite SHAs and prompt files |
| 7.5 | Retrospective notes labelled honestly; nothing invented | KIRAN | — |

## 8. You must be able to explain it

| # | Requirement | Status | Remaining action |
|---|---|---|---|
| 8.1 | SOURCES.md credits the starting point, assets, commercial-game sources, collaborators and tools; what AI did; what you did | DRAFT (S04) → KIRAN review | review it; add the film-tool and narration credits later |
| 8.2 | Be able to explain any line of the implementation | KIRAN | read `fork.gd`'s REACTIVE path and `harmless_in` |
| 8.3 | Predict what a check prints for a wrong answer before running it | KIRAN | use the three wrong-answer runs from S04 |
| 8.4 | Show why a check fails on the starter | KIRAN | — |

## 9. Verify and submit to Canvas (and the audit)

| # | Requirement | Status | Remaining action |
|---|---|---|---|
| 9.1 | Clone the **a9 tag** into a fresh folder; import each project once | AUDIT | audit batch. Note from A5: one A2 audio file needed `--import` run twice in a fresh clone; expect it again and record it if it happens |
| 9.2 | Every game test at its pinned rate; counts match TEST-REPORT | AUDIT | — |
| 9.3 | Every solution check PASS; every starter check FAIL on an assertion | AUDIT | — |
| 9.4 | Follow the tutorial's first exercise from that clone | KIRAN (AUDIT) | — |
| 9.5 | Source ZIP of the same revision, with no caches, credentials or large media | AUDIT | — |
| 9.6 | SUBMISSION.md, every field filled | CC draft → KIRAN | after the film |
| 9.7 | Film revision and final commit both identified; the final commit doesn't change the game source | AUDIT | `git diff <film-rev> <final> -- godot/ teach/` must be empty |
| 9.8 | Canvas note gives the final SHA; Canvas, GitHub and the film all refer to the same work | KIRAN | — |
| 9.9 | Reviewer access to the repo and the media tested | KIRAN | open the links in a private browser window |

## 10. Rubric roll-up (Implementation and explanation, 60)

| Criterion | Pts | Depends on rows |
|---|---|---|
| Brief before building | 6 | 1.x (all DONE) |
| Concept and implementation (explanation 4, real work + tests + boundaries + cost 7, debug view + scenarios 3) | 14 | 2.7–2.12, 4.3, 4.5, 4.6, 5.4 |
| Tutorial and exercises (progression 5, checks 7, solutions + debugging guide 4) | 16 | 2.13–2.21 |
| Film (E→S→T with real play 5, Try challenge 3, sourced claims + limits + contributions + revision 3, readable and audible with the workflow 1) | 12 | 5.x |
| Report (learner + objectives + rationale 2, implementation analysis 3, predicted vs observed 3) | 8 | 6.4 |
| Real tryout (4; without one, at most 1) | 4 | 2.22, 4.8 |

**Order of the critical path:**
1. session 04 finishes;
2. Kiran: CLAUDE.md review, playtests 4.5 and 4.6, **book the tryout person**, write TUTORIAL.md;
3. fresh-clone walkthrough, then the tryout, then the tutorial fix;
4. CC: inspect-and-revise fix, transcript excerpts, REPORT analysis draft;
5. Kiran: REPORT.md, FRICTIONAL.md;
6. the film batch;
7. SUBMISSION.md, tag a9, the audit batch, Canvas.
