#!/usr/bin/env bash
# A9 finalize, commit, push, tag, then fresh-clone audit and ZIP.
# Audit JSON-output guard adjusted by ChatGPT; validation is read-only.
# Kiran approved Section A of sessions/a9/15-final-approval.md and confirmed in chat
# (2026-12-11) that the film disclosure is saved in the YouTube description.
#
# Usage:  bash a9-finalize-and-audit.sh               full run
#         bash a9-finalize-and-audit.sh audit-only    rerun only the audit for an existing a9 tag
#
# macOS bash 3.2 compatible. Stops at the first failed guard. Never force-pushes,
# never moves or overwrites an existing tag.
set -euo pipefail

MODE="${1:-full}"
REPO="$HOME/Documents/walker-jellyhop-kiran-g"
BASE=0304bda
GAME_REV=18a5abc
REMOTE_URL="https://github.com/kirangowda3101/walker-jellyhop-kiran-g.git"
P16=prompts/a9/16-finalize-docs.md
T14=sessions/a9/14-final-documentation-pass.jsonl
T15=sessions/a9/15-finish-and-rerun.jsonl
T16=sessions/a9/16-finalize-docs.jsonl
APPROVAL=sessions/a9/15-final-approval.md
MANIFEST=sessions/a9/16-commit-manifest.txt
SELF_COPY=prompts/a9/16-finalize-and-audit.sh
MB=1048576
STAMP=$(date +%Y%m%d-%H%M%S)

die(){ echo; echo "STOPPED: $*" >&2; exit 1; }
say(){ echo; echo "== $(date +%H:%M:%S) $*"; }
fsize(){ wc -c < "$1" | tr -d ' '; }
check_result(){ # $1 transcript; $2=strict fails on permission denials
  local last; last=$(grep '"type":"result"' "$1" | tail -1 || true)
  [ -n "$last" ] || die "no result line in $1"
  echo "$last" | grep -q '"is_error":false' || die "$1 reports is_error"
  echo "$last" | grep -q '"subtype":"success"' || die "$1 did not finish with success"
  if ! echo "$last" | grep -q '"permission_denials":\[\]'; then
    if [ "${2:-}" = strict ]; then die "$1 had permission denials"; else echo "WARNING: $1 had permission denials"; fi
  fi
}
# godot/: tracked files must equal GAME_REV; the only allowed untracked files are generated *.gd.uid
godot_guard(){
  git diff --quiet "$GAME_REV" -- godot/ || die "tracked godot/ files differ from $GAME_REV"
  local bad n
  bad=$(git status --porcelain --untracked-files=all -- godot/ | grep -Ev '^\?\? godot/.*\.gd\.uid$' || true)
  [ -z "$bad" ] || die "unexpected godot/ changes (only untracked generated .gd.uid allowed):
$bad"
  n=$(git status --porcelain --untracked-files=all -- godot/ | grep -c '\.gd\.uid$' || true)
  echo "godot/ tracked files identical to $GAME_REV; untracked generated .gd.uid files left alone: $n"
}
remote_tag_sha(){ git ls-remote --tags origin | awk '$2=="refs/tags/a9^{}"{print $1}'; }

cd "$REPO"

# =====================================================================
# AUDIT PHASE (function; called at the end, or directly in audit-only)
# =====================================================================
audit_phase(){
  local FINAL_SHA="$1"
  local AUDIT="$HOME/Documents/a9-final-audit-$STAMP"
  local ZIP="$AUDIT/walker-jellyhop-kiran-g-a9.zip"
  local CLONE="$AUDIT/clone"
  say "Fresh clone into $AUDIT"
  mkdir -p "$AUDIT"
  git clone -q "$REMOTE_URL" "$CLONE"
  git -C "$CLONE" checkout -q --detach a9
  [ "$(git -C "$CLONE" rev-parse HEAD)" = "$FINAL_SHA" ] || die "clone a9 is not $FINAL_SHA"
  git -C "$CLONE" diff --quiet "$GAME_REV" a9 -- godot/ || die "clone: godot/ differs from $GAME_REV"

  git -C "$CLONE" archive --format=zip --prefix=walker-jellyhop-kiran-g/ -o "$ZIP" a9
  unzip -Z1 "$ZIP" | grep -Eiq '(^|/)\.godot/|__pycache__|\.DS_Store|\.(mp4|mov|avi|mkv|webm|wav|mp3|m4a|pyc)$' && die "ZIP contains cache or media"
  unzip -Z1 "$ZIP" | grep -v '/$' | sed 's#^walker-jellyhop-kiran-g/##' | sort > "$AUDIT/zip-files.txt"
  git -C "$CLONE" ls-tree -r --name-only a9 | sort > "$AUDIT/tag-files.txt"
  diff "$AUDIT/zip-files.txt" "$AUDIT/tag-files.txt" > "$AUDIT/zip-vs-tag.diff" || echo "NOTE: ZIP and tag file lists differ - see zip-vs-tag.diff"
  local ZIP_SHA; ZIP_SHA=$(shasum -a 256 "$ZIP" | awk '{print $1}')
  echo "ZIP SHA-256 $ZIP_SHA"

  cat > "$AUDIT/CANVAS-NOTE-DRAFT.txt" <<NOTE
CSYE 7270 Assignment 9 - Jelly Hop (reactive fork state machine tutorial)
Repository: https://github.com/kirangowda3101/walker-jellyhop-kiran-g
Tag: a9
Submitted commit: $FINAL_SHA
Game source (godot/) identical to: $GAME_REV
Film (unlisted): https://youtu.be/Pre605xu2Gk
Film SHA-256: c698b365140c1569a9c3569432dec2e7c1beabeee13fe1caeab8f9550eae6873
ZIP: walker-jellyhop-kiran-g-a9.zip
ZIP SHA-256: $ZIP_SHA
NOTE

  cat > "$AUDIT/audit-prompt.md" <<PROMPTA
# A9 final fresh-clone audit (report only)

You are in a fresh GitHub clone checked out at tag a9 = $FINAL_SHA. The audit folder is $AUDIT.

Expected side effects: ./scripts/run-test.sh rewrites tracked logs under logs/; test/cost runs also create untracked JSON evidence under evidence/; imports create caches (.godot/) and untracked .uid/.import files. Those generated outputs are allowed. Do not create evidence by hand: report the files produced by the checks. Apart from them, do not create, edit or delete any file in this clone. Do not use Edit or Write on clone files. Do not git add, commit, tag, push, checkout, restore, reset or clean. Do not use rm. Do not fix anything. Write only inside $AUDIT. Do not record any human confirmation; this is a scripted audit by Claude Code.

1. Import each project headless (godot, teach/starter, teach/solution) with: godot --headless --path <project> --import. Run a second pass if the first reports missing imports (A5 note).
2. Run the full check list exactly as recorded in TEST-REPORT.md and prompts/a9/08-*:
   - every earlier game test at its pinned rate (31 runs: 26 counted + 5 supplemental);
   - the 13 A9 runs;
   - the cost script;
   - the six teach checks: starter must fail on assertions only (4/4, 4/2, 2/5) with no SCRIPT ERROR; solution must pass 8/0, 6/0, 7/0.
   Compare every count with TEST-REPORT.md.
3. Confirm that git diff $GAME_REV a9 -- godot/ is empty, and that git diff a9 -- . ':(exclude)logs' is empty after the runs.
4. Exercise 1 in a scratch copy: cp -R this clone to $AUDIT/scratch-ex1. Follow teach/TUTORIAL.md setup and Exercise 1 literally, using its commands from the scratch copy. Fill in the scratch ex1_your_code.gd from the tutorial's rules only, and compare with the solution afterwards. Run check_detection.gd on the scratch starter and expect PASS 8/0. Note any tutorial step that did not work as written.
5. ZIP $ZIP (SHA-256 $ZIP_SHA): confirm it has no .godot/ or caches, no media, no entry over 25 MB, no raw .jsonl over 1 MB and no credentials, and that it matches the tag (see $AUDIT/zip-vs-tag.diff).
6. Write $AUDIT/AUDIT-REPORT.md:
   - a results table (expected vs observed) for every item above;
   - the tutorial-step notes;
   - the ZIP checks;
   - what remains for Kiran: review CANVAS-NOTE-DRAFT.txt, then upload the ZIP and SUBMISSION.md to Canvas.
   End the file with exactly these three lines, with nothing after them:
   AUDIT_RESULT: PASS        (or AUDIT_RESULT: FAIL if ANY expected count, check or verification did not match)
   AUDIT_COMMIT: <output of git rev-parse HEAD in this clone>
   AUDIT_ZIP_SHA256: <SHA-256 you computed for the ZIP>
   If anything failed, say exactly what failed above those lines and use FAIL.
PROMPTA

  say "Running audit session (this takes a while)"
  ( cd "$CLONE" && claude -p "$(cat "$AUDIT/audit-prompt.md")" --output-format stream-json --verbose --add-dir "$AUDIT" \
      --allowedTools Read Grep Glob Edit Write \
      "Bash(./scripts/run-test.sh:*)" "Bash(GODOT_PROJECT=*)" "Bash(godot:*)" "Bash(cd:*)" \
      "Bash(git status:*)" "Bash(git diff:*)" "Bash(git log:*)" "Bash(git show:*)" "Bash(git ls-files:*)" "Bash(git ls-tree:*)" "Bash(git rev-parse:*)" \
      "Bash(ls:*)" "Bash(wc:*)" "Bash(du:*)" "Bash(stat:*)" "Bash(grep:*)" "Bash(cat:*)" "Bash(head:*)" "Bash(tail:*)" "Bash(find:*)" "Bash(sort:*)" "Bash(diff:*)" \
      "Bash(cp:*)" "Bash(mkdir:*)" "Bash(unzip:*)" "Bash(zipinfo:*)" "Bash(shasum:*)" "Bash(python3:*)" \
      --disallowedTools "Bash(git add:*)" "Bash(git commit:*)" "Bash(git tag:*)" "Bash(git push:*)" "Bash(git checkout:*)" "Bash(git restore:*)" "Bash(git reset:*)" "Bash(git clean:*)" "Bash(rm:*)" \
      > "$AUDIT/audit-session.jsonl" 2>&1 ) || die "audit session exited with an error (see $AUDIT/audit-session.jsonl)"
  check_result "$AUDIT/audit-session.jsonl"

  local REPORT="$AUDIT/AUDIT-REPORT.md"
  [ -f "$REPORT" ] || die "no AUDIT-REPORT.md written"
  open "$REPORT" || true

  say "Verifying the audit outcome"
  # authored code and tests unchanged in the clone; only generated logs/caches/JSON evidence allowed
  git -C "$CLONE" diff --quiet "$GAME_REV" -- godot/ || die "clone: godot/ changed during audit"
  git -C "$CLONE" diff --quiet a9 -- . ':(exclude)logs' || die "clone: tracked files outside logs/ changed during audit:
$(git -C "$CLONE" diff --name-only a9 -- . ':(exclude)logs')"
  local bad
  bad=$(git -C "$CLONE" status --porcelain --untracked-files=all \
        | grep -Ev '^( M|\?\?) logs/[A-Za-z0-9_.-]+\.log$|^\?\? .*\.(uid|import)$|^\?\? evidence/[A-Za-z0-9_.-]+\.json$|^\?\? (.*/)?\.godot/' || true)
  [ -z "$bad" ] || die "clone: unexpected changes after audit:
$bad"
  # These are generated after git archive, so they are audit outputs, not ZIP additions.
  # Allow only regular JSON data files matching the specific evidence path rule above.
  python3 - "$CLONE" <<'PY_AUDIT_EVIDENCE'
import json
from pathlib import Path
import re
import subprocess
import sys
root = Path(sys.argv[1])
raw = subprocess.check_output([
    'git', '-C', str(root), 'ls-files', '--others', '--exclude-standard', '-z', '--', 'evidence/'
])
checked = []
for item in raw.split(b'\0'):
    if not item:
        continue
    name = item.decode('utf-8')
    if not re.fullmatch(r'evidence/[A-Za-z0-9_.-]+\.json', name):
        raise SystemExit('Unexpected generated evidence path: ' + name)
    path = root / name
    if path.is_symlink() or not path.is_file():
        raise SystemExit('Generated evidence is not a regular data file: ' + name)
    try:
        json.loads(path.read_text())
    except (ValueError, UnicodeError) as exc:
        raise SystemExit('Invalid generated JSON evidence: ' + name + ': ' + str(exc))
    checked.append(name)
print('Validated generated audit JSON evidence files:', len(checked))
for name in checked:
    print('  ' + name)
PY_AUDIT_EVIDENCE
  [ "$(git -C "$CLONE" rev-parse HEAD)" = "$FINAL_SHA" ] || die "clone HEAD moved"

  [ "$(grep -c '^AUDIT_RESULT:' "$REPORT" || true)" -eq 1 ] || die "report must contain exactly one AUDIT_RESULT line"
  grep -Eq '^AUDIT_RESULT: PASS[[:space:]]*$' "$REPORT" || die "audit did not PASS - read $REPORT"
  local RC RZ NOW_ZIP
  RC=$(sed -n 's/^AUDIT_COMMIT:[[:space:]]*//p' "$REPORT" | tr -d '[:space:]')
  RZ=$(sed -n 's/^AUDIT_ZIP_SHA256:[[:space:]]*//p' "$REPORT" | tr -d '[:space:]')
  [ "$RC" = "$FINAL_SHA" ] || die "report commit '$RC' is not $FINAL_SHA"
  [ "$RZ" = "$ZIP_SHA" ] || die "report ZIP SHA '$RZ' is not $ZIP_SHA"
  NOW_ZIP=$(shasum -a 256 "$ZIP" | awk '{print $1}')
  [ "$NOW_ZIP" = "$ZIP_SHA" ] || die "ZIP changed during the audit"
  grep -q "Submitted commit: $FINAL_SHA" "$AUDIT/CANVAS-NOTE-DRAFT.txt" || die "Canvas note commit mismatch"
  grep -q "ZIP SHA-256: $ZIP_SHA" "$AUDIT/CANVAS-NOTE-DRAFT.txt" || die "Canvas note ZIP mismatch"
  git -C "$REPO" fetch -q origin
  [ "$(cd "$REPO" && remote_tag_sha)" = "$FINAL_SHA" ] || die "origin tag a9 no longer points to $FINAL_SHA"

  say "Done"
  echo "AUDIT_RESULT: PASS"
  echo "Commit / tag a9: $FINAL_SHA"
  echo "ZIP: $ZIP"
  echo "ZIP SHA-256: $ZIP_SHA"
  echo "Canvas note draft: $AUDIT/CANVAS-NOTE-DRAFT.txt"
  echo "Audit report: $REPORT"
}

# =====================================================================
# AUDIT-ONLY MODE
# =====================================================================
if [ "$MODE" = audit-only ]; then
  say "Audit-only mode"
  git fetch -q origin
  git rev-parse -q --verify refs/tags/a9 >/dev/null || die "no local tag a9"
  LOCAL_TAG=$(git rev-parse "a9^{commit}")
  [ "$(remote_tag_sha)" = "$LOCAL_TAG" ] || die "local and origin a9 differ"
  audit_phase "$LOCAL_TAG"
  exit 0
fi
[ "$MODE" = full ] || die "unknown mode: $MODE"

# =====================================================================
# PREFLIGHT
# =====================================================================
say "Preflight guards"
HEAD_FULL=$(git rev-parse HEAD)
BASE_FULL=$(git rev-parse "$BASE^{commit}")
[ "$HEAD_FULL" = "$BASE_FULL" ] || die "HEAD is not $BASE"
BRANCH=$(git symbolic-ref --short HEAD) || die "detached HEAD"
git fetch origin
[ "$(git rev-parse '@{u}')" = "$BASE_FULL" ] || die "origin/$BRANCH is not $BASE"
git rev-parse -q --verify refs/tags/a9 >/dev/null && die "tag a9 already exists locally"
[ -z "$(git ls-remote --tags origin refs/tags/a9)" ] || die "tag a9 already exists on origin"
git diff --cached --quiet || die "something is already staged"
godot_guard
git diff --quiet "$BASE" -- scripts teach/starter teach/solution || die "scripts/ or teach code changed since $BASE"
[ -f "$T14" ] || die "missing $T14"
[ "$(fsize "$T14")" -le "$MB" ] || die "$T14 is over 1 MB; raw commit not allowed"
[ -f "$T15" ] || die "missing $T15"
check_result "$T15"
[ -f "$APPROVAL" ] || die "missing $APPROVAL"
[ -e "$T16" ] && die "$T16 already exists (rename it before rerunning)"

# Preserve the session-15 tracked logs before anything else touches them
SNAP="$HOME/Documents/a9-session15-logs-snapshot-$STAMP"
mkdir -p "$SNAP/logs"
git diff --name-only "$BASE" -- logs/ > "$SNAP/changed-logs.txt"
while IFS= read -r p; do
  [[ "$p" =~ ^logs/[A-Za-z0-9_.-]+\.log$ ]] || die "unexpected changed path under logs/: $p"
  [ -f "$p" ] || die "changed tracked log is missing (deleted?): $p"
  cp -p "$p" "$SNAP/logs/"
done < "$SNAP/changed-logs.txt"
NLOGS=$(wc -l < "$SNAP/changed-logs.txt" | tr -d ' ')
if [ "$NLOGS" -gt 0 ]; then
  # shellcheck disable=SC2046
  shasum -a 256 $(cat "$SNAP/changed-logs.txt") > "$SNAP/logs.sha256"
fi
echo "Preserved $NLOGS changed tracked logs in $SNAP"

cp "$0" "$SELF_COPY"
echo "Preflight OK on $BRANCH at $BASE"

# =====================================================================
# SESSION 16 (documentation only, no git writes)
# =====================================================================
say "Writing $P16"
cat > "$P16" <<'PROMPT16'
# A9 session 16: apply the approved statuses and prepare the commit manifest (no git writes)

Repository: ~/Documents/walker-jellyhop-kiran-g. Session 15 completed successfully (sessions/a9/15-finish-and-rerun.jsonl).
Human confirmations given by Kiran in chat on 2026-12-11:
- Section A of sessions/a9/15-final-approval.md approved as written (submission summary and known limitations, REPORT learner/progression and section 2.5 rationale, four FRICTIONAL reflections).
- The film disclosure is saved in the YouTube description.
- Keep session 15's harmless formatting changes. Retain the session-15 rerun logs as evidence.
Record only these confirmations. Do not invent any other human review, viewing, walkthrough or approval.

Hard limits: do not change code, tests, scenes, checks, scripts or media; do not edit, move or copy-over any file in logs/; do not run tests; do not render; do not git add, commit, tag, push, restore or checkout; no rm. Preserve every existing history note (CHANGE-BRIEF revisions, SOURCES drafting history, the interrupted session-14 record).

## Tasks
1. Apply exactly the after-approval edits listed in Section G of sessions/a9/15-final-approval.md (remove DRAFT markers, set approval rows to DONE). Phrase them as "approved by Kiran in chat, 2026-12-11".
2. YouTube disclosure: in SOURCES.md, SUBMISSION.md and A9-CHECKLIST.md, replace the "no record / unconfirmed" wording with "Kiran confirmed in chat on 2026-12-11 that the disclosure is saved in the YouTube description." Nothing more.
3. Checklist rows 9.1-9.8 (final audit, ZIP, Canvas) stay PENDING, with the note "post-tag; results recorded in the final audit report outside the tagged commit". Update "Last updated" for session 16.
4. Add a session-16 entry wherever sessions 14 and 15 are recorded:
   - prompt prompts/a9/16-finalize-docs.md and driver script prompts/a9/16-finalize-and-audit.sh;
   - purpose;
   - the transcript sessions/a9/16-finalize-docs.jsonl is committed raw if it is under 1 MB; otherwise the driver commits a labelled excerpt and git-ignores the raw file.
5. Make a labelled excerpt of sessions/a9/15-finish-and-rerun.jsonl with scripts/excerpt_session.py, invoked exactly as for sessions 03-08 (for example with python3 -I). Make sure the raw file is git-ignored (add one precise .gitignore line if needed), and point to the excerpt in the session record.
6. Rerun evidence: the session-15 logs that are tracked under logs/ are committed in place by the driver; do not touch them. Write evidence/a9-session15-rerun/INDEX.md listing every session-15 rerun log (path, test, rate, final result line). Copy into evidence/a9-session15-rerun/ only those session-15 logs that are untracked or git-ignored (text, under 1 MB). List any expected run whose log is missing as missing; do not fabricate. Add one pointer to INDEX.md on the session-15 rerun line in TEST-REPORT.md.
7. Write sessions/a9/16-commit-manifest.txt: one repo-relative path per line (no spaces), the files to commit:
   - every modified tracked documentation file;
   - the prompts actually used (prompts/a9/14-final-documentation-pass.md, prompts/a9/15-finish-and-rerun.md, prompts/a9/16-finalize-docs.md, prompts/a9/16-finalize-and-audit.sh);
   - sessions/a9/14-final-documentation-pass.jsonl (raw) and the session-14 review files;
   - sessions/a9/15-final-approval.md and the session-15 excerpt;
   - sessions/a9/A9-REVISED-EXPLANATIONS.md if it exists;
   - every file in evidence/a9-session15-rerun/;
   - .gitignore if changed;
   - the manifest itself.
   Do NOT list files under logs/ (the driver adds the changed tracked logs itself).
   Exclude: prompts or scripts that were never run (for example 14-apply-own-words.md, final_update.py), the raw session-15 transcript, sessions/a9/16-finalize-docs.jsonl, untracked a6 or older evidence, anything under godot/ (including generated .gd.uid files), scripts/, teach/starter/ or teach/solution/, caches (.godot/, __pycache__, .DS_Store) and media.
   Add these comment lines:
   `# EXCERPT_USAGE: <the exact command you used for the session-15 excerpt, including interpreter flags such as -I, with the input path replaced by IN and the output path replaced by OUT; if the helper writes to stdout, end with > OUT>`
   `# SESSION16_EXCERPT_PATH: <where the session-16 excerpt should be written, under sessions/a9/, same naming as the other excerpts>`
   End with a `# EXCLUDED:` comment block listing every other modified or untracked path from `git status --porcelain --untracked-files=all` and why it is left out.
8. Print a short summary: the files changed, any DRAFT marker still present (with the reason), and the manifest line count.
PROMPT16

say "Running session 16 (documentation only)"
claude -p "$(cat "$P16")" --output-format stream-json --verbose \
  --allowedTools Read Grep Glob Edit Write \
  "Bash(git status:*)" "Bash(git diff:*)" "Bash(git log:*)" "Bash(git show:*)" "Bash(git ls-files:*)" "Bash(git check-ignore:*)" \
  "Bash(ls:*)" "Bash(wc:*)" "Bash(du:*)" "Bash(stat:*)" "Bash(grep:*)" "Bash(cat:*)" "Bash(head:*)" "Bash(tail:*)" \
  "Bash(mkdir:*)" "Bash(cp:*)" "Bash(shasum:*)" "Bash(python3:*)" \
  --disallowedTools "Bash(git add:*)" "Bash(git commit:*)" "Bash(git tag:*)" "Bash(git push:*)" "Bash(git restore:*)" "Bash(git checkout:*)" "Bash(git reset:*)" "Bash(rm:*)" \
  > "$T16" 2>&1 || die "session 16 exited with an error (see $T16)"
check_result "$T16" strict
echo "Session 16 OK"

# =====================================================================
# RE-GUARD AFTER SESSION 16
# =====================================================================
say "Re-checking game source, code and preserved logs"
godot_guard
git diff --quiet "$BASE" -- scripts teach/starter teach/solution || die "code changed during session 16"
git diff --cached --quiet || die "session 16 staged something"
[ -f "$MANIFEST" ] || die "session 16 did not write $MANIFEST"
git diff --name-only "$BASE" -- logs/ | diff -q - "$SNAP/changed-logs.txt" >/dev/null || die "set of changed logs differs from the preflight snapshot"
if [ "$NLOGS" -gt 0 ]; then
  shasum -a 256 -c "$SNAP/logs.sha256" >/dev/null || die "session-15 logs changed after the snapshot (originals in $SNAP)"
fi

# =====================================================================
# BUILD COMMIT LIST
# =====================================================================
LIST=$(mktemp)
{ grep -v '^[[:space:]]*#' "$MANIFEST" | sed 's/[[:space:]]*$//' | grep -v '^$' || true; } | sort -u > "$LIST"
grep -q '^logs/' "$LIST" && die "manifest lists logs/ paths; the driver adds those itself"
cat "$SNAP/changed-logs.txt" >> "$LIST"

# session-16 transcript: raw if <= 1 MB, otherwise excerpt + ensure raw is ignored
if [ "$(fsize "$T16")" -le "$MB" ]; then
  echo "$T16" >> "$LIST"
  echo "Session 16 transcript is under 1 MB: committing it raw"
else
  TMPL=$(grep '^# EXCERPT_USAGE:' "$MANIFEST" | head -1 | sed 's/^# EXCERPT_USAGE:[[:space:]]*//;s/[[:space:]]*$//' || true)
  OUT16=$(grep '^# SESSION16_EXCERPT_PATH:' "$MANIFEST" | head -1 | sed 's/^# SESSION16_EXCERPT_PATH:[[:space:]]*//;s/[[:space:]]*$//' || true)
  [ -n "$TMPL" ] || die "manifest has no EXCERPT_USAGE line"
  [[ "$OUT16" =~ ^sessions/a9/[A-Za-z0-9_.-]+$ ]] || die "bad SESSION16_EXCERPT_PATH: $OUT16"
  [ -e "$OUT16" ] && die "$OUT16 already exists"
  read -r -a TOK <<< "$TMPL"
  [ "${TOK[0]:-}" = python3 ] || die "EXCERPT_USAGE must start with python3: $TMPL"
  i=1; PYFLAGS=()
  while [ "$i" -lt "${#TOK[@]}" ] && [[ "${TOK[$i]}" =~ ^-[IBsSEu]+$ ]]; do PYFLAGS+=("${TOK[$i]}"); i=$((i+1)); done
  [ "${TOK[$i]:-}" = scripts/excerpt_session.py ] || die "EXCERPT_USAGE must run scripts/excerpt_session.py: $TMPL"
  i=$((i+1)); ARGS=(); NIN=0; REDIR=""
  while [ "$i" -lt "${#TOK[@]}" ]; do
    t="${TOK[$i]}"
    case "$t" in
      IN)  ARGS+=("$T16"); NIN=$((NIN+1));;
      OUT) ARGS+=("$OUT16");;
      '>') i=$((i+1)); [ "${TOK[$i]:-}" = OUT ] || die "'>' must be followed by OUT"; REDIR=1;;
      *)   [[ "$t" =~ ^[A-Za-z0-9_./=-]+$ ]] || die "unsafe token in EXCERPT_USAGE: $t"; ARGS+=("$t");;
    esac
    i=$((i+1))
  done
  [ "$NIN" -eq 1 ] || die "EXCERPT_USAGE must contain IN exactly once"
  if [ -n "$REDIR" ]; then
    python3 ${PYFLAGS[@]+"${PYFLAGS[@]}"} scripts/excerpt_session.py ${ARGS[@]+"${ARGS[@]}"} > "$OUT16"
  else
    python3 ${PYFLAGS[@]+"${PYFLAGS[@]}"} scripts/excerpt_session.py ${ARGS[@]+"${ARGS[@]}"}
  fi
  [ -s "$OUT16" ] || die "session-16 excerpt missing or empty at $OUT16"
  if ! git check-ignore -q "$T16"; then
    if [ -s .gitignore ] && [ -n "$(tail -c1 .gitignore)" ]; then echo >> .gitignore; fi
    printf '%s\n' "$T16" >> .gitignore
    echo ".gitignore" >> "$LIST"
    echo "Added $T16 to .gitignore"
  fi
  git check-ignore -q "$T16" || die "$T16 is over 1 MB and still not git-ignored"
  echo "$OUT16" >> "$LIST"
  echo "Session 16 transcript excerpted to $OUT16 (raw kept locally, ignored)"
fi
for extra in "$MANIFEST" "$SELF_COPY" "$P16"; do echo "$extra" >> "$LIST"; done
sort -u "$LIST" -o "$LIST"

# =====================================================================
# VALIDATE COMMIT LIST
# =====================================================================
say "Validating commit list"
grep -Fxq "$T14" "$LIST" || die "commit list is missing $T14"
RE='^(\.gitignore|[A-Za-z0-9_.-]+\.md|teach/[A-Za-z0-9_.-]+\.md|prompts/a9/[A-Za-z0-9_.-]+\.(md|sh)|sessions/a9/([A-Za-z0-9_.-]+/)?[A-Za-z0-9_.-]+\.(md|txt|jsonl)|evidence/a9-session15-rerun/[A-Za-z0-9_.-]+\.(log|txt|md)|logs/[A-Za-z0-9_.-]+\.log)$'
SECRETS='sk-ant-[A-Za-z0-9_-]{10,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----|ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{20,}|xox[baprs]-[A-Za-z0-9-]{10,}'
while IFS= read -r p; do
  [[ "$p" =~ $RE ]] || die "not an allowed documentation/evidence path: $p"
  case "$p" in *apply-own-words*|*final_update*|*.godot/*|*__pycache__*|*.DS_Store|*.uid) die "excluded file in commit list: $p";; esac
  case "$p" in logs/*) grep -Fxq "$p" "$SNAP/changed-logs.txt" || die "log not from the session-15 snapshot: $p";; esac
  [ -f "$p" ] || die "listed file does not exist: $p"
  s=$(fsize "$p")
  [ "$s" -le $((25*MB)) ] || die "over 25 MB: $p"
  case "$p" in *.jsonl) [ "$s" -le "$MB" ] || die "raw transcript over 1 MB: $p";; esac
  if grep -EIq "$SECRETS" "$p"; then die "possible credential in $p"; fi
done < "$LIST"
for p in $(git diff --name-only "$BASE"); do
  grep -Fxq "$p" "$LIST" || die "tracked file changed but not in commit list: $p"
done
echo "Will commit $(wc -l < "$LIST" | tr -d ' ') files:"
cat "$LIST"

# =====================================================================
# STAGE AND COMMIT
# =====================================================================
say "Staging and committing"
while IFS= read -r p; do git add -f -- "$p"; done < "$LIST"
STAGED=$(mktemp); git diff --cached --name-only | sort > "$STAGED"
while IFS= read -r p; do grep -Fxq "$p" "$LIST" || die "unexpected staged path: $p"; done < "$STAGED"
git diff --cached --name-only | grep -Eq '^(godot|scripts|teach/starter|teach/solution)/' && die "code path staged"
git diff --cached --stat

git commit -q -F - <<'MSG'
A9: final documentation, approvals, session 14-16 records and rerun logs

- Section A of sessions/a9/15-final-approval.md (submission summary and
  limitations, REPORT learner/progression and 2.5 rationale, four FRICTIONAL
  reflections) approved by Kiran in chat, 2026-12-11
- YouTube description disclosure confirmed saved by Kiran in chat, 2026-12-11
- Session 14 (interrupted) raw transcript; session 15 excerpt and approval
  file; session 16 prompt, driver script and record
- Session 15 rerun logs (tracked logs/ updated in place; index under
  evidence/a9-session15-rerun/)

No code, test, scene, check or media changes; godot/ identical to 18a5abc.
MSG
FINAL_SHA=$(git rev-parse HEAD)
git diff --quiet "$GAME_REV" "$FINAL_SHA" -- godot/ || die "committed godot/ differs from $GAME_REV"
git diff --quiet "$BASE" "$FINAL_SHA" -- scripts teach/starter teach/solution || die "commit touches code"
echo "Committed $FINAL_SHA (godot/ identical to $GAME_REV)"

# =====================================================================
# PUSH (no force) AND TAG (never overwrite)
# =====================================================================
say "Pushing $BRANCH"
git push origin "$BRANCH"
git fetch -q origin
[ "$(git rev-parse '@{u}')" = "$FINAL_SHA" ] || die "origin/$BRANCH is not $FINAL_SHA after push"

say "Creating and pushing tag a9"
git rev-parse -q --verify refs/tags/a9 >/dev/null && die "tag a9 appeared locally"
[ -z "$(git ls-remote --tags origin refs/tags/a9)" ] || die "tag a9 appeared on origin"
git tag -a a9 -m "CSYE 7270 Assignment 9 submission" "$FINAL_SHA"
git push origin refs/tags/a9
[ "$(remote_tag_sha)" = "$FINAL_SHA" ] || die "origin tag a9 does not point to $FINAL_SHA"
echo "Tag a9 -> $FINAL_SHA on origin"

audit_phase "$FINAL_SHA"
