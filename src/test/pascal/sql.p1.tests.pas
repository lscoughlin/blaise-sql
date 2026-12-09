{
  blaise-sql P1 tests: bounded pooled leases.

  Covers bounded creation under one monotonic budget, idle/reset/retire
  states, FIFO waiter handoff, shutdown and drained wait. The mutex
  guards accounting only; connect, reset and retire run outside it.
  Waiter handoff builds on the lock-based TBlockingQueue (close wakes
  all waiters). Cancellation follows the delivered-once EFiberCancelled
  rule with NonCancellable bounded cleanup; an unrelated waiter
  progresses while one waiter is parked. Contention runs on dedicated
  threads and shared fibres, with the attached root driving the rest.
}

unit Sql.P1.Tests;

interface

uses
  async.errors, async.executors, async.fibers, async.promise,
  blaise.testing, Sql.Client, Sql.Core, Sql.Driver, Sql.Pool,
  Sql.Test.Driver, Sql.Types, SysUtils;

type
  TP1PoolTests = class(TTestCase)
  published
    procedure TestBoundedCreationAndIdleReuse;
    procedure TestTimeoutVersusRelease;
    procedure TestConnectFailureRestoresBudget;
    procedure TestResetFailureRetires;
    procedure TestCloseDuringCreation;
    procedure TestCloseWithLiveRowsRetires;
    procedure TestCloseWakesWaiters;
    procedure TestFifoHandoff;
    procedure TestCancelDuringHandoff;
    procedure TestUnrelatedWaiterProgresses;
    procedure TestSharedFibreHandoff;
    procedure TestPoolPatternRestoredOnReuse;
    procedure TestConvenienceExecQuery;
    procedure TestConvenienceQueryFailureReturnsSession;
    procedure TestWaitDrained;
    procedure TestAcquireAfterClose;
    procedure TestBadOptionsRejected;
  end;

implementation

var
  GPool: TSqlPool;
  GPoolB: TSqlPool;
  GGate: TSqlFakeGate;
  GAcquiredA: Boolean;
  GSessionA: Int;
  GSessionB: Int;
  GOrderOk: Boolean;

function PoolOfSize(AFake: TSqlFakeConnector; AMax: Int): TSqlPool;
var
  Opts: TSqlPoolOptions;
begin
  Opts := SqlDefaultPoolOptions();
  Opts.MaxSessions := AMax;
  Result := TSqlPool.Create(AFake, Opts);
end;

function ZeroParams: TSqlParamArray;
begin
  SetLength(Result, 0);
end;

function WaitWaiters(APool: TSqlPool; ATarget, AMs: Int): Boolean;
var
  I: Int;
begin
  I := 0;
  while (APool.WaitingWaiters() < ATarget) and (I < AMs) do
  begin
    Sleep(1);
    I := I + 1;
  end;
  Result := APool.WaitingWaiters() >= ATarget;
end;

function WaitFlag(var AFlag: Int; ATarget, AMs: Int): Boolean;
var
  I: Int;
begin
  I := 0;
  while (AFlag <> ATarget) and (I < AMs) do
  begin
    Sleep(1);
    I := I + 1;
  end;
  Result := AFlag = ATarget;
end;

{ Task bodies run through the executor Submit idiom: anonymous closures
  in TTaskFunc variables, assigned at each Submit site (contendmain
  style). Shared state lives in the G* globals above. }

{ Gate-blocked connector for the close-during-creation test. }
type
  TGateConnector = class(TSqlFakeConnector)
  public
    Gate: TSqlFakeGate;
    function Open(const AOp: TSqlOperation): TSqlDriverSession;
      override;
  end;

function TGateConnector.Open(
  const AOp: TSqlOperation): TSqlDriverSession;
begin
  while not Gate.IsReleased() do
    Sleep(1);
  Result := inherited Open(AOp);
end;

{ --- tests --- }

procedure TP1PoolTests.TestBoundedCreationAndIdleReuse;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  C1, C2, C3: TSqlConnection;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 2);
  try
    C1 := Pool.Acquire(SqlNoDeadline());
    C2 := Pool.Acquire(SqlNoDeadline());
    AssertEquals('two sessions opened', 2, Fake.KindCount(fckOpen));
    AssertEquals('budget counts both', 2, Pool.ActiveSessions());
    AssertEquals('no idle while checked out', 0, Pool.IdleSessions());
    C1.Free();
    AssertEquals('one idle after return', 1, Pool.IdleSessions());
    AssertEquals('budget unchanged by return', 2,
      Pool.ActiveSessions());
    C2.Free();
    C3 := Pool.Acquire(SqlNoDeadline());
    try
      AssertEquals('no new session on reuse', 2,
        Fake.KindCount(fckOpen));
      AssertTrue('reset ran on reuse',
        Fake.KindCount(fckReset) > 0);
    finally
      C3.Free();
    end;
    AssertEquals('both idle at the end', 2, Pool.IdleSessions());
    AssertEquals('budget back to idle baseline', 2,
      Pool.ActiveSessions());
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TP1PoolTests.TestTimeoutVersusRelease;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  C1, C2: TSqlConnection;
  Op: TSqlOperation;
  Raised: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    C1 := Pool.Acquire(SqlNoDeadline());
    Op := SqlDeadline(MonotonicNowNs() + 100 * Int64(1000000));
    Raised := False;
    try
      C2 := Pool.Acquire(Op);
      C2.Free();
    except
      on E: ESqlTimeoutError do
        Raised := True;
    end;
    AssertTrue('acquire times out when full', Raised);
    AssertEquals('budget intact on timeout', 1,
      Pool.ActiveSessions());
    C1.Free();
    C2 := Pool.Acquire(SqlNoDeadline());
    try
      AssertEquals('acquire works after release', 1,
        Fake.KindCount(fckOpen));
    finally
      C2.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

type
  TFailOpenConnector = class(TSqlFakeConnector)
  public
    FailOpen: Boolean;
    function Open(const AOp: TSqlOperation): TSqlDriverSession;
      override;
  end;

function TFailOpenConnector.Open(
  const AOp: TSqlOperation): TSqlDriverSession;
begin
  if FailOpen then
    raise ESqlError.Create('connect down', 'fake', 'open', '', 0,
      sdRetire);
  Result := inherited Open(AOp);
end;

procedure TP1PoolTests.TestConnectFailureRestoresBudget;
var
  Fake: TFailOpenConnector;
  Pool: TSqlPool;
  C: TSqlConnection;
  Raised: Boolean;
begin
  Fake := TFailOpenConnector.Create(nil);
  Fake.FailOpen := True;
  Pool := PoolOfSize(Fake, 1);
  try
    Raised := False;
    try
      C := Pool.Acquire(SqlNoDeadline());
      C.Free();
    except
      on E: ESqlError do
        Raised := True;
    end;
    AssertTrue('open failure surfaces', Raised);
    AssertEquals('budget restored', 0, Pool.ActiveSessions());
    Fake.FailOpen := False;
    C := Pool.Acquire(SqlNoDeadline());
    try
      AssertTrue('pool works after failed open', C is TSqlConnection);
    finally
      C.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TP1PoolTests.TestResetFailureRetires;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  C1, C2: TSqlConnection;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    C1 := Pool.Acquire(SqlNoDeadline());
    C1.Exec('select 1', ZeroParams(), SqlNoDeadline());
    Fake.LastSession().FailReset := FakeError('XX000', 'reset boom',
      sdRetire);
    C1.Free();
    AssertEquals('failed reset retires the session', 0,
      Pool.IdleSessions());
    AssertEquals('budget restored after retire', 0,
      Pool.ActiveSessions());
    C2 := Pool.Acquire(SqlNoDeadline());
    try
      AssertEquals('a fresh session opens', 2,
        Fake.KindCount(fckOpen));
    finally
      C2.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TP1PoolTests.TestCloseDuringCreation;
var
  Gate: TGateConnector;
  Pool: TSqlPool;
  Threads: TThreadPool;
  P: IPromise<TSqlConnection>;
  Raised: Boolean;
  V: TSqlConnection;
  AcquireF: TTaskFunc<TSqlConnection>;
begin
  Gate := TGateConnector.Create(nil);
  Gate.Gate := TSqlFakeGate.Create(False);
  Pool := PoolOfSize(Gate, 1);
  Threads := TThreadPool.Create(2, 0);
  try
    GPool := Pool;
    AcquireF := function: TSqlConnection
      begin
        Result := GPool.Acquire(SqlNoDeadline());
      end;
    P := Submit<TSqlConnection>(Threads, AcquireF);
    Sleep(50);
    Pool.Close();
    Gate.Gate.Release();
    Raised := False;
    try
      if P.GetWithin(10000, V) then
        V.Free();
    except
      on E: EPromiseFailed do
        Raised := (Pos('Pool is closed', E.Message) >= 0) and
          (Pos('ESqlStateError', E.Message) >= 0);
    end;
    AssertTrue('acquire during close raises closed', Raised);
    AssertEquals('racing session discarded', 0,
      Pool.ActiveSessions());
    AssertTrue('drained after close', Pool.WaitDrained(
      SqlDeadline(MonotonicNowNs() + 2000 * Int64(1000000))));
  finally
    try
      Pool.Close();
    except
      on E: Exception do
      begin
      end;
    end;
    Threads.Shutdown();
    AssertTrue('threads drained', Threads.AwaitTermination(10000));
    Threads.Free();
    Pool.Free();
    Gate.Gate.Free();
    Gate.Free();
  end;
end;

procedure TP1PoolTests.TestCloseWithLiveRowsRetires;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Conn: TSqlConnection;
  Rows: TSqlRowSet;
  Row: TSqlRow;
  Raised: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Fake.CursorColumns := FakeTwoColumns();
    Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
    Conn := Pool.Acquire(SqlNoDeadline());
    Rows := Conn.Query('select id, total from t', ZeroParams(),
      SqlNoDeadline());
    try
      Conn.Free();
      Conn := nil;
      AssertEquals('live rows retire the session', 0,
        Pool.ActiveSessions());
      Raised := False;
      try
        for Row in Rows do
        begin
        end;
      except
        on E: ESqlStateError do
          Raised := True;
      end;
      AssertTrue('rows fail after parent close', Raised);
    finally
      Rows.Close();
    end;
  finally
    if Conn <> nil then
      Conn.Free();
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TP1PoolTests.TestCloseWakesWaiters;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Threads: TThreadPool;
  Held: TSqlConnection;
  P: IPromise<TSqlConnection>;
  Raised: Boolean;
  V: TSqlConnection;
  AcquireF: TTaskFunc<TSqlConnection>;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  Threads := TThreadPool.Create(2, 0);
  try
    Held := Pool.Acquire(SqlNoDeadline());
    GPool := Pool;
    AcquireF := function: TSqlConnection
      begin
        Result := GPool.Acquire(SqlNoDeadline());
      end;
    P := Submit<TSqlConnection>(Threads, AcquireF);
    AssertTrue('waiter parked', WaitWaiters(Pool, 1, 10000));
    Pool.Close();
    Raised := False;
    try
      if P.GetWithin(10000, V) then
        V.Free();
    except
      on E: EPromiseFailed do
        Raised := (Pos('Pool is closed', E.Message) >= 0) and
          (Pos('ESqlStateError', E.Message) >= 0);
    end;
    AssertTrue('close wakes the waiter with closed', Raised);
    AssertEquals('held session still counted', 1,
      Pool.ActiveSessions());
    Held.Free();
    Held := nil;
    AssertEquals('return after close retires', 0,
      Pool.ActiveSessions());
    AssertTrue('drained after close',
      Pool.WaitDrained(SqlNoDeadline()));
  finally
    if Held <> nil then
    begin
      Held.Free();
      Held := nil;
    end;
    try
      Pool.Close();
    except
      on E: Exception do
      begin
      end;
    end;
    Threads.Shutdown();
    AssertTrue('threads drained', Threads.AwaitTermination(10000));
    Threads.Free();
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TP1PoolTests.TestFifoHandoff;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Threads: TThreadPool;
  Held: TSqlConnection;
  PA, PB: IPromise<Int>;
  VA, VB: Int;
  FifoF, FifoG: TTaskFunc<Int>;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  Threads := TThreadPool.Create(2, 0);
  try
    Held := Pool.Acquire(SqlNoDeadline());
    GPool := Pool;
    GPoolB := Pool;
    GAcquiredA := False;
    GOrderOk := True;
    FifoF := function: Int
      var
        C: TSqlConnection;
      begin
        C := GPool.Acquire(SqlNoDeadline());
        GAcquiredA := True;
        C.Free();
        Result := 1;
      end;
    PA := Submit<Int>(Threads, FifoF);
    AssertTrue('first waiter parked', WaitWaiters(Pool, 1, 10000));
    FifoG := function: Int
      var
        C: TSqlConnection;
      begin
        C := GPoolB.Acquire(SqlNoDeadline());
        if not GAcquiredA then
          GOrderOk := False;
        C.Free();
        Result := 2;
      end;
    PB := Submit<Int>(Threads, FifoG);
    AssertTrue('both waiters parked', WaitWaiters(Pool, 2, 10000));
    Held.Free();
    Held := nil;
    AssertTrue('first waiter done', PA.GetWithin(10000, VA));
    AssertEquals('first waiter ran', 1, VA);
    AssertTrue('second waiter done', PB.GetWithin(10000, VB));
    AssertEquals('second waiter ran', 2, VB);
    AssertTrue('FIFO order kept', GOrderOk);
    AssertTrue('first waiter recorded', GAcquiredA);
    AssertEquals('one session served both', 1,
      Fake.KindCount(fckOpen));
  finally
    if Held <> nil then
    begin
      Held.Free();
      Held := nil;
    end;
    try
      Pool.Close();
    except
      on E: Exception do
      begin
      end;
    end;
    Threads.Shutdown();
    AssertTrue('threads drained', Threads.AwaitTermination(10000));
    Threads.Free();
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TP1PoolTests.TestCancelDuringHandoff;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Threads: TThreadPool;
  Held, After: TSqlConnection;
  P: IPromise<TSqlConnection>;
  Raised: Boolean;
  V: TSqlConnection;
  AcquireF: TTaskFunc<TSqlConnection>;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  Threads := TThreadPool.Create(2, 0);
  try
    Held := Pool.Acquire(SqlNoDeadline());
    GPool := Pool;
    AcquireF := function: TSqlConnection
      begin
        Result := GPool.Acquire(SqlNoDeadline());
      end;
    P := Submit<TSqlConnection>(Threads, AcquireF);
    AssertTrue('waiter parked', WaitWaiters(Pool, 1, 10000));
    P.Cancel();
    Raised := False;
    try
      if P.GetWithin(10000, V) then
        V.Free();
    except
      on E: EPromiseCancelled do
        Raised := True;
    end;
    AssertTrue('cancelled waiter reports cancel', Raised);
    AssertTrue('promise done after cancel', P.Done);
    AssertEquals('no waiter left parked', 0, Pool.WaitingWaiters());
    AssertEquals('slot accounting intact', 1, Pool.ActiveSessions());
    Held.Free();
    Held := nil;
    After := Pool.Acquire(SqlNoDeadline());
    try
      AssertEquals('pool usable after cancel', 1,
        Fake.KindCount(fckOpen));
    finally
      After.Free();
    end;
  finally
    if Held <> nil then
    begin
      Held.Free();
      Held := nil;
    end;
    try
      Pool.Close();
    except
      on E: Exception do
      begin
      end;
    end;
    Threads.Shutdown();
    AssertTrue('threads drained', Threads.AwaitTermination(10000));
    Threads.Free();
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TP1PoolTests.TestUnrelatedWaiterProgresses;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Threads: TThreadPool;
  Held: TSqlConnection;
  P, Q: IPromise<Int>;
  V: Int;
  ParkF, QuickF: TTaskFunc<Int>;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  Threads := TThreadPool.Create(2, 0);
  try
    Held := Pool.Acquire(SqlNoDeadline());
    GPool := Pool;
    ParkF := function: Int
      var
        C: TSqlConnection;
      begin
        C := GPool.Acquire(SqlNoDeadline());
        C.Free();
        Result := 1;
      end;
    P := Submit<Int>(Threads, ParkF);
    AssertTrue('waiter parked', WaitWaiters(Pool, 1, 10000));
    QuickF := function: Int
      begin
        Result := 41 + 1;
      end;
    Q := Submit<Int>(Threads, QuickF);
    AssertTrue('unrelated task progresses', Q.GetWithin(10000, V));
    AssertEquals('unrelated result intact', 42, V);
    Held.Free();
    Held := nil;
    AssertTrue('parked waiter still served', P.GetWithin(10000, V));
  finally
    if Held <> nil then
    begin
      Held.Free();
      Held := nil;
    end;
    try
      Pool.Close();
    except
      on E: Exception do
      begin
      end;
    end;
    Threads.Shutdown();
    AssertTrue('threads drained', Threads.AwaitTermination(10000));
    Threads.Free();
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TP1PoolTests.TestSharedFibreHandoff;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Fibres: TFiberPool;
  PA, PB: IPromise<Int>;
  VA, VB: Int;
  HoldF, WaitF: TTaskFunc<Int>;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  Fibres := TFiberPool.Create(TThreadPool.Create(2, 0), 0);
  try
    GPool := Pool;
    GGate := TSqlFakeGate.Create(False);
    GSessionA := 0;
    GSessionB := 0;
    HoldF := function: Int
      var
        C: TSqlConnection;
      begin
        C := GPool.Acquire(SqlNoDeadline());
        GSessionA := 1;
        while GGate.IsReleased() = False do
          FiberSleep(1);
        C.Free();
        Result := 1;
      end;
    PA := Submit<Int>(Fibres, HoldF);
    AssertTrue('holder started', WaitFlag(GSessionA, 1, 10000));
    WaitF := function: Int
      var
        C: TSqlConnection;
      begin
        C := GPool.Acquire(SqlNoDeadline());
        GSessionB := 1;
        C.Free();
        Result := 2;
      end;
    PB := Submit<Int>(Fibres, WaitF);
    AssertTrue('fibre waiter parked', WaitWaiters(Pool, 1, 10000));
    GGate.Release();
    AssertTrue('holder done', PA.GetWithin(10000, VA));
    AssertTrue('waiter done', PB.GetWithin(10000, VB));
    AssertEquals('holder ran', 1, VA);
    AssertEquals('waiter ran', 2, VB);
    AssertTrue('waiter acquired after release', GSessionB = 1);
    AssertEquals('one session on shared fibres', 1,
      Fake.KindCount(fckOpen));
    GGate.Free();
    GGate := nil;
  finally
    if GGate <> nil then
      GGate.Release();
    try
      Pool.Close();
    except
      on E: Exception do
      begin
      end;
    end;
    Fibres.Shutdown();
    AssertTrue('fibres drained', Fibres.AwaitTermination(10000));
    Fibres.Free();
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TP1PoolTests.TestPoolPatternRestoredOnReuse;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Opts: TSqlPoolOptions;
  C: TSqlConnection;
  Stmt: TSqlStatement;
  S: TSqlFakeSession;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Opts := SqlDefaultPoolOptions();
  Opts.NamedVariablePattern := AtPrefix;
  Pool := TSqlPool.Create(Fake, Opts);
  try
    C := Pool.Acquire(SqlNoDeadline());
    try
      AssertTrue('checkout starts with pool default',
        C.NamedVariablePattern = AtPrefix);
      C.NamedVariablePattern := Mustash;
      Stmt := C.Prepare('select {{id}}');
      try
        Stmt.Bind('id', Int64(1));
        Stmt.Exec();
        S := Fake.LastSession();
        AssertTrue('override sent', S.LastBindPattern = Mustash);
      finally
        Stmt.Free();
      end;
    finally
      C.Free();
    end;
    C := Pool.Acquire(SqlNoDeadline());
    try
      AssertTrue('reuse restores pool default',
        C.NamedVariablePattern = AtPrefix);
      AssertEquals('physical session reused', 1,
        Fake.KindCount(fckOpen));
    finally
      C.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TP1PoolTests.TestConvenienceExecQuery;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Res: TSqlCommandResult;
  Rows: TSqlRowSet;
  Row: TSqlRow;
  Count: Int;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 2);
  try
    Res := Pool.Exec('update t set a = 1', ZeroParams(),
      SqlNoDeadline());
    AssertTrue('pool exec known', Res.HasRowsAffected);
    AssertEquals('one checkout per exec', 1,
      Fake.KindCount(fckOpen));
    Fake.CursorColumns := FakeTwoColumns();
    Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
    Rows := Pool.Query('select id, total from t', ZeroParams(),
      SqlNoDeadline());
    try
      Count := 0;
      for Row in Rows do
        Count := Count + 1;
      AssertEquals('pool query streams', 2, Count);
    finally
      Rows.Close();
    end;
    AssertEquals('session returned after query', 1,
      Pool.IdleSessions());
    AssertEquals('budget steady', 1, Pool.ActiveSessions());
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TP1PoolTests.TestConvenienceQueryFailureReturnsSession;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Rows: TSqlRowSet;
  Raised: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Raised := False;
    try
      Rows := Pool.Query('BEGIN', ZeroParams(), SqlNoDeadline());
      Rows.Free();
    except
      on E: ESqlBindingError do
        Raised := True;
    end;
    AssertTrue('bad one-shot query raises', Raised);
    AssertEquals('session returned after failed query', 1,
      Pool.IdleSessions());
    AssertEquals('budget intact', 1, Pool.ActiveSessions());
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TP1PoolTests.TestWaitDrained;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  C1, C2: TSqlConnection;
  Op: TSqlOperation;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 2);
  try
    C1 := Pool.Acquire(SqlNoDeadline());
    C2 := Pool.Acquire(SqlNoDeadline());
    Op := SqlDeadline(MonotonicNowNs() + 50 * Int64(1000000));
    AssertFalse('not drained while checked out',
      Pool.WaitDrained(Op));
    C1.Free();
    C2.Free();
    AssertTrue('drained after return',
      Pool.WaitDrained(SqlNoDeadline()));
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TP1PoolTests.TestAcquireAfterClose;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  C: TSqlConnection;
  Raised: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Pool.Close();
    Pool.Close();
    Raised := False;
    try
      C := Pool.Acquire(SqlNoDeadline());
      C.Free();
    except
      on E: ESqlStateError do
        Raised := True;
    end;
    AssertTrue('acquire after close raises', Raised);
    AssertEquals('no session opened', 0, Fake.KindCount(fckOpen));
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TP1PoolTests.TestBadOptionsRejected;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Opts: TSqlPoolOptions;
  Raised: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Raised := False;
    try
      Opts := SqlDefaultPoolOptions();
      Opts.MaxSessions := 0;
      Pool := TSqlPool.Create(Fake, Opts);
      Pool.Free();
    except
      on E: ESqlBindingError do
        Raised := True;
    end;
    AssertTrue('zero sessions rejected', Raised);
  finally
    Fake.Free();
  end;
end;

initialization
  RegisterTest(TP1PoolTests);

end.
