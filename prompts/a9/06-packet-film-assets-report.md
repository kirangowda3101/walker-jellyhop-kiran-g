Read CLAUDE.md first, then:
- CHANGE-BRIEF.md (with Revisions 1 and 2);
- A9-CHECKLIST.md;
- sessions/a9/05-review-bundle.txt (your session 05 report);
- teach/REPORT.md;
- youtube/claude-liam-jelly-hop-a9/ (BEAT-SHEET.md, COVERAGE-PLAN.md, CAPTURE.md, sources.md);
- the godot-walkthrough (alias of ~/Documents/brutalist.art/skills/make/godot-waikthrough/), show-tell and your-turn skill instructions.

Session 05's work is committed. Kiran's decisions are below. This session works through the parts in order. **Do Part 1 first and finish it before anything else**, because Kiran writes the tutorial from it while you work.

**Standing rule.** When you hit a minor compatibility issue, choose the smallest solution that preserves existing behaviour, note it, and continue. Stop only for a genuine requirement conflict or a blocker you cannot resolve. Never satisfy a check by hiding something from what it observes.

## Kiran's decisions (2026-12-09)

1. **The Ex2 and Ex3 rigs are approved.** Label them clearly as scripted scaffolding, and explain why their Track timing and aim display differ from Exercise 1.
2. **Film coverage.** Add short shots of L loading Level 2 from Level 1's win screen, Esc pause freezing the forks mid-telegraph, and Level 1 keeping its fixed cycle (forks not reacting). Show stays the longest segment, and the whole film stays under 15:00.
3. **Use actual Godot gameplay captures** (the real game rendered by Godot). Label scripted input honestly on screen. Human playtesting is a separate, pending requirement; never present scripted captures as human play.
4. **Explain uses a primary source:** Jeff Orkin, "Three States and a Plan: The AI of F.E.A.R." (GDC 2006). Drop the Dark Souls blog analysis. The committed-telegraph rule is introduced as **our own design choice**, not attributed to any game.
5. **Excerpt session 05's transcript** the same way as 03 and 04, and keep the raw file out of git.

## Part 1 — Tutorial packet (FIRST): `sessions/a9/TUTORIAL-PACKET.md`

Facts only, for Kiran to write teach/TUTORIAL.md from. **Do not write tutorial prose.** Take every item from the actual files and logs, with file:line references:

1. **Opening the projects:** the exact steps to open teach/starter and teach/solution in Godot 4.7.2, including the import step, and the main scene, if one is set.
2. **Per exercise (ex1, ex2, ex3):**
   - the scene path;
   - the learner file and the exact function(s) to fill in, with their signatures and the stub's current body;
   - what the scene provides;
   - the `Brain` fields and states the learner can use (names and meaning);
   - which objective it maps to.
3. **Clock conventions:**
   - when the tick counter increments;
   - what tick 0 means;
   - why comparisons are `>=` against 6, 72, 25 (7 + 18), 17 and 48;
   - how the cooldown ignores the jelly on Idle ticks 0–47;
   - that everything counts physics ticks at 60 per second, never frames or delta.
4. **The check commands**, exactly as run from the repo root, for the starter and the solution.
5. **Expected outputs**, quoted from the real logs:
   - each check's starter output (the PASS/FAIL lines and the first failure message);
   - its solution output (the summary line);
   - the three typical wrong answers, with what they print (Revision 2 evidence).
6. **The Ex2/Ex3 scaffolding:** what the rig does, why Track starts at the strike band and the aim display stays 0 there, and why the rig doesn't reveal Exercise 1's answer.
7. **The debug view and state display** in the teaching scenes: what's on screen and how to read it.
8. **Extension challenge**, attemptable from the repository with no new check required. Propose 2–3 options with a one-paragraph spec each, and recommend one. For example: a "lost track" timeout that drops Track back to Idle after N ticks without aim; a second fork that must not telegraph while its neighbour is striking; a randomized but seeded telegraph length with a determinism note. Each option says which file the learner would edit and how they can verify it with the debug view, and that it is optional.
9. **The Level 2 entry routes** for the game itself: `godot/game/level2.tscn` with F6, and L on Level 1's win screen (not shown on screen, by design).

## Part 2 — Label the scaffolding (decision 1)

- Add a clear header comment to `ex2_fork.gd` and `ex3_fork.gd` in **both** projects: "SCRIPTED SCAFFOLDING — not part of the technique. It reaches Telegraph by a fixed rig so this exercise works even if Exercise 1 isn't done; real detection is Exercise 1." Also say why Track timing and the aim display differ.
- If the scene shows an on-screen state label, add a small "scripted setup" tag in ex2 and ex3 only.
- Don't touch the check files. Rerun the 3 checks × 2 projects and confirm the same counts as session 05, with no error patterns and `cmp` still identical.

## Part 3 — Session 05 transcript excerpt (decision 5)

- Run `python3 -I scripts/excerpt_session.py` on `sessions/a9/05-fixes-excerpts-report-film-prep.jsonl`, producing `sessions/a9/05-fixes-excerpts-report-film-prep.excerpt.md`, with the same label format and credential scan.
- Add the raw `.jsonl` to `.gitignore`.

## Part 4 — Film assets (structure, captures, drawings and draft script; **no TTS, no final render**)

1. **Sources.**
   - Update `youtube/claude-liam-jelly-hop-a9/sources.md`: Orkin GDC 2006 as the primary source for "FSMs are common in commercial game AI; F.E.A.R.'s soldiers use a small state machine with a planner on top". Give the URL and the page you read.
   - Remove the Dark Souls blog. You may keep Halo 2 (Isla, GDC 2005) as a second primary source if you use it.
   - The committed telegraph is "our design choice".
   - Add the film sources to SOURCES.md under A9.
2. **Beat sheet.** Update BEAT-SHEET.md and COVERAGE-PLAN.md with three new short Show beats: L loads Level 2; Esc freezes the forks mid-telegraph; Level 1's forks keep their fixed cycle. Show stays the longest segment and the total stays ≤ 15:00. Report the new per-segment timings.
3. **Captures.** Record every Show take as an actual Godot gameplay capture with the existing tooling, at the skill's native resolution: scenarios 1–3 with F3 on, plus the three new beats.
   - Each is a scripted-input capture, and the overlay label says so ("Scripted input — real game, not human play").
   - Validate each take headless first, as in session 05.
   - Media files stay **out of git**: add ignore rules for capture and render media in this film folder if they aren't there, and record each file's name, duration and SHA-256 in CAPTURE.md.
4. **Try segment.** Use the real terminal runs of the Exercise 1 starter check (fail with its message), the fix, and the pass. If a live terminal recording isn't possible from this shell, build the visual from the real log text and label it "Reconstruction of a real run (log: …)". The challenge beat uses Part 1's recommended challenge, marked **PENDING (Kiran confirms; it must match TUTORIAL.md)**.
5. **Explain pictures.** Make the show-tell drawn pictures (one simple picture per beat) as the skill specifies.
6. **Draft narration script** for every beat, at the learner's level.
   - Lines that depend on human results are marked **PENDING (human)**: playtest impressions, what the tryout showed (or that there wasn't one), the final verdict, and the reviewer-access line.
   - The close states what the checks prove and don't, the human and AI contributions, and the revision shown.
   - Use the Walker opening/summary and Verdict → Your Turn → regular outro.
7. **Do not** generate TTS or render the final film. That happens after Kiran's observations.

## Part 5 — Report and checklist

- **teach/REPORT.md §2 (implementation analysis):**
  - add the Ex2/Ex3 scaffolding design and why;
  - add the film coverage note;
  - correct anything that is now out of date;
  - keep the PENDING markers for Kiran's rationale and for predicted vs observed.
- **teach/DEBUGGING.md:** add any real failure from this session. Keep the PENDING header.
- **A9-CHECKLIST.md:**
  - update every row this session changed (status, path, evidence, action);
  - point the Human pass section to `sessions/a9/A9-HUMAN-RECORD.md` (which replaces A9-HUMAN-CHECKS.md) and to A9-TRYOUT-KIT.md;
  - keep every human row PENDING.

## Rules

- **Do not edit:**
  - game code under godot/ or project.godot;
  - any earlier test or A9 test;
  - the teach check files;
  - scripts/run-test.sh, AGENTS.md, CLAUDE.md, FRICTIONAL.md, CHANGE-BRIEF.md;
  - sessions/a9/A9-HUMAN-RECORD.md, sessions/a9/A9-TRYOUT-KIT.md;
  - teach/TUTORIAL.md (Kiran's; don't create it).
- Don't touch earlier films' folders or untracked a6 files.
- No media files in git. Do not run git add, commit, checkout, stash, reset or clean.
- Report only what you observed. Never write "expected output" in place of a run.

## Final report, in this order

1. The path to TUTORIAL-PACKET.md and its section list.
2. Part 2: the files changed and the 6 check reruns (exit code and counts), plus `cmp`.
3. Part 3: the excerpt size and the source SHA-256.
4. Part 4: the sources used; the new beat timings per segment and the total; each capture (name, duration, resolution, SHA-256, label, headless validation result); the Try segment method; the pictures made; the script's PENDING (human) lines.
5. `git status --short` (excluding untracked a6, old evidence and earlier film files) and `git diff --stat`. Confirm no media files are tracked or staged.
6. Checklist rows changed, and any blockers.

Then stop.
