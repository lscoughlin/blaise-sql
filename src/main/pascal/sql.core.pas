{
  blaise-sql — internal ownership and execution seam (card K0).

  Unit Sql.Core is implementation-only: public wrappers live in Sql.Client
  and Sql.Pool, which use this unit behind their interfaces so no interface
  uses cycle can form (this unit never uses Client or Pool). Application
  code must not depend on it directly; driver authors receive the lease
  guard through their capability factory.

  Frozen here: checkout-generation guard, owner identity, immutable bound
  argument snapshots and the guarded execution port every owner path
  (direct connection, transaction, pool checkout, command set) funnels
  through. Pool, transaction and command-set wiring belongs to cards
  X1, T1, P1, C1 and C2.
}

unit Sql.Core;

interface

uses
  Sql.Driver, Sql.Types, SysUtils;

type
  { Core-owned lease guard. One guard is minted per checkout generation;
    every capability handle retains it and checks it on every call, so a
    retained handle can never operate on a later borrow of the same
    physical session. Revocation is terminal. }
  TSqlLeaseGuard = class
  private
    FGeneration: Int64;
    FOwnerId: Int64;
    FRevoked: Boolean;
  public
    constructor Create(AGeneration, AOwnerId: Int64);
    property Generation: Int64 read FGeneration;
    property OwnerId: Int64 read FOwnerId;
    function IsCurrent(AGeneration, AOwnerId: Int64): Boolean;
    procedure Check;
    procedure Revoke;
  end;

  { Owner identity. Each pool, connection and transaction mints one owner;
    every prepared statement and command set retains its originating owner,
    and cross-owner additions are rejected by identity comparison. }
  TSqlOwner = class
  private
    FId: Int64;
  public
    constructor Create(AId: Int64);
    property Id: Int64 read FId;
    function IsSame(AOther: TSqlOwner): Boolean;
  end;

  { Immutable snapshot of one logical command: the caller's SQL, the
    named-variable pattern captured at prepare time, and the owned bindings
    in bind order. Snapshots are detached from the mutable statement, so
    rebinding after Add leaves queued entries intact. }
  TSqlStatementSnapshot = record
    Sql: string;
    Pattern: TSqlNamedVariablePattern;
    Bindings: array of TSqlBinding;
  end;

  { Internal guarded execution port. The direct-connection route (card X1)
    establishes a lease-carrying execution here; later pool, transaction
    and command-set paths call the same entry points instead of issuing
    driver calls directly. }
  TSqlExecutionPort = class
    function ExecCommand(AOwner: TSqlOwner; AGuard: TSqlLeaseGuard;
      const ASnapshot: TSqlStatementSnapshot;
      const AOp: TSqlOperation): TSqlCommandResult; virtual; abstract;
    function OpenCursor(AOwner: TSqlOwner; AGuard: TSqlLeaseGuard;
      const ASnapshot: TSqlStatementSnapshot;
      const AOp: TSqlOperation): TSqlDriverCursor; virtual; abstract;
  end;

function NextOwnerId: Int64;

implementation

var
  GOwnerSeq: Int64 = 0;

function NextOwnerId: Int64;
begin
  GOwnerSeq := GOwnerSeq + 1;
  Result := GOwnerSeq;
end;

constructor TSqlLeaseGuard.Create(AGeneration, AOwnerId: Int64);
begin
  inherited Create();
  FGeneration := AGeneration;
  FOwnerId := AOwnerId;
  FRevoked := False;
end;

function TSqlLeaseGuard.IsCurrent(AGeneration, AOwnerId: Int64): Boolean;
begin
  Result := (not FRevoked) and (AGeneration = FGeneration) and
    (AOwnerId = FOwnerId);
end;

procedure TSqlLeaseGuard.Check;
begin
  if FRevoked then
    raise ESqlStateError.Create(
      'Checkout handle is stale: its lease was revoked', 'blaise-sql',
      'guard', '', 0, sdRetire);
end;

procedure TSqlLeaseGuard.Revoke;
begin
  FRevoked := True;
end;

constructor TSqlOwner.Create(AId: Int64);
begin
  inherited Create();
  FId := AId;
end;

function TSqlOwner.IsSame(AOther: TSqlOwner): Boolean;
begin
  Result := (AOther <> nil) and (AOther.FId = FId);
end;

end.
