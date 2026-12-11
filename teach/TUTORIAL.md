# Teach a Fork to Think: a State Machine in Godot 4

<!-- Review draft. Personal walkthrough, playtesting and learner tryout remain pending. -->

## Who this is for

This tutorial is for someone who knows basic GDScript, nodes, input handling, and `_physics_process`, but has never built an NPC state machine. We'll use a reactive fork to learn how a game character detects the player, chooses an action, and moves between states.

## What you'll be able to do

1. After the tutorial, the learner can implement distance checks and consecutive-tick counting to decide when a fork prepares an attack. → Exercise 1
2. After the tutorial, the learner can implement a committed Telegraph lasting exactly 72 physics ticks, even when the jelly leaves. → Exercise 2
3. After the tutorial, the learner can implement strike, retract, and cooldown transitions without allowing an early attack. → Exercise 3
4. After the tutorial, the learner can use the debug view to explain a fork's decision and distinguish what automated checks prove from what requires playtesting. → all three exercises, then the questions at the end

---

## 1. The idea: a finite state machine

A finite state machine organizes a character's behavior into a small set of states. The character occupies one state at a time, and rules determine when it changes state. Our fork can be Idle, Track, Telegraph, Stab, or Retract. A transition is a change from one state to another, triggered by a condition such as distance or elapsed ticks.

Each physics tick follows three steps: sense, decide, and act. The fork senses `dx`, the absolute horizontal distance between its centre and the jelly's centre. Its decision code uses that distance and its counters to choose a state. The visual code then shows the result. In these exercises, `common/fork_base.gd` provides that update loop, so your work focuses on the decisions.

Separating behavior into states makes the rules easier to follow. For example, distance matters while the fork is tracking, but it does not decide when an attack finishes. When a decision looks wrong, the state display helps us identify which rule was active instead of searching through unrelated behavior.

Once Telegraph begins, the fork attacks exactly 72 physics ticks later, even if the jelly moves away. This is our design choice for a predictable warning. The player can use the warning to decide when to dodge, and the cooldown creates an opportunity to cross afterward. Whether those timings feel fair still needs playtesting.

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

Rendering speed can vary between machines, so counting rendered frames could change the warning's duration. We count physics ticks instead, with the physics rate configured to 60 ticks per second. Given the same starting conditions and tick-aligned input, this gives the checks a consistent timeline. Using elapsed seconds can also be valid in other designs; integer tick counts make the exact boundaries explicit here.

Telegraph starts at tick 0 and occupies ticks 0 through 71. Stab begins at tick 72. Starting it at tick 71 would shorten the warning by one physics tick. Count the state-entry tick when reasoning about durations, and remember that the six-tick aim requirement uses `b.aim`, not the time spent in Track.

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

Start with the state name, then check the values relevant to that state. If an Idle fork does not track, look at `dx` and whether its cooldown has finished. In Exercise 1, watch `aim` while the jelly is inside the orange band: it should count consecutive contact and reset when the jelly steps out. During Telegraph, watch `tick`, because distance no longer controls the attack time. This lets you connect a visible action to the rule that caused it.

In Exercises 2 and 3, the `scripted setup` label identifies supplied scaffolding. Its Track timing and zero aim display are intentional, as explained in those exercises; they are not evidence that your Exercise 1 code has run.

### How the checks work

- Each check drives the jelly with scripted key presses through the real game loop, prints one **PASS** or **FAIL** line per assertion, and prints a `MESSAGE:` after each FAIL that tells you what to fix.
- On the untouched starter, every check **fails on an assertion**. That's expected; your job is to make it pass.
A passing check shows that your code satisfies the assertions on the routes the check exercises. It does not prove every possible situation works, that you understand the code, or that the warning feels fair. Use the display, play the scene, and explain the decisions as well as running the checks.

A `SCRIPT ERROR` or resource-loading error is not the expected starter failure. The starter should run successfully and then fail assertions because the learner's functions are unfinished. Read the `MESSAGE:` line to identify the missing behavior.

---

## 3. Exercise 1: Detect the jelly (objective 1)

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

The boundary belongs to the band: a jelly exactly 220 px away is inside detection, and one exactly 125 px away is inside the strike band. Using `<` would exclude those boundary positions. The check deliberately visits them, so the difference is observable.

The six contact ticks must be consecutive. If the jelly stays in the strike band for five ticks, leaves for one, and returns for five more, the fork should not begin Telegraph. Keeping the old count would let separate visits add up to an attack. Reset `b.aim` when the jelly leaves the strike band, then begin counting again on re-entry.

Think through the order of your conditions. On the tick Idle becomes Track, a jelly already inside the strike band contributes the first aim tick. Also remember that `b.enter()` resets the counters. This exercise ends at Telegraph: the fork stays there, so no Stab is expected in this scene.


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

`dx` is available to the function, but this decision deliberately ignores it. Detection has already done its job by starting Telegraph. From that point, the tick counter decides when Stab begins. If we kept checking range and cancelled the warning when the jelly left, moving away and returning could change the attack time.

Keeping the warning committed gives the player a consistent signal: this attack will begin at tick 72. The check tests both staying in range and leaving and returning. This exercise ends at Stab; the fork stays down because recovery is the next exercise.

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

Without a cooldown, a jelly still near the fork could trigger another warning as soon as the fork rises. The 48-tick rest creates a predictable opportunity to bait an attack and then cross. It is separate from Retract: the fork must finish rising before the rest begins.

We measure the cooldown using ticks in Idle because that state marks the start of the rest. Idle ticks 0 through 47 ignore the jelly; detection can run again at tick 48. Set the cooldown after entering Idle, since `b.enter()` clears it. Watch both the state and tick display to distinguish a proper rest from a fork that has become stuck.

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

A lost-track timeout lets a character stop watching a target that stays nearby without committing to an attack. Here it creates another timing decision: the player can wait outside the strike band until the fork gives up, then use the short rest to move. The 30-tick rest matters because otherwise a jelly still inside detection would be tracked again immediately.

This is an extension to the original rules, so judge both its visible effect and whether the original exercise still passes. Passing the existing check confirms its tested routes still work; it does not verify the new 120/30 behavior. Observe that behavior separately and, as a further extension, design a dedicated check for it.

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
