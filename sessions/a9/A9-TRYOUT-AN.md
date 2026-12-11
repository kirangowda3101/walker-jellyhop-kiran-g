# A9 participant tryout: AN

Consolidated from Kiran's reported observations and Terminal output. Kiran confirmed that the quotations below were AN's actual words. Keep unknown details unknown; do not invent timestamps, errors, or assistance histories.

## Session details

| Field | Reported information |
|---|---|
| Date | 2026-12-10 |
| Participant | AN; use initials in the repository and film |
| Format | In person, using Kiran's Mac |
| Consent | Agreed to notes and exact quotations using initials AN |
| Background | Knows programming; had not seen these exercise solutions. Specific GDScript/Godot experience was not reported. |
| Clone | `~/Desktop/a9-tryout-AN`, cloned from GitHub at `8ce8391` |
| Engine | Godot `4.7.2.stable.official.ed1daf0bf`, as printed by the check |
| Exercise | Exercise 1: Detect the jelly |
| Total attempt duration | Approximately 18 minutes |
| Exact start/end times | Not recorded |
| Hint time | Not recorded; 18 minutes refers to the whole attempt, not when the hint was given |
| Result | 8 checks, 8 passed, 0 failed; `RESULT: PASS` |

## Assistance and limits

- Kiran helped locate/open the tutorial and exercise file in the new tryout clone.
- One boundary clarification hint was reported, transcribed below.
- Any additional hints or code/tool assistance have not been confirmed. Do not describe the attempt as completely unassisted without that confirmation.
- Keep this participant tryout distinct from Kiran's earlier assisted walkthrough in `a9-fresh`.
- The participant's code and check log were copied as evidence. Do not copy the solved file into the submission's starter project.

## Participant comments supplied verbatim

1. “The main thing I’m watching is that `enter()` resets the counters. I need to enter Track before adding the first aim tick.”
2. “I used two separate `if` statements so entering Track can also count contact on that same tick.”
3. “If the jelly steps outside 125 pixels, the aim count goes back to zero. Separate visits shouldn’t add up.”
4. “When it enters Telegraph, should the aim display reset to zero? That’s what I’d expect from `enter()`.”

The fourth comment is a question, not itself an observed runtime result.

## Question, hint, and response

**AN's question:**

> Does exactly 220 pixels count as inside detection?

**Kiran's hint:**

> Look at the comparison symbol in the Idle → Track rule in Section 3. What does `<=` tell you about a distance of exactly 220?

**AN's response after the hint:**

> Right, `<=` includes 220, so the fork should start tracking at exactly that distance.

## Verified check result and evidence

The user supplied Terminal output from:

```sh
cd ~/Desktop/a9-tryout-AN
GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_detection.gd 60
```

The output ended with:

```text
CHECK DETECTION (Exercise 1): 8 checks, 8 passed, 0 failed
RESULT: PASS
```

The trace showed Track at dx 220, Idle at dx 225, aim counting 1–5 and resetting at dx 130 during interrupted visits, and Telegraph at s+85 after six consecutive strike-band ticks. No script or loading errors appeared in the supplied output.

Preserved in the original repository:

- `evidence/a9-tryout-AN/check_detection_60fps.log` — 2,455 bytes at the reported copy.
- `evidence/a9-tryout-AN/ex1_your_code.gd.txt` — 1,794 bytes at the reported copy.

The evidence was saved successfully. It has not yet been shown committed or pushed.

## Debrief: questions and reported exact answers

**1. Using the trace, why did the fork enter Telegraph, and why did aim become zero at that point?**

> The fork entered Telegraph because the jelly stayed within 125 pixels for six consecutive physics ticks. Aim became zero because `b.enter(Brain.TELEGRAPH)` resets the counters. The reset happens after the sixth tick triggers the transition.

**2. What does this passing check prove, and what does it not prove?**

> It shows that my code passed the detection scenarios covered by the check, including the distance boundaries and resetting aim after interrupted contact. It doesn’t cover every possible movement pattern or tell us whether the attack feels fair during gameplay.

**3. What was the most confusing part of the tutorial, and what would you change?**

> I had to think twice about counting the first aim tick when Idle changes to Track, because entering Track resets aim. A small example showing the state and counter before and after that tick would make it easier to follow.

These answers were elicited using the trace. No participant explanation using a live graphical debug view has been reported.

## Predicted versus observed: use limited claims

| Predicted challenge | Evidence from this attempt |
|---|---|
| Counting rendered frames instead of physics ticks | No such error was reported. Passing this check alone does not prove mastery of the two clocks. |
| Cancelling Telegraph when the jelly leaves | Not tested by this Exercise 1 attempt; do not claim it was resolved. |
| Accumulating ticks across separate visits | No error in the submitted implementation; AN explicitly described resetting contact and the check passed. |
| Entering/leaving a state one tick early | First-tick/reset ordering caused reported uncertainty. The final implementation passed; do not invent a failed earlier attempt. |
| Assuming a passing check proves gameplay fairness | AN's debrief explicitly distinguished tested scenarios from fairness in play. This is evidence about one response from one participant. |

Additional reported uncertainty: inclusion of the 220-pixel boundary. One hint was given; the response correctly interpreted the inclusive comparison.

## Proposed observation-driven tutorial revision

Add a small worked example to Exercise 1 showing conceptual substeps within a single physics tick:

| Substep in the same tick | State | Aim |
|---|---|---:|
| Before the decision, with dx = 125 | Idle | 0 |
| After entering Track | Track | 0 |
| After counting this tick's contact | Track | 1 |

Explain that these are substeps of one tick, not three separate ticks. On the sixth consecutive qualifying tick, the counter reaches six and the transition to Telegraph resets the displayed aim to zero.

This directly addresses AN's reported first-tick uncertainty and his question about the zero aim display. Keep the existing rules and assertions unchanged. Record the revision and its commit after it is actually applied.

## Repository integration still needed

1. Record this participant attempt, the exact quotations, disclosed assistance, duration, and evidence paths in the human record, TEST-REPORT, teach/REPORT, and FRICTIONAL.
2. Apply and review the worked example; record the feedback-to-revision connection in the tutorial/report/debugging guide as appropriate.
3. Credit drafting assistance accurately in SOURCES.
4. Commit the evidence and documentation while leaving the submission starter unfinished.
5. Update the checklist from evidence; do not mark remaining gameplay, final viewing, upload/access, or final-tag audit items complete.
6. Use these bounded findings in final narration; do not generalize a single participant's result to all learners.
