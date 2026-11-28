# FACTCHECK — Jelly Hop: Fork From Above — Final Project Pitch (A8 film)

Status: drafted by Claude Code on 2026-11-28 for the full sheet (`beat_sheet.json`, 19 beats, SHA-256 `cf5716a9cb899a933536fcf9ff0157dcb09084a9ab0d5032173b6647f5a14054`). Not yet reviewed or signed by Kiran. Row 67 was resolved on 2026-11-28 by rewording B14's narration to match Godot's documentation. Row 83 (the a8 tag) is now a planned claim: BEND states the tag in the future tense, because a8 will be created only after the final commit; no row is unresolved.

Every narrated claim and every piece of on-screen text (card title, heading and lines; footage labels) has a row. Sources are in Kiran's repository `walker-jellyhop-kiran-g`, read with `git show REV:PATH` (read-only), unless stated otherwise.

- **Brief** = `pitch/PROJECT-BRIEF.md` at commit `f34dd20`. Line numbers: §1 line 7, §2 line 11, §3 line 15, §4 line 19, §5 lines 23 and 25, §6 line 29, §7 line 33. Every "will" or "planned" claim is checked against the brief only; none is marked as done.
- **FRICTIONAL** = `pitch/FRICTIONAL.md` at commit `dc70834` (capture entries, lines 14–20).
- **Take 1** = `~/Documents/jellyhop-a8-film-work/takes/Screen Recording 2026-11-28 at 12.08.21 AM.mov`, SHA-256 `04ab7cb0d966832ee8ed1177d967209dcd4ff095f1906d374d7a2f76de655541` (checked 2026-11-28). In/out times were verified on frames extracted with ffmpeg (see SHOTLIST.md, "Footage: verified in/out points").
- **Verbatim lines** on the repo-artifact cards (B07, B08, B09, B10, B14, B15) were checked by `tools/check_verbatim.py` (22 of 22 PASS on 2026-11-28).
- **Pronunciation respelling:** "Keeran" in the narration of B00 and BEND (also "keeran g" in BEND's spoken repository name) is a pronunciation respelling of Kiran's name, used in the spoken narration only, because Kokoro read "Kiran" as /kˈɜːɹən/ ("Curran"); "Keeran" reads /kˈɪɹən/. Every on-screen use (cards, titles, labels) keeps "Kiran Gowda" and "walker-jellyhop-kiran-g". Nothing in this build shows `narration_text` on screen (compile.py draws it only on placeholder slates, and no beat is a slate). The claims below are about the name, however it is spelled for the voice.
- **Kiran's listening check (2026-11-28):** Kiran listened to `mp3/beat-B05.mp3` and `mp3/beat-B15.mp3`. "reruns" is correct in B05, and B15 ends cleanly after "clone". The two whisper flags (B05 heard as "runs"; a stray "The" after "clone" in B15, from the `base.en` model) were misrecognitions. No re-voicing.
- Verdicts: PASS (checked against the source), EXEMPT (Kiran's own first-hand statement or reason, recorded in the brief; not checkable from the repo), UNVERIFIED (not verified; must be resolved before final).

| # | Beat | Claim (as spoken / shown) | Verdict | Source / derivation | Fix |
|---|---|---|---|---|---|
| 1 | B00 | Narration (spoken as "Keeran Gowda", a pronunciation respelling) and card line "Kiran Gowda" | PASS | README.md line 5 at a7 ("CSYE 7270, Assignment 2 · Kiran Gowda."); Brief line 3. The card shows "Kiran Gowda" | — |
| 2 | B00 | Narration and card title: this is Kiran's "final project pitch" | PASS | Brief line 3 ("CSYE 7270 A8"); Kiran's task text "CSYE 7270 Assignment 8 (final project pitch)", recorded verbatim in BUILD-PROMPT.md, Prompt 1 | — |
| 3 | B00 | Card heading and narration: "Jelly Hop: Fork From Above" | PASS | README.md line 1 at a7; Brief line 1 | — |
| 4 | B00 | Card line: "CSYE 7270" | PASS | README.md line 5 at a7; Brief line 3 | — |
| 5 | B01 | "In this recording, I played Jelly Hop" | PASS | FRICTIONAL line 16: both takes are Kiran playing the game, launched from the disposable a7 copy; take 1 SHA-256 matches FRICTIONAL line 20 | — |
| 6 | B01 | "a jelly cube hopped across dinner plates" | PASS | Take 1, 1.20–7.10 s: frames inspected at 4 fps on 2026-11-28 show the jelly hopping between plates; Brief line 7 | — |
| 7 | B01 | "dodging forks that stabbed down from above" | PASS | Take 1, 1.20–7.10 s: forks strike down onto plates while the jelly is on another plate (frames inspected) | — |
| 8 | B01 | Label "Played by me · tag a7 · godot --path · screen recording" | PASS | FRICTIONAL line 14 (`git archive a7 godot` → run-copy-a7) and line 16 (manual play, macOS screen recording, launched with `godot --path`) | — |
| 9 | B01 | Label "take1 · 1.20–7.10 s · hops and a fork strike" | PASS | Verified in/out on take 1 (pause overlay ends at 1.1 s and starts again at 7.2 s; luma scan and frames) | — |
| 10 | B01 | Label "Held frame" (on held frames only) | PASS | `tools/make_clips.py` adds it only to repeats of the clip's last frame (pilot: 65 held frames after 177 clip frames, `_pilot/media/clips.json` (film working folder, outside the repo)) | — |
| 11 | B02 | "I will make it a finished vertical slice" | PASS | Brief line 7 ("The artifact will be a finished vertical slice") — planned | — |
| 12 | B02 | "in Godot 4.7 with the GL Compatibility renderer"; card line "Godot 4.7, GL Compatibility renderer (godot/project.godot)" | PASS | `godot/project.godot` line 15 at a7 (`config/features=PackedStringArray("4.7", "GL Compatibility")`) and lines 32–33 (`gl_compatibility`); Brief line 7 | — |
| 13 | B02 | "title screen" / card "Title screen (planned)" | PASS | Brief line 7 — planned; no title screen exists at a7 (hud.gd lines 27–30 draw a title card over the intro pan) | — |
| 14 | B02 | "existing level" / card "Existing level (exists at tag a7)" | PASS | README.md line 50 at a7 (one level: six plates, five forks, sauce, dome); `godot/game/session.gd` at a7 builds it | — |
| 15 | B02 | "new second level" / card "Second level (planned)" | PASS | Brief line 7 — planned | — |
| 16 | B02 | "end screen" / card "End screen (planned)" | PASS | Brief line 7 — planned | — |
| 17 | B02 | "a rerunnable test report" / card "Test report a stranger can rerun (planned)" | PASS | Brief line 7 — planned | — |
| 18 | B02 | Card title "constructed · planned" | PASS | The card is a constructed text card; every planned line carries "(planned)" | — |
| 19 | B03 | "It will be for someone who wants a short, focused timing challenge" | PASS | Brief line 11 | — |
| 20 | B03 | "Here, each fork struck after a growing shadow warned" | PASS | Take 1, 13.50–19.00 s: the struck plate darkens before the tines land (zoomed frames 13.5–14.4 s); `godot/game/slice_tuning.gd` line 36 at a7 ("SAFE (raised) -> SHADOW (grows) -> STRIKE"); shadow drawn in `godot/features/fork/fork.gd` line 246 at a7 | — |
| 21 | B03 | Label "Played by me · tag a7 · godot --path · screen recording" | PASS | FRICTIONAL lines 14, 16 | — |
| 22 | B03 | Label "take1 · 13.50–19.00 s · hops under the forks" | PASS | Verified in/out on take 1 (play resumes at 13.4 s; frames inspected) | — |
| 23 | B03 | Label "Held frame" (on held frames only) | PASS | `tools/make_clips.py`, as row 10 | — |
| 24 | B04A | Super Mario Bros. on the NES, World 1-1, "which I played" | EXEMPT | Kiran's first-hand statement, Brief line 11. Named only: no Mario footage, screenshot, sprite or likeness anywhere in the film | — |
| 25 | B04A | World 1-1 brings in one new idea at a time / card "One new thing at a time" | EXEMPT | Kiran's first-hand reading of World 1-1, Brief line 11 ("introduces one new thing at a time"); not checked against an outside source | — |
| 26 | B04A | Each new idea is a different kind / card "each one different"; heading "variety, one at a time" | EXEMPT | Kiran's reading, Brief line 11 ("what it introduces is variety"); not checked against an outside source | — |
| 27 | B04A | Card title "constructed · named only, no game art" | PASS | Card stills `_stills/cards_r2/B04A_p1.png` (film working folder, outside the repo): text only; the film's only image sources are take 1 and text cards | — |
| 28 | B04B | "Jelly Hop will apply that idea to one threat the jelly can only dodge, never defeat"; card "One threat, the fork: dodge only, never defeat" | PASS | Brief line 11 — planned design. Note: the a7 level also has spilled sauce as a hazard (README.md line 50 at a7); the brief's "one threat" is the planned design | — |
| 29 | B04B | "the second level will introduce one fork rhythm at a time, then combine them"; card "Level 2: one fork rhythm at a time, then combined (planned)"; heading "rhythms (planned)" | PASS | Brief line 11 — planned | — |
| 30 | B04B | Card title "constructed · planned" | PASS | Constructed card; planned items labelled | — |
| 31 | B05 | "Target role: gameplay programmer" (narration and card) | PASS | Brief line 15 | — |
| 32 | B05 | "Reader: a lead engineer" (narration and card) | PASS | Brief line 15 | — |
| 33 | B05 | Reader "will open the web build and be playing" / card "(planned)" | PASS | Brief line 15 — planned; no web build exists yet | — |
| 34 | B05 | Reader will "find one command in the test report that reruns the suite" / card "(planned)" | PASS | Brief line 15 — planned | — |
| 35 | B05 | Card title "constructed · planned"; heading "The first sixty seconds" | PASS | Constructed card; Brief §3 heading (line 13) | — |
| 36 | B06 | "At tag a7, the controls appeared only on the pause screen" | PASS | `godot/ui/hud.gd` at a7: `CONTROLS` (line 7) is drawn only in the PAUSED state (lines 31–34); take 1, 7.30–13.30 s shows it; Brief line 15 | — |
| 37 | B06 | "A title screen showing them will be built" | PASS | Brief line 15 — planned | — |
| 38 | B06 | Label "Played by me · tag a7 · godot --path · screen recording" | PASS | FRICTIONAL lines 14, 16 | — |
| 39 | B06 | Label "take1 · 7.30–13.30 s · pause screen with the controls line" | PASS | Verified in/out on take 1 (pause overlay 7.2–13.3 s; frames show PAUSED, "Esc to resume", the controls line) | — |
| 40 | B06 | Label "Held frame" (on held frames only) | PASS | `tools/make_clips.py`, as row 10 | — |
| 41 | B07 | "No one other than me has played it yet" | PASS | TEST-REPORT.md line 7 at a7 ("Kiran only. There are no other playtesters."), unchanged at HEAD on 2026-11-28 | — |
| 42 | B07 | "whether a new player can start within sixty seconds is untested" | PASS | Brief line 15 | — |
| 43 | B07 | Card line "- **Playtester:** Kiran only. There are no other playtesters."; title "TEST-REPORT.md line 7 at a7" | PASS | Verbatim, `git show a7:TEST-REPORT.md` line 7 (check_verbatim.py) | — |
| 44 | B08 | "Shaders, particles and animation each had their own change brief" | PASS | `CHANGE-BRIEF.md` line 1 at a5, a6 and a7 (three different assignment titles) | — |
| 45 | B08 | "... and headless tests" | PASS | `git ls-tree` at a5: `test_fork_warning.gd`, `test_materials.gd`; at a6: `test_land_puff_*`, `test_dome_glints_*`; at a7: `test_a7_*`. All run through `scripts/run-test.sh`, which calls `godot --headless` (line 11 at a7) | — |
| 46 | B08 | "The fork warning test drove the real game loop" | PASS | TEST-REPORT.md line 340 at a7 ("A5.3 Driver: fork warning, through the real game loop") | — |
| 47 | B08 | "passed twenty-nine of twenty-nine checks"; card "FORK WARNING TESTS: 29 checks / 0 failures" | PASS | `logs/test_fork_warning_60fps.log` line 33 at a7 (also the 30 and 144 fps logs, line 33); TEST-REPORT.md line 342 | — |
| 48 | B08 | Card lines 1–3 (`# CHANGE-BRIEF — …` titles) and title "CHANGE-BRIEF.md line 1 at a5, a6, a7 · logs/test_fork_warning_60fps.log line 33 at a7" | PASS | Verbatim (check_verbatim.py) | — |
| 49 | B09 | "I directed an AI agent with scoped tools" | PASS | `sessions/a7/launch.sh` at fc175e1, lines 34–44: `--tools`, `--allowedTools`, `--disallowedTools` per session; SOURCES.md at a7 ("Kiran's launcher for the Claude Code sessions (`fc175e1`)") | — |
| 50 | B09 | "my launcher limited each session's tools and edit paths" | PASS | `launch.sh` lines 34 (read-only tools by default), 36 (Edit allowed only on named paths), 44 (flags passed to `claude`) at fc175e1 | — |
| 51 | B09 | "the test report recorded where I disagreed with Claude" | PASS | TEST-REPORT.md lines 842–844 at a7 | — |
| 52 | B09 | Card lines (launch.sh 34, 36 cut, 44 cut; TEST-REPORT 842) and title | PASS | Verbatim (check_verbatim.py) | — |
| 53 | B10 | "For profiling, I recorded a headless CPU cost run" | PASS | TEST-REPORT.md lines 560 ("Price — headless CPU") and 564 ("My run." … display server `headless`) at a7 | — |
| 54 | B10 | "GPU readings were zero" | PASS | TEST-REPORT.md line 599 at a7 ("every GPU reading was `0.0 ms`"); line 601 reports the same for the Forward+ proxy | — |
| 55 | B10 | "I will measure the web build's frame time on a named machine and browser" (card line 4) | PASS | Brief line 19 — planned; card title carries "planned" | — |
| 56 | B10 | Card lines 1–4 and title | PASS | Verbatim (check_verbatim.py) | — |
| 57 | B11 | "A reviewer could fairly conclude that I specify behaviour before building and test it through the real game loop" (card line 1) | PASS | Brief line 19 | — |
| 58 | B11 | "... but nothing about other players" / card "Nothing yet about other players' experience" | PASS | Brief line 19; TEST-REPORT.md line 7 at a7 | — |
| 59 | B11 | Card title "constructed"; heading "What a reviewer can conclude" | PASS | Constructed card | — |
| 60 | B12 | Out of scope: more than two levels (exactly two), a save system, any controls other than the keyboard (narration and card) | PASS | Brief line 23 | — |
| 61 | B12 | Card title "constructed"; heading "Out of scope" | PASS | Constructed card | — |
| 62 | B13 | "I will make a bare web export of this level run, before new level work" / card line 1 | PASS | Brief line 25 — planned | — |
| 63 | B13 | "It will count if it plays in a browser from start to the dome, and I will record browser and machine" / card line 2 ("dessert dome") | PASS | Brief line 25 — planned | — |
| 64 | B13 | Card title "constructed · planned"; heading "First thing to make run" | PASS | Constructed card | — |
| 65 | B14 | "No export presets exist" | PASS | No `export_presets.cfg` in `git ls-tree -r` at a7 or dc70834; Brief line 29 | — |
| 66 | B14 | "web export is unverified" | PASS | Brief line 29; no web export in the repository | — |
| 67 | B14 | Narration (reworded 2026-11-28): "some browsers may block audio until the player clicks or presses a key" | PASS | Godot documentation, "Exporting for the Web", https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html (page header "Godot Engine 4.7 documentation"; read 2026-11-28), section Limitations › Audio: "Some browsers restrict autoplay for audio on websites."; its workaround asks the player "to click, tap or press a key/button to enable audio". The narration is no stronger than the page ("some", "may"); not tested in this project | — |
| 68 | B14 | "effects may perform differently" | PASS | Brief line 29 — a hedged risk ("may"), not a result | — |
| 69 | B14 | "I will export this level first, log what breaks here, and fall back to macOS if web fails" | PASS | Brief line 29 — planned; "here" is FRICTIONAL.md, shown on screen | — |
| 70 | B14 | Card lines (FRICTIONAL lines 1, 12; Brief line 29) and title | PASS | Verbatim (check_verbatim.py). Line 3 is a quotation of the brief, kept unchanged as Kiran decided; its wording ("browsers block audio until the player interacts") is stronger than the Godot page in row 67 ("Some browsers restrict autoplay"), which the narration follows | — |
| 71 | B15 | "Godot, GDScript, shaders, particles and game animation were new to me this semester" | EXEMPT | Kiran's own statement, Brief line 33 (confirmed by Kiran on 2026-11-27); tags a5, a6, a7 show the work | — |
| 72 | B15 | "after around five years of software development" | EXEMPT | Kiran's own statement, Brief line 33 | — |
| 73 | B15 | "behaviour pins before changes" | PASS | `git log --oneline -1 fe9a1f0`: "A7 behaviour pins, before any clip or wiring" | — |
| 74 | B15 | "a fixed failure" | PASS | `git log --oneline -1 5c0fb9a`: "State test 132/0 at 30/60/144 (was 132/5)" | — |
| 75 | B15 | "twenty-six runs passing from a fresh clone" | PASS | TEST-REPORT.md line 700 at a7 ("Fresh-clone verification of `41297a2` … passed … all 26 counted runs") | — |
| 76 | B15 | Card lines (`git tag -n1` for a5–a7; fe9a1f0, 5c0fb9a log lines; TEST-REPORT 700) and title | PASS | Verbatim (check_verbatim.py) | — |
| 77 | B16 | "I chose Jelly Hop because I want to turn the work I have built throughout the course into a finished, playable piece" | EXEMPT | Kiran's reason in Kiran's words, Brief line 33 | — |
| 78 | B16 | Label "Played by me · tag a7 · godot --path · screen recording" | PASS | FRICTIONAL lines 14, 16 | — |
| 79 | B16 | Label "take1 · 21.75–24.80 s · SAFE! at the dome" | PASS | Verified on take 1: "SAFE!" first at 21.75 s, replay prompt from 22.75 s, mouse cursor appears at 24.9 s (cut before it) | — |
| 80 | B16 | Label "Held frame" (on held frames only) | PASS | `tools/make_clips.py`, as row 10 | — |
| 81 | BEND | Narration (spoken as "Keeran Gowda", a pronunciation respelling) and card title "Kiran Gowda" | PASS | README.md line 5 at a7. The card shows "Kiran Gowda"; the spoken repository name "walker jellyhop keeran g" is the same respelling of `walker-jellyhop-kiran-g` (row 82) | — |
| 82 | BEND | Repository "walker-jellyhop-kiran-g" at "github.com/kirangowda3101/walker-jellyhop-kiran-g" | PASS | `git remote -v` (origin `https://github.com/kirangowda3101/walker-jellyhop-kiran-g.git`); TEST-REPORT.md line 16 at a7 | — |
| 83 | BEND | Narration "The submission will be tagged a8 after the final commit"; card line "Submission tag: a8 (to be created after the final commit)" — a stated intention, not a claim that the tag exists | PASS | Planned claim, handled like the other "will" claims: the A8 assignment requires the submitted commit to be tagged a8 (requirement as stated by Kiran in the 2026-11-28 full-build request; the A8 handout itself was not read by Claude Code). The tag did not exist at render time (`git tag` lists a3, a5, a6, a7 on 2026-11-28) | After tagging, confirm with `git rev-parse a8` |
| 84 | B01 | Label (every frame, held frames included): "In-game art: SDXL-generated" | PASS | SOURCES.md line 13 at a7 (Generative models: SDXL Base 1.0 used for CHAR-REF, the 12 gameplay poses and the six environment assets); ASSET-LOG.md at a7 lines 5–7 (character shared setup, "Model: SDXL Base (v1.0)"), line 87 (Batch 1 poses) and lines 123–125 (Batch 2 environment art, SDXL Base v1.0). Generated art visible in this clip: take 1, 1.20–7.10 s: the jelly, plates, sauce, forks, room wall and table cloth. The shader tint, fork shadows, particles and HUD text in the same frames are code, not SDXL output; the notice refers to the image assets | — |
| 85 | B03 | Label (every frame, held frames included): "In-game art: SDXL-generated" | PASS | SOURCES.md line 13 at a7 (Generative models: SDXL Base 1.0 used for CHAR-REF, the 12 gameplay poses and the six environment assets); ASSET-LOG.md at a7 lines 5–7 (character shared setup, "Model: SDXL Base (v1.0)"), line 87 (Batch 1 poses) and lines 123–125 (Batch 2 environment art, SDXL Base v1.0). Generated art visible in this clip: take 1, 13.50–19.00 s: the jelly, plates, sauce, forks, room wall and table cloth. The shader tint, fork shadows, particles and HUD text in the same frames are code, not SDXL output; the notice refers to the image assets | — |
| 86 | B06 | Label (every frame, held frames included): "In-game art: SDXL-generated" | PASS | SOURCES.md line 13 at a7 (Generative models: SDXL Base 1.0 used for CHAR-REF, the 12 gameplay poses and the six environment assets); ASSET-LOG.md at a7 lines 5–7 (character shared setup, "Model: SDXL Base (v1.0)"), line 87 (Batch 1 poses) and lines 123–125 (Batch 2 environment art, SDXL Base v1.0). Generated art visible in this clip: take 1, 7.30–13.30 s: the dimmed game scene (jelly, plates, forks, room, table) under the pause screen. The shader tint, fork shadows, particles and HUD text in the same frames are code, not SDXL output; the notice refers to the image assets | — |
| 87 | B16 | Label (every frame, held frames included): "In-game art: SDXL-generated" | PASS | SOURCES.md line 13 at a7 (Generative models: SDXL Base 1.0 used for CHAR-REF, the 12 gameplay poses and the six environment assets); ASSET-LOG.md at a7 lines 5–7 (character shared setup, "Model: SDXL Base (v1.0)"), line 87 (Batch 1 poses) and lines 123–125 (Batch 2 environment art, SDXL Base v1.0). Generated art visible in this clip: take 1, 21.75–24.80 s: the jelly (CELEBRATE pose), dome, plates, forks, room wall and table cloth. The shader tint, fork shadows, particles and HUD text in the same frames are code, not SDXL output; the notice refers to the image assets | — |
