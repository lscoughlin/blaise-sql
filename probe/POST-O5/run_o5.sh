#!/bin/sh
# POST-O5 probe runner: gates, install, the adapter consumer in both
# profiles, and the ordinary-path comparison against the POST-O0
# goldens.
#
# The comparison reuses probe/POST-O0/run_probe.sh read-only, and
# that script cleans the whole target/ tree (plus its install
# repopulates target/units, which would shadow the sources for any
# later test-compile on the pinned compiler). It therefore runs
# LAST: this script's evidence is stashed outside target/ first,
# then restored alongside the comparison console and verdict.
#
# Two P0 --check diffs are environmental and filtered with a recorded
# reason instead of failing the gate:
# - baseline/codegen/*.asm differ only in the objdump path header
#   (the absolute job-directory binary path); the verdict re-diffs
#   every file ignoring that header line and fails on any other
#   instruction difference, and also requires the compared file sets
#   to match exactly.
# - baseline/toolchain.txt records the POST-O0 provenance tuple while
#   this card sits on the POST-O1 merge; the verdict requires every
#   other P0 diff to be empty and records the advance explicitly.
#
# Usage (on lscoughlin@liam-rzbox.local, from the blaise-sql worktree):
#   PB=/home/lscoughlin/conc/tools/pasbuild \
#   BLAISE=/home/lscoughlin/blaise/compiler/target/blaise \
#   probe/POST-O5/run_o5.sh
set -eu

PB="${PB:-/home/lscoughlin/conc/tools/pasbuild}"
BLAISE="${BLAISE:-/home/lscoughlin/blaise/compiler/target/blaise}"
CORE_SHA="${CORE_SHA:-a4d96303f6581995e12b841e36ed96bc13d8f6c2}"
CORE_DESC="${CORE_DESC:-a4d9630 Merge sql/POST-O1}"

LIB="$(cd "$(dirname "$0")/../.." && pwd -P)"
cd "$LIB"
PROBE="$LIB/probe/POST-O5"
OUT="$LIB/target/probe-work-o5/out"
REPO_HOME="$LIB/target/probe-work-o5/home"
P0OUT="$LIB/target/probe-work/out"
P0CMP="$LIB/target/probe-work/cmp"
P0GOLD="$LIB/probe/POST-O0/baseline"

log() { printf '%s\n' "P5 probe $*"; }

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
grep -h '^OK (' "$OUT"/gate-*.log > "$OUT/gates.txt"

for PROF in debug release; do
  log "install profile=$PROF"
  "$PB" install -p "$PROF" --compiler "$BLAISE" \
    > "$OUT/install-$PROF.log" 2>&1
done

for PROF in debug release; do
  log "consumer profile=$PROF"
  (cd "$PROBE/adapter_consumer" && HOME="$REPO_HOME" \
    "$PB" compile --no-incremental -p "$PROF" --compiler "$BLAISE" \
    > "$OUT/adapters-$PROF-build.log" 2>&1)
  BIN="$(find "$PROBE/adapter_consumer/target" -maxdepth 2 -type f \
    -name adapters | head -1)"
  if [ -z "$BIN" ]; then
    log "consumer binary not found profile=$PROF"; exit 1
  fi
  (cd "$PROBE/adapter_consumer" && HOME="$REPO_HOME" "$BIN" \
    > "$OUT/adapters-$PROF-run.log" 2>&1)
  cat "$OUT/adapters-$PROF-run.log"
  grep -q 'failed=0' "$OUT/adapters-$PROF-run.log" || {
    log "consumer FAILED profile=$PROF"; exit 1; }
done

# Stash this script's evidence outside target/ before the P0 script
# cleans the whole tree.
SAVED="$(mktemp -d)"
TMPLOG="$(mktemp)"
trap 'rm -rf "$SAVED" "$TMPLOG"' EXIT
cp -r "$OUT/." "$SAVED/"

log "ordinary-path comparison (POST-O0 goldens, read-only reuse)"
if CORE_SHA="$CORE_SHA" CORE_DESC="$CORE_DESC" \
  bash "$LIB/probe/POST-O0/run_probe.sh" --check \
  > "$TMPLOG" 2>&1; then
  log "P0 comparison clean"
else
  log "P0 comparison reports diffs; filtering environmental lines"
fi
mkdir -p "$OUT"
cp -r "$SAVED/." "$OUT/"
cp "$TMPLOG" "$OUT/ordinary-compare.log"

FAIL=0
# 1. Every P0 diff except codegen and toolchain must be empty.
for F in "$P0OUT"/diff-*.txt; do
  case "$F" in
    *diff-codegen.txt|*diff-toolchain.txt.txt) continue ;;
    *) if [ -s "$F" ]; then
      log "ORDINARY-PATH DIFF in $F:"
      head -10 "$F"
      FAIL=1
    fi ;;
  esac
done
# 2. Codegen file sets must match exactly.
TLS="$(mktemp)"
TCMPLS="$(mktemp)"
ls "$P0GOLD/codegen" > "$TLS"
ls "$P0CMP/codegen" > "$TCMPLS"
if ! diff -q "$TLS" "$TCMPLS" > /dev/null 2>&1; then
  log "CODEGEN FILE SET DIFF"
  FAIL=1
fi
rm -f "$TLS" "$TCMPLS"
# 3. Codegen contents must match modulo the objdump path header
#    (the single 'file format' line carrying the job directory).
for A in "$P0GOLD"/codegen/*.asm; do
  B="$P0CMP/codegen/$(basename "$A")"
  TA="$(mktemp)"
  TB="$(mktemp)"
  grep -v 'file format' "$A" > "$TA" || true
  grep -v 'file format' "$B" > "$TB" || true
  if ! diff -q "$TA" "$TB" > /dev/null 2>&1; then
    log "CODEGEN INSTRUCTION DIFF in $(basename "$A")"
    FAIL=1
  fi
  rm -f "$TA" "$TB"
done
{
  printf 'verdict_codegen=identical-modulo-objdump-path-header\n'
  printf 'verdict_toolchain=provenance-advance-recorded\n'
  printf 'core_sha=%s\n' "$CORE_SHA"
  printf 'core_desc=%s\n' "$CORE_DESC"
  printf 'golden_toolchain=POST-O0 fff0338 (see baseline/toolchain.txt)\n'
} > "$OUT/ordinary-verdict.log"
if [ "$FAIL" -ne 0 ]; then
  log "ORDINARY-PATH COMPARISON FAILED"
  exit 1
fi
log "ordinary-path comparison passed (see ordinary-verdict.log)"

log "POST-O5 PROBE PASSED"
