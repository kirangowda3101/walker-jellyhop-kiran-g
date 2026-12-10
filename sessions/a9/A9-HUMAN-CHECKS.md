# A9 human checks: Kiran's playtest sheet

Fill this in as you go. Write **what you actually saw**, in your own words, even if it's "unsure". Never pre-fill a result. Result: ✅ as expected · ❌ wrong · ❓ unsure.

| | |
|---|---|
| Date and time | |
| Revision (`git log -1 --format=%h`) | |
| Godot | 4.7.2, Compatibility renderer |
| Machine | |

Plates are counted from the left, starting at 1. **Level 2:**
- plate 1: start, no fork;
- plates 2–5: reactive forks;
- plate 6: no fork, before the dome.
- The narrow 120 px gap is between plates 3 and 4.

---

## A. CLAUDE.md review (handout Step 1: the agent's draft and your review are separate commits)

| Check | Result | What I found or changed |
|---|---|---|
| The "Project context (A9)" commands match the ones that actually ran (game, teach/starter, teach/solution, cost_ai) | | |
| Each command has a file reference | | |
| "Ownership (A9)": tutorial prose and objectives are yours; agents don't edit them | | |
| Anything wrong or missing | | |
| Review commit SHA | | |

## B. Level 1 boundaries: `godot/game/main.tscn`, F5

| # | Do this | Expected | Result | What I saw |
|---|---|---|---|---|
| B1 | Play normally: move, hop, land | Same feel as before A9 | | |
| B2 | Watch the forks | Fixed rhythm as before, not reacting to you | | |
| B3 | Press F3 during the intro pan | Skips the pan (as "any key"); no debug view in Level 1 | | |
| B4 | Finish the level and wait for the prompt | Text exactly "SAFE!" / "press any key to play again" | | |
| B5 | On the win screen, press N | Music mutes only; no replay | | |
| B6 | On the win screen, press Enter | Level 1 replays | | |
| B7 | Finish again and press L on the win screen | Level 2 loads | | |
| B8 | Esc during play | Pause works as before | | |

## C. Debug view: `godot/game/level2.tscn`, F6, then F3

| # | Do this | Expected | Result | What I saw |
|---|---|---|---|---|
| C1 | Press F3 | Bands (220 detection, 125 strike), state label and ticks over each fork; F3 again hides them | | |
| C2 | Walk right from plate 1 toward plate 2 | Plate 2's fork shows TRACK as you enter its 220 band, with a line to the jelly | | |
| C3 | Hop onto plate 2 and stay | Aim count 1 to 6, then TELEGRAPH | | |
| C4 | Watch the telegraph | Shadow and glow for about 1.2 s, then STAB, then RETRACT | | |
| C5 | After RETRACT, stand in the strike band | Fork stays IDLE (cooldown about 0.8 s), then reacts again | | |
| C6 | Does the view show **the decision the tests assert**? | Yes | | |

## D. Gameplay scenarios in Level 2 (do each **at least 3 times**)

| # | Scenario | Expected | Runs | Result | What I saw / how it felt |
|---|---|---|---|---|---|
| D1 | **Single fork (plate 2):** approach, linger, dodge when the warning starts | The warning is readable; there's time to dodge | | | |
| D2 | **Bait, then cross (plate 2):** let it telegraph, hop back to plate 1, wait for the retract, then cross during the cooldown | You can cross safely; it feels fair | | | |
| D3 | **Committed attack:** start a telegraph, then leave | It still stabs on time; it doesn't cancel | | | |
| D4 | **Rim (125 px fix):** stand on plate 2's far rim | The fork still targets you; no safe rim spot | | | |
| D5 | **Adjacent forks:** stand on plate 3's right rim | Plate 4's fork TRACKs but never TELEGRAPHs | | | |
| D6 | **Crossing plates 3→4** | A timing decision; staggered warnings | | | |
| D7 | **Respawn:** with plate 2 as the checkpoint, fall into the sauce | Plate 2's fork stays raised during the re-form; when you're back it waits out its cooldown; a neighbour's attack already under way finishes | | | |
| D8 | Esc during a telegraph, wait, then Esc again | Everything freezes, then continues from the same point | | | |
| D9 | Any key on Level 2's win screen | Replays Level 2 | | | |
| D10 | Movement, collision, sound, effects | Unchanged from Level 1 | | | |

## E. Anything wrong or confusing (inspect-and-revise candidates, rubric row 4.9)

Write down any decision the debug view showed was wrong, anything that felt unfair, or any check message you'd misread. Claude Code fixes these in the next batch, and each one becomes a FRICTIONAL and DEBUGGING entry.

| # | What I saw (exact) | Where / when | What I think should happen |
|---|---|---|---|
| E1 | | | |
| E2 | | | |

**Overall verdict, in your words:**
