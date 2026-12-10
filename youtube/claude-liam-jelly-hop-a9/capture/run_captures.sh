#!/usr/bin/env bash
# A9 film capture script (Claude Code, session 05, 2026-12-09), after the A7 film's run_captures.sh.
# Does NOT commit and does not change the repository's game: it records in a disposable `git archive` copy.
#
#   bash youtube/claude-liam-jelly-hop-a9/capture/run_captures.sh validate 1 2 3   # headless, no movie: routes only
#   bash youtube/claude-liam-jelly-hop-a9/capture/run_captures.sh dryrun 1          # windowed 4K, ~5 s, NOT for the film
#   bash youtube/claude-liam-jelly-hop-a9/capture/run_captures.sh take 1 2 3        # windowed 4K film takes
#   (session 06: scenarios 4, 5 and 6 added: L to Level 2, Esc pause mid-telegraph, Level 1 fixed cycle)
#
# 1. Exports HEAD's godot/ with `git archive` into $WORK/run-copy-<sha>/ (a fresh folder; never rm -rf),
#    fingerprints it BEFORE adding anything (source-manifest.txt; build_id = its SHA-256), and stops if the
#    repository's godot/ has uncommitted changes (the capture would not show the committed game).
# 2. Adds two copy-only files: godot/capture/capture_driver.gd (this folder's driver) and, for movie modes,
#    godot/override.cfg (window 3840x2160, so Movie Maker records natively at 4K). Disclosed in CAPTURE.md.
# 3. Imports headless, then runs each scenario. A run passes only if Godot exits 0, the driver printed
#    "CAPTURE OK" (or "DRY RUN STOP" in dryrun mode), the log has no script/shader/load errors and, for movie
#    modes, ffprobe shows 3840x2160 MJPEG at 60 fps.
# 4. Writes the SHA-256 of every AVI and input log to <mode>.sha256 in this folder and copies the input logs and
#    Godot console logs here. AVIs stay in $WORK (outside git: no media in the repository).
set -Eeuo pipefail
trap 'echo; echo "STOPPED: line $LINENO failed: $BASH_COMMAND" >&2; exit 1' ERR
stop() { echo; echo "STOPPED: $*" >&2; exit 1; }

MODE="${1:-}"; shift || true
case "$MODE" in validate|dryrun|take) ;; *) stop "usage: run_captures.sh validate|dryrun|take <scenario...>";; esac
[ "$#" -ge 1 ] || stop "name at least one scenario (1 to 6)"
for s in "$@"; do case "$s" in 1|2|3|4|5|6) ;; *) stop "unknown scenario: $s";; esac; done

HERE="$(cd -- "$(dirname -- "$0")" && pwd)"
REPO="$(cd -- "$HERE/../../.." && pwd)"
WORK="${A9_FILM_WORK:-/Users/kiran/Documents/jellyhop-a9-film-work}"
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
[ -x "$GODOT" ] || stop "Godot not found at $GODOT"
command -v ffprobe >/dev/null || stop "ffprobe not found"
[ -f "$REPO/godot/project.godot" ] || stop "repository not found at $REPO"

REV="$(git -C "$REPO" rev-parse HEAD)"
SHORT="${REV:0:7}"
[ -z "$(git -C "$REPO" status --porcelain --untracked-files=no -- godot/)" ] || stop "godot/ has uncommitted changes to tracked files; commit or review them first (the capture shows HEAD $SHORT)"

STAMP="$(date '+%Y%m%d-%H%M%S')"
RUN="$WORK/run-copy-$SHORT-$STAMP"
OUT="$WORK/$MODE-$STAMP"
mkdir -p "$WORK"
mkdir "$RUN" "$OUT"      # fresh folders; existing ones are never removed
git -C "$REPO" archive --format=tar HEAD godot | tar -x -C "$RUN"

manifest() { ( cd "$1" && find godot -type f ! -path '*/.godot/*' ! -path 'godot/capture/*' ! -name override.cfg | LC_ALL=C sort | while IFS= read -r f; do shasum -a 256 "$f"; done ); }
manifest "$RUN" > "$HERE/source-manifest.txt"
BUILD_ID="$(shasum -a 256 "$HERE/source-manifest.txt" | cut -d' ' -f1)"
echo "run copy: $RUN (git archive of $SHORT)"
echo "build_id: $BUILD_ID ($(wc -l < "$HERE/source-manifest.txt" | tr -d ' ') files in godot/, .godot/ excluded)"

mkdir -p "$RUN/godot/capture"
cp "$HERE/capture_driver.gd" "$RUN/godot/capture/capture_driver.gd"
if [ "$MODE" != validate ]; then
  printf '[display]\n\nwindow/size/window_width_override=3840\nwindow/size/window_height_override=2160\n' > "$RUN/godot/override.cfg"
fi

irc=0
for attempt in 1 2; do   # an earlier README notes a first fresh-cache import can fail; a second completes
  irc=0
  ( cd "$RUN" && "$GODOT" --headless --path godot --import ) > "$OUT/import-$attempt.log" 2>&1 || irc=$?
  echo "import attempt $attempt: exit $irc"
  [ "$irc" -eq 0 ] && break
done
[ "$irc" -eq 0 ] || stop "Godot import exited $irc twice (see $OUT/import-*.log)"

run_one() {
  local s="$1" name log rc=0 limit=7200 extra=()
  name="$MODE-s$s"
  log="$OUT/$name-godot.log"
  echo "-- $name"
  local env_args=(SCENARIO="$s" CAPTURE_LOG="$OUT/$name-inputs.jsonl")
  [ "$MODE" = dryrun ] && env_args+=(CAPTURE_MAX_TICKS=300)
  if [ "$MODE" = validate ]; then
    ( cd "$RUN" && env "${env_args[@]}" "$GODOT" --headless --fixed-fps 60 --path godot \
        --script res://capture/capture_driver.gd ) > "$log" 2>&1 || rc=$?
  else
    ( cd "$RUN" && env "${env_args[@]}" "$GODOT" --path godot --script res://capture/capture_driver.gd \
        --write-movie "$OUT/$name.avi" --fixed-fps 60 --quit-after "$limit" ) > "$log" 2>&1 || rc=$?
  fi
  grep -E "^(CAPTURE|DRY RUN|PASS|FAIL)|Movie Maker|Compatibility|OpenGL" "$log" || true
  [ "$rc" -eq 0 ] || stop "$name: Godot exited $rc (see $log)"
  if [ "$MODE" = dryrun ]; then
    grep -q "^DRY RUN STOP" "$log" || stop "$name: driver did not report DRY RUN STOP"
  else
    grep -q "^CAPTURE OK" "$log" || stop "$name: driver did not report CAPTURE OK"
  fi
  ! grep -qE "SCRIPT ERROR|SHADER ERROR|Failed loading|Cannot open file" "$log" || stop "$name: engine log has errors (see $log)"
  if [ "$MODE" != validate ]; then
    local v
    v="$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name,width,height,r_frame_rate -of csv=p=0 "$OUT/$name.avi")"
    echo "video: $v"
    [ "$v" = "mjpeg,3840,2160,60/1" ] || stop "$name: unexpected video stream: $v"
    echo "frames: $(ffprobe -v error -count_packets -select_streams v:0 -show_entries stream=nb_read_packets -of csv=p=0 "$OUT/$name.avi")"
  fi
  cp "$OUT/$name-inputs.jsonl" "$log" "$HERE/"
}
for s in "$@"; do run_one "$s"; done

( cd "$OUT" && shasum -a 256 $(ls | grep -E '\.(avi|jsonl)$' | LC_ALL=C sort) ) > "$HERE/$MODE.sha256"
{
  echo "mode: $MODE  scenarios: $*"
  echo "rev: $REV (git archive, run copy)"
  echo "build_id: $BUILD_ID"
  echo "godot: $("$GODOT" --version)"
  echo "recorded: $(date '+%Y-%m-%d %H:%M %Z')"
  echo "run_copy: $RUN"
  echo "outputs: $OUT"
} > "$HERE/$MODE-run.txt"
cat "$HERE/$MODE.sha256" "$HERE/$MODE-run.txt"
echo "CAPTURES OK ($MODE)"
