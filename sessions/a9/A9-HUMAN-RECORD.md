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
