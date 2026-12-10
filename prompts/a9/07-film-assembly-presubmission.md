Read CLAUDE.md first, then:
- CHANGE-BRIEF.md (with Revisions 1 and 2);
- A9-CHECKLIST.md;
- sessions/a9/06-review-bundle.txt (your session 06 report);
- sessions/a9/TUTORIAL-PACKET.md;
- youtube/claude-liam-jelly-hop-a9/ (BEAT-SHEET.md, COVERAGE-PLAN.md, CAPTURE.md, SCRIPT.md, sources.md, explain/);
- the godot-walkthrough (~/Documents/brutalist.art/skills/make/godot-waikthrough/), show-tell and your-turn skill instructions.

Session 06's work is committed and pushed. This session does five parts. Kiran is doing the human requirements in parallel.

**Standing rule.** When you hit a minor compatibility issue, choose the smallest solution that preserves existing behaviour, note it, and continue. Stop only for a genuine requirement conflict or a blocker you cannot resolve. Never satisfy a check by hiding something from what it observes.

## Kiran's decisions (2026-12-09)

1. **Extension challenge = Option A**, the lost-track timeout, with `LOST_TICKS = 120` and `REST_TICKS = 30` (verified in `logs/a9-ext-lost120_check_detection_60fps.log`). The tutorial (Kiran's) and the film's Try segment must match it.
2. **The scripted-scaffolding labels are approved.** Fix the stale README description; leave the existing check identifiers unchanged.
3. **S4:** add an editorial "Level 2" caption (a film overlay, **not** the game HUD), then follow with footage that shows the reactive behaviour. The game's HUD stays unchanged.
4. **Excerpt session 06's transcript** and ignore its raw file.

## Part A — Small fixes

- **README.md:363:** describe Exercise 2 and 3's setup as the scripted scaffolding rig (it reaches Telegraph by a fixed rig; real detection is Exercise 1), not as "working detection". Change nothing else in the README.
- **TUTORIAL-PACKET.md §8:** mark Option A as **chosen by Kiran** (`LOST_TICKS = 120`, `REST_TICKS = 30`), and keep B and C as listed alternatives. Add a §10 note that the check IDs stay unchanged by decision.
- **Film Try beat T4:** Option A with exactly those values. Remove its "PENDING (Kiran confirms)" marker, but keep the line "it must match TUTORIAL.md" in COVERAGE-PLAN.md as a final-check item.
- **S4:**
  - the take shows L loading Level 2;
  - an editorial caption "Level 2", styled as a film overlay and clearly not the game's HUD, appears as the new scene starts;
  - then cut to existing Level 2 footage showing reactive behaviour (for example from S1: TRACK → TELEGRAPH with F3 on).

  Update BEAT-SHEET.md, COVERAGE-PLAN.md and SCRIPT.md. Show stays the longest segment and the total stays ≤ 15:00. Report the new timings.

## Part B — Session 06 excerpt

- Run `python3 -I scripts/excerpt_session.py` on `sessions/a9/06-packet-film-assets-report.jsonl`, producing `sessions/a9/06-packet-film-assets-report.excerpt.md`, with the same label format and credential scan.
- Add the raw file to `.gitignore`.
- Report the excerpt size and the source SHA-256.

## Part C — Film assembly (a draft cut; final narration waits for human observations)

Follow the skill's own workflow and quality checks.

1. **Narration audio** for every SCRIPT.md line that is not marked PENDING, using the skill's voice setup (as in earlier Jelly Hop films: AI narration, Liam). Every **PENDING (human)** line gets a visible on-screen card "PENDING: narration after Kiran's checks" and silence of the planned length, never invented words.
2. **Explain clips:** render the show-tell pictures at the skill's native resolution.
3. **Assembly:** assemble the full timeline:
   - the Walker opening and summary;
   - Explain, Show and Try with the captures and labels: "Scripted input — real game, not human play" on every gameplay take, and "Reconstruction of a real run (log: …)" on the Try stills;
   - the close;
   - Verdict → Your Turn → regular outro.
4. **Draft render** at the skill's native 4K landscape, named so it's obviously a draft (for example `…-DRAFT-pending-human.mp4`). Keep it **outside git** (ignored). Run the skill's QC checks on it and report:
   - duration (must be ≤ 15:00);
   - per-segment lengths, with Show the longest;
   - resolution and frame rate;
   - audio loudness;
   - the contact sheet;
   - any QC failures.

   Record the file name, duration and SHA-256 in CAPTURE.md or the skill's render record.
5. Do **not** upload anything, and do not call any film final.

## Part D — Automated pre-submission rehearsal (on the current HEAD; the real audit repeats this on tag a9)

1. **A fresh local clone:** `git clone <this repo path> /tmp/a9-rehearsal-<timestamp>` (a new folder, never delete anything). Inside it:
   - import `godot/`, `teach/starter` and `teach/solution` headless. If an import crashes, run it a second time, as happened in A5, and record that;
   - run every earlier game suite at its pinned rates, all 13 A9 runs, and the 3 checks × 2 projects, through the clone's own `./scripts/run-test.sh`.
   - Compare every count with TEST-REPORT.md and list any difference.
2. **ZIP:** `git archive --format=zip -o /tmp/a9-rehearsal-<timestamp>.zip HEAD`. List its contents and confirm:
   - no `.godot/`;
   - no media (mp4/avi/mkv/mov/wav/mp3);
   - no file over 25 MB;
   - no credentials (grep for `sk-`, `api_key`, `token`, `.env`, `id_rsa`);
   - no raw `.jsonl` over 1 MB.

   Report the ZIP's size.
3. **SUBMISSION.md draft** at the repo root, with the exact template fields from the handout:

   ```
   Assignment: Assignment 9 - Teach One Game-AI Technique: Explain, Show, Try
   Student:
   Project name:
   GitHub repository URL:
   Git tag and submitted commit SHA:
   Game-source revision shown in the film:
   Godot version, renderer, and operating system:
   Technique, and where it works in the game:
   Learner (target audience):
   Exercises and their checks (starter: all FAIL; solution: all PASS):
   Measured cost per agent, at how many agents, on what machine:
   Tryout (who, date, which exercise; or "none, effectiveness labelled predicted"):
   Final film URL and filename:
   Final film SHA-256:
   Summary of my work:
   Known limitations:
   ```

   Fill only fields you can prove from the repository (student Kiran Gowda; the repo URL from `git remote -v`; Godot 4.7.2; Compatibility; macOS with the version from `sw_vers`; and so on). Mark the rest **PENDING** (tag and SHA, film URL and SHA-256, the tryout, the final summary wording).
4. **README requirement check:** project name, starting point, engine version and renderer, run instructions, controls, debug toggle, what A9 added, known limitations, film link. Report each as present or PENDING. Change nothing except Part A's fix.

## Part E — Checklist from evidence

Update A9-CHECKLIST.md from the actual evidence of sessions 06 and 07. Keep every human row PENDING: the CLAUDE.md review, playtests, the tutorial, the fresh-clone walkthrough, the tryout, the inspect-and-revise cycle, the final film viewing, the upload and reviewer access, FRICTIONAL, the Canvas note. Add the rehearsal results as evidence for rows 9.1–9.5 ("rehearsed on HEAD <sha>; the final audit on tag a9 is pending").

## Rules

- **Do not edit:**
  - game code under godot/ or project.godot;
  - any test or teach check file;
  - scripts/run-test.sh, AGENTS.md, CLAUDE.md, FRICTIONAL.md, CHANGE-BRIEF.md;
  - sessions/a9/A9-HUMAN-RECORD.md, sessions/a9/A9-TRYOUT-KIT.md;
  - teach/TUTORIAL.md (Kiran's; don't create it);
  - earlier films' folders.
- No media in git. Do not run git add, commit, push, tag, checkout, stash, reset or clean. Never `rm -rf`. Do not upload anything.
- Report only what you observed. Never write "expected output" in place of a run.

## Final report, in this order

1. Part A changes and the new beat timings.
2. The Part B excerpt.
3. Part C: the audio lines made, the PENDING cards, the draft file (name, duration, resolution, fps, SHA-256, location), the QC results and failures.
4. Part D: the clone path and HEAD SHA, the import notes, the full count table against TEST-REPORT (every difference), the ZIP findings and size, the SUBMISSION.md fields filled or PENDING, and the README check.
5. `git status --short` (excluding untracked a6, old evidence and earlier film files) and `git diff --stat`. Confirm no media is tracked.
6. Checklist rows changed, and any blockers.

Then stop.
