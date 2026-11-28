# SOURCES — Jelly Hop: Fork From Above — Final Project Pitch (A8 film)

Written by Claude Code on 2026-11-28 from the film folder's working copy, for Kiran to review before committing. Origins and tools for group (b) are taken only from Kiran's repository at tag `a7` (`57ce3c1`: SOURCES.md, ASSET-LOG.md, `godot/assets/art/CHAR-SCOOT-SHEET.ATTRIBUTION.md`); anything not recorded there would be marked [UNRESOLVED]; as of 2026-11-28 no item is. Details checked but not fully confirmed are listed under "Unconfirmed details" at the end.

## (a) Made for this film

| Asset | Origin | Tool and version | Terms |
|---|---|---|---|
| Narration (19 beats), Kiran's first-person script | Script written by Claude Code from Kiran's brief (`pitch/PROJECT-BRIEF.md` at `f34dd20`) and Kiran's decisions in this session; voiced by a synthetic voice | Kokoro-82M v1.0 (`kokoro-v1.0.onnx`, `voices-v1.0.bin`), kokoro-onnx 0.6.1, voice `am_onyx`, local, no cost | Model weights Apache License 2.0; kokoro-onnx MIT (as recorded in the repository's SOURCES.md at a7) |
| 15 text cards | Text from `beat_sheet.json`; repo-artifact lines verbatim from Kiran's repository | `ClaudeVerdictArtifact` Remotion component from the Brutalist toolkit (`~/Documents/brutalist.art`, commit `3a6d3979`), Remotion 4.0.535, rendered with Playwright's headless Chromium shell (`chromium_headless_shell-1234`) | Toolkit: course-provided toolkit (github.com/nikbearbrown/brutalist.art), used as the assignment instructs; no licence file in the checkout. Remotion: Free License, on the basis that this is Kiran's individual student project (see "Remotion licence" below) — resolved |
| Card typeface | EB Garamond Regular (PostScript name `EBGaramond-Regular`), observed in the rendered card (see "Card typeface: how it was observed" below). The CSS stack is `"Tiempos Text", "EB Garamond", Georgia, "Times New Roman", serif` (`runtime/remotion/src/tokens/claude.ts` line 32); the font comes from `~/Library/Fonts/EBGaramond-Regular.ttf`, byte-identical (SHA-256 `d5baed6e48bf4c99a770e6edc86ddaf67942bb1850491ed54f94d5c2c213531e`) to the toolkit's `runtime/fonts/EB_Garamond/static/EBGaramond-Regular.ttf`. Limitation: observed in Remotion Studio using the pipeline's headless browser, not during the final render | — | SIL Open Font License 1.1, Copyright 2017 The EB Garamond Project Authors (`brutalist.art/runtime/fonts/EB_Garamond/OFL.txt`) |
| Footage clips (B01, B03, B06, B16) | Kiran's screen recording, take 1 (`Screen Recording 2026-11-28 at 12.08.21 AM.mov`, SHA-256 `04ab7cb0d966832ee8ed1177d967209dcd4ff095f1906d374d7a2f76de655541`), Kiran playing the game at tag a7 | macOS screen recording (Cmd+Shift+5); cut by `tools/make_clips.py` with ffmpeg (crop `1226:690:27:66`, Lanczos to 3840×2160, constant 30 fps, audio dropped) | Kiran's own recording |
| Footage labels | Text from `beat_sheet.json` | Pillow (`tools/make_clips.py`), drawing with Lato Regular at size 58 (`SIZE = 58` in `make_clips.py`; final), bundled with the toolkit, `brutalist.art/runtime/remotion/public/fonts/Lato-Regular.ttf` (switched from SFNS on 2026-11-28; size 48 → 58 on 2026-11-28 because a line with no descenders measured 36 px at 48). Three lines on every footage frame: the capture label, the on-screen notice "In-game art: SDXL-generated", and the excerpt or "Held frame" line. Test frames, first and held frame of B01, B03, B06 and B16 (`_stills/labels_sdxl_58/` (film working folder, outside the repo)): all 24 lines 43–53 px of drawn text (at least 1.9% of the 2160 px frame), one line each, no overlap | SIL Open Font License 1.1, Copyright (c) 2010-2014 by tyPoland Lukasz Dziedzic, Reserved Font Name "Lato" (`Lato-OFL.txt` beside the font) |
| Master audio, timing | Kokoro narration only | `tools/make_master.py` (ffmpeg) | — |
| Final assembly and quality gates | — | `./art final` (Brutalist toolkit `3a6d3979`) | Course-provided toolkit (github.com/nikbearbrown/brutalist.art), used as the assignment instructs; no licence file in the checkout |
| Scripts in `film/tools/` | Written by Claude Code in this session at Kiran's request | Python 3 | — |

No image, video or music generation model is used for this film.

## (b) In the recorded game footage (tag a7)

| Seen in the footage | File(s) at a7 | Origin and tool, as recorded at a7 | Terms (as recorded) |
|---|---|---|---|
| The jelly character in every pose | `godot/assets/art/CHAR-ANTIC, BORED, CELEBRATE, FALL, IDLE, LAND, RESPAWN, RISE, SCOOT-A, SCOOT-B, SPLAT, WORRY .png` | Kiran Gowda's A2 artwork, generated locally with Stable Diffusion XL Base 1.0 (`sd_xl_base_1.0_f16.ckpt`, `sdxl_vae_v1.0_f16.ckpt`) in Draw Things 26.0924.0: CHAR-REF image to image from Kiran's approved guide (`gen-inputs/char-ref-guide.png`), poses image to image from pose guides warped from CHAR-REF; cleanups with `tools/remove_specks.py`. CHAR-IDLE is a copy of CHAR-REF. (SOURCES.md, ASSET-LOG.md) | CreativeML Open RAIL++-M, dated 2023-07-26 |
| The scoot animation | `godot/assets/art/CHAR-SCOOT-SHEET.png` | SCOOT-A and SCOOT-B packed side by side, unchanged, by `godot/tools/make_scoot_sheet.gd` (written by Claude Code, run by Kiran) | As the poses (`CHAR-SCOOT-SHEET.ATTRIBUTION.md`; terms checked 2026-11-16) |
| The landing squash | Two regions of `godot/assets/art/CHAR-IDLE.png` in `player_visuals.tscn` | No new image (SOURCES.md, A7) | As the poses |
| Room wall | `godot/assets/art/ENV-ROOM.png` | SDXL Base 1.0 in Draw Things, text to image (try 3); resized by `tools/process_env.py` (ASSET-LOG.md, Batch 2) | CreativeML Open RAIL++-M |
| Table cloth | `godot/assets/art/ENV-TABLE.png` | SDXL Base 1.0, text to image (try 5); bottom band dropped, colours adjusted by `tools/process_env.py` | CreativeML Open RAIL++-M |
| Plates, sauce, forks, glass dome | `godot/assets/art/ENV-PLATE.png`, `ENV-SAUCE.png`, `ENV-FORK.png`, `ENV-DOME.png` | SDXL Base 1.0, image to image at 50% from guides drawn by Claude's script `tools/make_env_guides.py`; cut-outs, the dome transparency edit and the sauce highlight recolour by `tools/process_env.py` | CreativeML Open RAIL++-M |
| Fork warning tint | `godot/shaders/fork_warning.gdshader` (+ `godot/materials/fork_warning.tres`, driver in `fork.gd`) | Shader hand-written by Kiran; driver written by Claude Code (SOURCES.md, A5) | Kiran's own work |
| Fork shadows | `godot/features/fork/fork.gd` line 246 | Code-drawn polygon | — |
| Landing puff, dome glints | `godot/effects/land_puff.tscn`, `dome_glints.tscn` | Godot particles with scene-defined `GradientTexture2D` textures; scenes written by Claude Code, reviewed by Kiran; no image model (SOURCES.md, A6) | — |
| HUD text and pause dimming | `godot/ui/hud.gd` | Code; text drawn with `ThemeDB.fallback_font`. No custom theme, default font or font override at a7. Godot 4.7.2 reports the fallback font as **Open Sans SemiBold** (see "HUD font: what Godot reported" below) | Godot's copyright table lists "Open Sans font", © 2020 The Open Sans Project Authors, licence OFL-1.1. Unconfirmed detail, not a blocker: the exact internal-file match was not confirmed (matched by name only; the probe ran headless) and was not investigated further |
| The game itself | `godot/` at tag a7 | Godot 4.7.2.stable.official.ed1daf0bf, GL Compatibility renderer; started from the walker-jumpman "First Steps" starter by Nik Bear Brown, commit `9387542` (SOURCES.md) | Starter licence: "none in the starter repository" (SOURCES.md) |

**On-screen notice.** Every frame of the four footage clips (B01, B03, B06, B16), held frames included, carries the burned-in line "In-game art: SDXL-generated" (added 2026-11-28). It refers to the game's image assets listed above: the jelly poses and the six environment images, all generated with SDXL Base 1.0 (ASSET-LOG.md and SOURCES.md at a7). The fork-warning shader, fork shadows, particles and HUD text in the same frames are code, not SDXL output.

Game audio (`godot/assets/audio/`: Stable Audio Open 1.0 and MusicGen-small, per SOURCES.md at a7) is **not** in the film: the clips are cut without audio and the final uses the narration master only (see PROMPTS.md).

## HUD font: what Godot reported

Checked on 2026-11-28 with the installed Godot `/opt/homebrew/bin/godot` (`--version`: `4.7.2.stable.official.ed1daf0bf`), in the disposable copy `~/Documents/jellyhop-a8-film-work/run-copy-a7/godot` only. Its `project.godot` and `ui/hud.gd` are byte-identical to tag a7 (SHA-256 prefixes `c0be287109e74f3f`, `cc6a38846070dc7e`).

- `project.godot` at a7 has no theme, font or `gui/` setting; `hud.gd` at a7 draws every string with `ThemeDB.fallback_font` (lines 14, 15, 18, 53) and sets no font override; the repository has no theme resource or font file under `godot/`.
- Probe script `font_probe.gd`, written by Claude Code into the disposable copy only (never into the repository). Command, from `~/Documents/jellyhop-a8-film-work/run-copy-a7`:
  `/opt/homebrew/bin/godot --headless --path godot --script res://font_probe.gd`
- Godot printed:
  - `GODOT 4.7.2-stable (official)`
  - `SETTING gui/theme/custom = ` (empty) and `SETTING gui/theme/custom_font = ` (empty)
  - `FALLBACK class=FontFile resource_path=''` (built in, not a project file)
  - `FALLBACK font_name='Open Sans SemiBold' style_name='SemiBold'`; `FONTFILE data_bytes=64100`
  - From `Engine.get_copyright_info()`, the entry whose name matches: `COPYRIGHT name='Open Sans font' files=["thirdparty/fonts/OpenSans*.woff2"] copyright=["2020, The Open Sans Project Authors"] license='OFL-1.1'`
  - From `Engine.get_license_info()`: `LICENSE 'OFL-1.1' first line: PREAMBLE` (the SIL Open Font License text)
- Unconfirmed detail (not a blocker, not investigated further): the exact internal-file match was not confirmed. The fallback font is linked to the "Open Sans font" copyright entry by name only, and the probe ran headless while take 1 was recorded from a windowed run.

## Card typeface: how it was observed

On 2026-11-28 the real `ClaudeVerdictArtifact` composition was served by `npx remotion studio src/index.ts --props=<card props> --no-open` (in `brutalist.art/runtime/remotion`, Remotion 4.0.535) with the props of B04A, B08 and B15 from `beat_sheet.json` (`lectureLayout: true`). Each page was opened in the pipeline's own browser, Playwright's `chromium_headless_shell-1234/chrome-headless-shell-mac-arm64/chrome-headless-shell` (the one `remotion_scenes.py` selects), and Chrome DevTools Protocol `CSS.getPlatformFontsForNode` was queried for the title, heading and first two lines of each card (12 text elements). Every element reported one platform font only: `{"familyName":"EB Garamond","postScriptName":"EBGaramond-Regular","isCustomFont":false}`, with all glyphs in that font (no fallback font for "—", "…", "·", "#" or backticks). The toolkit's git status was unchanged afterwards. The probe script (`card_font_probe.mjs`) stayed in Claude Code's scratchpad. Limitation: observed in Remotion Studio using the pipeline's headless browser, not during the final render (`remotion render`).

## Remotion licence

`runtime/remotion/node_modules/remotion/LICENSE.md` (Remotion 4.0.535) sets two tiers. The Free License covers individuals, for-profit organisations with up to 3 employees, non-profit or not-for-profit organisations, and anyone still evaluating Remotion before commercial use; it allows use "for the purpose of creating videos and images", commercial or not. Any other entity needs a paid Company License. It also forbids selling or relicensing a derivative of Remotion itself, and notes the terms change slightly in Remotion 5.0. This film is Kiran's individual student project, and the licence lists individuals among those who may use Remotion free of charge. Resolved on that basis (Kiran, 2026-11-28).

## Unconfirmed details (not blockers)

- **HUD font file:** Godot 4.7.2 reported the font as Open Sans SemiBold and lists "Open Sans font" under OFL-1.1, but the exact internal-file match was not confirmed (matched by name only; probe ran headless) and was not investigated further.
- **Card typeface:** EB Garamond was observed in Remotion Studio using the pipeline's headless browser, not during the final render.

## What Claude contributed

- **Claude Code** (Anthropic; in this repository, model Claude Opus 5.5 as shown in its session header) drafted `pitch/PROJECT-BRIEF.md` from my decisions; drafted the beat sheet and shot list, the film tools (`pitch/tools/`), FACTCHECK.md, PROMPTS.md and this file; ran the pilot and full builds and the checks; and drafted FRICTIONAL entries that I reviewed and appended. Its build steps and my prompts to it are in `pitch/BUILD-PROMPT.md`.
- **Claude in the claude.ai chat** helped me plan the steps, wrote the prompts I sent to Claude Code, and reviewed the outputs with me.
- **What I did (Kiran Gowda):** chose the project, the scope, the comparable game, the target role and every decision recorded in the brief; played and recorded the footage; checked and corrected the logs; listened to the narration; watched the film with sound; uploaded it and tested access.
