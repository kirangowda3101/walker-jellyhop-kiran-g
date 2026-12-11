# TYPECHECK.md — GATE T

Reel: `claude-liam-jelly-hop-a9`  |  Checked: 2026-12-10T20:58  |  Overall: PASS  |  Beats checked: 38  |  FAILs: 0

Spec: `skills/make/kerning/reference/type-spec.md` §8.  Floor: 1.9% frame-height.  Contrast: 4.5:1 WCAG.  Kern threshold: 3.5× expected advance.  Wordy budget: 2 elements.

| beat | lane | polarity | worst finding | status | fix |
|------|------|----------|---------------|--------|-----|
| B00 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B01 | ? | light | min-size §8.1: min text-run height 81px >= floor 41px | PASS | — |
| B01K | ? | — | no video | SKIP | — |
| E1 | ? | light | min-size §8.1: min text-run height 56px >= floor 41px | PASS | — |
| E2 | ? | light | min-size §8.1: min text-run height 50px >= floor 41px (individual-char fallback at 2×) | PASS | — |
| E3 | ? | light | min-size §8.1: min text-run height 63px >= floor 41px (individual-char fallback at 2×) | PASS | — |
| E4 | ? | light | min-size §8.1: min text-run height 64px >= floor 41px | PASS | — |
| S1 | ? | — | no video | SKIP | — |
| S2 | ? | — | no video | SKIP | — |
| S3 | ? | — | no video | SKIP | — |
| S4 | ? | — | no video | SKIP | — |
| S5 | ? | — | no video | SKIP | — |
| S6 | ? | — | no video | SKIP | — |
| C1 | ? | light | no-wordy-card §8.5: pull-quote (6 words ≤ 12) | PASS | — |
| C1R | ? | — | no video | SKIP | — |
| C2 | ? | light | no-wordy-card §8.5: pull-quote (6 words ≤ 12) | PASS | — |
| C2R | ? | — | no video | SKIP | — |
| C3 | ? | light | no-wordy-card §8.5: pull-quote (6 words ≤ 12) | PASS | — |
| C3R | ? | — | no video | SKIP | — |
| C4 | ? | light | no-wordy-card §8.5: pull-quote (6 words ≤ 12) | PASS | — |
| C4R | ? | — | no video | SKIP | — |
| C5 | ? | light | no-wordy-card §8.5: pull-quote (6 words ≤ 12) | PASS | — |
| C6 | ? | light | no-wordy-card §8.5: pull-quote (9 words ≤ 12) | PASS | — |
| T1 | ? | — | no video | SKIP | — |
| T2 | ? | — | no video | SKIP | — |
| T2W | ? | — | no video | SKIP | — |
| T3 | ? | — | no video | SKIP | — |
| T4 | ? | — | no video | SKIP | — |
| K1 | ? | light | min-size §8.1: min text-run height 63px >= floor 41px (individual-char fallback at 2×) | PASS | — |
| K1B | ? | — | no video | SKIP | — |
| K2 | ? | — | no video | SKIP | — |
| K3 | ? | — | no video | SKIP | — |
| K4 | ? | light | min-size §8.1: min text-run height 63px >= floor 41px (individual-char fallback at 2×) | PASS | — |
| K4K | ? | — | no video | SKIP | — |
| K5 | ? | — | no video | SKIP | — |
| BVDT | ? | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| BHTF | ? | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| BOUT | ? | light | min-size §8.1: min text-run height 43px >= floor 41px | PASS | — |

---

## Failures requiring action before cut

*None — GATE T PASS.*
---

## Check summary

| Check | Beats checked | FAILs |
|-------|---------------|-------|
| no-wordy-card §8.5 | 6 | 0 |
| min-size §8.1 | 17 | 0 |
| overflow §8.2 | 17 | 0 |
| contrast §8.3 | 17 | 0 |
| contrast-local §8.3b | 17 | 0 |
| bbox-overlap §8.6b | 17 | 0 |
| card-clip §8.13 | 17 | 0 |
| kerning §8.4 | 6 | 0 |
| redundancy §8.10 (advisory) | 1 | 0 (advisory — no exit effect) |

---

*GATE T: any FAIL blocks `./art run` and `./art final`. Fix the flagged beats and re-run `scripts/type_check.py` until green.*
