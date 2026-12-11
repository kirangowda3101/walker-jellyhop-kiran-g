# COVERAGE PLAN: A9 film (planning draft; Claude Code, session 05; updated in session 06, 2026-12-09)

Each beat in BEAT-SHEET.md → the evidence it shows → what kind of visual it is.

**Kinds of visual:**
- **real captured play:** a person playing;
- **scripted-input capture:** the real game rendered by Godot's Movie Maker, driven by `capture/capture_driver.gd` through real key events;
- **reconstruction:** a drawing, card, re-typeset log or terminal still built for the film.

**Labels.** Every scripted-input capture carries `Scripted input — real game, not human play` on every frame. It is drawn in the take itself, by the driver (CAPTURE.md, Session 06). Every reconstruction carries its own label. Replays and held frames are labelled as such. The skill's machine-readable `coverage.json` and `beat_sheet.json` are written after narration exists, with their real times (`godot-waikthrough/references/capture-and-coverage.md`: "The schema example is not evidence"). Neither is written yet.

**Real captured play:** none. Kiran's decision 3 (2026-12-09): the Show beats use actual Godot gameplay captures, honestly labelled as scripted input. Human playtesting is a separate requirement, still pending (`sessions/a9/A9-HUMAN-RECORD.md`). The film never presents a scripted take as human play.

| Beat | Evidence shown | Visual kind | Label on screen |
|---|---|---|---|
| B00 | CHANGE-BRIEF.md §1, Kiran's decisions | reconstruction (composer) | "Illustrative reconstruction" |
| B01 | `godot/game/level2.tscn`; TEST-REPORT.md A9 | reconstruction (overview) | "Reconstruction" |
| E1 | `fork.gd:14` (`enum AiState`), `:370–417` | show-tell drawing `E1_StateLoop` (`explain/scenes.py`) | drawn picture (no gameplay) |
| E2 | `sources.md` §1: Orkin, GDC 2006, pp. 1–2 | show-tell drawing `E2_FearFSM` + spoken attribution | "per Orkin, GDC 2006" |
| E3 | CHANGE-BRIEF.md §1 (Kiran's decision); **our design choice**, no source | show-tell drawing `E3_Committed` | "our choice" |
| E4 | CHANGE-BRIEF.md §2, §3 (Kiran) | show-tell drawing `E4_Exercises` | — |
| S1 | `take-s1` (CAPTURE.md, Session 06), 7 / 0 | scripted-input capture, F3 on | scripted-input label |
| S2 | `take-s2`, 9 / 0 | scripted-input capture, F3 on | same |
| S3 | `take-s3`, 7 / 0; rule evidence `logs/godot_test_a9_respawn_60fps.log` | scripted-input capture, F3 on | same |
| **S4** | `take-s4`, 4 / 0: Level 1 won by keys, L → `level2.tscn` (take frames up to 851); then an excerpt of `take-s1` (frames 70–125: fork 1 IDLE → TRACK at tick 85 → TELEGRAPH at tick 108, F3 on) | scripted-input capture, then a labelled excerpt of another scripted-input take; the "Level 2" caption is an **editorial film overlay** (not game HUD; the game's HUD is unchanged) | scripted-input label; "Film caption — not part of the game" beside "Level 2"; "Excerpt of take S1 (Level 2, F3 on)" |
| **S5** | `take-s5`, 7 / 0: PAUSED 91 ticks, forks frozen, resume +1, Stab 72 playing ticks after the Telegraph; rule evidence `logs/godot_test_a9_freeze_60fps.log` | scripted-input capture, F3 on | same |
| **S6** | `take-s6`, 7 / 0: 5 CYCLE forks, cycle position +1 per tick, fork 1 strikes empty P1 at 281; rule evidence `logs/godot_test_a9_level1_60fps.log` | scripted-input capture (Level 1, no debug view exists) | same |
| C1 | `godot/features/fork/fork.gd:377–384`; held frame of S1 at its first TRACK tick | code card + held frame | "Code: fork.gd" / "Held frame" |
| C2 | `fork.gd:390`, `:410–413`; S1 replay of the aim ticks | code card + labelled replay | "Replay" |
| C3 | `fork.gd:391–395`; S1 Stab = Telegraph + 72 (108 → 180) | code card + capture excerpt | "Code" / capture label |
| C4 | `fork.gd:396–409`; S1 cross on cooldown tick 35 | code card + capture excerpt | same |
| C5 | `fork.gd:201–211`, `:419–441`; S3; `logs/godot_test_a9_harmless_60fps.log` | code card + capture excerpt | same |
| C6 | `logs/godot_test_a9_rates_30fps.log:176–178`, `logs/godot_test_a9_rates_144fps.log:176–178` | re-typeset log card | "Reconstruction of log lines" |
| T1–T3 | `capture/try-transcript.txt` (real run, session 06: 4 / 4 exit 1 → 8 / 0 exit 0), drawn by `capture/try_reconstruct.py` | reconstruction (terminal stills) | "Reconstruction of a real run (log: …try-transcript.txt)" |
| T4 | `sessions/a9/TUTORIAL-PACKET.md` §8 Option A, **chosen by Kiran (2026-12-09)**: `LOST_TICKS = 120`, `REST_TICKS = 30`; verified against the existing check (`logs/a9-ext-lost120_check_detection_60fps.log`: 8 / 0; `logs/a9-ext-lost40_check_detection_60fps.log`: the 40-tick control fails 7 / 1) | typeset card (reconstruction of the packet's text) | "Typeset from TUTORIAL-PACKET.md §8 — not a screenshot" |
| K1 | TEST-REPORT.md A9; CHANGE-BRIEF.md §4.5, §8 | drawing | — |
| K2 | the tryout record (A9-TRYOUT-KIT.md, when run) | PENDING (human) | — |
| K3 | Kiran's choice | PENDING (human) | — |
| K4 | CHANGE-BRIEF.md "Authorship"; SOURCES.md; `prompts/a9/` | drawing | — |
| K5 | `capture/take-run.txt` (rev `18a5abc`, build_id `3a4dc17f…d4a3`) | slate | revision text |
| BVDT | TEST-REPORT.md A9; human-check rows | verdict card | — |
| BHTF | a prompt about this film's mechanism | composer | "Your turn." |
| BOUT | — | `ClaudeTitleOutro` | — |

## Features to cover (godot-waikthrough §1 inventory, A9 scope)

| Feature | Status | Shown in |
|---|---|---|
| Idle → Track at 220 px, line to the jelly | implemented | S1, C1 |
| 6-tick consecutive aim at 125 px, reset on leaving | implemented | S1, C2 |
| Committed 72-tick Telegraph (shadow, warning glow) | implemented | S1, S2, S3, S5, C3 |
| Stab 7 + 18, Retract 17 | implemented | S1–S3, C4 |
| 48-tick cooldown (bait, then cross) | implemented | S1, C4 |
| Two adjacent forks, staggered | implemented | S2 |
| Respawn: checkpoint fork holds; other forks keep deciding | implemented | S3, C5 |
| F3 debug view (Level 2 only) | implemented | S1–S3, S5 (on throughout); S6 shows F3 doing nothing in Level 1 |
| L on Level 1's win screen loads Level 2 (not shown on screen) | implemented | **S4** (session 06; session 07 adds the "Level 2" film caption and the cut to reactive Level 2 footage) |
| Pause freezes the forks (R8) | implemented | **S5** (session 06) |
| Level 1 unchanged (CYCLE) | implemented | **S6** (session 06) |

Every implemented feature in this list now has a take. The skill's "complete walkthrough" claim still needs `coverage.json` with measured times and the visual review (`_qc/REPORT.md`), and neither exists yet. S4's weak point (Level 2's intro looks like Level 1's) is handled by Kiran's decision 3 (2026-12-09): an editorial "Level 2" caption as a film overlay, then reactive Level 2 footage; the game's HUD stays unchanged.

## Final checks before the film is called final

- **T4 must match TUTORIAL.md.** The film's challenge is Option A, `LOST_TICKS = 120`, `REST_TICKS = 30`. When Kiran's `teach/TUTORIAL.md` exists, check that its challenge section states the same option and values (Kiran's decision 1: the tutorial and the film's Try segment both match Option A). Any mismatch is reported to Kiran before the film is called final.
- Every PENDING (human) line is written by Kiran and voiced; no PENDING card remains.

## Session 11 (2026-12-10): final checks

- **T4 matches TUTORIAL.md.** It is now typeset from `teach/TUTORIAL.md` §8 itself. `tools/make_reel.py` checks the section's fragments verbatim: 120/30, "count up to 119 … IDLE tick 0 … cooldown 30", and "does not verify the new 120/30 behavior". The first-tick worked example (§3) has its own card, T2W.
- **No PENDING card remains.** The human lines are voiced from the record only: B01K, K1B, K2, K3, K4K and BVDT. Kiran's quotations are checked verbatim against `sessions/a9/A9-HUMAN-RECORD.md`, and the tryout facts against `sessions/a9/A9-TRYOUT-AN.md`.
- The coverage record is unchanged: no take is human play. Kiran's play is quoted, not shown.
