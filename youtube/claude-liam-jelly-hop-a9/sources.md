# Sources for the A9 film's Explain beats (candidates; Kiran confirms before any go into SOURCES.md)

Found and read by Claude Code in session 05 (2026-12-09). Each entry gives the URL, what was read, and exactly what it supports. Quotes are short and verbatim from the page read. Not yet added to SOURCES.md.

## 1. Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R." (Game Developers Conference 2006)
- **URL:** https://pages.cs.wisc.edu/~dyer/cs540/handouts/gdc2006_orkin_jeff_fear.pdf (a course-handout copy of the paper; the paper names Orkin's site, http://www.jorkin.com). GDC Vault listing of the talk: https://gdcvault.com/play/1013394/Three-States-and-a-Plan (not opened).
- **Read:** pages 1–2 of the PDF.
- **Supports:**
  - that FSMs are among the most common game-AI techniques: "Nearly every game that exhibits any A.I. at all uses some form of an FSM to control character behavior, and A* to plan paths." (p. 1);
  - that a commercial shooter, F.E.A.R. (Monolith), used a deliberately small FSM: "The FSM for characters in F.E.A.R. has only three states" (p. 1); "The three states in our state machine are Goto, Animate, and UseSmartObject." (p. 2);
  - that deciding *when to switch* is the hard part: "The tricky part of modeling character behavior is determining when to switch between these two states" (p. 2).
- **Does not support:** anything about telegraphing or fairness. F.E.A.R. adds a planner on top of the FSM; the film must not say its AI is *only* an FSM.

## 2. Damian Isla, "GDC 2005 Proceeding: Handling Complexity in the Halo 2 AI" (Game Developer, 2005-03-11)
- **URL:** https://gamedeveloper.com/programming/gdc-2005-proceeding-handling-complexity-in-the-i-halo-2-i-ai
- **Read:** the page text, by a fetch agent in this session (quotes as it reported them, from the verbatim page text).
- **Supports:**
  - that Halo 2 (Bungie) structures its AI as a hierarchical state machine: "the Halo 2 AI implements a hierarchical finite state machine (HFSM) or a behavior tree, or even more specifically, a behavior DAG (directed acyclic graph)";
  - that HFSMs are a standard technique: "HFSMs are a well-known and time-honored technique for decision-making."
- **Does not support:** telegraphing. Halo 2's AI is far larger ("on the order of 50 different behaviors"), so the film presents our five-state fork as the small end of the same idea, not as Halo's design.

## 3. Jerry Zhang, "Anatomy of an Enemy Attack in Dark Souls 3" (Game Developer, guest blog, 2022-05-31)
- **URL:** https://www.gamedeveloper.com/game-platforms/anatomy-of-an-enemy-attack-in-dark-souls-3
- **Read:** the page text, by a fetch agent in this session.
- **Supports:**
  - that a commercial action game's enemy attack has a readable wind-up before the hit and a recovery after it: "Generally, the attack animation has three phases: Anticipation, Attack, and Recovery.";
  - the opening pose as a telegraph: "It's telegraphing an attack, notifying the player to prepare for a response.";
  - the recovery as the player's opening: "usually the phase that gives players the Window of Opportunity".
- **Caveat, to be said on screen:** this is one developer-blogger's analysis of the game, not a FromSoftware postmortem or interview.

## Without a source: "my own reading of the game"

These are labelled as such in the film, or cut:
- The fairness rule that a telegraph, once started, is **committed** (cannot be cancelled, delayed or brought forward). It is this project's design rule (CHANGE-BRIEF.md §1, Kiran's decision). None of the three sources states it as a rule.
- Any comparison between the fork's 48-tick cooldown and a commercial game's recovery window, beyond what source 3 says.
- Any claim about how other games choose their telegraph length.

## Searched, not used
- Web search "GDC talk enemy attack telegraphing design state machine" (standard): it found no single GDC talk covering telegraphing and state machines together. Other results (Unity blog, Medium and Substack posts) were not read and are not used.
- A GDC 2023 Psychonauts 2 boss-fight talk write-up appeared in the results; not read, not used.
