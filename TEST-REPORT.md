# TEST-REPORT — Jelly Hop: Fork From Above

- **Source revision tested:** `23ae39c` (`23ae39ce6c84b683670640d6ef51502376896dbe`, on GitHub `kirangowda3101/walker-jellyhop-kiran-g`, branch `main`).
- **Changes since then:** this report and its evidence are committed after it, together with one fix to a check script (`tools/check_game_audio.py`, see §1). No game code or asset changed after `23ae39c`.
- **Engine:** Godot `4.7.2.stable.official.ed1daf0bf` (GL Compatibility renderer).
- **Machine:** macOS 26.5.1 (build 25F80), MacBook Pro, Apple M4, 16 GB, arm64.
- **Playtester:** Kiran only. There are no other playtesters.
- **Human playtest vs automated runs:** the human playtest is Kiran's (§4–§7, quoted word for word). Everything marked "automated" or "scripted" drives the game with scripted input or fixtures; none of it is a human playtest.
- **Date:** 2026-10-03.

## 1. Startup and controls (from a fresh copy)

Verified from a fresh clone of GitHub into a temporary folder outside the working repository. Full log: `evidence/test-fresh-copy.txt`, with the complete outputs in `evidence/test-fresh-*-full.txt`.

```
git clone https://github.com/kirangowda3101/walker-jellyhop-kiran-g.git <tmp>/fresh-clone      # exit 0; HEAD 23ae39c
cd <tmp>/fresh-clone
/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --import                   # exit 0
bash tools/run_slice_checks.sh                                                                 # see below
./walker-jumpman.command                                                                       # the game launches; closed after 8 s, no errors logged
```

- **The fresh copy has no `.godot` import cache.** That's expected (it is git-ignored); the import builds it.
- **First check run at `23ae39c`: STOPPED at the game audio checks.** 7 of 8 checks failed only on "process-log SHA match False"; every audio measurement passed (start 0 ms, peaks, loudness, loop on).
  - **Cause:** `tools/check_game_audio.py` looked up each file's processing record by the *absolute path* of the original working copy, which doesn't exist in a clone at another path.
  - **Fix (committed with this report):** look the record up by the repo-relative path `audio/game/<ID>.ogg`.
  - **Second run in the fresh copy,** with the fixed script copied in: `ALL SLICE CHECKS PASSED`:
    - art 18/18 and audio 7/7 copies byte-identical
    - game audio 8/0
    - mechanics 25/0
    - keyboard 12/0
    - slice 61/0
    - 7 screenshots at 1280 × 720
    - an 8 s launch with no errors
  - **Not a game bug,** but a real portability bug in a check; `23ae39c` as committed fails this check from a fresh copy.
- **Every asset the game loads is present** (tracked in git):
  - 18 PNG in `godot/assets/art/`: the 12 poses `CHAR-<POSE>.png` and the 6 environment images `ENV-ROOM/TABLE/PLATE/SAUCE/FORK/DOME`;
  - 7 OGG in `godot/assets/audio/`: the 6 sound effects and `MUS-LOOP`, with `MUS-LOOP.ogg.import` set to `loop=true`.
  - The art and audio copies are byte-identical to `art/game/` and `audio/game/`.
  - The largest tracked file is 0.85 MB; there are no MP3 or MP4 files.
- **Requirements for running the checks:** the Godot app at `/Applications/Godot.app`. The game-audio check also needs the Python environment `~/Documents/jellyhop-audio-env` (it is outside the repository). Playing the game needs only Godot.
- **Controls** (SLICE-BRIEF §6), checked by `godot/tests/test_keyboard.gd` with synthetic key events (12/0):

| Control | Keys | Check |
|---|---|---|
| Move | ← / → or A / D | `keyboard-move-d`, `-a`, `-right-arrow`, `-left-arrow` |
| Hop | Space, ↑ or W | `keyboard-jump-space`, `-up`, `-w` |
| Pause / resume | Esc | `escape-pause`, `escape-resume` |
| Skip intro / play again | any key (never hops or moves) | `any-key-start`, `any-key-replay`; slice `skip-key-no-hop-no-move-*`, `restart-key-no-hop-first-plate-reset` |
| Mute all / music only | M / N (never skip or restart) | `m-n-mute-only`; slice `mute-keys-do-not-skip`, `mute-changes-no-state` |

Kiran played the game from the Godot editor (F5) in the slice setup review (FRICTIONAL.md, 2026-10-03 slice entry), and played it again for the three Batch 3 auditions and this playtest.

## 2. Character against the sheet

`evidence/test-character-vs-sheet.png` puts each CHARACTER-SHEET pose (`design/character/poses.svg`, cropped from the sheet) beside the in-engine pose facing right and facing left.
- The in-engine screenshots are rendered by the game and captured by `godot/tests/capture_poses.gd`, at 4× zoom on plate 1. The active collision box is outlined in magenta by the capture script only.
- Single captures: `evidence/test-poses/<POSE>-R|L.png`; boxes: `evidence/test-poses/boxes.txt`. The image was built by `tools/test_report_images.py`.

- **Facing:** every pose flips for left (`flip_h` true facing left, false facing right). The jelly keeps facing the way it last moved (automated: `pose-flip-keeps-facing`).
- **Size and anchor (automated):** the resting cube is 64.2 × 63.8 px on screen (`pose-idle-size-64`), and the art's bottom is flush with the box bottom within 0.11 px (`pose-bottom-flush`).
- **Pose states (automated):**
  - `pose-hop-sequence` ANTIC → RISE → FALL → LAND → IDLE;
  - `pose-bored-after-delay` (4.0 s);
  - `pose-worry-overrides-bored`;
  - `pose-scoot-loop` (A and B);
  - `pose-splat`, `pose-respawn`, `pose-control-returns-idle`;
  - `win-dome-celebrate-prompt` (CELEBRATE).
- **The art is the accepted Batch 1 and 2 art.** The pose drift review against the sheet was done when it was accepted (ASSET-LOG.md, Batch 1); this comparison does not re-judge it.
- **Mismatches with the collision rules:**
  1. **Crouch (ANTIC) keeps the standing box** (52 × 58). The sheet gives the crouch the low box (52 × 44). In this build the crouch is a visual-only pose shown for the first 4 ticks after takeoff. With the low box in the air, the starter's low-ceiling check failed: the feet rose 48 px under a 40 px ceiling gap. So the code keeps the standing box, and the check was not changed. In the comparison the box reaches above the squashed art.
  2. **Splat and re-forming:** the sheet says "hits off". In the engine the collider stays the standing box (it keeps the body on the plate), and hits are off because hazards are not checked in the SPLAT and REFORM states (automated: `duplicate-death-ignored`, `twenty-retries`). The magenta box drawn over the flat splat is that collider, not a hit zone.
  3. **Scoot A:** the standing box sits about 2 px above the art, the sheet's own watch item (failure #14). It has not been playtested separately near strikes.
  4. **Stretched poses** (RISE, SCOOT-B, CELEBRATE) reach well above the standing box, as the sheet allows ("stretched poses reach further above it").

## 3. Storyboard against the slice

`evidence/test-storyboard-vs-slice.png` puts each STORYBOARD panel (`design/storyboard/*.svg`) beside the in-engine screenshot of the same moment (`evidence/slice-screens/`, rendered by `godot/tests/capture_slice.gd`). The setups are scripted; fixtures are listed in `evidence/slice-screens/captures.txt`.

| Panel | Same in the slice | Differences, and why |
|---|---|---|
| 1 Establishing (wide, high angle, design view) | title, "any key skips the intro", forks above the plates, shadows on plates 5 and 6, sauce in the gaps, the pan from the dome back to the jelly | **Eye level, not high angle.** STORYBOARD says the slice shows this as an eye-level side-view pan. **One frame can't show the whole table:** the screenshot is 35 % into the 4 s pan, so the jelly and the dome are not in it. **The forks are much larger** than drawn: Kiran's fork-reach decision, tines spanning the whole plate. |
| 2 Hop (medium, eye level) | stretched rising pose, next plate's fork raised, camera ahead of the jelly | **No speed lines or arrows** (storyboard notation). **The crouch is a 4-tick visual pose at takeoff** (§2), not visible in this frame. **The first gap is bare table, not sauce;** sauce is in gaps 2, 4 and 5 (a build default). |
| 3 Warning (close-up, low angle, design view) | worried pose, the shadow on the plate | **Medium, eye level** (STORYBOARD says so). **SFX-WARN timing:** the panel says the scrape plays "as the shadow starts". After Kiran's second audition it plays when the fork over the current or next plate *starts descending*; the shadow alone is the warning (§8; a difference from CHANGE-BRIEF.md, recorded in `evidence/batch3-review.md`). The music dip is unchanged. |
| 4 Safe landing (medium, eye level) | landing squash on the next plate, the fork striking the plate behind | no impact lines (storyboard notation) |
| 5 Splat (medium, eye level) | flat splat with droplets, the fork in view on the plate | **Camera shake can't show in a still** (automated: `shake-on-fork-splat-camera-only`, max offset 6.3 px, jelly and collider unmoved; `shake-none-on-sauce-splat`, 0). **The jelly is drawn in front of the tines** (a revision so the splat stays visible, §8). |
| 6 Respawn (medium, eye level) | re-forming pose on the last safe plate, its fork raised, the next forks on their rhythm | **The camera's glide back can't show in a still** (it glides on respawn and snaps on play start or replay). **The checkpoint fork's safe window starts when control returns** (automated: `respawn-checkpoint-fork-safe`, `respawn-safe-window-lasts` 132/132 ticks). |
| 7 Dome (close-up, high angle, design view) | relief pose under the glass, "SAFE!", "press any key to play again" | **Eye level, not close-up and high** (STORYBOARD says so). **The forks stay visible above.** The music fade and SFX-WIN are covered in §5 and §4. |

- **Shots the slice does not cover:** the wide high-angle shot (panel 1), the close-up low angle (panel 3) and the close-up high angle (panel 7). All three are design views; STORYBOARD itself says the slice shows them at eye level.
- **Not drawn in the slice:** motion notation (arrows, speed lines, impact lines).
- **Cups:** not in the slice (unresolved in the design; SLICE-BRIEF §5).

## 4. Sound events

**Kiran's playtest, sound on (at `23ae39c`), note 1**, "each sound against its event": "Yeah it all looks good"

**Automated:** `bash tools/run_slice_checks.sh` → `test_slice.gd` 61/0. Each sound is counted per event from scripted input. Every call is recorded with its event ID, physics frame and game state (`sfx-calls-record-frame-and-state`).

| Check | Scripted input | Result |
|---|---|---|
| `sfx-rapid-hops-once-each` | 5 hops, each with an extra press in mid-air | 5 jumps → SFX-HOP 5, SFX-LAND 5 |
| `sfx-held-jump-once` | jump held 2 s | SFX-HOP 1, SFX-LAND 1 |
| `held-jump-through-splat-no-hop` / `fresh-press-hops-after-lock` | real key events: Space held through a splat and re-form, plus W pressed during the lock | 0 hops and 0 SFX-HOP while held; 1 after a fresh press |
| `skip-key-no-hop-no-move-space-held` / `-space-tap` / `-d-held` | skipping the intro with Space held, Space tapped, D held | 0 jumps, 0 SFX-HOP, 0 px moved |
| `restart-key-no-hop-first-plate-reset` | Space held to play again from the dome | 0 jumps, 0 SFX-HOP; first plate, everything reset |
| `sfx-respawn-silent` | splat, then re-form | SFX-SPLAT-SAUCE 1, no SFX-LAND |
| `sfx-fork-splat-once` | a real fork hit | SFX-SPLAT-FORK 1, SFX-SPLAT-SAUCE 0, SFX-LAND 0 |
| `sfx-sauce-splat-once-no-land` | walking off plate 2 into sauce | SFX-SPLAT-SAUCE 1, SFX-LAND 0 |
| `sfx-win-once` | reaching the dome, then touching the goal again | SFX-WIN 1 |
| `audio-every-event-has-a-stream`, `audio-hop-plays-its-stream` | — | 6 OGG streams, one player per event on the SFX bus; a hop plays its stream once |
| SFX-WARN: `warn-current-plate-fork-descends-once`, `warn-next-plate-fork-descends-once`, `warn-far-on-screen-fork-silent`, `warn-offscreen-next-fork-silent`, `warn-none-while-shadow-grows`, `warn-airborne-uses-last-plate`, `overlapping-strikes-warn-only-near-fork` | forks started into their descent (fixtures) | 1 scrape at the descent of a visible current-plate or next-plate fork; 0 for a far fork, an off-screen fork, or a growing shadow |
| Decoded game files: `tools/check_game_audio.py` | — | every sound effect starts within 10 ms (0 ms measured); peaks ≤ −1 dBFS; loudness at target |

## 5. Music

**Kiran's playtest, sound on (at `23ae39c`):**
- **Note 2**, "music seam, standing still for 30+ seconds (three or more loops)": "No. I dont hear any gap or jump when it repeats"
- **Note 3**, "music behavior (intro quieter, splat dip, pause very quiet, fade at the dome, fresh start on replay)": "yes"

**Automated** (the music controller's change log, and the Music bus):
- `music-intro-quieter-then-normal`: restart, then intro −8 dB, then normal when play starts.
- `music-splat-dip-back-on-respawn`: splat, then normal.
- `music-pause-quiet-muffled`: pause (−20 dB, 500 Hz low-pass), then normal.
- `music-win-fade-quiet-restart`: win fade, end quiet, restart from the top, normal.
- `music-bus-follows-target`: the bus reaches its target volume and cutoff.
- `overlapping-shadows-one-dip`: two overlapping on-screen warnings give one dip, from the first start to the last end, with no flicker.
- `offscreen-shadow-dip-once-on-screen-warn-at-strike`, `onscreen-shadow-dips-no-warn-at-start`.
- `audio-music-loops-and-plays`: an OGG stream with loop on, playing on the Music bus.
- **The loop:** take 1, 16.88–26.48 s, 4 bars at 101 bpm tracked, 9.6 s, 2 ms crossfade. The seam measurement passes any crossfade of 2 ms or more, so it only rules out a hard cut; Kiran's note 2 is the judgment of the seam.
- **Overall volume:** Kiran's note 4, "overall volume at my normal level": "yes"

## 6. Muted play

**Kiran's playtest (at `23ae39c`):**
- **Note 5**, "muted run (M) to the dome": "yes with mute also I can see the clues like the shadow keep increasing on the plate and i can also understand what killed me and when i won"
- **Note 6**, "N mutes music only": "this works too"

**Automated:**
- `mute-changes-no-state`: M and N change no game state, position, fork rhythm or logs.
- `m-n-mute-only` (keyboard suite): M mutes Master, N mutes Music, the state is unchanged.
- `mute-keys-do-not-skip`.
- `hud-text-per-state`: shows "MUTED (M)" and "MUSIC OFF (N)".

## 7. Automated checks (commands and results)

| Command | Result (final run in the working repo, and in the fresh copy) |
|---|---|
| `bash tools/run_slice_checks.sh` | ALL SLICE CHECKS PASSED |
| `bash tools/copy_game_art.sh --check` | 18 of 18 byte-identical |
| `bash tools/copy_game_audio.sh --check` | 7 of 7 byte-identical |
| `~/Documents/jellyhop-audio-env/bin/python tools/check_game_audio.py` | 8 checks / 0 failures |
| `godot --headless --path godot --script res://tests/test_game.gd` | 25 checks / 0 failures (starter mechanics, ported) |
| `godot --headless --path godot --script res://tests/test_keyboard.gd` | 12 checks / 0 failures |
| `godot --headless --path godot --script res://tests/test_slice.gd` | 61 checks / 0 failures |
| `godot --path godot --script res://tests/capture_slice.gd` | 7 screenshots at 1280 × 720 |
| `godot --path godot --script res://tests/capture_poses.gd` | 24 pose screenshots (12 poses × 2 facings) |
| `TRACE_LABEL=<name> godot --headless --path godot --script res://tests/trace_audio.gd` | sound-call trace on a scripted route (§8) |

- **Pass rule:** a suite passes only if Godot exits 0 **and** prints its summary line with 0 failures; a script that fails to compile can still exit 0.
- **Logs:** `evidence/slice-checks/final-*.txt`, `evidence/batch3-checks.txt`, and the per-run JSON reports in `evidence/`.

## 8. Inspect and revise (evidence-based revisions)

1. **SFX-WARN trigger, from Kiran's audition notes** (`evidence/batch3-audition.md`, `evidence/batch3-review.md`):
   - **Audition 1:** "the fork sound plays randomly even if the forks are not coming down".
   - **Trace before** (real game, scripted route plates 1 → 2 → 3 → 2 → 1, 25.5 s; `evidence/batch3-audio-trace-before.txt`): **22 scrapes**, 18 from forks not over the jelly's plate, 16 while no fork was down. The scrape fired at the start of every on-screen shadow.
   - **Decision 1 (Kiran):** only the current or next plate's fork scrapes. Same route: **9** (`-after.txt`).
   - **Audition 2:** "i want the sound only when the fork is coming down. it is still not connected to forks."
   - **Decision 2 (Kiran):** the scrape plays when that fork starts descending. Same route: **8**, all 8 in the same tick as their fork's descent, 0 while no fork was down (`-after2.txt`). When the descending fork hits the jelly, SFX-SPLAT-FORK follows 7 ticks (0.117 s) after the scrape.
   - **Audition 3:** "this looks good actually". Kiran's selection note for SFX-WARN: "the scrape now feels connected to the fork descending, which is what I wanted."
2. **Shadow readability (slice setup, from screenshots):** the warning shadow on the jelly's own plate was barely visible in `03-warning`. It was strengthened twice (darker, taller rings) and recaptured. Kiran's muted note 5 now says "I can see the clues like the shadow keep increasing on the plate".
3. **Splat visibility (slice setup, from screenshots):** the fork's tines covered the splat. The fork is now drawn behind the jelly, so the splat and the fork are both in view (panel 5).
4. **Fork reach (Kiran's decision):** the first plan's ~130 px fork left a safe band about 40 px wide at each plate edge. Kiran asked for the tines to span the plate, with the hit zone equal to the visible tines. `fork-edge-band-0px` gives a safe band of 0 px on all 5 forked plates. Its negative control, `fork-edge-band-control-70px`, finds a 128 px band at the Batch 2 size, so the check can fail.
5. **Other revisions found by checks** (details in FRICTIONAL.md and the review sheets):
   - the starter's low-ceiling check against the airborne crouch box (§2);
   - the camera gliding from the dome at play start (it snaps now);
   - music ramps on physics ticks;
   - leading silence trimmed at the delivered level (SFX-WARN 244 ms and SFX-HOP 60 ms, now 0);
   - audio still playing at test exit;
   - the check script's absolute paths, found by this report's fresh-copy run (§1).

## 9. Limitations and what is not verified

- **One playtester (Kiran), one machine** (macOS 26.5.1, Apple M4). No other playtesters. Windows and Linux are untested. The fresh-copy check ran on the same Mac, not a second machine.
- **Automated checks and screenshots use scripted input, and some use fixtures** (fork timing, placement, held forks, camera position), named in the test code and in `captures.txt`. They test the logic, not how the game feels or sounds.
- **Not separately confirmed by Kiran's playtest notes:**
  - whether the face reads at 64 px at 100 % zoom (predicted failure #2);
  - the jelly's visibility against each surface beyond the screenshots (#3);
  - Scoot A's 2 px box near strikes (#14);
  - the camera look-ahead's feel on every plate (#11; the automated check only shows the next shadow is on screen);
  - the shake's feel (#13; automated only).
- **The sounds' fit with their events is in Kiran's words only** (note 1, "Yeah it all looks good"). The listening judgments recorded per sound in ASSET-LOG.md stay as Kiran set them; see the dated note there.
- **The music seam is judged by one listener** (note 2). The measured seam only rules out a hard cut.
- **Collision mismatches with the sheet:** the airborne crouch's standing box, and the splat and re-form collider that stays (§2).
- **Godot crashed once (exit 139)** importing `MUS-LOOP.ogg` during Batch 3. It was not reproduced in later imports (including the fresh copy's), and the cause is unknown.
- **The audio models' output and the check tools depend on an environment outside the repository** (`~/Documents/jellyhop-audio-env`). Regenerating audio also needs the torchsde workaround in `tools/batch3_generate.py`.
- **Design differences:** the SFX-WARN trigger differs from CHANGE-BRIEF.md by Kiran's decisions (recorded, not edited into CHANGE-BRIEF.md). Cups are not in the slice.

---

## Assignment 3 — Three 3D assets (fork, dessert dome, biscuit platform)

Added 2026-10-13. The Assignment 2 sections above are unchanged.

**Machine and versions:** MacBook Pro, Apple M4 (Apple Silicon), macOS. Blender 5.2.2 LTS (macOS arm64 build). glTF exporter: Khronos glTF Blender I/O v5.2.40. MCP for Blender: server package `mcp-for-blender` 2.1.9 (run with `uvx`), Blender add-on 1.8. Godot 4.7.2.stable.official.ed1daf0bf, Compatibility renderer (OpenGL 4.1 Metal). Commands below were run on macOS from the repository root.

### A3.1 Interface notes

Six parts of Blender's window described in my own words, with a screenshot of my own session: `BLENDER-NOTES.md` and `evidence/a3/blender-interface.png` (commit 7d9c184).

### A3.2 Size: brief, Blender sidebar, Godot

Blender is Z-up and Godot is Y-up. The glTF exporter's +Y Up option was ticked by default for all three exports (I checked it and did not change it), so Blender (X, Y, Z) becomes Godot (X, Z, −Y): Blender's height becomes Godot's Y and Blender's depth becomes Godot's Z.

| Asset | Brief W × D × H (m) | Blender sidebar X, Y, Z (read by me) | Godot bounding box X × Y × Z (headless check) |
|---|---|---|---|
| Fork | 0.5 × 0.05 × 1.5 | 0.5, 0.05, 1.5 | 0.5 × 1.5 × 0.05 |
| Dessert dome | 1 × 1 × 0.75 | 1, 1, 0.75 | 1.0 × 0.75 × 1.0 |
| Biscuit platform | 2 × 1.5 × 0.25 | 2, 1.5, 0.25 | 2.0 × 0.25 × 1.5 |

All three match the brief within the check's 1 mm tolerance.

### A3.3 Upright and scale

- Blender sidebar: scale 1, 1, 1 for Fork, Dome and Platform (read by me); rotation and scale were applied in the build scripts before export.
- Godot: every node in each imported .glb has scale (1, 1, 1) and rotation 0, and each instance in the scene has an identity transform basis (checks A2 and B3).
- Orientation from the vertices (check A6): the fork is 0.5 m wide near the bottom (prongs) and 0.1 m wide near the top (handle), so it points down as designed; the dome is 1.0 m wide at its base, so it is not upside down; the platform's top face at Y = 0.25 spans the full 2.0 × 1.5 m.
- Seen by me through the scene camera: all three stand the right way up.

### A3.4 Origin

Each asset is placed at Y = 0 in `godot/showcase/a3_assets.tscn`, on a floor whose top is at Y = 0 (check B1). Check B2 compares each asset's lowest vertex in world space with the top of the Floor node's own mesh (two different nodes, so the asset is not measured against itself):

| Asset | Lowest vertex − floor top |
|---|---|
| Fork (prong tips) | 2.98e-08 m (floating-point rounding from export, inside the 1 mm tolerance) |
| Dessert dome | 0 |
| Biscuit platform | 0 (landing surface at Y = 0.25) |

Seen by me through the scene camera: all three sit on the floor; none floats or sinks.

### A3.5 Triangle count

| Asset | Budget (brief) | Blender status bar (seen by me) | Godot (check A7) |
|---|---|---|---|
| Fork | 100 | 72 | 72 |
| Dessert dome | 300 | 266 | 266 |
| Biscuit platform | 60 | 36 | 36 |

### A3.6 Imports and appears

`godot --headless --path godot --import` imported `dome.glb`, `fork.glb` and `platform.glb` with no errors or warnings and created their `.import` files (commit caa382b). All three appear in `godot/showcase/a3_assets.tscn`, side by side with a 0.5 m `JellyScaleRef` cube (a size reference for the 0.5 m jelly, not an asset).

### A3.7 Automated check (command and result)

```
set -o pipefail
timeout 120 godot --headless --path godot --script res://tests/test_a3_assets.gd --fixed-fps 60 2>&1 | tee evidence/a3-assets-run.log
echo "exit: $?"
```

Result (2026-10-13, 01:46): `A3 ASSET CHECKS: 36 checks / 0 failures`, exit code 0, and no ERROR, FAIL or WARNING lines in `evidence/a3-assets-run.log`. JSON report: `evidence/a3-assets-1791870366.json` (commit 8a019a2). Claude Code wrote the check; I read its plan and its report before accepting it.

**What the check shows:** each .glb loads; its bounding box, scale, rotation, lowest and highest Y, rough shape orientation and triangle count match the brief converted to Godot's axes; each asset's lowest point sits on this scene's floor; every asset is inside the camera's view.

**What it does not show:** nothing is rendered, so it says nothing about colours, lighting or how the shot looks; "inside the camera's view" is geometric only; "on the floor" is only this scene's floor, which was built for the check; no gameplay or colliders are tested; differences under 1 mm pass; the dome's cherry test is weak (it would pass for any small shape on top, as Claude Code itself pointed out); only the current imports are tested.

### A3.8 HUMAN CHECK: look

My own words after running the scene and orbiting the editor camera:

- Through the scene camera: "At this size, I can recognise the fork, dessert dome, and sandwich biscuit. I don't see obvious holes in the visible surfaces, but the dark sides hide some detail."
- From below: "From below, the floor blocks the assets, so I haven't verified their undersides yet." I then hid the floor temporarily: "With the floor hidden, the platform's underside and the dome's base look closed, with no obvious holes. They're quite dark, though, and the fork tips are too small in this view for me to confidently check every face."
- Scale beside the jelly reference: the fork is about three reference cubes tall and the dome about one and a half, as the brief intends.
- No other person has looked at the scene.

### A3.9 What Claude got wrong

- **Dome colours.** Claude Code's original Dome_Pink, Dome_Cream and Dome_Red read as washed out in Material Preview: the cover looked nearly white-lavender, the base nearly white and the cherry salmon. I corrected all three by hand (A3.10).
- **Cherry placement.** Claude Code's first dome plan had the cherry touching the cover at a single point. I asked for it to sit 0.04 m into the cover, keeping the top at 0.75 m.
- **Beyond the plan.** In step 1 of each build Claude Code also removed an unused "Dots Stroke" material and set fake users on new materials, which its plan had not mentioned; it reported both afterwards.
- **Its own check.** Claude Code flagged that its cherry test is weak (A3.7).
- Not Claude: the course chapter's `claude mcp add -e DISABLE_TELEMETRY=true blender -- uvx mcp-for-blender` failed on Claude Code 2.1.288 (see FRICTIONAL.md).

### A3.10 Inspect and revise (evidence-based revision)

**Observation:** in Blender's Material Preview, the dome's colours looked washed out (see A3.9).
**Change (my hand edit in Blender's Material tab):**

| Material | Before (perceptual hex) | After | What I changed |
|---|---|---|---|
| Dome_Pink (cover) | #D1AAB6 | #D17390 | Saturation 0.184 → 0.45 |
| Dome_Red (cherry) | #DA303F | #A6111E | Saturation 0.90, Value 0.65 |
| Dome_Cream (base) | ≈ #F9EDD3 (computed from Claude's linear 0.95, 0.85, 0.65; not read by me) | #F9DEA2 | Saturation 0.35 |

**Re-check:** Claude Code read the base colours back after the join; converted to sRGB they equal my three hex values exactly. In Godot, through the scene camera, the dome reads clearly as a pink cover with a red cherry and a cream rim.

### A3.11 Predicted failure cases (from CHANGE-BRIEF.md) and results

| # | Prediction | Check | Result |
|---|---|---|---|
| 1 | Fork arrives sideways or upside down | Scene camera; checks A2, A5, A6 | Did not happen: handle up, prong tips on the floor |
| 2 | Dome arrives at the wrong size | Blender sidebar vs Godot bounding box; node scale | Did not happen: 1 × 1 × 0.75 in Blender, 1.0 × 0.75 × 1.0 in Godot, scale 1, 1, 1 |
| 3 | Platform origin in its centre, so it sinks | Check B2; side view | Did not happen: underside on the floor, top at 0.25 m |
| 4 | MCP does not connect | Add-on panel; `get_scene_info` | Connected after about 15 minutes, with one command fix |
| 5 | Claude exceeds a triangle budget | Blender status bar vs budget | Did not happen: 72 / 266 / 36 against 100 / 300 / 60 |

### A3.12 Limitations and what is not verified

- **Black shaded sides.** The scene has one DirectionalLight3D and no WorldEnvironment, so faces turned away from the light render pure black. This hides colour and detail there: the platform's right side and its cream line, the reference cube's side, and the undersides seen from below. I kept the one-light scene the assignment specifies rather than adding ambient light.
- The fork's prong tips were not checked close up from below.
- The editor's preview lighting made the fork look nearly white; through the scene's own light it reads as silver-grey. Material Preview in Blender and Godot's lighting also show the same colours differently.
- The dome's Solid-mode viewport colours in Blender still hold Claude Code's original values, and a fresh run of `tools/blender/build_dome.py` recreates the original colours, not my hand-edited ones (the hand edit is recorded in the call 5 comment and here).
- Box-only shapes: the fork's prong tips are blunt, and the biscuit's plain top could pass for a plank from directly above.
- Where the fork and dome currently appear in the Assignment 2 game is still to be confirmed (open item in CHANGE-BRIEF.md); the platform placement is planned for future levels and is not implemented.
- The assets are not in the 2D game and have no colliders; nothing here is a playtest.

## Assignment 5 — Shaders, materials and the Godot shading language

Godot 4.7.2.stable.official.ed1daf0bf, macOS, Apple M4. Project renderer: **Compatibility** (`project.godot` line 32); one comparison run on Forward+ via `--rendering-method forward_plus` (project unchanged). All tests run through `scripts/run-test.sh` (pinned `--fixed-fps`). Drafted with Claude in chat from the committed logs and evidence; every value below was checked against those files by me.

### A5.1 Baseline, before and after (no existing expectation changed)

| Suite | Before A5, 60 fps (2026-10-27) | After the driver, 60 fps |
|---|---|---|
| `test_game.gd` | 25 / 0 | 25 / 0 |
| `test_slice.gd` | 61 / 0 | 61 / 0 |
| `test_keyboard.gd` | 12 / 0 | 12 / 0 |
| `test_a3_assets.gd` | 36 / 0 | 36 / 0 |

"Before" logs: `logs/test_*_60fps.log` at commit dda6bd9. "After": sessions 2b (step 2) and 2d (step 8). The `ObjectDB … leaked` warning and `resources still in use` error at exit are pre-existing (CLAUDE.md headless facts).

### A5.2 Shaders parse; uniform names (headless)

- `test_fork_warning.gd` asserts `warning`, `warn_color`, `strength` via `get_shader_uniform_list()` and the defaults from the source text. `test_materials.gd` does the same for `table_wood.gdshader` and `hint_experiment.gdshader`. No `SHADER ERROR` in any final log.
- **Mutation 1 (semicolon)**, line 4 of `fork_warning.gdshader`: `SHADER ERROR: Expected a ';'`, uniform list empty, exit 1 (`logs/mutation-1-semicolon_60fps.log`).
- **Mutation 2 (rename `warning` → `warn_level`, shader only)**: no shader error, 4 / 29 checks fail (uniform list and source checks), exit 1. The other 25 value checks still passed, because `set_shader_parameter` stores an undeclared name silently, so only the uniform-list check catches it (`logs/mutation-2-rename_60fps.log`).

### A5.3 Driver: fork warning, through the real game loop

`test_fork_warning.gd`: **29 / 0 at 30, 60 and 144 fps**. Per-tick `warning` sequence identical at all three rates: MD5 `35385bc4a519009a685ec285b3ba7529`. I checked the test does not call `advance()` / `_apply()`, set the uniform, or write `t`, `held` or `state` (grep, commit 2385d6b).

- First SHADOW tick reads `1/n`, rises `1/n` per tick, last tick exactly `1.0`, first DOWN tick `0.0` (rule 1). Per frame at 30 fps the last frame reads `(n−1)/n`, as my per-tick/per-frame split in rule 1 predicted.
- Each ramp's per-frame duration within one frame period at 30, 60, 144 (rule 2).
- Intro: plates 5 and 6 read exactly `37/72` and `31/60`, held through the pan (rule 4).
- Pause (real Esc) and tree pause both hold the value exactly; `Engine.time_scale = 0.5` keeps 96 ticks, 0.8 s scaled and 1.6 s real (rule 5).
- Sauce splat mid-SHADOW (real keys): 0.375 / 0.385 on the tick before, `0.0` on the splat tick; next SHADOW restarts at exactly `1/96`; the fork-splat (`hold_pending`) path also restarts at `1/96` (rules 3 and 6).
- Five distinct materials, none the base `.tres`, one shared `Shader` (rule 7).

### A5.4 Controlled values (HUMAN CHECK: scripted in-engine captures, windowed)

`tools/capture_a5.gd` (by Claude in chat, run by me) freezes the session's physics so no fork advances, then sets `warning` on the plate 2 fork. P1 moved to art (194, 1144) in CHANGE-BRIEF Revision 5, because the original P1 is never on screen. Compatibility values (`logs/capture_a5.log`, `evidence/a5-captures/fork_warning_*.png`):

| `warning` | P1 measured | P1 predicted | P2 measured | P2 predicted |
|---|---|---|---|---|
| 0.0 | (179, 183, 184) | (179, 183, 184) | (114, 127, 129) | (113, 126, 128) |
| 0.5 | (204, 182, 147) | (204, 182, 147) | (160, 144, 110) | (159, 143, 109) |
| 1.0 | (229, 181, 110) | (228, 180, 111) | (206, 161, 91) | (205, 160, 91) |
| 2.0 | (255, 178, 37) | (255, 178, 37) | (255, 195, 53) | (255, 195, 54) |

Every value is within one 8-bit step (P2's 5 × 5 neighbourhood itself varies by ±2). Forward+ gives the same within one step. **`hint_range` does not clamp a value set from code:** `warning = 2.0` gives exactly the extrapolated (255, 178, 37). The background behind the tines is table wood (105, 65, 45), not the room colour my §6 assumed; against it P1's contrast ratio goes from about 4.3 : 1 to 4.7 : 1 (WCAG relative luminance, computed by Claude from these measured pixels).

### A5.5 In play (HUMAN CHECK, by me)

`evidence/a5-playtest-notes.md`: far forks start partly golden; each fork turns golden gradually before it strikes and returns to silver; the gold is easy to see and the fork still reads as a fork; everything else looks normal; a golden fork stayed golden after the win (the WON hold, the one rule with no headless check).

### A5.6 Hint experiment (HUMAN CHECK, scripted captures + one OS screenshot)

| Band (file value) | With `source_color`: Compatibility | Forward+ | Without: Compatibility | Forward+ | Predicted without (§8) |
|---|---|---|---|---|---|
| 64 | 64 | 64 | **64** | **137** | 137 |
| 128 | 128 | 128 | **128** | **188** | 188 |
| 192 | 192 | 192 | **192** | **225** | 225 |

Every 5 × 5 neighbourhood is flat. **My §8 predictions hold exactly on Forward+.** On the project's Compatibility renderer both quads show the file's values unchanged, so the difference is the renderer: measured first, explained after, as the brief said I would. A macOS window screenshot gave the same 64/128/192 as the in-engine capture; I trust the in-engine capture for measurement (`evidence/a5-os-screenshot-note.md`). Logs: `logs/capture_a5.log`, `logs/capture_a5_forward_plus.log`.

### A5.7 Interface sweep (HUMAN CHECK, by me)

`evidence/a5-sweep-notes.md` (15 frames of the worn table, each uniform at min / default / max): `brightness`, `uv_scale` and `tint` change as predicted. `roughness_scale` changes the table only gently (largest pixel difference 20 / 255), with **no Sun highlight**, so my §7 prediction did not hold under Sun-only lighting. `normal_strength` has no measurable effect (largest difference 2 / 255); likely reason, not tested: the normal map is very flat. No setting produced a broken look.

### A5.8 One shader, two materials (HUMAN CHECK, scripted captures, in memory only)

`evidence/a5-captures/shared/`: the table and the board share one `Shader` object and have different materials. Editing one shader line changed both (table (92, 45, 29) → (41, 31, 29); board (87, 32, 11) → (33, 17, 11)). Editing only the board material's `brightness` changed only the board (→ (23, 4, 0)); the table stayed (92, 45, 29). No file changed.

### A5.9 Material wiring, texture data, import settings

- `test_materials.gd` (agent audit, reviewed by me): **108 / 0** at 60 fps. From an empty cache (`rm -rf godot/.godot`) the **first headless `--import` segfaults** (exit 139, 2 / 2 attempts; the log ends at `reimport | SFX-WIN.ogg`, an A2 audio file); the **second `--import` completes** and the test passes 108 / 0. Fresh clones need `--import` run twice (`logs/fresh_import_run2–4.log`).
- **`source_color` mutation** (removed from `albedo_tex`): no shader error, 1 / 108 fails (`sampler_hints albedo_tex`), exit 1 (`logs/mutation-3-source-color_60fps.log`).
- **Curl ratio** (`normal_map_check.gd`, the handout's check, verbatim; stride 4): `nor_gl` 0.3838 (GL) / 1.6162 (DX); `nor_dx` 1.6163 / 0.3837. The bound GL map passes my texture-specific threshold < 0.70 (Revision 3). The PNGs are 16-bit in the file but Godot decodes them to `FORMAT_RGB8`, which adds quantization noise.
- **Import settings**: set explicitly (Revisions 2 and 3); confirmed by name in the Import dock. **No `.import` file was rewritten** after the editor drew the textures in 3D (failure 6 did not happen).

### A5.10 Agent sessions and checks after each

| Session | Turns | Denials | Result | `git diff godot/shaders/` |
|---|---|---|---|---|
| 1 (CLAUDE.md) | 18 | 1 | success | empty |
| 2a (plan, read-only) | 12 | 0 | success | empty |
| 2b (driver + test, steps 1–5) | 37 | 3 | stopped at step 5 as instructed | empty |
| 2c (step 5 fixes, step 6) | 21 | 0 | stopped at step 6 as instructed | empty |
| 2d (steps 6–8) | 29 | 0 | success | empty |
| 3 (audit) | 28 | 8 | success | empty |

In session 1, commands outside the allowlist (`file`, `wc`, `head`, `which`) ran, and only one compound `grep` was denied, so the diff, not the permissions, is what guaranteed the shaders were untouched.

### A5.11 Known limitations

- On Compatibility, `source_color` on a texture makes no visible difference on the unshaded path (A5.6); the Forward+ comparison was a one-run override.
- `roughness_scale` is subtle and `normal_strength` invisible under Sun-only lighting with this flat map (A5.7).
- `uv_scale` scales the `BoxMesh`'s own UVs: the top face is a 1/3 × 1/2 UV slice, so about 0.67 × 1 copies show at 2.0 (Revision 4).
- The fresh-cache first import segfaults on an A2 `.ogg` (A5.9).
- Whether the table's `tint` (`source_color` on a spatial `vec4`) is converted to linear was not measured.
- Captures are scripted (labelled as such); `--fixed-fps` hides real-time frame pacing.

## Assignment 6

Machine: Apple M4, macOS. Godot 4.7.2.stable.official.ed1daf0bf. Renderer: Compatibility (`gl_compatibility`). Every test is run by me through `scripts/run-test.sh`, with the mode stated.

### Baseline (before any A6 change)

Source revision `5259dad` (A6 wrapper committed). Logs committed in `068ede4` and `ab32bbe`.

| Test | Mode | Checks | Failures | Exit |
|---|---|---|---|---|
| test_game.gd | 60 fps | 25 | 0 | 0 |
| test_slice.gd | 60 fps | 61 | 0 | 0 |
| test_keyboard.gd | 60 fps | 12 | 0 | 0 |
| test_a3_assets.gd | 60 fps | 36 | 0 | 0 |
| test_fork_warning.gd | 30 / 60 / 144 fps | 29 each | 0 | 0 |
| test_materials.gd | 30 / 60 / 144 fps | 108 each | 0 | 0 |

No log contains `SCRIPT ERROR` or `SHADER ERROR`. Pre-existing editor warnings, not errors and out of scope for A6: integer division at `player.gd:158`, and a parameter `position` shadowing a Control property at `hud.gd:13`.

### Configuration — Effect A (land puff)

`test_land_puff_config.gd`, run by me at 60 fps: **51 checks / 0 failures, exit 0** (`logs/test_land_puff_config_60fps.log`). The agent's own earlier run, kept for the record: `sessions/a6/session-2-agent-config-run.log`.

### Mutations — Effect A's configuration test

Each mutation was a one-line edit to `godot/effects/land_puff.tscn`, restored with `git checkout` afterwards.

**Mutation 1, Godot 3 property name.** `initial_velocity_min = 30.0` renamed to `initial_velocity = 30.0`.
- Config test at 60 fps: **exit 1**, 51 checks / 1 failure: `process.initial_velocity_min` expected `30.0`, read back `0.0` (`logs/mutation1_godot3_name_config_60fps.log`).
- Godot printed no error or warning about the unknown value (`logs/mutation1_godot3_name_preview.log`).
- The effect is not wired into gameplay until Step 3, so I ran the preview fixture instead of the game: the puff still appeared under both jellies. This is the silent failure the test exists for.
- What I found: in 4.7.2, `initial_velocity` exists only as a Vector2 Inspector property that is not stored in scene files (`sessions/a6/probe/probe2-output.log`). A scalar Godot 3 style line is dropped, `initial_velocity_min` stays at its default `0.0`, and nothing is translated.

**Mutation 2, a value changed without changing the brief.** `spread = 30.0` changed to `spread = 45.0`, with CHANGE-BRIEF.md still saying `30.0`.
- Config test at 60 fps: **exit 1**, exactly one failure (`logs/mutation2_value_drift_config_60fps.log`).
- The test catches drift between the brief and the scene.

**After each restore:** 51 checks / 0 failures, exit 0. The final `git diff` of `land_puff.tscn` was empty.

### State — Effect A (land puff), Step 3

Source revision `1994c53` (driver `852f6b0`, one added line in `session.gd` `_ready()`; state test `1994c53`). `test_land_puff_state.gd`, run by me through `scripts/run-test.sh` at **60 fps** (fixed rate; it waits on no audio): **24 checks / 0 failures, exit 0** (`logs/test_land_puff_state_60fps.log`). The agent's own run is kept as `sessions/a6/session-3c-agent-state-run.log`. It drives the real `main.tscn` with key events through `Input.parse_input_event` only, never calls the driver, and sets only `test_mode` and `get_tree().paused`.

| Rule | Result |
|---|---|
| A1 | one puff per `SFX-LAND`, on the same tick, every tick: puff ticks = `SFX-LAND` ticks = 116, 263, 273, 372, 543, 687 |
| A2 | no puff on scene load, during the intro, on the intro-skip respawn, on a real sauce splat, through SPLAT and REFORM, or while PAUSED |
| A3 | every puff at the jelly's feet: maximum distance 0.0 px |
| A4 | plate-edge scoot-off: two landings **10 ticks (0.167 s)** apart, inside the brief's 9–12; two separate instances, the first still alive when the second spawned; each finished 24 ticks after its own spawn, so the first was not restarted |
| A5 | **peak of 2 puffs alive at once on the tested route** (prediction confirmed for this route only) |
| A6 | `finished` fires headless, 24 ticks (0.40 s) after spawn, and every puff is freed; none left 1 s after the last landing, so the fallback timer is not needed headless |
| A7 | every puff's parent is the session, never the jelly (structure only; the jelly is never freed in the test) |
| A8, Esc | **session pause (Esc), started after a puff spawned**: state PAUSED, the live puff kept running and finished at 24 ticks, no new puff with D and Space held, Esc again resumed PLAYING |
| A8, tree pause | **tree pause, a separate scenario, started after a puff spawned**: the puff stayed in the tree with `emitting` unchanged and no `finished` for 60 paused ticks; after unpausing it finished at 84 ticks (60 + 24) and was freed |

Other findings:
- The test's first run failed `A4-gap-in-brief-range-9-12` at 23 ticks because its route ran off plate 1. The agent fixed the route (`RUN_LEFT_TO_X` 120 → 170), not the check or the 9–12 range.
- On the sauce splat, the splat came mid-fall (`just_landed` false on that tick). A landing tick that becomes a splat is covered only because the driver uses the same condition as `SFX-LAND`.

Existing suites and the config test after the wiring, rerun by me: all match the baseline (25, 61, 12, 36; 29 and 108 at 30, 60 and 144; config 51), all 0 failures, exit 0, no `SCRIPT ERROR` or `SHADER ERROR`.

**Unverified:**
- **WON:** no puff while WON (A2). Pending for Effect B's real-input run to the dome.
- **Visual overlap:** whether two puffs' crumbs visibly overlap on screen (A4, A5). A headless run draws nothing; this is my check in play.
- Also not provable headlessly: that crumbs are drawn at all, timing phases, scale, contrast, variation, the `visibility_rect` at the screen edge, the draw order near the sauce and fork shadows, the game's real A5 peak, and `finished` in the windowed game.

### In play — Effect A (land puff), human checks

2026-11-07, source revision `009e63e`, the running game (`godot --path godot`) at 1280 × 720, Godot 4.7.2, Compatibility renderer, Apple M4. My own observations, in my words.

1. **Normal hops.** I did about 10 normal hops. A puff appeared at the jelly's feet on every landing, and the puffs all looked the same to me. I didn't verify the intro, intro skip, or quick hop chains in play.
   - Status: puff on every landing, at the feet, seen in play (A1, A3). The intro, the intro skip and quick hop chains were not checked in play (A2 for those is covered headless only). Variation: repeats did not look varied to me.
2. **Plate-edge drop.** I didn't see two puffs overlap on my attempt. I didn't verify whether another route could produce three puffs at once.
   - Status: visual overlap (A4) **not observed** in play; the headless test shows two separate instances 10 ticks apart on this route. The game's real A5 peak is not verified in play.
3. **Sauce and respawn.** I saw no landing puff when the jelly hit the sauce or when it respawned.
   - Status: verified in play (A2, sauce and respawn).
4. **Esc pause.** I pressed Esc just after landing, and the puff already on screen faded while the game was paused. I didn't specifically check whether a new puff could appear during pause.
   - Status: a live puff finishes during Esc pause, verified in play (A8, Esc). No new puff while paused is covered headless only.
5. **Fork shadow and sauce.** I could see the puff clearly under the fork's shadow and on the plate edge closest to the sauce. I didn't verify a table landing beside the sauce because I couldn't see a safe spot to land there.
   - Status: visible at `z_index` −1 under a fork shadow and on the plate edge nearest the sauce, verified in play. A table landing beside the sauce was not checked.
6. **Screen edge.** The puff faded normally without cutting off near the edge of the game window.
   - Status: no pop at the screen edge seen in play (`visibility_rect`).

**Still unverified in play:**
- **WON:** no puff while WON (A2). Pending for Effect B's real-input run to the dome.
- Two puffs visibly overlapping (A4), the game's real peak (A5), and a table landing beside the sauce.

### State — Effect B (dome glints), Step 5

Source revision: driver `2ab1d9b`, state test `4d20645`. `test_dome_glints_state.gd`, run by me through `scripts/run-test.sh` at **60 fps** (fixed rate; it waits on no audio): **27 checks / 0 failures, exit 0** (`logs/test_dome_glints_state_60fps.log`). The agent's own run is kept as `sessions/a6/session-6c-agent-state-run.log`. It drives the real `main.tscn` with key events through `Input.parse_input_event` only, and uses `route_driver.gd`'s `plan()` only to read the forks' fixed rhythms. It sets `main.test_mode = true` during setup, as the other game tests do; otherwise it writes only `get_tree().paused` and the emitter's `visible`.

| Rule | Result |
|---|---|
| B1 | one `DomeGlints`, parent the session, at the dome point within 0.5 px, `emitting` true from load and through the intro |
| B2 | two real-key runs to the dome, 0 splats each (762 and 499 ticks): `emitting` true on the tick before WON and false on the WON tick; it stays false and the node stays in the tree on all 66 WON ticks checked in each run, including the entry tick |
| B3 | `emitting` true on the first tick after each replay (Enter, by key) |
| B4 | Esc pause, its own scenario: state PAUSED for 60 ticks, `emitting` and `can_process()` stayed true. Visible drift while Esc-paused still needs a windowed check |
| B5 | tree pause, its own scenario: `emitting` stays true, the node stays in the tree, and it does not process while paused |
| B6 | hidden, its own scenario: `visible = false` for 60 ticks, `emitting` stays true, and the driver never changes `visible` |
| B7 | **the same emitter object** across both replays (instance id unchanged, one instance ever) |
| B1–B3 every tick | `emitting == (state != WON)` on all 1,667 ticks; `amount` stayed 24 and `amount_ratio` 1.0 throughout |
| **A2, WON (Effect A's pending check)** | **no landing puff on the tick each run entered WON** (puffs, `SFX-LAND` count and `just_landed` checked on that tick), and none on any of the 66 WON ticks checked in each run, including the entry tick, with Space and D pressed before the prompt; closed headless |

Godot's exit messages: after the summary line the log ends with `WARNING: 32 ObjectDB instances were leaked at exit` and `ERROR: 10 resources still in use at exit`. These are Godot's cleanup messages when a headless script quits, not test failures. They are not `SCRIPT ERROR` or `SHADER ERROR`, so the wrapper passes the run, and the same kind of exit messages appeared in the existing suites before A6.

**Not provable headlessly:** that glints are drawn, drift while Esc-paused, fade after the win, or freeze visibly under tree pause; that `restart()` re-applies preprocess on replay (predicted failure 5) or clears glints left from a quick replay; that glints are present when shown again; contrast, scale and the `visibility_rect` at the screen edge. These are my checks in the game window.

### In play — Effect B (dome glints), human checks

2026-11-07, source revision `be64616`, the running game at 1280 × 720, Godot 4.7.2, Compatibility renderer, Apple M4. My own observations, in my words.

1. The glints were already visible when the dome first appeared in the intro.
   - Status: Glints were visible when the dome first appeared in the intro.
2. After I won, the glints faded gradually.
   - Status: I saw the glints fade gradually after the win. The headless test verified that emission stopped on the WON tick.
3. After I pressed Enter to replay, the jelly returned to the start and the dome was off-screen. I couldn't verify whether the glints returned immediately.
   - Status: **not verified in play** (B3, and whether `restart()` re-applies preprocess, predicted failure 5). Headless shows `emitting` true on the first tick after each replay.
4. The glints kept drifting during Esc pause and were easy to see against both the dark wall and the glass.
   - Status: verified in play (B4: visible drift while Esc-paused); contrast over the dark wall and the glass seen in play.
5. When I walked left, the glints stayed visible as long as the dome was on-screen. I didn't see a sudden pop.
   - Status: no pop at the screen edge seen in play (`visibility_rect`, predicted failure 6).
6. Turning Visible off hid the glints. Turning it back on brought them back right away.
   - Status: verified in play (B6: hidden while not visible, present again as soon as shown).
7. I didn't visually check the separate scene-tree pause. Keep the headless result for that check.
   - Status: **not checked in play** (B5); covered by the headless state test only.

**Still unverified in play:** glints back at full density right after a replay (B3, predicted failure 5), and the visible freeze under a scene-tree pause (B5).

### The process shader (Step 6)

I copied LandPuff's `ParticleProcessMaterial` into a scratch scene, made the copy unique, and converted it to a `ShaderMaterial` in the Godot 4.7.2 editor. I saved the generated shader unchanged as `godot/shaders/particles_generated.gdshader` and closed the scratch scene without saving it. The shader is 411 lines and is not used by the game. My Git status check showed only the new shader and its `.uid`.

| Item | Line(s) | What the code does |
|---|---|---|
| Shader type | 3 | `shader_type particles;` declares this as a particle shader. |
| `start()` | 257 | Sets up a particle when it starts or restarts. |
| `process()` | 309 | Updates the particle during simulation. |
| Initial velocity | 145, 296 | Line 145 picks a speed between the minimum and maximum using a seeded random value. Line 296 multiplies that speed by a direction picked within the spread and stores the result in `USERDATA1.xyz`. |
| Gravity | 343, 356, 372, 376 | Line 343 starts the force with gravity. Line 356 adds `force * DELTA` to the stored velocity. Line 372 combines that velocity with `controlled_displacement`, and line 376 assigns the result to `VELOCITY`. |
| Colour over life | 167, 384 | Line 167 samples the colour ramp using the particle’s age and multiplies the particle colour by the sample. Line 384 writes the resulting colour to `COLOR`. |
| Scale over life | 166, 396–398, 401–403 | Line 166 samples the scale curve using the particle’s age and multiplies the particle’s scale by the sample. Lines 396–398 apply it to the transform on the first frame, preserving each axis’s sign. Lines 401–403 apply the scale magnitude on later frames. |
| Setting tied to my brief | 254 | The shader samples the radial acceleration curve at the particle’s lifetime percentage and uses it to scale radial acceleration. My Effect A Revision 1 curve points are `(0, 1)`, `(0.18, 1)`, and `(0.2, 0)`. |

**Settings split.** Initial velocity, spread, gravity, radial acceleration, damping, and the colour and scale curves are used by the process shader. The particle's visible texture and blend mode belong to drawing. `z_index` controls draw order, and `visibility_rect` sets visibility bounds on the node. Amount, lifetime, one-shot, and explosiveness are emitter settings. The shader uses lifetime information during simulation, but the emitter configures the lifetime.

### Price — headless CPU (Step 7)

**Instrument.** `godot/tests/cost_effects.gd`, written by Claude Code (session 8). The chapter's Example 09 script is not in this repository, so the agent based it on this repo's own tests. At my request it was revised twice: session 8b added a separate per-landing lifecycle case and the wording "not distinguishable within spread"; session 8c added a slot limit to that case. The earlier versions are kept as `sessions/a6/session-8-cost_effects-v1.gd` and `sessions/a6/session-8b-cost_effects-v2.gd`.

**My run.** `./scripts/run-test.sh cost_effects.gd 60 300`, exit 0; raw log `logs/cost_effects_60fps_mine_20261108-001211.log`. Headless (display server `headless`, rendering method `gl_compatibility`), `--fixed-fps 60`, `max_fps` 0. Five rounds of 300 measured frames per case after 60 warm-up frames, with the case order rotated each round. **Wall** is the real time between consecutive processed frames, measured by the script. **Spread** is the largest minus the smallest of the five round means.

| Case | What it contains | Mean ms | sd ms | Round means ms | Spread ms |
|---|---|---|---|---|---|
| empty | a bare `Node2D` (control) | 0.0032 | 0.0005 | 0.0031–0.0034 | 0.0003 |
| game_off | `main.tscn` in PLAYING, effects driver and DomeGlints removed | 0.2135 | 0.0735 | 0.2109–0.2156 | 0.0047 |
| effect_a_restart | game_off + two LandPuffs reused with `restart()`, 10 ticks apart | 0.2125 | 0.0725 | 0.1976–0.2171 | 0.0195 |
| effect_a_lifecycle | game_off + the driver's per-landing spawn mirrored in the test: each puff instanced, placed, `finished` → `queue_free`, emitting; at most two live | 0.2153 | 0.0738 | 0.2091–0.2186 | 0.0095 |
| effect_b | game_off + DomeGlints kept, emitting at its steady 24 | 0.2098 | 0.0745 | 0.2000–0.2168 | 0.0168 |

**The control separates:** game_off is 0.21 ms above empty, far outside both spreads, so the script measures the game and not its own loop.

**Each effect against game_off:**
- effect_a_restart: −0.0010 ms, larger spread 0.0195 ms. This run could not distinguish it from the effects-off baseline.
- effect_a_lifecycle: +0.0018 ms, larger spread 0.0095 ms. This run could not distinguish it from the effects-off baseline. 120 puffs were created and 120 left the tree across the five rounds (24 and 24 per round).
- effect_b: −0.0037 ms, larger spread 0.0168 ms. This run could not distinguish it from the effects-off baseline.

The negative differences are not speedups: they lie inside the round-to-round spread. An unresolved difference is not a zero cost: it means this instrument, on this run, could not separate the effect's CPU work from the run-to-run variation. The brief's predictions were under 0.02 ms of added headless CPU time for Effect A and under 0.01 ms for Effect B. Those are predicted bounds, separate from this run's measured round-to-round spreads (0.0047 ms for game_off; 0.0195, 0.0095 and 0.0168 ms for the three effect cases). This run did not resolve either effect's added time, so it could not verify either bound. As the brief says, both effects are GPU nodes, so their budgets are compared on GPU time, not on this number.

**Not used: the engine-monitor columns.** The script also prints `Performance` monitor values (`engine process`, `engine physics`). In the agent's first run (`sessions/a6/session-8-agent-cost-run.log`), the empty case and the Effect A case reported identical values to four decimals (107.4364 ms, sd 57.5007), which an empty scene and a full game cannot both cost. Those columns do not measure the case, so they are left out of the price.

**Limits.**
- The gameplay effects driver is removed from every game case, so the driver's own per-frame work is in no number.
- effect_a_lifecycle mirrors the driver's spawn code inside the test, after `process_frame`, where the driver runs it in `_physics_process`. Its slot limit makes births about one tick later each cycle: 24 per 300 frames instead of 25.
- effect_a_restart contains no instancing or freeing.
- These are CPU numbers only. A headless run is not expected to draw or to run the particle process shader (the course's statement, still under CLAUDE.md's Unconfirmed list). The script reports the rendering driver as `opengl3`, so this run does not confirm the "dummy renderer" statement still held under CLAUDE.md's Unconfirmed list.

**Validation of the lifecycle case (separate from the timed run).** `godot/tests/check_lifecycle_peak.gd`, written by Claude in chat and run by me, repeats that case's setup and schedule and counts LandPuff nodes after each frame's spawns, over 300 frames after 60 warm-up frames. Before the slot limit, it found three puffs live in 25 of 300 frames, both counting all nodes in the tree and counting only those not queued for deletion. That log was later overwritten, so this result is recorded here and in the session-8c prompt (`sessions/a6/prompt-8c.txt`). After the slot limit: a peak of 2 in all 300 frames by both counts, with 24 puffs created and 24 leaving the tree during the counted frames, and the state PLAYING at the start and end (`logs/check_lifecycle_peak_60fps.log`).

Godot's exit messages (leaked ObjectDB instances, resources still in use) print after the report is written, so they do not affect the samples.

### Price — GPU (Visual Profiler)

**GPU:** Apple M4. Startup lines: Compatibility `OpenGL API 4.1 Metal - 90.5 - Compatibility - Using Device: Apple - Apple M4`; Forward+ `Metal 4.0 - Forward+ - Using Device #0: Apple - Apple M4 (Apple9)`.

**Capture 1, the shipped renderer (Compatibility).** A windowed run from the editor, left in the intro with the dome and its glints on screen; DomeGlints found in the Remote tree and left unchanged. The Visual Profiler recorded CPU timings, but every GPU reading was `0.0 ms` and the GPU graph was blank (`evidence/a6-visual-profiler-compat-gpu-zero.png`, `evidence/a6-visual-profiler-compat-intro-gpu-zero.png`).

**Capture 2, a labelled proxy (Forward+).** A run launched with `godot --path godot --rendering-method forward_plus --remote-debug tcp://127.0.0.1:6007`, so the project's saved renderer stayed Compatibility (`project.godot` unchanged). My first launch could not attach (`Remote Debugger: Unable to connect. Status: 3`) because the editor was not listening; with the editor's Debug → Keep Debug Server Open turned on, the second launch connected with no such error, and the profiler header read `GPU: Apple M4 (Apple9)`. Both launches are visible in `evidence/a6-forwardplus-terminal-two-launches.png`; `logs/a6_forward_plus_proxy_run.log` holds only the second, connected launch's output. The profiler recorded CPU timings, but every GPU reading was again `0.0 ms` and the GPU graph was blank (`evidence/a6-visual-profiler-forwardplus-proxy-gpu-zero.png`). This is not the shipped renderer, and it is not used for any budget claim.

**Result.** GPU timing was unavailable in both captures on this Mac, so no effect-off versus effect-on GPU comparison could be made for either effect. The brief's budgets (0.25 ms of GPU time for each effect at its heaviest) are **unverified**: neither effect is reported as within or over budget.

### In play — final human checks (A6, 2026-11-08)

2026-11-08, the running game (`godot --path godot`) at 1280 × 720, Godot 4.7.2, Compatibility renderer, Apple M4, from my working copy at `bfd544b`, whose `godot/` and `scripts/` are identical to `8004dea`. My own observations, in my words.

**Effect A (land puff)**
1. **Rapid landings.** I saw a puff on all five consecutive landings, with no noticeable delay or missed puff.
   - Status: a puff on every one of five rapid landings, seen in play (A1, A3). This does not show whether two puffs' crumbs visibly overlap; A4 stays unverified.
2. **Size.** It looked wider than the jelly.
3. **Contrast.** It was easy to see on the pale plate, on the dark table, and under a fork's shadow.
4. **Screen edge.** It faded normally at the screen edge.
   - Status: no pop at the screen edge seen in play (`visibility_rect`).
5. **Sauce and respawn.** I saw no puff when the jelly hit the sauce or when it respawned.
   - Status: verified in play (A2, sauce and respawn).

**Effect B (dome glints)**
6. **Size.** They looked like small sparkles next to the jelly.
7. **Contrast.** They were easy to see against both the dark wall and the bright glass.
8. **Screen edge.** They stayed visible until their part of the dome went off-screen.
   - Status: no pop at the screen edge seen in play (`visibility_rect`).
9. **Replay.** After replay, the glints were already visible when the dome first came back into view. I couldn't see the dome immediately after replay, so I can't say when the glints returned or whether they were already at full density.
   - Status: B3 and predicted failure 5 stay **unverified in play**; the glints were present when the dome came back into view.

**Gameplay boundaries**
10. I noticed nothing different about hop height, controls, forks, sauce timing, winning, or replay. This is a play observation, not a formal comparison.

**Still unverified in play:** two puffs' crumbs visibly overlapping (A4); the game's real peak (A5); a table landing beside the sauce; whether the dome is at full density right after a replay (B3); the visible freeze under a scene-tree pause (B5). GPU timing and the vsync-off FPS comparison remain as documented in "Price — GPU (Visual Profiler)".

### Fresh-clone verification (A6)

A fresh clone of the GitHub repository at `00c3530` (the SUBMISSION.md commit) into a unique temporary folder, with no `.godot` cache. The first `--import` exited 0, so the first-import crash I recorded in A5 did not occur. Every test then ran through `scripts/run-test.sh` in its stated mode.

| Run | Expected | Result |
|---|---|---|
| test_game @ 60 | 25/0 | 25/0 |
| test_slice @ 60 | 61/0 | 61/0 |
| test_keyboard @ 60 | 12/0 | 12/0 |
| test_a3_assets @ 60 | 36/0 | 36/0 |
| test_fork_warning @ 30, 60, 144 | 29/0 | 29/0 at each rate |
| test_materials @ 30, 60, 144 | 108/0 | 108/0 at each rate |
| test_land_puff_config @ 60 | 51/0 | 51/0 |
| test_land_puff_state @ 60 | 24/0 | 24/0 |
| test_dome_glints_config @ 60 | 45/0 | 45/0 |
| test_dome_glints_state @ 60 | 27/0 | 27/0 |
| cost_effects @ 60, 300 s | control separates | control separates: true; lifecycle 120 created, 120 freed |
| check_lifecycle_peak @ 60 | peak 2 | peak 2 |

Every run exited 0, and no log contained SCRIPT ERROR or SHADER ERROR. The checker in that run labelled the 14 test runs FAIL because of a bug in the checker itself: it ran in zsh, which does not split an unquoted variable, so it compared both numbers as one string. I re-parsed the same logs without re-running anything, and all 14 match; the original output and the re-evaluation are both kept in `evidence/fresh-copy-00c3530.txt`. The recorded fresh-clone run tested `00c3530`. This run did not verify the final submission revision.

## A7 baseline (before the change)

**Source revision `cb0e5e9`** (the A7 wrapper commit, directly on `a6` = `31b9e9e`). Run by me on 2026-11-16 in a temporary detached worktree (`../a7-baseline`), so the committed A6 logs in `logs/` were not overwritten. Commands drafted by the chat assistant, run by me. Godot `4.7.2.stable.official.ed1daf0bf` (`godot --version`, `/opt/homebrew/bin/godot`). Wrapper: `scripts/run-test.sh` at `cb0e5e9`, which now also fails a run whose log contains `Failed loading resource`.

**Evidence.** 18 files, copied by filename from the external baseline evidence folder into `evidence/a7-baseline/`, with nothing overwritten.

**Import.** `godot --headless --path godot --import` from an empty cache (no `godot/.godot` in the worktree): exit 0, and 0 lines matching `SHADER ERROR|SCRIPT ERROR|Failed loading resource` (`evidence/a7-baseline/import.txt`).

### Counted runs (14)

All 14 runs exited 0 with 0 failures, and every count matches the A6 count (Fresh-clone verification (A6), above). Summary: `evidence/a7-baseline/baseline-14.txt`. Logs: `evidence/a7-baseline/logs/`.

| Test @ mode | A6 | A7 baseline at `cb0e5e9` |
|---|---|---|
| test_game @ 60 | 25/0 | 25/0, exit 0 |
| test_slice @ 60 | 61/0 | 61/0, exit 0 |
| test_keyboard @ 60 | 12/0 | 12/0, exit 0 |
| test_a3_assets @ 60 | 36/0 | 36/0, exit 0 |
| test_fork_warning @ 30 | 29/0 | 29/0, exit 0 |
| test_fork_warning @ 60 | 29/0 | 29/0, exit 0 |
| test_fork_warning @ 144 | 29/0 | 29/0, exit 0 |
| test_materials @ 30 | 108/0 | 108/0, exit 0 |
| test_materials @ 60 | 108/0 | 108/0, exit 0 |
| test_materials @ 144 | 108/0 | 108/0, exit 0 |
| test_land_puff_config @ 60 | 51/0 | 51/0, exit 0 |
| test_land_puff_state @ 60 | 24/0 | 24/0, exit 0 |
| test_dome_glints_config @ 60 | 45/0 | 45/0, exit 0 |
| test_dome_glints_state @ 60 | 27/0 | 27/0, exit 0 |

**Shutdown messages.** Eight of the 14 logs contained both shutdown messages, the ObjectDB leak warning and the resources-still-in-use error: test_game, test_slice, test_keyboard, test_fork_warning at 30, 60 and 144, test_land_puff_state, and test_dome_glints_state. The other six contained neither: test_a3_assets, test_materials at 30, 60 and 144, test_land_puff_config, and test_dome_glints_config. Neither message matches the wrapper's patterns, so neither fails a run. I did not compare these 14 logs individually against their `a6` versions.

### Supplemental checks (not counted)

- **`cost_effects.gd`** with `./scripts/run-test.sh cost_effects.gd 60 300`: exit 0. `control separates: true`. The lifecycle case created and freed 120 puffs (24 per round, 5 rounds). `effect_a_restart`, `effect_a_lifecycle` and `effect_b` were each not distinguishable from `game_off` within the spread. The wall times are this run's own and were not compared with A6. Log: `evidence/a7-baseline/supplemental/cost_effects_60fps.log`.
- **`check_lifecycle_peak.gd`** with `./scripts/run-test.sh check_lifecycle_peak.gd 60`: exit 0. Peak of 2 in all 300 counted frames by both counts (in the tree, and not queued for deletion), with 24 created and 24 leaving the tree. `PEAK state after Enter: 1` and `PEAK state at end: 1`, the same lines as the A6 log. Log: `evidence/a7-baseline/supplemental/check_lifecycle_peak_60fps.log`.
- **Shutdown messages.** Both supplemental logs end with `WARNING: 8 ObjectDB instances were leaked at exit` and `ERROR: 4 resources still in use at exit`. Both messages were already present in the A6 logs (`logs/check_lifecycle_peak_60fps.log` lines 10 and 12, and `logs/cost_effects_60fps_mine_20261108-001211.log` lines 29 and 31).

## A7

Drafted by the agent (Claude Code, `sessions/a7/session-8.jsonl`, 2026-11-17) from the committed logs, evidence and commit messages, for Kiran to check. The agent had no shell in that session, so it read files and the reflog's commit subjects only. It ran no test, and it could not open older versions of logs that later runs overwrote. Where a result exists only in a commit message or a transcript, that is stated. The four HUMAN CHECK rows hold Kiran's own words from the running game (2026-11-17).

**Common to every row unless stated:** Godot `4.7.2.stable.official.ed1daf0bf`. The project renderer is Compatibility (`godot/project.godot` lines 32–33). The tests run headless through `scripts/run-test.sh`; their logs print `engine=4.7.2-stable (official)` and, for the per-tick suites, `physics_ticks_per_second=60`. The frame strips are windowed Movie Maker runs; their logs print `OpenGL API 4.1 Metal - 90.5 - Compatibility - Using Device: Apple - Apple M4`.

### Baseline (before and after)

- **Before.** Source revision `cb0e5e9`; evidence `evidence/a7-baseline/` (`baseline-14.txt`, `logs/`, `import.txt`); commit `735b200`. Kiran ran all 14 counted runs from an empty import cache: every run exited 0 with 0 failures (section "A7 baseline (before the change)" above).
- **After.** The agent ran the full regression in session 5e on the working tree committed as `5c0fb9a`. The commit message records "14 baseline counts match". The current `logs/` files at HEAD show the same 14 counts with 0 failures: `test_game` 25, `test_slice` 61, `test_keyboard` 12, `test_a3_assets` 36, `test_fork_warning` 29 at 30, 60 and 144, `test_materials` 108 at 30, 60 and 144, `test_land_puff_config` 51, `test_land_puff_state` 24, `test_dome_glints_config` 45 and `test_dome_glints_state` 27. This session could not check which commit last wrote each of those log files.
- **After r1.** Fresh-clone verification of `41297a2` on 2026-11-18 passed the empty-cache import, all 26 counted runs (including the 14 baseline runs) and all five supplemental runs. The log scan found no `SHADER ERROR`, `SCRIPT ERROR` or `Failed loading resource`.

### Pins (before and after; PINDIGEST unchanged)

- **Test:** `godot/tests/test_a7_pins.gd`, written by the agent in session 2 before any clip or wiring.
- **Before.** Source revision `fe9a1f0`; commit `fe9a1f0`. Kiran's runs: 31 checks / 0 failures, exit 0, at 60, 30 and 144 fps, with the PINDIGEST lines identical across rates. Baseline facts: press read 851, touchdown 892, LAND and low box on 892–899, IDLE 900, SCOOT-A exactly when `ptick % 14 < 7`, `flip_h` exactly when facing < 0. All 12 brief interrupt predictions passed as written. Kiran's Movie Maker capture of the pin replay (`~/Documents/a7-reference/pins-r0`, outside the repo) showed ANTIC, LAND and IDLE first at PNG 850, 891 and 899, equal to the log's `frame=` values.
- **After.** Re-run after wiring in `74fe4b5` and `5c0fb9a`, after the edges in `167f3ab` and after r1 in `9ada865`. Each commit message records 31/0 at 30, 60 and 144 with every PINDIGEST identical to `fe9a1f0`. The `167f3ab` message adds that the 60 fps log differs only in the exit-time shutdown lines.
- **Current logs.** `logs/test_a7_pins_{30,60,144}fps.log` each end `A7 PINS: 31 checks / 0 failures` and hold 11 PINDIGEST lines. I compared those lines across the three files and they are identical (for example `PINDIGEST baseline lines=429 sha256_without_frame=728442c11f246e53671db8dc611d1ac3443c68f8f8975c1e1f12b6f8ae434fcd`). The comparison with `fe9a1f0`'s digests rests on the commit messages; I could not open the `fe9a1f0` logs.

### Read-back (both clips)

- **Scoot.** `godot/tests/test_a7_scoot_readback.gd` (agent, session 3b); first run `73eba42`; current log `logs/test_a7_scoot_readback_60fps.log`: **62 checks / 0 failures**. It checks:
  - ClassDB: the properties, constants and methods it uses exist on 4.7.2.
  - Scene structure: `PlayerVisuals/FacingPivot/Scoot/ScootSprite`, with the AnimationPlayer beside `FacingPivot` and no scripts.
  - Sprite: the sheet texture at 2048 × 1024, `hframes` 2, `vframes` 1, `frame` 0, `centered` false, offset (−512, −812), position (0, 0), scale 0.106, filter LINEAR_WITH_MIPMAPS.
  - AnimationPlayer: `root_node ..`, physics callback, empty autoplay, no RESET clip, exactly one embedded library, every track of every clip resolving.
  - The clip: `scoot.tres` with one value track on `FacingPivot/Scoot/ScootSprite:frame` in DISCRETE mode. Length 14/60, step 1/60 and LOOP_LINEAR. Exactly two keys: 0 at 0 and 1 at 7/60. The key interval is 7/60, the seam (last key to length) equals one interval, and there is no key at the length. Every frame key is in 0..1.
  - It logs `KEYTIME stored 0.116666667163 exact 0.116666666667 diff 0.000000000497`.
- **Land.** `godot/tests/test_a7_land_readback.gd` (agent, session 4); first run `1bf1133` (135/0); expectations updated for r1 in `9ada865`; current log `logs/test_a7_land_readback_60fps.log`: **135 checks / 0 failures**. It checks:
  - ClassDB names.
  - The rig nodes and their rest values: LowerPivot (0, 0) at scale 1, UpperPivot (0, −20.14) at scale 1.
  - Both IDLE slices: texture, `region_rect` (0, 622, 1024, 402) and (0, 0, 1024, 622), offsets (−512, −190) and (−512, −622), `centered` false, position, scale 0.106 and filter.
  - One library, no RESET clip, every track resolving.
  - The clip: `land.tres` with length 8/60, step 1/60 and LOOP_NONE. Exactly the three rig paths, and no `LowerPivot:position` track. Each track is a value track, CONTINUOUS and LINEAR.
  - Keys: four per track, with key times within tolerance, the r1 values and transitions 2.0/1.0/0.5/1.0.
  - Shape rules: equal widths and the seam equation `UpperPivot.y = −20.14 × LowerPivot.scale.y` at every key and at sampled frames 1, 3, 5, 6 and 7. The frame-8 key equals the scene rest.
  - The frame-6 sample: width 1.0375, lower 0.8875, upper 0.9325, UpperPivot y −17.874.

### Mutations

Source revision `167f3ab`; Kiran ran `sessions/a7/mutations.sh` (written by the agent in session 6), each mutation in a detached worktree at `/Users/kiran/Documents/a7-mutate`; evidence `evidence/a7-mutations/` (`summary.txt`, `M*_diff.txt`, `M*_import.txt`, the test logs and `fail_lines.txt`); commit `c19f966`. From `summary.txt`:

| Mutation | File | Import exit | Test | Exit | Summary line | Verdict |
| --- | --- | --- | --- | --- | --- | --- |
| M1: track subname broken (`positon`) | `land.tres` | 0 | land read-back | 1 | 94 checks / 3 failures; `track problem: land track 1: UpperPivot has no property positon` | CONFIRMED |
| M2: SCOOT looping disabled | `scoot.tres` | 0 | scoot read-back | 1 | 62 checks / 1 failures; `FAIL loop_mode LOOP_LINEAR` | CONFIRMED |
| M3: a key on cell 2 | `scoot.tres` | 0 | scoot read-back | 1 | 62 checks / 2 failures; `FAIL every frame key in 0..hframes*vframes-1` | CONFIRMED |

### Fresh cache (M4)

Same run and evidence as the mutations (`167f3ab`, `evidence/a7-mutations/M4_*`, `c19f966`). The import cache was absent before the import and present after it, and the import exited 0. Land read-back 135/0 and scoot read-back 62/0, both exit 0: PASSED AS EXPECTED. As `summary.txt` puts it: "native rig: the loop modes are saved in the clip resources (land.tres LOOP_NONE; scoot.tres LOOP_LINEAR, the loop) and survive a fresh-cache import". The sheet's 2048 × 1024 size and `hframes`/`vframes` are among the scoot read-back's passing checks in that run.

### State machine

- **Structure.** `godot/tests/test_a7_visual_structure.gd` (agent, session 5c); first run `74fe4b5` (29/0). The pattern was widened for the new seek argument in `5c0fb9a`. Current log `logs/test_a7_visual_structure_60fps.log`: **29 checks / 0 failures**. It checks:
  - The mapping: LAND → `land`; SCOOT-A and SCOOT-B → `scoot`; the other 9 poses have no clip.
  - Hosting: one `player_visuals.tscn` child, with the original sprite outside `FacingPivot` and its textures kept.
  - The route: one AnimationPlayer, no AnimationTree or AnimatedSprite2D, `root_node` resolving to `PlayerVisuals`, the physics callback, no RESET clip and no method tracks.
  - Authority (a source scan of `player.gd`): only `play`/`seek`/`stop`/`pause`. Visual writes only to `facing_pivot.transform`, `scoot_node.visible` and `land_rig.visible`. No gameplay writes after `_update_visuals`. No other game script touches the visuals.
- **State, per tick.** `godot/tests/test_a7_visual_state.gd` (agent, session 5c), real game loop, input only through `Input.parse_input_event`. Current logs `logs/test_a7_visual_state_{30,60,144}fps.log`: **132 checks / 0 failures at 30, 60 and 144**. It covers:
  - a: touchdown → LAND from 0 for 8 ticks, then IDLE.
  - b: SCOOT both ways, 13 wraps, re-entries at phases 12, 13, 2, 11 and 12, 24 A/B changes with no restart.
  - c: ten interrupt replays.
  - d: LAND → SCOOT.
  - e: pause during LAND and during SCOOT.
  - f: walk-off and a fork splat.
  - On every tick it checks the clip, clip time, cell, rig, visibility and facing.
- **The 132/5 failure.** At `74fe4b5` (agent, session 5c) the state test reported 132 checks / 5 failures at all three rates. The commit message: "a LAND->SCOOT hand-off in one tick (stop then play+seek) leaves SCOOT one tick ahead; everything else exact". The agent's report in `sessions/a7/session-5c.jsonl` quotes the 60 fps log lines 4467–4469 as they were then:
  ```
  tick=8099 pose=LAND    land_ticks=1 exp_t=0.116666666667 pos=0.116666666667 diff_ticks=-0.000000
  tick=8100 pose=SCOOT-A ptick=61     exp_t=0.083333333333 pos=0.100000000000 diff_ticks=1.000000 cell=0
  tick=8101 pose=SCOOT-A ptick=62     exp_t=0.100000000000 pos=0.116666666667 diff_ticks=1.000000 cell=1   <- B shown during A
  ```
  The same report says the splat case showed the same one-tick lead (tick 10518). Pins and structure were green at that commit.
- **Cause, `fd4d855`.** The hand-off probe (agent, session 5d) tried three variants: H0 `stop()`, H1 `stop(true)` and H2 no stop. All three failed the rule at 30, 60 and 144. When `play()` is called while the AnimationPlayer is already playing a clip, its own physics update later in the same tick adds 1/60 s. Fresh entries (R1) stayed exact.
- **Fix, `5c0fb9a`.** Probe variant H3 (agent, session 5e): stop, `play(&"scoot")`, then seek to `fposmod((tick % 14)/60 − 1/60, length)`. It passed at 30, 60 and 144 for all 14 phases: 448 ticks per rate, 0 time failures and 0 cell failures (CHANGE-BRIEF.md Revision 2, `ed4f64d`). The fix applies only to the direct LAND → SCOOT entry. After it, the state test passed 132/0 at all three rates. It was re-run after r1 in `9ada865`: 132/0 at 30, 60 and 144.

### Edges

`godot/tests/test_a7_edges.gd` (agent, session 6); first run `167f3ab`; re-run after r1 in `9ada865`. Current logs `logs/test_a7_edges_{30,60,144}fps.log`: **397 checks / 0 failures at 30, 60 and 144**. The 12 interrupt cases (Version 1 table), each a separate replay with a stationary hop onto the starting plate. The jump press is sent through `Input.parse_input_event`, and `k` is the tick of the press relative to touchdown. The observed values below are from the `CASE ... observed` lines of the 60 fps log (pose/clip/visual/clip time):

| Case | Brief prediction | Observed (rel tick: pose / clip / visual / time) | Match |
| --- | --- | --- | --- |
| boundary 0, before (k −1) | buffer; LAND at 0, ANTIC at 1 | −1 FALL/–/sprite; 0 LAND/land/rig/0; 1 ANTIC/–/sprite | yes |
| boundary 0, on (k 0) | buffer; LAND at 0, ANTIC at 1 | −1 FALL; 0 LAND/land/rig/0; 1 ANTIC | yes |
| boundary 0, after (k +1) | ANTIC at 1 | 0 LAND/land/rig/0; 1 ANTIC | yes |
| boundary 2, before (k +1) | ANTIC at 1 | 0 LAND/0; 1 ANTIC | yes |
| boundary 2, on (k +2) | ANTIC at 2 | 0 LAND/0; 1 LAND/1/60; 2 ANTIC | yes |
| boundary 2, after (k +3) | ANTIC at 3 | 0–2 LAND/0, 1/60, 2/60; 3 ANTIC | yes |
| boundary 4, before (k +3) | ANTIC at 3 | 0–2 LAND; 3 ANTIC | yes |
| boundary 4, on (k +4) | ANTIC at 4 | 0–3 LAND/0…3/60; 4 ANTIC | yes |
| boundary 4, after (k +5) | ANTIC at 5 | 0–4 LAND/0…4/60; 5 ANTIC | yes |
| boundary 8, before (k +7) | ANTIC at 7 | 0–6 LAND/0…6/60; 7 ANTIC | yes |
| boundary 8, on (k +8) | ANTIC at 8 instead of IDLE | 0–7 LAND/0…7/60; 8 ANTIC | yes |
| boundary 8, after (k +9) | IDLE at 8, then ANTIC at 9 | 0–7 LAND/0…7/60; 8 IDLE/–/sprite; 9 ANTIC | yes |

In every LAND tick listed, the clip time equals `rel/60`. Every non-LAND tick listed shows the original sprite with no clip.

### Frame strips (fixtures)

All frames are **fixture** frames from `res://previews/land_preview.tscn` and `res://previews/scoot_preview.tscn`. Both previews run the real game with real key events; they are not gameplay evidence. Kiran ran each capture windowed with `sessions/a7/capture_strips.sh` (written by the agent in session 7a). The script checks every frame against the log before it keeps anything. The full sequences are outside the repository, in `~/Documents/a7-reference/captures-full/`.

The capture logs do not print the source revision. The revisions below follow the commit order: each capture was committed directly after the commit that holds its game files.

- **r0**, source revision `c19f966` (game files unchanged in `76a158c`; land keys at 0.60): `captures/land/r0/clean/`, `captures/land/r0/overlay/` (30 fps, `--debug-collisions` for the overlay) and `captures/scoot/r0/` (60 fps, one frame before, on and after two swaps and two wraps in each direction); logs beside them; commit `76a158c` (36 kept frames). Clean trigger frame 105, overlay 146, each `aligned=true`, `problems=0`.
- **r1**, source revision `9ada865` (lower height 0.55): `captures/land/r1/`, `captures/scoot/r1/`; commit `09ee716` (36 kept frames). Clean and overlay trigger frame 146, `aligned=true`, `problems=0`.
- `landing-r0` is Kiran's earlier windowed 60 fps capture of the existing game. It stays outside the repository as the gameplay reference, separate from these fixtures.

### Two clocks

- **AnimationPlayer:** `callback_mode_process` = 0 = `ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS`, read back in the saved scene (scoot read-back) and in the hosted game (structure check `route-callback-physics`).
- **Gameplay:** `player.gd` and `session.gd` run in `_physics_process`, and every A7 per-tick log reports `physics_ticks_per_second=60`. Neither clip keys a gameplay value (the land read-back requires exactly the three rig paths; scoot has exactly one track, on `ScootSprite:frame`).
- **Measured difference.** The state test logs `exp_t`, `pos` and `diff_ticks` after both updates on every tick:
  - Before the fix (`74fe4b5`): **one tick** (`diff_ticks=1.000000`) from the LAND → SCOOT switch onward, quoted above. That is the 1/60 s error the brief predicted for an extra advance on entry.
  - After the fix (current logs, 30, 60 and 144): **0 ticks**. Every `*-time-every-tick` and `*-cell-every-tick` check reports `mismatches: 0`, and none of the three state logs contains a FAIL status or a `diff_ticks` of ±1. The same lines 4467–4469 of the current 60 fps log show `diff_ticks=-0.000000`, `0.000000` and `-0.000000`, with cell 0 on both SCOOT-A ticks.

### Predicted failure 6 (the float32 SCOOT key): did not occur

The second key is stored as 0.116666667163 s (scoot read-back `KEYTIME`). The entry-order probe (`fc175e1`, agent session 5b, `logs/probe_a7_entry_order_{30,60,144}fps.log`) found no late swap. In H3, all 32 ticks per rate expected at 7/60 show cell 1 (Revision 2). The state test's `all-runs-scoot-swap-tick-shows-cell-1` passes at all three rates; at 60 fps it reports `swap_ticks: 29, mismatches: []`. After pause, SCOOT resumed exactly on the swap tick at 7/60 with cell 1 (case e).

### Untested: pause during LAND, then SCOOT on the first enabled tick

Revision 2 keeps the plain seek, not the −1/60 seek, when SCOOT starts on a resume after a pause. That is the agent's call, accepted by Kiran: `fd4d855` measured the extra 1/60 only when the AnimationPlayer was playing, and a paused AnimationPlayer is not playing. No test covers this case. It is recorded as an untested edge, not a pass.

### Not reachable through real input: LAND resume after an override

The state log prints `CASE f-override-resume: NOT REACHABLE THROUGH REAL INPUT. Every override (SPLAT, REFORM, WON) ends through reset_at(), which sets land_ticks = 0 ... not counted as a pass (CHANGE-BRIEF.md Revision 1). The same synced resume is checked through pause (case e).` The safeguard stays in `player.gd`. The pause cases passed: LAND froze at 2/60 for 17 ticks and resumed at 3/60, and SCOOT froze for 15 ticks and resumed at 7/60 on the swap tick with cell 1 (`e-*` checks).

### `capture_poses.gd` output change

The Step 5 plan (`14b9b5e`, `sessions/a7/session-5a.jsonl`) flagged that `godot/tests/capture_poses.gd` (supplemental, not counted) forces LAND and SCOOT through `override_pose` while the player is disabled (its lines 53–57). After wiring, its LAND and SCOOT screenshots would therefore show the new visuals held paused instead of the old drawings. The A7 sessions did not edit it. The repository records no run of `capture_poses.gd` after wiring, so the actual output change is unobserved.

Not run after wiring. Its LAND and SCOOT images are expected to change (Step 5 plan, session 5a); it is not a counted suite.

### Claude against Kiran (strip readings)

Kiran wrote each verdict before the Claude reading it is paired with, except the prediction, which Claude wrote before the r1 capture existed. All entries are in TUNING.md.

| Strip | Claude (agent) | Kiran |
| --- | --- | --- |
| land r0 | "Claude's reading of r0" (session 7b, `9ada865`): every kept frame agrees with the phase table. The hold shows as two identical stills (106, 107), but at normal speed it lasts about 50 ms and "can blend into the rise". Claude could not judge smoothness, odd ticks, a one-pixel seam line or feel, and could not see the player box in the overlay. | r0 verdict (`76a158c`, written first): impact, hold and rise read in order; no obvious seam; feet planted at quarter speed; no pop at IDLE; "the hold was easier to see frame by frame". |
| land r1, before capture | "Claude's prediction" (`9ada865`): about 1 game px flatter at rig 2 and 4 (deepest about 43 px), no visible change at 0, 6 and IDLE; "the r1 strip will look almost the same as r0"; the hold will not be noticeably easier to see at normal speed. | — |
| land r1 | "Claude's comparison" (this session): FALL, rig 0, rig 6 and IDLE look the same as r0. At rig 2 and 4, any change is at most about 1 px, inside the ±2 px estimate error, so the prediction is not contradicted but cannot be confirmed from unzoomed stills. Crumbs differ. | r1 verdict (`09ee716`, written first): "I could barely tell r0 and r1 apart" at normal speed; easier to see in Preview at rig 2 and 4, slightly flatter and held; feet planted, no visible seam, same IDLE spot; kept r1. |
| scoot r0, r1 | No Claude reading of the scoot strips is recorded. | No Claude reading of the scoot strips was made; Kiran's in-play checks above cover the scoot loop. |

### HUMAN CHECK rows

- **Cycle seam over at least five normal-speed SCOOT wraps:** Kiran, in the running game at 1280 x 720, 2026-11-17: "Jelly moved smoothly the whole time. I didn't notice a pause or jerk when the pose repeated." Follow-up, 2026-11-18: "I watched five full SCOOT loops at normal speed, and all five looked smooth."
- **The action in play, with an interrupt in each phase (startup, active, recovery, end):** Kiran, in the running game at 1280 x 720, 2026-11-17: "Jelly landed smoothly and rose back up. When I pressed jump in midair, it landed without hopping again. When I pressed jump as it touched down, it hopped again right away. It also hopped when I pressed just after landing." At --time-scale 0.25: "At quarter speed, I could clearly see Jelly flatten on impact, hold the flat shape briefly, and then rise. I tried pressing jump while Jelly was at its flattest and again on a separate landing while it was rising. Jelly hopped again both times."
- **Registration (feet at the A/B swap and the wrap, both facings; the IDLE hand-off):** Kiran, in the running game at 1280 x 720, 2026-11-17: "Jelly's bottom edge stayed in contact with the plate while scooting, even as the pose changed." Follow-up, 2026-11-18: "In the r1 frame strip, Jelly’s bottom edge stayed aligned with the plate through the pose swap and the loop restart in both directions."
- **Against the darkest and lightest backgrounds:** Kiran, in the running game at 1280 x 720, 2026-11-17: "I could clearly see the scoot pose changes and the landing squash in both areas."

### The point where I disagreed with Claude (A7)

Kiran: In its r1 comparison (TUNING.md, "A7 — landing, r1: Claude's comparison"), Claude could not confirm a visible difference at rig frames 2 and 4, because the change was inside its ±2 px estimate from unzoomed stills. I saw r1 slightly flatter at frames 2 and 4 in Preview and kept it. I agreed with Claude's prediction that at normal speed the two versions would be hard to tell apart.

## A9

Written by Claude Code (session 04), from the runs in this session and the reports of sessions 01 and 03. A9 section reviewed by Kiran, 2026-12-11; he confirmed in chat that it is accurate.

- **Source revision:** `ccdc925` (`git log -1 --format=%h`), plus this session's uncommitted changes:
  - `godot/tests/a9_base.gd` (one added check);
  - new: `godot/tests/cost_ai.gd`, `godot/tests/cost_ai_fixture.gd` and `teach/`.
  No game file changed in session 04.
- **Engine:** Godot 4.7.2.stable.official.ed1daf0bf. **Renderer:** Compatibility (`gl_compatibility`), headless for every run below.
- **Wrapper:** the A9 handout `scripts/run-test.sh`, log `logs/<project>_<test>_<rate>.log`.
- **Physics:** 60 ticks/s, stated in `godot/project.godot`, `teach/starter/project.godot` and `teach/solution/project.godot`.

### Earlier suites: baseline before and after

| Run | Before (session 01, at `0e349ea`; `sessions/a9/01-report.md`, Part B) | After (session 03; `sessions/a9/03-review-bundle.txt`, section 3) |
|---|---|---|
| test_game @60 | 25/0 | 25/0 |
| test_slice @60 | 61/0 | 61/0 |
| test_keyboard @60 | 12/0 | 12/0 |
| test_a3_assets @60 | 36/0 | 36/0 |
| test_fork_warning @30/60/144 | 29/0 ×3 | 29/0 ×3 |
| test_materials @30/60/144 | 108/0 ×3 | 108/0 ×3 |
| test_land_puff_config / _state @60 | 51/0, 24/0 | 51/0, 24/0 |
| test_dome_glints_config / _state @60 | 45/0, 27/0 | 45/0, 27/0 |
| test_a7_pins @30/60/144 | 31/0 ×3 | 31/0 ×3 |
| test_a7_scoot_readback / land_readback @60 | 62/0, 135/0 | 62/0, 135/0 |
| test_a7_visual_structure @60 | 29/0 | 29/0 |
| test_a7_visual_state @30/60/144 | 132/0 ×3 | 132/0 ×3 |
| test_a7_edges @30/60/144 | 397/0 ×3 | 397/0 ×3 |
| cost_effects @60 (supplemental) | control separates; effects not distinguishable within spread | same verdicts |
| check_lifecycle_peak @60 (supplemental) | peak 2; 24 created / 24 left | same |
| probe_a7_entry_order @30/60/144 (supplemental) | 96 runs | 96 runs |

All 26 counted and 5 supplemental runs exited 0 both times. Session 04 changed no game code, so these runs were not repeated; the session 03 logs (`logs/godot_<test>_<rate>fps.log`) are the evidence. `git diff 0e349ea --stat -- godot/tests/` lists only new files (`a9_base.gd` and the 12 `test_a9_*.gd`), so no earlier test was edited.

### A9 rule tests (R1–R11, RR)

**Mode:** headless, through the wrapper. The jelly is driven only by real key events (`Input.parse_input_event` + `Input.flush_buffered_events`) through the game loop. A sampler at physics priority 1000 records state; the tests make read-only queries only.

Every test asserts `Engine.physics_ticks_per_second == 60` first. Its second check, `brief-values-pinned` (added in session 04), pins the tuning block to 220, 125, 6, 72, 48, 7, 18 and 17. That is why each count is one higher than in session 03.

| Test @ rate | Rule | Exit | Summary (log:line) |
|---|---|---|---|
| test_a9_detection @60 | R1 | 0 | A9 DETECTION: 10 checks / 0 failures (`logs/godot_test_a9_detection_60fps.log:267`) |
| test_a9_aim @60 | R2 | 0 | A9 AIM: 7 / 0 (`logs/godot_test_a9_aim_60fps.log:175`) |
| test_a9_commit @60 | R3 | 0 | A9 COMMIT: 20 / 0 (`logs/godot_test_a9_commit_60fps.log:667`) |
| test_a9_strike @60 | R4 | 0 | A9 STRIKE: 18 / 0 (`logs/godot_test_a9_strike_60fps.log:393`) |
| test_a9_cooldown @60 | R5 | 0 | A9 COOLDOWN: 9 / 0 (`logs/godot_test_a9_cooldown_60fps.log:258`) |
| test_a9_events @60 | R6 | 0 | A9 EVENTS: 33 / 0 (`logs/godot_test_a9_events_60fps.log:1305`) |
| test_a9_respawn @60 | R7 (a), (b), (c) | 0 | A9 RESPAWN: 19 / 0 (`logs/godot_test_a9_respawn_60fps.log:798`) |
| test_a9_freeze @60 | R8 | 0 | A9 FREEZE: 8 / 0 (`logs/godot_test_a9_freeze_60fps.log:309`) |
| test_a9_level1 @60 | R9 (plus the earlier suites above) | 0 | A9 LEVEL1: 12 / 0 (`logs/godot_test_a9_level1_60fps.log:21`) |
| test_a9_harmless @60 | R10 | 0 | A9 HARMLESS: 62 / 0 (`logs/godot_test_a9_harmless_60fps.log:113`) |
| test_a9_debug @60 | R11 (automated part) | 0 | A9 DEBUG: 8 / 0 (`logs/godot_test_a9_debug_60fps.log:875`) |
| test_a9_rates @30 | RR | 0 | A9 RATES: 5 / 0; Telegraph 72 physics ticks, 1.200000 s, one frame 0.033333 s (`logs/godot_test_a9_rates_30fps.log:176–178`) |
| test_a9_rates @144 | RR | 0 | A9 RATES: 5 / 0; Telegraph 72 physics ticks, 1.201389 s, one frame 0.006944 s (`logs/godot_test_a9_rates_144fps.log:176–178`) |

None of these logs contains `SHADER ERROR`, `SCRIPT ERROR` or `Failed loading resource`.

**Pin mutation:**
- `AI_DETECT_PX` was temporarily set to 200.0 in `slice_tuning.gd`.
- Result: `FAIL brief-values-pinned: detect 200.0 (220) ...`, exit 1 (`logs/godot_test_a9_detection_60fps_mutation_detect200.log:4`).
- The file was restored from a backup; `git diff --stat` on it was empty, and the clean rerun gave 10/0.

### Assertions against the brief (session 04 review)

| Rule | What is asserted | Expected value | Tolerance |
|---|---|---|---|
| Precondition | `Engine.physics_ticks_per_second` | 60 | exact |
| Values | `brief-values-pinned` | 220.0, 125.0, 6, 72, 48, 7, 18, 17 | exact |
| R1 | Idle → Track and Track → Idle on the crossing tick (dx ≤ 220 / dx > 220); presence loss within 1 tick | 220 px | the crossing tick itself, stricter than "within 1 tick"; the one-tick-late control must fail |
| R2 | Telegraph on the 6th consecutive tick with dx ≤ 125; reset on leaving; Revision 1's Track-tick count | 125 px, 6 ticks | exact tick |
| R3 | Telegraph ticks 0–71 consecutive; Stab − Telegraph | 72 | exact |
| R4 | DOWN, HOLD, Retract lengths; Stab length | 7, 18, 17; 25 | exact; literal 7, 18, 17 also asserted |
| R5 | Idle n = 0–47 while in the band; Track on Idle tick 48; Telegraph on tick 53 | 48 | exact |
| R6 | `warning` on Telegraph tick k; 0 in Idle and Track; one shadow and one down event per attack on the start ticks | (k + 1) / 72 | abs 1e-9 (float) |
| R7 | held at once, or finish then hold; fresh cooldown on return; the other fork's Stab on Telegraph tick 72 | 48, 72, 25, 17 | exact |
| R8 | frozen in intro, pause and win; resumes by 1 tick | +1 | exact |
| R10 | soundness and coverage over k = 0–200 | the brief's known-safe table | exact |
| R11 | state-trace MD5 with debug on and off | equal | exact |
| RR | Telegraph physics ticks; game time | 72; 1.2 s | exact; ≤ one frame period + 1e-6 s (float) |

Nothing is looser than CHANGE-BRIEF.md and Revision 1. The only tolerances are float epsilons: 1e-9 on `warning`, and 1e-6 s added to RR's one-frame tolerance.

### CPU cost (CHANGE-BRIEF.md §4.7)

**Setup:**
- `godot/tests/cost_ai.gd` with the test-only fixture `godot/tests/cost_ai_fixture.gd`: the real session, with only `_build_level()` overridden.
- Three cases:
  - `empty`: a bare Node2D;
  - `forks_off`: table, one plate and the jelly;
  - `forks_8`: the same, plus 8 REACTIVE forks at ±135, ±160, ±185 and ±210 px from the jelly. The jelly is inside every 220 px detection band and outside every 125 px strike band, so all 8 track every tick. Debug views are hidden.
- 60 warm-up frames, then 300 timed frames per case. `--fixed-fps 60`: one physics tick per frame.
- Three fresh processes, one wrapper call each: `./scripts/run-test.sh cost_ai.gd 60 300`.
- CPU: `Apple M4` (`sysctl -n machdep.cpu.brand_string`).

**Timed:** wall time between consecutive process frames, which is one whole engine frame: its physics tick, where the session's `_advance_forks()` calls each fork's `advance()`, plus its idle step and the dummy render. The engine monitors `TIME_PHYSICS_PROCESS` and `TIME_PROCESS` read 0.0000 ms headless, so they are recorded but not used.

**Conditions:** each run checked them after the timed loop. The session was in PLAYING; in forks_8, all 8 forks were in TRACK with ticks in state 361 ≥ 300 measured; no debug view was visible.

| Run | Log | Evidence | empty | forks_off | forks_8 | forks_8 − forks_off | Per fork |
|---|---|---|---|---|---|---|---|
| 1 | `logs/godot_cost_ai_60fps_run1.log` | `evidence/cost-ai-1796873192.6552.json` | 0.0025 ms | 0.0660 ms | 0.1472 ms | 0.0812 ms | 0.01015 ms |
| 2 | `logs/godot_cost_ai_60fps_run2.log` | `evidence/cost-ai-1796873193.19657.json` | 0.0022 ms | 0.0710 ms | 0.1446 ms | 0.0736 ms | 0.00921 ms |
| 3 | `logs/godot_cost_ai_60fps_run3.log` | `evidence/cost-ai-1796873193.65203.json` | 0.0022 ms | 0.0798 ms | 0.1391 ms | 0.0593 ms | 0.00742 ms |

**Spread:**
- Per-fork cost ranges from 0.00742 to 0.01015 ms (range 0.00273 ms, mean 0.00892 ms).
- Across runs, the case means spread by 0.0138 ms (forks_off) and 0.0081 ms (forks_8).
- The forks_8 − forks_off difference (0.0593–0.0812 ms) is larger than either spread, so it is resolved.
- The control separates: forks_off − empty is +0.0635 to +0.0775 ms.

**Verdict: meets budget.** Every run is under 0.02 ms per fork per tick; the highest, 0.01015 ms, is about half the budget. That is ≤ 0.081 ms per tick for 8 forks against the 0.16 ms budget, on this machine, headless, with all 8 forks in Track.

**Failed first attempt:** `logs/godot_cost_ai_60fps_attempt1.log` and `evidence/cost-ai-1796872988.64068.json` (`"conditions_held": false`). A SCRIPT ERROR in the script's own setup skipped the intro-skip key, so the forks were not in Track for the whole measurement. It is not used for the verdict (`teach/DEBUGGING.md` B2).

### Exercise checks (CHANGE-BRIEF.md §5)

**Setup:**
- Each project was imported once with `godot --headless --path teach/<project> --import`; exit 0 for both.
- The checks in `teach/{starter,solution}/tests/` are byte-identical: `cmp` reported no difference for `check_base.gd`, `check_detection.gd`, `check_telegraph.gd` and `check_recovery.gd`.
- Apart from `project.godot`'s name, the projects differ only in the three learner files (`diff -rq`).

**Results:** run with `GODOT_PROJECT=teach/<project> ./scripts/run-test.sh <check>.gd 60`.

| Check | Project | Exit | PASS / FAIL lines | Message(s) printed | Log |
|---|---|---|---|---|---|
| check_detection | solution | 0 | 8 / 0 | none | `logs/solution_check_detection_60fps.log` |
| check_telegraph | solution | 0 | 6 / 0 | none | `logs/solution_check_telegraph_60fps.log` |
| check_recovery | solution | 0 | 7 / 0 | none | `logs/solution_check_recovery_60fps.log` |
| check_detection | starter | 1 | 4 / 4 | `The fork did not start tracking on the first tick the jelly was within 220 px (dx = 220). Switch Idle -> Track when dx <= 220 (<=, not <).` and 3 more, one per failed assertion | `logs/starter_check_detection_60fps.log` |
| check_telegraph | starter | 1 | 4 / 2 | `Stab never started. Count the Telegraph ticks and switch to Stab when 72 have passed (Telegraph ticks 0 to 71, Stab on tick 72).` (both runs) | `logs/starter_check_telegraph_60fps.log` |
| check_recovery | starter | 1 | 2 / 5 | `The Stab must show 7 ticks going down (DOWN), then 18 ticks held down (HOLD). ...`, `The fork never left Stab. ...` and 3 "could not be checked" messages | `logs/starter_check_recovery_60fps.log` |

- No teach log contains `SHADER ERROR`, `SCRIPT ERROR` or `Failed loading resource`, so every starter failure is an assertion failure.
- Each §5 failure message is printed only when that particular mistake is observed. A do-nothing stub doesn't make those mistakes, so the starter prints the messages for the assertions it does fail.

**Typical wrong answers** (copies of teach/solution with one §5 mistake each, `GODOT_PROJECT=/tmp/a9-wrong-exN`):

| Exercise | Mistake | Exit | PASS / FAIL | §5 message printed word for word | Log |
|---|---|---|---|---|---|
| 1 | count builds up across separate visits (no reset) | 1 | 6 / 2 | `Telegraph started after interrupted contact. Reset the counter when the jelly leaves the strike band.` | `logs/a9-wrong-ex1_check_detection_60fps.log:21` |
| 2 | countdown cancelled when the jelly leaves range | 1 | 5 / 1 | `Leaving range changed the attack time. Finish the committed countdown independently of detection.` | `logs/a9-wrong-ex2_check_telegraph_60fps.log:24` |
| 3 | cooldown never started (reacts on Idle tick 1) | 1 | 5 / 2 | `The fork reacted before its 48-tick cooldown finished. Keep it Idle until the cooldown expires.` | `logs/a9-wrong-ex3_check_recovery_60fps.log:21` |

Each message was checked against CHANGE-BRIEF.md §5 with a fixed-string whole-line grep (`grep -qxF`).

**Rerun, 2026-12-09, session 05 (CHANGE-BRIEF.md Revision 2).** `common/provided.gd` was removed from both projects; Exercises 2 and 3 now reach their starting state through a fixed rig in their own fork script (`ex2_commit/ex2_fork.gd`, `ex3_recover/ex3_fork.gd`; `teach/DEBUGGING.md` D4). After a fresh `--import` of each project, all 9 checks above and the 3 wrong-answer copies (rebuilt in `/tmp/a9s05/a9-wrong-exN`) were rerun. Every exit code, PASS / FAIL count and message is the same as in the tables; only TRACE lines changed (Track now starts on the first strike-band tick, and the on-screen aim count stays 0 in Exercises 2 and 3). The check files are still byte-identical (`cmp`). Control: the Exercise 2 rig's logic in the Exercise 1 stub fails `check_detection` 3 / 5 (`logs/a9-rigcopy-ex1_check_detection_60fps.log`).

**Session 15 rerun after the interrupted session 14 (2026-12-11): all counts match.** 31 earlier runs, 13 A9 runs, three `cost_ai.gd` runs (per fork 0.00925, 0.00895, 0.01001 ms; `evidence/a9-session15-rerun/godot_cost_ai_60fps_s15_run{1,2,3}.log`) and six teach checks, on the working tree at `0304bda` plus uncommitted documentation; no log contains an error pattern. Index of every session 15 log (path, test, rate, final result line): `evidence/a9-session15-rerun/INDEX.md`.

### Human checks

| Check | Owner | Result |
|---|---|---|
| Debug view in play (Level 2, F3): does it show the decision the tests assert? (R11) | Kiran | PENDING at session 04; **DONE 2026-12-10** (gameplay pass 1, below) |
| Telegraph readability and fairness in play, several runs of each scenario (§4.6: single fork, two adjacent forks, respawn on a reactive checkpoint) | Kiran | PENDING at session 04; **DONE 2026-12-10** (gameplay passes 1 and 2, below) |
| L on Level 1's win screen loads Level 2; N only mutes; Enter replays | Kiran | PENDING at session 04; **DONE 2026-12-10** (gameplay pass 1, below) |
| Fresh-clone walkthrough (clone, import, run the game, both teach projects and every check) | Kiran | PENDING at session 04; **DONE (assisted) 2026-12-10** (below) |
| Learner tryout (objective 4, the learner's explanation) | Kiran | PENDING at session 04; **DONE 2026-12-10** (participant AN, Exercise 1; below) |

### A9 human checks: gameplay pass 1 (Kiran, 2026-12-10, revision 04886aa, Godot 4.7.2, Compatibility, macOS)
| Check | Result | Kiran's observation (summary; full text in sessions/a9/A9-HUMAN-RECORD.md) |
|---|---|---|
| Debug visualization (HUMAN CHECK) | PASS | Fn + F3 shows bands, states, aim, cooldown and the tracking line; entering blue gives Track and the yellow line, leaving gives Idle |
| In play, Level 1 boundaries (HUMAN CHECK) | PASS | fixed-rhythm forks; N mutes music only and restores it; Esc freezes and resumes; win text unchanged; Enter restarts; L loads Level 2 |
| In play, Level 2 scenarios (HUMAN CHECK) | PASS | warning clear without debug, enough time to dodge; pause freezes warning and tick counter; crossing right after the rise works; neighbouring warnings distinguishable; respawn protected, then a brief rest |
| Not observed in pass 1 | PENDING after pass 1; observed in gameplay pass 2 (below) | movement feel, F3 in the Level 1 intro, aim 1 to 6, rim targeting, plate 3 rim, Level 2 win screen |
| Fresh-clone walkthrough (HUMAN CHECK) | PENDING after pass 1; DONE (assisted) 2026-12-10, below | |
| Tryout (HUMAN CHECK) | PENDING after pass 1; DONE 2026-12-10, below | |

### A9 assisted fresh-clone walkthrough — 2026-12-10

Clone revision: b925fd4. Both imports succeeded. Untouched Ex1 failed on assertions as expected (4 PASS, 4 FAIL). Assisted implementations passed Ex1 8/8, Ex2 6/6 and Ex3 7/7, with no script errors.

Evidence: logs/a9-walkthrough-assisted_check_*_60fps.log and sessions/a9/A9-HUMAN-RECORD.md.

Finding: identifying the correct Terminal and working directory required help. Independent learner tryout: PENDING at the time of the walkthrough; done later the same day (participant AN, row below).

| Check | Result | Evidence |
|---|---|---|
| Inspect-and-revise (observation-driven) | DONE 2026-12-10 | observation: the walkthrough's setup difficulty (which Terminal and folder) and Fn + F3 on the tested Mac; revision: TUTORIAL.md "Getting started" location step with cd and pwd, plus the Fn + F3 note (approved by Kiran) |
| Tryout (HUMAN CHECK) | DONE 2026-12-10 | participant AN (initials, consent given), in person, fresh clone at 8ce8391, Exercise 1, about 18 min, one boundary hint plus help locating files; check_detection 8/0 PASS (evidence/a9-tryout-AN/); tutorial change: first-tick worked example. Full record: sessions/a9/A9-TRYOUT-AN.md |
| In play, gameplay pass 2 (HUMAN CHECK) | DONE 2026-12-10 | movement smooth; Fn+F3 skips the Level 1 intro with no bands; aim seen rising then 0 at Telegraph (a 6 not visually confirmed; by design aim resets on the transition tick); rim still targeted (125 px); plate 4 tracks from plate 3's rim without telegraphing; Level 2 win screen replays and F3 still toggles. All gameplay rows observed. |
| Final film viewing (HUMAN CHECK) | DONE 2026-12-10 | Kiran watched the first final render (SHA-256 08eec095…5a7c) and asked for "Hello" instead of "Hallo"; he watched the re-render `claude-liam-jelly-hop-a9.mp4` (10:47.9, SHA-256 c698b365…6873) and found no issues. sessions/a9/A9-HUMAN-RECORD.md section 8; youtube/claude-liam-jelly-hop-a9/CAPTURE.md, "Session 12: greeting fix" |
| Upload and reviewer access (HUMAN CHECK) | DONE 2026-12-10 | YouTube unlisted https://youtu.be/Pre605xu2Gk, uploaded from that original file; the video plays in a logged-out private window and the GitHub repository opens logged out (Kiran). sessions/a9/A9-HUMAN-RECORD.md section 8 |
