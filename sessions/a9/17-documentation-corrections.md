# A9 documentation corrections — 2026-12-11

Prepared by Codex in ChatGPT Work from Kiran’s request to fix the review findings before submission. This is a documentation-only working-copy revision, not a new human playtest or another Claude Code run.

## Request and confirmation

- Kiran requested fixes one by one and confirmed that the ZIP had not been submitted to Canvas.
- After receiving the complete A9 SOURCES and TEST-REPORT sections together, he confirmed: “I reviewed both A9 sections; they’re accurate.”

## Corrections

- TEST-REPORT’s session-15 cost-log citations now name evidence/a9-session15-rerun/, where the copies exist. All three preserved log SHA-256 values were checked.
- SOURCES and the checklist state that session 16’s raw transcript is 716,073 bytes.
- SOURCES, TEST-REPORT and checklist row 8.1 record the actual review confirmation.
- The README’s obsolete “not yet tagged” wording is removed. The checklist distinguishes the verified original tag from publication of the corrected documentation.
- The original 21-log statement remains in its historical session record; the session-16 index already explicitly reconciles it with the 20 logs found then.
- CHANGE-BRIEF Revision 5 clarifies the scope of the final-wording credit without changing Revisions 1–4.
- CLAUDE’s dated ownership clarification records the authorized verbatim insertion of Kiran’s supplied wording, distinct from authoring it.
- The first-tick worked example now uses Kiran’s existing first-tick/reset sentences, moved verbatim from his preceding paragraph. The numerical table is unchanged and its drafting credit retained. No new explanatory prose was attributed to Kiran.
- The live DEBUGGING guide’s stale tryout status is updated. Earlier historical records remain intact.
- The submission summary’s explanation credit is narrowed to the core explanation paragraphs; existing drafting credits are retained.

## Verification

The correction process compares each archived file byte for byte against the original a9 ZIP. Game files, scripts, tests, learner stubs, solution code, assets and media are unchanged. The film’s 196-file source manifest still matches. The original ZIP remains unchanged.

The original tag audit and the independent review ran the functional checks successfully. This record does not claim a new final-tag clone or a Canvas upload: the corrected GitHub version, final ZIP and Canvas note must be generated consistently during publication.

## Publication procedure

The Kiran-run release driver is saved as prompts/a9/18-publish-documentation-revision.py. It checks the original tag object and branch, preserves the original annotated tag as a9-before-doc-fixes-20261211, commits only the listed documentation changes and this driver, and publishes the corrected a9 with a tag-specific lease and an atomic push. It then invokes the previously used audit-only workflow in prompts/a9/16-finalize-and-audit.sh. Results and exact commit/ZIP hashes are written outside the tag, beside the final ZIP; Canvas upload remains a separate action.
