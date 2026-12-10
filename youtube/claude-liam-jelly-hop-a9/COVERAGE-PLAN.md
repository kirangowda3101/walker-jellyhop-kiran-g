# COVERAGE PLAN: A9 film (planning draft, Claude Code, session 05)

Each beat in BEAT-SHEET.md → the evidence it shows → what kind of visual it is.

**Kinds of visual:**
- **real captured play:** a person playing;
- **scripted-input capture:** the real game rendered by Movie Maker, driven by `capture/capture_driver.gd` through real key events;
- **reconstruction:** a drawing, card or re-typeset log built for the film.

Every scripted-input capture and every reconstruction carries an on-screen label on every frame, e.g. "Scripted-input capture: not a human playtest" and "Reconstruction". Replays and held frames are labelled as such (A7 film precedent: `youtube/claude-liam-jelly-hop-a7/CAPTURE.md`). The skill's machine-readable `coverage.json` and `beat_sheet.json` are written **after** the film takes exist, with their real hashes and times (`godot-waikthrough/references/capture-and-coverage.md`: "The schema example is not evidence"). None is written yet.

**Real captured play:** none exists. The Show beats use scripted-input captures. Kiran's own play (checklist 4.5, 4.6) can replace or join them only if Kiran records it (`human-input`, with notes or timecodes as its input log). Until then, the film says plainly that what is shown is scripted.

| Beat | Evidence shown | Visual kind | Label on screen |
|---|---|---|---|
| B00 | CHANGE-BRIEF.md §1, Kiran's decisions | reconstruction (composer) | "Illustrative reconstruction" |
| B01 | `godot/game/level2.tscn`; `slice_tuning.gd:97–99`; TEST-REPORT.md A9 | reconstruction (overview) | "Reconstruction" |
| E1 | `fork.gd:14` (`enum AiState`), `:370–417` | show-tell drawing | "Reconstruction" (drawing) |
| E2 | `sources.md` 1 (Orkin, GDC 2006), 2 (Isla, GDC 2005) | show-tell drawing + spoken attribution | source captions |
| E3 | `sources.md` 3 (Dark Souls 3 attack anatomy); CHANGE-BRIEF.md §1 for the commitment rule | show-tell drawing | "my own reading" caption on the commitment point |
| E4 | CHANGE-BRIEF.md §2, §3 (Kiran) | show-tell drawing | "Kiran's objectives" |
| S1 | take `take-s1` (to be recorded with `capture/run_captures.sh take 1`); route validated headless in `capture/validate-s1-godot.log` (7 / 0) and `validate-s1-inputs.jsonl` | scripted-input capture, F3 on | "Scripted-input capture: not a human playtest" + per-frame tick, state, aim, cooldown from the input log |
| S2 | take `take-s2`; validated in `capture/validate-s2-godot.log` (9 / 0) | scripted-input capture, F3 on | same |
| S3 | take `take-s3`; validated in `capture/validate-s3-godot.log` (7 / 0); rule evidence `logs/godot_test_a9_respawn_60fps.log` | scripted-input capture, F3 on | same |
| C1 | `godot/features/fork/fork.gd:377–384`; held frame of S1 at its first TRACK tick | code card (reconstruction) + held frame | "Code: fork.gd" / "Held frame" |
| C2 | `fork.gd:390`, `:410–413`; S1 replay of the aim ticks | code card + labelled replay | "Replay" |
| C3 | `fork.gd:391–395`; S1 Stab tick = Telegraph + 72 (validated: Telegraph 108, Stab 180) | code card + capture excerpt | "Code" / capture label |
| C4 | `fork.gd:396–409`; S1 bait-then-cross (validated: landed on P1 on cooldown tick 35, 27 ignored cooldown ticks in the strike band) | code card + capture excerpt | same |
| C5 | `fork.gd:201–211`, `:419–441`; S3; `logs/godot_test_a9_harmless_60fps.log` | code card + capture excerpt | same |
| C6 | `logs/godot_test_a9_rates_30fps.log:176–178`, `logs/godot_test_a9_rates_144fps.log:176–178` | re-typeset log card | "Reconstruction of log lines" |
| T1–T3 | `capture/try_terminal.sh` run in Terminal (timed `script -r` recording); dry transcript `capture/try-transcript.txt` (starter 4 / 4 exit 1 → fixed 8 / 0 exit 0) | terminal capture (scripted) | "Scripted terminal run, not a learner" |
| T4 | the challenge in `teach/TUTORIAL.md` (Kiran, not yet written) | file view | PENDING (human) |
| K1 | TEST-REPORT.md A9; CHANGE-BRIEF.md §4.5, §8 | drawing | "Reconstruction" |
| K2 | the tryout record (A9-TRYOUT-KIT.md, when run) | PENDING (human) | — |
| K3 | Kiran's choice | PENDING (human) | — |
| K4 | CHANGE-BRIEF.md "Authorship"; SOURCES.md; session prompts `prompts/a9/` | drawing | — |
| K5 | `capture/take-run.txt` (`rev`, `build_id`) | slate | revision text |
| BVDT | TEST-REPORT.md A9; human-check rows | verdict card | — |
| BHTF | a Walker prompt about this film | composer | "Your turn." |
| BOUT | — | `ClaudeTitleOutro` | — |

## Features to cover (godot-waikthrough §1 inventory, A9 scope)

| Feature | Status | Shown in |
|---|---|---|
| Idle → Track at 220 px, line to the jelly | implemented | S1, C1 |
| 6-tick consecutive aim at 125 px, reset on leaving | implemented | S1, C2 |
| Committed 72-tick Telegraph (shadow, warning glow) | implemented | S1, S2, S3, C3 |
| Stab 7 + 18, Retract 17 | implemented | S1–S3, C4 |
| 48-tick cooldown (bait, then cross) | implemented | S1, C4 |
| Two adjacent forks, staggered | implemented | S2 |
| Respawn: checkpoint fork holds; other forks keep deciding | implemented | S3, C5 |
| F3 debug view (Level 2 only) | implemented | S1–S3 (on throughout) |
| L on Level 1's win screen loads Level 2 (not shown on screen) | implemented | not in the beat list yet: a short capture or a mention in B01; Kiran decides |
| Pause freezes the forks (R8) | implemented | not shown; mention only, or add a short take |
| Level 1 unchanged (CYCLE) | implemented | not shown; covered by K1's evidence list |

The last three rows are implemented but not yet in a beat, so this is not a **complete walkthrough** claim (skill §2). Kiran decides whether to add takes or accept a partial walkthrough.
