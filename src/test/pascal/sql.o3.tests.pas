{ POST-O3 pool observation tests (card POST-O3, over merged POST-O1).

  Covers the observed pool implementation: explicit acquisition events
  and snapshots, contention with a size-one pool, wait timeout,
  cancellation, close during physical open, reset failure, retire and
  drain, revision ordering with balanced counts after quiescence, a
  throwing observer preserving waiter and checkout accounting, and a
  pooled query that owns its checkout until cursor settlement. The
  cursor wrapper here is the interim POST-O2 handoff shape; POST-O2
  owns the final shared handoff and POST-O6 converges them. Suite
  registration belongs to the coordinator (POST-O6); this unit
  self-registers like POST-O1. }

unit Sql.O3.Tests;

interface

uses
  async.errors, async.executors, async.fibers, async.promise,
  blaise.testing, Sql.Client, Sql.Driver, Sql.Observability, Sql.Pool,
  Sql.Test.Driver, Sql.Types, SysUtils;

type
  TO3PoolObservationTests = class(TTestCase)
  published
    procedure TestContractUnchanged;
    procedure TestOperationNames;
    procedure TestAcquireGrantEvents;
    procedure TestAcquireTimeout;
    procedure TestAcquireCancel;
    procedure TestCloseDuringPhysicalOpen;
    procedure TestResetFailureRetires;
    procedure TestCloseRetireDrain;
    procedure TestThrowingObserverAccounting;
    procedure TestQueryOwnsCheckoutUntilSettlement;
    procedure TestEarlyCloseTerminal;
    procedure TestCheckoutQueryReusableAfterClose;
    procedure TestFetchFailureTerminal;
    procedure TestPreparedStatementReplay;
    procedure TestBatchReplay;
    procedure TestTransactionWiring;
    procedure TestCommitUnknownOutcome;
    procedure TestCheckoutExecFailure;
    procedure TestRevisionOrderingAndBalance;
  end;

implementation

var
  GO3Pool: TSqlObservedPool;
  GO3Gate: TSqlFakeGate;

function O3Target: TSqlObservationTarget;
begin
  Result.SystemName := 'postgresql';
  Result.Namespace := 'o3';
  Result.ServerAddress := '127.0.0.1';
  Result.ServerPort := 5432;
end;

function O3Opts(AMax: Int): TSqlPoolOptions;
begin
  Result := SqlDefaultPoolOptions();
  Result.MaxSessions := AMax;
end;

function ZeroParams: TSqlParamArray;
begin
  SetLength(Result, 0);
end;

function MakePool(AFake: TSqlFakeConnector; AMax: Int;
  AObserver: TSqlRecordingObserver): TSqlObservedPool;
begin
  Result := SqlCreateObservedPool(AFake, O3Opts(AMax), AObserver,
    O3Target(), 'o3pool');
end;

function WaitWaiters3(APool: TSqlObservedPool; ATarget, AMs: Int):
  Boolean;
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

{ Each snapshot bumps the pool revision exactly once starting from
  one, so without any Clear the last revision equals the recorded
  snapshot count. }
procedure AssertRevisionTracksSnapshots(
  ATest: TO3PoolObservationTests;
  AObserver: TSqlRecordingObserver);
begin
  ATest.AssertEquals('revision tracks snapshots',
    Int64(AObserver.PoolStateCount()),
    AObserver.LastPoolState().Revision);
end;

{ Gate-blocked connector: Open parks until the test releases the gate,
  so the suite can close the pool during a physical open. }
type
  TGateConnector3 = class(TSqlFakeConnector)
  public
    Gate: TSqlFakeGate;
    function Open(const AOp: TSqlOperation): TSqlDriverSession;
      override;
  end;

function TGateConnector3.Open(
  const AOp: TSqlOperation): TSqlDriverSession;
begin
  while not Gate.IsReleased() do
    Sleep(1);
  Result := inherited Open(AOp);
end;

procedure TO3PoolObservationTests.TestContractUnchanged;
begin
  AssertEquals('POST-O1 contract unchanged by POST-O3', 1,
    SqlObservabilityContractRevision());
end;

procedure TO3PoolObservationTests.TestOperationNames;
begin
  { POST-O6: the O3 merge kept the O2 allowlist and body, so this
    suite asserts the kept contract (also pinned by
    TO2ObservedDirectTests.TestOperationName): leading comments and
    WITH stay empty. }
  AssertEquals('select', 'SELECT',
    SqlObservedOperationName('select 1'));
  AssertEquals('leading comment stays empty', '',
    SqlObservedOperationName('-- pick one' + Chr(10) +
      'select 1'));
  AssertEquals('block comment stays empty', '',
    SqlObservedOperationName('/* bulk */ insert into t values (1)'));
  AssertEquals('lowercase update', 'UPDATE',
    SqlObservedOperationName('  update t set a = 1'));
  AssertEquals('with stays empty', '',
    SqlObservedOperationName('with x as (select 1) select * from x'));
  AssertEquals('string literal first', '',
    SqlObservedOperationName('''select'''));
  AssertEquals('empty', '', SqlObservedOperationName(''));
  AssertEquals('no word', '', SqlObservedOperationName('((1))'));
  AssertEquals('quoted identifier', '',
    SqlObservedOperationName('"select"'));
end;

procedure TO3PoolObservationTests.TestAcquireGrantEvents;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  Conn: TSqlConnection;
  Args: TSqlParamArray;
  Last: TSqlPoolState;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := MakePool(Fake, 2, Obs);
      try
        AssertEquals('creation emits one snapshot', 1,
          Obs.PoolStateCount());
        Last := Obs.LastPoolState();
        AssertEquals('pool name', 'o3pool', Last.PoolName);
        AssertEquals('initial used', 0, Last.UsedSessions);
        AssertEquals('initial pending', 0, Last.PendingRequests);
        AssertEquals('initial revision', Int64(1), Last.Revision);
        AssertTrue('open at creation', not Last.Drained);
        Obs.Clear();
        Conn := Pool.Acquire(SqlNoDeadline());
        try
          AssertEquals('acquire plus lease start', 2,
            Obs.StartCount());
          AssertTrue('lease starts after the acquire',
            Obs.LastStart().Operation = sooPoolLease);
          AssertEquals('acquire finished on grant', 1,
            Obs.FinishCount());
          AssertTrue('acquire succeeded',
            Obs.LastResult().Outcome = sooSucceeded);
          AssertEquals('grant snapshot pair', 2,
            Obs.PoolStateCount());
          Last := Obs.LastPoolState();
          AssertEquals('one used after grant', 1,
            Last.UsedSessions);
          AssertEquals('no pending after grant', 0,
            Last.PendingRequests);
          AssertEquals('revision bumped', Int64(3), Last.Revision);
          AssertTrue('same pool id', Last.PoolId = Pool.PoolId());
          Args := ZeroParams();
          Conn.Exec('update t set a = 1', Args, SqlNoDeadline());
          AssertEquals('checkout exec emits one pair', 2,
            Obs.FinishCount());
          AssertEquals('exec op name', 'UPDATE',
            Obs.LastStart().OperationName);
        finally
          Conn.Free();
        end;
        AssertEquals('lease finishes on return', 3,
          Obs.FinishCount());
        AssertTrue('lease succeeded',
          Obs.LastResult().Outcome = sooSucceeded);
        Last := Obs.LastPoolState();
        AssertEquals('used back to zero', 0, Last.UsedSessions);
        AssertTrue('still open', not Last.Drained);
      finally
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO3PoolObservationTests.TestAcquireTimeout;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  Held: TSqlConnection;
  Op: TSqlOperation;
  Raised: Boolean;
  Last: TSqlPoolState;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := MakePool(Fake, 1, Obs);
      try
        Held := Pool.Acquire(SqlNoDeadline());
        try
          Obs.Clear();
          Op := SqlDeadline(MonotonicNowNs() + 100 *
            Int64(1000000));
          Raised := False;
          try
            Pool.Acquire(Op).Free();
          except
            on E: ESqlTimeoutError do
              Raised := True;
          end;
          AssertTrue('acquire times out when full', Raised);
          AssertEquals('timeout finishes the acquire', 1,
            Obs.FinishCount());
          AssertTrue('timeout outcome',
            Obs.LastResult().Outcome = sooTimedOut);
          AssertTrue('timeout waits on capacity',
            Obs.LastResult().PoolWaitTimedOut);
          Last := Obs.LastPoolState();
          AssertEquals('waiter restored', 0,
            Last.PendingRequests);
          AssertEquals('grant intact', 1, Last.UsedSessions);
        finally
          Held.Free();
        end;
        AssertEquals('budget intact', 1, Pool.ActiveSessions());
        Last := Obs.LastPoolState();
        AssertEquals('balanced after release', 0,
          Last.UsedSessions);
      finally
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO3PoolObservationTests.TestAcquireCancel;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  Threads: TThreadPool;
  Held, After: TSqlConnection;
  P: IPromise<TSqlConnection>;
  Raised: Boolean;
  V: TSqlConnection;
  AcquireF: TTaskFunc<TSqlConnection>;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := MakePool(Fake, 1, Obs);
      Threads := TThreadPool.Create(2, 0);
      try
        Held := Pool.Acquire(SqlNoDeadline());
        try
          GO3Pool := Pool;
          AcquireF := function: TSqlConnection
            begin
              Result := GO3Pool.Acquire(SqlNoDeadline());
            end;
          P := Submit<TSqlConnection>(Threads, AcquireF);
          AssertTrue('waiter parked', WaitWaiters3(Pool, 1, 10000));
          Obs.Clear();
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
          AssertEquals('cancel finishes the acquire', 1,
            Obs.FinishCount());
          AssertTrue('cancel outcome',
            Obs.LastResult().Outcome = sooCancelled);
          AssertTrue('cancel is not a capacity timeout',
            not Obs.LastResult().PoolWaitTimedOut);
          AssertEquals('no waiter left parked', 0,
            Pool.WaitingWaiters());
          AssertEquals('slot accounting intact', 1,
            Pool.ActiveSessions());
        finally
          Held.Free();
        end;
        After := Pool.Acquire(SqlNoDeadline());
        try
          AssertTrue('pool usable after cancel',
            After is TSqlConnection);
        finally
          After.Free();
        end;
      finally
        Threads.Shutdown();
        AssertTrue('threads drained',
          Threads.AwaitTermination(10000));
        Threads.Free();
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO3PoolObservationTests.TestCloseDuringPhysicalOpen;
var
  Gate: TGateConnector3;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  Threads: TThreadPool;
  P: IPromise<TSqlConnection>;
  Raised, ClosedKind: Boolean;
  V: TSqlConnection;
  AcquireF: TTaskFunc<TSqlConnection>;
  Last: TSqlPoolState;
begin
  Gate := TGateConnector3.Create(nil);
  try
    Gate.Gate := TSqlFakeGate.Create(False);
    try
      Obs := TSqlRecordingObserver.Create(False);
      try
        Pool := SqlCreateObservedPool(Gate, O3Opts(1), Obs,
          O3Target(), 'o3pool');
        Threads := TThreadPool.Create(2, 0);
        try
          GO3Pool := Pool;
          AcquireF := function: TSqlConnection
            begin
              Result := GO3Pool.Acquire(SqlNoDeadline());
            end;
          P := Submit<TSqlConnection>(Threads, AcquireF);
          Sleep(50);
          Pool.Close();
          Gate.Gate.Release();
          Raised := False;
          ClosedKind := False;
          try
            if P.GetWithin(10000, V) then
              V.Free();
          except
            on E: EPromiseFailed do
            begin
              Raised := Pos('Pool is closed', E.Message) >= 0;
              ClosedKind := Pos('ESqlStateError', E.Message) >= 0;
            end;
          end;
          AssertTrue('acquire during close raises closed', Raised);
          AssertTrue('closed kind preserved', ClosedKind);
          AssertEquals('failed acquire finishes once', 1,
            Obs.FinishCount());
          AssertTrue('failed outcome',
            Obs.LastResult().Outcome = sooFailed);
          AssertTrue('not a timeout',
            not Obs.LastResult().PoolWaitTimedOut);
          Last := Obs.LastPoolState();
          AssertEquals('no waiter left', 0, Last.PendingRequests);
          AssertEquals('used balanced', 0, Last.UsedSessions);
          AssertTrue('drained after close', Last.Drained);
          AssertEquals('racing session discarded', 0,
            Pool.ActiveSessions());
        finally
          Threads.Shutdown();
          AssertTrue('threads drained',
            Threads.AwaitTermination(10000));
          Threads.Free();
          Pool.Free();
        end;
      finally
        Obs.Free();
      end;
    finally
      Gate.Gate.Free();
    end;
  finally
    Gate.Free();
  end;
end;

procedure TO3PoolObservationTests.TestResetFailureRetires;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  C1, C2: TSqlConnection;
  Args: TSqlParamArray;
  Last: TSqlPoolState;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := MakePool(Fake, 1, Obs);
      try
        C1 := Pool.Acquire(SqlNoDeadline());
        Args := ZeroParams();
        C1.Exec('select 1', Args, SqlNoDeadline());
        Fake.LastSession().FailReset := FakeError('XX000',
          'reset boom', sdRetire);
        C1.Free();
        Last := Obs.LastPoolState();
        AssertEquals('failed reset retires the session', 0,
          Pool.IdleSessions());
        AssertEquals('used balanced', 0, Last.UsedSessions);
        AssertEquals('budget restored', 0, Pool.ActiveSessions());
        C2 := Pool.Acquire(SqlNoDeadline());
        try
          AssertEquals('a fresh session opens', 2,
            Fake.KindCount(fckOpen));
        finally
          C2.Free();
        end;
        AssertRevisionTracksSnapshots(Self, Obs);
      finally
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO3PoolObservationTests.TestCloseRetireDrain;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  Conn: TSqlConnection;
  Last: TSqlPoolState;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := MakePool(Fake, 1, Obs);
      try
        Conn := Pool.Acquire(SqlNoDeadline());
        Pool.Close();
        Pool.Close();
        Last := Obs.LastPoolState();
        AssertTrue('not drained with a checkout out', not
          Last.Drained);
        AssertEquals('checkout still counted', 1,
          Last.UsedSessions);
        Conn.Free();
        Conn := nil;
        Last := Obs.LastPoolState();
        AssertTrue('drained after return', Last.Drained);
        AssertEquals('balanced', 0, Last.UsedSessions);
        AssertTrue('drained wait passes',
          Pool.WaitDrained(SqlNoDeadline()));
        AssertRevisionTracksSnapshots(Self, Obs);
      finally
        if Conn <> nil then
          Conn.Free();
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO3PoolObservationTests.TestThrowingObserverAccounting;
var
  Fake: TSqlFakeConnector;
  Throwing: TSqlThrowingObserver;
  Pool: TSqlObservedPool;
  Conn: TSqlConnection;
  Args: TSqlParamArray;
  Rows: TSqlRowSet;
  Count: Int;
  Row: TSqlRow;
  Res: TSqlCommandResult;
  Tx: TSqlTransaction;
  TxOpts: TSqlTxOptions;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Throwing := TSqlThrowingObserver.Create();
    try
      Pool := SqlCreateObservedPool(Fake, O3Opts(1), Throwing,
        O3Target(), 'o3pool');
      try
        Fake.CursorColumns := FakeTwoColumns();
        Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
        Args := ZeroParams();
        Res := Pool.Exec('update t set a = 1', Args,
          SqlNoDeadline());
        AssertTrue('exec result intact', Res.HasRowsAffected);
        Rows := Pool.Query('select id, total from t', Args,
          SqlNoDeadline());
        try
          Count := 0;
          for Row in Rows do
          begin
            Count := Count + 1;
            Row.Free();
          end;
          AssertEquals('query streams', 2, Count);
        finally
          Rows.Free();
        end;
        Conn := Pool.Acquire(SqlNoDeadline());
        try
          TxOpts.Isolation := siDriverDefault;
          TxOpts.ReadOnly := False;
          Tx := Conn.BeginTransaction(TxOpts, SqlNoDeadline());
          try
            Tx.Exec('update t set a = 2', Args, SqlNoDeadline());
            Tx.Commit(SqlNoDeadline());
          finally
            Tx.Free();
          end;
          AssertTrue('pool usable under throwing observer',
            Conn is TSqlConnection);
        finally
          Conn.Free();
        end;
        AssertEquals('used balanced', 1, Pool.ActiveSessions());
        AssertEquals('idle balanced', 1, Pool.IdleSessions());
        AssertEquals('no waiters', 0, Pool.WaitingWaiters());
        Pool.Close();
        AssertTrue('drained wait passes',
          Pool.WaitDrained(SqlNoDeadline()));
      finally
        Pool.Free();
      end;
    finally
      Throwing.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO3PoolObservationTests.TestQueryOwnsCheckoutUntilSettlement;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
  Args: TSqlParamArray;
  Got: TSqlCursorResult;
  Last: TSqlPoolState;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := MakePool(Fake, 1, Obs);
      try
        Fake.CursorColumns := FakeTwoColumns();
        Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
        Args := ZeroParams();
        Obs.Clear();
        Rows := Pool.Query('select id, total from t', Args,
          SqlNoDeadline());
        try
          AssertEquals('query finishes at handoff', 1,
            Obs.FinishCount());
          AssertTrue('query succeeded',
            Obs.LastResult().Outcome = sooSucceeded);
          AssertEquals('checkout held at handoff', 1,
            Obs.LastPoolState().UsedSessions);
          AssertEquals('no cursor event yet', 0,
            Obs.CursorCount());
          Enum := Rows.GetEnumerator();
          try
            AssertTrue('first row', Enum.MoveNext());
            Enum.GetCurrent().Free();
            AssertEquals('checkout held mid-stream', 1,
              Obs.LastPoolState().UsedSessions);
            AssertEquals('still no cursor event', 0,
              Obs.CursorCount());
            AssertTrue('second row', Enum.MoveNext());
            Enum.GetCurrent().Free();
            AssertTrue('clean eof', not Enum.MoveNext());
          finally
            Enum.Free();
          end;
          AssertEquals('one terminal cursor event', 1,
            Obs.CursorCount());
          Got := Obs.LastCursorResult();
          AssertEquals('rows delivered', Int64(2),
            Got.RowsDelivered);
          AssertTrue('fully consumed', Got.FullyConsumed);
          AssertTrue('cursor succeeded',
            Got.Completion.Outcome = sooSucceeded);
          Last := Obs.LastPoolState();
          AssertEquals('checkout returned at settlement', 0,
            Last.UsedSessions);
          AssertEquals('revision tracks snapshots',
            Int64(1 + Obs.PoolStateCount()),
            Obs.LastPoolState().Revision);
        finally
          Rows.Free();
        end;
      finally
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO3PoolObservationTests.TestEarlyCloseTerminal;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
  Args: TSqlParamArray;
  Got: TSqlCursorResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := MakePool(Fake, 1, Obs);
      try
        Fake.CursorColumns := FakeTwoColumns();
        Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
        Args := ZeroParams();
        Rows := Pool.Query('select id, total from t', Args,
          SqlNoDeadline());
        try
          Enum := Rows.GetEnumerator();
          try
            AssertTrue('first row', Enum.MoveNext());
            Enum.GetCurrent().Free();
          finally
            Enum.Free();
          end;
          Rows.Close();
          AssertEquals('one terminal cursor event', 1,
            Obs.CursorCount());
          Got := Obs.LastCursorResult();
          AssertEquals('partial rows delivered', Int64(1),
            Got.RowsDelivered);
          AssertTrue('not fully consumed', not Got.FullyConsumed);
          AssertTrue('close is not a failure',
            Got.Completion.Outcome = sooSucceeded);
          AssertEquals('checkout returned', 0,
            Obs.LastPoolState().UsedSessions);
        finally
          Rows.Free();
        end;
      finally
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO3PoolObservationTests.TestCheckoutQueryReusableAfterClose;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  Conn: TSqlConnection;
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
  Args: TSqlParamArray;
  Res: TSqlCommandResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := MakePool(Fake, 1, Obs);
      try
        Fake.CursorColumns := FakeTwoColumns();
        Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
        Conn := Pool.Acquire(SqlNoDeadline());
        try
          Args := ZeroParams();
          Rows := Conn.Query('select id from t', Args,
            SqlNoDeadline());
          try
            Enum := Rows.GetEnumerator();
            try
              while Enum.MoveNext() do
                Enum.GetCurrent().Free();
            finally
              Enum.Free();
            end;
          finally
            Rows.Free();
          end;
          AssertEquals('checkout still held', 1,
            Obs.LastPoolState().UsedSessions);
          Res := Conn.Exec('update t set a = 1', Args,
            SqlNoDeadline());
          AssertTrue('checkout reusable after cursor', Res.HasRowsAffected);
          AssertEquals('acquire plus query plus exec', 3,
            Obs.FinishCount());
        finally
          Conn.Free();
        end;
        AssertEquals('balanced', 0,
          Obs.LastPoolState().UsedSessions);
      finally
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO3PoolObservationTests.TestFetchFailureTerminal;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
  Args: TSqlParamArray;
  Raised: Boolean;
  Got: TSqlCursorResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := MakePool(Fake, 1, Obs);
      try
        Fake.CursorColumns := FakeTwoColumns();
        Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
        Args := ZeroParams();
        Rows := Pool.Query('select id from t', Args,
          SqlNoDeadline());
        Fake.LastSession().FailFetchAt := 0;
        Fake.LastSession().FailFetchError := FakeError('XX000',
          'fetch boom', sdRetire);
        Raised := False;
        try
          try
            Enum := Rows.GetEnumerator();
            try
              while Enum.MoveNext() do
                Enum.GetCurrent().Free();
            finally
              Enum.Free();
            end;
          finally
            Rows.Free();
          end;
        except
          on E: ESqlError do
            Raised := True;
        end;
        AssertTrue('fetch failure surfaces', Raised);
        AssertEquals('one terminal cursor event', 1,
          Obs.CursorCount());
        Got := Obs.LastCursorResult();
        AssertTrue('cursor failed',
          Got.Completion.Outcome = sooFailed);
        AssertTrue('not consumed', not Got.FullyConsumed);
        AssertEquals('checkout settled', 0,
          Obs.LastPoolState().UsedSessions);
        AssertEquals('session retired', 0, Pool.ActiveSessions());
      finally
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO3PoolObservationTests.TestPreparedStatementReplay;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  Conn: TSqlConnection;
  Stmt: TSqlStatement;
  Res: TSqlCommandResult;
  Before: Int;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := MakePool(Fake, 2, Obs);
      try
        Stmt := Pool.Prepare('update t set a = :a where id = :id');
        try
          Stmt.Bind('a', Int64(7));
          Stmt.Bind('id', Int64(1));
          Before := Fake.KindCount(fckExec);
          Obs.Clear();
          Res := Stmt.Exec(SqlNoDeadline());
          AssertTrue('prepared exec known', Res.HasRowsAffected);
          AssertEquals('exec reaches the driver', Before + 1,
            Fake.KindCount(fckExec));
          AssertEquals('exec plus implicit lease pair', 2,
            Obs.FinishCount());
          AssertTrue('exec succeeded',
            Obs.LastResult().Outcome = sooSucceeded);
          AssertEquals('implicit checkout returned', 0,
            Obs.LastPoolState().UsedSessions);
        finally
          Stmt.Free();
        end;
        Conn := Pool.Acquire(SqlNoDeadline());
        try
          Stmt := Conn.Prepare('select * from t where id = :id');
          try
            Stmt.Bind(0, SqlInt64(2));
            Before := Fake.KindCount(fckExec);
            Obs.Clear();
            Res := Stmt.Exec(SqlNoDeadline());
            AssertTrue('positional replay works',
              Res.HasRowsAffected);
            AssertEquals('positional exec reaches driver',
              Before + 1, Fake.KindCount(fckExec));
            AssertEquals('checkout exec emits one pair', 1,
              Obs.FinishCount());
            AssertEquals('exec op name', 'SELECT',
              Obs.LastStart().OperationName);
          finally
            Stmt.Free();
          end;
        finally
          Conn.Free();
        end;
      finally
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO3PoolObservationTests.TestBatchReplay;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  Conn: TSqlConnection;
  Batch: TBatchStatement;
  Results: TSqlCommandResults;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := MakePool(Fake, 1, Obs);
      try
        Batch := Pool.PrepareBatch('update t set a = :a');
        try
          Batch.Bind('a', Int64(1));
          Batch.AddBatch();
          Batch.Bind('a', Int64(2));
          Batch.AddBatch();
          AssertEquals('two entries queued', 2,
            Batch.QueuedCount());
          Obs.Clear();
          Results := Batch.Exec(SqlNoDeadline());
          try
            AssertEquals('both entries ran', 2, Results.Count);
          finally
            Results.Free();
          end;
          AssertEquals('batch plus implicit lease pair', 2,
            Obs.FinishCount());
          AssertTrue('batch succeeded',
            Obs.LastResult().Outcome = sooSucceeded);
          AssertEquals('implicit checkout returned', 0,
            Obs.LastPoolState().UsedSessions);
        finally
          Batch.Free();
        end;
        Conn := Pool.Acquire(SqlNoDeadline());
        try
          Batch := Conn.PrepareBatch('update t set a = :a');
          try
            Batch.Bind('a', Int64(3));
            Batch.AddBatch();
            Batch.Bind('a', Int64(4));
            Batch.AddBatch();
            Obs.Clear();
            Results := Batch.Exec(SqlNoDeadline());
            try
              AssertEquals('checkout batch ran', 2,
                Results.Count);
            finally
              Results.Free();
            end;
            AssertEquals('checkout batch emits one pair', 1,
              Obs.FinishCount());
            AssertTrue('checkout batch succeeded',
              Obs.LastResult().Outcome = sooSucceeded);
            AssertEquals('batch size recorded', 2,
              Obs.LastStart().BatchSize);
          finally
            Batch.Free();
          end;
        finally
          Conn.Free();
        end;
      finally
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO3PoolObservationTests.TestTransactionWiring;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  Conn: TSqlConnection;
  Tx: TSqlTransaction;
  TxOpts: TSqlTxOptions;
  Args: TSqlParamArray;
  CommitOps, RollbackOps: Int;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := MakePool(Fake, 1, Obs);
      try
        Conn := Pool.Acquire(SqlNoDeadline());
        try
          Args := ZeroParams();
          TxOpts.Isolation := siDriverDefault;
          TxOpts.ReadOnly := False;
          Tx := Conn.BeginTransaction(TxOpts, SqlNoDeadline());
          try
            AssertEquals('acquire plus begin', 2,
              Obs.FinishCount());
            AssertTrue('begin op kind',
              Obs.LastStart().Operation = sooBeginTransaction);
            Tx.Exec('update t set a = 1', Args, SqlNoDeadline());
            Tx.Commit(SqlNoDeadline());
          finally
            Tx.Free();
          end;
          CommitOps := 0;
          RollbackOps := 0;
          if Obs.LastStart().Operation = sooCommit then
            CommitOps := 1;
          AssertEquals('commit observed', 1, CommitOps);
          AssertEquals('acquire begin exec commit', 4,
            Obs.FinishCount());
          Tx := Conn.BeginTransaction(TxOpts, SqlNoDeadline());
          try
            Tx.Exec('update t set a = 2', Args, SqlNoDeadline());
            Tx.Rollback(SqlNoDeadline());
          finally
            Tx.Free();
          end;
          if Obs.LastStart().Operation = sooRollback then
            RollbackOps := 1;
          AssertEquals('rollback observed', 1, RollbackOps);
          AssertEquals('plus begin exec rollback', 7,
            Obs.FinishCount());
          AssertTrue('tx ran on the fake',
            Fake.KindCount(fckBegin) = 2);
          AssertEquals('balanced', 1,
            Obs.LastPoolState().UsedSessions);
        finally
          Conn.Free();
        end;
        AssertEquals('balanced after close', 0,
          Obs.LastPoolState().UsedSessions);
      finally
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

{ A lost or cancelled commit acknowledgement retires the session
  and closes the checkout, so each half of this test drains its own
  checkout and the next half acquires fresh. }
procedure TO3PoolObservationTests.TestCommitUnknownOutcome;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  Conn: TSqlConnection;
  Tx: TSqlTransaction;
  TxOpts: TSqlTxOptions;
  Args: TSqlParamArray;
  Raised, UnknownAck, CancelUnknown: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := MakePool(Fake, 1, Obs);
      try
        Args := ZeroParams();
        TxOpts.Isolation := siDriverDefault;
        TxOpts.ReadOnly := False;
        Conn := Pool.Acquire(SqlNoDeadline());
        try
          Tx := Conn.BeginTransaction(TxOpts, SqlNoDeadline());
          try
            Fake.LastSession().LoseCommitAck := True;
            Raised := False;
            try
              Tx.Commit(SqlNoDeadline());
            except
              on E: ESqlUnknownOutcomeError do
                Raised := True;
            end;
            AssertTrue('lost ack surfaces', Raised);
            AssertTrue('tx unknown',
              Tx.State = stUnknown);
            UnknownAck := Obs.LastResult().OutcomeUnknown;
            AssertTrue('observed outcome unknown', UnknownAck);
            AssertTrue('commit failed',
              Obs.LastResult().Outcome = sooFailed);
          finally
            Tx.Free();
          end;
        finally
          Conn.Free();
          Conn := nil;
        end;
        AssertEquals('retired after unknown', 0,
          Obs.LastPoolState().UsedSessions);
        Conn := Pool.Acquire(SqlNoDeadline());
        try
          Tx := Conn.BeginTransaction(TxOpts, SqlNoDeadline());
          try
            Fake.LastSession().LoseCommitAckToCancel := True;
            Raised := False;
            try
              Tx.Commit(SqlNoDeadline());
            except
              on E: EFiberCancelled do
                Raised := True;
            end;
            AssertTrue('cancelled commit surfaces', Raised);
            CancelUnknown := Obs.LastResult().OutcomeUnknown;
            AssertTrue('cancelled commit is unknown',
              CancelUnknown);
            AssertTrue('cancel outcome',
              Obs.LastResult().Outcome = sooCancelled);
          finally
            Tx.Free();
          end;
        finally
          Conn.Free();
          Conn := nil;
        end;
        AssertEquals('balanced', 0,
          Obs.LastPoolState().UsedSessions);
      finally
        if Conn <> nil then
          Conn.Free();
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO3PoolObservationTests.TestCheckoutExecFailure;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  Conn, After: TSqlConnection;
  Args: TSqlParamArray;
  Raised: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := MakePool(Fake, 1, Obs);
      try
        Conn := Pool.Acquire(SqlNoDeadline());
        Fake.LastSession().FailAfterExec := FakeError('XX000',
          'exec boom', sdRetire);
        Args := ZeroParams();
        Raised := False;
        try
          Conn.Exec('update t set a = 1', Args, SqlNoDeadline());
        except
          on E: ESqlError do
            Raised := True;
        end;
        AssertTrue('exec failure surfaces', Raised);
        AssertTrue('exec failed',
          Obs.LastResult().Outcome = sooFailed);
        Conn.Free();
        AssertTrue('lease failed after faulted checkout',
          Obs.LastResult().Outcome = sooFailed);
        AssertEquals('session retired', 0, Pool.ActiveSessions());
        After := Pool.Acquire(SqlNoDeadline());
        try
          AssertTrue('pool usable after retire',
            After is TSqlConnection);
        finally
          After.Free();
        end;
        AssertEquals('balanced', 0,
          Obs.LastPoolState().UsedSessions);
      finally
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO3PoolObservationTests.TestRevisionOrderingAndBalance;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  C1, C2: TSqlConnection;
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
  Args: TSqlParamArray;
  Last: TSqlPoolState;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := MakePool(Fake, 2, Obs);
      try
        Fake.CursorColumns := FakeTwoColumns();
        Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
        Args := ZeroParams();
        Pool.Exec('update t set a = 1', Args, SqlNoDeadline());
        Rows := Pool.Query('select id from t', Args,
          SqlNoDeadline());
        try
          Enum := Rows.GetEnumerator();
          try
            while Enum.MoveNext() do
              Enum.GetCurrent().Free();
          finally
            Enum.Free();
          end;
        finally
          Rows.Free();
        end;
        C1 := Pool.Acquire(SqlNoDeadline());
        C2 := Pool.Acquire(SqlNoDeadline());
        C1.Free();
        C1 := nil;
        C2.Free();
        C2 := nil;
        Last := Obs.LastPoolState();
        AssertEquals('used balanced', 0, Last.UsedSessions);
        AssertEquals('pending balanced', 0, Last.PendingRequests);
        AssertEquals('idle mirrors inner', Pool.WrappedPool.IdleSessions(),
          Last.IdleSessions);
        AssertTrue('pool still open', not Last.Drained);
        AssertTrue('pool id stable',
          Last.PoolId = Pool.PoolId());
        AssertRevisionTracksSnapshots(Self, Obs);
        Pool.Close();
        Last := Obs.LastPoolState();
        AssertTrue('drained after close', Last.Drained);
        AssertTrue('drained wait passes',
          Pool.WaitDrained(SqlNoDeadline()));
      finally
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

initialization
  RegisterTest(TO3PoolObservationTests);
end.
