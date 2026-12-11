# BEAT SHEET (planning draft): A9 film, "Teach a Fork to Think: a State Machine in Godot 4"

Drafted by Claude Code: structure in session 05; **session 06 (2026-12-09)** updated it after Kiran's decisions 2–4. Three short Show beats were added (S4–S6). Explain now uses one primary source (Orkin, GDC 2006), and the committed telegraph is introduced as our own design choice. The Dark Souls blog beat is gone. Timings were re-budgeted to stay under 15:00. The draft narration for every beat is in `SCRIPT.md`. **Session 07 (2026-12-10)** applied Kiran's decisions 1 and 3: T4 is Option A with `LOST_TICKS = 120` and `REST_TICKS = 30`, and S4 gains an editorial "Level 2" film caption and a cut to Level 2 footage (budget 0:15 → 0:20). Session 07 also made a **draft cut** (TTS for the non-PENDING lines, PENDING cards, a DRAFT render outside git); its measured timings are in `CAPTURE.md`, "Session 07: draft cut". The budgets below are the plan. Lines marked **PENDING (human)** depend on Kiran's observations or on the tryout, and are not written until those exist.

**Workflow:** Brutalist `godot-waikthrough` in **walker** mode (`~/Documents/brutalist.art/skills/make/godot-waikthrough/SKILL.md`, §3), with `show-tell` drawings for Explain (`…/skills/make/show-tell/SKILL.md`, law 1: one drawing per beat) and the `your-turn` closing block (`…/skills/make/your-turn/SKILL.md`). Voice: Liam (Kokoro `am_onyx`). Landscape, native 3840 × 2160. Regular outro per OUTRO-LOCK.md.

**Order (handout + walker mode):** Walker opening (B00) → built-result summary (B01) → Explain (short) → Show (longest) → Try → Close → Verdict → Your Turn → regular outro.

## Timing budget (session 06)

| Block | Beats | Session 05 | Session 06 | **Session 07** |
|---|---|---|---|---|
| Walker opening + summary | B00, B01 | 0:55 | 0:55 | **0:55** |
| Explain | E1–E4 | 2:10 | 2:00 | **2:00** |
| **Show** | S1–S6, C1–C6 | 6:15 | 6:35 | **6:40** (S4 0:15 → 0:20) |
| Try | T1–T4 | 1:55 | 1:55 | **1:55** |
| Close | K1–K5 | 1:45 | 1:45 | **1:45** |
| Verdict → Your Turn → outro | BVDT, BHTF, BOUT | 1:01 | 1:01 | **1:01** |
| **Total** | 30 beats (was 27) | 14:01 | 14:11 | **14:16** (limit 15:00; 44 s margin) |

- **Show** is still the longest block (6:40 in session 07, more than three times Explain's 2:00).
- **What changed to make room for the three new beats** (+1:00: S4 0:15, S5 0:20, S6 0:25):
  - S1 1:20 → 1:15, S2 1:05 → 1:00, S3 1:05 → 1:00;
  - C1–C5 0:30 → 0:25 each;
  - E2 0:35 → 0:30 (one source instead of two), E3 0:30 → 0:25 (no Dark Souls analysis).
  - No gameplay interval was shortened: each take's action interval is shorter than its beat (see `CAPTURE.md`, take table).
- These are budgets, not measurements. They are re-checked against measured Kokoro audio before any render. If the measured total passes 15:00, Show's code beats are tightened first, never the gameplay intervals (godot-waikthrough timing contract).

## Beats

| ID | Block | Budget | On screen | What the narration must carry |
|---|---|---|---|---|
| B00 | Walker opening | 0:20 | `ClaudeComposerAsk`: "Please use Walker to convert my game design document about …" (forks that react to the jelly with a fixed warning) | Labelled **illustrative reconstruction**, not a historical transcript (skill §3). |
| B01 | Built-result summary | 0:35 | hesitant-writer overview, with one correction | Level 2: six plates, four forks that watch the jelly and warn before they strike; Level 1 unchanged. Limits: checked headless; not yet judged in play (**PENDING (human)**). |
| E1 | Explain | 0:35 | show-tell drawing `E1_StateLoop`: five kraft states on a loop, a terracotta dot moving state to state | What a finite state machine is: one state at a time; rules say when to switch. Sense → decide → act. |
| E2 | Explain | 0:30 | drawing `E2_FearFSM`: three dark state blocks, a planner page above; caption "per Orkin, GDC 2006" | Why games use FSMs: Orkin (GDC 2006), "Nearly every game that exhibits any A.I. at all uses some form of an FSM"; F.E.A.R.'s FSM "has only three states", with A* planning on top (`sources.md` §1, pp. 1–2). Spoken attribution (show-tell law 8). |
| E3 | Explain | 0:25 | drawing `E3_Committed`: a 72-tick bar fills while the jelly leaves; the fork strikes the empty plate; label "our choice" | The committed telegraph: **our design choice** (CHANGE-BRIEF.md §1), attributed to no game. |
| E4 | Explain | 0:30 | drawing `E4_Exercises`: three crates, "detect / commit / recover", a check drops on each | The learner (§2) and the objectives (§3), in Kiran's words, credited. |
| S1 | Show | 1:15 | **scripted-input capture** `take-s1`, F3 on | Approach P1, linger: TRACK → aim 1…6 → TELEGRAPH 72 ticks; dodge to P0; the committed Stab hits the empty plate; bait, then cross during the 48-tick cooldown. |
| S2 | Show | 1:00 | **scripted-input capture** `take-s2`, F3 on | Two adjacent forks: staggered telegraphs; each crossing lands on the plate whose fork just struck. |
| S3 | Show | 1:00 | **scripted-input capture** `take-s3`, F3 on | Splat with the checkpoint on P1: fork 1 finishes and holds; fork 2's committed Stab still lands on Telegraph tick 72 during SPLAT/REFORM; fork 1 returns to Idle with a fresh cooldown. |
| **S4** | Show (new) | 0:20 | **scripted-input capture** `take-s4`: the end of Level 1, the win prompt, L, Level 2's intro. As Level 2's scene starts (take frame 661, tick 662), an **editorial caption "Level 2"** appears: a film overlay (cream card, outside the game picture's HUD positions, marked "film caption"), not the game's HUD, which is unchanged. Then **cut** to existing Level 2 footage: `take-s1`, F3 on, fork 1 IDLE → TRACK (tick 85) → TELEGRAPH (tick 108), labelled as an excerpt of take S1 | L on Level 1's win screen loads Level 2. The shortcut isn't shown on screen, by design (Revision 1). Then the reactive behaviour that makes it Level 2: Track, then Telegraph. |
| **S5** | Show (new) | 0:20 | **scripted-input capture** `take-s5`, F3 on: Esc on Telegraph tick 20, 91 ticks paused, Esc | Pause freezes every fork: "TELEGRAPH 20" holds; on resume it reads 21; the Stab still comes after 72 playing ticks. |
| **S6** | Show (new) | 0:25 | **scripted-input capture** `take-s6`: Level 1, F3 (nothing appears), the jelly stands on P0 while fork 1 strikes its empty plate, then crosses | Level 1 keeps its fixed cycle: the forks run their old rhythm whatever the jelly does, and F3 is an ordinary key there. |
| C1 | Show (code) | 0:25 | code card `fork.gd:377–384`, then a held frame of S1 | Detection: Idle → Track at `dx ≤ 220`, only after the cooldown. Then the frame where TRACK appears. |
| C2 | Show (code) | 0:25 | `fork.gd:390`, `:410–413`, then an S1 replay (labelled) of aim 1…6 | Consecutive count, reset on leaving; Telegraph on the 6th tick. |
| C3 | Show (code) | 0:25 | `fork.gd:391–395`, then S1/S3 | The committed countdown: no `dx` in the Telegraph branch. Then: Stab on tick 72 even though the jelly left (S1) or splatted (S3). |
| C4 | Show (code) | 0:25 | `fork.gd:396–409`, then the S1 cross | Stab 7 + 18, Retract 17, cooldown 48. Then: the bait-then-cross window. |
| C5 | Show (code) | 0:25 | `fork.gd:201–211` (`hold_raised`), `:419–441` (`harmless_in`), then S3 | Respawn hold, and the conservative `harmless_in` (true guarantees raised; false promises nothing). |
| C6 | Show | 0:15 | terminal excerpt: `logs/godot_test_a9_rates_{30,144}fps.log:176–178` | Physics ticks, not frames: the Telegraph is 72 ticks at 30 and at 144 fps. **Reconstruction** of log lines, labelled. |
| T1 | Try | 0:40 | still `media/try/T1-reconstruction.png`, label "Reconstruction of a real run (log: …try-transcript.txt)" | Untouched Exercise 1 stub: `check_detection` fails 4 / 4 on assertions (exit 1), each with a teaching message. |
| T2 | Try | 0:30 | still `T2-reconstruction.png` (the diff), same label | The fix: two bands, the counter and its reset. |
| T3 | Try | 0:25 | still `T3-reconstruction.png`, same label | Rerun: 8 / 0, exit 0. |
| T4 | Try | 0:20 | `sessions/a9/TUTORIAL-PACKET.md` §8, Option A (typeset card, labelled) | The "lost track" timeout challenge, **chosen by Kiran (2026-12-09)**: `LOST_TICKS = 120`, `REST_TICKS = 30` (verified: `logs/a9-ext-lost120_check_detection_60fps.log`). Final check: it must match TUTORIAL.md (COVERAGE-PLAN.md). |
| K1 | Close | 0:30 | drawing: two columns, "checks prove" / "eyes judge" | What the checks prove (R1–R11, RR, exercise checks, cost) and what they don't (fairness, readability, learning). |
| K2 | Close | 0:20 | drawing or tryout still | **PENDING (human)**: what the tryout showed, or that there wasn't one. |
| K3 | Close | 0:15 | drawing | One next step. **PENDING (human)**. |
| K4 | Close | 0:25 | drawing: human / AI | Human and AI contributions (CHANGE-BRIEF.md "Authorship", SOURCES.md). Filled in the final render from Kiran's answer (d), sessions/a9/A9-HUMAN-RECORD.md, Short answers. |
| K5 | Close | 0:15 | revision slate | The revision shown: rev `18a5abc`, build_id `3a4dc17f…d4a3` (`capture/take-run.txt`). |
| BVDT | Verdict | 0:25 | `ClaudeVerdictArtifact` | Observed working (headless and in the scripted takes), untested (play feel, tryout), planned. **PENDING (human)** for anything from play. |
| BHTF | Your Turn | 0:30 | `ClaudeComposerAsk`, "Your turn." | One relevant Walker prompt, read in full, and one experiment. |
| BOUT | Outro | 0:06 | `ClaudeTitleOutro` | Exact title, then "At Nik Bear Brown". No jingle, no game audio. |

Beat count: B00, B01, E1–E4, S1–S6, C1–C6, T1–T4, K1–K5, BVDT, BHTF, BOUT = 30.

## Session 11 (2026-12-10): final render

Every PENDING (human) slot is filled from the record (SCRIPT.md, session 11). The beats changed as follows:
- **B01P → B01K:** Kiran's answer (a), quoted on a card.
- **New K1B:** Kiran's answer (b), on the debug view.
- **K2:** the tryout's bounded facts.
- **K3:** Kiran's confirmed next step (c), marked future work.
- **K4P → K4K:** Kiran's answer (d).
- **New T2W:** the tutorial's first-tick worked example.
- **T4:** typeset from `teach/TUTORIAL.md` §8, with the 0–119 Track-tick display.
- **K5:** "Game source as captured: 18a5abc (unchanged through <HEAD>)", the AI-voice statement and the description line.
- **BVDT:** the bounded verdict only.
- **BOUT:** the confirmed title.

38 beats, all voiced. The measured timings are in CAPTURE.md, "Session 11: final render".
