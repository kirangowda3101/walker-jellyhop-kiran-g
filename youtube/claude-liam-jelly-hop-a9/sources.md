# Sources for the A9 film's Explain beats

Updated by Claude Code, session 06 (2026-12-09), after Kiran's decision 4 (2026-12-09): Explain uses one primary source, Jeff Orkin's GDC 2006 paper; the Dark Souls blog analysis is dropped; the committed-telegraph rule is introduced as **our own design choice**, not attributed to any game. The session 05 version of this file is in git history.

## 1. Primary source: Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R." (Game Developers Conference 2006)

- **URL read:** https://pages.cs.wisc.edu/~dyer/cs540/handouts/gdc2006_orkin_jeff_fear.pdf (a university course-handout copy of the paper). GDC Vault listing of the talk: https://gdcvault.com/play/1013394/Three-States-and-a-Plan (not opened).
- **How it was read (session 06):** the PDF was fetched (18 pages; SHA-256 `72965c88cbb2fd4185834e5aebd36a969960452878b75ff484daf2dc849a143b`). The fetch tool returned only raw bytes, so I extracted the text locally with `pdftotext -layout` and searched it. **Pages read: 1 and 2.** Page 1 is headed "Three States and a Plan: The A.I. of F.E.A.R." / "Jeff Orkin" / "Monolith Productions / M.I.T. Media Lab, Cognitive Machines Group". The copy and the extracted text are kept outside the repository (`/tmp/a9s06/orkin/`).
- **The film's claim:** "FSMs are common in commercial game AI; F.E.A.R.'s soldiers use a small state machine with a planner on top." Verbatim support:
  - p. 1: "Nearly every game that exhibits any A.I. at all uses some form of an FSM to control character behavior, and A* to plan paths."
  - p. 1: "The FSM for characters in F.E.A.R. has only three states, and we use A* to plan sequences of actions as well as to plan paths." (This is the "planner on top".)
  - p. 2: "The three states in our state machine are Goto, Animate, and UseSmartObject."
  - p. 2: "The tricky part of modeling character behavior is determining when to switch between these two states" (usable for E1: the rules that decide when to switch are the hard part).
- **Does not support:** anything about telegraphs, warnings or fairness. The film must not say F.E.A.R.'s AI is *only* an FSM: the paper is about the planner.

## Our design choice (no source)

- **The committed telegraph.** Once the warning starts, the attack can't be cancelled, delayed or brought forward. This is **our design choice** for this game (CHANGE-BRIEF.md §1, Kiran's decision: "an attack that is committed once Telegraph starts"). The film introduces it as our choice, and attributes it to no game and no source.
- Also unsourced, and so not claimed: how other games choose a telegraph's length, and any comparison of the 48-tick cooldown with a commercial game's recovery.

## Not used

- **Jerry Zhang, "Anatomy of an Enemy Attack in Dark Souls 3"** (Game Developer guest blog, 2022): removed (Kiran's decision 4). It was one blogger's analysis, not a primary source.
- **Damian Isla, "Handling Complexity in the Halo 2 AI"** (GDC 2005): not used. The Explain beats need only the Orkin claim. Kiran allowed it as a second primary source "if you use it"; the beat sheet doesn't, so it isn't cited.
- Session 05's search results (Unity blog, Medium and Substack posts, a Psychonauts 2 talk write-up): not read, not used.
