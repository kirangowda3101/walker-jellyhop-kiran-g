Your previous run of this session (prompts/a9/07-film-assembly-presubmission.md) stopped partway through on a usage-limit API error, with no final report. Resume it. Do not repeat production work that's already done.

## Step 1 — Find out where you stopped (read only)

Use `git status --short`, `git diff --stat`, the files under `youtube/claude-liam-jelly-hop-a9/` (including the new `tools/` folder and any audio, clip or render outputs, which are ignored by git) and your own previous tool calls. Make a table of Session 07's parts, each marked DONE, PARTLY or NOT STARTED, with the evidence:
- A: small fixes (README:363, TUTORIAL-PACKET §8 and §10, T4, S4 caption);
- B: the session 06 excerpt;
- C1: narration audio;
- C2: Explain clips;
- C3: assembly;
- C4: draft render and QC;
- D: rehearsal;
- E: checklist.

Keep every existing file and capture. Never delete or overwrite a finished audio file, clip or capture unless it is broken (say which one, and why).

## Step 2 — Finish what's left

**Part C:** finish only the missing pieces.
- Narration audio for the non-PENDING lines that don't have it yet.
- The Explain clips not yet rendered.
- Assembly.
- The draft 4K render (`…-DRAFT-pending-human.mp4`, outside git, ignored), with the visible "PENDING: narration after Kiran's checks" cards where human lines go.
- The skill's QC checks on the draft: duration (≤ 15:00), per-segment lengths (Show the longest), resolution and fps, loudness, the contact sheet. Record the name, duration and SHA-256.

**Parts A, B and E:** finish anything left from Step 1.

## Step 3 — Rerun every required check (the handout: if a session ended early, rerun every check before committing)

Run in the working tree, through `./scripts/run-test.sh`:
- every earlier game suite at its pinned rates (the baseline table in sessions/a9/01-report.md);
- all 13 A9 runs;
- the 3 checks against `GODOT_PROJECT=teach/starter` and the 3 against `GODOT_PROJECT=teach/solution`.

Compare every count with TEST-REPORT.md and list any difference. Grep the new logs for error patterns. Do not rerun the cost benchmark; no code changed.

**Instead of a full fresh-clone run** (the final audit on tag a9 does that):
- make `git archive --format=zip -o /tmp/a9-rehearsal-<timestamp>.zip HEAD`;
- check it for `.godot/`, media, files over 25 MB, credentials (`sk-`, `api_key`, `token`, `.env`, `id_rsa`) and raw `.jsonl` over 1 MB;
- report its size.

Then confirm the SUBMISSION.md draft and the README requirement check (Part D, items 3 and 4), finishing them if needed.

## Rules

Everything in prompts/a9/07-film-assembly-presubmission.md, "Rules", still applies:
- no game code, tests, check files, CLAUDE.md, FRICTIONAL.md, CHANGE-BRIEF.md, human sheets or TUTORIAL.md;
- no media in git;
- no git add, commit, push, tag, checkout, stash, reset or clean;
- never `rm -rf`;
- no uploads.

Keep every human row PENDING. Report only what you observed.

## Final report, in this order

1. The Step 1 table.
2. What you finished in Step 2, with the draft film (path, size, duration, resolution, fps, SHA-256) and the QC results.
3. The Step 3 count table against TEST-REPORT (every difference), the error-pattern grep, and the ZIP findings.
4. The SUBMISSION.md fields still PENDING, and the README check.
5. `git status --short` (excluding untracked a6, old evidence and earlier film files) and `git diff --stat`. Confirm no media is tracked.
6. Checklist rows changed, and any blockers.

Then stop.
