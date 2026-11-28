# FRICTIONAL — A8 Final Project Pitch Film

## 2026-11-27

- Decided to pitch Jelly Hop rather than start something new. Starting point is tag `a7` (`57ce3c1`).
- Brutalist: `git pull` in `~/Documents/brutalist.art` was blocked by a local change to `runtime/remotion/package-lock.json`. Restored that file with `git restore`, then pulled successfully from `6a8380ae` to `3a6d3979`. The update added the `show-tell` and `godot-trailer` skills.
- Ran `./setup --install` after the toolkit update changed its dependencies. Manim upgraded from 0.18.1 to 0.20.1, but the readiness check still reported Manim beats as blocked.
- Manim failed while importing SciPy's `cKDTree` with a NumPy binary incompatibility error. After upgrading SciPy from 1.13.1 to 1.18.1, the Manim readiness check passed.
- Manim equation beats remain blocked because LaTeX and dvisvgm are unavailable. The pitch does not need equation beats, so I left this unresolved.
- pip reported dependency conflicts involving tensorflow, streamlit and gensim in my Anaconda base environment. I did not resolve or test those packages. The toolkit readiness check now passes for the features needed for this film.

## 2026-11-28

- Made a disposable copy of tag `a7` for capture: `git archive a7 godot` extracted to `~/Documents/jellyhop-a8-film-work/run-copy-a7/` (outside the repo), so running Godot could not change repo files.
- Godot `4.7.2.stable.official.ed1daf0bf` (Homebrew). A git archive has no import cache, so I imported headless first (`godot --headless --path ... --import`); it finished without errors. Godot reported the device as Apple M4.
- Chose manual play plus macOS screen recording (Cmd+Shift+5) instead of a scripted Movie Maker driver, because the A7 driver only covers plate 1 and a route through all five forks did not exist. Both takes are me playing the game launched directly from the disposable `a7` copy using `godot --path`, at 1280×788; they say nothing about frame rate.
- Take 1 (`Screen Recording 2026-11-28 at 12.08.21 AM.mov`): fork strikes, dodges, the pause screen with controls, the dome and "SAFE!". It started on the pause screen, so the intro and title card were missing.
- Take 2 (`Screen Recording 2026-11-28 at 12.14.38 AM.mov`): started recording before launching the game, so the intro pan and title card are captured. Its first seconds show my Terminal and must be trimmed.
- I deleted take 1 by mistake and restored it from the Trash with Put Back. Its hash matches the copy I had already uploaded for review.
- SHA-256: take 1 `04ab7cb0d966832ee8ed1177d967209dcd4ff095f1906d374d7a2f76de655541`; take 2 `ed10dd888dfa20cc1cf628c184f7b36bee2b087d956986bba7f7eb130d27305e`.
- The handout forbids using the instructor's name, persona or credit line. I checked the Brutalist scene components with grep: `ClaudeTitleOutro.tsx` hard-codes the handle `@NikBearBrown` (line 19, no prop to override it), and its header comment describes the intended audio as "At Nik Bear Brown" (line 14); `GodotDevWorkbench.tsx` (line 73), `GodotDesignFigure.tsx` (line 45) and `GodotDesignBoard.tsx` (line 61) each draw a literal "@NikBearBrown".
- Decision: use none of those components. Cards and repo excerpts use `ClaudeVerdictArtifact` with no brand label, and the film closes on my own plain card instead of the `ClaudeTitleOutro` outro beat.
- Consequence: two toolkit checks cannot pass without those components. `./art godot-gamedev --check` needs a code excerpt shown through `GodotDevWorkbench`, and `bookend_check.py` needs a `ClaudeTitleOutro` outro beat. I will still run both and include their reports. I did not patch the toolkit to get around them. The rendering checks (visual QC, type check, export receipt) still have to pass.

## 2026-11-28 (continued)

- **Pilot, run 1.** Claude Code built a three-beat pilot (B01 footage, B04A card, BEND card) in `film/_pilot/`. `art final` refused it at GATE V: the two cards filled only 34–40% of the safe area (minimum 55%, "underfill"). I did not allow a waiver.
- **Pilot, run 2.** With `lectureLayout: true` on `ClaudeVerdictArtifact`, both cards filled 76.0% and run 2 passed GATE T and GATE V, with a ready export receipt. I applied `lectureLayout` to all 15 cards.
- **Crop.** The first footage crop (`1272:714:4:66`) left the window's rounded bottom corners visible. Claude Code measured them in take 1 and changed the crop to `1226:690:27:66` (rows 66–755, title bar still excluded).
- **Why A7-style cards, not show-tell.** The handout recommends the show-tell format, but show-tell requires the instructor persona bookends. I based the sheet on the A7 godot-gamedev format instead, with `ClaudeVerdictArtifact` cards. Several evidence cards (B07–B10, B14, B15) show verbatim lines from my repository rather than minimal labels.
- **Verbatim rule.** Every line on a repo-artifact card must be exact text from its source at the cited commit or tag, shortened only with a visible "…". Claude Code wrote `tools/check_verbatim.py` to check this against `git show` and `git log` output. Checking found lines that were not verbatim and fixed them: the "a5: / a6: / a7:" prefixes on B08, B09 line 3, three B10 lines (two cuts without "…" and one constructed planned line), the paraphrased B14 risk lines (replaced by the brief's line 29) and B15 line 5. Final result: 22 of 22 lines pass.
- **Fonts and licences.**
  - The footage labels now use the toolkit's Lato Regular (SIL OFL 1.1) instead of the macOS system font.
  - The card font was observed, not assumed: Claude Code served the real card component in Remotion Studio, opened it in the pipeline's headless browser, and `CSS.getPlatformFontsForNode` reported EB Garamond (OFL 1.1) for all 12 tested text elements.
  - My installed Godot 4.7.2 reported the HUD font (`ThemeDB.fallback_font`) as Open Sans SemiBold, and its copyright table lists Open Sans under OFL-1.1.
  - Remotion's bundled licence lists individuals among free users; this is my individual student project.
  - Two details stay unconfirmed: the Open Sans match is by name only, from a headless probe; and EB Garamond was observed in Studio, not during the final render.
- **Narration respelling.** Kokoro read "Kiran" as "Curran" (phonemes /kˈɜːɹən/; whisper heard "Curran"). I respelled it "Keeran" in the spoken narration of B00 and BEND only; all on-screen text keeps "Kiran Gowda". B00 and BEND were re-voiced; whisper then heard "Kieran".
- **Listening check.** Whisper also flagged B05 ("reruns" heard as "runs") and a stray "The" after "clone" in B15. I listened to both: "reruns" is correct and B15 ends cleanly. Both were misrecognitions; no re-voicing.
- **Audio-file fallbacks.** Regenerating the sheet removed Kokoro's audio stamps from 17 beats. Before the fallback was added to `make_master.py`, Claude Code rebuilt the sheet as it was just before voicing; its SHA-256 matched the one recorded then (`1ee68fd1…abdff`), and all 17 beats' narration was identical to the text they were voiced from. Claude Code also added the same fallback to `make_clips.py` without being asked, because the four footage beats needed it, and reported it to me.
- **First full export.** 195.000 s, SHA-256 `f2fcbca1941eac82b40b5481ddcace10ac15e906239035505e2a09658bd94d1f`; GATE T PASS, GATE V 0 BLOCKER / 0 MAJOR. `bookend_check.py` (exit 2) and `./art godot-gamedev --check` (exit 1) failed as expected; outputs are in `film/_reports/`.
- **Label size and the generated-art notice.** I added the on-screen line "In-game art: SDXL-generated" to every footage frame. The pre-cut check then found B16's excerpt label ("take1 · 21.75–24.80 s · SAFE! at the dome") at 36 px, below the 1.9% floor (41.04 px). It has no descenders, and it was already in the first export: GATE T skips footage beats, and the earlier size-48 test only checked B01. I chose label size 58; all 24 label lines then passed (43–53 px). The first export and its receipt were moved, not deleted, to `film/exports/_superseded/` with their SHA-256 recorded.
- **Final export.** `~/Documents/jellyhop-a8-film-work/film/exports/landscape/jellyhop-a8-pitch.mp4`, 195.000 s, 27,369,688 bytes, SHA-256 `c6e1b5294398b87b35fef0775a7572afd7c615c15a66a71f4fc835cce0993d8b`. GATE T PASS, GATE V 0 BLOCKER / 0 MAJOR, receipt ready. The four clips' frame counts and the master audio were unchanged from the first export, and no card was re-rendered.
- **Watching.** I watched the first export in full with sound before the notice was added and found nothing to fix. After the rebuild I watched the final export with sound; it looked and sounded right.
- **Upload.** I uploaded the final export (`jellyhop-a8-pitch.mp4`, the SHA-256 above) to YouTube as unlisted: https://youtu.be/vnDYyR-HFhI. YouTube re-encodes uploads and its player shows 3:16; the checksum is of the file I uploaded, not YouTube's copy.
- **Reviewer access test.** In a signed-out incognito window on my laptop, YouTube asked me to "Sign in to confirm you're not a bot", even after the visibility showed Unlisted. On my phone, using mobile data instead of Wi-Fi, the link played. I kept the video unlisted rather than public.
