# PROJECT BRIEF — Jelly Hop: Fork From Above

CSYE 7270 A8 · Kiran Gowda · 2026-11-27 · from `a7` (`57ce3c1`)

## 1. What is it?

A jelly cube hops across dinner plates, dodging forks that stab down from above. The artifact will be a finished vertical slice in Godot 4.7 (GL Compatibility renderer), playable in a browser via web export, with macOS desktop as fallback: title screen, existing level, new second level, end screen, and a test report a stranger can rerun.

## 2. Why would anyone care?

It is for someone who wants a short, focused timing challenge. It will give them one threat to master: a fork that strikes after a growing shadow warns. Super Mario Bros. (NES) World 1-1, which I played, introduces one new thing at a time, but what it introduces is variety: Goombas, blocks, pipes, pits, power-ups. Jelly Hop will apply that idea to one threat the jelly can only dodge, never defeat: the second level will introduce one fork rhythm at a time, then combine them.

## 3. Who opens it, and what do they do in the first sixty seconds?

Target role: gameplay programmer. Reader: a lead engineer. In their first sixty seconds, they will open the web build and be playing, then open TEST-REPORT.md and find one command that reruns the suite. No one other than me has played it yet (TEST-REPORT.md line 7), so whether a new player can start within sixty seconds is untested. Today the controls appear only on the pause screen; a title screen showing them will be built.

## 4. What does it prove about me?

Shown: shaders (`a5`), particles (`a6`) and animation (`a7`), each with its own CHANGE-BRIEF.md and headless tests (`test_fork_warning.gd`; `test_land_puff_*`, `test_dome_glints_*`; `test_a7_*`). Directing an agent with scoped tools: transcripts in `sessions/`, rules in CLAUDE.md and AGENTS.md, and `sessions/a7/launch.sh` (`fc175e1`), which limited each session's tools and edit paths; TEST-REPORT.md records where I disagreed with Claude (A7 r1, rig frames 2 and 4). Profiling: a headless CPU cost run of the A6 effects (TEST-REPORT.md, "Price — headless CPU"); GPU readings were 0.0 ms. I will measure the web build's frame time on a named machine and browser. A reviewer could fairly conclude that I specify behaviour before building it and test it through the real game loop, but nothing about other players' experience.

## 5. What is in, what is out, what comes first?

Out of scope: more than two levels (exactly two); a save system; any controls other than the keyboard.

First to run: a bare web export of the existing level, before new level work. It ran if it loads in a browser and plays from start to the dessert dome; I will record browser and machine.

## 6. What could sink it?

No export presets exist, and web export behaviour is unverified: browsers block audio until the player interacts, and effects may perform differently. I will export the existing level first, log what breaks in FRICTIONAL.md, and fall back to macOS desktop if web fails.

## 7. Why this project?

Godot, GDScript, shaders, particles and game animation were new to me this semester (tags `a5`, `a6`, `a7`). Before this course I had around five years of software development experience. Verification shown in this repo: pins before changes (`fe9a1f0`); a 132/5 failure fixed (`74fe4b5`, `5c0fb9a`); fork warning 29/0 (TEST-REPORT.md §A5.3); 26 counted runs passed on `41297a2` (`6fcf833`). I chose Jelly Hop because I want to turn the work I have built throughout the course into a finished, playable piece.

## Exists today

- Level 1: six plates, five forks, dome goal — `a7` (`57ce3c1`)
- Intro title card and "SAFE!" overlay (not screens) — `a7`
- Keyboard controls, shown on the pause screen — `a7`
- Fork-warning shader, 29/0 at 30/60/144 fps — `a5` (`339507d`)
- Puff and glint particles, CPU cost run — `a6` (`31b9e9e`)
- `scoot` and `land` clips with A7 tests — `a7` (`57ce3c1`)
- Scoped agent launcher — `fc175e1`
- Fresh-clone verification script — `6fcf833`

## Will exist

- Title screen showing the controls
- End screen
- Second level of fork rhythms
- Export presets and a web build (macOS fallback)
- Web frame-time measurement
- FRICTIONAL.md export entries
- Test report with one rerun command
