# SOURCES — Jelly Hop: Fork From Above

Credits, models, tools, and terms for this project. The generation-by-generation record is in ASSET-LOG.md.

## Starting point

- **walker-jumpman** "First Steps" starter by Nik Bear Brown (https://github.com/nikbearbrown/walker-jumpman), commit `9387542`, imported unchanged into `godot/` (with its launcher, if present) in this repository's commit `d7f0c97`, so every later change to it is a visible diff. The starter's other documents were not imported. License file in the starter: none in the starter repository.

## Generative models

| Model | Version | Where it ran | License or terms | Used for |
|-------|---------|--------------|------------------|----------|
| Stable Diffusion XL Base, by Stability AI | 1.0 (`sd_xl_base_1.0_f16.ckpt`, with `sdxl_vae_v1.0_f16.ckpt`) | Locally on my MacBook Pro (Apple M4, 16 GB) in Draw Things 26.0924.0 | CreativeML Open RAIL++-M License, dated July 26, 2023: use and redistribution allowed, subject to its use-based restrictions | CHAR-REF, the 12 gameplay poses (Batch 1), and the six environment assets (Batch 2); see ASSET-LOG.md |
| Stable Audio Open 1.0, by Stability AI (`stabilityai/stable-audio-open-1.0`) | Hugging Face revision `f21265c1e2710b3bd2386596943f0007f55f802e`, run through diffusers 0.40.0 (`StableAudioPipeline`) | Locally on my MacBook Pro (Apple M4, 16 GB), on its GPU (MPS) | Stability AI Community License: free for research and non-commercial use; limited commercial use under US $1M annual revenue with registration. Gated download; I accepted the license on Hugging Face | The six sound effects (Batch 3); see ASSET-LOG.md |
| MusicGen-small, by Meta (`facebook/musicgen-small`, 300M parameters) | Hugging Face revision `4c8334b02c6ec4e8664a91979669a501ec497792`, run through transformers 5.18.0 | Locally on the same Mac, on its GPU (MPS) | Model weights CC-BY-NC 4.0 (non-commercial only); code MIT. Acceptable for coursework | MUS-LOOP (Batch 3); see ASSET-LOG.md |
| Kokoro-82M, by hexgrad (https://huggingface.co/hexgrad/Kokoro-82M) | v1.0, run through kokoro-onnx 0.6.1 with `kokoro-v1.0.onnx` and `voices-v1.0.bin` from the brutalist.art toolkit; voice `am_onyx` ("Liam, in for Bear") | Locally on my MacBook Pro (Apple M4), inside the brutalist.art toolkit (Claude Code ran it for the film) | Model weights: Apache License 2.0 (model card tag "license: apache-2.0"); kokoro-onnx runtime: MIT | The explainer film's narration only (`youtube/claude-liam-jelly-hop-gamedev/`). A named synthetic voice, not a clone of a real person |

## Tools

- **Godot** `4.7.2.stable.official.ed1daf0bf` (engine for the slice).
- **Draw Things** 26.0924.0 (260924.0), free macOS app. Local generation only; no Draw Things+ subscription, cloud compute, or in-app purchases used.
- **Python scripts in `tools/`,** written by Claude at my request and run by me: `make_storyboard_svgs.py` (storyboard sketches), `make_character_svgs.py` (character sheet images), `check_64px.py` (readability check at game size), `remove_specks.py` (the logged speck cleanups), `make_pose_guide.py` and `make_pose_guides.py` (pose guides warped from CHAR-REF), `make_env_guides.py` (the four environment guides), `process_env.py` (magenta cut-outs, the dome transparency edit, the table seam, the room resize, guide comparison), `batch2_review.py` (Batch 2 review images and contrast numbers). Shell scripts `batch1_*.sh` and `batch2_*.sh` run each batch's steps.
- **macOS built-ins:** `qlmanage` (SVG to PNG), `sips` (thumbnails), `shasum` (checksums).
- **Audio environment (Batch 3):** a Python 3.13.5 virtual environment outside the repository (`~/Documents/jellyhop-audio-env`, from Homebrew's Python).
  - **Libraries:** torch 2.14.1, torchaudio, diffusers 0.40.0, transformers 5.18.0, accelerate 1.15.0, torchsde 0.2.6 (needed by Stable Audio Open's default sampler), huggingface_hub 1.33.0, soundfile 0.14.0 with libsndfile 1.2.2 (WAV and OGG Vorbis), numpy 2.5.3, pyloudnorm 0.2.0 (ITU-R BS.1770 loudness), librosa 1.0.0 (beat tracking), matplotlib (waveform sheet).
  - **Licenses:** each library's is as published by its project.
  - **Downloads:** model files were downloaded to the Hugging Face cache (`~/.cache/huggingface`), not to the repository. The Hugging Face login is mine; the token is not in the repository or any log.
- **Batch 3 scripts in `tools/`,** written by Claude Code at my request:
  - `batch3_generate.py` (generation and the generation log, including the torchsde workaround);
  - `batch3_listening.py` (listening sheet and waveform contact sheet);
  - `batch3_compare.py` (loudness-matched comparison copies, outside the repo);
  - `batch3_process.py` (the planned edits for the game);
  - `check_game_audio.py`, `copy_game_audio.sh` and `batch3_swap.sh` (game audio checks, the byte-identical copy, one-command take swap);
  - `godot/tests/trace_audio.gd` (sound-call traces).

## Collaborators and AI assistance

- **Claude** (Anthropic, used through the claude.ai chat): checked the design against the assignment, asked design questions, drafted documents and prompts from my decisions, wrote the scripts above, and pointed out issues in outputs. Claude does not generate images or audio; its SVG drawings are design references, not generated assets. The environment guides drawn by Claude's script were inputs to SDXL at 50% strength, and the accepted plate, sauce, fork, and dome stay close to them (measured in ASSET-LOG.md, Batch 2).
- **Claude Code** (Anthropic): builds the slice in this repository from SLICE-BRIEF.md under the rules in CLAUDE.md (from 2026-10-02).
  - In Batch 3 (from AUDIO-BRIEF.md) it set up the audio environment, found and worked around the torchsde failure, and ran both models.
  - It wrote the Batch 3 scripts and checks, made the listening sheet and comparison copies, processed and wired in my selections, and traced the sound calls.
  - It drafted the Batch 3 logs from my decisions. It does not choose takes: every selection is mine.
- **Claude chat (claude.ai) in Batch 3:** recommended Stable Audio Open 1.0 for the sound effects and MusicGen-small for the music after checking their licenses (I chose them); drafted gen-inputs/batch3-audio-prompts.md (prompts, seeds, settings, planned edits), AUDIO-BRIEF.md and tools/audio_prompts_commit.sh, which I reviewed and committed before generation; guided the Hugging Face license and login steps; made one mistake: an unpinned install upgraded huggingface_hub to 2.1.1 in my conda base environment, which it then restored to 0.36.2 (outside the repository and the audio environment); recommended processing all 21 takes for an equal-loudness comparison, and offered the in-game leveling and SFX-WARN trigger options, which I decided; drafted the Claude Code prompts I pasted, carrying my decisions and notes word for word.
- **Me (Kiran):** every design decision and reason, every accept and reject decision, all generation runs, edits, and commits.
  - Batch 3 exception: Claude Code ran the audio generation and processing on my Mac, after my go-ahead. The selections, the leveling and trigger decisions, and the commits are mine.
- No other collaborators so far.

## Rights and responsible use

- No prompt or reference names a living artist, a copyrighted character, or a brand, and no existing music or recordings are used.
- Images fed to the model: my approved design (`gen-inputs/char-ref-guide.png`); pose guides built from the accepted CHAR-REF (`gen-inputs/pose-guide-*.png`); and four environment guides drawn by Claude's script `tools/make_env_guides.py` (`gen-inputs/ENV-*-guide.png`). No outside images.
- No real person's voice is cloned or imitated.
- Batch 3: no audio prompt names an artist, a band, a song, a brand, or a real person's voice (`gen-inputs/batch3-audio-prompts.md`). No existing recordings or music were used as inputs. Both audio models ran from text prompts only.
- No API keys or account credentials are stored in this repository.

---

## Assignment 3 — 3D assets

Added 2026-10-13. The Assignment 2 sections above are unchanged.

### Starting point

The same Jelly Hop repository (`walker-jellyhop-kiran-g`) and Godot project as Assignment 2. Assignment 3 adds three 3D assets, their Blender sources and build scripts, a 3D showcase scene and a headless check.

### Tools and versions

| Tool | Version | Used for |
|---|---|---|
| Blender | 5.2.2 LTS, macOS arm64 | Building the three assets; my hand edit |
| Khronos glTF Blender I/O (built into Blender) | v5.2.40 | Exporting `.glb` files (+Y Up, default) |
| MCP for Blender server (`mcp-for-blender`) | 2.1.9, run with `uvx` | Letting Claude Code drive my open Blender session |
| MCP for Blender add-on (`blender_mcp.py`) | 1.8 | The Blender side of the MCP connection, on 127.0.0.1:9876 |
| uv | 0.13.0 (Homebrew) | Running the MCP server |
| Homebrew | 7.0.6 | Installing uv and coreutils |
| GNU coreutils | 9.12 (Homebrew) | `timeout` for the headless check |
| Godot | 4.7.2.stable.official.ed1daf0bf | Import, showcase scene, headless check |
| Claude Code | 2.1.288 (Opus 5.5) | Writing and running the Blender code, scene and check |

The MCP project is the community "MCP for Blender" named in the syllabus (website mcp-for-blender.com; add-on maintainer listed as Siddharth Ahuja). I installed it with the assignment's manual steps, not the one-line installer. `DISABLE_TELEMETRY=true` was set for the server, "Allow Telemetry" was left unticked in the add-on, and I declined the server's "Contribute session data" request. Note: the add-on's own text says that with telemetry off it still sends minimal anonymous usage data (tool names, success/failure, duration; no prompts or code); I could not verify whether the server setting stops that.

Claude Code access: I logged in with `/login` using my Northeastern premium Claude access. (The session header showed "Opus 5.5 · API Usage Billing".)

### Geometry, materials and rights

- All geometry was built inside my own Blender session from Blender's basic shapes (cubes, a cylinder, UV spheres), by Python that Claude Code ran through the MCP's `execute_blender_code`, after I approved each plan and each call. The exact code is in `tools/blender/build_fork.py`, `build_dome.py` and `build_platform.py`.
- No downloaded models and no AI-generated meshes. Poly Haven, Sketchfab, Poly Pizza, Hyper3D Rodin, Hunyuan3D and Tripo were all off (the add-on's API-key fields were left empty, and `get_addon_status` reported every library and generator off), and `generate_3d`, `search_assets` and `import_asset` were never called.
- Colours: Fork_Silver and the original dome colours were chosen by Claude Code; I changed all three dome colours by hand (TEST-REPORT A3.10). Platform_Biscuit #B8752A was chosen by Claude Code and approved by me; Platform_Cream reuses my hand-edited dome cream, #F9DEA2. No external colour or material sources.
- Nothing paid was used. No credentials are in the repository; the MCP registration lives in `~/.claude.json`, outside the repo.

### AI assistance and my contributions

- **Claude Code** proposed each asset's part sizes, segment counts and materials, wrote and ran all `execute_blender_code` calls, wrote `godot/showcase/a3_assets.tscn` and `godot/tests/test_a3_assets.gd`, and ran the check.
- **Claude (claude.ai chat)** guided me step by step, checked plans and numbers with me, and organised my notes and reports into these documents. It did not run anything on my machine.
- **Me:** chose the three assets, the jelly scale and every size, origin, look and budget in the brief; wrote the interface notes; ran every install, export, import and git command; approved, modified or rejected each plan and call (details in FRICTIONAL.md); made the hand edit to the dome colours; and did all the human checks in Blender and Godot.

### Collaborators

None.

### The A3 explainer film

- **Workflow:** the course-provided Brutalist `godot-gamedev` skill with the `walker` modifier (local brutalist.art checkout at commit 6a8380a, not modified), with Remotion scenes.
- **Narration:** Kokoro-82M (kokoro-onnx, Apache-2.0), voice `am_onyx` ("Liam, in for Bear"), run locally at no cost. A local faster-whisper model was used only to check the corrected B05 narration.
- **Pictures:** my own session screenshots from `evidence/a3/screenshots/` (some cropped, none retouched), code excerpts from my repository, and the headless check log. No downloaded or generated images or video.
- **Made by:** Claude Code (2.1.296, logged in with my Northeastern Claude Enterprise access) in an unattended run on 2026-10-13, then rebuilt after my script review. Script, beat sheet, figures and narration are AI-made; my contributions are the rules for the run, the script review and correction, and watching the final export. Details: FRICTIONAL.md (2026-10-13, the explainer film) and `youtube/claude-liam-jelly-hop-a3/BUILD-LOG.md`.
- **Final film:** `claude-liam-jelly-hop-a3.mp4`, SHA-256 `10adb47d931ffa23d500f409658eee709397dcc48303ae61805a62aadfe599fc`, on YouTube, unlisted: https://youtu.be/RBnJpG0Cnjc (not in git).

## Assignment 5 — sources, tools and AI contributions

**Textures**
- **Dark Wood**, Poly Haven, https://polyhaven.com/a/dark_wood. Authors: Dario Barresi (baking), Dimitrios Savva (photography), Rico Cilliers (tiling). Licence CC0, checked 2026-10-27. 2K PNG, unmodified; full credits and SHA-256s in `godot/assets/textures/dark_wood/ATTRIBUTION.md`. Normal convention used: OpenGL (`_nor_gl`); `_nor_dx` kept only to calibrate the curl check.
- **Hint strip** (`godot/assets/textures/hint_strip/hint_strip_3x1.png`, greys 64/128/192): written by code, `godot/tools/make_hint_strip.gd`. No generative image model was used in A5.

**Tools**
- Godot 4.7.2.stable.official.ed1daf0bf (Compatibility renderer; one Forward+ comparison run by command-line override).
- Claude Code 2.1.309 through my Northeastern access, run with `claude -p`, scoped tools and kept transcripts in `sessions/`. Nothing paid.
- Claude (claude.ai chat), used as a step-by-step guide throughout A5.
- Python 3 with Pillow for pixel measurements; macOS screenshot for the one OS-screenshot comparison.

**Written by me (hand-written)**
- `godot/shaders/fork_warning.gdshader`, `table_wood.gdshader`, `hint_experiment.gdshader`. No agent edited them (`git diff godot/shaders/` empty after every session).
- LANGUAGE-NOTES.md answers; CHANGE-BRIEF.md decisions and revisions; the materials and scenes made in the editor; every human check.

**Generated by Godot**
- `godot/shaders/standard_generated.gdshader`: the editor's Convert to ShaderMaterial output, saved unedited.

**Written by Claude Code (agent), reviewed by me**
- CLAUDE.md draft (session 1; my review in dda6bd9).
- The driver in `godot/features/fork/fork.gd`, `godot/materials/fork_warning.tres`, `godot/tests/test_fork_warning.gd` (sessions 2b–2d, from my approved plan).
- `godot/MATERIALS.md` and `godot/tests/test_materials.gd` (session 3; my corrections in 07106ef).

**Written by Claude (chat), run and checked by me**
- `godot/tests/probe_headless.gd`, `godot/tests/calibrate_normal_check.gd`, `godot/tools/make_hint_strip.gd`, `godot/tools/capture_a5.gd`, `godot/tools/capture_shared.gd`.
- File text of `godot/showcase/hint_experiment.tscn` and `godot/scratch/standard_scratch.tscn`, opened and saved by me in the editor.
- Wording drafts of AGENTS.md, CHANGE-BRIEF.md, TEST-REPORT.md and FRICTIONAL.md from my decisions and our record; the blend options and strength table I chose from.

**Copied verbatim from the course handout**
- `godot/tests/normal_map_check.gd` (the curl check); prompts 1, 2 and 3 in `prompts/` (with my additions labelled).


## Assignment 6 — particle effects: sources, tools and AI contributions

**Starting point**
- The same game, Jelly Hop: Fork From Above, continued from tag `a5` (`339507d`). No change of game.

**Textures**
- **Crumb texture (Effect A, land puff):** a `GradientTexture2D` defined inside `godot/effects/land_puff.tscn` (sub-resource at line 7, used at line 65): 16 × 16, radial, cream core to dark brown rim. Written as scene-file data, so it is code, not an image file.
- **Glint texture (Effect B, dome glints):** a `GradientTexture2D` defined inside `godot/effects/dome_glints.tscn` (sub-resource at line 7, used at line 56): 32 × 32, radial, white to transparent.
- No texture in A6 was sourced or generated by an image model, so no separate third-party texture credits are needed for these two scene-defined textures, and there is no generative model to record. The colours and sizes come from my brief (CHANGE-BRIEF.md, Version 1).

**Tools**
- Godot 4.7.2.stable.official.ed1daf0bf (Compatibility renderer; one Forward+ comparison run by command-line override, `project.godot` unchanged); Movie Maker mode for the four frame strips.
- Claude Code through my Northeastern access, run with `claude -p`, scoped tools and kept transcripts in `sessions/a6/`; four oversized transcripts committed as labelled excerpts. Nothing paid. Local CLI version at the time of this credits update: `2.1.309 (Claude Code)`.
- Claude Code version recorded in the committed A6 session transcripts: `2.1.309` (session-1, session-2, session-3a, session-3b, session-3c, session-4b, session-4c, session-5, session-6a, session-6b, session-6c, session-7b, session-8, session-8b, session-8c).
- Claude (claude.ai chat), used as a step-by-step guide throughout A6.
- Python 3 for the transcript excerpts, run summaries and review edits; macOS screenshots for the Visual Profiler evidence.

**Written by me**
- CHANGE-BRIEF.md decisions and both revisions; every verdict in TUNING.md; every in-play check and both mutations in TEST-REPORT.md; the process-shader line references and settings split; FRICTIONAL.md's A6 entries; my review edits to CLAUDE.md.
- I started all four Movie Maker captures (`captures/land_puff/r0`, `r1`; `captures/dome_glints/r0`, `r1`).

**Generated by Godot**
- `godot/shaders/particles_generated.gdshader`: the editor's Convert to ShaderMaterial output from a copy of LandPuff's process material, saved unedited and not used by the game.
- The `.uid` files for the A6 scripts, written by the editor.

**Written by Claude Code (agent), reviewed by me**
- CLAUDE.md draft and `sessions/a6/probe/probe.gd` (session 1; my review in `47ebc6f`).
- `godot/effects/land_puff.tscn`, `godot/tests/test_land_puff_config.gd`, `godot/previews/land_puff_preview.tscn` and `.gd` (session 2).
- `godot/effects/effects_driver.gd` and the one added line in `godot/game/session.gd` (session 3b), with the Effect B part added in session 6b; `godot/tests/test_land_puff_state.gd` (session 3c).
- `godot/effects/dome_glints.tscn`, `godot/tests/test_dome_glints_config.gd`, `godot/previews/dome_glints_preview.tscn` and `.gd` (session 5); `godot/tests/test_dome_glints_state.gd` (session 6c).
- The approved tuning edits to both effect scenes and their config tests (sessions 4c and 7b).
- `godot/tests/cost_effects.gd` (sessions 8, 8b and 8c).

**Written by Claude (chat), run and checked by me**
- `sessions/a6/probe/probe2.gd` and `godot/tests/check_lifecycle_peak.gd`.
- Uncommitted helper scripts I ran: the transcript-excerpt script, the run-summary scripts and the review-edit scripts.
- Wording drafts of CHANGE-BRIEF.md, TUNING.md and TEST-REPORT.md sections from my decisions and words; my CLAUDE.md review edits; checks of FRICTIONAL.md against the record. The full split is in FRICTIONAL.md, "Who did what (A6)".

**From the course handout**
- `scripts/run-test.sh` (the A6 wrapper), copied verbatim.
- Prompts `sessions/a6/prompt-1.txt`, `prompt-2.txt` and `prompt-3.txt` are the course prompts verbatim. `prompt-4a`, `4d`, `5`, `6a`, `7a`, `7c` and `8` are course prompts adapted with the effect names, my observations and a few added sentences. The approval prompts (`3b`, `3c`, `4b`, `4c`, `6b`, `6c`, `7b`, `8b`, `8c`) are mine, drafted with Claude in chat.

**Collaborators**
- None. A6 is individual work.

## Assignment 7 — animation: sources, tools and AI contributions

Drafted by the agent (Claude Code, `sessions/a7/session-8.jsonl`) from the commits, CHANGE-BRIEF.md and Kiran's notes, for Kiran to check.

**Starting point**
- The same game, Jelly Hop: Fork From Above, continued from tag `a6` (`31b9e9e`). No change of game.

**Art**
- **Scoot sheet**, `godot/assets/art/CHAR-SCOOT-SHEET.png` (2048 × 1024 RGBA, SHA-256 `30b0ab635693477205cb9611160dcafd735a1f3e67ba7ffdb4fc3556eee04736`). It packs Kiran Gowda's A2 artwork `CHAR-SCOOT-A.png` (cell 0) and `CHAR-SCOOT-B.png` (cell 1) side by side, with no cropping, resizing or padding. That art was generated locally with Stable Diffusion XL Base 1.0, image to image, then cleaned and cut out (ASSET-LOG.md). The sheet was packed by `godot/tools/make_scoot_sheet.gd`, which reported 0 mismatched pixels per cell against its source. Credits, terms ([CreativeML Open RAIL++-M](https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0/blob/main/LICENSE.md), dated 2023-07-26, checked 2026-11-16) and import settings are in `godot/assets/art/CHAR-SCOOT-SHEET.ATTRIBUTION.md`. The source PNGs are unchanged.
- **IDLE slices for the landing rig:** two `region_rect` views of the existing `godot/assets/art/CHAR-IDLE.png` (SHA-256 `2b5ef1aad00cddb51ca6b155bd9a14c343f0b923e0a00c356107c3d56fc08099`), rows 0–621 and 622–1023, set in `player_visuals.tscn`. No new image file was made, and the PNG is unchanged. CHAR-IDLE is Kiran's A2 CHAR-REF (commit `136721b`), from the same SDXL record and terms.
- No new generative-model output and no third-party art in A7.

**Tools**
- Godot 4.7.2.stable.official.ed1daf0bf (Compatibility renderer), headless for tests and windowed Movie Maker for the frame strips.
- Claude Code, run with `claude -p` and scoped tools. Every A7 prompt and transcript is in `sessions/a7/` (`prompt-*.txt`, `session-*.jsonl`). The transcripts record `claude_code_version` `2.1.325` in sessions 1b, 2, 3a, 3b, 4, 5a–5e, 6, 7a, 7b and 8. The failed first attempt, `session-1.jsonl` (expired login, no tool calls), records `2.1.309`.
- Claude (claude.ai chat), used as a guide during A7.
- `sessions/a7/launch.sh`, Kiran's launcher for the Claude Code sessions (`fc175e1`).

**Specified, measured, judged, approved, changed or rejected by Kiran**
- **Specified:** CHANGE-BRIEF.md Version 1 (`393292f`, written before any Claude Code session) and Revisions 1–3 (`128145c`, `ed4f64d`, `09ee716`): both clips, the 7-tick cells, the 2/2/4 landing timing, the cut at row 622, the keys and transitions, one writer per animated node, and the evidence plan.
- **Measured:** the existing landing in his `landing-r0` capture (last FALL 291, LAND 292–299, upright 300). The cut row: he rejected row 601 from the first scan because it caught the smile, and chose 622 inside the clear band (FRICTIONAL.md, A7 notes 2–3). The A7 baseline at `cb0e5e9` (`735b200`). The pin runs at 30, 60 and 144 and the pins Movie Maker check (`fe9a1f0`).
- **Reviewed and changed:** the CLAUDE.md draft (agent `290bc8d`, his review `ffac0d8`). The sheet's first import, where he changed `mipmaps/generate` to `true` (`f42a67f`). The agent's baseline-only check count, which he corrected from 10 to 9.
- **Approved:** the Step 5 plan and its pause rule. Testing predicted failure 6. R1 (`play` + `seek(t, true)`) as the entry method; R2 and R3 failed his rule on entry ticks (`fc175e1`). The H3 hand-off fix and the agent's resume exclusion (Revision 2).
- **Ran:** the sheet tool, both read-backs, the mutations and fresh-cache import (`c19f966`), and the r0 and r1 captures (`76a158c`, `09ee716`).
- **Judged:** his r0 and r1 verdicts in TUNING.md, each written before Claude's reading. He chose the deeper r1 squash from his r0 verdict and kept r1.

**Written by Claude Code (agent), reviewed by Kiran** (session in brackets)
- CLAUDE.md draft (1b).
- `godot/tests/test_a7_pins.gd` (2).
- `godot/tools/make_scoot_sheet.gd` (3a).
- `godot/animations/scoot.tres`, `godot/features/player/player_visuals.tscn` and `godot/tests/test_a7_scoot_readback.gd` (3b).
- `godot/animations/land.tres`, the rig additions to `player_visuals.tscn` and `godot/tests/test_a7_land_readback.gd` (4).
- The read-only Step 5 plan (5a).
- `godot/tests/probe_a7_entry_order.gd` (5b; hand-off variants in 5d and 5e).
- `_update_visuals()` appended to `godot/features/player/player.gd`, `godot/tests/test_a7_visual_structure.gd` and `godot/tests/test_a7_visual_state.gd` (5c). The direct LAND → SCOOT seek fix (5e).
- `godot/tests/test_a7_edges.gd` and `sessions/a7/mutations.sh` (6).
- `godot/previews/land_preview.tscn`/`.gd`, `godot/previews/scoot_preview.tscn`/`.gd` and `sessions/a7/capture_strips.sh` (7a).
- The r1 key edit to `land.tres` (Kiran's choice), the read-back expectations, Claude's r0 reading and r1 prediction in TUNING.md, and the run-name argument for `capture_strips.sh` (7b).
- These A7 sections of TUNING.md, TEST-REPORT.md, README.md, SOURCES.md, FRICTIONAL.md and SUBMISSION.md (8).

**Claude (chat)**
- The record shows that it drafted the A7 baseline commands, which Kiran ran (TEST-REPORT.md, "A7 baseline"). Kiran's notes say chat assistants "helped draft commands and organize the evidence", and that his FRICTIONAL notes were "organized with AI assistance". Any other chat contribution is not recorded in the repository.

Claude in chat (claude.ai) drafted the shell commands, guarded patches, Claude Code prompts and the launcher from my decisions, reviewed agent output with me, and organised my FRICTIONAL notes. Its mistakes I caught: a pixel-scan script that reported the smile's edge as the band start (row 601), a log copy without cp -p, an edit count of 18 that was 16, and a zsh array bug that stopped one commit block (caught by the block's own guard).

**From the course handout**
- `scripts/run-test.sh` (the A7 wrapper, `cb0e5e9`), used as provided.
- `sessions/a7/prompt-1.txt` is the handout's CLAUDE.md prompt, verbatim (`290bc8d`).

prompt-1 is the handout's Step 1 prompt verbatim; prompt-5a starts with the handout's Step 5 prompt verbatim plus my planning items; all other prompts were drafted in chat from my decisions, and I approved each before it ran.

**Collaborators**
- None. A7 is individual work. Claude assisted with implementation, testing, and documentation as recorded in `SOURCES.md`.

**A7 film.** Built by Claude Code (session 10; `sessions/a7/session-10-film.jsonl`, labelled excerpt; prompt `sessions/a7/prompt-10-film.txt` with its launch note) using the course-provided Brutalist godot-gamedev workflow with the walker modifier, run from `~/Documents/brutalist.art`. Narration: the local Kokoro text-to-speech voice "Liam" (no paid tools). Scripted captures came from a disposable copy of `c1bbb13`; preview captures are labelled as fixtures. I watched the full export with sound before posting it on YouTube (unlisted, https://youtu.be/psEwyakDqjA; reviewer access checked in a private window on 2026-11-18). Records: `youtube/claude-liam-jelly-hop-a7/`.

## Assignment 9 — game-AI technique and teaching projects: sources, tools and AI contributions

Drafted by Claude Code (session 04, `sessions/a9/04-review-cost-teach-evidence.jsonl`) from the A9 prompts, session logs, CHANGE-BRIEF.md and the commits, for Kiran to check. Status: **reviewed by Kiran, 2026-12-11** (Kiran confirmed in chat that the A9 SOURCES and TEST-REPORT sections are accurate).

**Starting point**
- The same game, Jelly Hop: Fork From Above, from tag `a8` (`0e349ea`).

**Tools**
- Godot 4.7.2.stable.official.ed1daf0bf, Compatibility renderer. Headless for every test, check and cost run.
- Claude Code, model `claude-opus-5-5`, `claude_code_version` `2.1.332`. Both values are recorded in every A9 transcript, `sessions/a9/01-*.jsonl` to `13-*.jsonl` (session 09 has none: prompt 09 was applied by session 10; rechecked in session 13). Sessions 14 and 15 record the model `claude-opus-5-5` (checked in session 15). Session 16 records the model `claude-opus-5-5` and `claude_code_version` `2.1.332` (checked in session 16, in its own transcript while it ran). The prompts are in `prompts/a9/01-*.md` to `16-*.md` (session 16 also has its driver script, `prompts/a9/16-finalize-and-audit.sh`); transcripts over ~1 MB are kept out of git and committed as labelled excerpts (`sessions/a9/*.excerpt.md`).
- Claude (claude.ai chat): drafted CHANGE-BRIEF.md §1, §4, §7 and the first three answers in §8 from Kiran's decisions (CHANGE-BRIEF.md, "Authorship").
- ChatGPT (chat; model not recorded in the repository): on 2026-12-10 it wrote reference drafts that Kiran read before supplying his revised wording, and it assembled the session 14 prompt packet (`prompts/a9/14-final-documentation-pass.md`).

**Assets**
- `teach/starter/` and `teach/solution/` use only code-drawn greybox shapes: `ColorRect` nodes and `_draw()` calls (`draw_rect`, `draw_circle`, `draw_line`, `draw_string` with Godot's built-in fallback font). They use no image, audio, font file or model, and no art from the game.
- No third-party assets and no new generative-model output in A9. Level 2 reuses the game's existing art.
- `teach/` is under the MIT licence, copyright 2026 Kiran Gowda (`teach/LICENSE`).

**Produced by AI**
- **Claude Code** (session in brackets; prompts in `prompts/a9/`):
  - the inspection, baseline and plan (01, `sessions/a9/01-report.md`);
  - the reactive fork state machine in `godot/features/fork/fork.gd`, the Level 2 build path in `godot/game/session.gd`, the A9 tuning block in `godot/game/slice_tuning.gd`, the explicit 60 Hz line in `godot/project.godot`, `godot/game/level2.tscn` and `godot/features/fork/ai_debug_view.gd` (03);
  - the rule tests `godot/tests/a9_base.gd` and `godot/tests/test_a9_*.gd` (03), and the `brief-values-pinned` check added to `a9_base.gd` (04);
  - the CLAUDE.md A9 drafts (03, `86dba3d`) and the A9 command update (04);
  - the cost script `godot/tests/cost_ai.gd` and its fixture `godot/tests/cost_ai_fixture.gd` (04);
  - both teaching projects, `teach/starter/` and `teach/solution/`, with their checks (04);
  - drafts of `teach/DEBUGGING.md`, `sessions/a9/frictional-notes.md`, `sessions/a9/04-outstanding.md`, and these A9 sections of TEST-REPORT.md, README.md and SOURCES.md (04).
- **Claude (claude.ai chat):** CHANGE-BRIEF.md §1, §4, §7 and the first three answers in §8. It also pointed out three separate pieces of code a learner could write (CHANGE-BRIEF.md, "Authorship").
- **ChatGPT (2026-12-10):** assistant-written reference drafts for the tutorial's conceptual paragraphs, the objectives, the exercise plan, the learner and progression text, the scaffolding rationale and four retrospective FRICTIONAL accounts; Kiran read them before writing his own passages, and ChatGPT assembled those passages into the session 14 prompt. **Claude Code (sessions 14–15)** inserted the passages into teach/TUTORIAL.md, teach/REPORT.md, FRICTIONAL.md and CHANGE-BRIEF.md Revisions 3 and 4, and updated these disclosures, SUBMISSION.md's draft summary and the checklist. Session 14 ended early (the transcript ends with `aborted_streaming`); session 15 finished from its edits and reran every check (labelled excerpt `sessions/a9/15-finish-and-rerun.excerpt.md`; the raw transcript, 1,613,355 bytes, stays git-ignored). **Claude Code (session 16, 2026-12-11;** prompt `prompts/a9/16-finalize-docs.md`, run by the driver script `prompts/a9/16-finalize-and-audit.sh`) applied the statuses Kiran approved in chat on 2026-12-11, made the session 15 excerpt and the rerun log index (`evidence/a9-session15-rerun/INDEX.md`), and wrote the commit manifest (`sessions/a9/16-commit-manifest.txt`). Its transcript, `sessions/a9/16-finalize-docs.jsonl`, is committed raw (716,073 bytes, below 1 MB).
- teach/TUTORIAL.md: structure and Mermaid state diagram drafted by Claude (claude.ai) from the session-06 tutorial packet; Kiran reviewed and approved the tutorial, whose prose and explanations received substantial AI drafting assistance from Claude (claude.ai chat) (corrected 2026-12-10; see the authorship correction below).

**Written or decided by Kiran**
- CHANGE-BRIEF.md §2 (the learner), §3 (learning objectives), §5 (exercise plan, including the three failure messages the checks print word for word), §6 (predicted learner challenges) and the last answer in §8: Kiran's decisions, with mixed wording (AI drafting assistance, reviewed and approved by Kiran). The brief's original "merged with no wording changes" claim is corrected by CHANGE-BRIEF.md Revision 3 (2026-12-10).
- The current objectives and exercise plan (CHANGE-BRIEF.md Revision 4, 2026-12-10), and the final passages in teach/TUTORIAL.md (audience and progression, objectives, the explanation paragraphs, the three exercise introductions and the challenge paragraph) and teach/REPORT.md (§1 learner and progression, §2.5 scaffolding rationale): written by Kiran on 2026-12-10, after the implementation and after he read ChatGPT's reference drafts; applied by Claude Code in sessions 14–15 without wording changes.
- The design decisions listed in CHANGE-BRIEF.md "Kiran's decisions" and "Kiran's review".
- Revision 1's decisions (`a145d36`, after the inspection session):
  - strike band 125 px;
  - L, not N, loads Level 2;
  - Level 1's win-screen text unchanged;
  - F3 in Level 2 only;
  - a test-only fixture for the cost;
  - the aim count includes the Idle → Track tick.
- Replacing `scripts/run-test.sh` with the A9 handout version (`565d257`).
- `teach/TUTORIAL.md`: reviewed and approved by Kiran, with substantial AI drafting assistance from Claude (claude.ai chat) (authorship correction 2026-12-10; `53db059`; revisions he approved in `3ce13e8`, `f335466` and `b99abde`). The tutorial's explanations, objectives and exercise descriptions were later replaced by Kiran's final passages (previous bullet); the structure, the Mermaid diagram, the worked example and the remaining reference text keep the Claude drafting history above. `teach/REPORT.md`: §1's learner and progression and §2.5's scaffolding rationale are written by Kiran (previous bullet), §1's objectives are Revision 4's, and §3's next step is Kiran's; the §2 analysis and the §3 tables were drafted by Claude Code from the records. Claude Code implemented the Exercise 2–3 replacement rigs; Kiran chose and approved them.

**Commercial-game claims (A9 film)** (added in session 06, 2026-12-09, after Kiran's decision 4; details and quotes in `youtube/claude-liam-jelly-hop-a9/sources.md`):
- Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R.", Game Developers Conference 2006. Read: pages 1–2 of https://pages.cs.wisc.edu/~dyer/cs540/handouts/gdc2006_orkin_jeff_fear.pdf (a course-handout copy). It supports one claim in the film: FSMs are common in commercial game AI, and F.E.A.R.'s characters use a three-state FSM with A* planning of action sequences on top (p. 1, p. 2).
- The committed telegraph is **our design choice** (CHANGE-BRIEF.md §1), not attributed to any game.
- Not used: the Dark Souls 3 blog analysis (dropped by Kiran's decision 4) and Isla's Halo 2 paper.

**Film narration quotations (A9):** the narration's "in Kiran's words" lines (the next step, K4's contributions statement, and the quoted gameplay judgements) had mixed wording: they come from Kiran's short answers in `sessions/a9/A9-HUMAN-RECORD.md`, drafted with AI assistance and reviewed and approved by him. Kiran chose to keep the existing film (SHA-256 c698b365140c1569a9c3569432dec2e7c1beabeee13fe1caeab8f9550eae6873) with this disclosure rather than re-render it. Kiran confirmed in chat on 2026-12-11 that the disclosure is saved in the YouTube description.

**Film tools (A9; final render 2026-12-10, re-rendered with the greeting fix):** Godot 4.7.2 Movie Maker for the scripted-input gameplay takes (`youtube/claude-liam-jelly-hop-a9/CAPTURE.md`); Manim Community 0.20.1 for the show-tell Explain drawings (`youtube/claude-liam-jelly-hop-a9/explain/`); the Brutalist `godot-waikthrough` (walker mode), `show-tell` and `your-turn` skill workflows; narration voiced locally with Kokoro `am_onyx` ($0.00); a local faster-whisper `base.en` transcript check (`youtube/claude-liam-jelly-hop-a9/tools/whisper_check.py`). Records: CAPTURE.md, "Session 11: final render" and "Session 12: greeting fix".

**Collaborators:** none. A9 is individual work, with AI assistance as recorded above.
- teach/TUTORIAL.md, Exercise 1 "Worked example: the first tick in the strike band": drafted by Claude (claude.ai) from Kiran's tryout notes (participant AN); approved by Kiran. Tryout notes consolidated from Kiran's reports and confirmed by him (sessions/a9/A9-TRYOUT-AN.md).


### Authorship correction (Kiran, 2026-12-10)
Earlier records described the explanations in teach/TUTORIAL.md as written by Kiran: the commit message of 53db059 ("teach/TUTORIAL.md (Kiran's explanations; ...)"), the earlier version of the TUTORIAL.md line above, checklist row 2.19, and a README limitation line. That was inaccurate. The tutorial prose and explanations received substantial AI drafting assistance from Claude (claude.ai chat); Kiran reviewed, corrected and approved them. The original logs and commit history are kept unchanged; this note and the corrected current lines supersede the earlier claims.

### Authorship correction 2 (2026-12-10, session 14)
The brief's "Authorship" section and earlier versions of this file said CHANGE-BRIEF.md §2, §3, §5, §6 and the last answer in §8 were written by Kiran and merged with no wording changes. Kiran confirmed their wording was mixed, with AI drafting assistance, and that he reviewed and approved it. CHANGE-BRIEF.md Revision 3 records this; the original brief text stays unchanged. The same applies to the narration answers, the gameplay records' wording and the next-step statement: the observations and decisions are Kiran's, the wording is mixed. Earlier credits stay as recorded: Claude Code for the implementation, tests, teaching projects, film and documentation drafts; Claude (claude.ai chat) for the brief sections, tutorial drafting, the worked example and other work listed above; ChatGPT for the 2026-12-10 reference drafts and the session 14 packet.


### Current documentation clarification (2026-12-11)
- Kiran supplied the final wording of the core explanation paragraphs, objectives and exercise descriptions after reading reference drafts. Claude Code inserted those passages in sessions 14–15. “Written by Kiran” credits those final supplied passages; it is not a claim that the whole package was unaided. Earlier drafting credits and correction notes remain as history.
- In the current correction, the first-tick worked example uses Kiran’s already supplied sentences about first-tick contact and enter/reset ordering, moved verbatim from the preceding explanation. The table’s drafting credit is retained. Commands, exact check messages, technical reference material and the Mermaid diagram retain their existing credits.
- Codex prepared the documentation-only corrections: factual evidence paths/statuses, this clarification, the verbatim sentence move and the recorded review confirmation. No game code, test code or media changed.
