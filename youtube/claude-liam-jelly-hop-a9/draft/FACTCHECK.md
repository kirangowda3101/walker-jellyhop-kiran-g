# FACTCHECK — A9 film, DRAFT cut (pending human lines)

Claude Code, session 07 (2026-12-10). Every claim in the voiced narration, with its source in the repository.

| # | Beat | Claim | Verdict | Source | Fix |
|---|---|---|---|---|---|
| 1 | B00 | The ask is an illustrative reconstruction, not a transcript | EXEMPT | labelled on screen and in narration |  |
| 2 | B01 | Level 2: six plates, four forks; Level 1 keeps its fixed rhythm | PASS | godot/game/level2.tscn; take-s4 check "4 reactive forks"; R9 test 12/0 |  |
| 3 | E2 | Orkin (GDC 2006): nearly every game with AI uses some form of FSM; F.E.A.R.'s FSM has three states, with A* planning | PASS | sources.md §1 (pp. 1–2, verbatim) |  |
| 4 | E3 | The committed telegraph is our design choice | PASS | CHANGE-BRIEF.md §1 (Kiran's decision) |  |
| 5 | E4 | Learner and objectives are Kiran's | PASS | CHANGE-BRIEF.md §2, §3, Authorship |  |
| 6 | S1 | Telegraph 108 → Stab 180; cross on cooldown tick 35 | PASS | capture/take-s1-godot.log (7/0) |  |
| 7 | S2 | fork 2 Telegraph 174, fork 3 Telegraph 246 | PASS | capture/take-s2-godot.log (9/0) |  |
| 8 | S3 | fork 2 Stab 72 after its Telegraph during SPLAT/REFORM; control returns 272 | PASS | capture/take-s3-godot.log (7/0); take-s3-inputs.jsonl |  |
| 9 | S4 | L on Level 1's win screen loads level2.tscn; the shortcut is not on screen | PASS | capture/take-s4-godot.log (4/0); CHANGE-BRIEF Revision 1 |  |
| 10 | S5 | Esc on Telegraph tick 20, 91 paused ticks, resume at 21 | PASS | capture/take-s5-godot.log (7/0) |  |
| 11 | S6 | Level 1: F3 shows nothing; fork 1 strikes empty P1 | PASS | capture/take-s6-godot.log (7/0) |  |
| 12 | C1–C5 | Code excerpts are fork.gd lines at 18a5abc | PASS | read by line range with git show |  |
| 13 | C6 | Telegraph 72 physics ticks at 30 and 144 fps | PASS | logs/godot_test_a9_rates_{30,144}fps.log:176–178 |  |
| 14 | T1–T3 | starter 4/4 exit 1 → fixed 8/0 exit 0 | PASS | capture/try-transcript.txt (real run, session 06) |  |
| 15 | T4 | Option A, LOST_TICKS 120, REST_TICKS 30, still passes check_detection | PASS | logs/a9-ext-lost120_check_detection_60fps.log (8/0) |  |
| 16 | K1 | about a hundredth of a millisecond per fork per tick, one machine | PASS | TEST-REPORT.md A9 CPU cost (0.0074–0.0102 ms) |  |
| 17 | K4 | Who did what | PASS | CHANGE-BRIEF.md Authorship; SOURCES.md | Kiran's own words PENDING (K4P) |
| 18 | K5 | Revision 18a5abc, build_id 3a4dc17f…d4a3 | PASS | capture/take-run.txt |  |
| 19 | B01P, K2, K3, K4P, BVDT | PENDING (human) lines | EXEMPT | not voiced; visible PENDING card and planned silence | Kiran writes them |
