{
  blaise-sql — checkout lease ownership.

  Unit Sql.Leases owns the single ownership graph for direct and pooled
  handles. One TSqlCheckout wraps exactly one physical driver session for
  exactly one checkout generation. It enforces a single active wire
  operation, a single attached cursor, explicit states, revocation and
  exactly-once settlement (one reusable return or one retirement per
  checkout). Cleanup preserves the original exception and records the
  session disposition carried by ambiguous writes. Destruction is
  best-effort and never raises. A driver capability factory receives the
  checkout's core-owned lease guard; every capability handle checks that
  guard, so a retained handle goes stale with its checkout.

  Design context: docs/design.adoc in this repository. }

unit Sql.Leases;

interface

uses
  Sql.Client, Sql.Core, Sql.Driver, Sql.Types, SysUtils;

type
  { Explicit checkout lifetime. lsReleased means the session was reset for
    reuse; lsRetired means it was discarded. Both are terminal: the guard
    is revoked and the session no longer belongs to the checkout. }
  TSqlLeaseState = (lsActive, lsReleased, lsRetired);

  { One exclusive checkout of a physical driver session. The checkout and
    its guard are bound to a single generation; a pooled reuse mints a new
    checkout with a new generation on the same session. }
  TSqlCheckout = class
  private
    FSession: TSqlDriverSession;
    FGuard: TSqlLeaseGuard;
    FOwner: TSqlOwner;
    FGeneration: Int64;
    FState: TSqlLeaseState;
    FDisposition: TSqlSessionDisposition;
    FWireActive: Boolean;
    FWireOp: string;
    FCursorAttached: Boolean;
    FCancelRequested: Boolean;
    FSettled: Boolean;
    { While an explicit transaction owns the session, releasing a row
      set must settle the checkout (guard revoked, next command mints
      a fresh generation) without resetting the session: the
      transaction still owns it. The owning connection sets this when
      a transaction begins (and on every generation minted under it)
      and clears it when the transaction detaches. }
    FSuppressReset: Boolean;
    procedure SettleAsReleased;
    procedure SettleAsRetired(ADisposition: TSqlSessionDisposition);
  public
    constructor Create(ASession: TSqlDriverSession; AOwner: TSqlOwner;
      AGeneration: Int64);
    destructor Destroy; override;
    property Guard: TSqlLeaseGuard read FGuard;
    property Owner: TSqlOwner read FOwner;
    { The physical session behind this checkout. Core pool,
      transaction and command-set paths build their guarded session
      port on it; the checkout's guard still gates every operation. }
    property DriverSession: TSqlDriverSession read FSession;
    property Generation: Int64 read FGeneration;
    property State: TSqlLeaseState read FState;
    property Disposition: TSqlSessionDisposition read FDisposition;
    property WireActive: Boolean read FWireActive;
    property CursorAttached: Boolean read FCursorAttached;
    property CancelRequested: Boolean read FCancelRequested;
    property SuppressReset: Boolean read FSuppressReset
      write FSuppressReset;
    { Raise ESqlStateError unless the checkout is still active. A released
      or retired checkout (stale generation, closed parent) is unusable. }
    procedure CheckLive(const AOperation: string);
    { Mark the single active wire operation. Raises ESqlStateError when
      the checkout is not live or another wire operation is active. }
    procedure BeginWire(const AOperation: string);
    procedure EndWire;
    { Attach the single active cursor. Raises ESqlStateError when the
      checkout is not live or another cursor is attached. }
    procedure AttachCursor(const AOperation: string);
    procedure DetachCursor;
    { Mint a driver capability bound to this checkout's generation.
      Raises ESqlStateError once the checkout is settled. }
    function Capability(AFactory: TSqlCapabilityFactory): TSqlCapability;
    { Record a cancellation request under the current generation. Inert
      once the checkout is settled, so a delayed cancel for generation A
      can never touch generation B. Never raises. }
    procedure CancelWire;
    { Classify a wire failure without raising. Ends the active wire,
      records the carried disposition and settles the checkout when the
      session is no longer usable. Secondary cleanup failures never mask
      the original error: the caller still owns E. }
    procedure FailWire(E: Exception);
    { Return the session for reuse: reset it, revoke the guard and settle
      exactly once. A second call is a no-op. On reset failure the session
      is discarded, the checkout retires and the original reset error is
      re-raised. }
    procedure ReleaseReusable(const AOp: TSqlOperation);
    { Discard the session, revoke the guard and settle exactly once with
      the given disposition. A second call is a no-op. Never raises. }
    procedure Retire(ADisposition: TSqlSessionDisposition);
  end;

implementation

function StateError(const AOperation, AMsg: string): ESqlStateError;
begin
  Result := ESqlStateError.Create(AMsg, 'blaise-sql', AOperation, '', 0,
    sdRetire);
end;

{ Best-effort cleanup must never raise; the caught exception is
  intentionally dropped so the original error keeps propagating. }
procedure SwallowException(E: Exception);
begin
end;

constructor TSqlCheckout.Create(ASession: TSqlDriverSession;
  AOwner: TSqlOwner; AGeneration: Int64);
begin
  inherited Create();
  if ASession = nil then
    raise StateError('checkout', 'Cannot check out a nil driver session');
  if AOwner = nil then
    raise StateError('checkout', 'Cannot check out without an owner');
  FSession := ASession;
  FOwner := AOwner;
  FGeneration := AGeneration;
  FGuard := TSqlLeaseGuard.Create(AGeneration, AOwner.Id);
  FState := lsActive;
  FDisposition := sdUsable;
  FWireActive := False;
  FWireOp := '';
  FCursorAttached := False;
  FCancelRequested := False;
  FSettled := False;
  FSuppressReset := False;
end;

destructor TSqlCheckout.Destroy;
begin
  try
    if not FSettled then
      Retire(sdRetire);
  except
    on E: Exception do
      SwallowException(E);
  end;
  FGuard.Free();
  inherited Destroy();
end;

procedure TSqlCheckout.CheckLive(const AOperation: string);
begin
  if FState <> lsActive then
    raise StateError(AOperation,
      'Checkout handle is stale or closed: generation ' +
      IntToStr(FGeneration) + ' is no longer active');
  FGuard.Check();
end;

procedure TSqlCheckout.BeginWire(const AOperation: string);
begin
  CheckLive(AOperation);
  if FWireActive then
    raise StateError(AOperation,
      'Checkout already has an active wire operation (' + FWireOp +
      '); one active wire operation per checkout');
  FWireActive := True;
  FWireOp := AOperation;
end;

procedure TSqlCheckout.EndWire;
begin
  FWireActive := False;
  FWireOp := '';
end;

procedure TSqlCheckout.AttachCursor(const AOperation: string);
begin
  CheckLive(AOperation);
  if FCursorAttached then
    raise StateError(AOperation,
      'Checkout already has an active cursor; one active cursor ' +
      'per checkout');
  FCursorAttached := True;
end;

procedure TSqlCheckout.DetachCursor;
begin
  FCursorAttached := False;
end;

function TSqlCheckout.Capability(
  AFactory: TSqlCapabilityFactory): TSqlCapability;
begin
  CheckLive('capability');
  if AFactory = nil then
    raise ESqlBindingError.Create('Capability factory is nil',
      'blaise-sql', 'capability', '', 0, sdUsable);
  Result := AFactory.CreateCapability(FGuard);
end;

procedure TSqlCheckout.CancelWire;
begin
  if FState <> lsActive then
    Exit;
  FCancelRequested := True;
end;

procedure TSqlCheckout.FailWire(E: Exception);
var
  Disposition: TSqlSessionDisposition;
begin
  EndWire();
  DetachCursor();
  if E is ESqlError then
    Disposition := ESqlError(E).Disposition
  else
    Disposition := sdRetire;
  FDisposition := Disposition;
  if (FState = lsActive) and (Disposition <> sdUsable) then
    Retire(Disposition);
end;

procedure TSqlCheckout.SettleAsReleased;
begin
  FSettled := True;
  FState := lsReleased;
  FWireActive := False;
  FWireOp := '';
  FCursorAttached := False;
  FCancelRequested := False;
  FGuard.Revoke();
end;

procedure TSqlCheckout.SettleAsRetired(
  ADisposition: TSqlSessionDisposition);
begin
  FSettled := True;
  FState := lsRetired;
  FDisposition := ADisposition;
  FWireActive := False;
  FWireOp := '';
  FCursorAttached := False;
  FCancelRequested := False;
  FGuard.Revoke();
end;

procedure TSqlCheckout.ReleaseReusable(const AOp: TSqlOperation);
var
  ResetFailed: Exception;
begin
  if FSettled then
    Exit;
  SettleAsReleased();
  if FSuppressReset then
    Exit;
  ResetFailed := nil;
  try
    FSession.ResetForReuse(AOp);
  except
    on E: Exception do
    begin
      ResetFailed := E;
    end;
  end;
  if ResetFailed <> nil then
  begin
    try
      FSession.Discard();
    except
      on D: Exception do
        SwallowException(D);
    end;
    SettleAsRetired(sdRetire);
    if ResetFailed is ESqlError then
      FDisposition := ESqlError(ResetFailed).Disposition;
    raise ResetFailed;
  end;
end;

procedure TSqlCheckout.Retire(ADisposition: TSqlSessionDisposition);
begin
  if FSettled then
    Exit;
  SettleAsRetired(ADisposition);
  try
    FSession.Discard();
  except
    on E: Exception do
      SwallowException(E);
  end;
end;

end.
