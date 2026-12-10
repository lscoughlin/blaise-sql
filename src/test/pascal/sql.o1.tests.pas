{ blaise-sql — observability contract tests.

  Covers the Sql.Observability contract revision, the default observer
  callbacks, the factory nil-observer rejection, forwarding through
  the observed wrappers onto a scripted fake driver, the observed-only
  dispatch helper (nil-state completion, observer/state lifetime,
  exactly-once completion, callback exception isolation), the error
  mapping, and the recording/throwing fixtures the other observability suites
  reuse. The suite self-registers during initialization; this
  unit self-registers and is pulled in once the test suite lists it in
  Test.Registry. }

unit Sql.O1.Tests;

interface

uses
  async.fibers, blaise.testing, Sql.Client, Sql.Driver, Sql.Observability,
  Sql.Pool, Sql.Test.Driver, Sql.Types, SysUtils;

type
  { Over-long error class name (> 64 characters) to prove ErrorType
    bounding. The suite asserts the recorded type is exactly the first
    64 characters. }
  TO1VeryLongObserverErrorTypeBoundingProbeClassName0123456789ABCDEFGHIJ =
    class(ESqlError);

  { In-library derived observer: proves virtual dispatch reaches an
    external-style subclass through the base contract. }
  TO1DerivedObserver = class(TSqlObserver)
  public
    StartedCalls: Int;
    FinishedCalls: Int;
    SeenState: TSqlObserverState;
    function OperationStarted(const AStart: TSqlObservationStart):
      TSqlObserverState; override;
    procedure OperationFinished(const AStart: TSqlObservationStart;
      const AResult: TSqlObservationResult;
      AState: TSqlObserverState); override;
  end;

  TO1ObservabilityTests = class(TTestCase)
  published
    procedure TestContractRevision;
    procedure TestDefaultObserverCallbacks;
    procedure TestRecordRoundTrip;
    procedure TestFactoriesRejectNilObserver;
    procedure TestObservedConnectionForwarding;
    procedure TestObservedPoolForwarding;
    procedure TestNilStateStillCompletes;
    procedure TestObserverRetainedPastFactoryScope;
    procedure TestExactlyOnceCompletion;
    procedure TestAbandonedScopeAutoCompletesUnknown;
    procedure TestStatePairedToFinish;
    procedure TestBodyFailureStillCompletes;
    procedure TestDerivedObserverDispatch;
    procedure TestThrowingObserverIsolated;
    procedure TestErrorResultMapping;
    procedure TestSqlStateValidation;
    procedure TestErrorTypeBounding;
    procedure TestCursorAndPoolStateEmission;
  end;

implementation

function O1Target: TSqlObservationTarget;
begin
  Result.SystemName := 'postgresql';
  Result.Namespace := 'o1';
  Result.ServerAddress := '127.0.0.1';
  Result.ServerPort := 5432;
end;

function O1Start: TSqlObservationStart;
begin
  Result := SqlObservationStart(sooExec, O1Target(), 'o1pool',
    'exec', 0);
end;

function ZeroParams: TSqlParamArray;
begin
  SetLength(Result, 0);
end;

{ Base-typed routing for overload-group members: CreateCommandSet is
  first declared on TSqlCommands, so calls route through the base
  static type on the pinned compiler. }
function AsCommands(const DB: TSqlCommands): TSqlCommands;
begin
  Result := DB;
end;

function PoolOpts(AMax: Int): TSqlPoolOptions;
begin
  Result := SqlDefaultPoolOptions();
  Result.MaxSessions := AMax;
end;

{ Build an observed pool whose observer local dies with this function:
  only ARC retention by the pool keeps it reachable. }
function MakeObservedPool(AFake: TSqlFakeConnector): TSqlObservedPool;
var
  OwnObserver: TSqlRecordingObserver;
begin
  OwnObserver := TSqlRecordingObserver.Create(False);
  Result := SqlCreateObservedPool(AFake, PoolOpts(2), OwnObserver,
    O1Target(), 'retain');
end;

{ TO1DerivedObserver }

function TO1DerivedObserver.OperationStarted(
  const AStart: TSqlObservationStart): TSqlObserverState;
begin
  StartedCalls := StartedCalls + 1;
  Result := TSqlObserverState.Create();
  SeenState := Result;
end;

procedure TO1DerivedObserver.OperationFinished(
  const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult;
  AState: TSqlObserverState);
begin
  FinishedCalls := FinishedCalls + 1;
  SeenState := AState;
end;

{ TO1ObservabilityTests }

procedure TO1ObservabilityTests.TestContractRevision;
begin
  AssertEquals('POST-O1 contract revision', 1,
    SqlObservabilityContractRevision());
end;

procedure TO1ObservabilityTests.TestDefaultObserverCallbacks;
var
  Obs: TSqlObserver;
  State: TSqlObserverState;
  Start: TSqlObservationStart;
  Res: TSqlObservationResult;
  CRes: TSqlCursorResult;
  PState: TSqlPoolState;
begin
  Obs := TSqlObserver.Create();
  try
    Start := O1Start();
    State := Obs.OperationStarted(Start);
    AssertTrue('default start returns nil', State = nil);
    Res := SqlOkResult(1, 2);
    Obs.OperationFinished(Start, Res, nil);
    CRes.Completion := Res;
    CRes.RowsDelivered := 0;
    CRes.FullyConsumed := False;
    Obs.CursorFinished(Start, CRes, nil);
    PState.Revision := 0;
    PState.Drained := False;
    Obs.PoolStateChanged(PState);
  finally
    Obs.Free();
  end;
end;

procedure TO1ObservabilityTests.TestRecordRoundTrip;
var
  Target: TSqlObservationTarget;
  Start: TSqlObservationStart;
  Res: TSqlObservationResult;
  CRes: TSqlCursorResult;
  PState: TSqlPoolState;
begin
  Target := O1Target();
  Start.Operation := sooBatch;
  Start.Target := Target;
  Start.PoolName := 'p';
  Start.StartedNs := Int64(123456789);
  Start.OperationName := 'batch-exec';
  Start.BatchSize := 7;
  AssertTrue('start op', Start.Operation = sooBatch);
  AssertEquals('start system', 'postgresql', Start.Target.SystemName);
  AssertEquals('start ns', 'o1', Start.Target.Namespace);
  AssertEquals('start addr', '127.0.0.1',
    Start.Target.ServerAddress);
  AssertEquals('start port', 5432, Start.Target.ServerPort);
  AssertEquals('start pool', 'p', Start.PoolName);
  AssertEquals('start stamp', Int64(123456789), Start.StartedNs);
  AssertEquals('start name', 'batch-exec', Start.OperationName);
  AssertEquals('start batch', 7, Start.BatchSize);
  Res.Outcome := sooTimedOut;
  Res.ElapsedNs := Int64(99);
  Res.ErrorType := 'ESqlTimeoutError';
  Res.SqlState := '';
  Res.OutcomeUnknown := False;
  Res.RowsAffected := -1;
  Res.PoolWaitTimedOut := True;
  AssertTrue('result outcome', Res.Outcome = sooTimedOut);
  AssertEquals('result elapsed', Int64(99), Res.ElapsedNs);
  AssertTrue('result wait flag', Res.PoolWaitTimedOut);
  AssertEquals('result rows', Int64(-1), Res.RowsAffected);
  CRes.Completion := Res;
  CRes.RowsDelivered := Int64(4);
  CRes.FullyConsumed := True;
  AssertEquals('cursor rows', Int64(4), CRes.RowsDelivered);
  AssertTrue('cursor consumed', CRes.FullyConsumed);
  PState.Target := Target;
  PState.PoolName := 'p';
  PState.PoolId := Int64(11);
  PState.Revision := Int64(12);
  PState.MaxSessions := 2;
  PState.IdleSessions := 1;
  PState.UsedSessions := 1;
  PState.PendingRequests := 0;
  PState.Drained := False;
  AssertEquals('pool revision', Int64(12), PState.Revision);
  AssertEquals('pool idle', 1, PState.IdleSessions);
  AssertTrue('pool open', not PState.Drained);
end;

procedure TO1ObservabilityTests.TestFactoriesRejectNilObserver;
var
  Fake: TSqlFakeConnector;
  RejectedConnect, RejectedPool: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    RejectedConnect := False;
    try
      SqlConnectObserved(Fake, SqlNoDeadline(), nil, O1Target());
    except
      on E: ESqlError do
        RejectedConnect := E is ESqlBindingError;
    end;
    AssertTrue('observed connect rejects nil observer',
      RejectedConnect);
    RejectedPool := False;
    try
      SqlCreateObservedPool(Fake, PoolOpts(1), nil, O1Target(),
        'o1');
    except
      on E: ESqlError do
        RejectedPool := E is ESqlBindingError;
    end;
    AssertTrue('observed pool factory rejects nil observer',
      RejectedPool);
  finally
    Fake.Free();
  end;
end;

procedure TO1ObservabilityTests.TestObservedConnectionForwarding;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Args: TSqlParamArray;
  R: TSqlCommandResult;
  Rows: TSqlRowSet;
  Row: TSqlRow;
  N: Int;
  Sets: TSqlCommandSet;
  BeforeExec, BeforeCursor: Int;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Conn := SqlConnectObserved(Fake, SqlNoDeadline(), Obs,
        O1Target());
      try
        AssertTrue('observed handle is a connection',
          Conn is TSqlConnection);
        AssertTrue('observed handle keeps its shape',
          Conn is TSqlObservedConnection);
        BeforeExec := Fake.KindCount(fckExec);
        Args := ZeroParams();
        R := Conn.Exec('SELECT 1', Args, SqlNoDeadline());
        AssertEquals('exec reaches the driver', BeforeExec + 1,
          Fake.KindCount(fckExec));
        BeforeCursor := Fake.KindCount(fckOpenCursor);
        Rows := Conn.Query('SELECT 1', Args, SqlNoDeadline());
        try
          N := 0;
          for Row in Rows do
          begin
            N := N + 1;
            Row.Free();
          end;
          AssertEquals('fake cursor is empty', 0, N);
        finally
          Rows.Free();
        end;
        AssertEquals('query reaches the driver', BeforeCursor + 1,
          Fake.KindCount(fckOpenCursor));
        Sets := AsCommands(Conn).CreateCommandSet();
        AssertTrue('command set forwards', Sets <> nil);
        Sets.Free();
      finally
        Conn.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO1ObservabilityTests.TestObservedPoolForwarding;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Pool: TSqlObservedPool;
  Conn: TSqlConnection;
  Args: TSqlParamArray;
  Sets: TSqlCommandSet;
  Opts: TSqlPoolOptions;
  CheckoutRes: TSqlCommandResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Pool := SqlCreateObservedPool(Fake, PoolOpts(2), Obs,
        O1Target(), 'o1pool');
      try
        AssertTrue('observed pool is commands',
          Pool is TSqlCommands);
        AssertEquals('pool name', 'o1pool', Pool.PoolName);
        AssertTrue('pool keeps observer',
          Pool.Observer() = Obs);
        Opts := Pool.Options();
        AssertEquals('options forward', 2, Opts.MaxSessions);
        AssertTrue('pattern forwards',
          Pool.DefaultPattern() = ColonPrefix);
        Conn := Pool.Acquire(SqlNoDeadline());
        try
          Args := ZeroParams();
          CheckoutRes := Conn.Exec('SELECT 1', Args,
            SqlNoDeadline());
          AssertEquals('checkout exec reaches the driver', 1,
            Fake.KindCount(fckExec));
          AssertTrue('fake reports affected rows',
            CheckoutRes.HasRowsAffected);
          AssertEquals('fake affected count', Int64(1),
            CheckoutRes.RowsAffected);
        finally
          Conn.Free();
        end;
        AssertEquals('active matches inner',
          Pool.WrappedPool.ActiveSessions(),
          Pool.ActiveSessions());
        AssertEquals('idle matches inner',
          Pool.WrappedPool.IdleSessions(),
          Pool.IdleSessions());
        AssertEquals('waiters match inner',
          Pool.WrappedPool.WaitingWaiters(),
          Pool.WaitingWaiters());
        Sets := AsCommands(Pool).CreateCommandSet();
        AssertTrue('pool command set forwards', Sets <> nil);
        Sets.Free();
        Pool.Close();
        AssertTrue('drained after close',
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

procedure TO1ObservabilityTests.TestNilStateStillCompletes;
var
  Obs: TSqlRecordingObserver;
  Scope: TSqlObservedScope;
begin
  Obs := TSqlRecordingObserver.Create(True);
  try
    AssertTrue('nil-state mode', Obs.ReturnNilState);
    Scope := TSqlObservedScope.Create(Obs, O1Start());
    try
      AssertTrue('nil start yields nil state',
        Scope.ObserverState() = nil);
      Scope.Finish(SqlOkResult(0, 1));
    finally
      Scope.Free();
    end;
    AssertEquals('completion runs on nil state', 1,
      Obs.FinishCount());
    AssertTrue('finish sees nil state',
      Obs.FinishState(0) = nil);
  finally
    Obs.Free();
  end;
end;

procedure TO1ObservabilityTests.TestObserverRetainedPastFactoryScope;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlObservedPool;
  Scope: TSqlObservedScope;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Pool := MakeObservedPool(Fake);
    try
      AssertTrue('observer retained past factory scope',
        Pool.Observer() <> nil);
      AssertTrue('retained fixture shape',
        Pool.Observer() is TSqlRecordingObserver);
      Scope := TSqlObservedScope.Create(Pool.Observer(), O1Start());
      try
        Scope.Finish(SqlOkResult(1, 1));
      finally
        Scope.Free();
      end;
      AssertEquals('events flow through retained observer', 1,
        TSqlRecordingObserver(Pool.Observer()).FinishCount());
    finally
      Pool.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO1ObservabilityTests.TestExactlyOnceCompletion;
var
  Obs: TSqlRecordingObserver;
  Scope: TSqlObservedScope;
  Got: TSqlObservationResult;
begin
  Obs := TSqlRecordingObserver.Create(False);
  try
    Scope := TSqlObservedScope.Create(Obs, O1Start());
    try
      Scope.Finish(SqlOkResult(3, 4));
      AssertTrue('finished flag', Scope.Finished());
      Scope.Finish(SqlOkResult(3, 4));
    finally
      Scope.Free();
    end;
    AssertEquals('double finish emits once', 1,
      Obs.FinishCount());
    Got := Obs.LastResult();
    AssertEquals('first result wins', Int64(3), Got.RowsAffected);
  finally
    Obs.Free();
  end;
end;

procedure TO1ObservabilityTests.TestAbandonedScopeAutoCompletesUnknown;
var
  Obs: TSqlRecordingObserver;
  Scope: TSqlObservedScope;
  Got: TSqlObservationResult;
begin
  Obs := TSqlRecordingObserver.Create(False);
  try
    Scope := TSqlObservedScope.Create(Obs, O1Start());
    Scope.Free();
    AssertEquals('abandoned scope finishes once', 1,
      Obs.FinishCount());
    Got := Obs.LastResult();
    AssertTrue('abandoned outcome is unknown',
      Got.OutcomeUnknown);
    AssertEquals('abandoned error type', 'TSqlObservedScope',
      Got.ErrorType);
    AssertEquals('abandoned rows unavailable', Int64(-1),
      Got.RowsAffected);
  finally
    Obs.Free();
  end;
end;

procedure TO1ObservabilityTests.TestStatePairedToFinish;
var
  Obs: TSqlRecordingObserver;
  Scope: TSqlObservedScope;
  First: TSqlObserverState;
begin
  Obs := TSqlRecordingObserver.Create(False);
  try
    Scope := TSqlObservedScope.Create(Obs, O1Start());
    try
      First := Scope.ObserverState();
      AssertTrue('start state is live', First <> nil);
      Scope.Finish(SqlOkResult(0, 0));
      AssertTrue('finish receives the start state',
        Obs.FinishState(0) = First);
      AssertTrue('recorded start matches',
        Obs.StartState(0) = First);
    finally
      Scope.Free();
    end;
  finally
    Obs.Free();
  end;
end;

{ A raising execution body still closes its scope exactly once with
  the mapped error: the failed completion reaches the observer and the
  original error class, SQLSTATE and outcome survive. }
procedure TO1ObservabilityTests.TestBodyFailureStillCompletes;
var
  Obs: TSqlRecordingObserver;
  Scope: TSqlObservedScope;
  Got: TSqlObservationResult;
begin
  Obs := TSqlRecordingObserver.Create(False);
  try
    Scope := TSqlObservedScope.Create(Obs, O1Start());
    try
      try
        raise ESqlError.Create('bad row', 'fake', 'exec',
          '23505', 0, sdRetire);
      except
        on E: ESqlError do
          Scope.Finish(SqlErrorResult(E, 9, False));
      end;
      AssertTrue('finished after body failure', Scope.Finished());
    finally
      Scope.Free();
    end;
    AssertEquals('body failure emits once', 1,
      Obs.FinishCount());
    Got := Obs.LastResult();
    AssertTrue('body failure outcome', Got.Outcome = sooFailed);
    AssertEquals('body error type', 'ESqlError', Got.ErrorType);
    AssertEquals('body sqlstate', '23505', Got.SqlState);
    AssertEquals('body rows unavailable', Int64(-1),
      Got.RowsAffected);
  finally
    Obs.Free();
  end;
end;

procedure TO1ObservabilityTests.TestDerivedObserverDispatch;
var
  Obs: TO1DerivedObserver;
  Scope: TSqlObservedScope;
begin
  Obs := TO1DerivedObserver.Create();
  try
    Scope := TSqlObservedScope.Create(Obs, O1Start());
    try
      AssertEquals('derived start dispatched', 1, Obs.StartedCalls);
      Scope.Finish(SqlOkResult(0, 0));
    finally
      Scope.Free();
    end;
    AssertEquals('derived finish dispatched', 1, Obs.FinishedCalls);
    AssertTrue('derived state paired',
      Obs.SeenState <> nil);
  finally
    Obs.Free();
  end;
end;

procedure TO1ObservabilityTests.TestThrowingObserverIsolated;
var
  Obs: TSqlThrowingObserver;
  Scope: TSqlObservedScope;
  Start: TSqlObservationStart;
  CRes: TSqlCursorResult;
  PState: TSqlPoolState;
begin
  Obs := TSqlThrowingObserver.Create();
  try
    Start := O1Start();
    Scope := TSqlObservedScope.Create(Obs, Start);
    try
      AssertTrue('throwing start yields nil state',
        Scope.ObserverState() = nil);
      Scope.Finish(SqlOkResult(1, 2));
      AssertTrue('throwing finish is swallowed', Scope.Finished());
    finally
      Scope.Free();
    end;
    CRes.Completion := SqlOkResult(1, 1);
    CRes.RowsDelivered := Int64(1);
    CRes.FullyConsumed := True;
    SqlEmitCursor(Obs, Start, CRes, nil);
    PState.PoolName := 'o1pool';
    PState.Revision := Int64(1);
    SqlEmitPoolState(Obs, PState);
  finally
    Obs.Free();
  end;
end;

procedure TO1ObservabilityTests.TestErrorResultMapping;
var
  E: Exception;
  R: TSqlObservationResult;
begin
  E := ESqlError.Create('bad row', 'fake', 'exec', '23505', 0,
    sdRetire);
  try
    R := SqlErrorResult(E, 5, False);
    AssertTrue('generic failure', R.Outcome = sooFailed);
    AssertEquals('error type', 'ESqlError', R.ErrorType);
    AssertEquals('sqlstate kept', '23505', R.SqlState);
    AssertTrue('known outcome', not R.OutcomeUnknown);
    AssertEquals('rows unavailable', Int64(-1), R.RowsAffected);
    AssertTrue('no pool wait flag', not R.PoolWaitTimedOut);
    AssertEquals('elapsed passes through', Int64(5),
      R.ElapsedNs);
  finally
    E.Free();
  end;
  E := ESqlTimeoutError.Create('timed out', 'fake', 'acquire', '',
    0, sdUsable);
  try
    R := SqlErrorResult(E, 6, True);
    AssertTrue('timeout outcome', R.Outcome = sooTimedOut);
    AssertTrue('pool wait flag set', R.PoolWaitTimedOut);
  finally
    E.Free();
  end;
  E := EFiberCancelled.Create('cancelled');
  try
    R := SqlErrorResult(E, 7, False);
    AssertTrue('cancel outcome', R.Outcome = sooCancelled);
    AssertTrue('cancel is known', not R.OutcomeUnknown);
  finally
    E.Free();
  end;
  E := ESqlUnknownOutcomeError.Create('lost ack', 'fake', 'commit',
    '', 0, sdUnknown);
  try
    R := SqlErrorResult(E, 8, False);
    AssertTrue('unknown-outcome failure',
      R.Outcome = sooFailed);
    AssertTrue('unknown flag set', R.OutcomeUnknown);
  finally
    E.Free();
  end;
end;

procedure TO1ObservabilityTests.TestSqlStateValidation;
begin
  AssertEquals('valid state kept', '23505',
    SqlValidatedSqlState('23505'));
  AssertEquals('empty rejected', '',
    SqlValidatedSqlState(''));
  AssertEquals('short rejected', '',
    SqlValidatedSqlState('230'));
  AssertEquals('long rejected', '',
    SqlValidatedSqlState('235051'));
  AssertEquals('punctuation rejected', '',
    SqlValidatedSqlState('23!05'));
  AssertEquals('space rejected', '',
    SqlValidatedSqlState('23 05'));
end;

procedure TO1ObservabilityTests.TestErrorTypeBounding;
var
  E: TO1VeryLongObserverErrorTypeBoundingProbeClassName0123456789ABCDEFGHIJ;
  Bounded: string;
begin
  AssertTrue('probe name exceeds the bound',
    Length('TO1VeryLongObserverErrorTypeBoundingProbeClassName0123456789ABCDEFGHIJ') > 64);
  E := TO1VeryLongObserverErrorTypeBoundingProbeClassName0123456789ABCDEFGHIJ.Create(
    'too long', 'fake', 'exec', '', 0, sdUsable);
  try
    Bounded := SqlBoundedErrorType(E);
    AssertEquals('bounded to 64', 64, Length(Bounded));
    AssertEquals('prefix kept', Bounded + 'EFGHIJ', E.ClassName);
    AssertEquals('short names pass through', 'ESqlError',
      SqlBoundedErrorType(ESqlError.Create('x', 'd', 'o', '',
        0, sdUsable)));
  finally
    E.Free();
  end;
end;

procedure TO1ObservabilityTests.TestCursorAndPoolStateEmission;
var
  Obs: TSqlRecordingObserver;
  Start: TSqlObservationStart;
  CRes: TSqlCursorResult;
  PState: TSqlPoolState;
  GotCursor: TSqlCursorResult;
  GotPool: TSqlPoolState;
begin
  Obs := TSqlRecordingObserver.Create(False);
  try
    Start := O1Start();
    CRes.Completion := SqlOkResult(2, 3);
    CRes.RowsDelivered := Int64(2);
    CRes.FullyConsumed := True;
    SqlEmitCursor(Obs, Start, CRes, nil);
    AssertEquals('cursor recorded', 1, Obs.CursorCount());
    GotCursor := Obs.LastCursorResult();
    AssertEquals('cursor rows', Int64(2), GotCursor.RowsDelivered);
    AssertTrue('cursor consumed flag',
      GotCursor.FullyConsumed);
    PState.Target := O1Target();
    PState.PoolName := 'o1pool';
    PState.PoolId := Int64(3);
    PState.Revision := Int64(9);
    PState.MaxSessions := 2;
    PState.IdleSessions := 1;
    PState.UsedSessions := 1;
    PState.PendingRequests := 0;
    PState.Drained := False;
    SqlEmitPoolState(Obs, PState);
    AssertEquals('pool state recorded', 1, Obs.PoolStateCount());
    GotPool := Obs.LastPoolState();
    AssertEquals('pool revision', Int64(9), GotPool.Revision);
    Obs.Clear();
    AssertEquals('starts cleared', 0, Obs.StartCount());
    AssertEquals('finishes cleared', 0, Obs.FinishCount());
    AssertEquals('cursors cleared', 0, Obs.CursorCount());
    AssertEquals('pool states cleared', 0, Obs.PoolStateCount());
  finally
    Obs.Free();
  end;
end;

initialization
  RegisterTest(TO1ObservabilityTests);
end.
