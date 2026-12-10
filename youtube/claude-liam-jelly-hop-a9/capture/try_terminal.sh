#!/usr/bin/env bash
# A9 film, Try segment: terminal capture tooling (Claude Code, session 05, 2026-12-09). Does NOT commit, and never
# edits teach/starter: it works in a fresh copy outside the repository.
#
#   bash youtube/claude-liam-jelly-hop-a9/capture/try_terminal.sh
#
# In $WORK/try-<stamp>/ it:
#   1. copies teach/starter (no .godot cache) and links scripts/run-test.sh to the repository's unchanged wrapper,
#      so the commands on screen are the exact ones a learner types from the repository root;
#   2. records the terminal with macOS `script -r` (replay: `script -p <file>`), plus a plain-text transcript:
#        a. imports the starter;
#        b. runs Exercise 1's check on the untouched stub: it must FAIL on an assertion (exit 1), with no
#           script/shader/load error, and print its teaching messages;
#        c. shows the fix as a diff (the solution's ex1_your_code.gd) and applies it to the copy;
#        d. reruns the check: it must PASS (exit 0).
#   3. writes SHA-256 of the recording and transcript to try.sha256 in this folder.
# This is a SCRIPTED terminal run, not a learner tryout.
set -Eeuo pipefail
trap 'echo; echo "STOPPED: line $LINENO failed: $BASH_COMMAND" >&2; exit 1' ERR
stop() { echo; echo "STOPPED: $*" >&2; exit 1; }

HERE="$(cd -- "$(dirname -- "$0")" && pwd)"
REPO="$(cd -- "$HERE/../../.." && pwd)"
WORK="${A9_FILM_WORK:-/Users/kiran/Documents/jellyhop-a9-film-work}"

if [ "${1:-}" = "--steps" ]; then
  # Runs inside `script`, with the working directory set to the copy's root.
  W="$2"
  cd "$W"
  check_log="logs/starter_check_detection_60fps.log"
  echo "\$ godot --headless --path teach/starter --import"
  godot --headless --path teach/starter --import > logs/import.txt 2>&1 || stop "import failed"
  echo "(import done)"
  echo
  echo "\$ GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_detection.gd 60"
  rc=0; GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_detection.gd 60 | grep -E '^(PASS|FAIL|  MESSAGE|CHECK|RESULT)' || rc=$?
  echo "(exit $rc)"
  [ "$rc" -eq 1 ] || stop "the starter check should exit 1, got $rc"
  ! grep -qE "SCRIPT ERROR|SHADER ERROR|Failed loading resource" "$check_log" || stop "the starter failure is not an assertion failure"
  echo
  echo "\$ diff -u <stub> <fixed>    # the fix"
  diff -u --label "teach/starter/ex1_detect/ex1_your_code.gd (stub)" --label "teach/starter/ex1_detect/ex1_your_code.gd (fixed)" \
    teach/starter/ex1_detect/ex1_your_code.gd "$REPO/teach/solution/ex1_detect/ex1_your_code.gd" || true
  cp "$REPO/teach/solution/ex1_detect/ex1_your_code.gd" teach/starter/ex1_detect/ex1_your_code.gd
  echo
  echo "\$ GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_detection.gd 60"
  rc=0; GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_detection.gd 60 | grep -E '^(PASS|FAIL|  MESSAGE|CHECK|RESULT)' || rc=$?
  [ "$rc" -eq 0 ] || stop "the fixed check should pass (exit 0), got $rc"
  echo "(exit 0)"
  exit 0
fi

command -v godot >/dev/null || stop "godot not on PATH"
STAMP="$(date '+%Y%m%d-%H%M%S')"
W="$WORK/try-$STAMP"
mkdir -p "$WORK"
mkdir "$W" "$W/teach" "$W/scripts" "$W/logs"      # a fresh folder; existing ones are never removed
rsync -a --exclude '.godot/' "$REPO/teach/starter/" "$W/teach/starter/"
ln -s "$REPO/scripts/run-test.sh" "$W/scripts/run-test.sh"
cmp "$REPO/teach/starter/ex1_detect/ex1_your_code.gd" "$W/teach/starter/ex1_detect/ex1_your_code.gd" || stop "copy differs"

if [ -t 0 ] && [ -t 1 ]; then
  # A real terminal: a timed recording for the film (replay with `script -p`).
  script -q -r "$W/try.typescript" bash "$HERE/try_terminal.sh" --steps "$W" | tee "$W/try-transcript.txt"
  files=(try.typescript try-transcript.txt)
  echo "replay: script -p \"$W/try.typescript\""
else
  # No TTY (e.g. an agent's shell): `script` can't record, so run the same steps and keep the plain transcript.
  echo "note: no terminal (TTY), so no timed recording; plain transcript only. Run this in Terminal for the film."
  bash "$HERE/try_terminal.sh" --steps "$W" | tee "$W/try-transcript.txt"
  files=(try-transcript.txt)
fi
grep -q "^(exit 0)" "$W/try-transcript.txt" || stop "the recorded run did not finish with a passing check"
( cd "$W" && shasum -a 256 "${files[@]}" ) > "$HERE/try.sha256"
cp "$W/try-transcript.txt" "$HERE/try-transcript.txt"
cat "$HERE/try.sha256"
echo "TRY CAPTURE OK ($W)"
