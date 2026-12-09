{
  blaise-sql L1 tests: checkout lease ownership.

  Covers one active wire operation, explicit states, revocation, lease
  retention, exactly-once settlement (one reusable return or one
  retirement per checkout), disposition on ambiguous writes, the guarded
  capability factory with refusal after revocation, generation-scoped
  cancellation, closing the parent during an active cursor, physical
  session reuse with stale aliases and non-raising destruction.
}

unit Sql.L1.Tests;

interface

uses
  blaise.testing, Sql.Client, Sql.Core, Sql.Driver, Sql.Leases,
  Sql.Test.Driver, Sql.Types, SysUtils;

type
  TL1LeaseTests = class(TTestCase)
  published
    procedure TestBusyWireRejected;
    procedure TestSingleCursor;
    procedure TestCloseParentDuringActiveCursor;
    procedure TestReuseAndStaleAliases;
    procedure TestDelayedCancelCannotHitB;
    procedure TestOneSettlementPerCheckout;
    procedure TestAmbiguousWriteDisposition;
    procedure TestResetFailurePreservesOriginal;
    procedure TestCapabilityRefusedAfterRevocation;
    procedure TestNonRaisingDestroy;
  end;

implementation

type
  TL1Handle = class(TSqlCapability)
  public
    function Ping: string;
  end;

  TL1Factory = class(TSqlCapabilityFactory)
  public
    function CreateCapability(AGuard: TSqlLeaseGuard): TSqlCapability;
      override;
  end;

function TL1Handle.Ping: string;
begin
  RequireLive();
  Result := 'live';
end;

function TL1Factory.CreateCapability(
  AGuard: TSqlLeaseGuard): TSqlCapability;
begin
  Result := TL1Handle.Create(AGuard);
end;

function FreshSession(out Conn: TSqlFakeConnector;
  out S: TSqlFakeSession): TSqlOwner;
begin
  Conn := TSqlFakeConnector.Create(nil);
  S := TSqlFakeSession(Conn.Open(SqlNoDeadline()));
  Result := TSqlOwner.Create(NextOwnerId());
end;

procedure TL1LeaseTests.TestBusyWireRejected;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Owner: TSqlOwner;
  C: TSqlCheckout;
  Raised: Int;
begin
  Owner := FreshSession(Conn, S);
  C := TSqlCheckout.Create(S, Owner, 1);
  try
    AssertTrue('checkout starts active', C.State = lsActive);
    C.BeginWire('exec');
    AssertTrue('wire active', C.WireActive);
    Raised := 0;
    try
      C.BeginWire('second');
    except
      on E: ESqlStateError do
        Raised := Raised + 1;
    end;
    AssertEquals('second wire rejected', 1, Raised);
    C.EndWire();
    AssertFalse('wire ended', C.WireActive);
    C.BeginWire('again');
    C.EndWire();
    AssertFalse('rebound wire ended', C.WireActive);
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TL1LeaseTests.TestSingleCursor;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Owner: TSqlOwner;
  C: TSqlCheckout;
  Raised: Int;
begin
  Owner := FreshSession(Conn, S);
  C := TSqlCheckout.Create(S, Owner, 1);
  try
    C.AttachCursor('open');
    AssertTrue('cursor attached', C.CursorAttached);
    Raised := 0;
    try
      C.AttachCursor('open-again');
    except
      on E: ESqlStateError do
        Raised := Raised + 1;
    end;
    AssertEquals('second cursor rejected', 1, Raised);
    C.DetachCursor();
    AssertFalse('cursor detached', C.CursorAttached);
    C.AttachCursor('reopen');
    C.DetachCursor();
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TL1LeaseTests.TestCloseParentDuringActiveCursor;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Owner: TSqlOwner;
  C: TSqlCheckout;
  Raised: Int;
begin
  Owner := FreshSession(Conn, S);
  C := TSqlCheckout.Create(S, Owner, 1);
  try
    C.BeginWire('fetch');
    C.AttachCursor('open');
    C.Retire(sdUsable);
    AssertTrue('parent retired', C.State = lsRetired);
    Raised := 0;
    try
      C.CheckLive('fetch');
    except
      on E: ESqlStateError do
        Raised := Raised + 1;
    end;
    try
      C.BeginWire('late');
    except
      on E: ESqlStateError do
        Raised := Raised + 1;
    end;
    try
      C.AttachCursor('late');
    except
      on E: ESqlStateError do
        Raised := Raised + 1;
    end;
    AssertEquals('closed parent refuses work', 3, Raised);
    AssertTrue('session discarded', Conn.KindCount(fckDiscard) = 1);
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TL1LeaseTests.TestReuseAndStaleAliases;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Owner: TSqlOwner;
  A, B: TSqlCheckout;
  Raised: Int;
begin
  Owner := FreshSession(Conn, S);
  A := TSqlCheckout.Create(S, Owner, 1);
  A.BeginWire('exec');
  A.EndWire();
  A.ReleaseReusable(SqlNoDeadline());
  AssertTrue('released', A.State = lsReleased);
  AssertTrue('session reset once', Conn.KindCount(fckReset) = 1);
  Raised := 0;
  try
    A.CheckLive('stale');
  except
    on E: ESqlStateError do
      Raised := Raised + 1;
  end;
  B := TSqlCheckout.Create(S, Owner, 2);
  try
    B.CheckLive('fresh');
    AssertEquals('old alias stale, new live', 1, Raised);
    AssertTrue('same session', Conn.KindCount(fckOpen) = 1);
    B.ReleaseReusable(SqlNoDeadline());
    AssertTrue('second reset logged', Conn.KindCount(fckReset) = 2);
  finally
    B.Free();
  end;
  A.Free();
  Owner.Free();
  Conn.Free();
end;

procedure TL1LeaseTests.TestDelayedCancelCannotHitB;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Owner: TSqlOwner;
  A, B: TSqlCheckout;
begin
  Owner := FreshSession(Conn, S);
  A := TSqlCheckout.Create(S, Owner, 1);
  A.BeginWire('exec');
  A.ReleaseReusable(SqlNoDeadline());
  A.CancelWire();
  AssertFalse('stale cancel is inert', A.CancelRequested);
  B := TSqlCheckout.Create(S, Owner, 2);
  try
    B.CheckLive('fresh');
    B.CancelWire();
    AssertTrue('live cancel records', B.CancelRequested);
    B.CheckLive('still usable');
    AssertTrue('no discard on cancel', Conn.KindCount(fckDiscard) = 0);
    AssertFalse('cancel is only a flag', B.WireActive);
  finally
    B.Free();
    A.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TL1LeaseTests.TestOneSettlementPerCheckout;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Owner: TSqlOwner;
  C: TSqlCheckout;
begin
  Owner := FreshSession(Conn, S);
  C := TSqlCheckout.Create(S, Owner, 1);
  C.ReleaseReusable(SqlNoDeadline());
  C.ReleaseReusable(SqlNoDeadline());
  AssertTrue('one reset per checkout', Conn.KindCount(fckReset) = 1);
  C.Retire(sdUsable);
  C.Retire(sdRetire);
  AssertTrue('settled stays released', C.State = lsReleased);
  AssertTrue('no discard after release', Conn.KindCount(fckDiscard) = 0);
  C.Free();
  S := TSqlFakeSession(Conn.Open(SqlNoDeadline()));
  C := TSqlCheckout.Create(S, Owner, 2);
  C.Retire(sdUsable);
  C.Retire(sdRetire);
  AssertTrue('one discard per checkout', Conn.KindCount(fckDiscard) = 1);
  AssertTrue('retired', C.State = lsRetired);
  AssertTrue('first disposition wins', C.Disposition = sdUsable);
  C.Free();
  Owner.Free();
  Conn.Free();
end;

procedure TL1LeaseTests.TestAmbiguousWriteDisposition;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Owner: TSqlOwner;
  C: TSqlCheckout;
  E: ESqlUnknownOutcomeError;
  Msg: string;
begin
  Owner := FreshSession(Conn, S);
  C := TSqlCheckout.Create(S, Owner, 1);
  try
    C.BeginWire('exec');
    E := ESqlUnknownOutcomeError.Create('commit ack lost', 'fake',
      'exec', '', 0, sdUnknown);
    Msg := E.Message;
    C.FailWire(E);
    AssertTrue('ambiguous write retires', C.State = lsRetired);
    AssertTrue('unknown disposition kept', C.Disposition = sdUnknown);
    AssertTrue('session discarded', Conn.KindCount(fckDiscard) = 1);
    AssertEquals('original error intact', Msg, E.Message);
    E.Free();
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
  Owner := nil;
  Conn := TSqlFakeConnector.Create(nil);
  S := TSqlFakeSession(Conn.Open(SqlNoDeadline()));
  Owner := TSqlOwner.Create(NextOwnerId());
  C := TSqlCheckout.Create(S, Owner, 3);
  try
    C.BeginWire('exec');
    E := ESqlUnknownOutcomeError.Create('usable hiccup', 'fake',
      'exec', '', 0, sdUsable);
    try
      C.FailWire(E);
      AssertTrue('usable failure stays live', C.State = lsActive);
      AssertTrue('wire ended', not C.WireActive);
      AssertTrue('usable disposition kept', C.Disposition = sdUsable);
      AssertTrue('nothing discarded', Conn.KindCount(fckDiscard) = 0);
    finally
      E.Free();
    end;
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TL1LeaseTests.TestResetFailurePreservesOriginal;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Owner: TSqlOwner;
  C: TSqlCheckout;
  Msg: string;
  Raised: Int;
begin
  Owner := FreshSession(Conn, S);
  S.FailReset := FakeError('XX000', 'reset blew up', sdRetire);
  C := TSqlCheckout.Create(S, Owner, 1);
  Msg := '';
  Raised := 0;
  try
    C.ReleaseReusable(SqlNoDeadline());
  except
    on E: ESqlError do
    begin
      Raised := Raised + 1;
      Msg := E.Message;
    end;
  end;
  try
    AssertEquals('reset error propagates', 1, Raised);
    AssertTrue('original message kept', Msg = 'reset blew up');
    AssertTrue('checkout retired', C.State = lsRetired);
    AssertTrue('session discarded', Conn.KindCount(fckDiscard) = 1);
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TL1LeaseTests.TestCapabilityRefusedAfterRevocation;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Owner: TSqlOwner;
  C: TSqlCheckout;
  Factory: TL1Factory;
  H: TL1Handle;
  Raised: Int;
begin
  Owner := FreshSession(Conn, S);
  Factory := TL1Factory.Create();
  C := TSqlCheckout.Create(S, Owner, 1);
  try
    H := TL1Handle(Factory.CreateCapability(C.Guard));
    try
      AssertEquals('live handle pings', 'live', H.Ping());
    finally
      H.Free();
    end;
    H := TL1Handle(C.Capability(Factory));
    try
      AssertEquals('checkout factory mints', 'live', H.Ping());
      C.Retire(sdUsable);
      Raised := 0;
      try
        H.Ping();
      except
        on E: ESqlStateError do
          Raised := Raised + 1;
      end;
      AssertEquals('retained handle goes stale', 1, Raised);
      try
        C.Capability(Factory);
      except
        on E: ESqlStateError do
          Raised := Raised + 1;
      end;
      AssertEquals('factory refused after revoke', 2, Raised);
    finally
      H.Free();
    end;
  finally
    C.Free();
    Factory.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TL1LeaseTests.TestNonRaisingDestroy;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Owner: TSqlOwner;
  C: TSqlCheckout;
begin
  Owner := FreshSession(Conn, S);
  C := TSqlCheckout.Create(S, Owner, 1);
  C.BeginWire('abandoned');
  C.AttachCursor('abandoned');
  C.Free();
  AssertTrue('abandoned session discarded',
    Conn.KindCount(fckDiscard) = 1);
  Owner.Free();
  Conn.Free();
end;

initialization
  RegisterTest(TL1LeaseTests);
end.
