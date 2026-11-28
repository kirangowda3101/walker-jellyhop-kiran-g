# FRICTIONAL — A8 Final Project Pitch Film

## 2026-11-27

- Decided to pitch Jelly Hop rather than start something new. Starting point is tag `a7` (`57ce3c1`).
- Brutalist: `git pull` in `~/Documents/brutalist.art` was blocked by a local change to `runtime/remotion/package-lock.json`. Restored that file with `git restore`, then pulled successfully from `6a8380ae` to `3a6d3979`. The update added the `show-tell` and `godot-trailer` skills.
- Ran `./setup --install` after the toolkit update changed its dependencies. Manim upgraded from 0.18.1 to 0.20.1, but the readiness check still reported Manim beats as blocked.
- Manim failed while importing SciPy's `cKDTree` with a NumPy binary incompatibility error. After upgrading SciPy from 1.13.1 to 1.18.1, the Manim readiness check passed.
- Manim equation beats remain blocked because LaTeX and dvisvgm are unavailable. The pitch does not need equation beats, so I left this unresolved.
- pip reported dependency conflicts involving tensorflow, streamlit and gensim in my Anaconda base environment. I did not resolve or test those packages. The toolkit readiness check now passes for the features needed for this film.
