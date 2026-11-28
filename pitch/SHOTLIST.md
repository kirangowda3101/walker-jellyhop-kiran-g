# SHOTLIST — Jelly Hop: Fork From Above — Final Project Pitch

Draft v2, 2026-11-28 (Claude Code, from Kiran's request). godot-gamedev sheet format, as the A7 film. Not rendered; no audio generated. Every narration line is checked against `pitch/PROJECT-BRIEF.md` (`f34dd20`). Estimated duration = words ÷ 2.5; a footage beat runs max(narration, clip), and any extra time is a labelled held frame of the clip's last frame. **Estimated total: 203.2 s (3.39 min), 19 beats.**

Types: **real footage** = Kiran's screen recordings of tag `a7` (A7 `VIDEO` beat format). **repo artifact** = verbatim lines from a committed file or git output, source named on screen. **constructed card** = a text card labelled "constructed". Both cards and repo artifacts use `ClaudeVerdictArtifact`, an A7 component (A7 BVDT), because the A7 Godot panels hard-code `@NikBearBrown` (see below). Anything planned is labelled "planned". Super Mario Bros. is named only: no footage, screenshots, sprites or likeness.

| Beat | Question | Narration | Visual | Type | Source / in–out | On-screen label | Est. s |
|---|---|---|---|---|---|---|---|
| B00 | opening title | I'm Keeran Gowda, and this is my final project pitch: Jelly Hop, Fork From Above. | ClaudeVerdictArtifact: "Jelly Hop: Fork From Above" + 2 line(s) | constructed card | — | Final project pitch | 6.0 |
| B01 | 1. What is it? | In this recording, I played Jelly Hop: a jelly cube hopped across dinner plates, dodging forks that stabbed down from above. | hops and a fork strike | real footage | take1 (04ab7cb0…) in 1.20 s, out 7.10 s (5.9 s) + 2.5 s labelled hold | Played by me · tag a7 · godot --path · screen recording / take1 · 1.20–7.10 s · hops and a fork strike / Held frame | 8.4 |
| B02 | 1. What is it? | I will make it a finished vertical slice in Godot 4.7 with the GL Compatibility renderer: title screen, existing level, new second level, end screen, and a rerunnable test report. | ClaudeVerdictArtifact: "The finished slice" + 6 line(s) | constructed card | godot/project.godot lines 15, 32 (renderer); PROJECT-BRIEF.md §1 | constructed · planned | 12.0 |
| B03 | 2. Why would anyone care? | It will be for someone who wants a short, focused timing challenge. Here, each fork struck after a growing shadow warned. | hops under the forks | real footage | take1 (04ab7cb0…) in 13.50 s, out 19.00 s (5.5 s) + 2.9 s labelled hold | Played by me · tag a7 · godot --path · screen recording / take1 · 13.50–19.00 s · hops under the forks / Held frame | 8.4 |
| B04A | 2. Why would anyone care? | In World one-one of Super Mario Bros. on the N E S, which I played, each idea arrives on its own, and each one is a different kind. | ClaudeVerdictArtifact: "Super Mario Bros. World 1-1: variety, one at a time" + 2 line(s) | constructed card | PROJECT-BRIEF.md §2 | constructed · named only, no game art | 11.2 |
| B04B | 2. Why would anyone care? | Jelly Hop will apply that idea to one threat the jelly can only dodge, never defeat: the second level will introduce one fork rhythm at a time, then combine them. | ClaudeVerdictArtifact: "Jelly Hop: one threat, dodge only; rhythms (planned)" + 2 line(s) | constructed card | PROJECT-BRIEF.md §2 | constructed · planned | 12.0 |
| B05 | 3. Who opens it, and what do they do in the first sixty seconds? | Target role: gameplay programmer. Reader: a lead engineer, who in the first sixty seconds will open the web build and be playing, then find one command in the test report that reruns the suite. | ClaudeVerdictArtifact: "The first sixty seconds" + 4 line(s) | constructed card | PROJECT-BRIEF.md §3 | constructed · planned | 13.6 |
| B06 | 3. Who opens it, and what do they do in the first sixty seconds? | At tag a7, the controls appeared only on the pause screen. A title screen showing them will be built. | pause screen with the controls line | real footage | take1 (04ab7cb0…) in 7.30 s, out 13.30 s (6.0 s) + 1.6 s labelled hold | Played by me · tag a7 · godot --path · screen recording / take1 · 7.30–13.30 s · pause screen with the controls line / Held frame | 7.6 |
| B07 | 3. Who opens it, and what do they do in the first sixty seconds? | No one other than me has played it yet, so whether a new player can start within sixty seconds is untested. | ClaudeVerdictArtifact: "Who has played it" + 1 line(s) | repo artifact | TEST-REPORT.md line 7 | TEST-REPORT.md line 7 at a7 | 8.4 |
| B08 | 4. What does it prove about me? | Shaders, particles and animation each had their own change brief and headless tests. The fork warning test drove the real game loop and passed twenty-nine of twenty-nine checks. | ClaudeVerdictArtifact: "Briefs and tests" + 4 line(s) | repo artifact | CHANGE-BRIEF.md at tags a5, a6, a7; TEST-REPORT.md §A5.3 (line 342); logs/test_fork_warning_{30,60,144}fps.log line 33 | CHANGE-BRIEF.md line 1 at a5, a6, a7 · logs/test_fork_warning_60fps.log line 33 at a7 | 11.2 |
| B09 | 4. What does it prove about me? | I directed an AI agent with scoped tools; my launcher limited each session's tools and edit paths, and the test report recorded where I disagreed with Claude. | ClaudeVerdictArtifact: "Directing an agent" + 4 line(s) | repo artifact | sessions/a7/launch.sh (commit fc175e1); TEST-REPORT.md line 842; transcripts in sessions/ | sessions/a7/launch.sh lines 34, 36, 44 at fc175e1 · TEST-REPORT.md line 842 at a7 | 10.8 |
| B10 | 4. What does it prove about me? | For profiling, I recorded a headless CPU cost run; GPU readings were zero. I will measure the web build's frame time on a named machine and browser. | ClaudeVerdictArtifact: "Profiling" + 4 line(s) | repo artifact | TEST-REPORT.md lines 560, 564, 599 | TEST-REPORT.md lines 560, 564, 599 at a7 · pitch/PROJECT-BRIEF.md line 19 at f34dd20 · planned | 10.8 |
| B11 | 4. What does it prove about me? | A reviewer could fairly conclude that I specify behaviour before building and test it through the real game loop, but nothing about other players. | ClaudeVerdictArtifact: "What a reviewer can conclude" + 2 line(s) | constructed card | PROJECT-BRIEF.md §4 | constructed | 9.6 |
| B12 | 5. What is in, what is out, what comes first? | Three things are out of scope: more than two levels, a save system, and any controls other than the keyboard. | ClaudeVerdictArtifact: "Out of scope" + 2 line(s) | constructed card | PROJECT-BRIEF.md §5 | constructed | 8.0 |
| B13 | 5. What is in, what is out, what comes first? | First, I will make a bare web export of this level run, before new level work. It will count if it plays in a browser from start to the dome, and I will record browser and machine. | ClaudeVerdictArtifact: "First thing to make run" + 2 line(s) | constructed card | PROJECT-BRIEF.md §5 | constructed · planned | 14.8 |
| B14 | 6. What could sink it? | No export presets exist, and web export is unverified; some browsers may block audio until the player clicks or presses a key, and effects may perform differently. I will export this level first, log what breaks here, and fall back to macOS if web fails. | ClaudeVerdictArtifact: "What could sink it" + 3 line(s) | repo artifact | pitch/FRICTIONAL.md lines 1, 12 (commit dc70834); pitch/PROJECT-BRIEF.md line 29 (commit f34dd20) | pitch/FRICTIONAL.md lines 1, 12 at dc70834 · pitch/PROJECT-BRIEF.md line 29 at f34dd20 · planned | 18.0 |
| B15 | 7. Why this project? | Godot, GDScript, shaders, particles and game animation were new to me this semester, after around five years of software development. The verification is in this repo: pins before changes, a fixed failure, and twenty-six runs passing from a fresh clone. | ClaudeVerdictArtifact: "New this semester, verified here" + 6 line(s) | repo artifact | git tag -n1 (a5–a7); git log --oneline fe9a1f0, 5c0fb9a; TEST-REPORT.md line 700 at a7 | git tag -n1 · git log --oneline fe9a1f0, 5c0fb9a · TEST-REPORT.md line 700 at a7 | 16.0 |
| B16 | 7. Why this project? | I chose Jelly Hop because I want to turn the work I have built throughout the course into a finished, playable piece. | SAFE! at the dome | real footage | take1 (04ab7cb0…) in 21.75 s, out 24.80 s (3.05 s) + 5.8 s labelled hold | Played by me · tag a7 · godot --path · screen recording / take1 · 21.75–24.80 s · SAFE! at the dome / Held frame | 8.8 |
| BEND | closing card | Keeran Gowda. The repository is walker jellyhop keeran g. The submission will be tagged a8 after the final commit. | ClaudeVerdictArtifact: "walker-jellyhop-kiran-g" + 2 line(s) | constructed card | — | Kiran Gowda | 7.6 |

## Footage: verified in/out points (unchanged from draft 1)

Both takes: 1280×788 H.264, variable frame rate, time base 1/600, start 0. Verified on ffmpeg-extracted frames (1 fps contact sheets; 10 fps and 4 fps sheets at each boundary; a 10 fps luma scan for the pause overlay). Crop `1226:690:27:66` (rows 66–755, columns 27–1252, ≈16:9) removes the title bar (ends at row 64), the window edges and the rounded bottom corners (desktop pixels from about row 760 down; checked at 1.2, 4.0 and 7.1 s of take 1). Draft 1's `1272:714:4:66` left the corners visible.

| Beat | Take | In → out | Verified content |
|---|---|---|---|
| B01 | take1 | 1.20 → 7.10 s | play, hops and a fork strike (pause overlay starts 7.2 s) |
| B06 | take1 | 7.30 → 13.30 s | PAUSED, "Esc to resume", controls line (play resumes 13.4 s) |
| B03 | take1 | 13.50 → 19.00 s | hops under the forks |
| B16 | take1 | 21.75 → 24.80 s | "SAFE!" from 21.75 s; replay prompt from 22.75 s; cursor appears 24.9 s |
| — | take1 | 31.4 s → | second run: never used |
| — | take2 | 0.0 → 4.6 s | Terminal with local path: never used. Take 2 (title card 4.8–8.3 s) is no longer used in this cut |

Cutting note: re-time each clip to constant 30 fps without frame interpolation, then check its first and last frames against these points. No narration line mentions a frame rate.

## ClaudeTitleOutro and bookend_check (read 2026-11-28, toolkit 3a6d3979)

- `runtime/remotion/src/scenes/ClaudeTitleOutro.tsx` line 19: `const HANDLE = '@NikBearBrown';`, rendered at lines 97–105 under the comment "Handle — HARDCODED to @NikBearBrown per OUTRO-LOCK.md". The props schema (lines 26–36) has no `handle`, so `metadata.channel_title` cannot change what is drawn.
- Same file, lines 8–15: "for claude-liam / @NikBearBrown reels ONLY" and "Audio is Liam reading the title + \"At Nik Bear Brown\" (no jingle, OUTRO-LOCK.md §Voice)". It also always draws the Claude mascot (import line 5, drawn line 115).
- Therefore it is **not used**. My closing card is `BEND`, a plain `ClaudeVerdictArtifact`.
- `runtime/scripts/bookend_check.py`: `metadata.bookend_exempt` may skip `cold-open`, `bvdt`, `bhtf` (lines 20–25, declared here). The OUTRO check is never exempt (line 18): it requires a beat `BOUT` or a `ClaudeTitleOutro` (lines 206–213) whose `handle` prop equals `metadata.channel_title` (default `@NikBearBrown`, lines 62, 93). With no BOUT this sheet **fails** that check. It is read-only (reads `beat_sheet.json` only), and no `art` or runtime script calls it; only skill docs (show-tell, lecture, tldr, cc-explainer) name it.
- Note: even a BOUT with `handle: "@kirangowda3101"` would pass bookend_check while the rendered card still showed `@NikBearBrown`, because the component ignores the prop.

## Other A7 components with hard-coded instructor text

- `GodotDevWorkbench.tsx` line 73, `GodotDesignFigure.tsx` line 45 and `GodotDesignBoard.tsx` line 61 each draw a literal `@NikBearBrown` in the bottom-right corner. A7 used the first two for its code panels and figures. So "code panels as in A7" and "no instructor elements anywhere" conflict. This draft uses `ClaudeVerdictArtifact` for every card and repo artifact: it draws its `brandLabel` only when one is set (lines 70, 76) and none is set here.
- Trade-off: `ClaudeVerdictArtifact` numbers its lines 1, 2, 3 … by list position, and uses a sans font, not a code font. The numbers are not file line numbers; the source line numbers are in each card's title.

## godot-gamedev check (read-only, without clips or audio)

See the summary in the session report; recorded here as well:
- `./art godot-gamedev --check REEL --game GODOT` runs `skills/make/godot-gamedev/scripts/verify_gamedev.py` (read-only). It requires `REEL/gamedev-evidence.json` (inventory of every file under `--game` with SHA-256, components, excerpts). This folder has no such file, so the check fails at that step. Writing one was outside this task.
- Even with a ledger, it requires at least one excerpt (`No source excerpts`), and an excerpt must be shown by a `GodotDevWorkbench` beat's `props.code` (lines 54–68), which is the component that hard-codes `@NikBearBrown`. With no GodotDevWorkbench beat, the check cannot pass as written.
- Excerpt paths must be inside `--game` (the `godot/` folder), so TEST-REPORT.md, launch.sh, FRICTIONAL.md and git output can never be excerpts there; only files such as `godot/project.godot` can.

## Open questions and [UNVERIFIED] items

1. **Outro gate (open question):** bookend_check's OUTRO rule will fail (above). Not worked around.
2. **Panels (open question):** use `GodotDevWorkbench` for repo artifacts (as A7, passes the gamedev excerpt rule for `godot/` files, but shows `@NikBearBrown`), or keep `ClaudeVerdictArtifact` (no handle, but the gamedev check cannot pass)?
3. **[UNVERIFIED]** That `art run` / `art final` render `ClaudeVerdictArtifact` outside the BVDT position, and accept a sheet with no BOUT. A7 used it only as BVDT.
4. **[UNVERIFIED]** That metadata fields A7 set for the claude-liam brand (`brand`, `in_for_bear`, `folderLabel`, `greeting`), omitted here, are not required by `art run`.
5. **Tag a8:** does not exist at render time; it will be created after the final commit. BEND states it in the future tense ("Submission tag: a8 (to be created after the final commit)"); confirm with `git rev-parse a8` after tagging.
6. **[UNVERIFIED] Pronunciation:** "N E S", "World one-one", "GDScript", "Godot 4.7", "a7", "a8", "walker jellyhop kiran g" need a whisper check.
7. **Cursor:** take 1 shows the cursor from 24.9 s; B16 ends at 24.80 s. Other used ranges showed no cursor on the contact sheets; not checked frame by frame.
8. **Long card:** B14 (risk and response) runs about 16 s; it could be split if it reads slowly. B04 is now split into B04a and B04b.
9. **Verbatim rule (2026-11-28):** every line on a repo-artifact card (B07, B08, B09, B10, B14, B15) is exact text from its cited source, shortened only by cuts marked …; B14 line 3 is pitch/PROJECT-BRIEF.md line 29 at f34dd20; B10 line 4 is a cut of PROJECT-BRIEF.md line 19 at f34dd20.
10. **Beat ids:** the split beats are `B04A` and `B04B`, not `B04a`/`B04b`: `build_safety.validate_project` (brutalist.art `runtime/scripts/build_safety.py` line 180) refuses any id not matching `[A-Z][A-Z0-9_]*` (pilot: `[remotion] REFUSED: Unsafe or duplicate beat_id: 'B04a'`).

## Pilot build, 2026-11-28 (B01, B04A, BEND in `_pilot/` (film working folder, outside the repo))

- B01: cut from take 1 1.20–7.10 s → 177 frames + 65 labelled held frames = 8.067 s, 3840×2160, 30 fps CFR (`_pilot/media/B01.mp4` (film working folder, outside the repo)). Kokoro 7.36 s (estimate 8.4 s).
- B04A: `ClaudeVerdictArtifact` rendered, 10.100 s (`_pilot/media/B04A.mp4` (film working folder, outside the repo)). Kokoro 8.49 s (estimate 10.4 s). No handle on screen.
- BEND: `ClaudeVerdictArtifact` rendered, 6.900 s for a 6.867 s beat (`_pilot/media/BEND.mp4` (film working folder, outside the repo)). Kokoro 5.25 s (estimate 4.4 s). No handle on screen.
- `art final` on the pilot: GATE T PASS (advisory: B04A narration recites its card); compiled all three beats; then **REFUSED by GATE V**: `underfill` MAJOR on B04A (39–40% of the safe area) and BEND (34%), minimum 55%. B01 passed its label-contrast regions. No master was written.
- Must change before a full build: every `ClaudeVerdictArtifact` card fails underfill as drafted; B04A narration should discuss rather than recite its card; the footage crop keeps the window's rounded bottom corners. Run 2 below addresses all three.

## Pilot run 2, 2026-11-28 (run 1 kept in `_pilot_run1/` (film working folder, outside the repo))

- Settings: `lectureLayout: true` on B04A and BEND (pilot-only prop via `make_pilot_sheet.py --prop`); B04A narration reworded (same claims); footage crop `1226:690:27:66`. No waiver, no Remotion upgrade.
- Kokoro: B01 7.36 s, B04A 8.09 s, BEND 5.25 s. Beats: B01 8.067 s (177 + 65 held frames), B04A 9.700 s, BEND 6.867 s; master 24.633 s.
- GATE T: PASS (B01 SKIP "no video"; §8.10 B04A 0.50, BEND 0.57, no advisory). GATE V: 6 frames, 0 BLOCKER, 0 MAJOR; card fill 76.0% at 50% and 85% (measured with final_frame_check's own functions); B01 label regions pass.
- `art final` wrote `_pilot/exports/landscape/jellyhop-a8-pitch-pilot.mp4` (film working folder, outside the repo) (3840×2160, 30 fps, AAC 48 kHz stereo, 24.633 s), receipt `ready`, SHA-256 e5fbe1edfa3ef617a62d953d0436c7b02fc8df4aae13f813826d592be25036dc. Advisory SKIN LINT: B01 not a ClaudeComposerAsk cold open; BEND not a ClaudeTitleOutro.
- `lectureLayout` shows two lines per page and pages through the beat: cards with 3–6 lines (B02, B05, B08, B09, B10, B13–B15) will show 2–3 pages.
