# What I still need from you (A9)

Everything goes into **`sessions/a9/A9-HUMAN-RECORD.md`** (in the repo). Send me the filled sheet, or paste the parts as you finish them. Write what you actually saw; leave a blank where you didn't do it.

---

## PART 1: you can do these now (in this order)

### 1. CLAUDE.md review (~5 min) → record §1
- Open `CLAUDE.md` and read the "Project context (A9)" and "Ownership (A9)" sections.
- Fix anything wrong in your own words, then commit it separately:
  ```bash
  git commit -m "A9: CLAUDE.md review (Kiran)" -- CLAUDE.md
  ```
- If nothing needs changing, write "reviewed, no changes" in §1.

### 2. Play the game (~30 min) → record §2–§5
- **Level 1:** open `godot/` in Godot, then `game/main.tscn`, F5.
- **Level 2:** open `game/level2.tscn`, F6, then press F3.
- Every scenario at least 3 times. Anything that looks wrong or unfair goes in §5; that's your inspect-and-revise item.
- **Also tell me, in one sentence each** (these become film narration):
  - **(a)** Does the 1.2 s warning feel fair in play?
  - **(b)** Did the debug view match what you saw the fork do?

### 3. Write teach/TUTORIAL.md (~1.5–2 h): your own words
Build it from `sessions/a9/TUTORIAL-PACKET.md`. The handout needs:
- **Theory** at your learner's level: what a state machine is; sense → decide → act; why the warning is committed (your own design choice); physics ticks, not frames.
- **Progression from the starter:** how to open `teach/starter`, the import command, what's provided.
- **One section per exercise**, each with its objective (CHANGE-BRIEF §3) and the **exact check command** (packet §4):
  - Exercise 1 → `check_detection.gd`; Exercise 2 → `check_telegraph.gd`; Exercise 3 → `check_recovery.gd`;
  - the note that Exercises 2 and 3 start from a **scripted scaffolding rig**, and why Track and aim look different there (packet §6).
- **At least one diagram:** a Mermaid state diagram is enough, for example:
  ```mermaid
  stateDiagram-v2
    Idle --> Track: dx ≤ 220
    Track --> Idle: dx > 220
    Track --> Telegraph: 6 consecutive ticks with dx ≤ 125
    Telegraph --> Stab: 72 ticks (committed)
    Stab --> Retract: 25 ticks (7 down + 18 hold)
    Retract --> Idle: 17 ticks, then 48-tick cooldown
  ```
- **Challenge:** Option A, the lost-track timeout, `LOST_TICKS = 120`, `REST_TICKS = 30` (packet §8).
- **The game:** opening Level 2 directly (`level2.tscn`, F6), L on Level 1's win screen (not shown on screen), F3 for the debug view.

Then commit and push:
```bash
git add teach/TUTORIAL.md && git commit -m "A9: teach/TUTORIAL.md (Kiran)" && git push origin main
```
If you'd like a review, send it to me. Any edit of mine you adopt gets recorded in SOURCES.md.

### 4. Fresh-clone walkthrough (~20 min, after step 3 is pushed) → record §6
- Use the clone command in §6. Follow TUTORIAL.md **exactly** and do Exercise 1 from the starter.
- Record every place it breaks or confuses you, then fix the tutorial and commit.

### 5. Real tryout (30–45 min with a real person) → record §7
- Use A9-TRYOUT-KIT.md: one person, Exercise 1, tutorial only, their **exact words**, what the check printed, the debrief answers, and the tutorial change you made afterwards.
- This is required for 4/4. Until it really happens, it stays PENDING.

### 6. Three lines in your own words (for the film close and REPORT.md)
- **(c) Next step:** one thing you'd do next with this AI.
- **(d) Human vs AI:** one or two sentences on what you decided and checked versus what Claude Code built.
- **(e) Rationale for the progression** (REPORT.md §1): why detect → commit → recover, in that order.

### 7. FRICTIONAL.md notes (any time) → record §9
Your own experience: what you tried, what broke (for example the Terminal freeze, the session 02 stop, the Godot crash), what you checked or changed, and what you accepted or rejected from the AI.

---

## PART 2: later (only after the final film is rendered)

These can't happen yet. They wait for the final render, which waits for Part 1's answers.

### 8. Watch the final film → record §8
Watch it start to finish. Check the length (≤ 15:00), the audio and text, every claim, and the labels.

### 9. Upload and access → record §8
- YouTube, **Unlisted**, with the original MP4 filename. Record:
  - the SHA-256 (`shasum -a 256 <file>`);
  - the link;
  - whether it plays in a **private/incognito window**;
  - whether the GitHub repo opens logged out.

### 10. Submit
- Approve SUBMISSION.md. Then: tag a9 → final audit → ZIP → Canvas (with the final SHA in the note).
