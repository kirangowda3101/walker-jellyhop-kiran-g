# A9 tryout kit (rubric "Real tryout", 4 pts; without a tryout, at most 1)

**Run it only after `teach/TUTORIAL.md` exists and you've done your own fresh-clone walkthrough.** The tryout tests the tutorial, not you.

## 1. For Kiran: before

- **Who:** a classmate or a friend who programs, ideally matching your learner (§2): knows basic GDScript, nodes, input and `_physics_process`, and has never built an NPC state machine. Not someone who has seen this code.
- **Book them now** for Friday. Allow 30–45 minutes, in person or on a screen-share call.
- **Machine:** theirs with Godot 4.7.2 installed (best), or your Mac with a **fresh clone** in a new folder.
- **Exercise:** Exercise 1 (Detect the jelly) at minimum. Add Exercise 2 if time allows.
- **Consent:** ask whether you may quote their words and use their name, or initials only. Write down the answer.
- **Have ready:** this template open, a timer, and nothing else. Don't show them the solution project.

## 2. Rules during the tryout

- They use **only the tutorial**. You stay quiet.
- If they're stuck for more than about 5 minutes, you may give **one** hint. Write down exactly what you said and when; that's data.
- Write their words **as they say them**, in quotation marks. Don't tidy them up.
- When they run the check, copy what it printed (or save the log). Note whether they understood the message.
- Don't fix the tutorial during the session. Note the problem and fix it afterwards.

## 3. Script to read them (word for word)

> "I'm testing my tutorial, not you. Please open `teach/TUTORIAL.md` and work through Exercise 1 using only the tutorial. Think out loud: say what you're trying and what confuses you. I won't help unless you're stuck for a while. When you think you're done, run the check command from the tutorial."

**Afterwards, ask these (objective 4):**
1. "Turn on the debug view and tell me why the fork just did what it did."
2. "The check passed. What does that prove, and what doesn't it prove?"
3. "What was the most confusing part of the tutorial?"

## 4. Recording template (copy into teach/REPORT.md and TEST-REPORT.md afterwards)

| Field | Record |
|---|---|
| Date and time | |
| Tester (name or initials, as agreed) | |
| Consent to quote | yes / initials only / no |
| Background (in their words) | |
| Machine / Godot version / fresh clone? | |
| Exercise(s) attempted | |
| Start and end time | |
| Completed? | yes / partly / no |

**Timeline:**

| Time | What they did | What they said (exact words) | What the check printed |
|---|---|---|---|
| | | | |
| | | | |

**Where they got stuck:**

| # | Where (tutorial section / line) | How long | Hint given? (exact words) |
|---|---|---|---|
| 1 | | | |

**Debrief answers, in their words:**
1. Debug view explanation:
2. What the check proves and doesn't:
3. Most confusing part:

**Predicted vs observed** (from CHANGE-BRIEF §6):

| Predicted challenge | Seen? | Evidence |
|---|---|---|
| Counting rendered frames instead of physics ticks | | |
| Cancelling Telegraph when the jelly leaves | | |
| Accumulating six ticks across separate visits | | |
| Entering or leaving a state one tick early | | |
| Assuming passing checks prove the warning feels fair | | |
| (Not predicted: anything else that happened) | | |

**Tutorial change made because of this tryout:**

| What changed | Why (which observation) | Commit SHA |
|---|---|---|
| | | |

## 5. For Kiran: after

1. Fix the tutorial for each real problem, and commit it with a message naming the tryout.
2. Add the tryout's problems to `teach/DEBUGGING.md` (symptom, what the check printed, fix).
3. Fill the tryout row in TEST-REPORT.md and the "predicted vs observed" section in REPORT.md.
4. Write a FRICTIONAL entry about what surprised you.

**If no one turns up:** say so plainly in REPORT.md and label every effectiveness claim **predicted**. Never describe a tryout that didn't happen.
