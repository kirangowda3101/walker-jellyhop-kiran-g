# WHISPER transcript check

faster-whisper base.en (local), 38 beats. Similarity is word-level (difflib) after normalisation; under 0.90 = REVIEW.

| Beat | Similarity | Result | Differences (script → heard) |
|---|---|---|---|
| B00 | 0.976 | ok | `godot` → `go dough` |
| B01 | 1.000 | ok | identical |
| B01K | 0.912 | ok | `in` → `and`; `kiran` → `curran`; `two` → `to` |
| E1 | 1.000 | ok | identical |
| E2 | 0.938 | ok | `a i` → `ai`; `any a i` → `an ai`; `s` → `as` |
| E3 | 1.000 | ok | identical |
| E4 | 0.941 | ok | `in godot` → `and go dough`; `kiran` → `curran` |
| S1 | 0.978 | ok | `tick it` → `ticket`; `cooldown` → `cool down` |
| S2 | 0.981 | ok | `cooldown` → `cool down` |
| S3 | 0.916 | ok | `stab` → `stabs`; `lands` → `land`; `had under way` → `underway`; `re form` → `reform`; `cooldown` → `cool down` |
| S4 | 0.959 | ok | `win screen` → `windscreen`; `readme` → `read me` |
| S5 | 0.865 | REVIEW | `esc on` → `escon`; `tick` → `ticked`; `and` → `in`; `cooldown` → `cool down`; `esc` → `esque`; `paused` → `pause` |
| S6 | 1.000 | ok | identical |
| C1 | 0.577 | REVIEW | `fork's` → `forks`; `` → `and that's the test and that's the test so go ahead and see okay we'll see you in a little bit bye bye bye bye bye bye bye bye bye bye bye bye bye bye bye bye bye bye` |
| C1R | 1.000 | ok | identical |
| C2 | 0.958 | ok | `sixth` → `six th` |
| C2R | 1.000 | ok | identical |
| C3 | 0.963 | ok | `tick` → `ticks` |
| C3R | 1.000 | ok | identical |
| C4 | 0.949 | ok | `tick it` → `ticket` |
| C4R | 1.000 | ok | identical |
| C5 | 0.974 | ok | `promises` → `promise is` |
| C6 | 1.000 | ok | identical |
| T1 | 0.976 | ok | `s` → ``; `run's` → `runs` |
| T2 | 1.000 | ok | identical |
| T2W | 0.973 | ok | `in` → `an`; `enter` → `enters` |
| T3 | 0.917 | ok | `passed` → `past` |
| T4 | 0.978 | ok | `cooldown` → `cool down`; `s` → `` |
| K1 | 1.000 | ok | identical |
| K1B | 0.959 | ok | `kiran` → `curran`; `` → `slash` |
| K2 | 0.939 | ok | `tryout` → `try out`; `a n` → `an`; `kiran` → `curran`; `a n` → `an`; `` → `the` |
| K3 | 0.940 | ok | `and it's` → `in its`; `kiran's` → `curran's` |
| K4 | 0.959 | ok | `kiran` → `curran`; `fork's` → `forks` |
| K4K | 0.978 | ok | `kiran's` → `curran's` |
| K5 | 0.942 | ok | `a b c` → `abc`; `and` → `in`; `kokoro` → `kakoro` |
| BVDT | 0.945 | ok | `cooldown` → `cool down`; `respawn` → `respond`; `kiran's` → `curran's` |
| BHTF | 0.970 | ok | `a i` → `ai`; `check's` → `checks` |
| BOUT | 0.933 | ok | `nik` → `nick` |

## Transcripts

- **B00**: Hello, this is Liam in For Bear. Here's the kind of request this project started from, please use Walker to convert my game design document about a jelly hopping across plates, where forks watch the jelly and always give a fixed warning before they strike into a playable go-dough level. That prompt is a reconstruction for this film, not a transcript.
- **B01**: What got built is level two of Jelly Hop, six plates, and four forks. Each fork watches the jelly, warns, then strikes. Not smart forks, forks that follow a few rules you can read. Level one still has its old fixed rhythm. Every rule is checked by automated tests.
- **B01K**: Does the warning feel fair and play? Only a person can judge that, so Curran played level to himself. In his words, the warning was clear without debug and allowed enough time to dodge.
- **E1**: The technique is a finite state machine. The fork is always in exactly one state, idle, track, telegraph, stab or retract. It's in one state at a time and simple rules say when to switch. Every physics tick, the fork senses where the jelly is, decides whether a rule fires and acts. It moves its tines and draws its shadow.
- **E2**: Why this technique because games really use it? Jeff Orkin, who built the AI of F-E-A-R, said at the Game Developers Conference in 2006 that nearly every game with an AI, at all uses some form of a state machine. F-E-A-R as soldiers had only three states, with a planner on top choosing what to do. Ours is the small end of the same idea, and it has no planner.
- **E3**: One rule here is our own design choice, not something we took from another game. Once the warning starts, the attack is committed. 72 ticks, 1.2 seconds, whatever the jelly does. It can leave, come back or splat, and the strike still lands on tick 72. The warning is a promise.
- **E4**: The tutorial is for someone who can make things move and go-dough but has never built an NPC state machine. Curran wrote its objectives. There are three exercises each with its own check. Detect the jelly. Commit the attack. Recover before attacking again. A fourth objective explaining a decision with the debug view needs a person not a check.
- **S1**: This is the real game driven by a script with the debug view on. The blue band is detection 220 pixels. The orange band is the strike band 125. The jelly lands on plate one and the fork switches to track. Its aim count climbs one to six, and on the sixth ticket starts the telegraph on tick 108. Now the jelly runs back. The fork doesn't care. The warning is committed, and the stab lands on tick 180 exactly 72 later on an empty plate. Then the bait pays off. While the fork retracts and cools down, the jelly crosses right under it. It lands on plate one on cool down tick 35, and the fork ignores it, because for 48 ticks, it ignores everything.
- **S2**: Two forks side by side, fork two starts its warning on tick 174 while the jelly stands under it. The jelly crosses to plate three, so fork three starts tracking, and its warning starts later on tick 246. The warnings are staggered so crossing becomes a timing decision. Fork two strikes its empty plate, the jelly hops back into fork two's cool down before fork three strikes, then crosses again while fork three recovers.
- **S3**: Now a failure on purpose. The jelly's checkpoint is plate one. It falls into the sauce while fork two is mid-warning. Fork two keeps its promise. Its stabs still land 72 ticks after its warning began during the splat. The checkpoint fork is different. It finishes the attack it underway, then holds still raised so the jelly can reform safely. When control comes back on tick 272, it starts again in idle with a fresh cool down.
- **S4**: How do you get to level 2? Finish level 1, wait for press any key to play again and press L. Level 2 loads. The L shortcut isn't written on that screen on purpose because an earlier test checks the exact windscreen text. It's in the read me and the tutorial instead. Here's level 2 with the debug view on, the jelly comes into range, the fork switches to track, then to telegraph.
- **S5**: Pause in the middle of a warning, Escon Telegraph ticked 20 in every fork freezes, state tick count cool down all unchanged for 91 ticks. Press Esque again and the count reads 21 exactly one tick on. The stab still comes after 72 playing ticks, pause time doesn't count.
- **S6**: And level 1 unchanged, F3 does nothing here because there's no debug view in level 1. The jelly stands on the first plate and fork 1 still strikes its own empty plate on schedule. These forks don't watch the jelly at all. They keep the fixed rhythm they've always had, tick by tick, whatever the jelly does.
- **C1**: Here's the detection rule in the forks code. In idle, once the cooldown is over, if the jelly is present and within 220 pixels, switch to track. And that's the test. And that's the test. So, go ahead and see. Okay. We'll see you in a little bit. Bye. Bye. Bye. Bye. Bye. Bye. Bye. Bye. Bye. Bye. Bye. Bye. Bye. Bye. Bye. Bye. Bye. Bye.
- **C1R**: On screen, that's the tick the label changes to track.
- **C2**: In track, the aim count goes up by one on every tick the jelly is inside 125 pixels and back to zero the moment it leaves. On the 6th consecutive tick telegraph.
- **C2R**: Consecutive is the point, six separate visits don't add up.
- **C3**: This is the whole telegraph branch. Look at what it doesn't read, the jelly. It only counts ticks, and on ticks 72 it switches to stab.
- **C3R**: That's why the stab landed on time when the jelly ran away and when it splatted.
- **C4**: Stab is 7 ticks down and 18 held, retract is 17 up, and then idle with a 48 tick cooldown. The ticket enters idle is cooldown tick 0.
- **C4R**: Those 48 ticks are the window the jelly used to cross.
- **C5**: Two safety pieces on a splat only the checkpoint fork holds and it finishes an attack first. And harmless in K, the question, will this fork be raised K ticks from now is conservative. True is a guarantee and false promise is nothing. A test explores every state the fork could reach to check that true is never wrong.
- **C6**: Every rule counts physics ticks, not rendered frames. The same test run at 30 and at 144 frames per second gives a telegraph of exactly 72 ticks both times.
- **T1**: Your turn with the starter project. Run exercise one check on the untouched stub and it fails on purpose on four assertions. Each failure prints a message that says what to fix. Start tracking when the distance is at most 220, less than or equal, not less than. This screen is rebuilt from a real runs log, not recorded live.
- **T2**: Here's the fix idle to track inside 220, back to idle outside it, and in track a counter that adds one inside 125 and resets to zero outside, with telegraph on the sixth tick.
- **T2W**: The tutorial has a worked example for the trickiest moment, the first tick in the strike band. Everything happens inside one physics tick. Before your code runs, the fork is an idle with aim zero. It enters track and enters resets aim to zero. Then it counts this tick's contact, so aim reads one. Enter first, then count. And on the sixth consecutive tick, aim reaches six, and entering telegraph resets the display to zero.
- **T3**: Run the same command again, 8 checks, 8 past, exit code 0.
- **T4**: Then try a challenge with no check of its own, a lost track timeout. If the fork has tracked for 120 ticks without starting a warning, it gives up, goes back to idle and rests for 30 ticks before it can track again. On the state display, the track tick count climbs to 119, and on the next tick it reads idle, tick zero, cool down 30. Then run exercise one check again, it should still pass but it doesn't test the timeout itself. You judge that by eye.
- **K1**: What do the checks prove every rule tick by tick through the real game loop at three frame rates plus the cost, about a hundredth of a millisecond per fork per tick on one machine? What they can't prove is whether the warning feels fair, whether it reads well in play, or whether a learner understood it, that takes people.
- **K1B**: Curran also compared the debug view with what he saw in play. In his words, the display matched the behavior I observed, tracking appeared in range, warnings preceded attacks and state slash tick counters froze during pause.
- **K2**: What did the try-out show one participant An worked exercise one in person from a fresh clone in about 18 minutes? Curran helped locate the files and gave one hint about the boundary, 220 pixels and less than or equal. The check passed, 8 checks out of 8. An was unsure about the first aim tick because the enter function resets the counters and that led to a worked example in the tutorial. That's one person and one exercise, not evidence about all learners. The exercises two and three haven't been tried by a learner.
- **K3**: One next step in its future work not part of this assignment. In Curran's words, next, I plan to introduce two or three new challenges. A fork with a different pause and strike pattern would change when the player jumps while a moving landing spot would change where they aim.
- **K4**: Who did what, Curran decided the design, the committed warning, the strike band, and the level two route. He wrote the learner, the objectives, the exercise plan, and the failure messages, and reviewed every draft. Claude Code wrote the Forks Code, the tests, the teaching projects, and these drafts.
- **K4K**: And in Curran's own words, I reviewed and approved design decisions, performed gameplay checks, and ran the fresh clone walkthrough with implementation assistance. Claude Code built the implementation, tests, benchmark, teaching projects, and film tooling. Documentation drafts also received assistance and were reviewed by me.
- **K5**: Everything you saw is the game source as captured at revision 1, 8A5 ABC. It's unchanged through 8-3, B-9, B-A-B, the latest commit when this film was rendered and the source fingerprint is on screen. The repository in this film's details are linked in the description, and the narration you've been hearing is an AI voice made with Kakoro text-to-speech.
- **BVDT**: Let's recap with Claude. The checks prove the rules hold in the scenarios they test. Detection, the six-tick aim, the committed 72-tick warning, the strike and the cool down, the respond hold, pause, and level one unchanged. Curran's own play found the warning readable and dodgeable. And one learner passed exercise one. That's the verdict, and it claims nothing beyond that.
- **BHTF**: I'm learning game AI in Godot. I have a fork that moves through idle, track, telegraph, stab, and retract counting physics ticks. Before I change anything, help me predict. If I change the aim count from 6 to 3 consecutive ticks, one on which tick of my checks route will the telegraph now start, two which assertion will fail and what will it print, and three does the change make the fork feel fairer or less fair and how would I find out?
- **BOUT**: Teach a fork to think a state machine in Godot 4 at Nick Bear Brown.

## Session 12 notes (Claude Code, 2026-12-10)

- B00 is the only regenerated beat ("Hallo" → "Hello"). Whisper: **0.976 ok**; transcript begins "Hello, this is Liam in For Bear." (session 11's B00 was 0.959 with `hallo` → `hello`).
- **C1 0.577 REVIEW in this full run** (a trailing "and that's the test … bye bye bye …" that is not in the audio). C1's mp3 is the reused file, SHA-256 `7b0a8648…c96d4`, unchanged since session 11 (`final/qc/reused-mp3.sha256` OK), where it scored 0.966. Rerun alone twice (`tools/whisper_check.py C1`): **0.966 ok** both times, `fork's` → `forks` only. Read as an ASR hallucination in the batch run; threshold unchanged.
- S5 0.865 REVIEW: same as session 11 (reused audio; "Esc" heard as "esque").
