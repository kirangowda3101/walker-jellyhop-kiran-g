# A9 human record: every observation Kiran supplies, in one sheet

This replaces `A9-HUMAN-CHECKS.md`. The instructions for running the tryout are still in `A9-TRYOUT-KIT.md`.

Write what you **actually** saw or heard. Never pre-fill. Result: ✅ as expected · ❌ wrong · ❓ unsure. Anything left blank stays **PENDING** in A9-CHECKLIST.md.

| | |
|---|---|
| Revision tested (`git log -1 --format=%h`) | |
| Godot / renderer / machine | 4.7.2 / Compatibility / |

Level 2 plates are counted from the left, starting at 1:
- plate 1: start, no fork;
- plates 2–5: reactive forks;
- plate 6: no fork.
- The narrow 120 px gap is between plates 3 and 4.

---

## 1. CLAUDE.md review (checklist 2.6, a separate commit)

| Check | Result | What I found or changed |
|---|---|---|
| The A9 commands match the ones that actually ran (game, starter, solution, cost_ai) | | |
| Each command has a file reference | | |
| The Ownership lines are correct | | |
| Review commit SHA | | |

## 2. Level 1 boundaries: `godot/game/main.tscn`, F5 (4.6)

| # | Do this | Expected | Result | What I saw |
|---|---|---|---|---|
| 2.1 | Move, hop, land | Same feel as before A9 | | |
| 2.2 | Watch the forks | Fixed rhythm; they don't react to you | | |
| 2.3 | F3 during the intro | Skips the pan; no debug view | | |
| 2.4 | Win; wait for the prompt | "SAFE!" / "press any key to play again" exactly | | |
| 2.5 | N on the win screen | Music mutes only | | |
| 2.6 | Enter on the win screen | Level 1 replays | | |
| 2.7 | Win again, press L | Level 2 loads | | |
| 2.8 | Esc during play | Pause as before | | |

## 3. Debug view: `godot/game/level2.tscn`, F6, then F3 (4.5)

| # | Do this | Expected | Result | What I saw |
|---|---|---|---|---|
| 3.1 | F3 | Bands (220 / 125), state + ticks per fork; F3 again hides them | | |
| 3.2 | Walk toward plate 2 | TRACK on entering the 220 band, with a line to the jelly | | |
| 3.3 | Stand on plate 2 | Aim 1 to 6, then TELEGRAPH | | |
| 3.4 | Watch | ~1.2 s warning, then STAB, then RETRACT | | |
| 3.5 | Stay in the band after RETRACT | IDLE for ~0.8 s, then reacts again | | |
| 3.6 | Does the view show the decision the tests assert? | Yes | | |

## 4. Level 2 scenarios, each at least 3 times (4.6)

| # | Scenario | Expected | Runs | Result | What I saw / how it felt |
|---|---|---|---|---|---|
| 4.1 | Plate 2: approach, linger, dodge | Readable warning; time to dodge | | | |
| 4.2 | Bait, hop back, cross during the cooldown | Safe and fair | | | |
| 4.3 | Start a telegraph, then leave | Still stabs on time | | | |
| 4.4 | Stand on plate 2's far rim | Still targeted (125 px fix) | | | |
| 4.5 | Plate 3's right rim | Plate 4's fork TRACKs, never TELEGRAPHs | | | |
| 4.6 | Cross plates 3 → 4 | A timing decision | | | |
| 4.7 | Checkpoint on plate 2, fall into the sauce | Fork held during the re-form, then a cooldown; a neighbour's committed attack finishes | | | |
| 4.8 | Esc mid-telegraph, wait, Esc | Freezes, then resumes from the same point | | | |
| 4.9 | Any key on Level 2's win screen | Replays Level 2 | | | |

## 5. Something wrong or confusing (4.9: the inspect-and-revise cycle)

| # | What I saw (exact) | Where / when | What should happen | Fixed in commit |
|---|---|---|---|---|
| 5.1 | | | | |
| 5.2 | | | | |

## 6. Fresh-clone tutorial walkthrough (2.21, 4.7)

Commands (in a **new folder**, not the repo):

```bash
cd ~/Desktop && rm -rf a9-fresh && git clone https://github.com/kirangowda3101/walker-jellyhop-kiran-g a9-fresh && cd a9-fresh
```

Then follow `teach/TUTORIAL.md` **exactly as written**.

| # | Tutorial section / step | What broke or was unclear (exact) | Check output, if any | Tutorial fix (commit) |
|---|---|---|---|---|
| 6.1 | | | | |
| 6.2 | | | | |

Date and time: ______ · Pushed revision cloned: ______ · Ex1 check on the starter printed: ______ · After my fix it printed: ______

## 7. Real tryout (2.22, 4.8). Run it with A9-TRYOUT-KIT.md

| Field | Record |
|---|---|
| Date and time | |
| Tester (name or initials) and consent to quote | |
| Background (their words) | |
| Exercise(s) | |
| Completed? | |

| Time | What they did | Exact words | What the check printed |
|---|---|---|---|
| | | | |
| | | | |

Where they got stuck, and any hints given (exact words):

Debrief: (1) debug-view explanation: ______ (2) what the check proves and doesn't: ______ (3) most confusing part: ______

| Predicted challenge (§6) | Seen? | Evidence |
|---|---|---|
| Rendered frames instead of physics ticks | | |
| Cancelling Telegraph when the jelly leaves | | |
| Counting across separate visits | | |
| A state change one tick early | | |
| "Passing checks prove it feels fair" | | |

Tutorial change made because of the tryout: ______ (commit ______)

## 8. Film: final viewing (5.10) and upload (5.12, 9.9)

| Check | Result | Notes |
|---|---|---|
| Watched the final export start to finish | | |
| Length ≤ 15:00 (actual): | | |
| Audio audible; text readable | | |
| Every claim correct (sources, numbers, contributions) | | |
| Scripted-input captures and reconstructions labelled | | |
| Original MP4 filename | | |
| SHA-256 (`shasum -a 256 <file>`) | | |
| YouTube link, Unlisted | | |
| Plays in a private/incognito window (reviewer access) | | |
| Repo link opens logged out | | |

## 9. Notes for FRICTIONAL.md (your words, any time)

What I tried · what happened · what I checked or changed · what the AI did vs what I did · unresolved questions:

---

## Gameplay pass 1: Kiran, 2026-12-10, revision 04886aa (Kiran's observations, transcribed into this sheet by Claude at his request)

### Level 1 (main.tscn, F5)
- Forks warn, descend, and rise without approaching; no visual problems noticed.
- N mutes music while fork sounds remain audible; pressing N again restores music.
- Esc freezes the forks; resuming continues them.
- The win screen shows "SAFE!" and "press any key to play again."
- N toggles the music indicator without restarting.
- Enter restarts Level 1.
- L loads Level 2, confirmed by enabling its AI debug overlay.

### Level 2 (debug view and scenarios)
- Fn + F3 shows the bands, states, aim, cooldown, and tracking line.
- Entering blue produces Track and a yellow line; leaving returns Idle and removes it.
- Repeated attacks continued after retreat. The warning was clear without debug and allowed enough time to dodge.
- Pausing during Telegraph froze the warning and tick counter; both continued afterward.
- I dodged and successfully crossed immediately after the fork rose.
- Neighbouring warnings were distinguishable; repeated crossings revealed no confusing labels, unexpected hits, or visual problems.
- After getting hit, I respawned on the same plate and could move normally. Re-forming was protected, followed by a brief rest before another warning.

### Not observed in this pass (still PENDING)
Rows 2.1 (movement feel), 2.3 (F3 during the Level 1 intro), 3.3 (aim count 1 to 6), 4.4 (rim targeting, 125 px), 4.5 (plate 3 rim: track without telegraph), 4.9 (Level 2 win screen).

### Problems found (section 5)
None reported in this pass. Note: on this Mac the debug toggle needed Fn + F3.

## Assisted fresh-clone walkthrough — 2026-12-10

- Clone: ~/Desktop/a9-fresh, GitHub revision b925fd4.
- Both tutorial import commands completed without errors.
- Untouched Exercise 1: 8 checks, 4 passed, 4 failed on assertions.
- With implementation assistance: Exercise 1 passed 8/8; Exercise 2 passed 6/6; Exercise 3 passed 7/7. No script errors appeared.
- Evidence: logs/a9-walkthrough-assisted_check_detection_60fps.log, logs/a9-walkthrough-assisted_check_telegraph_60fps.log, logs/a9-walkthrough-assisted_check_recovery_60fps.log.
- Setup difficulty: I needed help identifying the correct Terminal window and working folder.
- Learner edits stayed in the scratch clone and were not committed or pushed.
- This was assisted; the independent learner tryout remains PENDING.

Tutorial revision from this walkthrough (approved by Kiran, 2026-12-10): a Terminal-location step (cd to the cloned folder, verify with pwd) at the start of "Getting started", and an Fn + F3 note beside the debug shortcut. This is the inspect-and-revise cycle (checklist 4.9), driven by the setup observation above and by gameplay pass 1.

## Short answers for narration and REPORT (Kiran, 2026-12-10)
- (a) Fairness: The warning was clear without debug and allowed enough time to dodge.
- (b) Debug view: The display matched the behavior I observed: tracking appeared in range, warnings preceded attacks, and state/tick counters froze during pause.
- (c) Next step (confirmed by Kiran, 2026-12-10; future work, not part of A9): Next, I plan to introduce two or three new challenges. A fork with a different pause-and-strike pattern would change when the player jumps, while a moving landing spot would change where they aim.
- (d) Contributions: I reviewed and approved design decisions, performed gameplay checks, and ran the fresh-clone walkthrough with implementation assistance. Claude Code built the implementation, tests, benchmark, teaching projects, and film tooling. Documentation drafts also received assistance and were reviewed by me.
- (e) Order: Detection establishes when the jelly is close enough to trigger an attack. Commitment makes the warning predictable, and recovery gives the player an opportunity to cross before another attack.

## Section 7: real tryout, participant AN (2026-12-10). Full record: sessions/a9/A9-TRYOUT-AN.md
- In person, on Kiran's Mac; fresh clone ~/Desktop/a9-tryout-AN at 8ce8391; Godot 4.7.2; Exercise 1; about 18 minutes in total (exact start and end times not recorded).
- Consent: notes and exact quotations, initials AN only.
- Assistance disclosed: Kiran helped locate and open the tutorial and exercise file; one boundary hint (220 px and `<=`). No other assistance is confirmed either way.
- Result: check_detection 8 checks, 8 passed, RESULT: PASS. Evidence: evidence/a9-tryout-AN/check_detection_60fps.log, evidence/a9-tryout-AN/ex1_your_code.gd.txt (the participant's code, kept as evidence; not copied into the starter).
- Tutorial change made in response: a first-tick worked example in Exercise 1.

## Gameplay pass 2: Kiran, 2026-12-10 (the rows not observed in pass 1)
- 2.1: Movement, jumping, and landing felt smooth.
- 2.3: Fn + F3 skipped Level 1's intro without showing debug bands.
- 3.3: Aim briefly increased, then returned to 0 when Telegraph appeared. It changed too quickly to read every number; I did not visually confirm a displayed 6. (Consistent with the design: aim reaches 6 on the transition tick and enter() resets it in the same tick; see the tutorial's first-tick worked example.)
- 4.4: Plate 2's fork still warned while I stood on its rim.
- 4.5: From plate 3's right rim, plate 4's fork showed Track, a yellow line, and aim 0 without starting Telegraph.
- 4.9: Level 2 reached "SAFE!" with the replay prompt. L restarted it. The debug overlay remained available; pressing Fn + F3 toggled it off.
All gameplay rows are now observed.

## Section 8: final film viewing (Kiran, 2026-12-10)
- First final render (SHA-256 08eec095...5a7c): watched; one change requested: the opening said "Hallo" instead of "Hello". This was the course show-tell skill's example world-language greeting, not a bug; Kiran chose an English greeting.
- Re-render claude-liam-jelly-hop-a9.mp4, 10:47.9, 3840x2160, 30 fps, SHA-256 c698b365140c1569a9c3569432dec2e7c1beabeee13fe1caeab8f9550eae6873: watched; it looks good and no issues were found. Length under 15:00; audio, text, claims and labels OK.
- Upload and reviewer access: PENDING.
- Upload (2026-12-10): YouTube, Unlisted, https://youtu.be/Pre605xu2Gk, uploaded from the original file claude-liam-jelly-hop-a9.mp4 (SHA-256 c698b365140c1569a9c3569432dec2e7c1beabeee13fe1caeab8f9550eae6873).
- Reviewer access (Kiran): the video plays in a logged-out private window; the GitHub repo opens logged out.


## A9 documentation review confirmation (2026-12-11)
- Kiran confirmed in chat: “I reviewed both A9 sections; they’re accurate.” The sections were SOURCES.md (A9) and TEST-REPORT.md (A9), presented together in A9-sections-for-your-review.md.
- This confirmation covers those two sections. It does not claim that a revised ZIP was uploaded to Canvas.
- Status clarification: the earlier “Upload and reviewer access: PENDING” line was superseded by the completed upload and logged-out access records immediately below it. Canvas submission remains unconfirmed.
