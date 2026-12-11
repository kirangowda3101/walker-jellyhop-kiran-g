# FACTCHECK — A9 film, final render

Claude Code, session 07 (2026-12-10); session 11 (2026-12-10) filled the human lines from the record. Every claim in the voiced narration, with its source in the repository.

| # | Beat | Claim | Verdict | Source | Fix |
|---|---|---|---|---|---|
| 1 | B00 | The ask is an illustrative reconstruction, not a transcript | EXEMPT | labelled on screen and in narration |  |
| 2 | B01 | Level 2: six plates, four forks; Level 1 keeps its fixed rhythm | PASS | godot/game/level2.tscn; take-s4 check "4 reactive forks"; R9 test 12/0 |  |
| 3 | B01K | Kiran (a), quoted: "The warning was clear without debug and allowed enough time to dodge." | PASS | sessions/a9/A9-HUMAN-RECORD.md, Short answers (a); gameplay pass 1 (verbatim, checked by quoted()) |  |
| 4 | E2 | Orkin (GDC 2006): nearly every game with AI uses some form of FSM; F.E.A.R.'s FSM has three states, with A* planning | PASS | sources.md §1 (pp. 1–2, verbatim) |  |
| 5 | E3 | The committed telegraph is our design choice | PASS | CHANGE-BRIEF.md §1 (Kiran's decision) |  |
| 6 | E4 | Learner and objectives are Kiran's | PASS | CHANGE-BRIEF.md §2, §3, Authorship |  |
| 7 | S1 | Telegraph 108 → Stab 180; cross on cooldown tick 35 | PASS | capture/take-s1-godot.log (7/0) |  |
| 8 | S2 | fork 2 Telegraph 174, fork 3 Telegraph 246 | PASS | capture/take-s2-godot.log (9/0) |  |
| 9 | S3 | fork 2 Stab 72 after its Telegraph during SPLAT/REFORM; control returns 272 | PASS | capture/take-s3-godot.log (7/0); take-s3-inputs.jsonl |  |
| 10 | S4 | L on Level 1's win screen loads level2.tscn; the shortcut is not on screen | PASS | capture/take-s4-godot.log (4/0); CHANGE-BRIEF Revision 1 |  |
| 11 | S5 | Esc on Telegraph tick 20, 91 paused ticks, resume at 21 | PASS | capture/take-s5-godot.log (7/0) |  |
| 12 | S6 | Level 1: F3 shows nothing; fork 1 strikes empty P1 | PASS | capture/take-s6-godot.log (7/0) |  |
| 13 | C1–C5 | Code excerpts are fork.gd lines at 18a5abc | PASS | read by line range with git show |  |
| 14 | C6 | Telegraph 72 physics ticks at 30 and 144 fps | PASS | logs/godot_test_a9_rates_{30,144}fps.log:176–178 |  |
| 15 | T1–T3 | starter 4/4 exit 1 → fixed 8/0 exit 0 | PASS | capture/try-transcript.txt (real run, session 06) |  |
| 16 | T2W | First-tick worked example: Idle 0 → enter Track 0 → count 1, one tick; 6th tick → Telegraph, aim shown 0 | PASS | teach/TUTORIAL.md §3, "Worked example" (fragments checked verbatim) |  |
| 17 | T4 | Option A, 120/30; TRACK tick to 119, then IDLE tick 0, cooldown 30; check still passes but does not test the timeout | PASS | teach/TUTORIAL.md §8 (fragments checked verbatim); logs/a9-ext-lost120_check_detection_60fps.log (8/0) |  |
| 18 | K1 | about a hundredth of a millisecond per fork per tick, one machine | PASS | TEST-REPORT.md A9 CPU cost (0.0074–0.0102 ms) |  |
| 19 | K1B | Kiran (b), quoted: the display matched the behaviour he observed | PASS | sessions/a9/A9-HUMAN-RECORD.md, Short answers (b) (verbatim) |  |
| 20 | K2 | One participant (AN), Exercise 1, in person, fresh clone, ~18 min, help locating files, one boundary hint, 8/8; first-tick uncertainty → worked example; one person, one exercise; Ex 2–3 not tried | PASS | sessions/a9/A9-TRYOUT-AN.md; A9-HUMAN-RECORD.md section 7; evidence/a9-tryout-AN/check_detection_60fps.log |  |
| 21 | K3 | Kiran (c), quoted; future work, not part of A9 | PASS | sessions/a9/A9-HUMAN-RECORD.md, Short answers (c) (verbatim; confirmed 2026-12-10) |  |
| 22 | K4 | Who did what | PASS | CHANGE-BRIEF.md Authorship; SOURCES.md |  |
| 23 | K4K | Kiran (d), quoted | PASS | sessions/a9/A9-HUMAN-RECORD.md, Short answers (d) (verbatim) |  |
| 24 | K5 | Game source as captured 18a5abc, unchanged through 83b9bab; build_id 3a4dc17f…d4a3; narration is an AI voice (Kokoro) | PASS | capture/take-run.txt; git diff --stat 18a5abc 83b9bab -- godot/game godot/features godot/project.godot godot/ui (empty, checked by make_timeline.py) |  |
| 25 | K5 | The repository and this film's details are linked in the description | EXEMPT | neutral pointer; no access claim is made | link checks are 5.12 / 9.9 (Kiran) |
| 26 | BVDT | Checks: rules hold in tested scenarios; Kiran's play: readable, dodgeable; one learner passed Exercise 1 | PASS | TEST-REPORT.md A9; A9-HUMAN-RECORD.md (gameplay passes 1–2, Short answers (a)); A9-TRYOUT-AN.md |  |
