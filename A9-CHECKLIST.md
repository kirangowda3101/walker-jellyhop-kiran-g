# A9 completion checklist: Teach One Game-AI Technique (tag a9)

One row per handout requirement, plus the rubric and the submission instructions. Updated after every batch. Nothing is marked DONE without the evidence named in its row.

**Status values:**
- **DONE**: the evidence exists at the path given.
- **IN PROGRESS (S05)**: session 05 (`prompts/a9/05-fixes-excerpts-report-film-prep.md`) is working on it. It stays in progress until its results have been reviewed.
- Session 04's results were reviewed on 2026-12-09 (`sessions/a9/04-review-bundle.txt`).
- **CC**: still to do; Claude Code batch.
- **KIRAN**: still to do; Kiran (human check, own writing, or a decision).
- **AUDIT**: verified only in the final audit of the a9 tag.

Last updated: 2026-12-09, end of session 05 (Claude Code; Kiran's review of S05 pending). Session 04's work is committed (`66ef694`, `e37cf5f`); session 05's changes are uncommitted.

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
| 1.13 | Original kept; dated revisions below it | DONE (Revision 1) + IN PROGRESS (S05): done, review pending (Revision 2) | Revision 1, `a145d36`; Revision 2 (Kiran's clarification: two kinds of starter failure; provided prerequisites must not hand over earlier answers) appended in S05, nothing else in the brief changed (`git diff CHANGE-BRIEF.md`: +4 lines) | Kiran reviews and commits |

## 2. Build it

| # | Requirement | Status | Artifact / evidence | Remaining action |
|---|---|---|---|---|
| 2.1 | Every existing test run before any change; counts recorded (baseline) | DONE | `sessions/a9/01-report.md` Part B (26 counted + 5 supplemental, all match) | goes into TEST-REPORT (S04) |
| 2.2 | All checks through the course wrapper (the A9 version with GODOT_PROJECT) | DONE | `565d257` (Kiran replaced it himself) | none |
| 2.3 | Result event read after every agent session; git status and diff checked | DONE so far | `sessions/a9/0N-review-bundle.txt` | repeat for session 05 and every later one |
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
| 2.15 | Each check fails on the starter **on an assertion** with a teaching message, not a script error | DONE; S05 rerun | S05 rerun after the leak fix: starter detection 4 / 4, telegraph 4 / 2, recovery 2 / 5, all exit 1, 0 error patterns; every PASS/FAIL line identical to S04 (`logs/starter_check_*_60fps.log`). Wrong answers rebuilt from the updated solution (`/tmp/a9s05/a9-wrong-exN`): each exit 1 and prints its §5 message word for word (`logs/a9-wrong-ex{1,2,3}_*.log:21/24/21`). Both kinds of failure are recorded as CHANGE-BRIEF Revision 2 | — |
| 2.16 | Each check passes on the solution | DONE; S05 rerun | solution 8/0, 6/0, 7/0, exit 0, after the S05 change (`logs/solution_check_*_60fps.log`) | — |
| 2.17 | Identical check file in both projects | DONE; S05 re-checked | `cmp` identical for `check_base`, `check_detection`, `check_telegraph`, `check_recovery` after S05; the check files were not edited | — |
| 2.18 | No solution code in the starter | IN PROGRESS (S05): done, review pending → AUDIT | S05 found Exercise 1's answer (`provided.gd:11–24`) and Exercise 2's (`:26–29`) readable in the starter. `common/provided.gd` removed from both projects; Ex2 and Ex3 now use a fixed per-scene rig in `ex2_commit/ex2_fork.gd` and `ex3_recover/ex3_fork.gd` (no detection band, no consecutive count, Ex3's Telegraph scheduled on the fork's own clock). Control: the Ex2 rig pasted into the Ex1 stub fails 3 / 5 (`logs/a9-rigcopy-ex1_check_detection_60fps.log`). `teach/DEBUGGING.md` D4 | Kiran reviews the rig (does Track starting at the strike band, and aim staying 0 on screen in Ex2/Ex3, read well?); final audit re-checks |
| 2.19 | teach/TUTORIAL.md, **written by Kiran**: theory at the learner's level, progression from the starter, one section per exercise with its objective and the exact check command, diagrams (image or Mermaid), a challenge beyond the exercises; the L key and opening Level 2 directly | KIRAN | — | write it; any Claude edits you adopt go in SOURCES.md |
| 2.20 | teach/DEBUGGING.md from **real** failures (symptom, check output or observation, fix) | DRAFT (S04) + IN PROGRESS (S05): done, review pending → KIRAN review | `teach/DEBUGGING.md`: S05 added D1 (failed first benchmark), D2 (S04 permission denial), D3–D5 (this session's failures); C-section line numbers updated to the S05 logs | Kiran reviews; add tryout and fresh-clone entries |
| 2.21 | Fresh clone, follow the tutorial exactly as written, record every break | KIRAN | — | after the tutorial is written: record in TEST-REPORT and DEBUGGING, fix the tutorial |
| 2.22 | Real tryout: date, attempt, where stuck, what the check said, **actual words**, the tutorial change made | KIRAN | kit: `A9-TRYOUT-KIT.md` | **Required for full marks (4/4); without one the rubric caps it at 1/4.** Book a person now; run it only after TUTORIAL.md exists; never invent it |

## 3. Agent-mistake watch list (from the handout)

| # | Mistake | Status | Evidence | Action |
|---|---|---|---|---|
| 3.1 | A test calls the decision function directly | DONE | S04 Part 1 grep audit | — |
| 3.2 | A check sets a value and reads it back | DONE | starter runs FAIL; the pin control fails on drift | — |
| 3.3 | Counting instead of watching | KIRAN | — | debug view in play (4.5) |
| 3.4 | Godot 3 API | DONE so far | 0 SCRIPT ERROR in the A9 logs | final audit greps again |
| 3.5 | A refused command followed by an invented "expected output" | DONE so far | sessions 01–03: `permission_denials: []`; session 04: one denial (`rm -rf /tmp/a9-wrong-exN`), rerun without the removal and the real output reported (`sessions/a9/04-review-cost-teach-evidence.excerpt.md`, Permission denials; DEBUGGING D2) | check session 05 and later |
| 3.6 | Solution code copied into the starter | IN PROGRESS (S05): done, review pending → AUDIT | see 2.18 | — |

## 4. Use it: TEST-REPORT.md (source revision, Godot version, renderer)

| # | Requirement | Status | Artifact / evidence | Remaining action |
|---|---|---|---|---|
| 4.1 | Baseline: every earlier test before and after, pinned rate, counts | DONE | TEST-REPORT A9 section | — |
| 4.2 | Technique behaviour: each rule's test output and mode | DONE | TEST-REPORT A9; `logs/godot_test_a9_*` | — |
| 4.3 | Price: baseline and per-agent cost at max agents against the budget | DONE | TEST-REPORT A9; cost runs | — |
| 4.4 | Exercise checks: starter FAIL (on an assertion) and solution PASS, with both logs | DONE; S05 rerun | TEST-REPORT A9 (S05 rerun note added; two stale log line references fixed); teach logs | — |
| 4.5 | **HUMAN:** debug view toggled in play; does it show the asserted decision? | KIRAN | sheet: `A9-HUMAN-CHECKS.md` §C | Level 2 (F6 on `level2.tscn`), F3; steps in `sessions/a9/03-review-bundle.txt` §6 |
| 4.6 | **HUMAN:** in play, every scenario, several times; does it do its job, and do the boundaries hold? | KIRAN | sheet: `A9-HUMAN-CHECKS.md` §B, §D | scenarios 1–3, the L key from Level 1's win screen, N mutes, Enter replays |
| 4.7 | **HUMAN:** fresh-clone walkthrough of the tutorial | KIRAN | — | see 2.21 |
| 4.8 | **HUMAN:** tryout (who, when, which exercise, where stuck, actual words, change made) | KIRAN | — | see 2.22 |
| 4.9 | ≥1 inspect-and-revise cycle driven by an observation (a misread check message, or a wrong decision seen in the debug view) | KIRAN → CC | — | record what you observe in 4.5, 4.6 or 4.8; Claude Code applies the fix; log it in FRICTIONAL |
| 4.10 | No failing assertion deleted and no expected value weakened | DONE → AUDIT | S04 Part 1: no value looser than the brief; values pinned | final audit |

## 5. Ship it: film (rubric "Show-and-tell film", 12 pts)

| # | Requirement | Status | Artifact / evidence | Remaining action |
|---|---|---|---|---|
| 5.1 | Brutalist **godot-walkthrough** workflow with the walker modifier (Show needs real captured play) | IN PROGRESS (S05): done, review pending (tooling) → CC + KIRAN | skill found: `~/Documents/brutalist.art/skills/make/godot-waikthrough/SKILL.md` (folder spelled "waikthrough"; "godot-walkthrough" is its alias); the walker modifier is that skill's `walker` mode (§3), not a separate skill. Film folder `youtube/claude-liam-jelly-hop-a9/`: `BEAT-SHEET.md`, `COVERAGE-PLAN.md`, `CAPTURE.md`, `sources.md`, `capture/` (driver, `run_captures.sh`, `try_terminal.sh`). Routes validated headless (S1 7/0, S2 9/0, S3 7/0); one 4K dry run of S1, **not for the film** (301 frames, `capture/dryrun.sha256`) | **no real captured play exists**: Kiran plays and records, or approves the scripted takes (`run_captures.sh take 1 2 3`) as labelled scripted-input captures |
| 5.2 | show-tell skill for Explain (one drawn picture per beat), if it's in the checkout | IN PROGRESS (S05): done, review pending → CC | found: `~/Documents/brutalist.art/skills/make/show-tell/SKILL.md`; Explain beats E1–E4 planned as show-tell drawings (BEAT-SHEET.md) | drawings in the film batch |
| 5.3 | One landscape film, **≤ 15 min**, Explain (short) → Show (longest) → Try | IN PROGRESS (S05): done, review pending (plan) → CC | BEAT-SHEET.md: 27 beats, budget 14:01 (Explain 2:10, Show 6:15, Try 1:55) | re-check against measured audio |
| 5.4 | Explain: the concept, why games use it, real examples **with sources** (or "my own reading"), the learner and objectives | IN PROGRESS (S05): done, review pending (candidates) → KIRAN | `youtube/claude-liam-jelly-hop-a9/sources.md`: Orkin GDC 2006 (F.E.A.R. FSM), Isla GDC 2005 (Halo 2 HFSM), Zhang 2022 (Dark Souls 3 attack phases); the commitment rule labelled "my own reading" | Kiran confirms; then add to SOURCES.md |
| 5.5 | Show: the technique in more than one scenario with the debug view on, then key lines each followed by the behaviour they produce | IN PROGRESS (S05): done, review pending (plan + tooling) → CC | BEAT-SHEET S1–S3 (F3 on), C1–C6 (`fork.gd` line ranges); COVERAGE-PLAN.md | takes, then narration |
| 5.6 | Try: an exercise from the starter, the check failing with its message, the fix, the check passing, a challenge from the repository | IN PROGRESS (S05): done, review pending (tooling) → CC + KIRAN | `capture/try_terminal.sh` (fresh copy; validated: 4/4 exit 1 → 8/0 exit 0; `capture/try-transcript.txt`) | timed recording in Terminal; the challenge is PENDING on TUTORIAL.md (2.19) |
| 5.7 | Close: what the checks prove and don't, what the tryout showed (or that there wasn't one), one next step, human and AI contributions, the revision shown | CC + KIRAN | — | — |
| 5.8 | Walker opening and summary; Verdict → Your Turn → outro | CC | — | — |
| 5.9 | Reconstructed views, scripted-input captures and held frames labelled | IN PROGRESS (S05): done, review pending (plan) → CC | COVERAGE-PLAN.md: a kind and label for every beat | burn the labels in at render |
| 5.10 | Native 4K landscape render and the skill's QC checks; **Kiran watches the final export** | CC + KIRAN | — | — |
| 5.11 | Beat sheet, script and prompts, evidence and coverage records committed | IN PROGRESS (S05): done, review pending (planning files) → CC | planning files in `youtube/claude-liam-jelly-hop-a9/`; `beat_sheet.json` and `coverage.json` only after the takes (skill rule) | — |
| 5.12 | No MP4 or MP3 or file over 25 MB in GitHub; film in course media storage; filename + SHA-256 | PLANNED | the route is **YouTube, Unlisted**: per TA Zuoyu Wang relaying the professor (2026-09-23), films go on YouTube or in the Canvas ZIP; A3, A5 and A8 were all submitted unlisted on YouTube | keep the original MP4 filename and SHA-256 in README and SUBMISSION.md; test the link in a private window. **Flag:** the A9 page says "designated course media storage" without naming it, and that public YouTube publication is not required. Unlisted is consistent with both, so there's no explicit conflict. |

## 6. Ship it: source and documentation (rubric "GitHub posting", 10 pts)

| # | Requirement | Status | Artifact / evidence | Remaining action |
|---|---|---|---|---|
| 6.1 | Game with technique, tests and debug view; teach/ projects each open on their own; no .godot cache, no credentials | DONE (teach/*/.godot covered by `.godot/`) → AUDIT | .gitignore covers `teach/*/.godot/` | final audit: `git ls-files \| grep -E '\.godot/\|\.env\|key'` |
| 6.2 | README: name, starting point, engine and renderer, run instructions, controls, debug toggle, what A9 added, known limitations, **film link** | DONE except film link | README A9 section (S04) | film link after the upload |
| 6.3 | teach/TUTORIAL.md | KIRAN | — | see 2.19 |
| 6.4 | teach/REPORT.md: learner, objectives, rationale; implementation analysis (architecture, measured cost, limits); **predicted challenges against the tryout and fresh-clone findings** | IN PROGRESS (S05): done, review pending (draft) → KIRAN | `teach/REPORT.md`: §2 and §3 quoted verbatim; rationale PENDING (Kiran); implementation analysis drafted with file:line and log citations; predicted-vs-observed table with both columns PENDING | Kiran writes the rationale, approves or rewrites the analysis, and fills the table after the walkthrough and tryout |
| 6.5 | Licence for teach/ | DONE | `teach/LICENSE` (MIT) | — |
| 6.6 | CLAUDE.md, CHANGE-BRIEF.md, TEST-REPORT.md, FRICTIONAL.md, SOURCES.md | partly | FRICTIONAL: KIRAN (from `sessions/a9/frictional-notes.md`); SOURCES: S04 draft | — |
| 6.7 | Tests, cost script, cited logs for **both** starter and solution, prompts | DONE | `godot/tests/cost_ai.gd`, starter and solution logs, `prompts/a9/` | — |
| 6.8 | claude -p transcripts < ~1 MB, otherwise a **labelled excerpt** | IN PROGRESS (S05): done, review pending | 01 (516 KB) and 02 (198 KB) committed; `scripts/excerpt_session.py` wrote `sessions/a9/03-build-resume.excerpt.md` (28,678 bytes; source 1.80 MB, 839 lines, SHA-256 `034d17c8…a3`) and `sessions/a9/04-review-cost-teach-evidence.excerpt.md` (38,695 bytes; source 1.74 MB, 999 lines, SHA-256 `c06a62e6…6a`); credential scan 0 hits; both full `.jsonl` in `.gitignore` | session 05's transcript: excerpt it the same way if it's over ~1 MB |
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

## Human pass

Every KIRAN row needs Kiran at a screen, or Kiran's own words. The sheets for them:
- `sessions/a9/A9-HUMAN-CHECKS.md`: the CLAUDE.md review (2.6), the debug view in play (4.5), the scenarios and the L key (4.6), and the observation for an inspect-and-revise cycle (4.9);
- `sessions/a9/A9-TRYOUT-KIT.md`: the real tryout (2.22, 4.8), after TUTORIAL.md exists (2.19).

The S05 film tooling can record the Show takes, but they are scripted-input captures. If Kiran's own play is to appear as real captured play (5.1), Kiran records it.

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
