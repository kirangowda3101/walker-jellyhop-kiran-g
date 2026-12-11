Read CLAUDE.md first, then:
- CHANGE-BRIEF.md;
- A9-CHECKLIST.md;
- sessions/a9/A9-HUMAN-RECORD.md (especially "Gameplay pass 1", the gameplay pass 2 section, "Short answers", and section 7);
- sessions/a9/A9-TRYOUT-AN.md;
- teach/REPORT.md;
- youtube/claude-liam-jelly-hop-a9/ (SCRIPT.md, BEAT-SHEET.md, COVERAGE-PLAN.md, CAPTURE.md, tools/, draft/);
- the godot-walkthrough (~/Documents/brutalist.art/skills/make/godot-waikthrough/), show-tell and your-turn skill instructions.

Every human observation the film needs now exists. This session makes the **final** render. It stops before committing, and it uploads nothing.

**Standing rule.** When you hit a minor compatibility issue, choose the smallest solution that preserves existing behaviour, note it, and continue. Stop only for a genuine requirement conflict or a blocker you cannot resolve.

## Part 1 — Fill every PENDING narration line from the record (no invented content)

Use **only** what the files say. Where narration quotes Kiran or AN, use their exact words and say whose they are. Kiran's answers are in A9-HUMAN-RECORD.md, "Short answers".

- **B01 (fairness in play):** Kiran's answer (a), "The warning was clear without debug and allowed enough time to dodge."
- **The debug view matches behaviour:** Kiran's answer (b), if the script has a slot for it.
- **K2 (what the tryout showed), bounded:**
  - One participant, AN, worked Exercise 1 in person from a fresh clone, in about 18 minutes, with one boundary hint (220 px and `<=`) and help locating files. The check passed 8/8.
  - AN's uncertainty about the first aim tick (`enter()` resets the counters) led to a worked example in the tutorial.
  - Say plainly that it's one person and one exercise, and not evidence about all learners.
  - Exercises 2 and 3 weren't tried by a learner.
- **K3 (next step):** Kiran's confirmed statement, word for word: "Next, I plan to introduce two or three new challenges. A fork with a different pause-and-strike pattern would change when the player jumps, while a moving landing spot would change where they aim." Mark it as future work.
- **K4 (human and AI contributions):** Kiran's answer (d), word for word, attributed to Kiran.
- **BVDT (verdict):** from the recorded gameplay passes and the tryout, with bounded claims only:
  - the checks prove the rules hold in the tested scenarios;
  - Kiran's play found the warning readable and dodgeable;
  - one learner passed Exercise 1.

  No claim beyond that.
- **The reviewer-access or link line:** don't claim anything has been verified. Use a neutral "the repository and this film's details are linked in the description".
- **The close must also state:**
  - what the checks prove and don't;
  - the revision shown (see Part 2);
  - that the narration is an AI voice.
- Remove every "PENDING" card and silence slot. Keep the "Scripted input — real game, not human play" labels and the "Reconstruction of a real run (log: …)" labels.

## Part 2 — Revision shown

- **Captures:** the six were recorded at `18a5abc`.
- **Verify** that the game source is unchanged since then: `git diff --stat 18a5abc HEAD -- godot/game godot/features godot/project.godot godot/ui` must be empty. If it isn't, stop and report.
- **On screen:** "Game source as captured: 18a5abc (unchanged through <current HEAD short SHA>)".
- The Try segment's tutorial content must match the current teach/TUTORIAL.md. That includes the challenge with 120/30, the 0–119 Track ticks, and the new first-tick worked example where the beat touches it.

## Part 3 — Final render and QC

- **Title:** "Teach a Fork to Think: a State Machine in Godot 4" (already in tools/make_reel.py). Regenerate the title card and its narration.
- **Audio:** generate narration for every new or changed line only; reuse the unchanged audio files.
- **Render** the final film at the skill's native 4K landscape, named `claude-liam-jelly-hop-a9.mp4` (no DRAFT). Keep it outside git (ignored). It's a **final candidate**: Kiran still has to watch it.
- **QC:** run every gate the skill provides (Gate V strict, GATE T, master_check, loudness, bookends, coverage, contact sheet), and the whisper transcript check if the toolkit has one. Requirements:
  - total ≤ 15:00;
  - Show is the longest segment;
  - Explain is short;
  - Try comes before Close.

  Fix real defects; never weaken a gate.
- **Record** the filename, full path, size, duration, resolution, fps, per-segment lengths and SHA-256 in CAPTURE.md. Keep the draft's record unchanged.

## Part 4 — Records

- **Transcript excerpt:** run `python3 -I scripts/excerpt_session.py` on `sessions/a9/10-claude-md-tutorial-review-excerpts.jsonl`, the session that actually ran. Its prompt also applied the 09 prompt's CLAUDE.md edits; say so in the label. Do the same for this session's own transcript only if it exists and is complete; otherwise leave it for the audit session. Add raw `.jsonl` files over 1 MB to `.gitignore`. In `prompts/a9/`, add a one-line note file, `prompts/a9/README.md`, saying that prompt 09 was not run on its own; its edits ran inside session 10.
- **SUBMISSION.md:** fill "Game-source revision shown in the film" and "Final film … filename" and "Final film SHA-256". Leave the URL PENDING.
- **README.md:** the film link stays PENDING. Add the filename and SHA-256 next to it.
- **A9-CHECKLIST.md:** the film rows (final render done, QC results) and row 6.8 (the excerpts). **Keep PENDING:** 5.10 (Kiran's final viewing), 5.12, 9.8 and 9.9 (the upload and access), and 9.1–9.7 (the final a9 audit).

## Rules

- **Do not edit:** game code, tests, teach check files, the starter, teach/TUTORIAL.md, CHANGE-BRIEF.md, CLAUDE.md, FRICTIONAL.md, or the human record and tryout files.
- No media in git. Do not run git add, commit, push, tag, checkout, stash, reset or clean. Never `rm -rf`. No uploads.
- Report only what you observed.

## Final report, in this order

1. Every narration line changed (before → after), with its source in the record.
2. The revision check output and the on-screen revision text.
3. The final film (path, size, duration, resolution, fps, SHA-256, per-segment lengths) and every QC gate result.
4. The excerpts and the prompts note.
5. `git status --short` (excluding untracked a6, old evidence and earlier film files) and `git diff --stat`. Confirm no media is tracked.
6. Checklist rows changed, and what remains PENDING.

Then stop.
