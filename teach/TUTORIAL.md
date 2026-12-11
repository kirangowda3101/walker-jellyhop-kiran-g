# Teach a Fork to Think: a State Machine in Godot 4

<!-- Explanations, objectives and exercise descriptions: written by Kiran. Drafting history: SOURCES.md (Assignment 9). -->

## Who this is for

This tutorial is for someone who knows basic GDScript and how Godot updates a scene, but hasn't built an NPC state machine before.

I split the work into detection, commitment, and recovery because each exercise adds one responsibility. The learner first decides when an attack should start, then makes the warning reliable, and finally stops the fork from attacking again too quickly.

## What you'll be able to do

1. After the tutorial, the learner can set up detection boundaries and count consecutive contact ticks, resetting the count whenever contact breaks. → Exercise 1, `check_detection.gd`.
2. After the tutorial, the learner can make the warning finish after 72 physics ticks, even if the player leaves and comes back. → Exercise 2, `check_telegraph.gd`.
3. After the tutorial, the learner can implement the descent, hold, retraction, and cooldown stages without letting another attack start too early. → Exercise 3, `check_recovery.gd`.
4. After the tutorial, the learner can explain the fork's decisions using its debug display and tell the difference between tested behavior, understanding, and fairness. → All exercises, followed by explanation and playtesting (the questions at the end).

---

## 1. The idea: a finite state machine

A state machine breaks a character's behavior down into a handful of states. The fork is only ever in one state at a time - Idle, Track, Telegraph, whatever - and it switches to another state when some condition gets met, like the jelly getting close or a timer running out. I used this to keep detecting the jelly, warning, attacking, and recovering all separate, so each stage has its own clear rules that are easier to test and check in the debug view.

Each physics tick follows three steps: sense, decide, and act. The fork senses `dx`, the absolute horizontal distance between its centre and the jelly's centre. Its decision code uses that distance and its counters to choose a state. The visual code then shows the result. In these exercises, `common/fork_base.gd` provides that update loop, so your work focuses on the decisions.

### The fork's five states

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Track: dx ≤ 220 (and cooldown over)
    Track --> Idle: dx > 220
    Track --> Telegraph: 6 consecutive ticks with dx ≤ 125
    Telegraph --> Stab: tick 72 (committed, whatever the jelly does)
    Stab --> Retract: after 25 ticks (7 down + 18 hold)
    Retract --> Idle: after 17 ticks, then a 48-tick cooldown
```

- **Idle:** The fork stays raised while waiting for the jelly or finishing its cooldown.
- **Track:** The fork stays raised and monitors the jelly. The display shows a yellow line toward it; the fork does not slide horizontally.
- **Telegraph:** The growing shadow and warning effect signal the upcoming attack.
- **Stab:** The fork descends, then briefly holds its tines down.
- **Retract:** The fork rises before returning to Idle.

### The clock: physics ticks, never frames

Facts:
- The project runs **60 physics ticks per second** (`project.godot`: `physics_ticks_per_second=60`). Every check first asserts this.
- Every physics tick the fork: reads `dx` → adds 1 to `b.ticks` → calls your decision code → redraws (`common/fork_base.gd:30–35`).
- `b.enter(new_state)` sets the state and resets `ticks`, `aim` **and** `cooldown` to 0. The tick a state is entered is that state's **tick 0**.
- A state that must last N ticks occupies ticks 0 … N−1; on tick N, `b.ticks >= N` becomes true. Use the state tick counter for **72, 25 (7 + 18), 17 and 48**. Exercise 1 compares the separate consecutive-contact counter, `b.aim`, with **6**.
- The jelly moves exactly **5 px per tick** while a key is held, and moves *before* the fork senses it in the same tick.
- `_physics_process(_delta)` ignores `delta`. Nothing in the exercises uses frames, seconds or `delta`.

I update the fork once per physics tick, and the project's set to 60 ticks per second. I count physics ticks rather than rendered frames, so a different display frame rate won't mess with the attack timing. A 72-tick warning works out to 1.2 seconds. When a state starts, its counter begins at zero, so Telegraph takes up ticks 0–71 and Stab kicks in on tick 72.

---

## 2. Getting started

Before you run any command, open Terminal and go to the folder you cloned. For example:

```sh
cd ~/Desktop/a9-fresh
pwd
```

`pwd` should print that folder's path. Every command in this tutorial runs from there.

From the repository root, once per fresh clone:

```sh
godot --headless --path teach/starter --import
godot --headless --path teach/solution --import
```

- In Godot 4.7.2: Project Manager → **Import** → choose `teach/starter/project.godot`.
- The main scene is Exercise 1 (`res://ex1_detect/ex1_detect.tscn`), so **F5** runs it. To run any exercise scene, open its `.tscn` and press **F6**.
- **Controls:** A / D or the arrow keys move the jelly; **R** restarts the scene.
- **Layout (all three scenes):** the fork at x = 640, the jelly starts at x = 295, so it starts at **dx = 345**.
- **Files you don't edit:** `common/brain.gd` (the fork's memory), `common/fork_base.gd` (the update loop and drawing), `common/jelly.gd`.

### Reading the display (always on in these scenes)

- **Blue band:** ±220 px, detection. **Orange band:** ±125 px, strike.
- **Line 1:** `<STATE>   tick <n>` (ticks in the current state; in Exercise 3 the Stab shows DOWN or HOLD).
- **Line 2:** `dx <dx>   aim <aim>/6   cooldown <cooldown>`. Here `cooldown` shows the length set after Retract (48); Idle's `tick` counts up against it.
- **Yellow line** to the jelly while tracking; a **shadow** that grows through the Telegraph; the jelly's thin centre line marks where `dx` is measured from.

I use the debug display to tie the fork's behavior to whatever state it's in at the moment. While it's in Track, I watch distance and aim; while it's in Telegraph, I watch the state's tick counter. During recovery, the state and timing tell me whether the fork's making progress or stuck.

In Exercises 2 and 3, the `scripted setup` label identifies supplied scaffolding. Its Track timing and zero aim display are intentional, as explained in those exercises; they are not evidence that your Exercise 1 code has run.

### How the checks work

- Each check drives the jelly with scripted key presses through the real game loop, prints one **PASS** or **FAIL** line per assertion, and prints a `MESSAGE:` after each FAIL that tells you what to fix.
- On the untouched starter, every check **fails on an assertion**. That's expected; your job is to make it pass.

A passing check only confirms the assertions on the routes it actually tested - not every possible movement pattern, not whether the learner understands it, and not whether the warning feels fair. Those things need explanation and observation during play. The untouched starter should run and fail its assertions with helpful messages. A script error is a different kind of problem, since the intended behavior check never finished.

---

## 3. Exercise 1: Detect the jelly (objective 1)

The starter gives you the scene, movement controls, update loop, and state display. You fill in the detection boundaries and the consecutive-contact counter. The check verifies tracking at the detection boundary, going back to Idle outside it, resetting interrupted contact, and starting Telegraph on the sixth consecutive strike-band tick.

- **Scene:** `res://ex1_detect/ex1_detect.tscn`
- **Your file:** `teach/starter/ex1_detect/ex1_your_code.gd`
- **Fill in:** `static func detect(b: Brain, dx: float) -> void`
- **Constants given:** `DETECT_PX := 220.0`, `STRIKE_PX := 125.0`, `AIM_TICKS := 6`
- **Called:** once per tick while the fork is in IDLE or TRACK, after the jelly has moved.
- **The rules:**
  - Idle → Track on the first tick `dx <= DETECT_PX`.
  - Track → Idle on the first tick `dx > DETECT_PX`.
  - In Track, `b.aim` counts **consecutive** ticks with `dx <= STRIKE_PX`; leaving the strike band resets it to 0.
  - If the jelly is already in the strike band on the Idle → Track tick, that tick counts as 1.
  - Track → Telegraph on the 6th consecutive strike-band tick.

The fork starts tracking once the jelly's within 220 pixels, and it goes back to Idle when the distance goes past 220. While it's tracking, it counts consecutive ticks where the jelly's within 125 pixels - both boundaries count as inside. If the jelly leaves that smaller band, the count resets, so separate visits can't add up to an attack. On the sixth consecutive tick, Telegraph begins. And if the jelly's already inside the smaller band when tracking starts, that first tick counts too. Entering a state resets the counters, which is why I enter Track before counting contact. Entering Telegraph also resets aim - that's why its display reads zero when the warning starts.

The check visits both boundaries (dx = 220 and dx = 125). This exercise ends at Telegraph: the fork stays there, so no Stab is expected in this scene.


#### Worked example: the first tick in the strike band

Everything below happens inside **one** physics tick, in this order:

| Substep in the same tick | State | Aim |
|---|---|---:|
| Before your decision code runs, with dx = 125 | Idle | 0 |
| After `b.enter(Brain.TRACK)` | Track | 0 |
| After counting this tick's contact | Track | 1 |

These are substeps of one tick, not three separate ticks. Because `b.enter()` resets `aim` to 0, enter Track first, then count this tick's contact. On the 6th consecutive strike-band tick, `aim` reaches 6 and `b.enter(Brain.TELEGRAPH)` resets the displayed aim to 0, so the display shows Telegraph with aim 0/6.

**Run the check:**

```sh
GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_detection.gd 60
```

- **The untouched starter fails** (exit 1, 8 checks, 4 passed, 4 failed). The first message is:
  > The fork did not start tracking on the first tick the jelly was within 220 px (dx = 220). Switch Idle -> Track when dx <= 220 (<=, not <).
- **When you're done:** `CHECK DETECTION (Exercise 1): 8 checks, 8 passed, 0 failed` then `RESULT: PASS`.
- **A typical mistake** (the count builds up across separate visits) prints:
  > Telegraph started after interrupted contact. Reset the counter when the jelly leaves the strike band.

---

## 4. Exercise 2: Commit the attack (objective 2)

A labelled scripted rig gets the fork into Telegraph without needing Exercise 1 finished. You write the countdown and the transition to Stab. The check verifies that Stab starts exactly 72 physics ticks after Telegraph, both when the jelly stays nearby and when it leaves and comes back.

- **Scene:** `res://ex2_commit/ex2_commit.tscn`
- **Your file:** `teach/starter/ex2_commit/ex2_your_code.gd`
- **Fill in:** `static func step_telegraph(b: Brain, dx: float) -> void`
- **Constants given:** `DETECT_PX := 220.0`, `TELEGRAPH_TICKS := 72`
- **Called:** once per tick while in TELEGRAPH (not on the tick the Telegraph starts).
- **The rule:** the Telegraph lasts exactly 72 physics ticks (ticks 0–71), and the Stab starts on tick 72, **whatever the jelly does**: it may stay, leave or come back.

**About this scene's setup (scripted scaffolding):** so this exercise works even if Exercise 1 isn't finished, a scripted rig gets the fork to Telegraph. It is **not** part of the technique and not Exercise 1's answer:
- it enters Track only once the jelly is in the **orange** band (dx ≤ 125), not the blue one;
- it reaches Telegraph 5 ticks later, which lands on the same tick as Exercise 1's rule when the jelly walks straight in and stays;
- `aim` stays **0/6** on screen;
- a yellow `scripted setup` tag shows while the rig is in control.

Once Telegraph kicks in, the fork finishes its warning and attacks on tick 72, no matter whether the jelly moves away or comes back. The countdown just uses the state's tick counter instead of rechecking distance. That keeps the warning predictable - backing off helps the player dodge, but it won't cancel or restart the attack. Exercise 2 gives you a labelled scripted setup that gets the fork into Telegraph, so the learner can focus on the countdown. Its check covers both staying nearby and leaving and coming back.

`dx` is passed to the function, but the countdown does not use it. This exercise ends at Stab; the fork stays down because recovery is the next exercise.

**Run the check:**

```sh
GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_telegraph.gd 60
```

- **The untouched starter fails** (exit 1, 6 checks, 4 passed, 2 failed):
  > Stab never started. Count the Telegraph ticks and switch to Stab when 72 have passed (Telegraph ticks 0 to 71, Stab on tick 72).
- **When you're done:** `CHECK TELEGRAPH (Exercise 2): 6 checks, 6 passed, 0 failed`, `RESULT: PASS`.
- **A typical mistake** (cancelling when the jelly leaves) prints:
  > Leaving range changed the attack time. Finish the committed countdown independently of detection.

---

## 5. Exercise 3: Recover before attacking again (objective 3)

Scripted scaffolding supplies the earlier stages. You write the descent/hold distinction, the transition to Retract, the return to Idle, and the cooldown gate. The check verifies seven ticks down, eighteen holding, seventeen retracting, and forty-eight Idle ticks before detection resumes.

- **Scene:** `res://ex3_recover/ex3_recover.tscn`
- **Your file:** `teach/starter/ex3_recover/ex3_your_code.gd`
- **Fill in four functions:**
  - `step_stab(b: Brain) -> void`: switch to Retract after 7 + 18 Stab ticks.
  - `stab_part(b: Brain) -> String`: `"DOWN"` for the first 7 Stab ticks, then `"HOLD"`.
  - `step_retract(b: Brain) -> void`: switch to Idle after 17 Retract ticks, **and** start the 48-tick cooldown.
  - `cooldown_over(b: Brain) -> bool`: false while the cooldown is running.
- **Constants given:** `DOWN_TICKS := 7`, `HOLD_TICKS := 18`, `UP_TICKS := 17`, `COOLDOWN_TICKS := 48`
- **Timeline:** Stab ticks 0–6 DOWN, 7–24 HOLD → Retract ticks 0–16 → Idle. Idle ticks 0–47 ignore the jelly, even inside the strike band; on Idle tick 48 the fork can react again.
- **Hint from the code:** `b.enter()` resets `b.cooldown` to 0, so set it **after** calling `b.enter(Brain.IDLE)`.
- **Setup:** the same kind of scripted scaffolding as Exercise 2, but it plays Track and Telegraph and starts the Stab for you.

The fork moves down for seven ticks, holds for eighteen, then retracts over seventeen ticks. Once it's back up, it stays Idle for forty-eight ticks before it can detect the jelly again. Retraction and cooldown are separate stages - finishing the upward movement doesn't immediately allow another attack. That rest gives the player a chance to cross. Idle ticks 0–47 ignore the jelly, and detection picks back up at tick 48. I set the cooldown after entering Idle because entering a state clears that value. Exercise 3 provides the earlier stages so the learner can focus on finishing the attack and recovery sequence.

**Run the check:**

```sh
GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_recovery.gd 60
```

- **The untouched starter fails** (exit 1, 7 checks, 2 passed, 5 failed). The first message is:
  > The Stab must show 7 ticks going down (DOWN), then 18 ticks held down (HOLD). stab_part() decides which, from the ticks in Stab.
- **When you're done:** `CHECK RECOVERY (Exercise 3): 7 checks, 7 passed, 0 failed`, `RESULT: PASS`.
- **A typical mistake** (forgetting to start the cooldown) prints:
  > The fork reacted before its 48-tick cooldown finished. Keep it Idle until the cooldown expires.

---

## 6. Compare with the solution

The finished answers are in `teach/solution/` (same paths). Run any check against it:

```sh
GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_detection.gd 60
GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_telegraph.gd 60
GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_recovery.gd 60
```

All three print `RESULT: PASS`.

Try implementing the rule and interpreting a failing check before opening the solution. If you are stuck, identify the first failed assertion and explain what should have happened at that tick. Then compare the relevant function with the solution, rather than copying all three files. After changing your own version, rerun its check and explain why the change fixes the failure.

---

## 7. When something goes wrong

See **[DEBUGGING.md](DEBUGGING.md)**. It lists failures that really happened while building this project, each with its symptom, the output that revealed it, and the fix.

Two habits help:

1. Read the first `MESSAGE:` line and connect it to the rule. A later failure may simply be a consequence of an earlier state never being reached.
2. Watch the state and `tick` display around a transition. If the behavior is one tick early or late, write down the entry tick and the expected exit tick before changing the comparison.

Keep the check's expected result intact while fixing your implementation. A smaller failure count is useful progress, but the exercise is complete only when every assertion passes.

---

## 8. Challenge: a "lost track" timeout (optional, goes beyond the exercises)

**Goal:** if the fork has been in **Track for 120 ticks** without starting a Telegraph, it gives up: back to Idle, and it ignores the jelly for **30 Idle ticks** before it can track again.

- **Edit:** your own `ex1_detect/ex1_your_code.gd` (after Exercise 1 passes).
- **Values:** `LOST_TICKS = 120`, `REST_TICKS = 30`.
- **Tools you already have:**
  - `b.ticks` (ticks in Track);
  - `b.enter(Brain.IDLE)`;
  - `b.cooldown = REST_TICKS` set after `enter`;
  - in the Idle branch, a guard `if b.ticks < b.cooldown: return`.
- **Check it by eye:** run the Exercise 1 scene (F6) and stand inside the blue band but outside the orange one. You should see `TRACK tick` count up to 119, then, on the next tick, `IDLE tick 0 … cooldown 30`, then TRACK again when `tick` reaches 30.
- **Check the old rules still hold:** rerun `check_detection.gd`. It should still pass, because the check's longest Track lasts 44 ticks before its Telegraph. With the timeout at 40 it would fail; with 120 it passes (we verified both).

The challenge adds a timeout for when the fork keeps tracking without ever starting an attack. After 120 Track ticks, it drops back to Idle and rests for 30 ticks before it can track again. I'd watch it while standing inside detection range but outside the strike band: Track should show ticks 0–119, then Idle starts back at zero. The existing detection check should still pass, but that doesn't verify the new timeout. I'd also need to watch the 120/30 timing on its own, or write a dedicated check for it.

---

## 9. See it in the real game

- **Level 2** of Jelly Hop uses this state machine for its forks. Open `godot/` in Godot, open `res://game/level2.tscn` and press **F6**. Press **F3** (on the tested Mac laptop, **Fn + F3** was needed) for the AI debug view: bands, state, ticks, aim, cooldown, and a line to the jelly while tracking.
- **From Level 1:** finish Level 1, and on the win screen press **L** to load Level 2. This shortcut isn't shown on screen, on purpose, so Level 1's screen stays exactly as it was.
- Level 1's forks keep their original fixed rhythm.

## 10. Check your understanding (objective 4)

1. In Exercise 1, the jelly spends five ticks inside the strike band, steps out for one tick, and returns for five ticks. Should Telegraph start? Explain using the aim counter and its reset.
2. Telegraph has begun and the jelly moves outside the detection band at tick 30. What should happen at tick 72, and which display values would you use to verify it?
3. All three checks pass. What behavior have those checks verified, and what would you still need to observe in play or ask a real learner to explain?

---

Licence: `teach/` is MIT-licensed (see [LICENSE](LICENSE)).
