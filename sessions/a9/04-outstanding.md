# A9: what is left after session 04

Written by Claude Code at the end of session 04. Session 04 did nothing listed here as open.

## Done in sessions 01–04 (for reference)

| Item | Owner | Status | Where |
|---|---|---|---|
| Change brief and Revision 1 | Kiran (with Claude on claude.ai for §1, §4, §7, first three §8 answers) | done | CHANGE-BRIEF.md (`60ec18a`, `a145d36`) |
| Technique in the game (reactive FSM, Level 2, F3 view) | Claude Code | done, committed by Kiran in `ccdc925`; not yet seen in play | `godot/features/fork/`, `godot/game/` |
| Rule tests R1–R11, RR | Claude Code | done; all pass (TEST-REPORT.md, A9) | `godot/tests/test_a9_*.gd` |
| Brief-values pin added to the rule harness | Claude Code | done, uncommitted | `godot/tests/a9_base.gd` |
| CPU cost, three fresh processes | Claude Code | done, uncommitted: meets budget (0.00742–0.01015 ms per fork per tick) | `godot/tests/cost_ai.gd`, `evidence/cost-ai-*.json`, TEST-REPORT.md |
| teach/starter and teach/solution with byte-identical checks | Claude Code | done, uncommitted: solution passes all three; starter fails all three on assertions | `teach/` |
| Typical-wrong-answer runs | Claude Code | done: each prints its §5 message | `logs/a9-wrong-ex*_60fps.log`, `teach/DEBUGGING.md` C1–C3 |
| teach/LICENSE (MIT) | Claude Code | done, uncommitted | `teach/LICENSE` |
| A9 sections of CLAUDE.md, SOURCES.md, TEST-REPORT.md, README.md | Claude Code | drafted, uncommitted; Kiran's review pending | those files |

## Remaining

| # | Requirement | Owner | Status |
|---|---|---|---|
| 1 | **Human check: debug view in play.** Level 2, F3: does the view show the decision the tests assert? (R11) | Kiran | not started |
| 2 | **Human check: Telegraph readability and fairness in play.** Several runs of each §4.6 scenario: single reactive fork (approach, linger, bait then cross), two adjacent forks, respawn on a reactive checkpoint plate | Kiran | not started |
| 3 | **Human check: the L key.** On Level 1's win screen, L loads Level 2, N only mutes, Enter replays | Kiran | not started |
| 4 | **teach/TUTORIAL.md:** Kiran's prose, covering the theory, the progression, one section per exercise with its exact check command, diagrams, and a challenge | Kiran | not started; agents do not create it |
| 5 | **Review teach/DEBUGGING.md** (draft header says "Kiran's review: PENDING") and add tryout entries after item 7 | Kiran | not started |
| 6 | **Fresh-clone walkthrough:** clone, import `godot/` and both teach projects, run the game, Level 2, every check and the A9 tests | Kiran (Claude Code can run the automated part if asked) | not started |
| 7 | **Real learner tryout** (objective 4: the learner explains a trace, diagnoses a mistake and judges the warning in play) | Kiran | not started |
| 8 | **teach/REPORT.md** | Kiran | not started; agents do not create it |
| 9 | **FRICTIONAL.md A9 entries**, written from `sessions/a9/frictional-notes.md` | Kiran | not started; notes drafted |
| 10 | **Film:** Brutalist godot-walkthrough and show-tell, Explain → Show → Try, at most 15 minutes, 4K landscape, with the media SHA-256 recorded | Kiran (Claude Code can build it if asked, as in A7) | not started; README "Film: PENDING" |
| 11 | **SUBMISSION.md** for A9 | Kiran (Claude Code can draft it if asked) | not started |
| 12 | **Review and commit** this session's uncommitted changes (list in the session 04 report) | Kiran | not started |
| 13 | **Tag `a9`** | Kiran | not started |
| 14 | **Fresh-clone verification of the tag:** every counted run, the A9 tests and both teach projects from a clean clone of `a9` | Kiran (Claude Code can run it if asked) | not started |

## Open questions for Kiran raised in session 04
- **Starter messages:** with the untouched stubs, the starter fails each check with messages written for the assertions it fails (for example "Stab never started ..."). The §5 messages appear only when the matching mistake is observed, as the three wrong-answer runs show. Should the starter also print a §5 message?
- **Detection in the starter:** Exercise 2 and Exercise 3 of the starter contain the provided working detection (and, for Exercise 3, the Telegraph) in `teach/starter/common/provided.gd`, as §5 requires ("Starter provides: working detection ..."). So the Exercise 1 answer can be read in the starter's provided code.
