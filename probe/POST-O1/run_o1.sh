#!/bin/sh
# POST-O1 probe runner: gates, install, and the external
# derived-observer consumer in both profiles.
#
# Usage (on lscoughlin@liam-rzbox.local, from the blaise-sql worktree):
#   PB=/home/lscoughlin/conc/tools/pasbuild \
#   BLAISE=/home/lscoughlin/blaise/compiler/target/blaise \
#   probe/POST-O1/run_o1.sh
set -eu

PB="${PB:-/home/lscoughlin/conc/tools/pasbuild}"
BLAISE="${BLAISE:-/home/lscoughlin/blaise/compiler/target/blaise}"

LIB="$(cd "$(dirname "$0")/../.." && pwd -P)"
cd "$LIB"
PROBE="$LIB/probe/POST-O1"
OUT="$LIB/target/probe-work-o1/out"
REPO_HOME="$LIB/target/probe-work-o1/home"

log() { printf '%s\n' "P1 probe $*"; }

log "clean step (removes stale cached units)"
"$PB" clean > /dev/null 2>&1 || true
mkdir -p "$OUT"
export HOME="$REPO_HOME"
mkdir -p "$REPO_HOME"

for PROF in debug release; do
  log "gate profile=$PROF"
  "$PB" test --no-incremental -p "$PROF" --compiler "$BLAISE" \
    > "$OUT/gate-$PROF.log" 2>&1
  tail -3 "$OUT/gate-$PROF.log"
  grep -q '^OK (' "$OUT/gate-$PROF.log" || {
    log "gate FAILED profile=$PROF (see $OUT/gate-$PROF.log)"; exit 1; }
done

for PROF in debug release; do
  log "install profile=$PROF"
  "$PB" install -p "$PROF" --compiler "$BLAISE" \
    > "$OUT/install-$PROF.log" 2>&1
done

log "consumer profile=debug"
(cd "$PROBE/observed_consumer" && HOME="$REPO_HOME" \
  "$PB" compile --no-incremental -p debug --compiler "$BLAISE" \
  > "$OUT/observed-debug-build.log" 2>&1)
BIN="$(find "$PROBE/observed_consumer/target" -maxdepth 2 -type f \
  -name observed | head -1)"
(cd "$PROBE/observed_consumer" && HOME="$REPO_HOME" "$BIN" \
  > "$OUT/observed-debug-run.log" 2>&1)
cat "$OUT/observed-debug-run.log"
grep -q 'failed=0' "$OUT/observed-debug-run.log" || {
  log "consumer FAILED debug"; exit 1; }

log "consumer profile=release"
(cd "$PROBE/observed_consumer" && HOME="$REPO_HOME" \
  "$PB" compile --no-incremental -p release --compiler "$BLAISE" \
  > "$OUT/observed-release-build.log" 2>&1)
BIN="$(find "$PROBE/observed_consumer/target" -maxdepth 2 -type f \
  -name observed | head -1)"
(cd "$PROBE/observed_consumer" && HOME="$REPO_HOME" "$BIN" \
  > "$OUT/observed-release-run.log" 2>&1)
cat "$OUT/observed-release-run.log"
grep -q 'failed=0' "$OUT/observed-release-run.log" || {
  log "consumer FAILED release"; exit 1; }

log "POST-O1 PROBE PASSED"
