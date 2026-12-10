# Explain pictures (show-tell), session 06 (2026-12-09)

One drawn picture per Explain beat, as the show-tell skill specifies (law 1). They are isometric Manim scenes in the Claude palette, with the kit pasted unchanged at the top of `scenes.py` (skill rule: paste, don't import). Labels are 1–3 words, at most three per beat, type ≥ 32.

| Beat | Class | Motion (what carries the claim) | Labels |
|---|---|---|---|
| E1 | `E1_StateLoop` | five kraft states appear, arrows draw, a terracotta dot steps state to state | "state", "rule" |
| E2 | `E2_FearFSM` | three dark state blocks drop in, a planner page with a branching outline lands above, links draw down | "three states", "planner", caption "per Orkin, GDC 2006" |
| E3 | `E3_Committed` | a 12-segment bar ("72 ticks") fills while the jelly leaves; the fork drops onto the empty plate; a check over the jelly | "72 ticks", "our choice" |
| E4 | `E4_Exercises` | three open crates rise, then a check draws over each | "detect", "commit", "recover" |

**Rendered so far:** last-frame stills only, at low quality (`manim -ql -s`, Manim Community 0.20.1), each with its own `--media_dir`. This is the skill's workflow step 4, "Stills first". I inspected them on a contact sheet. One fix was made after the first look: in E3, the check had overlapped "our choice" and the fork wasn't over its plate. The stills are kept outside git, in `_stills/`:

| Still | SHA-256 |
|---|---|
| `E1_StateLoop.png` | `ef72edc01da30ca17f6b4d30dcc406c307c0a3234737c7c25b72446291383dff` |
| `E2_FearFSM.png` | `662c0b7d31c629014646d7f011c5542096b94b78240ec9bb16dc47338e49b89d` |
| `E3_Committed.png` | `e1e0321c9101e59690e64d32ad42eae51ade39a4e0c6ec81c7d2ef564708a300` |
| `E4_Exercises.png` | `a8eed5c16b800fc0648f08216e213fd9350ed13d055af4d0dd673e163b902ceb` |

**Not done yet:**
- the 4K clips: their pacing (`until()` / `finish()`) reads the measured narration from `beat_sheet.json`, and there is no audio yet;
- Gate A pre-audit, `static_scene_check.py` and `manim_layout_audit.py`;
- GATE T and V checks at render.

These come in the film batch, after TTS.
