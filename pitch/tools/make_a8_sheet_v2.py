#!/usr/bin/env python3
"""Scratch generator v2 (not a deliverable): godot-gamedev-format beat_sheet.json + SHOTLIST.md for the A8 pitch film.
Overwrites only ~/Documents/jellyhop-a8-film-work/film/{beat_sheet.json,SHOTLIST.md} (Claude's own drafts)."""
import json, os
OUT = os.path.expanduser("~/Documents/jellyhop-a8-film-work/film")
TITLE = "Jelly Hop: Fork From Above — Final Project Pitch"
FOOT_LABEL = "Played by me · tag a7 · godot --path · screen recording"
CROP = "crop=1226:690:27:66 (window title bar, edges and rounded bottom corners removed), then scale to 3840x2160"
T1 = {"id": "take1", "file": "takes/Screen Recording 2026-11-28 at 12.08.21 AM.mov",
      "sha256": "04ab7cb0d966832ee8ed1177d967209dcd4ff095f1906d374d7a2f76de655541"}
T2 = {"id": "take2", "file": "takes/Screen Recording 2026-11-28 at 12.14.38 AM.mov",
      "sha256": "ed10dd888dfa20cc1cf628c184f7b36bee2b087d956986bba7f7eb130d27305e"}
Q = {1: "1. What is it?", 2: "2. Why would anyone care?", 3: "3. Who opens it, and what do they do in the first sixty seconds?",
     4: "4. What does it prove about me?", 5: "5. What is in, what is out, what comes first?", 6: "6. What could sink it?",
     7: "7. Why this project?", 0: "opening title", 9: "closing card"}

def est(n): return round(len(n.split()) / 2.5, 1)
beats, rows = [], []

def panel(bid, q, kind, narr, title, heading, lines, idea, source, show):
    """Card or repo artifact, both on ClaudeVerdictArtifact (renders no handle when brandLabel is omitted)."""
    e = est(narr)
    b = {"beat_id": bid, "act": Q[q], "narration_text": narr, "estimated_duration_s": e,
         "voice": "am_onyx", "engine": "kokoro",
         "shot": {"type": "REMOTION", "lane": "body", "show": show,
                  "remotion": {"pattern": "ClaudeVerdictArtifact",
                               "props": {"artifactTitle": title, "artifactHeading": heading,
                                         "artifactLines": lines, "lectureLayout": True, "durationSeconds": e}}}}
    beats.append(b)
    rows.append(dict(bid=bid, q=Q[q], idea=idea, narr=narr, type=kind, visual=f"ClaudeVerdictArtifact: \"{heading}\" + {len(lines)} line(s)",
                     source=source, label=title, dur=e))

def footage(bid, q, narr, take, t_in, t_out, desc, idea, show):
    clip = round(t_out - t_in, 2); e = est(narr); hold = round(max(0.0, e - clip), 1); dur = round(max(e, clip), 2)
    excerpt = f"{take['id']} · {t_in:.2f}–{t_out:.2f} s · {desc}"
    sh = list(show) + ([{"at": f"{clip:.2f}s", "event": f"labelled held frame of {take['id']} at {t_out:.2f} s, {hold} s"}] if hold else [])
    b = {"beat_id": bid, "act": Q[q], "narration_text": narr, "estimated_duration_s": dur, "capture": take["id"],
         "qc": {"full_bleed": True,
                "full_bleed_reason": "Screen recording of the game window, played by Kiran, title bar cropped: the game draws edge to edge. Burned-in labels sit inside the title-safe inset.",
                "contrast_regions": [],
                "contrast_reason": "The game is a dim dinner table by design; the burned-in label lines are the essential text. Region boxes to be measured after the clip is cut."},
         "shot": {"type": "VIDEO", "lane": "capture", "source": "own", "treatment": "none",
                  "evidence_media": f"media/{bid}.mp4",
                  "source_media": {"file": take["file"], "sha256": take["sha256"], "in_s": t_in, "out_s": t_out,
                                   "clip_s": clip, "hold_s": hold, "crop": CROP},
                  "labels": [FOOT_LABEL, excerpt] + (["Held frame"] if hold else []),
                  "show": sh},
         "voice": "am_onyx", "engine": "kokoro"}
    beats.append(b)
    rows.append(dict(bid=bid, q=Q[q], idea=idea, narr=narr, type="real footage", visual=desc,
                     source=f"{take['id']} ({take['sha256'][:8]}…) in {t_in:.2f} s, out {t_out:.2f} s ({clip} s)" + (f" + {hold} s labelled hold" if hold else ""),
                     label=FOOT_LABEL + " / " + excerpt + (" / Held frame" if hold else ""), dur=dur))

C = "constructed card"; R = "repo artifact"
panel("B00", 0, C, "I'm Keeran Gowda, and this is my final project pitch: Jelly Hop, Fork From Above.",
      "Final project pitch", "Jelly Hop: Fork From Above", ["Kiran Gowda", "CSYE 7270"],
      "my title and name", "—", [{"at": "Kiran Gowda", "event": "title card"}])
# Q1
footage("B01", 1, "In this recording, I played Jelly Hop: a jelly cube hopped across dinner plates, dodging forks that stabbed down from above.",
        T1, 1.20, 7.10, "hops and a fork strike", "what the game is", [{"at": "0.0s", "event": "jelly hops between plates; a fork strikes and rises"}])
panel("B02", 1, C, "I will make it a finished vertical slice in Godot 4.7 with the GL Compatibility renderer: title screen, existing level, new second level, end screen, and a rerunnable test report.",
      "constructed · planned", "The finished slice",
      ["Godot 4.7, GL Compatibility renderer (godot/project.godot)", "Title screen (planned)", "Existing level (exists at tag a7)",
       "Second level (planned)", "End screen (planned)", "Test report a stranger can rerun (planned)"],
      "the artifact and its stack", "godot/project.godot lines 15, 32 (renderer); PROJECT-BRIEF.md §1", [{"at": "title screen", "event": "lines appear in order"}])
# Q2
footage("B03", 2, "It will be for someone who wants a short, focused timing challenge. Here, each fork struck after a growing shadow warned.",
        T1, 13.50, 19.00, "hops under the forks", "who it is for; the threat", [{"at": "0.0s", "event": "jelly hops plate to plate under the forks"}])
panel("B04A", 2, C, "In World one-one of Super Mario Bros. on the N E S, which I played, each idea arrives on its own, and each one is a different kind.",
      "constructed · named only, no game art", "Super Mario Bros. World 1-1: variety, one at a time",
      ["Super Mario Bros. (NES), World 1-1", "One new thing at a time, each one different"],
      "comparable game", "PROJECT-BRIEF.md §2", [{"at": "Super Mario Bros.", "event": "line 1"}, {"at": "each idea arrives", "event": "line 2"}])
panel("B04B", 2, C, "Jelly Hop will apply that idea to one threat the jelly can only dodge, never defeat: the second level will introduce one fork rhythm at a time, then combine them.",
      "constructed · planned", "Jelly Hop: one threat, dodge only; rhythms (planned)",
      ["One threat, the fork: dodge only, never defeat", "Level 2: one fork rhythm at a time, then combined (planned)"],
      "the difference", "PROJECT-BRIEF.md §2", [{"at": "one threat", "event": "line 1"}, {"at": "second level", "event": "line 2"}])
# Q3
panel("B05", 3, C, "Target role: gameplay programmer. Reader: a lead engineer, who in the first sixty seconds will open the web build and be playing, then find one command in the test report that reruns the suite.",
      "constructed · planned", "The first sixty seconds",
      ["Target role: gameplay programmer", "Reader: a lead engineer", "Opens the web build and plays (planned)", "Finds one command that reruns the suite (planned)"],
      "role, reader, first sixty seconds", "PROJECT-BRIEF.md §3", [{"at": "Target role", "event": "lines 1–2"}, {"at": "web build", "event": "line 3"}, {"at": "one command", "event": "line 4"}])
footage("B06", 3, "At tag a7, the controls appeared only on the pause screen. A title screen showing them will be built.",
        T1, 7.30, 13.30, "pause screen with the controls line", "controls only on pause today", [{"at": "0.0s", "event": "PAUSED, Esc to resume, controls line"}])
panel("B07", 3, R, "No one other than me has played it yet, so whether a new player can start within sixty seconds is untested.",
      "TEST-REPORT.md line 7 at a7", "Who has played it", ["- **Playtester:** Kiran only. There are no other playtesters."],
      "untested with new players", "TEST-REPORT.md line 7", [{"at": "No one other than me", "event": "line shown"}])
# Q4
panel("B08", 4, R, "Shaders, particles and animation each had their own change brief and headless tests. The fork warning test drove the real game loop and passed twenty-nine of twenty-nine checks.",
      "CHANGE-BRIEF.md line 1 at a5, a6, a7 · logs/test_fork_warning_60fps.log line 33 at a7", "Briefs and tests",
      ["# CHANGE-BRIEF — Assignment 5: Shaders, Materials, and the Godot Shading Language",
       "# CHANGE-BRIEF — Assignment 6: Particle Effects",
       "# CHANGE-BRIEF — Assignment 7: Animation",
       "FORK WARNING TESTS: 29 checks / 0 failures"],
      "course skills, each briefed and tested", "CHANGE-BRIEF.md at tags a5, a6, a7; TEST-REPORT.md §A5.3 (line 342); logs/test_fork_warning_{30,60,144}fps.log line 33",
      [{"at": "Shaders", "event": "a5–a7 lines"}, {"at": "fork warning test", "event": "log line"}])
panel("B09", 4, R, "I directed an AI agent with scoped tools; my launcher limited each session's tools and edit paths, and the test report recorded where I disagreed with Claude.",
      "sessions/a7/launch.sh lines 34, 36, 44 at fc175e1 · TEST-REPORT.md line 842 at a7", "Directing an agent",
      ['tools="Read,Glob,Grep"; allow="Read,Glob,Grep"',
       '… for p in $edits; do allow="$allow,Edit(/$repo/$p)"; done',
       '  --allowedTools "$allow" --disallowedTools "$deny" …',
       "### The point where I disagreed with Claude (A7)"],
      "agent with scoped tools; a disagreement on record", "sessions/a7/launch.sh (commit fc175e1); TEST-REPORT.md line 842; transcripts in sessions/",
      [{"at": "scoped tools", "event": "launcher lines"}, {"at": "disagreed", "event": "report heading"}])
panel("B10", 4, R, "For profiling, I recorded a headless CPU cost run; GPU readings were zero. I will measure the web build's frame time on a named machine and browser.",
      "TEST-REPORT.md lines 560, 564, 599 at a7 · pitch/PROJECT-BRIEF.md line 19 at f34dd20 · planned", "Profiling",
      ["### Price — headless CPU (Step 7)",
       "**My run.** `./scripts/run-test.sh cost_effects.gd 60 300` …",
       "… every GPU reading was `0.0 ms` …",
       "… I will measure the web build's frame time on a named machine and browser. …"],
      "profiling so far, and planned", "TEST-REPORT.md lines 560, 564, 599", [{"at": "headless CPU", "event": "lines 1–3"}, {"at": "I will measure", "event": "planned line"}])
panel("B11", 4, C, "A reviewer could fairly conclude that I specify behaviour before building and test it through the real game loop, but nothing about other players.",
      "constructed", "What a reviewer can conclude",
      ["I specify behaviour before building it and test it through the real game loop", "Nothing yet about other players' experience"],
      "fair conclusion and its limit", "PROJECT-BRIEF.md §4", [{"at": "specify", "event": "line 1"}, {"at": "other players", "event": "line 2"}])
# Q5
panel("B12", 5, C, "Three things are out of scope: more than two levels, a save system, and any controls other than the keyboard.",
      "constructed", "Out of scope", ["More than two levels (exactly two)", "A save system; controls other than the keyboard"],
      "the three exclusions", "PROJECT-BRIEF.md §5", [{"at": "out of scope", "event": "two lines"}])
panel("B13", 5, C, "First, I will make a bare web export of this level run, before new level work. It will count if it plays in a browser from start to the dome, and I will record browser and machine.",
      "constructed · planned", "First thing to make run",
      ["Bare web export of the existing level, before new level work", "Counts if it plays in a browser from start to the dessert dome; browser and machine recorded"],
      "first run and how we'd know", "PROJECT-BRIEF.md §5", [{"at": "web export", "event": "line 1"}, {"at": "It will count", "event": "line 2"}])
# Q6
panel("B14", 6, R, "No export presets exist, and web export is unverified; some browsers may block audio until the player clicks or presses a key, and effects may perform differently. I will export this level first, log what breaks here, and fall back to macOS if web fails.",
      "pitch/FRICTIONAL.md lines 1, 12 at dc70834 · pitch/PROJECT-BRIEF.md line 29 at f34dd20 · planned", "What could sink it",
      ["# FRICTIONAL — A8 Final Project Pitch Film", "## 2026-11-28",
       "No export presets exist, and web export behaviour is unverified: browsers block audio until the player interacts, and effects may perform differently. I will export the existing level first, log what breaks in FRICTIONAL.md, and fall back to macOS desktop if web fails."],
      "the risk and my response", "pitch/FRICTIONAL.md lines 1, 12 (commit dc70834); pitch/PROJECT-BRIEF.md line 29 (commit f34dd20)", [{"at": "No export presets", "event": "brief line 29"}, {"at": "log what breaks here", "event": "file heading"}])
# Q7
panel("B15", 7, R, "Godot, GDScript, shaders, particles and game animation were new to me this semester, after around five years of software development. The verification is in this repo: pins before changes, a fixed failure, and twenty-six runs passing from a fresh clone.",
      "git tag -n1 · git log --oneline fe9a1f0, 5c0fb9a · TEST-REPORT.md line 700 at a7", "New this semester, verified here",
      ["a5              Assignment 5 - Shaders, Materials, …",
       "a6              FRICTIONAL.md: three A6 entries …",
       "a7              CSYE 7270 Assignment 7 final submission",
       "fe9a1f0 A7 behaviour pins, before any clip or wiring …",
       "5c0fb9a A7 Step 5 hand-off fix A … State test 132/0 at 30/60/144 (was 132/5). …",
       "… Fresh-clone verification of `41297a2` on 2026-11-18 passed the empty-cache import, all 26 counted runs …"],
      "new learning vs existing experience, with evidence", "git tag -n1 (a5–a7); git log --oneline fe9a1f0, 5c0fb9a; TEST-REPORT.md line 700 at a7",
      [{"at": "Godot, GDScript", "event": "tag lines"}, {"at": "pins", "event": "fe9a1f0"}, {"at": "fixed failure", "event": "5c0fb9a"}, {"at": "twenty-six", "event": "line 700"}])
footage("B16", 7, "I chose Jelly Hop because I want to turn the work I have built throughout the course into a finished, playable piece.",
        T1, 21.75, 24.80, "SAFE! at the dome", "why this project", [{"at": "0.0s", "event": "SAFE!"}, {"at": "1.0s", "event": "press any key to play again"}])
panel("BEND", 9, C, "Keeran Gowda. The repository is walker jellyhop keeran g. The submission will be tagged a8 after the final commit.",
      "Kiran Gowda", "walker-jellyhop-kiran-g", ["github.com/kirangowda3101/walker-jellyhop-kiran-g", "Submission tag: a8 (to be created after the final commit)"],
      "my closing card", "—", [{"at": "Kiran Gowda", "event": "card"}])

total = round(sum(b["estimated_duration_s"] for b in beats), 1)
sheet = {"metadata": {
    "title": TITLE, "slug": "jellyhop-a8-pitch", "topic": "JELLY HOP · FINAL PROJECT PITCH", "register": "plain",
    "persona": "Kiran Gowda (first person)", "voice": "am_onyx", "engine": "kokoro", "voice_kokoro": "am_onyx",
    "palette": "claude", "style_preset": "claude", "ground": "#FAF9F5", "aspect_ratio": "16:9", "fps": 30, "fit": "crop",
    "skill": "godot-gamedev", "game": "walker-jellyhop-kiran-g", "game_revision": "57ce3c1 (tag a7)",
    "capture_method": "two macOS screen recordings of Kiran playing the game, launched with godot --path from a git-archive copy of tag a7 (run-copy-a7); 1280x788, variable frame rate; title bar cropped; not a scripted capture",
    "captures": {"take1": T1, "take2": T2},
    "brief": "pitch/PROJECT-BRIEF.md (commit f34dd20)",
    "narrator_note": "Kiran's own first-person script, voiced by local Kokoro am_onyx. No instructor persona, greeting, Your Turn, verdict or instructor outro.",
    "bookend_exempt": ["cold-open", "bvdt", "bhtf"],
    "bookend_exempt_reason": "Pitch film in Kiran's own voice: opens on Kiran's title card (B00), closes on Kiran's own card (BEND). ClaudeTitleOutro hard-codes @NikBearBrown, so it is not used; bookend_check's never-exempt OUTRO rule will fail (see SHOTLIST.md).",
    "estimated_total_s": total, "approvals": {}},
    "beats": beats}
with open(os.path.join(OUT, "beat_sheet.json"), "w") as f:
    f.write(json.dumps(sheet, indent=2, ensure_ascii=False) + "\n")

def esc(s): return str(s).replace("|", "\\|").replace("\n", " ")
md = [f"# SHOTLIST — {TITLE}", "",
      f"Draft v2, 2026-11-28 (Claude Code, from Kiran's request). godot-gamedev sheet format, as the A7 film. Not rendered; no audio generated. Every narration line is checked against `pitch/PROJECT-BRIEF.md` (`f34dd20`). Estimated duration = words ÷ 2.5; a footage beat runs max(narration, clip), and any extra time is a labelled held frame of the clip's last frame. **Estimated total: {total} s ({total/60:.2f} min), {len(beats)} beats.**", "",
      "Types: **real footage** = Kiran's screen recordings of tag `a7` (A7 `VIDEO` beat format). **repo artifact** = verbatim lines from a committed file or git output, source named on screen. **constructed card** = a text card labelled \"constructed\". Both cards and repo artifacts use `ClaudeVerdictArtifact`, an A7 component (A7 BVDT), because the A7 Godot panels hard-code `@NikBearBrown` (see below). Anything planned is labelled \"planned\". Super Mario Bros. is named only: no footage, screenshots, sprites or likeness.", "",
      "| Beat | Question | Narration | Visual | Type | Source / in–out | On-screen label | Est. s |", "|---|---|---|---|---|---|---|---|"]
for r in rows:
    md.append("| " + " | ".join(esc(r[k]) for k in ("bid", "q", "narr", "visual", "type", "source", "label", "dur")) + " |")
md += ["", "## Footage: verified in/out points (unchanged from draft 1)", "",
       "Both takes: 1280×788 H.264, variable frame rate, time base 1/600, start 0. Verified on ffmpeg-extracted frames (1 fps contact sheets; 10 fps and 4 fps sheets at each boundary; a 10 fps luma scan for the pause overlay). Crop `1226:690:27:66` (rows 66–755, columns 27–1252, ≈16:9) removes the title bar (ends at row 64), the window edges and the rounded bottom corners (desktop pixels from about row 760 down; checked at 1.2, 4.0 and 7.1 s of take 1). Draft 1's `1272:714:4:66` left the corners visible.", "",
       "| Beat | Take | In → out | Verified content |", "|---|---|---|---|",
       "| B01 | take1 | 1.20 → 7.10 s | play, hops and a fork strike (pause overlay starts 7.2 s) |",
       "| B06 | take1 | 7.30 → 13.30 s | PAUSED, \"Esc to resume\", controls line (play resumes 13.4 s) |",
       "| B03 | take1 | 13.50 → 19.00 s | hops under the forks |",
       "| B16 | take1 | 21.75 → 24.80 s | \"SAFE!\" from 21.75 s; replay prompt from 22.75 s; cursor appears 24.9 s |",
       "| — | take1 | 31.4 s → | second run: never used |",
       "| — | take2 | 0.0 → 4.6 s | Terminal with local path: never used. Take 2 (title card 4.8–8.3 s) is no longer used in this cut |", "",
       "Cutting note: re-time each clip to constant 30 fps without frame interpolation, then check its first and last frames against these points. No narration line mentions a frame rate.", "",
       "## ClaudeTitleOutro and bookend_check (read 2026-11-28, toolkit 3a6d3979)", "",
       "- `runtime/remotion/src/scenes/ClaudeTitleOutro.tsx` line 19: `const HANDLE = '@NikBearBrown';`, rendered at lines 97–105 under the comment \"Handle — HARDCODED to @NikBearBrown per OUTRO-LOCK.md\". The props schema (lines 26–36) has no `handle`, so `metadata.channel_title` cannot change what is drawn.",
       "- Same file, lines 8–15: \"for claude-liam / @NikBearBrown reels ONLY\" and \"Audio is Liam reading the title + \\\"At Nik Bear Brown\\\" (no jingle, OUTRO-LOCK.md §Voice)\". It also always draws the Claude mascot (import line 5, drawn line 115).",
       "- Therefore it is **not used**. My closing card is `BEND`, a plain `ClaudeVerdictArtifact`.",
       "- `runtime/scripts/bookend_check.py`: `metadata.bookend_exempt` may skip `cold-open`, `bvdt`, `bhtf` (lines 20–25, declared here). The OUTRO check is never exempt (line 18): it requires a beat `BOUT` or a `ClaudeTitleOutro` (lines 206–213) whose `handle` prop equals `metadata.channel_title` (default `@NikBearBrown`, lines 62, 93). With no BOUT this sheet **fails** that check. It is read-only (reads `beat_sheet.json` only), and no `art` or runtime script calls it; only skill docs (show-tell, lecture, tldr, cc-explainer) name it.",
       "- Note: even a BOUT with `handle: \"@kirangowda3101\"` would pass bookend_check while the rendered card still showed `@NikBearBrown`, because the component ignores the prop.", "",
       "## Other A7 components with hard-coded instructor text", "",
       "- `GodotDevWorkbench.tsx` line 73, `GodotDesignFigure.tsx` line 45 and `GodotDesignBoard.tsx` line 61 each draw a literal `@NikBearBrown` in the bottom-right corner. A7 used the first two for its code panels and figures. So \"code panels as in A7\" and \"no instructor elements anywhere\" conflict. This draft uses `ClaudeVerdictArtifact` for every card and repo artifact: it draws its `brandLabel` only when one is set (lines 70, 76) and none is set here.",
       "- Trade-off: `ClaudeVerdictArtifact` numbers its lines 1, 2, 3 … by list position, and uses a sans font, not a code font. The numbers are not file line numbers; the source line numbers are in each card's title.", "",
       "## godot-gamedev check (read-only, without clips or audio)", "",
       "See the summary in the session report; recorded here as well:",
       "- `./art godot-gamedev --check REEL --game GODOT` runs `skills/make/godot-gamedev/scripts/verify_gamedev.py` (read-only). It requires `REEL/gamedev-evidence.json` (inventory of every file under `--game` with SHA-256, components, excerpts). This folder has no such file, so the check fails at that step. Writing one was outside this task.",
       "- Even with a ledger, it requires at least one excerpt (`No source excerpts`), and an excerpt must be shown by a `GodotDevWorkbench` beat's `props.code` (lines 54–68), which is the component that hard-codes `@NikBearBrown`. With no GodotDevWorkbench beat, the check cannot pass as written.",
       "- Excerpt paths must be inside `--game` (the `godot/` folder), so TEST-REPORT.md, launch.sh, FRICTIONAL.md and git output can never be excerpts there; only files such as `godot/project.godot` can.", "",
       "## Open questions and [UNVERIFIED] items", "",
       "1. **Outro gate (open question):** bookend_check's OUTRO rule will fail (above). Not worked around.",
       "2. **Panels (open question):** use `GodotDevWorkbench` for repo artifacts (as A7, passes the gamedev excerpt rule for `godot/` files, but shows `@NikBearBrown`), or keep `ClaudeVerdictArtifact` (no handle, but the gamedev check cannot pass)?",
       "3. **[UNVERIFIED]** That `art run` / `art final` render `ClaudeVerdictArtifact` outside the BVDT position, and accept a sheet with no BOUT. A7 used it only as BVDT.",
       "4. **[UNVERIFIED]** That metadata fields A7 set for the claude-liam brand (`brand`, `in_for_bear`, `folderLabel`, `greeting`), omitted here, are not required by `art run`.",
       "5. **Tag a8:** does not exist at render time; it will be created after the final commit. BEND states it in the future tense (\"Submission tag: a8 (to be created after the final commit)\"); confirm with `git rev-parse a8` after tagging.",
       "6. **[UNVERIFIED] Pronunciation:** \"N E S\", \"World one-one\", \"GDScript\", \"Godot 4.7\", \"a7\", \"a8\", \"walker jellyhop kiran g\" need a whisper check.",
       "7. **Cursor:** take 1 shows the cursor from 24.9 s; B16 ends at 24.80 s. Other used ranges showed no cursor on the contact sheets; not checked frame by frame.",
       "8. **Long card:** B14 (risk and response) runs about 16 s; it could be split if it reads slowly. B04 is now split into B04a and B04b.",
              "9. **Verbatim rule (2026-11-28):** every line on a repo-artifact card (B07, B08, B09, B10, B14, B15) is exact text from its cited source, shortened only by cuts marked …; B14 line 3 is pitch/PROJECT-BRIEF.md line 29 at f34dd20; B10 line 4 is a cut of PROJECT-BRIEF.md line 19 at f34dd20.",
       "10. **Beat ids:** the split beats are `B04A` and `B04B`, not `B04a`/`B04b`: `build_safety.validate_project` (brutalist.art `runtime/scripts/build_safety.py` line 180) refuses any id not matching `[A-Z][A-Z0-9_]*` (pilot: `[remotion] REFUSED: Unsafe or duplicate beat_id: 'B04a'`).",
       "",
       "## Pilot build, 2026-11-28 (B01, B04A, BEND in `_pilot/`)",
       "",
       "- B01: cut from take 1 1.20–7.10 s → 177 frames + 65 labelled held frames = 8.067 s, 3840×2160, 30 fps CFR (`_pilot/media/B01.mp4`). Kokoro 7.36 s (estimate 8.4 s).",
       "- B04A: `ClaudeVerdictArtifact` rendered, 10.100 s (`_pilot/media/B04A.mp4`). Kokoro 8.49 s (estimate 10.4 s). No handle on screen.",
       "- BEND: `ClaudeVerdictArtifact` rendered, 6.900 s for a 6.867 s beat (`_pilot/media/BEND.mp4`). Kokoro 5.25 s (estimate 4.4 s). No handle on screen.",
       "- `art final` on the pilot: GATE T PASS (advisory: B04A narration recites its card); compiled all three beats; then **REFUSED by GATE V**: `underfill` MAJOR on B04A (39–40% of the safe area) and BEND (34%), minimum 55%. B01 passed its label-contrast regions. No master was written.",
       "- Must change before a full build: every `ClaudeVerdictArtifact` card fails underfill as drafted; B04A narration should discuss rather than recite its card; the footage crop keeps the window's rounded bottom corners. Run 2 below addresses all three.",
       "",
       "## Pilot run 2, 2026-11-28 (run 1 kept in `_pilot_run1/`)",
       "",
       "- Settings: `lectureLayout: true` on B04A and BEND (pilot-only prop via `make_pilot_sheet.py --prop`); B04A narration reworded (same claims); footage crop `1226:690:27:66`. No waiver, no Remotion upgrade.",
       "- Kokoro: B01 7.36 s, B04A 8.09 s, BEND 5.25 s. Beats: B01 8.067 s (177 + 65 held frames), B04A 9.700 s, BEND 6.867 s; master 24.633 s.",
       "- GATE T: PASS (B01 SKIP \"no video\"; §8.10 B04A 0.50, BEND 0.57, no advisory). GATE V: 6 frames, 0 BLOCKER, 0 MAJOR; card fill 76.0% at 50% and 85% (measured with final_frame_check's own functions); B01 label regions pass.",
       "- `art final` wrote `_pilot/exports/landscape/jellyhop-a8-pitch-pilot.mp4` (3840×2160, 30 fps, AAC 48 kHz stereo, 24.633 s), receipt `ready`, SHA-256 e5fbe1edfa3ef617a62d953d0436c7b02fc8df4aae13f813826d592be25036dc. Advisory SKIN LINT: B01 not a ClaudeComposerAsk cold open; BEND not a ClaudeTitleOutro.",
       "- `lectureLayout` shows two lines per page and pages through the beat: cards with 3–6 lines (B02, B05, B08, B09, B10, B13–B15) will show 2–3 pages.",
       ""]
with open(os.path.join(OUT, "SHOTLIST.md"), "w") as f:
    f.write("\n".join(md))
print("beats", len(beats), "total", total)
for r in rows: print(r["bid"], r["dur"], r["type"], "|", r["idea"])
