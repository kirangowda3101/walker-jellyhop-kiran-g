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
