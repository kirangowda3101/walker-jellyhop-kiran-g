# Jelly Hop: Fork From Above — final project pitch (A8)

**Kiran Gowda** · CSYE 7270, Assignment 8 · working title **"Jelly Hop: Fork From Above"**

- **Target role:** gameplay programmer. **Reader:** a lead engineer.
- **Film runtime:** 195.000 s (3:15).
- **Submission tag:** `a8`, placed on the commit that contains this file. Check with `git show a8 --stat`.

## The film

- **Link:** https://youtu.be/vnDYyR-HFhI (unlisted).
- **File:** `jellyhop-a8-pitch.mp4`, 3840×2160, 30 fps, H.264 with AAC 48 kHz stereo, 27,369,688 bytes.
- **SHA-256:** `c6e1b5294398b87b35fef0775a7572afd7c615c15a66a71f4fc835cce0993d8b`. This is the checksum of the file I uploaded. YouTube re-encodes uploads, so the file YouTube serves will not have this checksum.
- **Access test:** in a signed-out incognito window on my laptop, YouTube showed a "Sign in to confirm you're not a bot" challenge. On my phone, over mobile data, the link played. Limitation: I could not confirm playback in a signed-out laptop browser because of that challenge.
- The MP4 is not in this repository (no MP4 files in the repo; it is over 25 MB).

## Stack

- **Game:** Godot 4.7.2 (`4.7.2.stable.official.ed1daf0bf`), GL Compatibility renderer. A web export is planned, with macOS desktop as the fallback (see `PROJECT-BRIEF.md`).
- **Film:** footage from my own screen recording of the game at tag `a7`; cards, narration (local Kokoro `am_onyx` reading my first-person script) and assembly with the course-provided Brutalist toolkit (`3a6d3979`). Sources, tools and licences are in `SOURCES.md`.

## How to rebuild

See `BUILD-PROMPT.md`: section 6 lists every build command as run, with the folder each ran from; section 8, "How to rebuild", gives the prerequisites and the order.

## Gate results (final export)

- **GATE T (type check):** PASS, 19 beats, 0 FAILs (`reports/TYPECHECK.md`). One advisory, which does not block: B12's narration "recites the card".
- **GATE V (visual QC):** 38 frames sampled, 0 BLOCKER, 0 MAJOR (`reports/GATE-V-REPORT.md`, contact sheet `reports/GATE-V-contact_sheet.png`).
- **Export receipt:** status `ready`, SHA-256 matching the file (`reports/jellyhop-a8-pitch.verified.json`).
- **Fact check:** `factcheck_check.py` clean, 87 rows; `tools/check_verbatim.py` 22 of 22 verbatim lines pass.

Two toolkit checks fail. Their saved outputs, quoted exactly:

- `bookend_check.py` (`reports/bookend_check.txt`), exit 2:
  ```
  [bookend] BLOCKED — 1 failure(s) in jellyhop-a8-pitch:
    ✗ OUTRO (BOUT): no ClaudeTitleOutro beat — add beat_id=BOUT
  ```
  It failed because the film has no ClaudeTitleOutro BOUT beat.
- `./art godot-gamedev --check` (`reports/godot_gamedev_check.txt`), exit 1:
  ```
  Godot gamedev evidence FAIL: [Errno 2] No such file or directory: '/Users/kiran/Documents/jellyhop-a8-film-work/film/gamedev-evidence.json'
  ```
  It failed because `gamedev-evidence.json` (the check's source-evidence ledger) is missing.

Separately: code inspection with grep, logged in `FRICTIONAL.md` (2026-11-28), found that `ClaudeTitleOutro` and the `GodotDevWorkbench` gameplay code panel both hard-code the instructor's handle. The bookend check requires the first. The gamedev check requires at least one code excerpt shown through the second. I chose not to use either component, so neither check can pass for this film.

## What is in `pitch/`

| File | What it is |
|---|---|
| `README.md` | This file |
| `PROJECT-BRIEF.md` | The one-page project brief (seven questions; exists today / will exist) |
| `FRICTIONAL.md` | My dated log for A8 |
| `SOURCES.md` | Sources, tools, licences, AI contributions and my contributions |
| `BUILD-PROMPT.md` | How the film was built: tools, pilot, full-build commands as run, all my prompts verbatim, how to rebuild |
| `beat_sheet.json` | The final beat sheet (19 beats) |
| `SHOTLIST.md` | One row per beat: question, narration, visual, type, source and in/out times, on-screen label |
| `FACTCHECK.md` | Every narrated and on-screen claim with its source and verdict |
| `PROMPTS.md` | Generated and recorded media in the film, and where the prompts are recorded |
| `tools/` | The film's scripts (sheet generator, verbatim checker, clip cutter, master builder, pilot sheet, card stills) |
| `reports/` | GATE T and GATE V reports, the GATE V contact sheet, the export receipt, and the two failing check outputs |
