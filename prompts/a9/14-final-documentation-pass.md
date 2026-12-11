# Session 14 — consolidated A9 documentation pass

Read CLAUDE.md first, then the current CHANGE-BRIEF.md, teach/TUTORIAL.md, teach/REPORT.md, teach/DEBUGGING.md, SOURCES.md, FRICTIONAL.md, README.md, A9-CHECKLIST.md, SUBMISSION.md and sessions/a9/A9-HUMAN-RECORD.md. Read the available actual A9 handout; use its requirements rather than treating a checklist mark as proof.

## Confirmed starting point and scope

- The latest commit confirmed by Kiran is 0304bda: DEBUGGING.md reviewed, one stale tryout statement corrected, and checklist/README review status updated. Inspect the actual current status; do not reset or discard any work.
- Kiran has explicitly said that final_update.py and the earlier session-14 command have NOT been run. This prompt replaces those separate preparation steps. Do not require or execute that script.
- This is ONE documentation pass, authorized by Kiran. Apply the supplied passages below even if a local ownership instruction otherwise reserves these files; this is specific authorization to insert the supplied text and retain accurate credits.
- Do not edit game code, tests, starter/solution code, scripts/run-test.sh, media or historical session logs. Do not render, commit, push, tag, upload, delete or run git restore/reset/clean/stash/checkout. No solution code goes into the starter.
- The approved film remains https://youtu.be/Pre605xu2Gk, filename claude-liam-jelly-hop-a9.mp4, SHA-256 c698b365140c1569a9c3569432dec2e7c1beabeee13fe1caeab8f9550eae6873. Its game-source revision is 18a5abc. Do not regenerate it for these wording revisions.

## Provenance

Sections 1–15 below reproduce passages Kiran supplied in ChatGPT after reading assistant-written reference drafts. ChatGPT assembled this packet. These are assisted revisions; do not describe them as unaided or erase earlier AI involvement. Only test filenames have been normalized from automatic web links to local filenames. Keep his prose verbatim, apart from formatting. If a technical error is found, report it without silently changing its meaning.

Kiran confirmed mixed authorship for original brief sections 2, 3, 5, 6 and the final section-8 answer, and mixed wording for the narration answers, gameplay records and next-step statement. The observations and decisions are his reported facts. Existing documentation and quoted statements must retain accurate tool credits. Do not silently replace all previous Claude credits with ChatGPT or vice versa: identify the new reference drafts and packet as ChatGPT work, while preserving verified earlier credits.

Approval of the final SUBMISSION summary, retrospective reflections and REPORT rig rationale is still pending. DEBUGGING review is already recorded as complete. Do not invent another human review or claim that any explanation has been independently written. Whether the revised material satisfies the course's own-words requirement is for the instructor to assess.

## Apply these changes together

### 1. Historical brief and current authorship corrections

Preserve the original CHANGE-BRIEF.md text. If not already present, append a dated Revision 3, 2026-12-10, correcting the original claim that sections 2, 3, 5, 6 and the last section-8 answer were written independently and merged unchanged: their wording was mixed, with AI drafting assistance and Kiran's review and approval. This revision must not pretend to predate implementation.

Check SOURCES.md and SUBMISSION.md for the corresponding current claims and correct them consistently. Preserve dated historical correction notes and credit for Claude Code's implementation, Claude chat's recorded work and ChatGPT's reference drafts/packet. Do not remove one contributor's credit when replacing another clause.

### 2. Tutorial and objectives

Replace the corresponding conceptual paragraphs in teach/TUTORIAL.md with supplied sections 1–7. Replace redundant paragraphs rather than appending duplicate explanations. Keep commands, constants, function signatures, file paths, quoted check output, exact failure messages, diagrams, the first-tick worked-example table and the section structure. The numbers and behaviour remain unchanged. Keep the challenge's explicit limitation: the existing check does not verify the 120/30 extension.

Use section 8 for the current learning objectives. Use section 10's audience sentence in the learner introduction; the remaining section-10 sentences explain the progression. Use section 9 for the current exercise descriptions without changing the learner stubs or implementation.

Update the stale tutorial header: assisted walkthrough, two gameplay passes and AN's Exercise-1 tryout were completed on 2026-12-10. Add a concise provenance line referring to this prompt and SOURCES.md. Leave factual descriptions of the supplied scaffolding clear.

### 3. Brief Revision 4

If not already present, append Revision 4 dated 2026-12-10, containing section 8's objectives and section 9's exercise plan, with their check mappings. It was supplied after assistant reference drafts and after implementation; preserve that chronology. Keep the original sections 3 and 5 untouched.

For each exercise include its original typical failure message, word for word, labelled as unchanged check output:
- Exercise 1: Telegraph started after interrupted contact. Reset the counter when the jelly leaves the strike band.
- Exercise 2: Leaving range changed the attack time. Finish the committed countdown independently of detection.
- Exercise 3: The fork reacted before its 48-tick cooldown finished. Keep it Idle until the cooldown expires.

### 4. Report

Synchronize the REPORT's current objectives with section 8 and label the later revision honestly. Use section 10 for the learner/progression rationale and section 11 for the scaffolding rationale.

The actual original placeholder is '- Rationale for this choice from Kiran's side: PENDING (Kiran).' Do not search only for a line containing 'rig' or 'scaffold'; that misses this placeholder. Replace that placeholder (or the existing draft rationale if one was subsequently inserted), avoiding duplicates. Keep this newly supplied rationale marked pending Kiran's final review.

Preserve section 11 verbatim, and add a separate contribution note: Claude Code implemented the replacement rigs; Kiran chose and approved that change. This clarifies project-owner phrasing such as 'I replaced' without rewriting his paragraph.

Retain the existing measured cost, limitations, predicted-versus-observed comparison, one-participant/one-exercise limit and assisted-walkthrough label. Do not invent a new measurement or learner result.

### 5. FRICTIONAL

Add sections 12–15 below as one clearly labelled retrospective A9 section, supplied by Kiran after reference drafts, assembled by ChatGPT, pending Kiran's final review. Preserve the source references. Keep genuine uncertainty and avoid inventing motives, feelings or learning. These four accounts are sufficient material to review; do not demand eight accounts simply because an earlier template listed eight events.

If an unapproved 'A9 events from the record' eight-item DRAFT already exists, replace that unapproved draft section with these supplied four accounts rather than duplicating both. Preserve earlier historical entries.

Correct labels that call AI-written summaries merely 'transcribed': distinguish the user's reported observations from assistant drafting. Preserve the historical 'tryout pending' line with a dated update pointing to AN's completed tryout, if that update has not already been added. Do not imply that these retrospective entries were written during the original attempts.

### 6. Disclosures, summary and checklist

Ensure SOURCES.md credits the original assistance and these supplied assisted revisions. Record that the narration's 'in Kiran's words' quotations had mixed wording and were reviewed/approved by him; the user chose to keep the existing film with a disclosure. Do NOT state that the YouTube description was updated unless there is an explicit record that Kiran saved that edit. If not confirmed, leave that confirmation on the one final open-items list.

Rewrite only the A9 'Summary of my work' in SUBMISSION.md using the established decisions and evidence. It stays DRAFT. Keep the known limitations accurate and preserve the film URL/checksum. Do not add the final commit's own SHA to that same commit. Preserve earlier assignment blocks.

In A9-CHECKLIST.md, preserve table column counts. Mark supplied wording as applied with its assistance disclosed; do not certify own-words compliance. Keep new report-rationale, retrospective-entry and summary approval pending. Keep final-tag clone/tests/ZIP/revision verification and Canvas pending until done. Keep DEBUGGING review and recorded access checks done.

## Verification and one review report

Read git status/diff before and after. Show that this pass changed no game/test/starter/solution code and did not modify media. Verify that all technical values and exact exercise failure messages were preserved. Keep any pre-existing unrelated modifications clearly distinguished.

Write sessions/a9/14-review.md with:
1. Result and material issues, if any.
2. The complete uncommitted diff, plus the paths and contents of new documentation files relevant to review.
3. In full, grouped together: the A9 submission summary and limitations; report learner/progression and rig rationale; the four retrospective accounts; and brief Revisions 3 and 4.
4. One grouped list of genuine remaining human confirmations, followed by the final tag/audit/ZIP/Canvas steps. Do not open separate rounds for cosmetic edits.
5. git status --short and git diff --stat; transcript size/ignore status if available, without claiming a still-running transcript has been fully excerpted.

Final response: report the review file's path, whether the requested documentation was applied, whether prohibited paths changed, and any material blockers. Then stop. Nothing is committed or tagged.

---

# Supplied passages

## 1. State-machine explanation — Kiran's supplied revision

A state machine breaks a character's behavior down into a handful of states. The fork is only ever in one state at a time - Idle, Track, Telegraph, whatever - and it switches to another state when some condition gets met, like the jelly getting close or a timer running out. I used this to keep detecting the jelly, warning, attacking, and recovering all separate, so each stage has its own clear rules that are easier to test and check in the debug view.

## 2. Physics-clock explanation — Kiran's supplied revision

I update the fork once per physics tick, and the project's set to 60 ticks per second. I count physics ticks rather than rendered frames, so a different display frame rate won't mess with the attack timing. A 72-tick warning works out to 1.2 seconds. When a state starts, its counter begins at zero, so Telegraph takes up ticks 0–71 and Stab kicks in on tick 72.

## 3. Detection and consecutive counting — Kiran's supplied revision

The fork starts tracking once the jelly's within 220 pixels, and it goes back to Idle when the distance goes past 220. While it's tracking, it counts consecutive ticks where the jelly's within 125 pixels - both boundaries count as inside. If the jelly leaves that smaller band, the count resets, so separate visits can't add up to an attack. On the sixth consecutive tick, Telegraph begins. And if the jelly's already inside the smaller band when tracking starts, that first tick counts too. Entering a state resets the counters, which is why I enter Track before counting contact. Entering Telegraph also resets aim - that's why its display reads zero when the warning starts.

## 4. Commitment — Kiran's supplied revision

Once Telegraph kicks in, the fork finishes its warning and attacks on tick 72, no matter whether the jelly moves away or comes back. The countdown just uses the state's tick counter instead of rechecking distance. That keeps the warning predictable - backing off helps the player dodge, but it won't cancel or restart the attack. Exercise 2 gives you a labelled scripted setup that gets the fork into Telegraph, so the learner can focus on the countdown. Its check covers both staying nearby and leaving and coming back.

## 5. Recovery — Kiran's supplied revision

The fork moves down for seven ticks, holds for eighteen, then retracts over seventeen ticks. Once it's back up, it stays Idle for forty-eight ticks before it can detect the jelly again. Retraction and cooldown are separate stages - finishing the upward movement doesn't immediately allow another attack. That rest gives the player a chance to cross. Idle ticks 0–47 ignore the jelly, and detection picks back up at tick 48. I set the cooldown after entering Idle because entering a state clears that value. Exercise 3 provides the earlier stages so the learner can focus on finishing the attack and recovery sequence.

## 6. Display and verification — Kiran's supplied revision

I use the debug display to tie the fork's behavior to whatever state it's in at the moment. While it's in Track, I watch distance and aim; while it's in Telegraph, I watch the state's tick counter. During recovery, the state and timing tell me whether the fork's making progress or stuck. A passing check only confirms the assertions on the routes it actually tested - not every possible movement pattern, not whether the learner understands it, and not whether the warning feels fair. Those things need explanation and observation during play. The untouched starter should run and fail its assertions with helpful messages. A script error is a different kind of problem, since the intended behavior check never finished.

## 7. Optional challenge — Kiran's supplied revision

The challenge adds a timeout for when the fork keeps tracking without ever starting an attack. After 120 Track ticks, it drops back to Idle and rests for 30 ticks before it can track again. I'd watch it while standing inside detection range but outside the strike band: Track should show ticks 0 -119, then Idle starts back at zero. The existing detection check should still pass, but that doesn't verify the new timeout. I'd also need to watch the 120/30 timing on its own, or write a dedicated check for it.

## 8. Learning objectives — Kiran's supplied revisions

1. After the tutorial, the learner can set up detection boundaries and count consecutive contact ticks, resetting the count whenever contact breaks. → Exercise 1, check_detection.gd.
2. After the tutorial, the learner can make the warning finish after 72 physics ticks, even if the player leaves and comes back. → Exercise 2, check_telegraph.gd.
3. After the tutorial, the learner can implement the descent, hold, retraction, and cooldown stages without letting another attack start too early. → Exercise 3, check_recovery.gd.
4. After the tutorial, the learner can explain the fork's decisions using its debug display and tell the difference between tested behavior, understanding, and fairness. → All exercises, followed by explanation and playtesting.

## 9. Exercise plan — Kiran's supplied revisions

Exercise 1: The starter gives you the scene, movement controls, update loop, and state display. You fill in the detection boundaries and the consecutive-contact counter. The check verifies tracking at the detection boundary, going back to Idle outside it, resetting interrupted contact, and starting Telegraph on the sixth consecutive strike-band tick.

Exercise 2: A labelled scripted rig gets the fork into Telegraph without needing Exercise 1 finished. You write the countdown and the transition to Stab. The check verifies that Stab starts exactly 72 physics ticks after Telegraph, both when the jelly stays nearby and when it leaves and comes back.

Exercise 3: Scripted scaffolding supplies the earlier stages. You write the descent/hold distinction, the transition to Retract, the return to Idle, and the cooldown gate. The check verifies seven ticks down, eighteen holding, seventeen retracting, and forty-eight Idle ticks before detection resumes.

## 10. Learner and progression — Kiran's supplied revision

This tutorial is for someone who knows basic GDScript and how Godot updates a scene, but hasn't built an NPC state machine before. I split the work into detection, commitment, and recovery because each exercise adds one responsibility. The learner first decides when an attack should start, then makes the warning reliable, and finally stops the fork from attacking again too quickly.

## 11. Why I chose scripted scaffolding — Kiran's supplied revision

Exercises 2 and 3 need the fork to reach a particular starting state without making the learner finish every earlier exercise. The original shared helper gave away earlier answers, so I replaced it with labelled scripted rigs. That way each exercise runs on its own without spoiling the detection and countdown implementations.

## 12. Reflection 1: finding the correct Terminal folder — Kiran's supplied revision

During the fresh-clone walkthrough, I needed help figuring out which Terminal window and folder to use. Once I ran the commands from the cloned repository, both imports went through fine. I updated the tutorial with a step to enter the cloned folder and verify it with pwd. I reported the setup difficulty; Claude proposed the documentation change, and I approved it.

Source: assisted walkthrough record and commit f335466.

## 13. Reflection 2: checking the plate's rim — Kiran's supplied revision

The inspection found that the jelly could stand beyond the original 100-pixel strike band while still being on the plate. I went with the wider 125-pixel band, then checked the behavior in play. The fork still warned while I stood on the rim. Claude identified and implemented the boundary change; I made the decision and did the gameplay check.

Source: Revision 1, commit a145d36, gameplay pass 2.

## 14. Reflection 3: the learner tryout — Kiran's supplied revision

AN worked on Exercise 1 in person for about eighteen minutes. I helped him locate the files and gave one hint when he asked whether exactly 220 pixels counted as inside detection. His final check passed all eight assertions. His question about counting the first aim tick led to a worked example showing the state and counter changes within a single tick. This was one participant and one exercise, so I can't generalize the result to all learners.

Source: sessions/a9/A9-TRYOUT-AN.md and its evidence files.

## 15. Reflection 4: the film greeting — Kiran's supplied revision

During my final viewing, I noticed the opening used "Hallo" and asked for "Hello." We first treated it as a mistake, but the later inspection found that "Hallo" came from the course template's example. I kept the change as a presentation preference. Claude regenerated the opening and checked the revised film; I watched it and didn't spot any further issues.

Source: CAPTURE Session 12 and the final-viewing record.
