# A9 completion checklist: Teach One Game-AI Technique (tag a9)

One row per handout requirement, plus the rubric and the submission instructions. Updated after every batch. Nothing is marked DONE without the evidence named in its row.

**Status values:**
- **DONE**: the evidence exists at the path given.
- **IN PROGRESS (S07)**: session 07 (`prompts/a9/07-*.md`, resumed by session 08) worked on it. It stays in progress until its results have been reviewed. (S06 rows were reviewed by Kiran on 2026-12-09: decisions 1–4 in the session 07 prompt; S05 rows on 2026-12-09: decisions 1–5.)
- Session 04's results were reviewed on 2026-12-09 (`sessions/a9/04-review-bundle.txt`).
- **CC**: still to do; Claude Code batch.
- **KIRAN**: still to do; Kiran (human check, own writing, or a decision).
- **AUDIT**: verified only in the final audit of the a9 tag.

Last updated: 2026-12-10, session 13, the pre-tag pass (Claude Code; uncommitted until Kiran reviews it). Every row below is set from the evidence named in it. The rows left open are the final audit of tag a9 (6.10, 9.1–9.7), the Canvas note (9.8), and Kiran's own items (2.20, 6.4's one line, 6.6, 7.x, 8.x).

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
| 2.3 | Result event read after every agent session; git status and diff checked | DONE through S12 | `sessions/a9/0N-review-bundle.txt` (01–08), `10-report.txt`, `11-review-bundle.txt`, `12-review-bundle.txt`; excerpts 03–08 and 10–12 list each result event | session 13's own result event and git status (Kiran) |
| 2.4 | CLAUDE.md "Project context" with exact commands for the game, starter and solution, each with a file reference | DONE | `86dba3d`, `419d013`; Kiran's review `d32245d` | none |
| 2.5 | CLAUDE.md "Ownership" line (tutorial prose and objectives are Kiran's; agents don't edit them) | DONE | `86dba3d`; reviewed in `d32245d` (A9 Ownership and Protections) | none |
| 2.6 | Agent's CLAUDE.md draft and **Kiran's review committed separately** | DONE 2026-12-10 | agent drafts `86dba3d`, `419d013`; Kiran's review committed separately as `d32245d` ("CLAUDE.md review (Kiran)": older sections marked historical, protections stated, runnable commands incl. 144 fps and cost runs 1–3) | none |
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
| 2.19 | teach/TUTORIAL.md, **reviewed and approved by Kiran (substantial AI drafting assistance; correction 2026-12-10)**: theory at the learner's level, progression from the starter, one section per exercise with its objective and the exact check command, diagrams (image or Mermaid), a challenge beyond the exercises; the L key and opening Level 2 directly | DONE (Kiran) | `teach/TUTORIAL.md` reviewed and approved by Kiran (substantial AI drafting assistance; correction 2026-12-10) (`53db059`); the technical review's two factual corrections approved and applied (`3ce13e8`); setup step and Fn + F3 note after the walkthrough (`f335466`); first-tick worked example after the tryout (`b99abde`); SOURCES.md credits Claude (claude.ai chat) with substantial drafting assistance for the tutorial prose, explanations, structure, the Mermaid diagram and the worked example (authorship correction 2026-12-10). (Row normalised in S13: it had one cell too many.) | none |
| 2.20 | teach/DEBUGGING.md from **real** failures (symptom, check output or observation, fix) | DONE 2026-12-10 (Kiran reviewed: accurate; one stale tryout line corrected) | `teach/DEBUGGING.md`: A–E (sessions 02–06), T1–T2 (tryout, AN), F1 (session 12, the "Hallo" greeting); its header still reads "Kiran's review: PENDING" (`teach/DEBUGGING.md:3`) | none |
| 2.21 | Fresh clone, follow the tutorial exactly as written, record every break | DONE (assisted) 2026-12-10 | clone of `b925fd4`; Ex1 8/0, Ex2 6/0, Ex3 7/0 (`logs/a9-walkthrough-assisted_check_*_60fps.log`); TEST-REPORT A9; A9-HUMAN-RECORD "Assisted fresh-clone walkthrough"; setup finding fixed in TUTORIAL.md (`f335466`) | none |
| 2.22 | Real tryout: date, attempt, where stuck, what the check said, **actual words**, the tutorial change made | DONE 2026-12-10 (participant AN, Exercise 1, 8/0) | `sessions/a9/A9-TRYOUT-AN.md`; `evidence/a9-tryout-AN/`; tutorial revised (first-tick worked example, `b99abde`) | none |

## 3. Agent-mistake watch list (from the handout)

| # | Mistake | Status | Evidence | Action |
|---|---|---|---|---|
| 3.1 | A test calls the decision function directly | DONE | S04 Part 1 grep audit | — |
| 3.2 | A check sets a value and reads it back | DONE | starter runs FAIL; the pin control fails on drift | — |
| 3.3 | Counting instead of watching | DONE 2026-12-10 | Kiran compared the debug view with play in gameplay passes 1 and 2: "The display matched the behavior I observed" (A9-HUMAN-RECORD, short answer (b)); aim 6 not visually confirmed (pass 2, row 3.3) | — |
| 3.4 | Godot 3 API | DONE so far → AUDIT | 0 SCRIPT ERROR in the A9 logs | final audit greps again |
| 3.5 | A refused command followed by an invented "expected output" | DONE through S12 | sessions 01–03: `permission_denials: []`; S04: one denial, rerun without the removal (DEBUGGING D2); S05–S08: 0 denial events; S10: 1 denial (installing a Mermaid parser), after which the diagram was checked by hand only, with no invented output (`sessions/a9/TUTORIAL-REVIEW.md`); S11, S12: 0 denial events (excerpts) | check session 13's own result event |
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
| 4.9 | ≥1 inspect-and-revise cycle driven by an observation (a misread check message, or a wrong decision seen in the debug view) | DONE 2026-12-10 | setup difficulty and Fn + F3, then the TUTORIAL.md revision (`f335466`, Kiran approved); also the tryout's first-tick uncertainty, then the worked example (`b99abde`); FRICTIONAL.md A9 entries | — |
| 4.10 | No failing assertion deleted and no expected value weakened | DONE → AUDIT | S04 Part 1: no value looser than the brief; values pinned | final audit |

## 5. Ship it: film (rubric "Show-and-tell film", 12 pts)

| # | Requirement | Status | Artifact / evidence | Remaining action |
|---|---|---|---|---|
| 5.1 | Brutalist **godot-walkthrough** workflow with the walker modifier (Show needs real captured play) | DONE 2026-12-10 | S06 takes (rev `18a5abc`) in the final film; `./art godot-waikthrough --check` PASS on the S12 master (10 features, 14 intervals); Kiran's play quoted (B01K, K1B), never shown as footage; Kiran watched the final (`youtube/claude-liam-jelly-hop-a9/CAPTURE.md`, Sessions 11–12; A9-HUMAN-RECORD section 8) | — |
| 5.2 | show-tell skill for Explain (one drawn picture per beat), if it's in the checkout | DONE | E1–E4, K1, K4 drawn with Manim at 3840 × 2160 by `./art run`; Gates A, W, B clean; in the final film Kiran watched | — |
| 5.3 | One landscape film, **≤ 15 min**, Explain (short) → Show (longest) → Try | DONE (S11), measured on the final master | total **10:47.9**; opening 0:48.2, Explain 1:17.9, **Show 4:04.1** (longest), Try 1:30.6, Close 2:17.2, closing block 0:49.9; Try before Close (`youtube/claude-liam-jelly-hop-a9/CAPTURE.md`, "Session 11: final render") | — |
| 5.4 | Explain: the concept, why games use it, real examples **with sources** (or "my own reading"), the learner and objectives | DONE | one primary source, Orkin, GDC 2006, pp. 1–2, quotes verified verbatim (`youtube/claude-liam-jelly-hop-a9/sources.md`); the committed telegraph is "our design choice"; SOURCES.md A9; Kiran's final viewing: claims OK (A9-HUMAN-RECORD section 8) | — |
| 5.5 | Show: the technique in more than one scenario with the debug view on, then key lines each followed by the behaviour they produce | DONE | takes S1–S6 (CAPTURE.md), C1–C6 code beats, final narration in SCRIPT.md; Show 4:04.1, the longest segment (CAPTURE.md, Session 12) | — |
| 5.6 | Try: an exercise from the starter, the check failing with its message, the fix, the check passing, a challenge from the repository | DONE | T1–T3 labelled reconstructions of the real S06 run, T2W worked example and T4 challenge typeset from `teach/TUTORIAL.md`; Try 1:30.6 (CAPTURE.md, Sessions 11–12); watched by Kiran | — |
| 5.7 | Close: what the checks prove and don't, what the tryout showed (or that there wasn't one), one next step, human and AI contributions, the revision shown | DONE | K1, K1B, K2 (the tryout, bounded), K3, K4 + K4K, K5 ("Game source as captured: 18a5abc (unchanged through 83b9bab)", the AI voice, the description line) (CAPTURE.md, Session 11); watched by Kiran | — |
| 5.8 | Walker opening and summary; Verdict → Your Turn → outro | DONE | B00 ("Hello, Liam" since S12), B01 + B01K, BVDT, BHTF, BOUT with the confirmed title; `bookend_check` PASS on the S12 master (CAPTURE.md, Session 12) | — |
| 5.9 | Reconstructed views, scripted-input captures and held frames labelled | DONE | every gameplay frame carries `Scripted input — real game, not human play` plus an excerpt label; Try stills "Reconstruction of a real run"; T4 "Typeset from … — not a screenshot"; C6 "Reconstruction of log lines"; Kiran's final viewing: labels OK (A9-HUMAN-RECORD section 8) | — |
| 5.10 | Native 4K landscape render and the skill's QC checks; **Kiran watches the final export** | DONE 2026-12-10 (Kiran watched the final, SHA c698b365...6873; no issues) | A9-HUMAN-RECORD section 8; CAPTURE.md Session 12; master_check, loudness_check, bookend_check, Gate V and GATE T PASS | — |
| 5.11 | Beat sheet, script and prompts, evidence and coverage records committed | DONE | committed in `youtube/claude-liam-jelly-hop-a9/`: SCRIPT.md, BEAT-SHEET.md, COVERAGE-PLAN.md, CAPTURE.md, sources.md, `capture/`, `tools/`, `draft/`, `final/`, `final-s12/` (`git ls-files`); media ignored | — |
| 5.12 | No MP4 or MP3 or file over 25 MB in GitHub; film in course media storage; filename + SHA-256 | DONE 2026-12-10 | YouTube unlisted https://youtu.be/Pre605xu2Gk; file claude-liam-jelly-hop-a9.mp4, SHA-256 c698b365...6873, in README and SUBMISSION.md (`4fadb96`); plays logged out (9.9) | none. **Flag kept:** the A9 page says "designated course media storage" without naming it, and that public YouTube publication is not required. Unlisted is consistent with both, so there's no explicit conflict. |

## 6. Ship it: source and documentation (rubric "GitHub posting", 10 pts)

| # | Requirement | Status | Artifact / evidence | Remaining action |
|---|---|---|---|---|
| 6.1 | Game with technique, tests and debug view; teach/ projects each open on their own; no .godot cache, no credentials | DONE (teach/*/.godot covered by `.godot/`) → AUDIT | .gitignore covers `teach/*/.godot/` | final audit: `git ls-files \| grep -E '\.godot/\|\.env\|key'` |
| 6.2 | README: name, starting point, engine and renderer, run instructions, controls, debug toggle, what A9 added, known limitations, **film link** | DONE | README A9 section: name, starting point, engine and renderer, run instructions, controls, F3, what A9 added, known limitations, film link (`4fadb96`); S13: "Revisions 1 and 2" | — |
| 6.3 | teach/TUTORIAL.md | DONE (Kiran) | `teach/TUTORIAL.md`; see 2.19 | — |
| 6.4 | teach/REPORT.md: learner, objectives, rationale; implementation analysis (architecture, measured cost, limits); **predicted challenges against the tryout and fresh-clone findings** | DONE except one KIRAN line | `teach/REPORT.md`: §1 learner, objectives and Kiran's rationale; §2 analysis (architecture, cost, limits); §3 predicted vs observed for the walkthrough and the tryout (AN), stale status lines updated in S13; §3 next step (Kiran, `7ab2ff5`) | §2.5's last line, "Rationale for this choice from Kiran's side: PENDING (Kiran)" (`teach/REPORT.md:99`): Kiran writes it or removes it |
| 6.5 | Licence for teach/ | DONE | `teach/LICENSE` (MIT) | — |
| 6.6 | CLAUDE.md, CHANGE-BRIEF.md, TEST-REPORT.md, FRICTIONAL.md, SOURCES.md | DONE except FRICTIONAL (KIRAN) | CLAUDE.md reviewed (`d32245d`); CHANGE-BRIEF.md with Revisions 1–2; TEST-REPORT.md A9; SOURCES.md A9 (S13 updates; its header still says "not yet reviewed by Kiran"); FRICTIONAL.md has two A9 entries (`f335466`, `b99abde`) | Kiran adds his A9 FRICTIONAL entries (see 7.x) and confirms or updates the SOURCES review status |
| 6.7 | Tests, cost script, cited logs for **both** starter and solution, prompts | DONE | `godot/tests/cost_ai.gd`, starter and solution logs, `prompts/a9/` | — |
| 6.8 | claude -p transcripts < ~1 MB, otherwise a **labelled excerpt** | DONE through S12 (S13) | excerpts 03–08 and 10 as before; 01 and 02 committed raw. **S13:** `sessions/a9/11-final-render.excerpt.md`, 40,219 bytes; source 4,353,522 bytes, 812 lines, SHA-256 `b7043105bafd76cd87c70cbac64d6a6146386863c100f27decc2e1b94b38a558`; 94 tool calls, 1 tool error, 0 denial events; scan 4 hits (excerpt lines 379, 779, 910: a tool-call description "Inspect the sk- scan hit" and the word "task-notification"), 0 redactions. `sessions/a9/12-fix-greeting.excerpt.md`, 25,718 bytes; source 2,502,617 bytes, 448 lines, SHA-256 `133417e92f8cd1d28144cc434b382280295528b782b688552910083399e9b836`; 52 tool calls, 1 tool error, 0 denial events; scan 0 hits. Both raw `.jsonl` were already in `.gitignore` | session 13's own transcript (`13-pre-tag-pass.jsonl`, 277,887 bytes when this session read it): commit it raw if it stays under ~1 MB, otherwise excerpt it and add it to `.gitignore` |
| 6.9 | Commits in the order the work happened, messages saying what was checked | DONE so far | `60ec18a` → `8030230` | keep it up |
| 6.10 | Tag **a9** on the final submission commit | PENDING (final audit) | — | Kiran tags a9 after approving SUBMISSION.md; then the final audit |

## 7. Frictional, honest log (10 pts)

| # | Requirement | Status | Remaining action |
|---|---|---|---|
| 7.1 | Specific, honest accounts of what was tried and what happened (3) | KIRAN (partly) | two A9 entries in Kiran's words, transcribed at his request: the walkthrough finding (`f335466`) and the tryout (`b99abde`); session 13's report lists further real A9 events, each with its source, for Kiran to choose from |
| 7.2 | What you checked, changed or learned, including unresolved questions (3) | KIRAN (partly) | the same two entries say what was checked, changed and left open |
| 7.3 | Explicit human/AI split: accepted, modified, rejected (2) | KIRAN | candidates: his corrections to the brief, R10 simplified, the 125 px band, option 1 for the prompt, the Hello greeting (session 13 list) |
| 7.4 | Traceable to commits, prompts, tests and observations (2) | KIRAN | cite SHAs and prompt files |
| 7.5 | Retrospective notes labelled honestly; nothing invented | KIRAN | — |

## 8. You must be able to explain it

| # | Requirement | Status | Remaining action |
|---|---|---|---|
| 8.1 | SOURCES.md credits the starting point, assets, commercial-game sources, collaborators and tools; what AI did; what you did | DRAFT → KIRAN review | SOURCES.md A9 (S13: film tools after the final render, Kokoro, faster-whisper; TUTORIAL.md and REPORT.md authorship; transcripts 01–13); header still "not yet reviewed by Kiran": review it |
| 8.2 | Be able to explain any line of the implementation | KIRAN | read `fork.gd`'s REACTIVE path and `harmless_in` |
| 8.3 | Predict what a check prints for a wrong answer before running it | KIRAN | use the three wrong-answer runs from S04 |
| 8.4 | Show why a check fails on the starter | KIRAN | — |

## 9. Verify and submit to Canvas (and the audit)

| # | Requirement | Status | Remaining action |
|---|---|---|---|
| 9.1 | Clone the **a9 tag** into a fresh folder; import each project once | PENDING (final audit) | rehearsed on HEAD `9b56227` (S07, `/tmp/a9-rehearsal-20261210-000331`): `godot`, `teach/starter`, `teach/solution` each imported on the first attempt, exit 0; needs the a9 tag |
| 9.2 | Every game test at its pinned rate; counts match TEST-REPORT | PENDING (final audit) | rehearsed on HEAD `9b56227` (S07): the 26 counted earlier runs and all 13 A9 runs exit 0 with the TEST-REPORT counts; needs the a9 tag |
| 9.3 | Every solution check PASS; every starter check FAIL on an assertion | PENDING (final audit) | rehearsed on HEAD `9b56227` (S07): starter 4/4, 4/2, 2/5 (exit 1, assertion failures only); solution 8/0, 6/0, 7/0 (exit 0); needs the a9 tag |
| 9.4 | Follow the tutorial's first exercise from that clone | PENDING (final audit) | Exercise 1 was followed from fresh clones of `b925fd4` (assisted walkthrough) and `8ce8391` (AN's tryout), not yet from the a9 tag |
| 9.5 | Source ZIP of the same revision, with no caches, credentials or large media | PENDING (final audit) | rehearsed on HEAD `9b56227` (S07): `git archive` ZIP 241,752,544 bytes, 1,494 entries; no `.godot/`, no video or audio, largest file 21,249,991 bytes, no `.jsonl` over 1 MB, no credential-shaped value; needs the a9 tag |
| 9.6 | SUBMISSION.md, every field filled | PENDING (final audit) | S13: every A9 field of SUBMISSION.md filled from the evidence; "Summary of my work" and "Known limitations" sit under "DRAFT — Kiran approves or edits before tagging"; the final audit checks it on the tag |
| 9.7 | Film revision and final commit both identified; the final commit doesn't change the game source | PENDING (final audit) | Game source means godot/. Pre-check passed: git diff --stat 18a5abc HEAD -- godot/game godot/features godot/project.godot godot/ui was empty (sessions 11 and 12). Disclosed: after 18a5abc, teach/ changed only by the scaffolding labels (b63b539) and documentation. Verification against the final a9 tag: PENDING (final audit). |
| 9.8 | Canvas note gives the final SHA; Canvas, GitHub and the film all refer to the same work | PENDING | Kiran: the Canvas note gives the final SHA, after tagging |
| 9.9 | Reviewer access to the repo and the media tested | DONE 2026-12-10 (Kiran): video plays logged out and the repo opens logged out | — (A9-HUMAN-RECORD section 8) |

## Human pass

Every KIRAN row needs Kiran at a screen, or Kiran's own words. The sheets for them:
- `sessions/a9/A9-HUMAN-RECORD.md`, the single human record sheet, which replaces A9-HUMAN-CHECKS.md: the CLAUDE.md review (2.6), the debug view in play (4.5), the scenarios and the L key (4.6), and the observation for an inspect-and-revise cycle (4.9). Its blank template rows are superseded by the dated entries appended below them (gameplay passes 1 and 2, the walkthrough, Kiran's short answers, the tryout, the final viewing and upload).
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
