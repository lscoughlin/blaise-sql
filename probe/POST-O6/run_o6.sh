#!/bin/sh
# POST-O6 live gate: install the driver against the installed O6 core,
# then build and run the ordinary-vs-observed equivalence consumer on
# live PostgreSQL in both profiles.
#
# Database: a preset live server via BLAISE_PGSQL_HOST/PORT/USER/
# PASSWORD/DB plus BLAISE_PGSQL_LIVE=1, or a throwaway docker
# postgres:18 container (O6_DOCKER=1, host port O6_PORT, default
# 55438). The container is removed on exit unless KEEP_WORK=1.
#
# Usage (on lscoughlin@liam-rzbox.local, from the blaise-sql worktree):
#   PGSQL_SRC=~/sql-jobs/POST-O6/blaise-sql-pgsql \
#   PB=/home/lscoughlin/conc/tools/pasbuild \
#   BLAISE=/home/lscoughlin/blaise/compiler/target/blaise \
#   O6_DOCKER=1 O6_PORT=55438 bash probe/POST-O6/run_o6.sh
set -eu

PB="${PB:-/home/lscoughlin/conc/tools/pasbuild}"
BLAISE="${BLAISE:-/home/lscoughlin/blaise/compiler/target/blaise}"

LIB="$(cd "$(dirname "$0")/../.." && pwd -P)"
cd "$LIB"
PROBE="$LIB/probe/POST-O6"
CONSUMER="$PROBE/live_observed_consumer"
PGSQL_SRC="${PGSQL_SRC:-$(dirname "$LIB")/blaise-sql-pgsql}"
OUT="$LIB/target/probe-work-o6/out"
RUNSTAMP="$(date +%Y%m%d-%H%M%S)"
RUNLOG="$OUT/run-$RUNSTAMP.log"
CONTAINER_NAME="o6livepg-$RUNSTAMP"
STARTED_CONTAINER=0

log() { printf '%s\n' "O6 live $*" | tee -a "$RUNLOG"; }
fail() { printf 'O6 live FAIL: %s\n' "$*" | tee -a "$RUNLOG"; exit 1; }

mkdir -p "$OUT"
export HOME="${O6_HOME:-$LIB/target/probe-work-o6/home}"
mkdir -p "$HOME"

cleanup() {
  code=$?
  if [ "$STARTED_CONTAINER" = 1 ]; then
    if [ "${KEEP_WORK:-0}" = 1 ]; then
      echo "O6 live KEEP_WORK=1: container retained: $CONTAINER_NAME" | tee -a "$RUNLOG"
    else
      docker rm -f "$CONTAINER_NAME" >/dev/null 2>&1 || true
    fi
  fi
  exit "$code"
}
trap cleanup EXIT INT TERM

[ -d "$PGSQL_SRC" ] || fail "driver checkout not found: $PGSQL_SRC"
[ -n "${BLAISE_PGSQL_LIVE:-}" ] || [ "${O6_DOCKER:-0}" = 1 ] \
  || fail "preset BLAISE_PGSQL_LIVE=1 or O6_DOCKER=1 required"

log "install driver profile=debug"
(cd "$PGSQL_SRC" && "$PB" install -p debug --compiler "$BLAISE" \
  > "$OUT/driver-install-debug.log" 2>&1) || fail "driver install debug"
log "install driver profile=release"
(cd "$PGSQL_SRC" && "$PB" install -p release --compiler "$BLAISE" \
  > "$OUT/driver-install-release.log" 2>&1) || fail "driver install release"

if [ -n "${BLAISE_PGSQL_LIVE:-}" ]; then
  log "mode      : preset live server"
  [ -n "${BLAISE_PGSQL_HOST:-}" ] || fail "BLAISE_PGSQL_HOST not set"
  [ -n "${BLAISE_PGSQL_PORT:-}" ] || fail "BLAISE_PGSQL_PORT not set"
  [ -n "${BLAISE_PGSQL_USER:-}" ] || fail "BLAISE_PGSQL_USER not set"
  [ -n "${BLAISE_PGSQL_PASSWORD:-}" ] || fail "BLAISE_PGSQL_PASSWORD not set"
  [ -n "${BLAISE_PGSQL_DB:-}" ] || fail "BLAISE_PGSQL_DB not set"
else
  command -v docker >/dev/null 2>&1 || fail "docker not on PATH"
  O6_PORT="${O6_PORT:-55438}"
  TEST_PW="$(openssl rand -hex 16 2>/dev/null || date +%s%N)"
  log "mode      : docker postgres:18 ($CONTAINER_NAME, port $O6_PORT)"
  docker run -d --name "$CONTAINER_NAME" \
    -e POSTGRES_PASSWORD="$TEST_PW" \
    -p "127.0.0.1:$O6_PORT:5432" \
    postgres:18 >/dev/null || fail "docker run postgres:18 failed"
  STARTED_CONTAINER=1
  READY=""
  for _ in $(seq 1 60); do
    if docker exec -e PGPASSWORD="$TEST_PW" "$CONTAINER_NAME" \
      pg_isready -h 127.0.0.1 -U postgres >/dev/null 2>&1; then
      READY=1
      break
    fi
    sleep 1
  done
  [ -n "$READY" ] || fail "postgres container never became ready"
  export BLAISE_PGSQL_HOST="127.0.0.1"
  export BLAISE_PGSQL_PORT="$O6_PORT"
  export BLAISE_PGSQL_USER="postgres"
  export BLAISE_PGSQL_PASSWORD="$TEST_PW"
  export BLAISE_PGSQL_DB="postgres"
  export BLAISE_PGSQL_LIVE=1
fi

for PROF in debug release; do
  log "consumer profile=$PROF"
  (cd "$CONSUMER" && "$PB" compile --no-incremental -p "$PROF" \
    --compiler "$BLAISE" > "$OUT/o6live-$PROF-build.log" 2>&1) \
    || fail "consumer build $PROF"
  BIN="$(find "$CONSUMER/target" -maxdepth 2 -type f \
    -name o6live | head -1)"
  [ -n "$BIN" ] || fail "consumer binary not found $PROF"
  (cd "$CONSUMER" && "$BIN" > "$OUT/o6live-$PROF-run.log" 2>&1) \
    || fail "consumer run $PROF"
  cat "$OUT/o6live-$PROF-run.log" | tee -a "$RUNLOG"
  grep -q 'failed=0' "$OUT/o6live-$PROF-run.log" \
    || fail "consumer $PROF"
done

log "POST-O6 LIVE PROBE PASSED"
