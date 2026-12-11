# SCRIPT (final narration): A9 film, "Teach a Fork to Think: a State Machine in Godot 4"

Draft by Claude Code, session 06 (2026-12-09). **Session 11 (2026-12-10): final.** Every PENDING (human) line below is now filled from the record only (Kiran's "Short answers" in `sessions/a9/A9-HUMAN-RECORD.md`, quoted word for word; the tryout facts in `sessions/a9/A9-TRYOUT-AN.md`), voiced and rendered; `tools/make_reel.py` stops if a quotation is not found verbatim in its record file. Narrator: Liam (Kokoro `am_onyx`), "in for Bear". Written for the learner in CHANGE-BRIEF.md §2: knows basic GDScript, nodes, input and `_physics_process`, but has never built an NPC state machine.

- (Sessions 06–10; none remains after session 11.) **PENDING (human)** marked a line that depends on a human result: playtest impressions, what the tryout showed (or that there wasn't one), the final verdict, the reviewer-access line. Those lines are placeholders. They must not be voiced until Kiran writes or confirms them.
- The episode title was confirmed by Kiran on 2026-12-10 (below). The challenge was decided on 2026-12-09: Option A, `LOST_TICKS = 120`, `REST_TICKS = 30`.
- Every tick number below is from the takes' own checks (`capture/take-s*-godot.log`, the same numbers as the headless validation in `capture/validate-s*-godot.log`).
- On screen, every gameplay take carries "Scripted input — real game, not human play" on every frame. The narration says so too, and never calls a take a playtest.

Title: **"Teach a Fork to Think: a State Machine in Godot 4"** (Kiran's decision, 2026-12-10). The session 07/08 DRAFT render still shows and voices the earlier working title, "Teach one game-AI technique: the reactive fork"; the final render uses this title.

---

## Walker opening and summary

**B00** (`ClaudeComposerAsk`; on screen: "Illustrative reconstruction")
> Hallo. This is Liam, in for Bear. Here's the kind of request this project started from: "Please use Walker to convert my game design document about a jelly hopping across plates, where forks watch the jelly and always give a fixed warning before they strike, into a playable Godot level." That prompt is a reconstruction for this film, not a transcript.

**B01** (hesitant-writer overview; correction: "smart forks" → "forks that follow rules")
> What got built is Level 2 of Jelly Hop: six plates and four forks. Each fork watches the jelly, warns, then strikes. Not smart forks: forks that follow a few rules you can read. Level 1 still has its old fixed rhythm. Every rule is checked by automated tests.

**B01K** (session 11; quote card, Kiran's answer (a))
> Does the warning feel fair in play? Only a person can judge that, so Kiran played Level 2 himself. In his words: "The warning was clear without debug and allowed enough time to dodge."

## Explain

**E1** (`E1_StateLoop`)
> The technique is a finite state machine. The fork is always in exactly one state: Idle, Track, Telegraph, Stab or Retract. It's in one state at a time, and simple rules say when to switch. Every physics tick, the fork senses where the jelly is, decides whether a rule fires, and acts: it moves its tines and draws its shadow.

**E2** (`E2_FearFSM`; caption "per Orkin, GDC 2006")
> Why this technique? Because games really use it. Jeff Orkin, who built the A.I. of F.E.A.R., said at the Game Developers Conference in 2006 that nearly every game with any A.I. at all uses some form of a state machine. F.E.A.R.'s soldiers had only three states, with a planner on top choosing what to do. Ours is the small end of the same idea, and it has no planner.

**E3** (`E3_Committed`; label "our choice")
> One rule here is our own design choice, not something we took from another game: once the warning starts, the attack is committed. Seventy-two ticks, 1.2 seconds, whatever the jelly does. It can leave, come back or splat, and the strike still lands on tick seventy-two. The warning is a promise.

**E4** (`E4_Exercises`)
> The tutorial is for someone who can make things move in Godot but has never built an NPC state machine. Kiran wrote its objectives. There are three exercises, each with its own check: detect the jelly, commit the attack, recover before attacking again. A fourth objective, explaining a decision with the debug view, needs a person, not a check.

## Show

**S1** (`take-s1`, F3 on; "Scripted input — real game, not human play")
> This is the real game, driven by a script, with the debug view on. The blue band is detection, 220 pixels; the orange band is the strike band, 125. The jelly lands on plate one and the fork switches to Track. Its aim count climbs, one to six, and on the sixth tick it starts the Telegraph, on tick 108. Now the jelly runs back. The fork doesn't care: the warning is committed, and the Stab lands on tick 180, exactly 72 later, on an empty plate. Then the bait pays off. While the fork retracts and cools down, the jelly crosses right under it. It lands on plate one on cooldown tick 35, and the fork ignores it, because for 48 ticks it ignores everything.

**S2** (`take-s2`)
> Two forks side by side. Fork two starts its warning on tick 174 while the jelly stands under it. The jelly crosses to plate three, so fork three starts tracking, and its warning starts later, on tick 246. The warnings are staggered, so crossing becomes a timing decision. Fork two strikes its empty plate, the jelly hops back into fork two's cooldown before fork three strikes, then crosses again while fork three recovers.

**S3** (`take-s3`)
> Now a failure on purpose. The jelly's checkpoint is plate one. It falls into the sauce while fork two is mid-warning. Fork two keeps its promise: its Stab still lands 72 ticks after its warning began, during the splat. The checkpoint fork is different. It finishes the attack it had under way, then holds still, raised, so the jelly can re-form safely. When control comes back on tick 272, it starts again in Idle with a fresh cooldown.

**S4** (`take-s4`; editorial caption "Level 2", a film overlay, not the game's HUD, as the new scene starts; then a labelled excerpt of `take-s1`, F3 on)
> How do you get to Level 2? Finish Level 1, wait for "press any key to play again", and press L. Level 2 loads. The L shortcut isn't written on that screen on purpose, because an earlier test checks the exact win-screen text. It's in the README and the tutorial instead. Here's Level 2 with the debug view on: the jelly comes into range, the fork switches to Track, then to Telegraph.

**S5** (`take-s5`, F3 on)
> Pause in the middle of a warning. Esc on Telegraph tick 20, and every fork freezes: state, tick count, cooldown, all unchanged for 91 ticks. Press Esc again and the count reads 21, exactly one tick on. The Stab still comes after 72 playing ticks. Paused time doesn't count.

**S6** (`take-s6`)
> And Level 1? Unchanged. F3 does nothing here, because there's no debug view in Level 1. The jelly stands on the first plate, and fork one still strikes its own empty plate on schedule. These forks don't watch the jelly at all. They keep the fixed rhythm they've always had, tick by tick, whatever the jelly does.

**C1** (code card `fork.gd:377–384`, then a held frame of S1, labelled "Held frame")
> Here's the detection rule in the fork's code. In Idle, once the cooldown is over, if the jelly is present and within 220 pixels, switch to Track. On screen, that's the tick the label changes to TRACK.

**C2** (`fork.gd:390`, `:410–413`, then a labelled replay of S1's aim ticks)
> In Track, the aim count goes up by one on every tick the jelly is inside 125 pixels, and back to zero the moment it leaves. On the sixth consecutive tick, Telegraph. Consecutive is the point: six separate visits don't add up.

**C3** (`fork.gd:391–395`, then S1 and S3)
> This is the whole Telegraph branch. Look at what it doesn't read: the jelly. It only counts ticks, and on tick 72 it switches to Stab. That's why the Stab landed on time when the jelly ran away, and when it splatted.

**C4** (`fork.gd:396–409`, then the S1 cross)
> Stab is seven ticks down and eighteen held, Retract is seventeen up, and then Idle with a 48-tick cooldown. The tick it enters Idle is cooldown tick zero. Those 48 ticks are the window the jelly used to cross.

**C5** (`fork.gd:201–211`, `:419–441`, then S3)
> Two safety pieces. On a splat, only the checkpoint fork holds, and it finishes an attack first. And harmless-in-k, the question "will this fork be raised k ticks from now?", is conservative: true is a guarantee, and false promises nothing. A test explores every state the fork could reach, to check that true is never wrong.

**C6** (re-typeset log lines, labelled "Reconstruction of log lines")
> Every rule counts physics ticks, not rendered frames. The same test run at 30 and at 144 frames per second gives a Telegraph of exactly 72 ticks both times.

## Try

**T1** (`T1-reconstruction.png`, label "Reconstruction of a real run (log: …try-transcript.txt)")
> Your turn with the starter project. Run Exercise 1's check on the untouched stub and it fails, on purpose, on four assertions. Each failure prints a message that says what to fix: start tracking when the distance is at most 220, less-than-or-equal, not less-than. This screen is rebuilt from a real run's log, not recorded live.

**T2** (`T2-reconstruction.png`)
> Here's the fix: Idle to Track inside 220, back to Idle outside it, and in Track a counter that adds one inside 125 and resets to zero outside, with Telegraph on the sixth tick.

**T2W** (session 11; typeset card from `teach/TUTORIAL.md` §3, "Worked example: the first tick in the strike band")
> The tutorial has a worked example for the trickiest moment: the first tick in the strike band. Everything happens inside one physics tick. Before your code runs, the fork is in Idle with aim zero. It enters Track, and enter resets aim to zero. Then it counts this tick's contact, so aim reads one. Enter first, then count. And on the sixth consecutive tick, aim reaches six, and entering Telegraph resets the display to zero.

**T3** (`T3-reconstruction.png`)
> Run the same command again: eight checks, eight passed, exit code zero.

**T4** (Option A, chosen by Kiran 2026-12-09; session 11: typeset from `teach/TUTORIAL.md` §8, with its 0–119 Track-tick display)
> Then try a challenge with no check of its own: a lost-track timeout. If the fork has tracked for 120 ticks without starting a warning, it gives up, goes back to Idle and rests for 30 ticks before it can track again. On the state display, the Track tick count climbs to 119, and on the next tick it reads Idle, tick zero, cooldown 30. Then run Exercise 1's check again: it should still pass, but it doesn't test the timeout itself. You judge that by eye.

## Close

**K1** (drawing: "checks prove" / "eyes judge")
> What do the checks prove? Every rule, tick by tick, through the real game loop, at three frame rates, plus the cost: about a hundredth of a millisecond per fork per tick, on one machine. What they can't prove is whether the warning feels fair, whether it reads well in play, or whether a learner understood it. That takes people.

**K1B** (session 11; quote card, Kiran's answer (b))
> Kiran also compared the debug view with what he saw in play. In his words: "The display matched the behavior I observed: tracking appeared in range, warnings preceded attacks, and state/tick counters froze during pause."

**K2** (session 11; card of the tryout's bounded facts)
> What did the tryout show? One participant, A.N., worked Exercise 1 in person, from a fresh clone, in about 18 minutes. Kiran helped locate the files and gave one hint about the boundary: 220 pixels, and less-than-or-equal. The check passed, eight checks out of eight. A.N. was unsure about the first aim tick, because the enter function resets the counters, and that led to a worked example in the tutorial. That's one person and one exercise, not evidence about all learners. Exercises 2 and 3 haven't been tried by a learner.

**K3** (session 11; quote card, Kiran's confirmed next step (c), marked future work)
> One next step, and it's future work, not part of this assignment. In Kiran's words: "Next, I plan to introduce two or three new challenges. A fork with a different pause-and-strike pattern would change when the player jumps, while a moving landing spot would change where they aim."

**K4** (drawing: human / AI)
> Who did what: Kiran decided the design, the committed warning, the strike band and the Level 2 route. He wrote the learner, the objectives, the exercise plan and the failure messages, and reviewed every draft. Claude Code wrote the fork's code, the tests, the teaching projects and these drafts.

**K4K** (session 11; quote card, Kiran's answer (d))
> And in Kiran's own words: "I reviewed and approved design decisions, performed gameplay checks, and ran the fresh-clone walkthrough with implementation assistance. Claude Code built the implementation, tests, benchmark, teaching projects, and film tooling. Documentation drafts also received assistance and were reviewed by me."

**K5** (revision slate; session 11: on screen "Game source as captured: 18a5abc (unchanged through <HEAD at render>)", the AI-voice line and the description line; the SHAs are spelled with commas so Kokoro reads each letter)
> Everything you saw is the game source as captured at revision one, eight, A, five, A, B, C. It's unchanged through eight, three, B, nine, B, A, B, the latest commit when this film was rendered, and the source fingerprint is on screen. The repository and this film's details are linked in the description. And the narration you've been hearing is an AI voice, made with Kokoro text to speech.

## Verdict → Your Turn → outro

**BVDT** (`ClaudeVerdictArtifact`; lead pause 0.5 s; handoff line per the your-turn skill)
> Let's recap with Claude. The checks prove the rules hold in the scenarios they test: detection, the six-tick aim, the committed 72-tick warning, the strike and the cooldown, the respawn hold, pause, and Level 1 unchanged. Kiran's own play found the warning readable and dodgeable. And one learner passed Exercise 1. That's the verdict, and it claims nothing beyond that.

**BHTF** (`ClaudeComposerAsk`, `greeting: "Your turn."`; the prompt read in full)
> "I'm learning game A.I. in Godot. I have a fork that moves through Idle, Track, Telegraph, Stab and Retract, counting physics ticks. Before I change anything, help me predict: if I change the aim count from 6 to 3 consecutive ticks, (1) on which tick of my check's route will the Telegraph now start, (2) which assertion will fail and what will it print, and (3) does the change make the fork feel fairer or less fair, and how would I find out?"
> (On-screen checks for the viewer: write the prediction down before you run the check; then run it and compare.)

**BOUT** (`ClaudeTitleOutro`; 1.0 s silent tail; no jingle, no game audio)
> Teach a Fork to Think: a State Machine in Godot 4. At Nik Bear Brown.

## Reviewer access (for SUBMISSION, not voiced)

Not claimed in the film. The voiced line (K5) is only "The repository and this film's details are linked in the description." The link checks in a private window stay Kiran's (checklist 5.12, 9.9).

## The PENDING (human) lines in this script (all filled in session 11)

1. B01: whether the warning feels fair in play (Kiran's playtest).
2. K2: what the tryout showed, or that there wasn't one.
3. K3: the next step.
4. K4: Kiran's own words on the human/AI split.
5. BVDT: the playtest and tryout results, and the final verdict.
6. Reviewer access line.

The episode title is confirmed (Kiran, 2026-12-10). T4's challenge is decided (Option A, `LOST_TICKS = 120`, `REST_TICKS = 30`, Kiran 2026-12-09); it must still match TUTORIAL.md (COVERAGE-PLAN.md, final checks).
