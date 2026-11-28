# BUILD-PROMPT — Jelly Hop: Fork From Above, A8 pitch film

Written by Claude Code from this session's record. Everything below that says "run" was actually run on Kiran's Mac on 2026-11-27/28. Sections 2–3 record the pilot; section 6 records the full build and the final export, in the order run; section 5 lists what was outstanding at the pilot stage and what happened to each item. Toolkit: `~/Documents/brutalist.art` at `3a6d3979`, Remotion 4.0.535 (not upgraded; the toolkit warns 4.0.547 is latest). Game source shown: tag `a7` (`57ce3c1`). Takes: Kiran's two screen recordings in `~/Documents/jellyhop-a8-film-work/takes/` (only read, never changed).

## 1. Tools in `film/tools/`

| Tool | What it does | Run from |
|---|---|---|
| `make_a8_sheet_v2.py` | Generates `film/beat_sheet.json` and `film/SHOTLIST.md` (19 beats) from the narration, cards, footage in/out times and notes written in the script; overwrites both files. | `film/` (writes by absolute path, so any folder works) |
| `check_verbatim.py` | Read-only: checks every line on the repo-artifact cards (B07, B08, B09, B10, B14, B15) against `git show REV:PATH` or `git tag -n1` / `git log --oneline -1 REV` output in Kiran's repo; exact, or cut only at "…". Exit 1 on any failure. | `film/` |
| `make_pilot_sheet.py` | Copies named beats from `film/beat_sheet.json` into a pilot reel `film/_pilot/beat_sheet.json`; `--prop BID:key=JSON` sets one Remotion prop on a pilot beat only. | `film/` |
| `make_clips.py` | Cuts footage beats from the takes (hash checked first): ffmpeg crop, Lanczos scale to 3840×2160, fps filter to constant 30 fps (repeats/drops whole frames, no interpolation), burned-in labels with Pillow, labelled held frame if the narration needs it; writes `REEL/media/<BID>.mp4` and `REEL/media/clips.json`. Args: `REEL BID…` | `film/` |
| `make_master.py` | After Kokoro and clips: sets each beat's duration (cards: 0.4 s lead + voice + 1.2 s tail, rounded up to a frame; footage: the clip's frames) and props `durationSeconds`, builds `REEL/audio/master.wav`. Arg: `REEL` | `film/` |
| `render_card_stills.py` | Renders one 960×540 still per page of every `ClaudeVerdictArtifact` card (lectureLayout pages of two lines) with `npx remotion still` in `brutalist.art/runtime/remotion`; writes `OUT_DIR/*.png` and `pages.json`. Arg: `[OUT_DIR]` (default `_stills/cards`) | `film/` |

## 2. Commands that built pilot run 2 (in order, as run)

Pilot beats: B01 (footage), B04A and BEND (cards). Built 2026-11-28 from the main sheet as it was then; the main sheet's B04A card lines have changed since (see TODO), so re-running step 2 today would give a different B04A.

PATH setup used for every Python step: `export PATH=/opt/anaconda3/bin:$PATH`.

From `~/Documents/jellyhop-a8-film-work/film`:
```sh
mv _pilot _pilot_run1          # run 1 kept for comparison (run as: [ ! -e _pilot_run1 ] && mv _pilot _pilot_run1)
python3 tools/make_pilot_sheet.py B01 B04A BEND --prop B04A:lectureLayout=true --prop BEND:lectureLayout=true
cp _pilot_run1/FACTCHECK.md _pilot_run1/PROMPTS.md _pilot/
```
Then an inline Python step (not a saved tool), from the same folder: replaced FACTCHECK row 4 with B04A's new narration and rebuilt `_pilot/SHOTLIST.md` from the B01, B04A and BEND rows of `film/SHOTLIST.md`.

From `~/Documents/brutalist.art` (run as one `set -eo pipefail` chain with the next block):
```sh
python3 runtime/scripts/generate_audio_kokoro.py ~/Documents/jellyhop-a8-film-work/film/_pilot
```
From `~/Documents/jellyhop-a8-film-work/film`:
```sh
python3 tools/make_clips.py _pilot B01
python3 tools/make_master.py _pilot
```
From `~/Documents/brutalist.art`:
```sh
python3 runtime/scripts/remotion_scenes.py ~/Documents/jellyhop-a8-film-work/film/_pilot --only B04A
python3 runtime/scripts/remotion_scenes.py ~/Documents/jellyhop-a8-film-work/film/_pilot --only BEND
R=~/Documents/jellyhop-a8-film-work/film/_pilot
./art final "$R" --height 2160 --fps 30 --out "$R/exports/landscape" --audio "$R/audio/master.wav" > "$R/_art-final-pilot-run2.log" 2>&1
```
Result: GATE T PASS; GATE V 6 frames, 0 BLOCKER, 0 MAJOR (card fill 76.0%); export `_pilot/exports/landscape/jellyhop-a8-pitch-pilot.mp4`, 24.633 s, receipt `ready`, SHA-256 `e5fbe1edfa3ef617a62d953d0436c7b02fc8df4aae13f813826d592be25036dc`. Kokoro: B01 7.36 s, B04A 8.09 s, BEND 5.25 s.

Side effects outside `film/` from the toolkit's own scripts (both git-ignored in brutalist.art): `runtime/remotion/_bench/consumers.json`, `runtime/remotion/.latest-remotion`.

## 3. Settings that worked

- Cards: `ClaudeVerdictArtifact` with `"lectureLayout": true` on all 15 card beats; `brandLabel` unset (the component then draws no handle). Without lectureLayout, run 1 failed GATE V underfill (34–40%). No waiver used.
- Footage: crop `1226:690:27:66` (rows 66–755, columns 27–1252; excludes the title bar, window edges and rounded bottom corners), scaled to 3840×2160 with Lanczos, constant 30 fps by the fps filter, no interpolation. Label on every frame: "Played by me · tag a7 · godot --path · screen recording".
- Narration: local Kokoro `am_onyx`, Kiran's first-person script; no instructor persona, greeting, Your Turn or instructor outro.
- Final: `./art final REEL --height 2160 --fps 30 --out REEL/exports/landscape --audio REEL/audio/master.wav`.
- Beat ids: uppercase only (`B04A`, not `B04a`); the toolkit refuses lowercase (`build_safety.py` line 180).
- Gate F needs non-empty `FACTCHECK.md`, `SHOTLIST.md` and `PROMPTS.md` in the reel folder.

## 4. Kiran's prompts in this session, in order, verbatim

### Prompt 1
```
Task: draft pitch/PROJECT-BRIEF.md for CSYE 7270 Assignment 8 (final project pitch). Read the repo to verify facts. Create ONLY that one file. Do not edit any other file, do not run git commit, do not export the game.

The brief is one page answering seven questions in plain sentences, ending with two lists: "Exists today" (each item with the tag or commit where it can be seen) and "Will exist".

HONESTY RULES (strict):
- Past tense only for things that exist in this repo and can be shown. Everything else uses "will".
- No invented players, playtest quotes, metrics, fps numbers or results.
- If you cannot verify a claim from the repo, write it with the marker [UNVERIFIED: reason] instead of guessing. I will check those by hand.
- Do not describe what a test checks unless you have read the test or its report.

DECISIONS ALREADY MADE (use these, do not change them):
1. Project: Jelly Hop (this repo) taken to a finished vertical slice: title screen, the existing level, one new second level, end screen, plus a test report a stranger can rerun.
2. Comparable game I actually played: the original Super Mario Bros. on NES (World 1-1). Difference: World 1-1 teaches by introducing one new thing at a time, but what it introduces is variety (Goombas you can stomp, blocks, pipes, pits, power-ups). Jelly Hop applies the one-at-a-time idea to a single threat: forks that stab down from above after a visible warning, which the jelly can only dodge, never defeat. The second level will introduce one fork rhythm at a time, then combine them.
3. Target role: gameplay programmer. Reader: lead engineer. The pitch is about how I build and verify gameplay behaviour; shaders (a5), particles (a6) and animation (a7) are supporting evidence.
4. Stack: Godot 4.7, GL Compatibility renderer (already set in godot/project.godot). Export target: web, with macOS desktop as fallback. No export presets were found in the current checkout.
5. First thing to make run: a bare web export of the existing level, before any new level work. How someone would know it ran: the export loads in a browser and the level can be played from start to the dessert dome. Record the browser and machine when it is tested.
6. Concrete risk: No export presets were found in the current checkout, and web export behavior is unverified. A web export may behave differently from the editor (for example, browsers block audio until the player interacts, and effects may perform differently). Response: export the existing level first, log what breaks in FRICTIONAL.md, fall back to macOS desktop if web cannot be made to work.
7. Why this project: Do not state how many years of experience I have, and do not state which skills are new to me versus already known. Instead, cite the repo evidence for each skill (for example tags a5, a6, a7, TEST-REPORT.md, the a7 fresh-clone verification script), and mark every personal detail about my background or which skills are new as [UNVERIFIED: needs my confirmation].

THINGS TO CHECK IN THE REPO AND REPORT BACK:
- Does a title screen or end screen exist today, or are both "will"?
- What are the player controls, and could a new player start playing within sixty seconds without reading anything? If you can't tell, mark it [UNVERIFIED].
- What do the fork-warning evidence runs at 0/30/60/144 fps actually check? Only describe them if you read the test or report.
- Propose "out of scope" items (for example: no save system, no enemies other than forks, two levels only) and mark them PROPOSED so I can confirm.

When done, print: the file path, the word count, and a list of every [UNVERIFIED] and PROPOSED item.
```

### Prompt 2
```
Revise pitch/PROJECT-BRIEF.md. Edit only that file; no commits, no other edits.

1. Restructure it under the A8 handout's seven questions, using these exact headings:
   1. What is it? (one sentence, then the artifact and its form)
   2. Why would anyone care? (what it gives the player, what makes it different, the named comparable game and what Jelly Hop does that it does not)
   3. Who opens it, and what do they do in the first sixty seconds? (target role, reader, first sixty seconds)
   4. What does it prove about me? (course skills, planned evidence, what a reviewer could fairly conclude)
   5. What is in, what is out, what comes first? (out-of-scope items, the first piece to make run, how someone would know it ran)
   6. What could sink it? (the concrete risk and my response)
   7. Why this project? (new learning versus existing skill, each backed by evidence)

2. Keep BOTH closing lists, "Exists today" and "Will exist". They are required. Make each item one short line; every "Exists today" item keeps its tag or commit.

3. Trim the whole file to roughly one printed page (about 550 to 650 words). Cut repetition and detail, not required content.

4. Keep every [UNVERIFIED] marker and every PROPOSED marker exactly as they are. In section 3, state plainly that today the controls only appear on the pause screen, and that a title screen showing the controls "will" be built.

5. Keep using annotated tag targets for hashes (a5 -> 339507d, a7 -> 57ce3c1).

When done, print the new word count and the list of [UNVERIFIED] and PROPOSED items.
```

### Prompt 3
```
Revise pitch/PROJECT-BRIEF.md. Edit only that file; no commits, no other edits. Keep the seven-question headings, both closing lists ("Exists today" with tags/commits, "Will exist"), and the one-page length (about 550 to 700 words). Same honesty rules as before: past tense only for what exists and can be shown; "will" for everything else; no invented results.

1. Section 1: name the stack in the artifact description: Godot 4.7, GL Compatibility renderer, playable in a browser (web export), with macOS desktop as fallback.

2. Section 2: name the target player as "someone who wants a short, focused timing challenge". Keep the Super Mario Bros. (NES) World 1-1 comparison as written.

3. Section 3: describe the first sixty seconds from the reader's side (a lead engineer), all in "will": they will open the web build and be playing, then open TEST-REPORT.md and find one command that reruns the suite. Replace the [UNVERIFIED] marker with a plain statement: no one other than me has played it yet (cite TEST-REPORT.md line 7), so whether a new player can start within sixty seconds is untested; today the controls appear only on the pause screen, and a title screen showing them will be built.

4. Section 4:
   - Add "directing an agent with scoped tools" as a course skill. Cite repo evidence only if you can verify it: committed session transcripts under sessions/, CLAUDE.md, and the point in TEST-REPORT.md where I disagreed with Claude. Give commits or file paths.
   - Profiling: check whether any profiling or cost measurement is committed (TEST-REPORT.md, logs/). If yes, cite it. If not, state it as planned: I will measure the web build's frame time on a named machine and browser.
   - The phrase "each with a written brief and headless tests": verify it for a5, a6 and a7 and cite the files. If you cannot verify it for all three, reword it to only what you can show.

5. Section 5: replace all eight PROPOSED items with exactly these three confirmed exclusions: exactly two levels; no save system; keyboard controls only. Remove the word PROPOSED everywhere.

6. Section 7: replace the [UNVERIFIED] marker with these confirmed facts:
   - New to me this semester: Godot, GDScript, shaders, particles and game animation (evidence: tags a5, a6, a7).
   - Before this course I had around five years of software development experience.
   - Do NOT claim prior testing experience. Present the verification work as shown in this repo only, with the existing evidence (pins fe9a1f0; fix 74fe4b5, 5c0fb9a; fork warning 29/0 in TEST-REPORT.md §A5.3; script 6fcf833 with 26 runs on 41297a2).
   - Reason, in my words: I chose Jelly Hop because I want to turn the work I have built throughout the course into a finished, playable piece.

7. Update "Exists today" / "Will exist" if any of the above changes them (for example, add profiling to "Will exist" if it is planned).

When done, print the word count and list anything you could not verify and how you worded it instead.
```

### Prompt 4
```
Read-only research task. Do not create, edit or commit any file.

Read:
1. pitch/PROJECT-BRIEF.md (the approved brief).
2. youtube/claude-liam-jelly-hop-a7/ in this repo: how the A7 film was built (beat sheet, build prompt, capture driver, QC/gate reports).
3. In ~/Documents/brutalist.art: skills/make/show-tell/SKILL.md and the godot walkthrough skill under skills/make/ (the folder name may be spelled godot-walkthrough or similar; find it).

Then report:
A. How the A7 film was built: the actual commands and folder layout used, so we can reuse the same pipeline.
B. What the show-tell skill expects in beat_sheet.json (fields, beat format, any length or text rules).
C. How the godot walkthrough skill captures real rendered gameplay (including any "walker" modifier), and how a capture records which revision it came from.
D. Which quality gates / reports the toolkit produces, and which ones must pass before submitting.
E. A proposed beat list for a 2 to 4 minute pitch film that answers the brief's seven questions in order. For each beat give: beat id, the one idea, the visual, and whether the visual is (a) real captured play from tag a7, (b) a drawn show-tell card labelled "constructed" on screen, or (c) a real repo artifact shown on screen (file, test report, commit). Rules: no Super Mario Bros. footage, screenshots or sprites (name it only); anything planned must be labelled as planned on screen; narration speaks as me, not as the instructor.

Keep the report concise. Mark anything you could not confirm from the files as [UNVERIFIED].
```

### Prompt 5
```
Task: draft the A8 pitch film's beat sheet and shot list. Write ONLY these two new files:
  ~/Documents/jellyhop-a8-film-work/film/SHOTLIST.md
  ~/Documents/jellyhop-a8-film-work/film/beat_sheet.json
Do not edit any file in this repo, do not render, do not generate audio, do not commit.

Sources: pitch/PROJECT-BRIEF.md (approved; every narration claim must match it), pitch/FRICTIONAL.md, your earlier beat list (P01-P22), and the A7 film records in youtube/claude-liam-jelly-hop-a7/ for beat-sheet format.

CHANGES FROM YOUR BEAT LIST:
1. Narration speaks as me, Kiran Gowda, in the first person, using the Kokoro am_onyx voice. Remove every instructor element: no "Liam, in for Bear", no Liam greeting, no Your Turn beat, no "At Nik Bear Brown" outro, no @NikBearBrown, no walker ClaudeComposerAsk opener. Replace them with my own opening title beat (film title + my name) and a closing card (my name, repo, tag a8). If a toolkit gate (e.g. bookend_check) requires the instructor bookends, do not add them: flag it as an open question in SHOTLIST.md.
2. Footage beats use my two takes (in ~/Documents/jellyhop-a8-film-work/takes/):
   - Take 1 "Screen Recording 2026-11-28 at 12.08.21 AM.mov" (SHA-256 04ab7cb0...): approx. pause screen 0-1 s and 8-13 s; fork strikes and dodges approx. 1-2 s and 14-21 s; dome arrival approx. 21-23 s; "SAFE!" approx. 23-31 s. After about 31 s a second run starts: do not use it.
   - Take 2 "Screen Recording 2026-11-28 at 12.14.38 AM.mov" (SHA-256 ed10dd88...): title card "JELLY HOP / Fork From Above" approx. 5-8 s. The first ~5 s show my Terminal and local path: never use them.
   These timestamps are approximate. Verify each in/out point by extracting frames with ffmpeg before writing it down, and record the verified in/out times.
   Every footage clip: crop out the macOS window title bar, and burn in the label "Played by me · tag a7 (57ce3c1) · launched with godot --path · screen recording". Footage says nothing about frame rate; narration must not imply any fps.
3. Anything planned is labelled "planned" on screen. Super Mario Bros. is named only: no footage, screenshots, sprites or likeness.
4. P19: cite pitch/FRICTIONAL.md as a file in the repo (not "untracked").

FORMAT: drawn beats follow the show-tell format; footage beats use the VIDEO beat format the A7 film used. If you cannot confirm the toolkit accepts both in one sheet, mark it [UNVERIFIED] in SHOTLIST.md. Narration: plain sentences, past tense only for what exists, "will" for everything else; estimated_duration_s = words / 2.5. Target total 2 to 4 minutes.

SHOTLIST.md: one row per beat with beat id, which of the seven questions it answers, narration, visual, type (real footage / constructed card / repo artifact), source file and in/out times, and on-screen label.

When done, print: total estimated duration, beat count, verified in/out times for every footage beat, and every [UNVERIFIED] item or open question.
```

### Prompt 6
```
Revise the A8 film draft. You may overwrite ONLY these two files (your own drafts):
  ~/Documents/jellyhop-a8-film-work/film/SHOTLIST.md
  ~/Documents/jellyhop-a8-film-work/film/beat_sheet.json
No other edits, no rendering, no audio generation, no commits.

DECISIONS:
1. Base the sheet on the working A7 pipeline: use the godot-gamedev sheet format that youtube/claude-liam-jelly-hop-a7/beat_sheet.json used (metadata.skill and beat formats), not show-tell. Footage beats and repo-artifact code panels as in A7. Drawn beats become simple cards using a Remotion component A7 or the godot-gamedev skill already supports. No new Manim scenes.
2. Cut to 18-20 beats with a total estimated duration of about 195 s (words / 2.5, plus any held frames). Keep all seven brief questions covered, in order, with every narration claim matching pitch/PROJECT-BRIEF.md. Keep "planned" labels on every planned visual and keep Super Mario Bros. named only, never shown.
3. Closing card: read runtime/remotion/src/scenes/ClaudeTitleOutro.tsx and runtime/scripts/bookend_check.py in ~/Documents/brutalist.art. If ClaudeTitleOutro takes its handle and narration from metadata and hard-codes no instructor name, persona, voice line or credit, make my closing card the BOUT beat using it, with metadata.channel_title set to "@kirangowda3101" and narration in my own words. If it hard-codes any instructor reference (text, audio, image or "At Nik Bear Brown"), do NOT use it: report exactly what is hard-coded and where, and keep my own closing card as a plain card.
4. Footage label on every footage clip: "Played by me · tag a7 · godot --path · screen recording". Keep the verified in/out times and crop 1272:714:4:66 from your last draft.
5. B22 (FRICTIONAL beat): show pitch/FRICTIONAL.md as committed at dc70834, which now includes the 2026-11-28 capture entries.
6. Narration speaks as me in the first person; no instructor elements anywhere, as before.

Then, read-only: check whatever the godot-gamedev skill validates about a beat sheet that you can check WITHOUT cut clips or audio, and report what would pass or fail.

When done, print: total estimated duration, beat count, the beat list (id, question, one idea, visual type), what you found in ClaudeTitleOutro.tsx and bookend_check.py, and every [UNVERIFIED] item or open question.
```

### Prompt 7
```
Two tasks. Work only inside ~/Documents/jellyhop-a8-film-work/film/ (and Brutalist's normal build outputs for that reel). No edits to this repo or to ~/Documents/brutalist.art source files, no commits, no full render.

TASK 1: In SHOTLIST.md and beat_sheet.json, split B04 (about 22 s) into two cards with the same narration divided between them: B04a "Super Mario Bros. World 1-1: one new thing at a time, but variety" and B04b "Jelly Hop: one threat, dodge only; rhythms (planned)". Keep Mario named only. Update the totals.

TASK 2: A pilot build of three beats only, following the A7 build steps (youtube/claude-liam-jelly-hop-a7/BUILD-PROMPT.md) as closely as the new sheet allows:
  - B01 (footage): cut take 1 at the verified in/out times with the crop 1272:714:4:66, constant 30 fps without interpolation, burned-in label "Played by me · tag a7 · godot --path · screen recording".
  - B04a (ClaudeVerdictArtifact card, no brand label).
  - BEND (my plain closing card).
  Generate Kokoro am_onyx narration for those three beats only, and render them through the same Remotion/art path a full build would use.

Report, for each pilot beat: whether it rendered, the output file paths, the real audio duration versus the estimate, and any error or warning. Then say plainly whether art accepts this sheet (no BOUT, no claude-liam metadata, ClaudeVerdictArtifact outside the verdict slot), and list anything that must change before a full build.

Do not delete or overwrite the takes. Print exact commands you ran so they can go into BUILD-PROMPT.md.
```

### Prompt 8
```
Re-run the pilot (B01, B04A, BEND only) with these changes. Same limits as before: work only in ~/Documents/jellyhop-a8-film-work/film/ and the reel's normal build outputs; no edits to this repo or to Brutalist source; no commits.

1. Underfill: try the lectureLayout prop of ClaudeVerdictArtifact on B04A and BEND. If that still fails GATE V's 55% minimum, try larger type or more relevant content from the brief (never invented content). Do NOT use qc.sparse_by_design or any other waiver.
2. B04A narration: rewrite it so it explains the comparison instead of reading the card aloud (GATE T §8.10). Keep the same claims, keep Mario named only, keep the beat about the same length.
3. Footage crop: trim enough extra rows so the window's rounded bottom corners no longer show in B01. Keep the title bar excluded. Record the new crop value.
4. Do not upgrade Remotion.

Report: GATE T and GATE V results for each beat, the new crop value, the fill percentages, the real audio durations, and the exact settings that worked, so I can apply them to all 11 cards in the full sheet.
```

### Prompt 9
```
Set "lectureLayout": true on all 15 ClaudeVerdictArtifact beats in ~/Documents/jellyhop-a8-film-work/film/beat_sheet.json (brandLabel stays unset). Then render low-res stills of those 15 cards. No full build, no audio, no commits, no edits outside film/.

Render one still from EVERY page of each card, not just the first page. Work out each card's page count and the frame where each page is fully shown, and capture a still there. Name the stills so the beat id and page number are clear (for example B09_p2.png).

For each card, report: page count, and any problem on any page: text that wraps badly, overflows the 780 px card, is cut off, or a single short line left alone on its own page. For each problem, suggest a fix that keeps every claim unchanged (e.g. shorten the on-screen text, split a line, or move a detail into narration). Do not apply the fixes yet; list them so I can approve.

Print the folder where the stills are saved and the total number of stills rendered.
```

### Prompt 10
```
Apply the non-optional fixes you listed for B02, B04A, B04B, B09, B10 (the "(planned)" line only), B11, B12, B13 and B15. Keep all markdown as it appears in the source; skip the optional markdown-stripping fixes (B07, B08, B10 markdown, B14). Edit only film/beat_sheet.json and SHOTLIST.md.

Verbatim rule for repo-artifact cards (B07, B08, B09, B10, B14, B15): every line shown must be exact text from its source at the cited commit or tag (check with git show <rev>:<path> or the actual git log output). Do not paraphrase, reorder or re-split code or log lines. If a line is too long, shorten it only by cutting it with a visible "…", and keep the real file path and line numbers in the card title. If a suggested fix (e.g. B09 lines 2-3, B15 line 6) would change verbatim text, use a "…" cut instead and tell me.

Constructed cards (B02, B04A, B04B, B11, B12, B13) may be reworded, but every claim must stay the same as pitch/PROJECT-BRIEF.md.

Then re-render one still from every page of all 15 cards, as before. Report: page counts, any remaining problem, and for each repo-artifact card, confirm every shown line was checked verbatim against its source (say which command you used). No audio, no full build, no commits.
```

### Prompt 11
```
Two small fixes, same limits as before (edit only film/beat_sheet.json and SHOTLIST.md; no audio, no build, no commits):

1. B04B line 2 -> "Level 2: one fork rhythm at a time, then combined (planned)".
2. B10: apply your suggested earlier cuts so no "…" wraps alone: "My run. ./scripts/run-test.sh cost_effects.gd 60  300 …" and "… every GPU reading was 0.0 ms …". Both must still pass the verbatim checker.

Then re-run the verbatim checker on all repo-artifact cards, re-render every page of B04B and B10 only into _stills/cards_r3/, and report page counts, any remaining problem, and the checker result.
```

### Prompt 12
```
Copy your scratchpad scripts that this film depends on into ~/Documents/jellyhop-a8-film-work/film/tools/: the beat-sheet generator (make_a8_sheet_v2.py, the current version) and the verbatim checker. Don't change what they do; only fix any hard-coded scratchpad paths so they run from the film folder. Then run both from their new location to confirm: the generator must reproduce the current beat_sheet.json and SHOTLIST.md byte for byte (compare checksums before and after), and the checker must still pass all 22 lines. No other edits, no audio, no build, no commits. Report the file paths and the results.
```

### Prompt 13
```
Write a DRAFT at ~/Documents/jellyhop-a8-film-work/film/BUILD-PROMPT-draft.md. Do not write into the repo; no commits, no audio, no build.

Put "DRAFT, pilot stage, 2026-11-28; to be finalised after the full build" at the top. Include:
1. The tools in film/tools/ (make_a8_sheet_v2.py, check_verbatim.py, make_pilot_sheet.py, make_clips.py, make_master.py, render_card_stills.py): one line each on what it does and the folder to run it from.
2. The exact commands that built pilot run 2, in order, with the folder each runs from and the PATH setup.
3. The settings that worked: lectureLayout true on all ClaudeVerdictArtifact cards with brandLabel unset; footage crop 1226:690:27:66 scaled to 3840x2160 with Lanczos at constant 30 fps; Kokoro am_onyx; art final at --height 2160 --fps 30.
4. The prompts I sent you in this session, in order, verbatim.
5. A "TODO for the full build" section.
Only state that a command was run if it actually was. Report the file path when done.
```

## 5. Pilot-stage TODO list and what happened

| Item open at the pilot stage | What happened |
|---|---|
| Tag `a8` | Not created yet; it will be created after the final commit. BEND now states it in the future tense ("Submission tag: a8 (to be created after the final commit)"); FACTCHECK row 83 is a planned claim. Confirm with `git rev-parse a8` after tagging. |
| Paperwork (Gate F) | FACTCHECK.md, PROMPTS.md and SOURCES.md written for all 19 beats; `factcheck_check.py` clean (87 rows). |
| Footage | B01, B03, B06, B16 cut (section 6, steps 20 and 31); first, last and held frames checked. B16 ends at 24.80 s, before the cursor appears at 24.9 s. The other ranges were checked on contact sheets and first/last frames, not frame by frame. |
| Audio and pronunciation | Kokoro `am_onyx`, all 19 beats; whisper check run. "Kiran" respelled "Keeran" in the narration of B00 and BEND only; Kiran's listening check confirmed B05 and B15. |
| Timing | `make_master.py` run; total 195.000 s. `lecturePageFrames` was not set: card pages still split each beat's time evenly. |
| Cards | All 15 rendered with `lectureLayout: true`, no brand label. B10 and B14 titles still wrap to two lines; B09's code lines are in the serif face. |
| Gates | `art final` passed: GATE T PASS, GATE V 0 BLOCKER / 0 MAJOR, receipt ready. GATE T still skips the footage beats; their labels were checked separately (24 lines, all at least 1.9% of frame height at size 58). |
| Open decisions | `bookend_check.py` fails (no ClaudeTitleOutro BOUT beat) and `./art godot-gamedev --check` fails (no `gamedev-evidence.json`); both outputs kept. Remotion not upgraded. |
| Toolkit state | `runtime/remotion/package-lock.json` still shows as modified from before this work; not changed. |
| After the export | Kiran watched the film with sound, uploaded it unlisted and tested access (pitch/FRICTIONAL.md). Records copied into `pitch/` by Claude Code; Kiran reviews and commits. |
| Take 2 | Not used in the final cut; the shot list keeps its verified ranges. |
| This file | Finalised as `pitch/BUILD-PROMPT.md`. |

## 6. Full build as actually run (2026-11-28)

Everything below was run, in this order. "film" = `~/Documents/jellyhop-a8-film-work/film`; "toolkit" = `~/Documents/brutalist.art` (`3a6d3979`, Remotion 4.0.535, not upgraded). PATH setup: in the toolkit, `export PATH=/opt/anaconda3/bin:$PATH` before the Python steps; in the film folder, each Python step ran either as `PATH=/opt/anaconda3/bin:$PATH python3 …` or as `/opt/anaconda3/bin/python3 …`. "Inline Python" means a one-off script typed into the shell, not a saved tool.

### Stage 0 — preflight

| # | From | Command or step | Result |
|---|---|---|---|
| 1 | toolkit | Read `art` (lines 189–209), `runtime/scripts/compile.py` (line 455, `final_preflight`) and `runtime/scripts/build_safety.py` (lines 225–229, `require_paperwork`); `grep -rn factcheck_check art runtime/scripts` | `art final` checks only that FACTCHECK.md, SHOTLIST.md and PROMPTS.md exist and are non-empty; nothing runs `factcheck_check.py` |
| 2 | film | Edit `tools/make_a8_sheet_v2.py` (BEND narration and card line to the future tense), then `/opt/anaconda3/bin/python3 tools/make_a8_sheet_v2.py` | Sheet `1ee68fd1a167799aa4f0dab5f36a657c75964e6c2d9dc1fe9be431ef636abdff` |
| 3 | film | Inline Python: FACTCHECK row 83 (planned claim) and status line | — |
| 4 | film | `/opt/anaconda3/bin/python3 tools/check_verbatim.py` | 22/22 PASS |
| 5 | toolkit | `python3 runtime/qc/factcheck_check.py ~/Documents/jellyhop-a8-film-work/film` | clean, exit 0 |

### Stage 1 — narration and checks

| # | From | Command or step | Result |
|---|---|---|---|
| 6 | toolkit | `python3 runtime/scripts/generate_audio_kokoro.py ~/Documents/jellyhop-a8-film-work/film > ~/Documents/jellyhop-a8-film-work/film/_kokoro-full.log 2>&1` | 19 beats, $0.00 |
| 7 | film | Inline Python: real durations (cards 0.4 s + voice + 1.2 s; footage clip frames or labelled hold) | 195.2 s |
| 8 | film | Inline Python: whisper check with the toolkit's `align.whisper_words(audio, 'base.en', 'en')` and a word diff against `narration_text` | "Kiran" heard as "Curran"; B05 "reruns" and a B15 tail flagged |
| 9 | toolkit | `python3 runtime/scripts/generate_audio_kokoro.py --phonemize "Kiran Gowda"` (also `"Kiran"`, `"reruns the suite"`, `"rerunnable"`) | "Kiran" = /kˈɜːɹən/ |
| 10 | film/mp3 | `ffmpeg -hide_banner -nostats -ss <t> -i beat-B15.mp3 -t 0.5 -af volumedetect -f null -` at 13.4, 13.9, 14.4 s | — |

Stopped and reported. Then, after Kiran's decision (respelling):

| # | From | Command or step | Result |
|---|---|---|---|
| 11 | toolkit | Read `compile.py` lines 10–18 and 290–312 and `generate_audio_kokoro.py` lines 10–32 | `narration_text` is drawn only on placeholder slates; no captions |
| 12 | toolkit | `python3 runtime/scripts/generate_audio_kokoro.py --phonemize "Keeran Gowda"` (also `"Kiran Gowda"`, `"walker jellyhop keeran g"`) | "Keeran" = /kˈɪɹən/ |
| 13 | film | Edit `tools/make_a8_sheet_v2.py` (B00 and BEND narration only), then `/opt/anaconda3/bin/python3 tools/make_a8_sheet_v2.py` | Cards keep "Kiran Gowda" |
| 14 | toolkit | `python3 runtime/scripts/generate_audio_kokoro.py ~/Documents/jellyhop-a8-film-work/film --only B00 BEND > ~/Documents/jellyhop-a8-film-work/film/_kokoro-respell.log 2>&1` | B00 5.29 s, BEND 7.38 s |
| 15 | film | Inline Python: whisper check on B00 and BEND (as step 8) | "Kieran" heard |
| 16 | film | Inline Python: FACTCHECK respelling note; then `tools/check_verbatim.py` (film) and `factcheck_check.py` (toolkit) | 22/22; clean |

After Kiran's listening check of B05 and B15:

| # | From | Command or step | Result |
|---|---|---|---|
| 17 | film | Inline Python: FACTCHECK listening-check note | — |
| 18 | scratchpad | Copy of `tools/make_a8_sheet_v2.py` with the respelling undone and its output folder redirected; run it; `shasum -a 256 beat_sheet.json`; inline Python comparing the 17 unstamped beats' `narration_text` | Reconstructed sheet = `1ee68fd1…abdff` (the sheet voiced in step 6); 17 of 17 identical |
| 19 | film | Edit `tools/make_master.py` and `tools/make_clips.py`: use `mp3/beat-<ID>.mp3` when a beat has no `audio_file` stamp | — |

### Stage 2 — clips, timing, cards, final

| # | From | Command or step | Result |
|---|---|---|---|
| 20 | film | `PATH=/opt/anaconda3/bin:$PATH python3 tools/make_clips.py . B01 B03 B06 B16 > _make-clips-full.log 2>&1` | 242, 227, 210, 207 frames |
| 21 | film | `PATH=/opt/anaconda3/bin:$PATH python3 tools/make_master.py . > _make-master-full.log 2>&1` | Total 195.000 s; master `4610b1a7…ac6d` |
| 22 | toolkit | `python3 runtime/scripts/remotion_scenes.py ~/Documents/jellyhop-a8-film-work/film --list`, then `python3 runtime/scripts/remotion_scenes.py ~/Documents/jellyhop-a8-film-work/film > ~/Documents/jellyhop-a8-film-work/film/_remotion-full.log 2>&1` | 15 cards rendered |
| 23 | film | Inline Python: each `media/<BID>.mp4` duration against its beat | All within one frame |
| 24 | toolkit | `R=~/Documents/jellyhop-a8-film-work/film; ./art final "$R" --height 2160 --fps 30 --out "$R/exports/landscape" --audio "$R/audio/master.wav" > "$R/_art-final-full.log" 2>&1` | GATE T PASS; GATE V 0/0; export `f2fcbca1…4d1f` (later superseded) |

### Stage 3 — branding checks

| # | From | Command | Result |
|---|---|---|---|
| 25 | toolkit | `python3 runtime/scripts/bookend_check.py ~/Documents/jellyhop-a8-film-work/film` → `film/_reports/bookend_check.txt` | exit 2 (no ClaudeTitleOutro BOUT) |
| 26 | toolkit | `./art godot-gamedev --check ~/Documents/jellyhop-a8-film-work/film --game ~/Documents/jellyhop-a8-film-work/run-copy-a7/godot` → `film/_reports/godot_gamedev_check.txt` | exit 1 (no `gamedev-evidence.json`) |

### SDXL notice rebuild (size 58)

| # | From | Command or step | Result |
|---|---|---|---|
| 27 | film | Edit `tools/make_clips.py`: `NOTICE = 'In-game art: SDXL-generated'`, shared `draw_labels()` / `label_lines()`, three contrast regions | — |
| 28 | film | Inline Python with `make_clips.frames()`, `draw_labels()`, `label_lines()`: first and held frame of each clip at size 48 → `_stills/labels_sdxl/` | 23 of 24 lines pass; B16 excerpt 36 px — stopped and reported |
| 29 | film | Edit `tools/make_clips.py`: `LEFT, TOP, GAP, SIZE = 150, 110, 104, 58`; repeat step 28 → `_stills/labels_sdxl_58/` | 24 of 24 pass |
| 30 | film | `mkdir -p exports/_superseded && mv exports/landscape/jellyhop-a8-pitch.mp4 exports/landscape/jellyhop-a8-pitch.verified.json exports/_superseded/`, then write `exports/_superseded/NOTE.md` with both SHA-256 | Kept, not deleted |
| 31 | film | `PATH=/opt/anaconda3/bin:$PATH python3 tools/make_clips.py . B01 B03 B06 B16 > _make-clips-sdxl.log 2>&1` | Frame counts unchanged |
| 32 | film | `PATH=/opt/anaconda3/bin:$PATH python3 tools/make_master.py . > _make-master-sdxl.log 2>&1`; `shasum -a 256 audio/master.wav` | Master byte-identical, `4610b1a7…ac6d`; 15 card files unchanged |
| 33 | toolkit | `R=~/Documents/jellyhop-a8-film-work/film; ./art final "$R" --height 2160 --fps 30 --out "$R/exports/landscape" --audio "$R/audio/master.wav" > "$R/_art-final-sdxl.log" 2>&1` | GATE T PASS; GATE V 0/0; export `c6e1b5294398b87b35fef0775a7572afd7c615c15a66a71f4fc835cce0993d8b`, 195.000 s, receipt ready |
| 34 | film / toolkit | `tools/check_verbatim.py` (film); `factcheck_check.py`, `bookend_check.py`, `./art godot-gamedev --check` (toolkit, as steps 5, 25, 26; reports overwritten) | 22/22; clean (87 rows); exit 2; exit 1 |
| 35 | film | Inline Python: FACTCHECK rows 84–87 and status hash; SOURCES.md and PROMPTS.md notice and size-58 text | — |

## 7. Kiran's prompts after the pilot draft, verbatim and in order

### Prompt 14
```
Fix the pronoun wording in the generator (use "Kiran's" as you suggested) and regenerate. Change nothing else. Then re-run check_verbatim.py and report the new SHA-256 of beat_sheet.json and SHOTLIST.md.
```

### Prompt 15
```
Write FACTCHECK.md, PROMPTS.md and SOURCES.md for the full film in ~/Documents/jellyhop-a8-film-work/film/. Edit nothing else; no audio, no build, no commits.

FACTCHECK.md: follow the format factcheck_check.py expects (use A7's FACTCHECK.md as the model). One row per factual claim, covering every beat's narration AND its on-screen text (card lines, titles, footage labels). For each claim give: beat id, the claim, its source (file + line at a named commit/tag, the take file with its SHA-256 and in/out times, or pitch/PROJECT-BRIEF.md at f34dd20), and a verdict using only the verdict values factcheck_check.py accepts. Every "will" or "planned" claim must be checked against the brief, not marked as done. Anything you cannot verify gets an unresolved verdict; do not guess. Expected: "tag a8" stays unresolved until I create the tag.

PROMPTS.md: follow A7's PROMPTS.md and whatever Gate F expects. Do NOT assume the film contains no generated media. First verify, and separate two groups:
  (a) Assets created for this film: cards, narration, labels, anything the build makes. State what generated each (e.g. Kokoro am_onyx speaking my own first-person script) only after checking the sheet and tools.
  (b) Assets already inside the recorded game that appear in the footage (take 1 at tag a7): sprites, backgrounds, effects, and any game audio. Check the repo's own records at a7 (SOURCES.md, ASSET-LOG.md, CHARACTER-SHEET.md, the A2/A3 notes) to find which were generated, which were made by hand, and which tool made them.
  Also check whether any game audio from the takes reaches the final film, or whether the clips drop it.
  List where the prompts I sent you are recorded (BUILD-PROMPT-draft.md).

SOURCES.md (film folder, draft for the later pitch/SOURCES.md): credit every asset in group (b) that appears in the footage, with its origin and tool as recorded in the repo at a7, and every asset in group (a). Anything whose origin you cannot confirm from the repo is marked [UNRESOLVED]; do not guess.

Then run factcheck_check.py on the film folder and report: the row count, how many rows each verdict has, every unresolved or failing row, every [UNRESOLVED] item in SOURCES.md, and whether game audio reaches the final film.
```

### Prompt 16
```
Resolve the open items. Edit only beat_sheet.json (via tools/make_a8_sheet_v2.py, then regenerate), the label settings in film/tools/make_clips.py, FACTCHECK.md, PROMPTS.md and SOURCES.md in the film folder. No audio, no build, no commits.

1. Row 67 / B14 narration: reword the audio claim to match Godot's "Exporting for the Web" documentation, e.g. "some browsers may block audio until the player clicks or presses a key". Keep the B14 card's verbatim brief quote unchanged. Cite the Godot docs page (https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html) as the source and mark the row PASS only if the narration now matches it.
2. Footage-label font: switch the burned-in labels from SFNS to the toolkit's bundled Lato (runtime/remotion/public/fonts, with Lato-OFL.txt). Re-render only the B01 test clip frames needed to confirm the label still fits on one line and is legible; report the result.
3. Godot HUD font: verify against my installed Godot 4.7.2 (/opt/homebrew/bin/godot) and the project itself, not against documentation for another version. In the disposable copy ~/Documents/jellyhop-a8-film-work/run-copy-a7/godot only (never the repo):
   - Check project.godot and hud.gd at a7 for any custom theme, default font or font override.
   - Run a short headless GDScript with that Godot binary that prints the font the HUD actually draws with (e.g. ThemeDB.fallback_font: its font name, style name and resource path), and the licence entry for that font from Engine.get_copyright_info() / Engine.get_license_info().
   Record in SOURCES.md exactly what Godot reported, with the command used. If any part cannot be confirmed this way, leave that part [UNRESOLVED] and say why. Do not write the disposable copy's script into the repo.
4. Card typeface: verify which font the renderer's browser actually used for the card text, e.g. by loading a card composition in the same headless browser the pipeline uses and querying the platform font for the text node (Chrome DevTools Protocol CSS.getPlatformFontsForNode), or another method that observes the rendered font directly. Absence of Tiempos alone is not proof. If you cannot observe the rendered font directly, leave the card typeface [UNRESOLVED] and say what you tried.
5. Remotion 4.0.535: read node_modules/remotion/LICENSE.md and summarise, in a few sentences quoting no more than one short phrase, who may use it free. Do not decide for me; leave it as [UNRESOLVED: Kiran to decide] with your summary.
6. Toolkit: record "course-provided toolkit (github.com/nikbearbrown/brutalist.art), used as the assignment instructs; no licence file in the checkout".

Then re-run check_verbatim.py and factcheck_check.py and report both results, every remaining [UNRESOLVED] item, and the new SHA-256 of beat_sheet.json.
```

### Prompt 17
```
Raise the label size to 46 in tools/make_clips.py and re-render the B01 test frames (first frame and held frame) into film/_stills/labels_lato_46/. Confirm both label lines are at least 1.9% of frame height, still fit on one line, and are legible. Change nothing else; no audio, no build, no commits.
```

### Prompt 18
```
Three things. Edit only tools/make_clips.py and SOURCES.md in the film folder; no audio, no build, no commits.

1. Labels: set the label size to 48 in tools/make_clips.py. Re-render the B01 first frame and held frame into film/_stills/labels_lato_48/ using make_clips.py's own label code. Confirm every label line is at least 1.9% of frame height (41.04 px) by drawn pixels, fits on one line, does not overlap the next line, and is legible. If any line still fails, stop and report; do not change anything else.

2. SOURCES.md updates:
   - Remotion 4.0.535: record that this is my individual student project, and that the bundled LICENSE.md lists individuals among those who may use Remotion free of charge. Mark it resolved on that basis. Quote no more than one short phrase from the licence.
   - HUD font: record the observed font name (Open Sans SemiBold, reported by my installed Godot 4.7.2 via ThemeDB.fallback_font) and the OFL-1.1 notice from Godot's copyright info. State that the exact internal-file match was not confirmed (matched by name only; probe ran headless) and was not investigated further. Keep this as a noted unconfirmed detail, not a blocker.
   - Card typeface: keep the result (EB Garamond, observed with CSS.getPlatformFontsForNode) and the limitation that it was observed in Remotion Studio using the pipeline's headless browser, not during the final render.
   - Label font: record Lato Regular at size 48.

3. Re-run check_verbatim.py and factcheck_check.py. Report: the label check results per line, both checker results, every remaining [UNRESOLVED] or unconfirmed item in SOURCES.md, and the SHA-256 of SOURCES.md and tools/make_clips.py.
```

### Prompt 19
```
Full build of all 19 beats in ~/Documents/jellyhop-a8-film-work/film/, following BUILD-PROMPT-draft.md and the settings proven in pilot run 2. Do not touch the takes, the repo or Brutalist source; no commits; no waivers (no qc.sparse_by_design); no Remotion upgrade; never bypass or disable a check.

STAGE 0, preflight (no rendering):
1. Determine whether art final runs factcheck_check.py or otherwise reads FACTCHECK.md verdicts: read the art script and every script it calls, and check pilot run 2's logs (its FACTCHECK.md still had an UNVERIFIED "tag a8" row and art final exited 0). Report what you found, with file and line.
2. Sequencing fix for the tag: a8 does not exist yet and will be created only after the final commit. Change the BEND card text, and any narration that mentions a8, to future tense, e.g. "Submission tag: a8 (to be created after the final commit)". Edit via tools/make_a8_sheet_v2.py and regenerate. Never state or imply that a8 exists.
3. Update FACTCHECK.md row 83 so the claim is the stated intention, sourced to the A8 assignment requirement that the submitted commit be tagged a8. Note in the row that the tag did not exist at render time and must be confirmed with `git rev-parse a8` after tagging. Mark it PASS only as a planned claim, consistent with how the other "will" claims are handled.
4. Re-run check_verbatim.py and factcheck_check.py. If factcheck_check.py still blocks for any reason, stop and report.

STAGE 1, then check before rendering:
5. Generate Kokoro am_onyx narration for all 19 beats.
6. Report each beat's real audio duration and the real total (with held frames).
7. Transcribe the narration with the toolkit's whisper setup and compare against the script. Flag any word that is clearly wrong, especially: "N E S", "World one-one", "GDScript", "Godot 4.7", "a5", "a6", "a7", "a8", the repo name, commit hashes.
STOP after stage 1 and report if the real total is over 240 s or any word is flagged. Otherwise continue.

STAGE 2:
8. Cut the four footage clips (B01, B03, B06, B16) with make_clips.py (crop 1226:690:27:66, Lato labels at size 48, constant 30 fps, take audio dropped).
9. Build timing and the master audio, render all 15 cards (lectureLayout true, brandLabel unset), then run art final at --height 2160 --fps 30 with the master audio.
10. If GATE T or GATE V blocks, stop and report the exact failure; do not work around a gate.

STAGE 3 (only if art final succeeds):
11. Run bookend_check.py and ./art godot-gamedev --check on the film and save each full output to film/_reports/ (bookend_check.txt, godot_gamedev_check.txt). These are expected to fail for the documented branding reasons; record the output as it is.
12. Report: the stage 0 findings, the export path, duration, file size, SHA-256, the receipt status, GATE T and GATE V results, the two saved check outputs, and the exact commands run (for BUILD-PROMPT.md).
```

### Prompt 20
```
Respell "Kiran" as "Keeran" in the spoken narration only (B00 and BEND), via tools/make_a8_sheet_v2.py, then regenerate. Cards, titles and any other on-screen text must keep "Kiran Gowda". Before re-voicing, check whether the toolkit generates captions or subtitles from narration_text; if it does, make sure "Keeran" never appears on screen (use a separate spoken-text field if the toolkit supports one), or stop and tell me.

Then: show Kokoro's phoneme readout for "Keeran Gowda"; re-voice only B00 and BEND (generate_audio_kokoro.py --only); re-run the whisper check on those two beats; report their new durations and the new real total. Add a FACTCHECK note that "Keeran" is a pronunciation respelling of my name in the narration only, re-run check_verbatim.py and factcheck_check.py, and report both.

Then STOP. Do not start stage 2 until I confirm B05 and B15 after listening.
```

### Prompt 21
```
I listened to film/mp3/beat-B05.mp3 and beat-B15.mp3: "reruns" is correct in B05, and B15 ends cleanly after "clone". Record that in FACTCHECK.md as my listening check (2026-11-28), noting that both whisper flags were misrecognitions. No re-voicing.

Add the fallback to make_master.py (use mp3/beat-<ID>.mp3 when a beat has no audio stamp), but first verify, for each of the 17 beats that will use it, that its current narration_text is identical to the text it was voiced from (compare against mp3/timings.json, mp3/beat-<ID>.txt, or whatever record Kokoro wrote at voicing time). If any beat's text differs or cannot be confirmed, stop and report; do not re-voice without asking me.

Then continue with STAGE 2 and STAGE 3 exactly as in my full-build instructions: cut the four footage clips, build timing and the master audio, render all 15 cards, run art final at --height 2160 --fps 30, stop and report if GATE T or GATE V blocks, and if art final succeeds, save the bookend_check and godot-gamedev --check outputs to film/_reports/ and give the full report (export path, duration, size, SHA-256, receipt status, gate results, saved check outputs, exact commands run).
```

### Prompt 22
```
Add a generated-art notice to the footage, then rebuild the export. Work only in ~/Documents/jellyhop-a8-film-work/film/; do not touch the takes, the repo or Brutalist source; no commits; no waivers; never bypass a check.

1. In tools/make_clips.py, add the line "In-game art: SDXL-generated" to every gameplay footage clip (B01, B03, B06, B16), alongside the existing capture label, on every frame including held frames. Same Lato Regular at size 48. Before cutting, render test stills (first frame and a held frame of each clip) to film/_stills/labels_sdxl/ and confirm every label line is at least 1.9% of frame height by drawn pixels, fits on one line, does not overlap other lines, and is legible. If any check fails, stop and report.

2. Keep the current export: move exports/landscape/jellyhop-a8-pitch.mp4 and its receipt into exports/_superseded/ with their SHA-256 recorded in a short note there. Do not delete them.

3. Re-cut only B01, B03, B06 and B16. Confirm each clip's frame count and duration are unchanged from the previous build. Do not re-voice and do not re-render any card. Rebuild timing and the master audio, and confirm master.wav is byte-identical to the previous one (compare SHA-256); if it differs, stop and report.

4. Update any GATE V label/contrast region declarations for the footage beats so they cover the new label block. Then run art final at --height 2160 --fps 30 with the master audio. If GATE T or GATE V blocks, stop and report.

5. After success: re-run check_verbatim.py, factcheck_check.py, bookend_check.py and ./art godot-gamedev --check (overwrite the two files in film/_reports/ with the new outputs). Add FACTCHECK rows for the new label line on each footage beat, sourced to ASSET-LOG.md / SOURCES.md at a7, and update the FACTCHECK status line to the current beat_sheet.json hash. Update SOURCES.md and PROMPTS.md to mention the on-screen notice.

6. Report: label check results per line, the four clips' frame counts (before and after), the master.wav hashes, GATE T and GATE V results, the new export path, duration, size, SHA-256, receipt status, both checker results, the two saved check outputs, and the exact commands run.
```

### Prompt 23
```
Choose option 1: set the label size to 58. Recheck all 24 label lines for height, fit, overlap, and legibility. If any line fails, stop and report; do not change anything else. If they all pass, continue steps 2–6. Update SOURCES.md to record the final label size as 58.
```

### Prompt 24
```
Update BUILD-PROMPT-draft.md with the full-build commands as actually run (stage 0 through the size-58 SDXL rebuild), in order, with the folder each runs from and the PATH setup. Also append the prompts I've sent you since the draft was written, verbatim, in order. Keep it marked as a draft; edit nothing else; no commits.
```

### Prompt 25
```
Draft new FRICTIONAL.md entries for 2026-11-28 into ~/Documents/jellyhop-a8-film-work/film/FRICTIONAL-additions-draft.md. Do not edit the repo; no commits. Write them in first person as my log, factual and dated, covering only what actually happened after the last entry in ~/Documents/walker-jellyhop-kiran-g/pitch/FRICTIONAL.md (read it first so nothing is repeated):

- the pilot runs (run 1 blocked by GATE V underfill; run 2 passed the rendering checks with lectureLayout) and the crop change for the rounded corners;
- why I used A7-style cards instead of the show-tell format the handout recommends (show-tell requires the instructor persona bookends), and that several evidence cards carry verbatim text rather than minimal labels;
- the verbatim rule and checker for repo-artifact cards, including the lines found not verbatim and fixed;
- the font and licence checks (Lato labels, EB Garamond observed, Open Sans SemiBold from Godot 4.7.2, Remotion licence for an individual), with the two unconfirmed details;
- the "Kiran" → "Keeran" narration respelling and my listening check of B05 and B15;
- the make_clips.py and make_master.py fallbacks and how the 17 beats were verified;
- the size-48 B16 label found below the 1.9% floor in the first export (not caught by GATE T, which skips footage), the generated-art notice, size 58, and the superseded first export;
- the final export's path, duration and SHA-256, and that I watched it with sound.
Keep each entry short. Do not claim anything that did not happen. Report the file path when done.
```

### Prompt 26
```
Assemble the submission folder pitch/ in this repo. You may write ONLY inside pitch/. Do not edit or remove pitch/PROJECT-BRIEF.md or pitch/FRICTIONAL.md. No commits, no tags, no pushes. Never copy the MP4, the takes, mp3/wav audio, caches, credentials, or any session transcript into the repo. Every file must be under 25 MB.

1. Copy from ~/Documents/jellyhop-a8-film-work/film/: beat_sheet.json (final), SHOTLIST.md, FACTCHECK.md, PROMPTS.md, and tools/ (as pitch/tools/). Put the gate reports in pitch/reports/: TYPECHECK.md, _qc/REPORT.md (and the QC contact sheet if under 25 MB), the export receipt jellyhop-a8-pitch.verified.json, and _reports/bookend_check.txt and godot_gamedev_check.txt.

2. pitch/SOURCES.md: start from the film folder's SOURCES.md and add a section "What Claude contributed", stated plainly:
   - Claude Code (in this repo, model shown in its header) drafted PROJECT-BRIEF.md from my decisions, the beat sheet and shot list, the film tools, FACTCHECK/PROMPTS/SOURCES, ran the pilot and full builds and the checks, and drafted FRICTIONAL entries that I reviewed and appended.
   - Claude in the claude.ai chat helped me plan the steps, wrote the prompts I sent to Claude Code, and reviewed the outputs with me.
   - What I did: chose the project, scope, comparable game, role and every decision recorded in the brief; played and recorded the footage; checked and corrected the logs; listened to the narration; watched the film with sound; uploaded it and tested access.
   Keep all existing asset, font and licence credits, and the "unconfirmed details" list.

3. pitch/BUILD-PROMPT.md: finalise from BUILD-PROMPT-draft.md. Remove the "DRAFT, pilot stage" line, and reconcile the "No full build has been made" line and the section 5 TODO list with what actually happened. Keep the full-build command table and all 24 prompts verbatim. Add a short "How to rebuild" section: prerequisites (Brutalist at 3a6d3979, Godot 4.7.2, Anaconda Python, the two takes with their SHA-256), the order of commands, and that the tools in pitch/tools/ use absolute paths under ~/Documents that must exist.

4. pitch/README.md, covering what the handout requires:
   - My name (Kiran Gowda); working title "Jelly Hop: Fork From Above"; target role (gameplay programmer; reader: lead engineer); runtime (195.000 s, 3:15).
   - The film link https://youtu.be/vnDYyR-HFhI, filename jellyhop-a8-pitch.mp4, SHA-256 c6e1b5294398b87b35fef0775a7572afd7c615c15a66a71f4fc835cce0993d8b, noting that YouTube re-encodes uploads and the checksum is of the uploaded file. Record the access test and its limitation exactly: in a signed-out incognito window on my laptop, YouTube showed a "Sign in to confirm you're not a bot" challenge; on my phone, over mobile data, the link played. The video is unlisted.
   - The stack (Godot 4.7.2, GL Compatibility, web export planned with macOS fallback); how to rebuild (point to BUILD-PROMPT.md); a list of what is in pitch/.
   - Gate results: GATE T PASS and GATE V 0 BLOCKER / 0 MAJOR, with the ready receipt. Record the two failing checks by their exact failures, quoting the saved outputs in pitch/reports/: bookend_check failed because there is no ClaudeTitleOutro BOUT beat; ./art godot-gamedev --check failed because gamedev-evidence.json is missing. Then, as a separate point, explain that code inspection (grep, logged in FRICTIONAL.md) found that ClaudeTitleOutro and the GodotDevWorkbench gameplay panel the gamedev check requires both hard-code the instructor's handle, so I chose not to use them. Do not describe the missing-ledger error itself as a branding failure.
   - Say the submission will be tagged a8; do not claim the tag exists.

5. Report: the full list of files in pitch/ with sizes, anything you left out and why, and `git status --short pitch/`.
```

## 8. How to rebuild

**Prerequisites**
- Brutalist toolkit checked out at `~/Documents/brutalist.art`, commit `3a6d3979`, with its Remotion project installed (Remotion 4.0.535), Kokoro model files in `runtime/models/kokoro/`, and Playwright's `chromium_headless_shell` (the browser `remotion_scenes.py` selects).
- Godot `4.7.2.stable.official.ed1daf0bf` (only needed to re-record or to repeat the font probe).
- Anaconda Python at `/opt/anaconda3/bin` (Pillow, numpy; faster-whisper for the optional whisper check), and ffmpeg/ffprobe on PATH.
- The two takes in `~/Documents/jellyhop-a8-film-work/takes/`: take 1 `Screen Recording 2026-11-28 at 12.08.21 AM.mov`, SHA-256 `04ab7cb0d966832ee8ed1177d967209dcd4ff095f1906d374d7a2f76de655541` (the only take the final cut uses); take 2 `Screen Recording 2026-11-28 at 12.14.38 AM.mov`, SHA-256 `ed10dd888dfa20cc1cf628c184f7b36bee2b087d956986bba7f7eb130d27305e`. They are not in the repository.
- The tools in `pitch/tools/` use absolute paths under `~/Documents` that must exist: `~/Documents/jellyhop-a8-film-work/film` (the reel folder; copy `pitch/tools/` to its `tools/`), `~/Documents/jellyhop-a8-film-work/takes`, `~/Documents/walker-jellyhop-kiran-g` (for `check_verbatim.py`) and `~/Documents/brutalist.art` (Lato font, Remotion, Kokoro).

**Order** (film = `~/Documents/jellyhop-a8-film-work/film`, toolkit = `~/Documents/brutalist.art`; `export PATH=/opt/anaconda3/bin:$PATH` first)
1. film: `python3 tools/make_a8_sheet_v2.py` (writes `beat_sheet.json` and `SHOTLIST.md`).
2. film: `python3 tools/check_verbatim.py`; toolkit: `python3 runtime/qc/factcheck_check.py <film>` (copy `pitch/FACTCHECK.md`, `PROMPTS.md`, `SOURCES.md` into the film folder first).
3. toolkit: `python3 runtime/scripts/generate_audio_kokoro.py <film>`.
4. film: `python3 tools/make_clips.py . B01 B03 B06 B16`.
5. film: `python3 tools/make_master.py .`.
6. toolkit: `python3 runtime/scripts/remotion_scenes.py <film>`.
7. toolkit: `./art final <film> --height 2160 --fps 30 --out <film>/exports/landscape --audio <film>/audio/master.wav`.
8. Optional checks: toolkit `python3 runtime/scripts/bookend_check.py <film>` and `./art godot-gamedev --check <film> --game <a7 godot folder>` (both fail, as recorded in `pitch/reports/`).

A rebuild re-voices with Kokoro and re-encodes, so its file hashes may differ from the recorded export; the recorded export is identified by its SHA-256 in `pitch/README.md`.

**About the files in `pitch/`**
- `pitch/tools/` holds the scripts exactly as run for the film; they were not changed afterwards (each is byte-identical to the copy in the film working folder, and each was last modified before the final build steps that used it).
- `pitch/beat_sheet.json` is the post-build sheet (SHA-256 `cf5716a9cb899a933536fcf9ff0157dcb09084a9ab0d5032173b6647f5a14054`). The build stamped audio files and footage label regions into it (along with measured durations and render records), so it differs from fresh output of `make_a8_sheet_v2.py`.
- `pitch/SHOTLIST.md` has six "(film working folder, outside the repo)" notes added by hand after generation; regenerating the shot list would drop them.
