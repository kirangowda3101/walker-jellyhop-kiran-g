Kiran watched the final film (`claude-liam-jelly-hop-a9.mp4`, SHA-256 08eec095…5a7c). Everything was fine except one defect: the opening greeting says **"Hallo"** instead of **"Hello"**. It comes from our own `youtube/claude-liam-jelly-hop-a9/tools/make_reel.py` (lines 124, 131, 135 and 556), not from the course skill. Fix it and re-render the final. Nothing else changes.

## Do

1. In `tools/make_reel.py`, change the greeting to "Hello, Liam" (the card) and the spoken "Hallo." to "Hello." (the narration). Change only those occurrences, and make the same change in SCRIPT.md wherever it quotes the greeting. Leave `draft/` and `final/` records of the earlier renders as they are.
2. Regenerate **only** the beats affected (the opening card and its narration audio, B00, plus any beat whose card shows the greeting). Reuse all other audio and clips, and verify their hashes against `final/qc/reused-mp3.sha256`.
3. Re-render the final master at the skill's native 4K, with the same filename `claude-liam-jelly-hop-a9.mp4`. **First** rename the previous file in the same folder to `claude-liam-jelly-hop-a9.SUPERSEDED-hallo.mp4` (with `cp`, then let the render write the new file; never delete it).
4. Rerun every QC gate: Gate V strict, GATE T, master_check, loudness, bookends, coverage, the contact sheet and the whisper check. The duration must stay ≤ 15:00, with Show the longest. Run the whisper check on the opening beat and confirm it now transcribes "Hello".
5. Run the revision check again: `git diff --stat 18a5abc HEAD -- godot/game godot/features godot/project.godot godot/ui` must be empty.
6. **Records:**
   - CAPTURE.md: a dated "Session 12: greeting fix" section with the new size, duration, resolution, fps and SHA-256, the superseded file and its SHA, and the reason ("Kiran's final viewing found 'Hallo'");
   - SUBMISSION.md and README.md: the new SHA-256;
   - A9-CHECKLIST.md: row 5.10 says the final viewing found one defect, it was fixed and re-rendered, and the re-render needs Kiran's viewing of the changed opening (PENDING);
   - teach/DEBUGGING.md: one entry (symptom: "Hallo" in the opening card and voice; found by Kiran's final viewing; fix: the greeting string in make_reel.py; re-rendered);
   - make sure `__pycache__/` is in `.gitignore`, and that no `.pyc` is tracked (report `git ls-files | grep pyc`).

## Rules

- No other content changes. Do not edit game code, tests, teach projects, TUTORIAL.md, CLAUDE.md, CHANGE-BRIEF.md, FRICTIONAL.md or the human records.
- No media in git. Do not run git add, commit, push, tag, checkout, stash, reset or clean. Never `rm -rf`. No uploads.

## Report

1. The lines changed.
2. The beats regenerated.
3. The new film (path, size, duration, resolution, fps, SHA-256).
4. Every gate result and the whisper result for the opening.
5. The revision check.
6. `git status --short` and `git diff --stat`.

Then stop.
