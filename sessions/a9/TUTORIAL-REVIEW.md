# Technical review of teach/TUTORIAL.md

Claude Code, session 10 (`prompts/a9/10-claude-md-tutorial-review-excerpts.md`), 2026-12-10.

- **Reviewed file:** `teach/TUTORIAL.md` as committed in `53db059` (Kiran's prose), 261 lines, SHA-256 `30ec5ea6ea262873db1f83a9b8a1b216e1b053c41a657c36d596fed8a069ec51`. That is the same hash recorded in `sessions/a9/08-review-bundle.txt`.
- **Not edited.** `git diff --quiet teach/TUTORIAL.md` was clean after this review. Every correction below is a proposal for Kiran to accept or reject.
- **Method:** each factual item was compared with the files and logs named in the "Evidence" column. Every command in the tutorial was run exactly as written from the repository root (section 1).

## 1. Command runs (exactly as written, from the repository root)

| # | Tutorial line | Command | Exit | Summary lines | Matches the tutorial? |
|---|---|---|---|---|---|
| 1 | 68 | `godot --headless --path teach/starter --import` | 0 | ends `[ DONE ] loading_editor_layout` | yes (no output is promised) |
| 2 | 69 | `godot --headless --path teach/solution --import` | 0 | ends `[ DONE ] loading_editor_layout` | yes |
| 3 | 122 | `GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_detection.gd 60` | 1 | `CHECK DETECTION (Exercise 1): 8 checks, 4 passed, 4 failed` / `RESULT: FAIL` | yes: "exit 1, 8 checks, 4 passed, 4 failed" (l. 125) |
| 4 | 155 | `GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_telegraph.gd 60` | 1 | `CHECK TELEGRAPH (Exercise 2): 6 checks, 4 passed, 2 failed` / `RESULT: FAIL` | yes (l. 158) |
| 5 | 187 | `GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_recovery.gd 60` | 1 | `CHECK RECOVERY (Exercise 3): 7 checks, 2 passed, 5 failed` / `RESULT: FAIL` | yes (l. 190) |
| 6 | 203 | `GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_detection.gd 60` | 0 | `CHECK DETECTION (Exercise 1): 8 checks, 8 passed, 0 failed` / `RESULT: PASS` | yes (l. 127, 208) |
| 7 | 204 | `GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_telegraph.gd 60` | 0 | `CHECK TELEGRAPH (Exercise 2): 6 checks, 6 passed, 0 failed` / `RESULT: PASS` | yes (l. 160, 208) |
| 8 | 205 | `GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_recovery.gd 60` | 0 | `CHECK RECOVERY (Exercise 3): 7 checks, 7 passed, 0 failed` / `RESULT: PASS` | yes (l. 192, 208) |

- **Error patterns:** none of `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` appeared in runs 3–8. All three starter failures are assertion failures.
- **Logs:** the runs rewrote `logs/{starter,solution}_check_*_60fps.log`. `git status` showed no change to them afterwards, so they are byte-identical to the committed logs.
- **Not run:** the editor steps (Project Manager → Import, F5, F6, F3, the L key). These are GUI actions. They are checked against the code below, not run.

## 2. Issues found

| Line(s) | Current text (short quote) | Issue | Proposed minimal correction | Type |
|---|---|---|---|---|
| 144 | "it reaches Telegraph 5 ticks later, which lands on the same tick as Exercise 1's rule" | This is true only if the jelly walks straight into the strike band and stays there. The rig starts the Telegraph 5 ticks after Track whatever the jelly does (`ex2_fork.gd:35–37`). Exercise 1's rule would not start it if the jelly left the band. The rig's own header states the condition (`ex2_fork.gd:9–10`, `ex3_fork.gd:9–11`). | "…which lands on the same tick as Exercise 1's rule **when the jelly walks straight in and stays**;" | factual error |
| 238 | "You should see `TRACK tick` count to 120, then `IDLE tick 0 …`" | By the tutorial's own clock (l. 53, 59), a Track that gives up on its 120th tick shows `TRACK tick` 0 to 119. On the tick it would read 120, the display already shows `IDLE tick 0`. The verified 40-tick run confirms this: Track entered on tick 47 and Idle (ticks in state 0) on tick 87, so the display never shows `TRACK tick 40` (`logs/a9-ext-lost40_check_detection_60fps.log:8`, `:22`). A learner who watches for "120" won't see it. | "…count up to 119, then `IDLE tick 0 … cooldown 30` on the next tick, then TRACK again when `tick` reaches 30." | factual error |
| 73, 249 | "so **F5** runs it", "press **F6**", "Press **F3**" | F5 and F6 are Godot's default run shortcuts on Windows and Linux. On macOS, I believe the editor defaults are Cmd+B (Run Project) and Cmd+R (Run Current Scene). **I have not verified this on this machine.** The editor settings file has no shortcut overrides, so the defaults apply, but which keys those are isn't recorded in any file I can read. On a Mac laptop, the game's F3 may also need Fn. | After checking Editor → Editor Settings → Shortcuts on the Mac, add "(macOS: Cmd+B / Cmd+R; or the ▶ buttons at the top right)". If F5 and F6 do work there, no change. | unclear-optional (to confirm) |
| 150 | "This exercise ends at Stab; the fork stays down" | In Exercise 2 the Stab is drawn as `STAB` with the tines **halfway** down. `describe()` returns the plain state name, and `_tip_y()` returns `RAISED_TIP_Y / 2.0` for a Stab with no DOWN or HOLD part (`fork_base.gd:40–41`, `:72`). A learner may think the stab is broken. | "…the fork stays in Stab (drawn half-way down until Exercise 3 adds DOWN and HOLD)." | unclear-optional |
| 81 | "(…in Exercise 3 the Stab shows DOWN or HOLD)" | It shows DOWN or HOLD only once `stab_part()` is written. The starter stub returns `"STAB"` (`ex3_your_code.gd:32–34`), and Exercise 2 always shows `STAB`. | "(…in Exercise 3, once `stab_part()` works, the Stab shows DOWN or HOLD; before that it shows STAB)" | unclear-optional |
| 249 | "bands, state, ticks, aim, cooldown, and a line to the jelly while tracking" | The list is correct (`ai_debug_view.gd:42–54`). However, the game's `cooldown` is a countdown: "future Idle ticks that still ignore the jelly" (`fork.gd:338–340`, `ai_debug_view.gd:50`). The teaching display shows the fixed length 48 instead (l. 82). The same word means two different things. | Append: "(in the game, `cooldown` counts down to 0; in the exercises it shows the length, 48)" | unclear-optional |
| 92–93 | "…your job is to make it pass." / "A passing check shows…" | There is no blank line between the bullet on l. 92 and the paragraph on l. 93. In CommonMark and GitHub rendering, l. 93 becomes a lazy continuation of the second bullet, so the paragraph renders inside that list item. | Insert one blank line before l. 93. | unclear-optional (formatting) |
| 216 | "It lists failures that really happened while building this project, each with its symptom, the output that revealed it, and the fix." | Mostly correct. However, C1–C3 are typical mistakes put in **on purpose** to test the checks (`teach/DEBUGGING.md:46–79`). D5 and E2–E5 are film or tooling failures, not fork failures. "Considered, not included" records no failure (`:152`). DEBUGGING.md's own header still says "Kiran's review: PENDING" (`:3`). | Optional: "…failures that really happened while building this project (C1–C3 are typical mistakes introduced on purpose to test the checks)…". | unclear-optional |

No **broken command**, **broken link** or **unsourced claim** was found.

## 3. Checked and fine (no change needed)

| Line(s) | Item | Evidence | Result |
|---|---|---|---|
| 1 | Title "Teach a Fork to Think: a State Machine in Godot 4" | the film title Kiran confirmed in this session | no change needed |
| 7, 11–14 | Learner and objectives 1–4 | CHANGE-BRIEF.md §2, §3 (same wording; obj. 4 maps to "all three exercises, then the questions") | no change needed |
| 20, 28–45 | Five states, names and order | `common/brain.gd:5–6` | no change needed |
| 22 | `dx` is the absolute horizontal distance, centre to centre | `fork_base.gd:31` (`absf(jelly.x - fork.x)`) | no change needed |
| 22, 51 | Update loop: read `dx` → `ticks += 1` → decision → redraw, `common/fork_base.gd:30–35` | `fork_base.gd:30–35` exactly | no change needed |
| 26 | Commitment labelled "our design choice"; fairness needs playtesting | CHANGE-BRIEF.md §1 | no change needed (labelled, not attributed to any game) |
| 42 | Yellow line while tracking; no horizontal slide | `fork_base.gd:106–108`; the fork has no x movement | no change needed |
| 43 | Telegraph: growing shadow and warning effect | `fork_base.gd:88–96` (shadow), `:100` (reddish tines) | no change needed |
| 44–45 | Stab descends then holds; Retract rises | `fork_base.gd:65–76` | no change needed |
| 50 | 60 physics ticks per second; every check asserts it | `teach/starter/project.godot:18–20` (`[physics]` `common/physics_ticks_per_second=60`); `check_base.gd:36–38`; PASS line 1 of every run | no change needed (the quoted key is the last part of the full `common/…` key) |
| 52 | `b.enter()` resets `ticks`, `aim` **and** `cooldown`; entry tick is tick 0 | `brain.gd:17–22` | no change needed |
| 53, 59 | N-tick state occupies 0…N−1, `b.ticks >= N` on tick N; 72, 25 (7 + 18), 17, 48; `b.aim` vs 6 | `brain.gd:9–11`; solution `ex2_your_code.gd` (`>= TELEGRAPH_TICKS`), `ex3_your_code.gd`; all solution checks PASS | no change needed |
| 54 | Jelly moves exactly 5 px per tick, before the fork senses | `jelly.gd:6`, `:26–29` (priority 0); `fork_base.gd:27` (priority 10) | no change needed |
| 55 | `_physics_process(_delta)` ignores `delta` | `fork_base.gd:30`, `jelly.gd:26` | no change needed |
| 59 | Telegraph ticks 0–71, Stab on 72 | `ex2_your_code.gd:11–12`; starter message quoted at l. 159 | no change needed |
| 67–70 | Import commands | run 1–2 above, exit 0 | no change needed |
| 72 | Project Manager → Import → `teach/starter/project.godot` | file exists; editor UI (not run) | no change needed |
| 73 | Main scene is Exercise 1, `res://ex1_detect/ex1_detect.tscn` | `teach/starter/project.godot:9` | no change needed (see the F5/F6 row in section 2) |
| 74 | Controls A / D, arrows, R restarts | `jelly.gd:13–15`, `:31–33`; Help labels in each scene | no change needed |
| 75 | Fork x = 640, jelly x = 295, dx = 345, in all three scenes | `ex1_detect.tscn`, `ex2_commit.tscn`, `ex3_recover.tscn`: Fork `Vector2(640, 500)`, Jelly `Vector2(295, 500)`; `TRACE tick 2: dx=345` | no change needed |
| 76 | Files you don't edit: `brain.gd`, `fork_base.gd`, `jelly.gd` | each file's line 2 ("Provided; you don't edit this file") | no change needed |
| 80 | Blue ±220 detection, orange ±125 strike | `fork_base.gd:11–12`, `:80–85` | no change needed |
| 81–82 | Line 1 `<STATE>   tick <n>`; line 2 `dx <dx>   aim <aim>/6   cooldown <cooldown>`; cooldown is the length 48, Idle tick counts against it | `fork_base.gd:111–112`; solution `ex3_your_code.gd` sets `b.cooldown = COOLDOWN_TICKS`, `cooldown_over` = `b.ticks >= b.cooldown` | no change needed (see the l. 81 row in section 2) |
| 83 | Shadow grows; jelly's centre line marks where `dx` is measured | `fork_base.gd:88–96`; `jelly.gd:40` | no change needed |
| 87 | `scripted setup` label in Ex2 and Ex3; Track timing and zero aim are intentional | `ex2_fork.gd:41–44` (Idle, Track), `ex3_fork.gd:55–58` (Track, Telegraph); headers `:2–12` | no change needed |
| 91 | Scripted key presses through the real loop; one PASS/FAIL per assertion; `MESSAGE:` after each FAIL | `check_base.gd:6` (`Input.parse_input_event`, `:92`), `:10`, `:54–57` | no change needed |
| 92, 95 | Untouched starter fails on an assertion; a SCRIPT ERROR is not the expected failure | runs 3–5: exit 1, no error pattern | no change needed |
| 101–105 | Ex1 scene, file, `static func detect(b: Brain, dx: float) -> void`, constants 220.0 / 125.0 / 6, called in IDLE or TRACK after the jelly moved | `ex1_your_code.gd:5–6`, `:19–26`; `ex1_fork.gd:8–10` | no change needed |
| 106–111 | Ex1 rules (`<=` 220, `>` 220, consecutive `<=` 125 with reset, entry tick counts, 6th tick) | `ex1_your_code.gd:10–15`; CHANGE-BRIEF Revision 1 (entry tick counts) | no change needed |
| 113, 115 | Boundaries 220 and 125 visited by the check; 5 + out + 5 must not telegraph | `check_detection` route in `logs/starter_check_detection_60fps.log:6` (`s+25 220 … s+60 125, s+65 130, s+70 125`) | no change needed |
| 117 | Exercise ends at Telegraph; fork stays there | `ex1_fork.gd:3–4` | no change needed |
| 125–126 | Starter counts and first message (verbatim) | run 3; `logs/starter_check_detection_60fps.log:9` | no change needed |
| 127 | Done: `…8 checks, 8 passed, 0 failed` then `RESULT: PASS` | run 6 | no change needed |
| 128–129 | Typical mistake message (verbatim) | `logs/a9-wrong-ex1_check_detection_60fps.log:21`; CHANGE-BRIEF §5 | no change needed |
| 135–140 | Ex2 scene, file, `static func step_telegraph(b: Brain, dx: float) -> void`, constants 220.0 / 72, called in TELEGRAPH not on its start tick, the rule | `ex2_your_code.gd:5–6`, `:11–12`, `:16–22`; `ex2_fork.gd:38–39` | no change needed |
| 142–146 | Rig: not Ex1's answer; Track at orange band (≤ 125); aim stays 0/6; yellow tag | `ex2_fork.gd:2–19`, `:22`, `:32` | no change needed (see the l. 144 row in section 2) |
| 148 | `dx` passed in but deliberately ignored | solution `ex2_your_code.gd` comment "Committed: dx is deliberately not used" (TUTORIAL-PACKET §2) | no change needed |
| 158–159 | Starter counts and message (verbatim) | run 4; `logs/starter_check_telegraph_60fps.log:11` | no change needed |
| 160 | Done line | run 7 | no change needed |
| 161–162 | Typical mistake message (verbatim) | `logs/a9-wrong-ex2_check_telegraph_60fps.log:24`; CHANGE-BRIEF §5 | no change needed |
| 168–175 | Ex3 scene, file, four functions with their signatures and duties, constants 7 / 18 / 17 / 48 | `ex3_your_code.gd:5–9`, `:21–44` | no change needed |
| 176 | Timeline: Stab 0–6 DOWN, 7–24 HOLD, Retract 0–16, Idle 0–47 ignore, react on 48 | `ex3_your_code.gd:13–17`; run 8 PASS | no change needed |
| 177, 182 | Set `b.cooldown` after `b.enter(Brain.IDLE)` | `brain.gd:22`; `ex3_your_code.gd:11–12` | no change needed |
| 178 | Ex3 rig plays Track and Telegraph and starts the Stab | `ex3_fork.gd:2–5`, `:31–44` | no change needed |
| 190–191 | Starter counts and first message (verbatim) | run 5; `logs/starter_check_recovery_60fps.log:11` | no change needed |
| 192 | Done line | run 8 | no change needed |
| 193–194 | Typical mistake (cooldown never set) and its message (verbatim) | `logs/a9-wrong-ex3_check_recovery_60fps.log:21`; DEBUGGING.md C3; CHANGE-BRIEF §5 | no change needed |
| 200–208 | Solution in `teach/solution/`, same paths; three commands; all print `RESULT: PASS` | runs 6–8 | no change needed |
| 216 | Link `[DEBUGGING.md](DEBUGGING.md)` | resolves to `teach/DEBUGGING.md` (exists) | link fine (see the content row in section 2) |
| 229–237 | Challenge spec: Track 120 ticks without Telegraph → Idle, ignore 30 Idle ticks; `LOST_TICKS = 120`, `REST_TICKS = 30`; edit own `ex1_your_code.gd`; tools `b.ticks`, `b.enter`, `b.cooldown` after `enter`, guard `if b.ticks < b.cooldown: return` | TUTORIAL-PACKET §8 Option A (Kiran's choice 2026-12-09); `brain.gd:14–22`; matches film T4 (SCRIPT.md, CHECKLIST 5.6) | no change needed (see the l. 238 row in section 2) |
| 239 | Longest Track on the route is 44 ticks; 40 fails, 120 passes, "we verified both" | Track s+41 → Telegraph s+85; `logs/a9-ext-lost120_check_detection_60fps.log:34` (8/0), `logs/a9-ext-lost40_check_detection_60fps.log:31` (7 passed / 1 failed) | no change needed (the runs were made by Claude Code in session 06 on copies of the solution) |
| 241, 243 | Rationale; the passing check does not verify the new behaviour | labelled as an extension; consistent with the logs | no change needed |
| 249 | `godot/` project, `res://game/level2.tscn`, F3 debug view | `godot/game/level2.tscn` (session.gd with `level = 2`); `session.gd:77–78`, `:423` (F3 only when `level == 2`) | no change needed (see the cooldown and F-key rows in section 2) |
| 250 | L on Level 1's win screen loads Level 2; not shown on screen, on purpose | `session.gd:436–437` (`level == 1 and KEY_L` → `LEVEL2_SCENE`); CHANGE-BRIEF Revision 1 | no change needed |
| 251 | Level 1 keeps its fixed rhythm | CHANGE-BRIEF §4.1, R9 | no change needed |
| 255–257 | Understanding questions | consistent with the rules above (5 + 1 + 5 must not telegraph; Stab on tick 72) | no change needed |
| 261 | Link `[LICENSE](LICENSE)`; `teach/` is MIT | `teach/LICENSE` exists, line 1 "MIT License" | no change needed |

### Commercial-game claims

None. Searches for `F.E.A.R`, `Orkin`, `Halo`, `Souls`, `commercial`, `industry`, "most common" and "games use" found no hits in TUTORIAL.md. The general statements (l. 20, 24, 57, 241) describe the technique and this project. The one design claim, the committed warning (l. 26), is labelled "our design choice". No source is needed. Orkin (GDC 2006) stays the film's source only.

### Mermaid diagram (l. 30–39)

- **Method.** There is no Mermaid parser on this machine (`mmdc` not installed; no `mermaid` package found). My attempt to install `mermaid` and `jsdom` into `/tmp` with npm was **denied by the permission check**, so the diagram has **not** been parsed by Mermaid itself. Instead I checked it by hand against the `stateDiagram-v2` grammar and with a line-pattern script:
  - one fenced ```` ```mermaid ```` block, closed on l. 39;
  - first line `stateDiagram-v2`;
  - every other line matches `<state|[*]> --> <state>[: label]`, all 7 OK;
  - state names are plain identifiers (Idle, Track, Telegraph, Stab, Retract);
  - labels contain one colon each and no `;`, `{}`, `#` or `--`. Parentheses, commas, `+`, `>` and the Unicode `≤` are plain label text.
- **Result:** no syntax problem found. **Not verified by rendering**; a GitHub preview of the file would settle it.
- **Content:** the transitions match the rules: Idle → Track at dx ≤ 220 once the cooldown is over; Track → Idle at dx > 220; Track → Telegraph after 6 consecutive ticks at ≤ 125; Telegraph → Stab on tick 72; Stab → Retract after 25 ticks (7 + 18); Retract → Idle after 17 ticks, then a 48-tick cooldown. **No change needed.**

## 4. Counts

- **Items checked:** 75 rows. That is 57 rows in section 3 with no change needed, 8 issue rows in section 2, 8 command runs, the Mermaid check and the commercial-claims search. Many section 3 rows cover several facts, for example a signature, its constants and its call timing.
- **Issues by type:**
  - factual error: 2 (l. 144, l. 238);
  - broken command: 0;
  - broken link: 0;
  - unsourced claim: 0;
  - unclear-optional: 6 (l. 73/249 F-keys, to confirm on macOS; l. 150; l. 81; l. 249 cooldown; l. 92–93 formatting; l. 216).
- **Command runs:** 8 of 8 behaved as the tutorial says. The imports exited 0. The starter checks exited 1 on assertions, with 4/4, 4/2 and 2/5 passed/failed. The solution checks exited 0 with 8/0, 6/0 and 7/0.

## 5. Summary

The tutorial is technically sound. Every command it gives runs as written and produces the exact counts, summary lines and messages it quotes. The starter fails on assertions only, and the solution passes all three checks. Every constant (220, 125, 6, 72, 7, 18, 17, 48, 120, 30), function signature, path, scene name, link, display description and Level 2 route matches the code. The clock rules (tick 0, `>=`, physics ticks at 60) are stated correctly. The tutorial makes no commercial-game claim, and the one design claim is labelled as the author's choice.

Two statements are factually imprecise:
- the Exercise 2/3 rig matches Exercise 1's Telegraph tick only when the jelly walks in and stays (l. 144);
- the challenge's display never reads `TRACK tick 120`, because by the tutorial's own tick-0 convention it shows 0–119 and then `IDLE tick 0` (l. 238).

The other six points are optional clarity fixes. One of them, the F5/F6 keys on macOS, needs Kiran to check in the editor before any change. The Mermaid diagram passes a manual grammar check but was not parsed by Mermaid, because the package install was denied. None of the proposals has been applied. teach/TUTORIAL.md is Kiran's to change.
