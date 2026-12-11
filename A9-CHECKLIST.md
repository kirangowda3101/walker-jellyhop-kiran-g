# A9 completion checklist: Teach One Game-AI Technique (tag a9)

One row per handout requirement, plus the rubric and the submission instructions. Updated after every batch. Nothing is marked DONE without the evidence named in its row.

**Status values:**
- **DONE**: the evidence exists at the path given.
- **IN PROGRESS (S07)**: session 07 (`prompts/a9/07-*.md`, resumed by session 08) worked on it. It stays in progress until its results have been reviewed. (S06 rows were reviewed by Kiran on 2026-12-09: decisions 1–4 in the session 07 prompt; S05 rows on 2026-12-09: decisions 1–5.)
- Session 04's results were reviewed on 2026-12-09 (`sessions/a9/04-review-bundle.txt`).
- **CC**: still to do; Claude Code batch.
- **KIRAN**: still to do; Kiran (human check, own writing, or a decision).
- **AUDIT**: verified only in the final audit of the a9 tag.

Last updated: 2026-12-10, end of session 10 (Claude Code; Kiran's review pending). Sessions 07/08's work and Kiran's teach/TUTORIAL.md are committed (`1b76e6b`, `53db059`, `00c9b64`); session 10's changes are uncommitted.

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
| 1.13 | Original kept; dated revisions below it | DONE | Revision 1, `a145d36`; Revision 2 committed by Kiran in `3954d08` ("Kiran's decision") | none |

## 2. Build it

| # | Requirement | Status | Artifact / evidence | Remaining action |
|---|---|---|---|---|
| 2.1 | Every existing test run before any change; counts recorded (baseline) | DONE | `sessions/a9/01-report.md` Part B (26 counted + 5 supplemental, all match) | goes into TEST-REPORT (S04) |
| 2.2 | All checks through the course wrapper (the A9 version with GODOT_PROJECT) | DONE | `565d257` (Kiran replaced it himself) | none |
| 2.3 | Result event read after every agent session; git status and diff checked | DONE so far | `sessions/a9/0N-review-bundle.txt` (01–06; 06: `subtype success`, `permission_denials: []`) | repeat for session 07 and every later one |
| 2.4 | CLAUDE.md "Project context" with exact commands for the game, starter and solution, each with a file reference | DONE (agent); Kiran's review pending (2.6) | `86dba3d` + session 04 commit | — |
| 2.5 | CLAUDE.md "Ownership" line (tutorial prose and objectives are Kiran's; agents don't edit them) | DONE (draft) | `86dba3d` | — |
| 2.6 | Agent's CLAUDE.md draft and **Kiran's review committed separately** | REVIEW EDITS APPLIED (S10) → KIRAN commits | Kiran's review edits (`prompts/a9/09-claude-md-review-edits.md`) applied to CLAUDE.md only in session 10 (uncommitted): older sections marked historical, A9 protections line, runnable commands (RR at 30 and 144, cost runs 1–3). Verification runs: `test_a9_rates.gd 144` exit 0, `A9 RATES: 5 checks / 0 failures`; starter `check_detection.gd 60` exit 1, 4 passed / 4 failed (assertions) | commit the CLAUDE.md diff separately as "CLAUDE.md review (Kiran)" |
| 2.7 | Technique doing real work in the game, not a side demo | DONE | `ccdc925`: reactive forks in Level 2 (`godot/game/level2.tscn`, `fork.gd`) | — |
| 2.8 | Existing behaviour pinned, change kept apart from re-pin | DONE | Level 1 stays in CYCLE mode; R9 plus 31 earlier runs match the baseline | — |
| 2.9 | Behaviour tests drive the real loop, with deterministic input and timing | DONE | S04 audit: no decision calls or state writes; input only through `Input.parse_input_event`; `brief-values-pinned` check added (control: detection 200 → fail, `logs/godot_test_a9_detection_60fps_mutation_detect200.log`); 13/13 reruns pass | S04 Part 1 audits the tests for direct decision calls, state writes and loosened values |
| 2.10 | CPU cost measured (A6 method, max agents, debug off, 3 fresh processes) | DONE | Apple M4: 0.0102 / 0.0092 / 0.0074 ms per fork per tick in 3 fresh processes, under the 0.02 budget; `logs/godot_cost_ai_60fps_run{1,2,3}.log`, `evidence/cost-ai-*.json` (failed attempt kept and labelled) | — |
| 2.11 | Debug visualization toggled by an input action | DONE | `ai_debug_view.gd`, `toggle_ai_debug` (F3, Level 2); `test_a9_debug` 7/0 | human check 4.5 |
| 2.12 | Runs in more than one scenario | DONE (headless) | 3 scenarios, CHANGE-BRIEF §4.6; R7 test | human check 4.6 |
| 2.13 | teach/solution and teach/starter, standalone, greybox | DONE (leak check in S05) | `teach/solution/`, `teach/starter/`, greybox, own project.godot each | — |
| 2.14 | ≥3 exercises, each mapped to an objective | DONE | ex1 ↔ obj 1 `check_detection.gd`; ex2 ↔ obj 2 `check_telegraph.gd`; ex3 ↔ obj 3 `check_recovery.gd` | — |
| 2.15 | Each check fails on the starter **on an assertion** with a teaching message, not a script error | DONE; S06 rerun | S06 rerun after labelling the rigs: starter detection 4 / 4, telegraph 4 / 2, recovery 2 / 5, all exit 1, 0 error patterns; the logs are byte-identical to S05's committed ones (`git diff logs/` empty). Wrong answers (S05, `logs/a9-wrong-ex{1,2,3}_*.log`) print the §5 messages word for word; both kinds of failure are recorded in CHANGE-BRIEF Revision 2 | — |
| 2.16 | Each check passes on the solution | DONE; S06 rerun | solution 8/0, 6/0, 7/0, exit 0, after the S06 labelling (`logs/solution_check_*_60fps.log`, unchanged bytes) | — |
| 2.17 | Identical check file in both projects | DONE; S06 re-checked | `cmp` identical for `check_base`, `check_detection`, `check_telegraph`, `check_recovery` after S06; check files not edited; the rig files `ex2_fork.gd` and `ex3_fork.gd` are also identical across the projects | — |
| 2.18 | No solution code in the starter | DONE (S05 fix; Kiran approved the rigs 2026-12-09) + labelled (S06) → AUDIT | S05 removed `common/provided.gd`; Ex2 and Ex3 use a fixed per-scene rig; control: the Ex2 rig in the Ex1 stub fails 3 / 5 (`logs/a9-rigcopy-ex1_check_detection_60fps.log`). S06 (decision 1): `SCRIPTED SCAFFOLDING - not part of the technique` header in `ex2_commit/ex2_fork.gd` and `ex3_recover/ex3_fork.gd` in both projects, explaining the Track timing and the aim display, plus an on-screen `scripted setup` tag (Ex2 and Ex3 only; seen in a rendered frame). `teach/REPORT.md` §2.5 | final audit re-checks |
| 2.19 | teach/TUTORIAL.md, **written by Kiran**: theory at the learner's level, progression from the starter, one section per exercise with its objective and the exact check command, diagrams (image or Mermaid), a challenge beyond the exercises; the L key and opening Level 2 directly | WRITTEN (Kiran, `53db059`); TECHNICAL REVIEW DONE (S10) → KIRAN | facts packet for writing it: `sessions/a9/TUTORIAL-PACKET.md` (S06): opening the projects, per-exercise functions and Brain fields, clock conventions, commands, real outputs, the scaffolding, the state display, three challenge options (A verified: `logs/a9-ext-lost{120,40}_check_detection_60fps.log`), the Level 2 routes | **S10:** `teach/TUTORIAL.md` exists, written by Kiran (`53db059`); it states the decided challenge (Option A, 120 / 30). Technical review `sessions/a9/TUTORIAL-REVIEW.md`: all 8 commands run as written match the tutorial (starter 4/4, 4/2, 2/5 exit 1 on assertions; solution 8/0, 6/0, 7/0 exit 0; imports exit 0); 2 factual corrections (l. 144, l. 238) and 6 optional clarity points proposed, none applied; Mermaid checked by hand only (install of a parser denied). SOURCES.md A9 authorship line added | Kiran decides on the review's corrections (**pending**); any Claude edits you adopt go in SOURCES.md |
| 2.20 | teach/DEBUGGING.md from **real** failures (symptom, check output or observation, fix) | DRAFT (S04–S06) → KIRAN review | `teach/DEBUGGING.md`: S05 D1–D5; S06 E1 (stale line references, mine), E2 (PDF fetched as bytes), E3 (import abort, retried), E4 (drawing overlap), E5 (excerpt scan matched its own grep); PENDING header kept | Kiran reviews; add tryout and fresh-clone entries |
| 2.21 | Fresh clone, follow the tutorial exactly as written, record every break | DONE (assisted) 2026-12-10 | clone of b925fd4; Ex1 8/0, Ex2 6/0, Ex3 7/0; setup finding fixed in TUTORIAL.md | after the tutorial is written: record in TEST-REPORT and DEBUGGING, fix the tutorial |
| 2.22 | Real tryout: date, attempt, where stuck, what the check said, **actual words**, the tutorial change made | DONE 2026-12-10 (participant AN, Exercise 1, 8/0) | sessions/a9/A9-TRYOUT-AN.md; evidence/a9-tryout-AN/; tutorial revised (first-tick worked example) | **Required for full marks (4/4); without one the rubric caps it at 1/4.** Book a person now; run it only after TUTORIAL.md exists; never invent it |

## 3. Agent-mistake watch list (from the handout)

| # | Mistake | Status | Evidence | Action |
|---|---|---|---|---|
| 3.1 | A test calls the decision function directly | DONE | S04 Part 1 grep audit | — |
| 3.2 | A check sets a value and reads it back | DONE | starter runs FAIL; the pin control fails on drift | — |
| 3.3 | Counting instead of watching | KIRAN | — | debug view in play (4.5) |
| 3.4 | Godot 3 API | DONE so far | 0 SCRIPT ERROR in the A9 logs | final audit greps again |
| 3.5 | A refused command followed by an invented "expected output" | DONE so far | sessions 01–03: `permission_denials: []`; session 04: one denial, rerun without the removal and the real output reported (DEBUGGING D2); session 05: 0 denial events (`sessions/a9/05-fixes-excerpts-report-film-prep.excerpt.md`); session 06: 0 denial events, `permission_denials: []` (`sessions/a9/06-packet-film-assets-report.excerpt.md`, S07) | check session 07 and later |
| 3.6 | Solution code copied into the starter | DONE (Kiran approved the rigs and their labels, 2026-12-09) → AUDIT | see 2.18 | final audit re-checks |

## 4. Use it: TEST-REPORT.md (source revision, Godot version, renderer)

| # | Requirement | Status | Artifact / evidence | Remaining action |
|---|---|---|---|---|
| 4.1 | Baseline: every earlier test before and after, pinned rate, counts | DONE | TEST-REPORT A9 section | — |
| 4.2 | Technique behaviour: each rule's test output and mode | DONE | TEST-REPORT A9; `logs/godot_test_a9_*` | — |
| 4.3 | Price: baseline and per-agent cost at max agents against the budget | DONE | TEST-REPORT A9; cost runs | — |
| 4.4 | Exercise checks: starter FAIL (on an assertion) and solution PASS, with both logs | DONE; S05 rerun | TEST-REPORT A9 (S05 rerun note added; two stale log line references fixed); teach logs | — |
| 4.5 | **HUMAN:** debug view toggled in play; does it show the asserted decision? | DONE 2026-12-10 (gameplay pass 1) | A9-HUMAN-RECORD; TEST-REPORT | Level 2 (F6 on `level2.tscn`), F3 |
| 4.6 | **HUMAN:** in play, every scenario, several times; does it do its job, and do the boundaries hold? | DONE 2026-12-10 (passes 1 and 2; all rows observed) | A9-HUMAN-RECORD gameplay passes 1-2; TEST-REPORT | scenarios 1–3, the L key from Level 1's win screen, N mutes, Enter replays |
| 4.7 | **HUMAN:** fresh-clone walkthrough of the tutorial | DONE (assisted) 2026-12-10 | TEST-REPORT and A9-HUMAN-RECORD section 6 | see 2.21 |
| 4.8 | **HUMAN:** tryout (who, when, which exercise, where stuck, actual words, change made) | DONE 2026-12-10 | TEST-REPORT tryout row; A9-TRYOUT-AN.md | see 2.22 |
| 4.9 | ≥1 inspect-and-revise cycle driven by an observation (a misread check message, or a wrong decision seen in the debug view) | DONE 2026-12-10 | setup difficulty and Fn + F3, then the TUTORIAL.md revision (Kiran approved) | record what you observe in 4.5, 4.6 or 4.8; Claude Code applies the fix; log it in FRICTIONAL |
| 4.10 | No failing assertion deleted and no expected value weakened | DONE → AUDIT | S04 Part 1: no value looser than the brief; values pinned | final audit |

## 5. Ship it: film (rubric "Show-and-tell film", 12 pts)

| # | Requirement | Status | Artifact / evidence | Remaining action |
|---|---|---|---|---|
| 5.1 | Brutalist **godot-walkthrough** workflow with the walker modifier (Show needs real captured play) | FINAL RENDER DONE (S11) → KIRAN watches | S06 takes (rev `18a5abc`) in the final film; `./art godot-waikthrough --check` PASS (10 features, 14 intervals, 6 captures at 3840×2160); scripted-input labels kept; Kiran's play is quoted (B01K, K1B), never shown as footage (`youtube/claude-liam-jelly-hop-a9/CAPTURE.md`, "Session 11: final render") | Kiran's final viewing (5.10) |
| 5.2 | show-tell skill for Explain (one drawn picture per beat), if it's in the checkout | DONE for the draft (S07) → KIRAN review | E1–E4 (and Close drawings K1, K4) rendered at 3840 × 2160 by `./art run`; Gate A, W, B clean (E2's caption moved inside the safe area after a strict Gate B warning) | — |
| 5.3 | One landscape film, **≤ 15 min**, Explain (short) → Show (longest) → Try | DONE (S11), measured on the final master | total **10:47.9**; opening 0:48.2, Explain 1:17.9, **Show 4:04.1** (longest), Try 1:30.6, Close 2:17.2, closing block 0:49.9; Try before Close (`youtube/claude-liam-jelly-hop-a9/CAPTURE.md`, "Session 11: final render") | — |
| 5.4 | Explain: the concept, why games use it, real examples **with sources** (or "my own reading"), the learner and objectives | IN PROGRESS (S06): sources set → KIRAN review | Kiran's decision 4: one primary source, Orkin, GDC 2006, pp. 1–2, quotes verified verbatim from the PDF text in S06 (`youtube/claude-liam-jelly-hop-a9/sources.md`); the committed telegraph is "our design choice"; Dark Souls blog removed, Halo 2 not used; added to SOURCES.md A9 | Kiran reviews the wording in SCRIPT.md E2/E3 |
| 5.5 | Show: the technique in more than one scenario with the debug view on, then key lines each followed by the behaviour they produce | IN PROGRESS (S06): takes + draft narration → CC | takes S1–S6 (CAPTURE.md); C1–C6 code beats; draft narration in `youtube/claude-liam-jelly-hop-a9/SCRIPT.md` | narration review, then TTS and assembly |
| 5.6 | Try: an exercise from the starter, the check failing with its message, the fix, the check passing, a challenge from the repository | DONE (S11) → KIRAN watches | T1–T3 reconstruction stills of the real S06 run (labelled); **new T2W**: the tutorial's first-tick worked example, typeset from `teach/TUTORIAL.md` §3; **T4** now typeset from `teach/TUTORIAL.md` §8 (Option A, 120/30, TRACK tick to 119 then IDLE tick 0, cooldown 30; the check doesn't test the timeout), fragments checked verbatim by `tools/make_reel.py` (`youtube/claude-liam-jelly-hop-a9/CAPTURE.md`, "Session 11: final render") | — |
| 5.7 | Close: what the checks prove and don't, what the tryout showed (or that there wasn't one), one next step, human and AI contributions, the revision shown | DONE (S11) → KIRAN watches | K1 (checks prove / don't); K1B Kiran (b) verbatim; K2 the tryout, bounded (one participant, AN, Exercise 1, ~18 min, help locating files, one boundary hint, 8/8; first-tick uncertainty → worked example; one person, one exercise; Ex 2–3 not tried by a learner); K3 Kiran (c) verbatim, marked future work; K4 + K4K Kiran (d) verbatim; K5 "Game source as captured: 18a5abc (unchanged through 83b9bab)", the AI-voice statement and "linked in the description". No PENDING card or silence remains (`youtube/claude-liam-jelly-hop-a9/CAPTURE.md`, "Session 11: final render") | — |
| 5.8 | Walker opening and summary; Verdict → Your Turn → outro | DONE (S11) → KIRAN watches | B00 (illustrative reconstruction; new title on the composer), B01 + B01K (Kiran (a) verbatim), BVDT bounded verdict (checks: rules hold in tested scenarios; Kiran's play: readable and dodgeable; one learner passed Exercise 1; nothing beyond), BHTF, BOUT with the confirmed title "Teach a Fork to Think: a State Machine in Godot 4" re-made (card and voice); `bookend_check` PASS (`youtube/claude-liam-jelly-hop-a9/CAPTURE.md`, "Session 11: final render") | — |
| 5.9 | Reconstructed views, scripted-input captures and held frames labelled | IN PROGRESS (S07/08) → KIRAN review | every gameplay frame carries the take's `Scripted input — real game, not human play` plus a film excerpt label (real speed / replay with speed / held frame); Try stills labelled "Reconstruction of a real run (log: …)"; T4 "Typeset from … — not a screenshot"; C6 "Reconstruction of log lines" | — |
| 5.10 | Native 4K landscape render and the skill's QC checks; **Kiran watches the final export** | FINAL RENDER + QC DONE (S11); **Kiran's viewing PENDING** → KIRAN | `claude-liam-jelly-hop-a9.mp4` (outside git), 212,432,820 bytes, 647.933 s, 3840 × 2160, 30 fps, SHA-256 `08eec095fe01b7ab40a4c7267cf5aec30eedfb693ab427608603fc4b81ae5a7c`, path `~/Documents/jellyhop-a9-film-work/film-final-20261210/exports/landscape/`; Gate V strict 0 BLOCKER / 0 MAJOR (76 frames, run 1), GATE T PASS, master_check PASS, loudness −24.52 LUFS / −2.89 dBTP PASS, bookend PASS, coverage PASS, whisper 38 beats (S5 0.865 REVIEW inspected: ASR artefact on "Esc"), contact sheet inspected (`youtube/claude-liam-jelly-hop-a9/CAPTURE.md`, "Session 11: final render"). The draft record (S07/08) is unchanged | Kiran watches the final export start to finish with sound (A9-HUMAN-RECORD.md §8); note Kokoro's "Kiran" pronunciation (CAPTURE.md) |
| 5.11 | Beat sheet, script and prompts, evidence and coverage records committed | RECORDS WRITTEN (S11) → KIRAN commits | `youtube/claude-liam-jelly-hop-a9/`: SCRIPT.md (final narration), BEAT-SHEET.md and COVERAGE-PLAN.md (S11 notes), `tools/` (make_reel, make_timeline, recut, **whisper_check**), `draft/` (unchanged), **`final/`** (beat_sheet.json, coverage.json, clips.json, FACTCHECK, SHOTLIST, PROMPTS, `qc/`); media ignored | — |
| 5.12 | No MP4 or MP3 or file over 25 MB in GitHub; film in course media storage; filename + SHA-256 | PLANNED | the route is **YouTube, Unlisted**: per TA Zuoyu Wang relaying the professor (2026-09-23), films go on YouTube or in the Canvas ZIP; A3, A5 and A8 were all submitted unlisted on YouTube | keep the original MP4 filename and SHA-256 in README and SUBMISSION.md; test the link in a private window. **Flag:** the A9 page says "designated course media storage" without naming it, and that public YouTube publication is not required. Unlisted is consistent with both, so there's no explicit conflict. |

## 6. Ship it: source and documentation (rubric "GitHub posting", 10 pts)

| # | Requirement | Status | Artifact / evidence | Remaining action |
|---|---|---|---|---|
| 6.1 | Game with technique, tests and debug view; teach/ projects each open on their own; no .godot cache, no credentials | DONE (teach/*/.godot covered by `.godot/`) → AUDIT | .gitignore covers `teach/*/.godot/` | final audit: `git ls-files \| grep -E '\.godot/\|\.env\|key'` |
| 6.2 | README: name, starting point, engine and renderer, run instructions, controls, debug toggle, what A9 added, known limitations, **film link** | DONE except film link | README A9 section (S04); S07 check: all present except the film link (`**Film:** PENDING.`); S07 fixed README.md:363 (Exercises 2–3 = scripted scaffolding rig; Kiran's decision 2) | film link after the upload |
| 6.3 | teach/TUTORIAL.md | WRITTEN (Kiran, `53db059`) → KIRAN | technical review `sessions/a9/TUTORIAL-REVIEW.md` (S10) | see 2.19 |
| 6.4 | teach/REPORT.md: learner, objectives, rationale; implementation analysis (architecture, measured cost, limits); **predicted challenges against the tryout and fresh-clone findings** | IN PROGRESS (S06): §2 updated → KIRAN | `teach/REPORT.md`: §2.5 the Ex2/Ex3 scaffolding and why, §2.6 film coverage; scenario 2 and the human-check sheet corrected; rationale and predicted-vs-observed still PENDING | Kiran writes the rationale and fills the table after the walkthrough and tryout |
| 6.5 | Licence for teach/ | DONE | `teach/LICENSE` (MIT) | — |
| 6.6 | CLAUDE.md, CHANGE-BRIEF.md, TEST-REPORT.md, FRICTIONAL.md, SOURCES.md | partly | FRICTIONAL: KIRAN (from `sessions/a9/frictional-notes.md`); SOURCES: S04 draft | — |
| 6.7 | Tests, cost script, cited logs for **both** starter and solution, prompts | DONE | `godot/tests/cost_ai.gd`, starter and solution logs, `prompts/a9/` | — |
| 6.8 | claude -p transcripts < ~1 MB, otherwise a **labelled excerpt** | DONE through S10 (S11) | 01 and 02 committed; excerpts 03, 04 (S05) and **05** (S06: `sessions/a9/05-fixes-excerpts-report-film-prep.excerpt.md`, 43,449 bytes; source 3,598,001 bytes, 990 lines, SHA-256 `e6a38122…76c6`; scan 8 hits, all in session 05's own grep command, 2 redactions of that command, no credential); all three `.jsonl` in `.gitignore`. **S07:** `sessions/a9/06-packet-film-assets-report.excerpt.md`, 36,274 bytes; source 7,403,012 bytes, 795 lines, SHA-256 `6ab58f08…9dedc`; 100 tool calls, 0 tool errors, 0 denial events; scan 0 hits, 0 redactions; the raw `.jsonl` added to `.gitignore`. **S10:** `sessions/a9/07-film-assembly-presubmission.excerpt.md`, 31,658 bytes; source 4,333,405 bytes, 758 lines, SHA-256 `de4a58f4eed3c76570db459a4158b35802bb81b1a7682a5a64c5c75110841158`; 96 tool calls, 1 tool error, 0 denial events; scan 6 hits (all in session 07's own credential-grep commands), 0 redactions. `sessions/a9/08-resume-render-and-checks.excerpt.md`, 25,021 bytes (label says it resumed session 07; same `session_id`); source 2,357,480 bytes, 505 lines, SHA-256 `4e0bcd52789c0657160a49a824c0ba59abf4befb70f275d1a55d5aa07ac316d1`; 40 tool calls, 2 tool errors, 0 denial events; scan 3 hits (its own grep command, its description, and the word "task-notification"), 0 redactions. Both raw `.jsonl` in `.gitignore`. **S11:** `sessions/a9/10-claude-md-tutorial-review-excerpts.excerpt.md` (labelled: its prompt also applied prompt 09's CLAUDE.md edits, so prompt 09 never ran on its own; note in `prompts/a9/README.md`); source 1,031,651 bytes, 334 lines, SHA-256 `8cb0a3b90f31292ea1b4f2282ca46b0cdfb868f005104409a14436761ae94afa`; 53 tool calls, 1 tool error, 1 denial; scan 1 hit (the words "task-notification" in its report), 0 redactions; raw `.jsonl` added to `.gitignore` | session 11's own transcript (`11-final-render.jsonl`, in `.gitignore`) was still being written at the end of S11: excerpt it in the audit session |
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
| 8.1 | SOURCES.md credits the starting point, assets, commercial-game sources, collaborators and tools; what AI did; what you did | DRAFT (S04; S06 added the film source and tools; S10 the TUTORIAL.md authorship line) → KIRAN review | SOURCES.md A9: Orkin GDC 2006 (film), film tools; TUTORIAL.md structure and Mermaid diagram drafted by Claude (claude.ai), explanations by Kiran | review it; add the narration credits later |
| 8.2 | Be able to explain any line of the implementation | KIRAN | read `fork.gd`'s REACTIVE path and `harmless_in` |
| 8.3 | Predict what a check prints for a wrong answer before running it | KIRAN | use the three wrong-answer runs from S04 |
| 8.4 | Show why a check fails on the starter | KIRAN | — |

## 9. Verify and submit to Canvas (and the audit)

| # | Requirement | Status | Remaining action |
|---|---|---|---|
| 9.1 | Clone the **a9 tag** into a fresh folder; import each project once | REHEARSED (S07) → AUDIT | rehearsed on HEAD `9b56227` (`/tmp/a9-rehearsal-20261210-000331`): `godot`, `teach/starter`, `teach/solution` each imported on the first attempt, exit 0 (no second import needed this time); the final audit on tag a9 is pending |
| 9.2 | Every game test at its pinned rate; counts match TEST-REPORT | REHEARSED (S07) → AUDIT | rehearsed on HEAD `9b56227`: the 26 counted earlier runs and all 13 A9 runs exit 0 with the TEST-REPORT counts, no difference; no error pattern in any log the sweep wrote; the final audit on tag a9 is pending |
| 9.3 | Every solution check PASS; every starter check FAIL on an assertion | REHEARSED (S07) → AUDIT | rehearsed on HEAD `9b56227`: starter 4/4, 4/2, 2/5 (exit 1, assertion failures only); solution 8/0, 6/0, 7/0 (exit 0); the final audit on tag a9 is pending |
| 9.4 | Follow the tutorial's first exercise from that clone | KIRAN (AUDIT) | the S07 rehearsal on `9b56227` only ran the checks (TUTORIAL.md did not exist then; it does since `53db059`); following it from a fresh clone of tag a9 is PENDING (Kiran); the final audit on tag a9 is pending |
| 9.5 | Source ZIP of the same revision, with no caches, credentials or large media | REHEARSED (S07) → AUDIT | rehearsed on HEAD `9b56227`: `git archive` ZIP 241,752,544 bytes, 1,494 entries; no `.godot/`, no mp4/avi/mkv/mov/wav/mp3, largest file 21,249,991 bytes (< 25 MB), no `.jsonl` over 1 MB, no credential-shaped value (only words and the scan commands themselves); the final audit on tag a9 is pending |
| 9.6 | SUBMISSION.md, every field filled | IN PROGRESS (S07): draft → KIRAN | S07: A9 block appended below the A6 and A7 blocks, repository facts filled; tag and SHA, final film revision, film URL and SHA-256, tryout, summary and final limitations wording PENDING; Kiran fills them after the film and the tryout |
| 9.7 | Film revision and final commit both identified; the final commit doesn't change the game source | AUDIT | `git diff <film-rev> <final> -- godot/ teach/` must be empty |
| 9.8 | Canvas note gives the final SHA; Canvas, GitHub and the film all refer to the same work | KIRAN | — |
| 9.9 | Reviewer access to the repo and the media tested | KIRAN | open the links in a private browser window |

## Human pass

Every KIRAN row needs Kiran at a screen, or Kiran's own words. The sheets for them:
- `sessions/a9/A9-HUMAN-RECORD.md`, the single human record sheet, which replaces A9-HUMAN-CHECKS.md: the CLAUDE.md review (2.6), the debug view in play (4.5), the scenarios and the L key (4.6), and the observation for an inspect-and-revise cycle (4.9). All results there are PENDING.
- `sessions/a9/A9-TRYOUT-KIT.md`: the real tryout (2.22, 4.8), after TUTORIAL.md exists (2.19).

The S06 film takes are scripted-input captures of the real game, labelled on every frame. They are not human play, and they don't replace 4.5 or 4.6.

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
