Read CLAUDE.md first, then:
- CHANGE-BRIEF.md (with Revision 1);
- A9-CHECKLIST.md (the master checklist, at the repo root);
- sessions/a9/04-review-bundle.txt (your session 04 report);
- sessions/a9/04-outstanding.md.

Session 04's work is committed. This session does seven parts in one batch.

**Standing rule.** When you hit a minor compatibility issue, choose the smallest solution that preserves existing behaviour, note it, and continue. Stop only for a genuine requirement conflict with CHANGE-BRIEF.md, or a blocker you cannot resolve. Never satisfy a check by hiding something from what it observes.

## Part A — Brief Revision 2 (Kiran's decision)

In CHANGE-BRIEF.md, add the text between the markers directly after Revision 1, and change nothing else:

<<<REVISION
### Revision 2 — 2026-12-09 (Kiran's clarification after session 04, sessions/a9/04-review-bundle.txt)
- Two kinds of starter failure. Each exercise's §5 "typical failure message" is printed when its check sees that specific typical wrong answer (Exercise 1: the count accumulates across separate visits; Exercise 2: the countdown is cancelled when the jelly leaves; Exercise 3: the fork reacts before its 48-tick cooldown). Evidence: logs/a9-wrong-ex1_check_detection_60fps.log, logs/a9-wrong-ex2_check_telegraph_60fps.log, logs/a9-wrong-ex3_check_recovery_60fps.log. An untouched starter stub makes none of those mistakes, so it fails on earlier assertions, each with its own teaching message. Evidence: logs/starter_check_detection_60fps.log, logs/starter_check_telegraph_60fps.log, logs/starter_check_recovery_60fps.log. Both kinds are failures on an assertion, not script errors. No unrelated message is forced onto a stub failure.
- Provided prerequisites. Exercises 2 and 3 provide the earlier steps working, as §5 says. That provided code must not hand the learner an earlier exercise's finished answer in a form they can copy.
REVISION>>>

## Part B — Answer leakage in the starter (CHANGE-BRIEF §5, Revision 2)

1. Inspect `teach/starter/common/provided.gd` and how ex2 and ex3 use it. Say with file:line references whether the starter contains, in readable form:
   - Exercise 1's answer (the detection conditions and the consecutive-tick counter);
   - Exercise 2's answer (the committed 72-tick countdown).
2. If it does, make the **smallest scenario-specific change** so that ex2 and ex3 still get working prerequisites without that code being copyable. For example, each scene could get its own prerequisite that reaches the same state by a different, scenario-specific route (a fixed trigger at the plate, or the scene starting at the state the exercise needs). Choose the smallest change that works. Keep the exercises independent, so that an unfinished earlier exercise never blocks a later check. Apply the same structure to teach/solution so both projects stay in step.
3. Keep the three check files byte-identical across the two projects. Do not loosen any asserted value from §5 or Revision 1.
4. Rerun all of these and show the real output:
   - the 3 checks × 2 projects;
   - the 3 wrong-answer copies (rebuild /tmp/a9-wrong-exN from the updated solution with the same typical wrong answers; create the folders fresh, never `rm -rf`).

   Every solution check must pass. Every starter check must fail on an assertion, with no error patterns. Every wrong-answer run must print its §5 message word for word. Confirm with `cmp` again.

## Part C — teach/DEBUGGING.md additions

Add entries, each with the symptom, the output or observation, the fix and a source, for:
- the failed first benchmark attempt (`logs/godot_cost_ai_60fps_attempt1.log`, its `evidence/cost-ai-*.json` marked failed): a script error while freeing a node aborted the intro skip, so the forks weren't tracking, and the headless timing monitors read 0;
- the session 04 permission denial: the `rm -rf /tmp/a9-wrong-exN` command was blocked, then rerun without the removal (source: the session 04 result event);
- anything that fails in this session.

Keep the header line "Kiran's review: PENDING. Tryout entries: PENDING."

## Part D — Labelled transcript excerpts (handout: claude -p transcripts under about 1 MB, otherwise a labelled excerpt)

- Write `scripts/excerpt_session.py` (Python standard library only; run it with `python3 -I`).
- For `sessions/a9/03-build-resume.jsonl` and `sessions/a9/04-review-cost-teach-evidence.jsonl`, write `sessions/a9/<same name>.excerpt.md` containing:
  - a label block: "EXCERPT of <path> — the full transcript is <size> MB, <line count> lines, SHA-256 <hash from `shasum -a 256`>; it is kept locally and not committed because it exceeds ~1 MB";
  - the prompt file it ran (`prompts/a9/…`);
  - then, in order: every tool call (tool name, description, and the command or file path, each truncated to 300 characters), every tool error (first 300 characters), every permission denial verbatim, the result event's fields, and the full final report.
- Scan the excerpts for anything that looks like a credential (`sk-`, `api_key`, `token=`, `Authorization`) and redact it, saying where.
- Add both full `.jsonl` names to `.gitignore`.
- Report each excerpt's size, which must be under 1 MB.

## Part E — teach/REPORT.md draft (handout: three parts)

Create teach/REPORT.md with an authorship note at the top: "Drafted by Claude Code (session 05). Kiran writes or approves every section before submission. Pending items are marked."

1. **Learner, objectives and rationale.**
   - Quote §2 and §3 from CHANGE-BRIEF.md word for word, as Kiran's.
   - Then: "Rationale for the progression: PENDING (Kiran)".
2. **Implementation analysis** (your draft). Cover:
   - **architecture:** the CYCLE and REACTIVE modes behind the same outputs; sensing (read-only, at priority 10 after the player); the physics-tick clock; the Level 2 layout and scenarios; the debug view;
   - **determinism;**
   - **measured cost:** the three runs, Apple M4, the method and what wall time per frame includes;
   - **limits:** horizontal dx only; no randomness; `harmless_in` is conservative; the L key isn't shown on screen (Revision 1); the cost fixture is test-only; the wall-time measurement caveat; the scenarios have been checked headless but not yet by eye.
   - Cite the files and logs.
3. **Predicted vs observed.** A table of the five §6 predictions, with columns "Fresh-clone walkthrough: PENDING" and "Tryout: PENDING". Add a note that every effectiveness claim is predicted until a real tryout is recorded.

## Part F — Film preparation (structure and tooling only; no final narration, TTS or render)

1. Find the installed course skills: the Brutalist godot-walkthrough workflow, the walker modifier and show-tell. Look in `.claude/skills/`, `~/.claude/skills/` and any path CLAUDE.md or the earlier film folders under `youtube/` reference. Read their instructions. If one is missing, say which, and stop on that item.
2. Create the A9 film folder following the skill's own layout (for example `youtube/claude-liam-jelly-hop-a9/`), with:
   - **Beat sheet.** Walker opening and summary; Explain (short); Show (the longest: the technique in at least scenarios 1–3 with the debug view on, then the key lines from fork.gd's REACTIVE path, each followed by the behaviour it produces); Try (the starter's Exercise 1 check failing with its teaching message, the fix, the check passing, and a challenge from the repository); Close (what the checks prove and don't, the tryout result or that there wasn't one, one next step, the human and AI contributions, the revision shown); Verdict → Your Turn → regular outro. Give a timing budget per beat; the total must be at most 15 minutes. Mark narration lines that depend on Kiran's observations or the tryout as **PENDING (human)**.
   - **Coverage plan.** Each beat → the evidence it shows (a log, capture or file:line), and whether each visual is real captured play, a scripted-input capture or a reconstruction. Those last two must be labelled on screen.
   - **Capture tooling** the skill expects: scripted-input capture scripts for Level 2 scenarios 1–3 with F3 on, and for the Try segment's terminal runs. Do one short dry-run capture of scenario 1 (a few seconds) to prove the tooling works. Label the file as a dry run; it isn't for the film.
   - **Sources for Explain.** Use web search to find 1–3 real sources (a GDC talk, a postmortem or a developer interview) on telegraphed enemy attacks or state-machine enemies in commercial games. Record each URL and exactly what it supports in `youtube/<film>/sources.md`. Anything without a source is labelled "my own reading of the game". Don't add these to SOURCES.md yet; Kiran confirms them first.
3. Do not write final narration, generate TTS or render.

## Part G — Master checklist

Update A9-CHECKLIST.md for everything this session changed: status, artifact path, evidence and remaining action. Keep every human row (2.6, 2.19, 2.21, 2.22, 4.5–4.9, 5.10, 5.12, 7.x, 8.2–8.4, 9.4, 9.8, 9.9) as KIRAN or PENDING. Add a short "Human pass" section that points to `sessions/a9/A9-HUMAN-CHECKS.md` and `sessions/a9/A9-TRYOUT-KIT.md`. Update the "Last updated" line.

## Rules

- **Do not edit:**
  - game code under godot/ (`game/`, `features/`, `ui/`, shaders, materials, effects, animation) or project.godot;
  - any earlier test or A9 rule test (unless you find a real defect; then stop and report);
  - scripts/run-test.sh, AGENTS.md, CLAUDE.md (Kiran is reviewing it), FRICTIONAL.md;
  - teach/TUTORIAL.md (Kiran's; don't create it);
  - sessions/a9/A9-HUMAN-CHECKS.md and sessions/a9/A9-TRYOUT-KIT.md;
  - any part of CHANGE-BRIEF.md other than adding Revision 2.
- Don't delete logs or evidence. Don't touch the untracked a6 session files or the existing youtube/ files of earlier films.
- Do not run git add, commit, checkout, stash, reset or clean.
- Use the Godot 4.7 API. Report only what you observed. Never write "expected output" in place of a run.

## Final report, in this order

1. Part B: the leakage findings, the change made (diff summary), the 9 check runs and 3 wrong-answer runs (exit code, counts, message, log path), and the `cmp` result.
2. Parts C–E: the files written. The excerpt sizes and hashes.
3. Part F: the skills found (paths), the film folder tree, the beat timing total, the dry-run capture result, and the sources found (URL → claim).
4. `git status --short` (excluding untracked a6, evidence and earlier youtube files) and `git diff --stat`.
5. The checklist rows changed.
6. Blockers or decisions that affect requirements, if any.

Then stop.
