Read CLAUDE.md first, then:
- CHANGE-BRIEF.md (with Revisions 1 and 2);
- A9-CHECKLIST.md;
- sessions/a9/08-review-bundle.txt;
- sessions/a9/TUTORIAL-PACKET.md;
- prompts/a9/09-claude-md-review-edits.md.

Session 07/08's work and Kiran's teach/TUTORIAL.md are committed. This session does five parts, then stops before committing.

## Part 1 — Kiran's CLAUDE.md review edits

Apply exactly what prompts/a9/09-claude-md-review-edits.md says (the historical marking of older sections, the protections, runnable commands with the 144 fps line and runs 1–3 for the cost logs), including its two verification runs. Edit **CLAUDE.md only** for this part. It will be committed separately as Kiran's review.

## Part 2 — Technical review of teach/TUTORIAL.md (Kiran's prose; **do not edit it**)

Write `sessions/a9/TUTORIAL-REVIEW.md`.

**Check every factual item** in TUTORIAL.md against the files and logs:
- commands, paths, scene names, function names and signatures, constants (220, 125, 6, 72, 7, 18, 17, 48, 120, 30);
- clock statements (tick 0, `>=`, physics ticks at 60);
- quoted check output and messages;
- display descriptions, controls, the L key, F3, the `level2.tscn` route;
- links (DEBUGGING.md, LICENSE);
- the challenge spec;
- every claim about commercial games, which must be sourced (Orkin GDC 2006) or labelled as the author's own reading or design choice.

**Run every command the tutorial gives, exactly as written,** from the repo root:
- the import commands;
- all three starter checks (each must fail on an assertion) and all three solution checks (each must pass).

Show the real output summary lines and exit codes.

**Check the Mermaid diagram** for syntax problems, and say how you checked.

**Output:** a table with columns line(s) | current text (short quote) | issue | proposed minimal correction | type (factual error / broken command / broken link / unsourced claim / unclear-optional). Only propose a change when there's a real issue. Keep Kiran's wording wherever it's correct, and say "no change needed" for anything you checked that was fine. End with a one-paragraph summary. **Do not edit teach/TUTORIAL.md.**

## Part 3 — Session 07 and 08 transcript excerpts

- Run `python3 -I scripts/excerpt_session.py` on `sessions/a9/07-film-assembly-presubmission.jsonl` and on `sessions/a9/08-resume-render-and-checks.jsonl` (the latter resumed the former; say so in its label). Use the same label format and credential scan.
- Add both raw files to `.gitignore`.
- Report each excerpt's size and the source SHA-256.

## Part 4 — Film title and sources

- Set the film title to **"Teach a Fork to Think: a State Machine in Godot 4"** (Kiran's decision) in SCRIPT.md, BEAT-SHEET.md and wherever the reel's records hold the title, and in SUBMISSION.md's film filename note if one is there.
- Remove the title's "PENDING (Kiran confirms)" marker.
- Do not re-render. The final render comes after the human observations.

In SOURCES.md, under A9, add: "teach/TUTORIAL.md: structure and Mermaid state diagram drafted by Claude (claude.ai) from the session-06 tutorial packet; all explanations written by Kiran." Add nothing about tutorial edits unless Kiran adopts some.

## Part 5 — Checklist

Update A9-CHECKLIST.md from evidence:
- **row 2.19:** TUTORIAL.md exists, written by Kiran (commit SHA from `git log -1 --format=%h -- teach/TUTORIAL.md`); the technical review is done (this session) and any corrections are pending Kiran;
- **row 2.6:** the CLAUDE.md review edits are applied; the review commit is pending;
- **row 6.8:** the 07 and 08 excerpts;
- **film rows:** the title confirmed; the draft cut (path, SHA-256, 9:17.6) is done; the final render is pending the human lines;
- **rows 9.1–9.5:** stay "rehearsed on 9b56227; the final audit on tag a9 is pending";
- **every human row** (playtests, fresh-clone walkthrough, tryout, inspect-and-revise, final viewing, upload, FRICTIONAL, Canvas) stays PENDING.

## Rules

- **Edit only:** CLAUDE.md (Part 1), sessions/a9/TUTORIAL-REVIEW.md, the excerpts, .gitignore, the reel's text records for the title, SUBMISSION.md (title only), SOURCES.md (the one line), A9-CHECKLIST.md.
- **Do not edit:** teach/TUTORIAL.md, game code, tests, check files, the human sheets, FRICTIONAL.md, CHANGE-BRIEF.md.
- No media in git. Do not run git add, commit, push, tag, checkout, stash, reset or clean. Never `rm -rf`.
- Report only what you observed.

## Final report, in this order

1. The full `git diff CLAUDE.md`, the two verification runs, and any placeholder left.
2. The tutorial review: every row with an issue, plus the counts (items checked / issues by type), and the command runs (exit code and summary line).
3. The excerpt sizes and hashes.
4. The files where the title changed.
5. `git status --short` (excluding untracked a6, old evidence and earlier film files) and `git diff --stat`.
6. Checklist rows changed, and any blockers.

Then stop.
