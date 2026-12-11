Read CLAUDE.md first, then:
- CHANGE-BRIEF.md;
- A9-CHECKLIST.md;
- SUBMISSION.md, README.md, TEST-REPORT.md, teach/REPORT.md, SOURCES.md, FRICTIONAL.md;
- sessions/a9/A9-HUMAN-RECORD.md, sessions/a9/A9-TRYOUT-AN.md, sessions/a9/frictional-notes.md;
- youtube/claude-liam-jelly-hop-a9/CAPTURE.md.

Every human requirement except the Canvas upload is now recorded:
- gameplay passes 1 and 2;
- the assisted fresh-clone walkthrough;
- AN's tryout;
- the final viewing of film SHA c698b365…6873;
- YouTube unlisted at https://youtu.be/Pre605xu2Gk;
- reviewer access checked.

This is the **pre-tag pass**. It stops before committing.

## Part 1 — Transcript excerpts

Run `python3 -I scripts/excerpt_session.py` on `sessions/a9/11-final-render.jsonl` and `sessions/a9/12-fix-greeting.jsonl` (same label format and credential scan). Make sure both raw files are in `.gitignore`. Report the sizes and source hashes.

Then list every `sessions/a9/*.jsonl`, saying for each whether it is committed raw (under ~1 MB) or excerpted and ignored. None may be left untracked **and** unignored.

## Part 2 — SUBMISSION.md (the A9 block only; keep the earlier blocks untouched)

Fill every field of the handout template from the evidence:
- **Git tag and submitted commit SHA:** "a9 (the final submitted SHA is given in the Canvas note)". The handout says not to embed a commit's own SHA in that commit.
- **Game-source revision shown in the film:** "18a5abc (game source unchanged through the a9 tag; verified by git diff in the final audit)".
- **The exercises and checks:** starter all FAIL on assertions; solution all PASS, with the counts.
- **Measured cost:** 0.0074–0.0102 ms per fork per tick, 8 forks, Apple M4, budget 0.02.
- **Tryout:** AN, 2026-12-10, Exercise 1, 8/8, one boundary hint plus help locating files.
- **Final film URL, filename and SHA-256.**
- **"Summary of my work" and "Known limitations":** write concise drafts from the records, and put the line "DRAFT — Kiran approves or edits before tagging" directly above them. The summary must say what Kiran did (decisions, the brief sections he wrote, the tutorial explanations, the gameplay checks, the walkthrough, the tryout, the final viewing) separately from what Claude Code did. The limitations must match README's "Known limitations".

## Part 3 — Checklist and consistency sweep

- **A9-CHECKLIST.md:**
  - fix row **9.9** (its table has fewer columns): set it to DONE 2026-12-10, video plays logged out and the repo opens logged out (Kiran);
  - set every row to its true status from the evidence;
  - rows that can only be done after tagging (9.1–9.7: fresh clone of the tag, test runs on the tag, the tutorial's first exercise from the tag's clone, the ZIP, the film revision vs the final commit) stay **PENDING (final audit)**;
  - row 9.8 (the Canvas note) stays PENDING.
- **Stale-claim sweep:** grep README.md, TEST-REPORT.md, teach/REPORT.md, SOURCES.md, A9-CHECKLIST.md and SUBMISSION.md for `PENDING`, "not yet", "no learner", "nobody", "not written" and "DRAFT".
  - For each hit, say whether it's still true.
  - Fix stale **factual** statements in agent-maintained documents (README, TEST-REPORT, CHECKLIST, SUBMISSION, SOURCES, the analysis sections of REPORT).
  - Report stale statements in Kiran-owned text (TUTORIAL.md, REPORT §1 rationale, FRICTIONAL.md) without editing them.
- **FRICTIONAL.md:** compare it with `sessions/a9/frictional-notes.md` and the A9 record. **List**, without writing anything, the real A9 events not yet in FRICTIONAL.md, each with its source, so Kiran can decide what to add in his own words. Candidates:
  - session 02 stopping at the prompt-text gate;
  - the Terminal menu freeze;
  - the Godot crash during the captures;
  - the session 07 usage-limit stop and its resume;
  - the 125 px band decision;
  - R10 simplified to a conservative guarantee;
  - the starter answer leak and its fix;
  - the Hallo/Hello decision.
- **Rubric map:** a short table mapping each rubric criterion (Brief 6, Concept and implementation 14, Tutorial and exercises 16, Film 12, Report 8, Tryout 4, Frictional 10, GitHub/Canvas 10) to its evidence paths, with any gap stated plainly.

## Rules

- **Do not edit:** game code, tests, teach projects, TUTORIAL.md, CHANGE-BRIEF.md, CLAUDE.md, FRICTIONAL.md, the human record, or the tryout record.
- No media in git. Do not run git add, commit, push or tag. Never `rm -rf`.

## Report

1. The excerpts and the transcript table.
2. The full A9 block of SUBMISSION.md as it now reads.
3. The checklist rows changed, and the list of rows still PENDING with their reasons.
4. The stale-claim table (file:line, text, still true?, fixed or reported).
5. The FRICTIONAL candidates list.
6. The rubric map with gaps.
7. `git status --short` and `git diff --stat`.

Then stop.
