# BEAT SHEET (planning draft): A9 film, "Teach one game-AI technique: the reactive fork"

Drafted by Claude Code (session 05, 2026-12-09) as **structure only**: no final narration, no TTS, no render. The intent lines say what each beat must carry; the final words are written after the takes are captured and inspected (godot-waikthrough §4: capture evidence first, then author `beat_sheet.json`, `RIFF.md` and `SCRIPT.md`). Lines marked **PENDING (human)** depend on Kiran's observations or on the tryout and must not be written until those exist.

**Workflow:** Brutalist `godot-waikthrough` in **walker** mode (`~/Documents/brutalist.art/skills/make/godot-waikthrough/SKILL.md`, §3), with `show-tell` drawings for Explain (`…/skills/make/show-tell/SKILL.md`, law 1: one drawing per beat) and the `your-turn` closing block (`…/skills/make/your-turn/SKILL.md`). Voice: Liam (Kokoro `am_onyx`). Landscape, native 3840 × 2160. Regular outro per OUTRO-LOCK.md.

**Order (handout + walker mode):** Walker opening (B00) → built-result summary (B01) → Explain (short) → Show (longest) → Try → Close → Verdict → Your Turn → regular outro.

## Timing budget

| Block | Beats | Budget |
|---|---|---|
| Walker opening + summary | B00, B01 | 0:55 |
| Explain | E1–E4 | 2:10 |
| **Show** | S1–S3, C1–C6 | **6:15** |
| Try | T1–T4 | 1:55 |
| Close | K1–K5 | 1:45 |
| Verdict → Your Turn → outro | BVDT, BHTF, BOUT | 1:01 |
| **Total** | 27 beats | **14:01** (limit 15:00; 59 s margin) |

Show is the longest block (6:15) and Explain is short (2:10), as the handout requires. The budget is re-checked against measured Kokoro audio before render; if the measured total passes 15:00, Show's code beats are tightened first, never the gameplay intervals (godot-waikthrough timing contract).

## Beats

| ID | Block | Budget | On screen | What the narration must carry (intent, not final words) |
|---|---|---|---|---|
| B00 | Walker opening | 0:20 | `ClaudeComposerAsk`: "Please use Walker to convert my game design document about …" (the A9 brief's idea: forks that react to the jelly with a fixed warning) | Labelled **illustrative reconstruction**, not a historical transcript (skill §3). |
| B01 | Built-result summary | 0:35 | hesitant-writer overview, with one correction | "Level 2 of Jelly Hop: six plates, four forks that watch the jelly and warn before they strike; Level 1 unchanged." State limits: headless-checked; not yet judged in play (PENDING until Kiran's checks). |
| E1 | Explain | 0:35 | show-tell drawing: one fork, five states as five stations on a loop | What a finite state machine is: one state at a time; rules say when to switch. Sense → decide → act. |
| E2 | Explain | 0:35 | drawing: two "real game" cards (F.E.A.R., Halo 2) | Why games use FSMs, with sources: Orkin (GDC 2006) on how common FSMs are and F.E.A.R.'s three-state FSM; Isla (GDC 2005) on Halo 2's hierarchical FSM / behavior tree. Spoken attribution (show-tell law 8). `sources.md` 1–2. |
| E3 | Explain | 0:30 | drawing: wind-up → hit → recovery bar | Telegraph and recovery: the Dark Souls 3 attack anatomy (`sources.md` 3). The "committed once it starts" fairness rule is labelled **my own reading** applied to this game (CHANGE-BRIEF.md §1), not a sourced claim. |
| E4 | Explain | 0:30 | drawing: the learner at a desk, three exercise boxes | The learner (§2) and the four objectives (§3), in Kiran's words, credited. |
| S1 | Show | 1:20 | **scripted-input capture**, scenario 1, F3 on | Approach P1, linger: TRACK → aim 1…6 → TELEGRAPH 72 ticks; dodge to P0; the committed Stab hits the empty plate; bait then cross during the 48-tick cooldown. |
| S2 | Show | 1:05 | **scripted-input capture**, scenario 2, F3 on | Two adjacent forks across the 120 px gap: staggered telegraphs; each crossing lands on the plate whose fork just struck. |
| S3 | Show | 1:05 | **scripted-input capture**, scenario 3, F3 on | Splat with checkpoint on P1: fork 1 finishes its attack and holds; fork 2's committed Stab still lands on Telegraph tick 72 during SPLAT/REFORM; fork 1 returns to Idle with a fresh cooldown. |
| C1 | Show (code) | 0:30 | code card `fork.gd:377–384`, then a held frame of S1 | Detection: Idle → Track at `dx ≤ 220`, only after the cooldown. Followed by the frame where TRACK appears. |
| C2 | Show (code) | 0:30 | `fork.gd:390`, `:410–413`, then S1 replay (labelled) of aim 1…6 | Consecutive count, reset on leaving; Telegraph on the 6th tick. |
| C3 | Show (code) | 0:30 | `fork.gd:391–395`, then S1/S3 | The committed countdown: no `dx` in the Telegraph branch. Behaviour: Stab on tick 72 though the jelly left (S1) or splatted (S3). |
| C4 | Show (code) | 0:30 | `fork.gd:396–409`, then S1 cross | Stab 7 + 18, Retract 17, cooldown 48 ("this tick is cooldown tick 0"). Behaviour: the bait-then-cross window. |
| C5 | Show (code) | 0:30 | `fork.gd:201–211` (`hold_raised`), `:419–441` (`harmless_in`), then S3 | Respawn hold and the conservative `harmless_in` (true guarantees raised; false promises nothing). |
| C6 | Show | 0:15 | terminal excerpt: `logs/godot_test_a9_rates_{30,144}fps.log:176–178` | Physics ticks, not frames: the Telegraph is 72 ticks at 30 and 144 fps. **Reconstruction** of log lines as a card, labelled. |
| T1 | Try | 0:40 | terminal capture (`capture/try_terminal.sh`) | Untouched Exercise 1 stub: `check_detection` fails 4 / 4 on assertions, each with a teaching message. |
| T2 | Try | 0:30 | the diff from the same capture | The fix: two bands, the counter and its reset. |
| T3 | Try | 0:25 | same capture | Rerun: 8 / 0, exit 0. |
| T4 | Try | 0:20 | a file from the repository | A challenge beyond the exercises: **PENDING (human)**. It comes from Kiran's `teach/TUTORIAL.md` once written (checklist 2.19). |
| K1 | Close | 0:30 | drawing: two columns, "checks prove" / "eyes judge" | What the checks prove (rules R1–R11, RR, exercise checks, cost) and what they don't (fairness, readability, learning). |
| K2 | Close | 0:20 | text-free drawing or tryout still | **PENDING (human)**: what the tryout showed, or that there wasn't one. Never invented. |
| K3 | Close | 0:15 | drawing | One next step. **PENDING (human)**: Kiran picks it after the tryout. |
| K4 | Close | 0:25 | drawing: two hands, human / AI | Human and AI contributions: Kiran's decisions, sections and review (CHANGE-BRIEF.md "Authorship"); Claude Code's code, tests and drafts. **PENDING (human)** for Kiran's own words. |
| K5 | Close | 0:15 | revision slate | The game revision shown (the take's `rev` and `build_id` from `capture/take-run.txt`). |
| BVDT | Verdict | 0:25 | `ClaudeVerdictArtifact` | Observed working (headless), untested (play feel, tryout), planned. **PENDING (human)** for anything from play. |
| BHTF | Your Turn | 0:30 | `ClaudeComposerAsk`, "Your turn." | One relevant Walker prompt, read in full, and one experiment (e.g. change the aim count and predict the check output first). |
| BOUT | Outro | 0:06 | `ClaudeTitleOutro` | Exact title, then "At Nik Bear Brown". No jingle, no game audio. |

Beat count: B00, B01, E1–E4, S1–S3, C1–C6, T1–T4, K1–K5, BVDT, BHTF, BOUT = 27.
