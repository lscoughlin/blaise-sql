#!/bin/sh
# POST-O0 toolchain reproducer: overload-group override through the
# cached interface.
#
# Usage: repro_cached_overload.sh <blaise-bin> <installed-units-dir> <scratch-dir>
#
# Asserts the pinned-compiler behavior recorded in SEAMS.adoc:
#  1. declaring `overload; override` against the CACHED interface
#     fails with "no matching virtual base method found" (negative);
#  2. declaring non-overloaded overrides against the same cached
#     interface compiles (positive control).
set -eu

BLAISE="$1"
UNITS="$2"
SCRATCH="$3"
mkdir -p "$SCRATCH"

cat > "$SCRATCH/reprooverload.pas" <<'EOF'
unit ReproOverload;

interface

uses
  Sql.Client, Sql.Types;

type
  TReproOverload = class(TSqlCommands)
  public
    function CreateCommandSet: TSqlCommandSet; overload; override;
  end;

implementation

function TReproOverload.CreateCommandSet: TSqlCommandSet;
begin
  Result := nil;
end;

end.
EOF

cat > "$SCRATCH/reproplain.pas" <<'EOF'
unit ReproPlain;

interface

uses
  Sql.Client, Sql.Types;

type
  TReproPlain = class(TSqlCommands)
  public
    function Prepare(const ASql: string): TSqlStatement; override;
  end;

implementation

function TReproPlain.Prepare(const ASql: string): TSqlStatement;
begin
  Result := nil;
end;

end.
EOF

cat > "$SCRATCH/repro.pas" <<'EOF'
program Repro;

uses
  ReproOverload;

begin
  WriteLn(1);
end.
EOF

cat > "$SCRATCH/repro_ok.pas" <<'EOF'
program ReproOk;

uses
  ReproPlain;

begin
  WriteLn(1);
end.
EOF

echo "P0 repro: overload override via cached interface (expect failure)"
if "$BLAISE" --source "$SCRATCH/repro.pas" --unit-path "$SCRATCH" \
    --output "$SCRATCH/repro" --unit-cache "$SCRATCH/units-neg" \
    --unit-path "$UNITS" > "$SCRATCH/neg.log" 2>&1; then
  echo "P0 repro UNEXPECTED: overload override compiled"
  exit 1
fi
grep -q 'no matching virtual base method found' "$SCRATCH/neg.log" || {
  echo "P0 repro UNEXPECTED diagnostics:"; cat "$SCRATCH/neg.log"; exit 1; }
echo "P0 repro: negative case holds (override rejected as recorded)"

echo "P0 repro: plain override via cached interface (expect success)"
"$BLAISE" --source "$SCRATCH/repro_ok.pas" --unit-path "$SCRATCH" \
  --output "$SCRATCH/repro_ok" --unit-cache "$SCRATCH/units-pos" \
  --unit-path "$UNITS" > "$SCRATCH/pos.log" 2>&1
echo "P0 repro: positive control compiled"
echo "P0 repro done failed=0"
