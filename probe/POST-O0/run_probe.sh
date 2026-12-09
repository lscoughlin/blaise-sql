#!/bin/sh
# POST-O0 baseline probe: pin the toolchain, rerun the ordinary gates,
# build plain-only + mixed consumers against installed units, and
# compare ordinary layouts, code generation and linked contents with
# the baseline goldens.
#
# Usage (on lscoughlin@liam-rzbox.local, from the blaise-sql worktree):
#   PB=/home/lscoughlin/conc/tools/pasbuild \
#   BLAISE=/home/lscoughlin/blaise/compiler/target/blaise \
#   probe/POST-O0/run_probe.sh [--record|--check]
#
# --record regenerates probe/POST-O0/baseline/ from the current tree.
# --check (default) regenerates into a scratch dir and diffs against
# the goldens; any difference exits 1.
set -eu

PB="${PB:-/home/lscoughlin/conc/tools/pasbuild}"
BLAISE="${BLAISE:-/home/lscoughlin/blaise/compiler/target/blaise}"
MODE="${1:---check}"

LIB="$(cd "$(dirname "$0")/../.." && pwd -P)"
cd "$LIB"
# The remote job dir is a plain rsync copy (no .git); the caller passes
# the authoritative SHAs recorded from the source worktree.
CORE_SHA="${CORE_SHA:-$(git -C "$LIB" rev-parse HEAD 2>/dev/null || echo unknown)}"
CORE_DESC="${CORE_DESC:-$(git -C "$LIB" log -1 --format='%h %s' 2>/dev/null || echo "$CORE_SHA")}"
DRIVER_DESC="${DRIVER_DESC:-unknown}"
PROBE="$LIB/probe/POST-O0"
GOLD="$PROBE/baseline"
WORK="$LIB/target/probe-work"
OUT="$WORK/out"
REPO_HOME="$WORK/home"

log() { printf '%s\n' "P0 probe $*"; }

# Gate routines whose normalized disassembly must match the baseline:
# connect, pool acquire/return, exec, query, prepared exec, batch,
# transaction and fetch paths.
ROUTINE_PATS='Sql_Client_SqlConnect Sql_Client_TSqlDirectConnection_Exec Sql_Client_TSqlDirectConnection_Query Sql_Client_TSqlDirectConnection_WrapCursor Sql_Client_TSqlDirectConnection_Close Sql_Client_TSqlDirectStatement_Exec Sql_Client_TSqlDirectBatch_Exec Sql_Client_TSqlDirectTransaction_Commit Sql_Client_TSqlDirectTransaction_Rollback Sql_Core_TSqlSessionPort_ExecCommand Sql_Core_TSqlSessionPort_OpenCursor Sql_Pool_TSqlPool_Acquire Sql_Pool_TSqlPool_Exec Sql_Pool_TSqlPool_Query Sql_Pool_TSqlPooledConnection_Close Sql_RowSets_TSqlCursorRowEnumerator_MoveNext Sql_Sets_NewCommandSet'

norm_disasm() {
  # Normalize objdump -d output: strip load addresses and branch
  # targets so position-independent rebuilds compare equal.
  sed -E -e 's/^[[:space:]]*[0-9a-f]+://' \
         -e 's/# [0-9a-f]+/# ADDR/' \
         -e 's/\b[0-9a-f]{6,}\b/ADDR/g'
}

collect_layouts() {
  # $1 = consumer output file, $2 = dest
  grep '^P0 .*layout ' "$1" | sort > "$2"
}

collect_codegen() {
  # $1 = binary, $2 = dest dir
  BIN="$1"; DEST="$2"
  mkdir -p "$DEST"
  : > "$DEST/_routines.txt"
  for PAT in $ROUTINE_PATS; do
    SYMS="$(nm "$BIN" 2>/dev/null | awk '$2 == "T" || $2 == "t" {print $3}' | grep "^${PAT}" || true)"
    if [ -z "$SYMS" ]; then
      log "MISSING routine for pattern $PAT in $BIN"
      exit 1
    fi
    for S in $SYMS; do
      printf '%s\n' "$S" >> "$DEST/_routines.txt"
      objdump -d --disassemble="$S" "$BIN" 2>/dev/null | norm_disasm > "$DEST/${S}.asm"
    done
  done
  sort -u "$DEST/_routines.txt" -o "$DEST/_routines.txt"
}

collect_symbols() {
  # $1 = binary, $2 = dest file
  nm --defined-only "$1" | sort -k3 > "$2"
}

run_gates() {
  for PROF in debug release; do
    log "gate profile=$PROF"
    "$PB" test --no-incremental -p "$PROF" --compiler "$BLAISE" \
      > "$OUT/gate-$PROF.log" 2>&1
    tail -3 "$OUT/gate-$PROF.log"
    grep -q '^OK (' "$OUT/gate-$PROF.log" || {
      log "gate FAILED profile=$PROF (see $OUT/gate-$PROF.log)"; exit 1; }
  done
  grep -h '^OK (' "$OUT"/gate-*.log > "$OUT/gates.txt"
}

install_lib() {
  for PROF in debug release; do
    log "install profile=$PROF"
    "$PB" install -p "$PROF" --compiler "$BLAISE" \
      > "$OUT/install-$PROF.log" 2>&1
  done
}

run_consumers() {
  # $1 = profile
  for C in plain mixed; do
    log "consumer=$C profile=$1"
    D="$PROBE/${C}_consumer"
    (cd "$D" && HOME="$REPO_HOME" "$PB" compile --no-incremental \
      -p "$1" --compiler "$BLAISE" > "$OUT/$C-$1-build.log" 2>&1)
    BIN="$(find "$D/target" -maxdepth 1 -type f -name "$C" | head -1)"
    if [ -z "$BIN" ]; then
      BIN="$(find "$D/target" -maxdepth 2 -type f -name "$C" | head -1)"
    fi
    if [ -z "$BIN" ]; then
      log "consumer binary not found: $C profile=$1"; exit 1
    fi
    log "consumer binary: $BIN"
    (cd "$D" && HOME="$REPO_HOME" "$BIN" > "$OUT/$C-$1-run.log" 2>&1)
    tail -2 "$OUT/$C-$1-run.log"
    grep -q 'failed=0' "$OUT/$C-$1-run.log" || {
      log "consumer FAILED: $C profile=$1"; exit 1; }
    cp "$BIN" "$OUT/$C-$1.bin"
  done
}

record_toolchain() {
  # $1 = dest file
  {
    printf 'core_sha=%s\n' "$CORE_SHA"
    printf 'core_desc=%s\n' "$CORE_DESC"
    printf 'driver_desc=%s\n' "$DRIVER_DESC"
    printf 'pasbuild=%s\n' "$("$PB" --version 2>&1 | head -2 | tr '\n' ' ')"
    printf 'blaise=%s\n' "$("$BLAISE" --version 2>&1 | head -2 | tr '\n' ' ')"
  } > "$1"
}

run_source_proof() {
  # The deriving half of the sharing shape, built from source
  # alongside the ordinary units (the shape POST-O1 uses inside the
  # library build). Direct compiler invocation with the pinned
  # binary; unit paths stay inside this job dir.
  log "source proof (in-source inheritance build)"
  SP="$PROBE/source_proof"
  "$BLAISE" --source "$SP/spproof.pas" --unit-path "$SP" \
    --unit-path "$LIB/src/main/pascal" --output "$OUT/spproof" \
    --unit-cache "$WORK/spunits" > "$OUT/spproof-build.log" 2>&1
  "$OUT/spproof" > "$OUT/spproof-run.log" 2>&1
  cat "$OUT/spproof-run.log"
  grep -q 'failed=0' "$OUT/spproof-run.log" || {
    log "source proof FAILED"; exit 1; }
}

run_toolchain_repro() {
  # Negative/positive pair for the cached-interface overload finding.
  # Uses the just-installed package's cached units only (no sources).
  log "toolchain reproducer (cached-interface overload)"
  UNITS="$(find "$REPO_HOME/.pasbuild/repository/blaise-sql" \
    -type d -name units | head -1)"
  if [ -z "$UNITS" ]; then
    log "installed units not found"; exit 1
  fi
  bash "$PROBE/source_proof/repro_cached_overload.sh" \
    "$BLAISE" "$UNITS" "$WORK/repro" 2>&1 | tee "$OUT/repro.log"
  grep -q 'P0 repro done failed=0' "$OUT/repro.log" || {
    log "toolchain reproducer FAILED"; exit 1; }
}

# Clean first: stale .o files in target/units shadow the sources in
# the test-compile unit path and carry cached interfaces without
# overload-group override linkage (see SEAMS.adoc). A clean tree is
# the only green start; run from the library worktree root.
log "clean step (removes stale cached units)"
"$PB" clean > /dev/null 2>&1 || true
mkdir -p "$OUT"
export HOME="$REPO_HOME"
mkdir -p "$REPO_HOME"

log "toolchain: PB=$PB BLAISE=$BLAISE mode=$MODE"
record_toolchain "$OUT/toolchain.txt"
run_gates
install_lib
run_consumers debug
run_consumers release
run_source_proof
run_toolchain_repro

# Baseline comparison inputs, rebuilt from this tree.
CMP="$WORK/cmp"
rm -rf "$CMP"
mkdir -p "$CMP/codegen"
collect_layouts "$OUT/plain-release-run.log" "$CMP/layouts.txt"
collect_layouts "$OUT/plain-debug-run.log" "$CMP/layouts-debug.txt"
for L in "$CMP/layouts.txt" "$CMP/layouts-debug.txt"; do
  if [ ! -s "$L" ]; then
    log "no layout lines captured in $L"; exit 1
  fi
done
collect_codegen "$OUT/plain-release.bin" "$CMP/codegen"
if [ "$(wc -l < "$CMP/codegen/_routines.txt")" -lt 17 ]; then
  log "codegen routine coverage incomplete"; exit 1
fi
collect_symbols "$OUT/plain-release.bin" "$CMP/symbols.txt"
# Observability-specific patterns only: the fibre runtime's own
# ObserveCancel API (async_fibers_ObserveCancel) is unrelated.
OBSERVER_PATS='observability|tsqlobserv|sqlobserv'
OBSERVER_HITS="$(grep -Eci "$OBSERVER_PATS" "$CMP/symbols.txt" || true)"
printf 'observer_symbol_hits=%s\n' "$OBSERVER_HITS" > "$CMP/observer.txt"
printf 'observer_patterns=%s\n' "$OBSERVER_PATS" >> "$CMP/observer.txt"
if [ "$OBSERVER_HITS" -ne 0 ]; then
  log "plain-only image links observer symbols:"
  grep -Ei "$OBSERVER_PATS" "$CMP/symbols.txt" | head
  exit 1
fi
log "plain-only image: zero observability symbols"

if [ "$MODE" = "--record" ]; then
  rm -rf "$GOLD"
  mkdir -p "$GOLD/codegen"
  cp "$OUT/toolchain.txt" "$OUT/gates.txt" "$CMP/layouts.txt" \
    "$CMP/layouts-debug.txt" "$CMP/symbols.txt" "$CMP/observer.txt" \
    "$GOLD/"
  cp "$CMP/codegen/"*.asm "$CMP/codegen/_routines.txt" "$GOLD/codegen/"
  cp "$OUT/plain-release-run.log" "$OUT/plain-debug-run.log" \
    "$OUT/mixed-release-run.log" "$OUT/mixed-debug-run.log" \
    "$OUT/spproof-run.log" "$OUT/repro.log" "$GOLD/"
  log "recorded goldens in $GOLD"
  exit 0
fi

# --check: diff rebuilt inputs against goldens.
FAIL=0
for F in toolchain.txt gates.txt layouts.txt layouts-debug.txt \
    symbols.txt observer.txt plain-release-run.log \
    plain-debug-run.log mixed-release-run.log mixed-debug-run.log spproof-run.log repro.log; do
  SRC="$CMP/$F"
  case "$F" in
    *-run.log|repro.log) SRC="$OUT/$F" ;;
    toolchain.txt|gates.txt) SRC="$OUT/$F" ;;
  esac
  if [ ! -f "$GOLD/$F" ]; then
    log "golden missing: $F"; FAIL=1; continue
  fi
  if ! diff -u "$GOLD/$F" "$SRC" > "$OUT/diff-$F.txt" 2>&1; then
    log "DIFF in $F:"; head -20 "$OUT/diff-$F.txt"; FAIL=1
  fi
done
if ! diff -rq "$GOLD/codegen" "$CMP/codegen" > "$OUT/diff-codegen.txt" 2>&1; then
  log "DIFF in codegen:"; head -20 "$OUT/diff-codegen.txt"; FAIL=1
fi
if [ "$FAIL" -ne 0 ]; then
  log "BASELINE CHECK FAILED"; exit 1
fi
log "BASELINE CHECK PASSED: ordinary layouts, codegen and linked contents match"
