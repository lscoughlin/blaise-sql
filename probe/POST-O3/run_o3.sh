#!/bin/sh
# POST-O3 probe runner: gates, install, and the external
# observed-pool consumer in both profiles.
#
# Usage (on lscoughlin@liam-rzbox.local, from the blaise-sql worktree):
#   PB=/home/lscoughlin/conc/tools/pasbuild \
#   BLAISE=/home/lscoughlin/blaise/compiler/target/blaise \
#   probe/POST-O3/run_o3.sh
set -eu

PB="${PB:-/home/lscoughlin/conc/tools/pasbuild}"
BLAISE="${BLAISE:-/home/lscoughlin/blaise/compiler/target/blaise}"

LIB="$(cd "$(dirname "$0")/../.." && pwd -P)"
cd "$LIB"
PROBE="$LIB/probe/POST-O3"
OUT="$LIB/target/probe-work-o3/out"
REPO_HOME="$LIB/target/probe-work-o3/home"

log() { printf '%s\n' "P3 probe $*"; }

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

for PROF in debug release; do
  log "consumer profile=$PROF"
  (cd "$PROBE/observed_pool_consumer" && HOME="$REPO_HOME" \
    "$PB" compile --no-incremental -p "$PROF" --compiler "$BLAISE" \
    > "$OUT/observed-$PROF-build.log" 2>&1)
  BIN="$(find "$PROBE/observed_pool_consumer/target" -maxdepth 2 -type f \
    -name poolobserved | head -1)"
  (cd "$PROBE/observed_pool_consumer" && HOME="$REPO_HOME" "$BIN" \
    > "$OUT/observed-$PROF-run.log" 2>&1)
  cat "$OUT/observed-$PROF-run.log"
  grep -q 'failed=0' "$OUT/observed-$PROF-run.log" || {
    log "consumer FAILED profile=$PROF"; exit 1; }
done

log "all green"
