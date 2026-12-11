# Jelly Hop: Fork From Above

A small jelly cube left on a dinner table after a party hops across plates to reach a glass dessert dome. Giant forks strike from above, and a growing shadow warns before each strike. This repository holds the design, the generated assets with their full record, a playable Godot vertical slice, its tests, and a Brutalist explainer film about how it was made.

CSYE 7270, Assignment 2 · Kiran Gowda.

## Starting point and credit

The Godot project in `godot/` started from the **walker-jumpman "First Steps" starter by Nik Bear Brown** (https://github.com/nikbearbrown/walker-jumpman), commit `9387542`. It was imported unchanged in this repository's commit `d7f0c97`, so every later change to the starter is visible in git history. The movement model (fixed jump, coyote and buffer ticks, a held jump never re-jumps) comes from the starter. Full credits and licenses: [SOURCES.md](SOURCES.md).

## Engine

Godot **4.7.2.stable.official.ed1daf0bf**, GL Compatibility renderer, 1280×720 viewport, stretch mode `canvas_items`. Developed and tested on macOS 26.5.1 (Apple M4).

## Run it

**From the Godot editor:** open Godot 4.7.2, choose **Import**, select `godot/project.godot`, then press **Run Project** (F5). The main scene is `res://game/main.tscn`.

**From the command line (macOS):**

```sh
./walker-jumpman.command            # finds /Applications/Godot.app (or `godot` on PATH) and runs godot/
```

or directly:

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path godot
```

A fresh clone has no `.godot/` import cache (it is git-ignored). The editor builds it on first open. From the command line, run `Godot --headless --path godot --import` once first.

**Checks:** `bash tools/run_slice_checks.sh` runs the art and audio copy checks, the three headless suites, the screenshot capture and a launch test. The audio checks need the audio environment described in [SOURCES.md](SOURCES.md).

## Controls

| Action | Keys |
|---|---|
| Move | ← / → or A / D |
| Hop | Space, ↑ or W |
| Pause / resume | Esc |
| Mute all sound | M (toggle) |
| Mute music only | N (toggle) |
| Skip the intro pan / play again at the end | any key (it never also hops; M and N only mute) |

The game also pauses itself when its window loses focus.

## What the slice demonstrates

- **One level, the full core loop:** six plates, five forks with fixed, learnable cycles, spilled sauce in three gaps, and a glass dome as the goal.
- **Read the shadow, then commit:**
  - A code-drawn shadow grows on a plate before its fork strikes.
  - The metallic scrape (SFX-WARN) plays once as the fork over the jelly's current or next plate starts descending. This timing was changed after playtesting (commit `23ae39c`).
  - Music turns quieter and muffled while an on-screen shadow grows.
- **Wobbly and alive:** 12 generated poses (idle, bored, two scoot frames, crouch, rise, fall, land, worry, splat, re-form, celebrate), chosen each tick by `choose_pose()` in `godot/features/player/player.gd`.
- **Every splat teaches:** a fork or sauce splat, a camera shake on fork hits only, and a quick re-form on the last plate landed on. That plate's fork restarts at its safe window.
- **Intro and ending:** an intro pan from the dome back to the jelly (skippable), and a win slide into the dome with a replay prompt.
- **Sound:**
  - Six sound events (HOP, LAND, WARN, SPLAT-FORK, SPLAT-SAUCE, WIN) through one entry point, each called only from the code that represents its event.
  - A looping music track with state-driven changes.
  - Separate mute keys for all sound and for music only.
- **Tests:** headless suites that pass at the film's revision (mechanics 25/0, keyboard 12/0, slice 61/0, game audio 8/0), plus byte-identical checks of every game art and audio copy. They use scripted input and some fixtures; they are not playtests.

## Known limitations

From [TEST-REPORT.md](TEST-REPORT.md) §9:

- **One playtester (Kiran), one machine** (macOS 26.5.1, Apple M4). No other playtesters; Windows and Linux are untested. The fresh-copy check ran on the same Mac.
- **Automated checks and screenshots use scripted input, some with fixtures.** They test the logic, not how the game feels or sounds.
- **Not separately confirmed in Kiran's playtest notes:**
  - whether the face reads at 64 px at 100% zoom
  - the jelly's visibility against each surface beyond the screenshots
  - Scoot A's 2 px box near strikes
  - the camera look-ahead's feel on every plate
  - the shake's feel
- **The sounds' fit with their events** is in Kiran's words only ("Yeah it all looks good"). **The music seam** is judged by one listener.
- **Collision differs from the character sheet** in two places: the airborne crouch keeps the standing box, and the splat and re-form collider stays.
- **Godot crashed once (exit 139)** importing `MUS-LOOP.ogg`. It was not reproduced later; the cause is unknown.
- **Generating or checking audio** depends on an environment outside the repository (`~/Documents/jellyhop-audio-env`) and on the torchsde workaround in `tools/batch3_generate.py`.
- **Batch 2 prompts record:** the prompts file was restored after generation, because its commit attempt failed. That batch has no committed-before-generation prompt record (ASSET-LOG.md, FRICTIONAL.md).
- **Design differences:**
  - the SFX-WARN trigger differs from CHANGE-BRIEF.md by Kiran's decisions (recorded, not edited into CHANGE-BRIEF.md)
  - cups are not in the slice

## The film

A 4 min 28 s landscape 4K explainer, **"Jelly Hop: Fork From Above"**, made with the course's Brutalist `godot-gamedev` skill and the `walker` modifier.
- **Narration:** "Liam, in for Bear", local Kokoro voice.
- **Revision shown:** source revision **`7a48ea8`**.
- **What it covers:**
  - the asset trace for the jelly (design → prompt → raw SDXL output → edits → in-engine)
  - the SFX-WARN fix as cause and effect
  - every sound event in real play, including a labeled segment of the slice's own audio with no narration
  - the tests and their limits, a verdict, and a next step toward the full game
- **Footage:** all gameplay footage is scripted-input capture, labeled as such; none of it is a human playtest.
- **The no-narration segment's audio:** the skill strips gameplay audio by default. This segment's sound reaches the film through a premixed master built from the capture's own recorded engine audio; nothing is dubbed. Kiran chose this method without asking the course for theirs ([FACTCHECK.md](youtube/claude-liam-jelly-hop-gamedev/FACTCHECK.md)).

**Where the film file is:** the MP4 is not in git. It is submitted in the **Canvas submission ZIP**:

| Field | Value |
|---|---|
| Filename | `claude-liam-jelly-hop-gamedev.mp4` |
| SHA-256 | `e7cdb04c15af0e4106ac6da03f08eb52ef642decf95af2f1108ea4869480d817` |
| Format | 3840×2160, 30 fps, h264 + AAC, 267.6 s, 48.3 MB |

This follows the professor's two options for film storage, as relayed by the TA, Zuoyu Wang, on 2026-09-23: "1. YouTube 2. Zip the video together and upload to Canvas". Kiran chose option 2. To check a copy: `shasum -a 256 claude-liam-jelly-hop-gamedev.mp4`.

**The film's record** in [`youtube/claude-liam-jelly-hop-gamedev/`](youtube/claude-liam-jelly-hop-gamedev/):

- Beat sheet: [beat_sheet.json](youtube/claude-liam-jelly-hop-gamedev/beat_sheet.json)
- Script (narration and what is on screen): [SCRIPT.md](youtube/claude-liam-jelly-hop-gamedev/SCRIPT.md)
- Evidence ledger (hashed source files, code excerpts, code → result pairs): [gamedev-evidence.json](youtube/claude-liam-jelly-hop-gamedev/gamedev-evidence.json)
- Fact-check of every claim: [FACTCHECK.md](youtube/claude-liam-jelly-hop-gamedev/FACTCHECK.md)
- Capture method, disclosures and hashes: [CAPTURE.md](youtube/claude-liam-jelly-hop-gamedev/CAPTURE.md)
- Build log (commands and results, including failures and fixes): [BUILD-LOG.md](youtube/claude-liam-jelly-hop-gamedev/BUILD-LOG.md)
- Quality checks: [_qc/REPORT.md](youtube/claude-liam-jelly-hop-gamedev/_qc/REPORT.md), [TYPECHECK.md](youtube/claude-liam-jelly-hop-gamedev/TYPECHECK.md)
- Film file record: [MEDIA.md](youtube/claude-liam-jelly-hop-gamedev/MEDIA.md)
- Also: [COMPONENTS.md](youtube/claude-liam-jelly-hop-gamedev/COMPONENTS.md), [SHOTLIST.md](youtube/claude-liam-jelly-hop-gamedev/SHOTLIST.md), [SOURCES.md](youtube/claude-liam-jelly-hop-gamedev/SOURCES.md), [RIFF.md](youtube/claude-liam-jelly-hop-gamedev/RIFF.md), [PROMPTS.md](youtube/claude-liam-jelly-hop-gamedev/PROMPTS.md), [BUILD-PROMPT.md](youtube/claude-liam-jelly-hop-gamedev/BUILD-PROMPT.md)

## Where each document lives

| Document | What it holds |
|---|---|
| [CONCEPT.md](CONCEPT.md) | the game in two sentences, core loop, the four design pillars, art and audio direction |
| [STORYBOARD.md](STORYBOARD.md) | seven panels (`design/storyboard/`) and the decisions behind them |
| [CHARACTER-SHEET.md](CHARACTER-SHEET.md) | the jelly: poses, sizes, collision boxes, palette (`design/character/`) |
| [CHANGE-BRIEF.md](CHANGE-BRIEF.md) | what changes from the starter: assets, events, sound and music behavior |
| [SLICE-BRIEF.md](SLICE-BRIEF.md) | the build brief for the playable slice: controls, sound placeholders, checks |
| [ASSET-LOG.md](ASSET-LOG.md) | every image and audio generation: prompts, settings, raw outputs, edits, selections |
| [AUDIO-BRIEF.md](AUDIO-BRIEF.md) | the sound and music plan for Batch 3 |
| [TEST-REPORT.md](TEST-REPORT.md) | Kiran's playtest (sound on and muted), the fresh-copy check, comparisons, limitations |
| [FRICTIONAL.md](FRICTIONAL.md) | dated log of decisions, observations, edits and results |
| [SOURCES.md](SOURCES.md) | starter credit, models, tools, licenses, human and AI roles |
| [CLAUDE.md](CLAUDE.md) | working rules for Claude Code in this repository |
| `art/`, `audio/`, `gen-inputs/` | game-ready art and audio, generation guides and prompts |
| `godot/` | the playable slice; tests in `godot/tests/` |
| `evidence/` | test outputs, traces, screenshots and checksums |
| `tools/` | the scripts used for assets, copies and checks |

## Human and AI contributions

- **Kiran:** the design decisions, the image generation runs, the asset selections, the reviews and the playtesting.
- **Claude chat (claude.ai):** drafted documents and prompts, and wrote the Batch 1–2 processing and guide scripts in `tools/`, which Kiran ran (as credited in [SOURCES.md](SOURCES.md)).
- **Claude Code:** the implementation, the audio generation and the film production.
- **Models:**
  - Stable Diffusion XL Base 1.0: all art
    - **Plate, sauce, fork and dome:** image-to-image at 50% over guides drawn by Claude's script (`tools/make_env_guides.py`). They stay close to those guides: 4–19% of object pixels changed (ASSET-LOG.md, Batch 2).
    - **Room and table:** text-to-image.
    - **The jelly:** image-to-image from Kiran's approved guide (`gen-inputs/char-ref-guide.png`). Its other poses came from pose guides built from that accepted reference.
  - Stable Audio Open 1.0: the six sound effects
  - MusicGen-small: the music

  Details and licenses: [SOURCES.md](SOURCES.md).

---

## Assignment 3 — Three 3D assets (tag `a3`)

Added 2026-10-13. Everything above describes the Assignment 2 slice and is unchanged.

**What this assignment added:** three simple 3D assets for Jelly Hop, built in Blender by directing Claude Code through the Blender MCP, exported as `.glb`, and shown together in a small Godot 3D scene with a headless size check.

| Asset | Role in Jelly Hop | Size (W × D × H) | Triangles |
|---|---|---|---|
| Fork | The hazard that stabs down from above | 0.5 × 0.05 × 1.5 m | 72 |
| Dessert dome | The goal at the end of the level | 1 × 1 × 0.75 m | 266 |
| Biscuit platform | A stepping stone to jump onto (planned for future levels) | 2 × 1.5 × 0.25 m | 36 |

**Versions:** Godot 4.7.2.stable, Blender 5.2.2 LTS, MCP for Blender server 2.1.9 with add-on 1.8, on macOS (Apple Silicon). Full list in SOURCES.md.

**Where things are:**
- Blender sources: `blender/fork.blend`, `blender/dome.blend`, `blender/platform.blend`
- Code Claude Code ran in Blender: `tools/blender/build_fork.py`, `build_dome.py`, `build_platform.py` (a record of each MCP call in order; not tested as standalone scripts)
- Exported assets: `godot/assets/models/*.glb` and their `.import` files
- 3D scene: `godot/showcase/a3_assets.tscn`
- Check: `godot/tests/test_a3_assets.gd`; last run in `evidence/a3-assets-run.log` and `evidence/a3-assets-1791870366.json`
- A3 documents: the Assignment 3 sections of CHANGE-BRIEF.md, TEST-REPORT.md, FRICTIONAL.md and SOURCES.md, plus BLENDER-NOTES.md and `evidence/a3/`

**Open the scene:** run `godot -e --path godot`, then in the FileSystem panel open `showcase/a3_assets.tscn` and use Run Current Scene to see it through its camera.

**Run the check** (from the repository root, macOS; `timeout` is from Homebrew coreutils):

```
godot --headless --path godot --import
set -o pipefail
timeout 120 godot --headless --path godot --script res://tests/test_a3_assets.gd --fixed-fps 60 2>&1 | tee evidence/a3-assets-run.log
echo "exit: $?"
```

A pass is exit code 0, a summary line `A3 ASSET CHECKS: 36 checks / 0 failures`, and no ERROR lines. The check proves sizes, scale, orientation, triangle counts and floor contact in numbers only; it does not render anything (see TEST-REPORT.md, A3.7).

**Known limitations:** with the scene's single light and no environment, faces turned away from the light are pure black and hide colour and detail; the fork tips were not checked close up from below; a fresh run of `build_dome.py` recreates Claude Code's original dome colours, not my hand-edited ones; the assets are not yet in the 2D game. Full list in TEST-REPORT.md, A3.12.

**Final film:** [YouTube, unlisted](https://youtu.be/RBnJpG0Cnjc) · filename `claude-liam-jelly-hop-a3.mp4` · SHA-256 `10adb47d931ffa23d500f409658eee709397dcc48303ae61805a62aadfe599fc` (the SHA-256 is of the uploaded file, which YouTube re-encodes; record in [youtube/claude-liam-jelly-hop-a3/MEDIA.md](youtube/claude-liam-jelly-hop-a3/MEDIA.md))

## Assignment 5 — Shaders, materials and the Godot shading language (tag `a5`)

**Starting point:** tag `a3` (Assignment 4 was the Game Design Document, with no code layer). **Engine:** Godot 4.7.2.stable, **Compatibility** renderer (one Forward+ comparison run by command-line override; the project setting is unchanged).

**What A5 added**
- **Fork warning glow** (`godot/shaders/fork_warning.gdshader`, hand-written): while a fork is in its SHADOW phase its steel turns gradually toward candle amber, in step with its shadow, and snaps back when it strikes. Driven from `godot/features/fork/fork.gd`; each fork has its own material.
- **Table wood shader** (`godot/shaders/table_wood.gdshader`, hand-written): Poly Haven Dark Wood colour, roughness and normal maps, five Inspector controls in three groups. Two materials, a worn dinner table and a polished serving board, in `godot/showcase/a5_materials.tscn` (instances the A3 scene without changing it).
- **Hint experiment** (`godot/shaders/hint_experiment.gdshader`, hand-written; `godot/showcase/hint_experiment.tscn`): the same 3 × 1 grey strip read with and without `source_color`.
- **Godot's generated shader** (`godot/shaders/standard_generated.gdshader`) and my answers in `LANGUAGE-NOTES.md`.

**Run**
```bash
godot --headless --path godot --import   # on a fresh clone, run this TWICE: the first import segfaults (see limitations)
godot --headless --path godot --import
godot --path godot                        # play the game
godot --path godot res://showcase/a5_materials.tscn
godot --path godot res://showcase/hint_experiment.tscn
```
**Controls:** A / D move, Space hop (hold for higher), Esc pause.

**Tests** (always through the wrapper):
```bash
./scripts/run-test.sh test_game.gd 60          # 25 checks
./scripts/run-test.sh test_slice.gd 60         # 61 checks
./scripts/run-test.sh test_keyboard.gd 60      # 12 checks
./scripts/run-test.sh test_a3_assets.gd 60     # 36 checks
./scripts/run-test.sh test_fork_warning.gd 30  # 29 checks (also 60 and 144)
./scripts/run-test.sh test_materials.gd 60     # 108 checks
```

**A5 documents:** CHANGE-BRIEF.md (spec + Revisions 1–5), CLAUDE.md, AGENTS.md, godot/MATERIALS.md, LANGUAGE-NOTES.md, TEST-REPORT.md (A5 section), FRICTIONAL.md (A5 section), SOURCES.md (A5 section), `godot/assets/textures/dark_wood/ATTRIBUTION.md`, prompts in `prompts/`, agent transcripts in `sessions/`, evidence in `evidence/` and `logs/`.

**Known limitations** (details in TEST-REPORT.md A5.11)
- On a fresh clone the first headless `--import` segfaults on an A2 audio file (`SFX-WIN.ogg`); the second completes.
- On Compatibility, `source_color` on a texture shows no visible difference in the unshaded hint experiment (Forward+ matches my predictions).
- Under Sun-only lighting `roughness_scale` is subtle and `normal_strength` has no visible effect.
- `uv_scale` scales the `BoxMesh`'s own UVs, not a fixed number of repeats.

**Film:** https://youtu.be/CQfNguHdtJI (YouTube, unlisted; reviewer access checked in a private window). File `claude-liam-jelly-hop-a5.mp4`, 518.567 s, 3840 × 2160, SHA-256 `240e7409d3974cd49357e429564657ec6f6743fb5a9ad4daefb4aa547e34b237`. Game-source revision shown: 77a6d10. Film sources and QC: `youtube/claude-liam-jelly-hop-a5/` (MP4 kept out of git).

## Assignment 6 — particle effects (tag `a6`)

**Engine:** Godot 4.7.2.stable.official.ed1daf0bf, Compatibility renderer (the project's saved setting). The one Forward+ run in TEST-REPORT.md used a command-line override and changed no project setting.

**What A6 added**
- **Effect A, landing crumb puff** (`godot/effects/land_puff.tscn`, `GPUParticles2D`): a one-shot burst at the jelly's feet on every landing; one new instance per landing, freed when it finishes.
- **Effect B, dome sugar glints** (`godot/effects/dome_glints.tscn`, `GPUParticles2D`, box emission, additive): ambience over the dessert dome, on from scene load, stops emitting on a win and restarts on replay.
- `godot/effects/effects_driver.gd`, added to the session by one line in `godot/game/session.gd` `_ready()`. It reads game state and never writes it.
- Config and state tests for both effects, preview fixtures for both, four frame strips in `captures/`, the generated process shader `godot/shaders/particles_generated.gdshader` (not used by the game), and the cost script `godot/tests/cost_effects.gd`.

**Run**
```bash
godot --headless --path godot --import   # once on a fresh clone; in A5 the first import segfaulted and a second completed
godot --path godot                        # play the game
godot --path godot res://previews/land_puff_preview.tscn     # Effect A fixture
godot --path godot res://previews/dome_glints_preview.tscn   # Effect B fixture
```
**Capture a frame strip** (windowed, Movie Maker). `rN` is a placeholder: replace it with a new folder name, for example `r2`, so the committed strips in `r0` and `r1` are not overwritten.
```bash
mkdir -p captures/land_puff/rN && godot --path godot res://previews/land_puff_preview.tscn --write-movie "$PWD/captures/land_puff/rN/frame.png" --fixed-fps 30 --quit-after 60
mkdir -p captures/dome_glints/rN && godot --path godot res://previews/dome_glints_preview.tscn --write-movie "$PWD/captures/dome_glints/rN/frame.png" --fixed-fps 30 --quit-after 150
```

**Controls:** A / D or ← / → move; Space, ↑ or W hop; Esc pause; M mute all; N mute music; Enter skips the intro and, after a win, starts a replay (any key works once the replay prompt shows).

**Vsync debug key:** none. The assignment asks the README to list "controls (including the vsync debug key)", and the key is for an FPS comparison with vsync off ("FPS, if you compare it"). A6 added no vsync toggle and made no vsync-off FPS comparison (TEST-REPORT.md, "Price — GPU").

**Tests** (always through the wrapper):
```bash
./scripts/run-test.sh test_land_puff_config.gd 60     # 51 checks
./scripts/run-test.sh test_land_puff_state.gd 60      # 24 checks
./scripts/run-test.sh test_dome_glints_config.gd 60   # 45 checks
./scripts/run-test.sh test_dome_glints_state.gd 60    # 27 checks
./scripts/run-test.sh cost_effects.gd 60 300          # headless CPU price, 300 s timeout
./scripts/run-test.sh check_lifecycle_peak.gd 60      # validation of the cost script's lifecycle case
```
The earlier suites run as listed in the A5 section and match their baseline counts (TEST-REPORT.md, Assignment 6).

**A6 documents:** CHANGE-BRIEF.md (Version 1 and Revisions 1–2), CLAUDE.md, TUNING.md, TEST-REPORT.md (Assignment 6 section), FRICTIONAL.md (Assignment 6), SOURCES.md (Assignment 6), prompts and agent transcripts in `sessions/a6/` (four oversized transcripts as labelled excerpts), frame strips in `captures/`, evidence in `evidence/` and `logs/`.

**Known limitations** (details in TEST-REPORT.md and CLAUDE.md, Unconfirmed)
- GPU timing was unavailable on this Apple M4 in both the Compatibility renderer and a labelled Forward+ comparison, so the 0.25 ms GPU budgets are unverified.
- The headless CPU benchmark could not distinguish either effect from the effects-off baseline within the observed spread; that is not a zero-cost result.
- Not verified in play: Effect B's dome right after a replay, the real gameplay peak of landing puffs, and two puffs' crumbs visibly overlapping.
- Effect A's repeats looked the same to me in play, and Effect B's intended thinning after the stop (strip frame 85) was not seen in either strip.
- No vsync debug key and no vsync-off FPS comparison.

**Film:** https://youtu.be/Ss--gJ2vvqA (YouTube, unlisted; reviewer access checked in a private window on 2026-11-08). File `claude-liam-jelly-hop-a6.mp4`, 647.7 s, 3840 × 2160, 30 fps, SHA-256 `7c094ecaebacabaa84d2c93928b60dc8955f6cde2ef169983c23b8532197b0db`. Game-source revision shown: `8004dea`. Film sources and QC: `youtube/claude-liam-jelly-hop-a6/` (MP4, audio and the full session transcript kept out of git).

## Assignment 7 — animation (tag `a7`)

**Engine:** Godot 4.7.2.stable.official.ed1daf0bf, Compatibility renderer. Starting point: tag `a6` (`31b9e9e`).

**What A7 added**
- **`scoot`, a looping cycle:** two cells on a `Sprite2D` (`hframes = 2`) from `godot/assets/art/CHAR-SCOOT-SHEET.png`, held by one discrete `frame` track. 7 ticks per cell, 14 per cycle, synced to the player's `tick % 14`. Clip: `godot/animations/scoot.tres`. The sheet is packed from the A2 CHAR-SCOOT-A/B art by `godot/tools/make_scoot_sheet.gd`.
- **`land`, a one-shot cutout rig:** two `Sprite2D` slices of `CHAR-IDLE.png`, cut at row 622, under `LowerPivot` and `UpperPivot`, with three continuous tracks (`LowerPivot:scale`, `UpperPivot:position`, `UpperPivot:scale`). The keys are at frames 0, 2, 4 and 8 within the existing eight-tick LAND window. Clip: `godot/animations/land.tres` (r1 squash depth, CHANGE-BRIEF.md Revision 3).
- `godot/features/player/player_visuals.tscn`: both clips on one `AnimationPlayer` on the physics callback, hosted by `player.gd`. `player.gd` keeps its original pose selection, movement, input and collision code. It adds only the pose-to-visual mapping: which visual shows, the facing mirror, and play, seek, stop or pause.
- Behaviour pins, clip read-backs, structure, per-tick state and edge tests, an entry-order probe, mutation and capture scripts, two preview fixtures and frame strips in `captures/land/` and `captures/scoot/` (r0 and r1).

**Run**
```bash
godot --headless --path godot --import   # once on a fresh clone
godot --path godot                        # play the game
godot --path godot res://previews/land_preview.tscn    # LAND fixture: one hop on the starting plate, real game, scripted key events
godot --path godot res://previews/scoot_preview.tscn   # SCOOT fixture: scoot right, then left, on the starting plate
```
The previews send their own key events and quit when they finish. Do not press keys in their window, because real key events reach the game. To check them headless: `godot --headless --fixed-fps 30 --path godot res://previews/land_preview.tscn` and `godot --headless --fixed-fps 60 --path godot res://previews/scoot_preview.tscn`.

**Capture the frame strips** (windowed Movie Maker, from the repository root). `rN` is a placeholder: use a new name so that `r0` and `r1` stay intact. The script refuses to overwrite an existing capture.
```bash
bash sessions/a7/capture_strips.sh rN
```

**Controls:** unchanged from A6. A / D or ← / → move; Space, ↑ or W hop; Esc pause (both clips freeze with the game); M mute all; N mute music; Enter skips the intro and, after a win, starts a replay.

**Tests** (always through the wrapper; counts from the current logs):
```bash
./scripts/run-test.sh test_a7_pins.gd 60              # 31 checks; also 30 and 144 (PINDIGEST lines identical)
./scripts/run-test.sh test_a7_scoot_readback.gd 60    # 62 checks
./scripts/run-test.sh test_a7_land_readback.gd 60     # 135 checks
./scripts/run-test.sh test_a7_visual_structure.gd 60  # 29 checks
./scripts/run-test.sh test_a7_visual_state.gd 60      # 132 checks; also 30 and 144
./scripts/run-test.sh test_a7_edges.gd 60             # 397 checks; also 30 and 144
./scripts/run-test.sh probe_a7_entry_order.gd 60      # supplemental timing probe, not counted; also 30 and 144
bash sessions/a7/mutations.sh                         # M1-M3 mutations and the M4 fresh-cache import, in a temporary worktree
```
The 14 earlier counted runs are listed in CLAUDE.md, "Test commands". Their counts matched the A7 baseline after wiring (TEST-REPORT.md, A7).

**A7 documents:** CHANGE-BRIEF.md (Version 1 and Revisions 1–3), CLAUDE.md, TUNING.md (A7 entries), TEST-REPORT.md ("A7 baseline" and "A7"), FRICTIONAL.md (A7), SOURCES.md (Assignment 7), SUBMISSION.md, prompts and Claude Code transcripts in `sessions/a7/`, evidence in `evidence/a7-baseline/` and `evidence/a7-mutations/`, logs in `logs/`.

**Known limitations** (details in TEST-REPORT.md, A7)
- A pause during LAND followed by SCOOT on the first enabled tick is untested.
- The LAND resume after an override is kept in code but cannot be reached through real input, so it is not tested as a pass.
- Fresh-clone verification of `41297a2` passed all 26 counted runs, including the 14 baseline runs after r1. See `TEST-REPORT.md`.
- `capture_poses.gd` (supplemental) has not been run since wiring, so its changed LAND and SCOOT output is unobserved.
- Claude's strip readings are from unzoomed stills; the r1 change of about 1 px could not be confirmed that way. The 30 fps land strips do not capture the odd ticks.
- The frame strips are fixtures from the preview scenes, not gameplay captures.
- No vsync debug key was added in A7.

**Film:** https://youtu.be/psEwyakDqjA (YouTube, unlisted; reviewer access checked in a private window on 2026-11-18). File `claude-liam-jelly-hop-a7.mp4`, 622.967 s, 3840 × 2160, 30 fps, SHA-256 `deb57025203a194150e436b4ce198af71d85ad0b3b76bd7ded0b98dda71411ac` (the SHA-256 is of the uploaded file, which YouTube re-encodes). Game-source revision shown: `c1bbb13` (game source unchanged in the tagged commit). Film sources and QC: [`youtube/claude-liam-jelly-hop-a7/`](youtube/claude-liam-jelly-hop-a7/), file record in [MEDIA.md](youtube/claude-liam-jelly-hop-a7/MEDIA.md) (MP4, audio and the full session transcript kept out of git).

## Assignment 9 — teach one game-AI technique (tag `a9`, not yet tagged)

**Engine:** Godot 4.7.2.stable.official.ed1daf0bf, Compatibility renderer, physics at 60 ticks per second (stated in `godot/project.godot`). Starting point: tag `a8` (`0e349ea`). The contract is CHANGE-BRIEF.md, with Revisions 1 and 2; Revision 3 corrects its authorship note and Revision 4 gives the current objectives and exercise plan (both 2026-12-10, documentation only).

**What A9 added**
- **A reactive fork, a finite state machine:** Idle → Track → Telegraph → Stab → Retract → Idle, in `godot/features/fork/fork.gd` (`REACTIVE` mode; the fixed `CYCLE` mode is unchanged).
  - A fork tracks the jelly within 220 px.
  - It starts a 72-tick (1.2 s) Telegraph after 6 consecutive ticks with the jelly within 125 px of its centre.
  - Once the Telegraph starts, the attack is committed.
  - It strikes for 7 + 18 ticks, retracts for 17, then ignores the jelly for a 48-tick cooldown.
  - Every rule counts physics ticks. The tuning block is `AI_*` in `godot/game/slice_tuning.gd`.
- **Level 2** (`godot/game/level2.tscn`): six plates and four reactive forks, the same width as Level 1. Level 1 is unchanged, with fixed-cycle forks.
- **AI debug view** (`godot/features/fork/ai_debug_view.gd`), Level 2 only. It shows each fork's detection band (220 px) and strike band (125 px), its state and ticks in state, the aim count, the cooldown, and a line to the jelly while tracking.
- **Rule tests** `godot/tests/test_a9_*.gd` (R1–R11 and RR) and a CPU cost script, `godot/tests/cost_ai.gd`.
- **Teaching projects** `teach/starter/` and `teach/solution/`: three greybox exercises with automatic checks. Also `teach/DEBUGGING.md` (reviewed by Kiran, 2026-12-10) and `teach/LICENSE` (MIT).

**Play Level 2**
- **Directly:** open `godot/` in Godot 4.7.2, open `res://game/level2.tscn` and press **F6** (Run Current Scene). From a terminal: `godot --path godot res://game/level2.tscn`.
- **From Level 1:** finish Level 1 and wait for "press any key to play again", then press **L**. This shortcut is **not shown on screen**, by design: Level 1's win-screen text stays exactly as at a8, because an earlier test asserts it (CHANGE-BRIEF.md Revision 1). N still mutes the music, and every other key still replays Level 1.
- **F3** shows or hides the AI debug view, in Level 2 only. It never skips, pauses or restarts. In Level 1, F3 is an ordinary key, as at a8.
- The other controls are unchanged: A / D or ← / → move; Space, ↑ or W hop; Esc pause; M mute all; N mute music.

**Teaching projects** (`teach/`; exercise plan in CHANGE-BRIEF.md §5, current wording in Revision 4)
- Each is a standalone Godot 4.7 project. Open `teach/starter/project.godot` (or `teach/solution/project.godot`) in the editor.
- There is one scene per exercise: `ex1_detect/ex1_detect.tscn`, `ex2_commit/ex2_commit.tscn` and `ex3_recover/ex3_recover.tscn`. Use F6 on the open scene; A / D move the jelly and R restarts.
- The learner edits only `ex1_detect/ex1_your_code.gd`, `ex2_commit/ex2_your_code.gd` and `ex3_recover/ex3_your_code.gd`. The starter has stubs there; the solution has the answers.
- Exercises 2 and 3 start from a scripted scaffolding rig, not from detection code: a fixed rig in `ex2_commit/ex2_fork.gd` and `ex3_recover/ex3_fork.gd` (marked `SCRIPTED SCAFFOLDING - not part of the technique`, with a `scripted setup` tag on screen) takes the fork to Telegraph on a fixed schedule. Real detection is Exercise 1. An unfinished earlier exercise never blocks a later check.
- Check from the repository root:
  ```bash
  godot --headless --path teach/starter --import    # once per fresh clone; likewise teach/solution
  GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_detection.gd 60   # Exercise 1
  GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_telegraph.gd 60   # Exercise 2
  GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_recovery.gd 60    # Exercise 3
  ```
- Each check prints one PASS or FAIL line per assertion and a MESSAGE after each FAIL, and exits 1 on any failure.
- On the untouched starter every check fails, by design. On `teach/solution` every check passes.
- Logs: `logs/starter_<check>_60fps.log` and `logs/solution_<check>_60fps.log`.

**Tests**: the commands are in CLAUDE.md, "Project context (A9)"; the results are in TEST-REPORT.md, "A9".

**Known limitations**
- Kiran checked the game by eye in two gameplay passes (2026-12-10): the warning read clearly without the debug view, and the debug view matched the behaviour (TEST-REPORT.md, A9 human checks). These are one person's judgements, not a wider playtest.
- The cost result (≤ 0.0102 ms per fork per tick, budget 0.02 ms) is from headless runs on one machine (Apple M4) with a dummy renderer, so it covers CPU time only.
- The automated checks prove the tick-level behaviour, not that a learner understood it. One real learner (AN) worked Exercise 1 (8/8, with one hint); Exercises 2 and 3 have not been tried by a learner (sessions/a9/A9-TRYOUT-AN.md).
- `teach/TUTORIAL.md` (reviewed and approved by Kiran; substantial AI drafting assistance) was tested by one assisted fresh-clone walkthrough and one learner tryout, and revised after both; its explanatory wording was revised again later on 2026-12-10 (sessions 14–15, explanations written by Kiran; drafting history in SOURCES.md), and that revised text has not been tried by a learner; a wider group of learners has not used it.
- The L shortcut works only on Level 1's win screen. On Level 2's win screen, every key replays Level 2.

**Film:** https://youtu.be/Pre605xu2Gk (YouTube, unlisted; plays in a logged-out private window, checked 2026-12-10). File `claude-liam-jelly-hop-a9.mp4` (final render, not in git), SHA-256 `c698b365140c1569a9c3569432dec2e7c1beabeee13fe1caeab8f9550eae6873`; record in [youtube/claude-liam-jelly-hop-a9/CAPTURE.md](youtube/claude-liam-jelly-hop-a9/CAPTURE.md), "Session 12: greeting fix".
