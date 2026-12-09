{ POST-O2 observed direct connection, command and transaction wiring
  plus the shared observed cursor handoff (card POST-O2, over merged
  POST-O1).

  Drives the observed direct path over the scripted fake: successful
  and failed open and execution, prepared execution, scalar and native
  batch dispatch, transaction begin/commit/rollback outcomes (including
  lost-acknowledgement and cancel-after-send unknowns), and every
  cursor settlement — empty and complete reads, explicit early close,
  abandonment, cancellation and late fetch, fetch failure. Each test
  checks its start/finish pairs and the single terminal cursor event,
  including destructor cleanup after prior settlement.

  Suite registration belongs to the coordinator (POST-O6); this unit
  self-registers and is pulled in once the coordinator lists it in
  Test.Registry. }

unit Sql.O2.Tests;

interface

uses
  async.fibers, blaise.testing, Sql.Client, Sql.Driver, Sql.Observability,
  Sql.Test.Driver, Sql.Types, SysUtils;

type
  { Connector whose Open always fails: proves failed-open emission. }
  TO2FailOpenConnector = class(TSqlConnector)
  public
    function Open(const AOp: TSqlOperation): TSqlDriverSession; override;
  end;

  TO2ObservedDirectTests = class(TTestCase)
  published
    procedure TestContractRevision;
    procedure TestConnectSuccess;
    procedure TestConnectFailure;
    procedure TestExecSuccess;
    procedure TestExecFailure;
    procedure TestExecCancelled;
    procedure TestExecPreflightFailureSendsNothing;
    procedure TestQueryCleanEof;
    procedure TestQueryEmpty;
    procedure TestQueryEarlyClose;
    procedure TestQueryAbandoned;
    procedure TestDestructorAfterSettlement;
    procedure TestQueryFetchFailure;
    procedure TestQueryOpenFailure;
    procedure TestLateFetchAfterParentGone;
    procedure TestPreparedExec;
    procedure TestPreparedQuery;
    procedure TestBatchScalar;
    procedure TestBatchNative;
    procedure TestBatchPreflightFailure;
    procedure TestOperationName;
    procedure TestTxCommit;
    procedure TestTxRollback;
    procedure TestTxCommitFailure;
    procedure TestTxCommitUnknown;
    procedure TestTxCommitCancelLost;
    procedure TestThrowingObserverPreserved;
    procedure TestNilStateCompletes;
  end;

implementation

function O2Target: TSqlObservationTarget;
begin
  Result.SystemName := 'postgresql';
  Result.Namespace := 'o2';
  Result.ServerAddress := '127.0.0.1';
  Result.ServerPort := 5432;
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

{ Connect and drop the connect event so each test asserts only its own
  events. }
procedure OpenObserved(AFake: TSqlFakeConnector;
  AObs: TSqlRecordingObserver; out AConn: TSqlConnection);
begin
  AConn := SqlConnectObserved(AFake, SqlNoDeadline(), AObs, O2Target());
  AObs.Clear();
end;

procedure UseTwoRows(AFake: TSqlFakeConnector);
begin
  AFake.CursorColumns := FakeTwoColumns();
  AFake.CursorRows := FakeTwoRows(AFake.CursorColumns);
end;

function LastSessionOf(
  AFake: TSqlFakeConnector): TSqlFakeSession;
begin
  Result := AFake.LastSession();
end;

function TO2FailOpenConnector.Open(
  const AOp: TSqlOperation): TSqlDriverSession;
begin
  Result := nil;
  raise ESqlError.Create('fake open refused', 'fake', 'open', '08006',
    0, sdRetire);
end;

{ TO2ObservedDirectTests }

procedure TO2ObservedDirectTests.TestContractRevision;
begin
  AssertEquals('POST-O2 builds on contract 1', 1,
    SqlObservabilityContractRevision());
end;

procedure TO2ObservedDirectTests.TestConnectSuccess;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Start: TSqlObservationStart;
  Res: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Conn := SqlConnectObserved(Fake, SqlNoDeadline(), Obs, O2Target());
      try
        AssertTrue('observed handle is a connection',
          Conn is TSqlConnection);
        AssertTrue('observed handle keeps its shape',
          Conn is TSqlObservedConnection);
        AssertEquals('connect emits one start', 1, Obs.StartCount());
        AssertEquals('connect emits one finish', 1,
          Obs.FinishCount());
        Start := Obs.LastStart();
        AssertTrue('connect op', Start.Operation = sooConnect);
        AssertEquals('direct has no pool', '', Start.PoolName);
        AssertTrue('connect elapsed', Start.StartedNs >= 0);
        Res := Obs.LastResult();
        AssertTrue('connect succeeds', Res.Outcome = sooSucceeded);
        AssertTrue('connect elapsed measured',
          Res.ElapsedNs >= 0);
        AssertEquals('connect rows unavailable', Int64(-1),
          Res.RowsAffected);
        AssertTrue('connect finish receives the start state',
    Obs.FinishState(0) = Obs.StartState(0));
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

procedure TO2ObservedDirectTests.TestConnectFailure;
var
  Fail: TO2FailOpenConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Failed: Boolean;
  Res: TSqlObservationResult;
begin
  Fail := TO2FailOpenConnector.Create();
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Failed := False;
      try
        Conn := SqlConnectObserved(Fail, SqlNoDeadline(), Obs,
          O2Target());
        Conn.Free();
      except
        on E: ESqlError do
        begin
          Failed := True;
          AssertEquals('open error survives', 'fake open refused',
            E.Message);
        end;
      end;
      AssertTrue('open failure raises', Failed);
      AssertEquals('failed open emits one start', 1,
        Obs.StartCount());
      AssertEquals('failed open emits one finish', 1,
        Obs.FinishCount());
      Res := Obs.LastResult();
      AssertTrue('open failure outcome', Res.Outcome = sooFailed);
      AssertEquals('open error type', 'ESqlError', Res.ErrorType);
      AssertEquals('open sqlstate kept', '08006', Res.SqlState);
      AssertEquals('open rows unavailable', Int64(-1),
        Res.RowsAffected);
      AssertTrue('failed open finish receives the start state',
    Obs.FinishState(0) = Obs.StartState(0));
    finally
      Obs.Free();
    end;
  finally
    Fail.Free();
  end;
end;

procedure TO2ObservedDirectTests.TestExecSuccess;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Args: TSqlParamArray;
  R: TSqlCommandResult;
  Start: TSqlObservationStart;
  Res: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      OpenObserved(Fake, Obs, Conn);
      try
        LastSessionOf(Fake).RowsAffected := 3;
        Args := ZeroParams();
        R := Conn.Exec('SELECT 1', Args, SqlNoDeadline());
        AssertTrue('exec reaches the driver',
          R.HasRowsAffected);
        AssertEquals('driver count passes through', Int64(3),
          R.RowsAffected);
        AssertEquals('exec emits one start', 1, Obs.StartCount());
        AssertEquals('exec emits one finish', 1, Obs.FinishCount());
        Start := Obs.LastStart();
        AssertTrue('exec op', Start.Operation = sooExec);
        AssertEquals('exec op name', 'SELECT', Start.OperationName);
        Res := Obs.LastResult();
        AssertTrue('exec succeeds', Res.Outcome = sooSucceeded);
        AssertEquals('exec rows', Int64(3), Res.RowsAffected);
        AssertTrue('exec elapsed measured', Res.ElapsedNs >= 0);
        AssertTrue('exec finish receives the start state',
    Obs.FinishState(0) = Obs.StartState(0));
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

procedure TO2ObservedDirectTests.TestExecFailure;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Args: TSqlParamArray;
  Failed: Boolean;
  Res: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      OpenObserved(Fake, Obs, Conn);
      try
        LastSessionOf(Fake).FailAfterExec :=
          FakeError('23505', 'unique violated', sdUsable);
        Args := ZeroParams();
        Failed := False;
        try
          Conn.Exec('INSERT INTO t VALUES (1)', Args,
            SqlNoDeadline());
        except
          on E: ESqlError do
          begin
            Failed := True;
            AssertEquals('original error survives', 'unique violated',
              E.Message);
          end;
        end;
        AssertTrue('exec failure raises', Failed);
        AssertEquals('failed exec emits once', 1, Obs.FinishCount());
        Res := Obs.LastResult();
        AssertTrue('exec failure outcome', Res.Outcome = sooFailed);
        AssertEquals('exec error type', 'ESqlError', Res.ErrorType);
        AssertEquals('exec sqlstate kept', '23505', Res.SqlState);
        AssertEquals('exec rows unavailable', Int64(-1),
          Res.RowsAffected);
        AssertTrue('exec failure is known', not Res.OutcomeUnknown);
        LastSessionOf(Fake).FailAfterExec :=
          FakeError('bogus!', 'bad state', sdUsable);
        Failed := False;
        try
          Conn.Exec('INSERT INTO t VALUES (2)', Args,
            SqlNoDeadline());
        except
          on E: ESqlError do
            Failed := True;
        end;
        AssertTrue('second failure raises', Failed);
        Res := Obs.LastResult();
        AssertEquals('invalid sqlstate dropped', '', Res.SqlState);
        AssertEquals('both failures emit', 2, Obs.FinishCount());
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

procedure TO2ObservedDirectTests.TestExecCancelled;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Args: TSqlParamArray;
  Cancelled: Boolean;
  Res: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      OpenObserved(Fake, Obs, Conn);
      try
        LastSessionOf(Fake).FailExecCancelAt := 1;
        Args := ZeroParams();
        Cancelled := False;
        try
          Conn.Exec('SELECT 1', Args, SqlNoDeadline());
        except
          on E: EFiberCancelled do
            Cancelled := True;
        end;
        AssertTrue('cancellation reaches the caller', Cancelled);
        AssertEquals('cancelled exec emits once', 1,
          Obs.FinishCount());
        Res := Obs.LastResult();
        AssertTrue('cancel outcome', Res.Outcome = sooCancelled);
        AssertTrue('cancel is known', not Res.OutcomeUnknown);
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

procedure TO2ObservedDirectTests.TestExecPreflightFailureSendsNothing;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Stmt: TSqlStatement;
  BeforeExec, BeforeBind: Int;
  Failed: Boolean;
  Res: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      OpenObserved(Fake, Obs, Conn);
      try
        BeforeExec := Fake.KindCount(fckExec);
        BeforeBind := Fake.KindCount(fckBind);
        Stmt := Conn.Prepare('SELECT :missing');
        try
          Failed := False;
          try
            Stmt.Exec(SqlNoDeadline());
          except
            on E: ESqlBindingError do
              Failed := True;
          end;
          AssertTrue('missing bind raises', Failed);
        finally
          Stmt.Free();
        end;
        AssertEquals('preflight sends no exec', BeforeExec,
          Fake.KindCount(fckExec));
        AssertEquals('preflight sends no bind', BeforeBind,
          Fake.KindCount(fckBind));
        AssertEquals('preflight failure emits once', 1,
          Obs.FinishCount());
        Res := Obs.LastResult();
        AssertTrue('preflight failure outcome',
          Res.Outcome = sooFailed);
        AssertEquals('preflight error type', 'ESqlBindingError',
          Res.ErrorType);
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

procedure TO2ObservedDirectTests.TestQueryCleanEof;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
  N: Int;
  Start: TSqlObservationStart;
  Res: TSqlObservationResult;
  GotCursor: TSqlCursorResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      UseTwoRows(Fake);
      OpenObserved(Fake, Obs, Conn);
      try
        Rows := Conn.Query('SELECT 1', ZeroParams(),
          SqlNoDeadline());
        try
          AssertEquals('query emits one start', 1,
            Obs.StartCount());
          AssertEquals('query finish runs at handoff', 1,
            Obs.FinishCount());
          AssertEquals('no cursor event before iteration', 0,
            Obs.CursorCount());
          Start := Obs.LastStart();
          AssertTrue('query op', Start.Operation = sooQuery);
          AssertEquals('query op name', 'SELECT',
            Start.OperationName);
          Res := Obs.LastResult();
          AssertTrue('query handoff succeeds',
            Res.Outcome = sooSucceeded);
          Enum := Rows.GetEnumerator();
          try
            N := 0;
            while Enum.MoveNext() do
            begin
              N := N + 1;
              Enum.GetCurrent().Free();
            end;
            AssertEquals('both rows delivered', 2, N);
            AssertTrue('late fetch stays quiet',
              not Enum.MoveNext());
          finally
            Enum.Free();
          end;
          AssertEquals('one terminal cursor event', 1,
            Obs.CursorCount());
          GotCursor := Obs.LastCursorResult();
          AssertEquals('rows delivered', Int64(2),
            GotCursor.RowsDelivered);
          AssertTrue('fully consumed on EOF',
            GotCursor.FullyConsumed);
          AssertTrue('cursor succeeds',
            GotCursor.Completion.Outcome = sooSucceeded);
          AssertTrue('cursor elapsed measured',
            GotCursor.Completion.ElapsedNs >= 0);
          AssertEquals('cursor start matches query',
            Start.StartedNs,
            Obs.LastCursorStart().StartedNs);
        finally
          Rows.Free();
        end;
        AssertEquals('destruction after EOF emits nothing more', 1,
          Obs.CursorCount());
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

procedure TO2ObservedDirectTests.TestQueryEmpty;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
  GotCursor: TSqlCursorResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Fake.CursorColumns := FakeTwoColumns();
      OpenObserved(Fake, Obs, Conn);
      try
        Rows := Conn.Query('SELECT 1', ZeroParams(),
          SqlNoDeadline());
        try
          Enum := Rows.GetEnumerator();
          try
            AssertTrue('empty result ends at once',
              not Enum.MoveNext());
          finally
            Enum.Free();
          end;
          GotCursor := Obs.LastCursorResult();
          AssertEquals('no rows delivered', Int64(0),
            GotCursor.RowsDelivered);
          AssertTrue('empty counts as consumed',
            GotCursor.FullyConsumed);
          AssertEquals('one terminal cursor event', 1,
            Obs.CursorCount());
        finally
          Rows.Free();
        end;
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

procedure TO2ObservedDirectTests.TestQueryEarlyClose;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
  GotCursor: TSqlCursorResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      UseTwoRows(Fake);
      OpenObserved(Fake, Obs, Conn);
      try
        Rows := Conn.Query('SELECT 1', ZeroParams(),
          SqlNoDeadline());
        try
          Enum := Rows.GetEnumerator();
          try
            AssertTrue('first row arrives', Enum.MoveNext());
            Enum.GetCurrent().Free();
            Rows.Close();
            GotCursor := Obs.LastCursorResult();
            AssertEquals('early close emits once', 1,
              Obs.CursorCount());
            AssertEquals('one row delivered', Int64(1),
              GotCursor.RowsDelivered);
            AssertTrue('early close is not consumed',
              not GotCursor.FullyConsumed);
            AssertTrue('early close succeeds',
              GotCursor.Completion.Outcome = sooSucceeded);
            AssertTrue('late fetch stays quiet',
              not Enum.MoveNext());
            AssertEquals('late fetch emits nothing', 1,
              Obs.CursorCount());
          finally
            Enum.Free();
          end;
        finally
          Rows.Free();
        end;
        AssertEquals('destruction after close emits nothing', 1,
          Obs.CursorCount());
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

procedure TO2ObservedDirectTests.TestQueryAbandoned;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
  GotCursor: TSqlCursorResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      UseTwoRows(Fake);
      OpenObserved(Fake, Obs, Conn);
      try
        Rows := Conn.Query('SELECT 1', ZeroParams(),
          SqlNoDeadline());
        Enum := Rows.GetEnumerator();
        try
          AssertTrue('first row arrives', Enum.MoveNext());
          Enum.GetCurrent().Free();
        finally
          Enum.Free();
        end;
        AssertEquals('no terminal before settlement', 0,
          Obs.CursorCount());
        Rows.Free();
        AssertEquals('destruction settles once', 1,
          Obs.CursorCount());
        GotCursor := Obs.LastCursorResult();
        AssertEquals('one row delivered', Int64(1),
          GotCursor.RowsDelivered);
        AssertTrue('abandoned is not consumed',
          not GotCursor.FullyConsumed);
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

procedure TO2ObservedDirectTests.TestDestructorAfterSettlement;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
  SecondFailed: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      UseTwoRows(Fake);
      OpenObserved(Fake, Obs, Conn);
      try
        Rows := Conn.Query('SELECT 1', ZeroParams(),
          SqlNoDeadline());
        try
          Enum := Rows.GetEnumerator();
          try
            while Enum.MoveNext() do
              Enum.GetCurrent().Free();
          finally
            Enum.Free();
          end;
          AssertEquals('EOF settles once', 1, Obs.CursorCount());
          SecondFailed := False;
          try
            Rows.GetEnumerator();
          except
            on E: ESqlStateError do
              SecondFailed := True;
          end;
          AssertTrue('single pass still enforced', SecondFailed);
          AssertEquals('rejected enumerator emits nothing', 1,
            Obs.CursorCount());
        finally
          Rows.Free();
        end;
        AssertEquals('destruction after settlement emits nothing',
          1, Obs.CursorCount());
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

procedure TO2ObservedDirectTests.TestQueryFetchFailure;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Sess: TSqlFakeSession;
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
  Failed: Boolean;
  GotCursor: TSqlCursorResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      UseTwoRows(Fake);
      OpenObserved(Fake, Obs, Conn);
      try
        Sess := LastSessionOf(Fake);
        Sess.FailFetchAt := 1;
        Sess.FailFetchError :=
          FakeError('XX000', 'fetch boom', sdRetire);
        Rows := Conn.Query('SELECT 1', ZeroParams(),
          SqlNoDeadline());
        try
          Enum := Rows.GetEnumerator();
          try
            AssertTrue('first row arrives', Enum.MoveNext());
            Enum.GetCurrent().Free();
            Failed := False;
            try
              Enum.MoveNext();
            except
              on E: ESqlError do
              begin
                Failed := True;
                AssertEquals('original error survives', 'fetch boom',
                  E.Message);
              end;
            end;
            AssertTrue('fetch failure raises', Failed);
            AssertEquals('fetch failure settles once', 1,
              Obs.CursorCount());
            GotCursor := Obs.LastCursorResult();
            AssertTrue('fetch failure outcome',
              GotCursor.Completion.Outcome = sooFailed);
            AssertEquals('fetch error type', 'ESqlError',
              GotCursor.Completion.ErrorType);
            AssertEquals('fetch sqlstate kept', 'XX000',
              GotCursor.Completion.SqlState);
            AssertEquals('one row delivered', Int64(1),
              GotCursor.RowsDelivered);
            AssertTrue('failure is not consumed',
              not GotCursor.FullyConsumed);
          finally
            Enum.Free();
          end;
        finally
          Rows.Free();
        end;
        AssertEquals('destruction after failure emits nothing', 1,
          Obs.CursorCount());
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

procedure TO2ObservedDirectTests.TestQueryOpenFailure;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Failed: Boolean;
  Res: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      OpenObserved(Fake, Obs, Conn);
      try
        LastSessionOf(Fake).FailBeforeSend :=
          FakeError('08006', 'nope', sdRetire);
        Failed := False;
        try
          Conn.Query('SELECT 1', ZeroParams(), SqlNoDeadline());
        except
          on E: ESqlError do
            Failed := True;
        end;
        AssertTrue('open failure raises', Failed);
        AssertEquals('failed query emits one start', 1,
          Obs.StartCount());
        AssertEquals('failed query emits one finish', 1,
          Obs.FinishCount());
        AssertEquals('failed open sends no cursor event', 0,
          Obs.CursorCount());
        Res := Obs.LastResult();
        AssertTrue('open failure outcome', Res.Outcome = sooFailed);
        AssertEquals('open failure sqlstate', '08006', Res.SqlState);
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

procedure TO2ObservedDirectTests.TestLateFetchAfterParentGone;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
  Failed: Boolean;
  GotCursor: TSqlCursorResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      UseTwoRows(Fake);
      OpenObserved(Fake, Obs, Conn);
      Rows := Conn.Query('SELECT 1', ZeroParams(),
        SqlNoDeadline());
      try
        Enum := Rows.GetEnumerator();
        try
          AssertTrue('first row arrives', Enum.MoveNext());
          Enum.GetCurrent().Free();
          Conn.Free();
          Conn := nil;
          AssertEquals('no terminal before the late fetch', 0,
            Obs.CursorCount());
          Failed := False;
          try
            Enum.MoveNext();
          except
            on E: ESqlError do
              Failed := True;
          end;
          AssertTrue('late fetch still raises', Failed);
          AssertEquals('late fetch settles once', 1,
            Obs.CursorCount());
          GotCursor := Obs.LastCursorResult();
          AssertTrue('late fetch failure outcome',
            GotCursor.Completion.Outcome = sooFailed);
          AssertEquals('one row delivered', Int64(1),
            GotCursor.RowsDelivered);
          AssertTrue('late fetch is not consumed',
            not GotCursor.FullyConsumed);
        finally
          Enum.Free();
        end;
      finally
        Rows.Free();
      end;
      AssertEquals('destruction after late fetch emits nothing', 1,
        Obs.CursorCount());
      if Conn <> nil then
        Conn.Free();
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
end;

procedure TO2ObservedDirectTests.TestPreparedExec;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Stmt: TSqlStatement;
  R: TSqlCommandResult;
  Start: TSqlObservationStart;
  Res: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      OpenObserved(Fake, Obs, Conn);
      try
        Stmt := Conn.Prepare('SELECT :v');
        try
          AssertEquals('preparation emits nothing', 0,
            Obs.StartCount());
          Stmt.Bind('v', Int64(7));
          R := Stmt.Exec(SqlNoDeadline());
          AssertTrue('prepared exec reaches the driver',
            R.HasRowsAffected);
          AssertEquals('prepared exec emits once', 1,
            Obs.FinishCount());
          Start := Obs.LastStart();
          AssertTrue('prepared exec op',
            Start.Operation = sooExec);
          AssertEquals('prepared exec op name', 'SELECT',
            Start.OperationName);
          Res := Obs.LastResult();
          AssertTrue('prepared exec succeeds',
            Res.Outcome = sooSucceeded);
          AssertEquals('fake count passes through', Int64(1),
            Res.RowsAffected);
          AssertEquals('driver saw the SQL', 'SELECT :v',
            LastSessionOf(Fake).LastBindSql);
          AssertTrue('prepared exec finish receives the start state',
    Obs.FinishState(0) = Obs.StartState(0));
        finally
          Stmt.Free();
        end;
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

procedure TO2ObservedDirectTests.TestPreparedQuery;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Stmt: TSqlStatement;
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
  N: Int;
  GotCursor: TSqlCursorResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      UseTwoRows(Fake);
      OpenObserved(Fake, Obs, Conn);
      try
        Stmt := Conn.Prepare('SELECT :v');
        try
          Stmt.Bind('v', Int64(7));
          Rows := Stmt.Query(SqlNoDeadline());
          try
            AssertEquals('prepared query finish at handoff', 1,
              Obs.FinishCount());
            Enum := Rows.GetEnumerator();
            try
              N := 0;
              while Enum.MoveNext() do
              begin
                N := N + 1;
                Enum.GetCurrent().Free();
              end;
              AssertEquals('both rows delivered', 2, N);
            finally
              Enum.Free();
            end;
            GotCursor := Obs.LastCursorResult();
            AssertEquals('one terminal cursor event', 1,
              Obs.CursorCount());
            AssertEquals('rows delivered', Int64(2),
              GotCursor.RowsDelivered);
            AssertTrue('fully consumed on EOF',
              GotCursor.FullyConsumed);
          finally
            Rows.Free();
          end;
        finally
          Stmt.Free();
        end;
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

procedure TO2ObservedDirectTests.TestBatchScalar;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Batch: TBatchStatement;
  Results: TSqlCommandResults;
  Start: TSqlObservationStart;
  Res: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      OpenObserved(Fake, Obs, Conn);
      try
        Batch := Conn.PrepareBatch('SELECT :v');
        try
          Batch.Bind('v', Int64(1));
          Batch.AddBatch();
          Batch.Bind('v', Int64(2));
          Batch.AddBatch();
          AssertEquals('queueing emits nothing', 0,
            Obs.StartCount());
          Results := Batch.Exec(SqlNoDeadline());
          try
            AssertEquals('both entries run', 2, Results.Count);
          finally
            Results.Free();
          end;
          AssertEquals('batch emits once', 1, Obs.FinishCount());
          Start := Obs.LastStart();
          AssertTrue('batch op', Start.Operation = sooBatch);
          AssertEquals('batch op name', 'SELECT',
            Start.OperationName);
          AssertEquals('batch size carried', 2, Start.BatchSize);
          Res := Obs.LastResult();
          AssertTrue('batch succeeds', Res.Outcome = sooSucceeded);
          AssertEquals('scalar fallback runs each entry', 2,
            Fake.KindCount(fckExec));
          AssertTrue('batch finish receives the start state',
    Obs.FinishState(0) = Obs.StartState(0));
        finally
          Batch.Free();
        end;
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

procedure TO2ObservedDirectTests.TestBatchNative;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Batch: TBatchStatement;
  Results: TSqlCommandResults;
  Start: TSqlObservationStart;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      OpenObserved(Fake, Obs, Conn);
      try
        LastSessionOf(Fake).AcceptBatch := True;
        Batch := Conn.PrepareBatch('SELECT :v');
        try
          Batch.Bind('v', Int64(1));
          Batch.AddBatch();
          Batch.Bind('v', Int64(2));
          Batch.AddBatch();
          Results := Batch.Exec(SqlNoDeadline());
          try
            AssertEquals('both entries run', 2, Results.Count);
          finally
            Results.Free();
          end;
          AssertEquals('native batch emits once', 1,
            Obs.FinishCount());
          Start := Obs.LastStart();
          AssertTrue('batch op', Start.Operation = sooBatch);
          AssertEquals('batch size carried', 2, Start.BatchSize);
          AssertEquals('native hook runs', 1,
            Fake.KindCount(fckTryBatch));
          AssertEquals('native path skips scalar exec', 0,
            Fake.KindCount(fckExec));
        finally
          Batch.Free();
        end;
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

procedure TO2ObservedDirectTests.TestBatchPreflightFailure;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Batch: TBatchStatement;
  BeforeExec, BeforeBind, BeforeTryBatch: Int;
  Failed: Boolean;
  Res: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      OpenObserved(Fake, Obs, Conn);
      try
        BeforeExec := Fake.KindCount(fckExec);
        BeforeBind := Fake.KindCount(fckBind);
        BeforeTryBatch := Fake.KindCount(fckTryBatch);
        Batch := Conn.PrepareBatch('SELECT :v');
        try
          Batch.Bind('v', Int64(1));
          Batch.AddBatch();
          Batch.Bind('other', Int64(2));
          Batch.AddBatch();
          Failed := False;
          try
            Batch.Exec(SqlNoDeadline());
          except
            on E: ESqlBindingError do
              Failed := True;
          end;
          AssertTrue('bad entry raises', Failed);
        finally
          Batch.Free();
        end;
        AssertEquals('preflight sends no exec', BeforeExec,
          Fake.KindCount(fckExec));
        AssertEquals('preflight sends no bind', BeforeBind,
          Fake.KindCount(fckBind));
        AssertEquals('preflight skips the native hook',
          BeforeTryBatch, Fake.KindCount(fckTryBatch));
        AssertEquals('batch failure emits once', 1,
          Obs.FinishCount());
        Res := Obs.LastResult();
        AssertTrue('batch failure outcome',
          Res.Outcome = sooFailed);
        AssertEquals('batch error type', 'ESqlBindingError',
          Res.ErrorType);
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

procedure TO2ObservedDirectTests.TestOperationName;
begin
  AssertEquals('select named', 'SELECT',
    SqlObservedOperationName('SELECT 1'));
  AssertEquals('leading space skipped', 'INSERT',
    SqlObservedOperationName('  insert into t values (1)'));
  AssertEquals('lowercase verb normalized', 'UPDATE',
    SqlObservedOperationName('update t set a = 1'));
  AssertEquals('delete named', 'DELETE',
    SqlObservedOperationName('DELETE FROM t'));
  AssertEquals('merge named', 'MERGE',
    SqlObservedOperationName('MERGE INTO t USING s ON t.a = s.a'));
  AssertEquals('with stays empty', '',
    SqlObservedOperationName('WITH x AS (SELECT 1) SELECT * FROM x'));
  AssertEquals('values stays empty', '',
    SqlObservedOperationName('VALUES (1)'));
  AssertEquals('empty stays empty', '',
    SqlObservedOperationName(''));
  AssertEquals('comment head stays empty', '',
    SqlObservedOperationName('-- pick one'));
  AssertEquals('paren head stays empty', '',
    SqlObservedOperationName('(SELECT 1)'));
end;

procedure TO2ObservedDirectTests.TestTxCommit;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Tx: TSqlTransaction;
  Args: TSqlParamArray;
  Start: TSqlObservationStart;
  Res: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      OpenObserved(Fake, Obs, Conn);
      try
        Tx := Conn.BeginTransaction(SqlDefaultTxOptions(),
          SqlNoDeadline());
        try
          AssertEquals('begin emits once', 1, Obs.FinishCount());
          Start := Obs.LastStart();
          AssertTrue('begin op',
            Start.Operation = sooBeginTransaction);
          Args := ZeroParams();
          Tx.Exec('SELECT 1', Args, SqlNoDeadline());
          AssertEquals('tx exec emits', 2, Obs.FinishCount());
          AssertTrue('tx exec op',
            Obs.LastStart().Operation = sooExec);
          Tx.Commit(SqlNoDeadline());
          AssertEquals('commit emits', 3, Obs.FinishCount());
          Start := Obs.LastStart();
          AssertTrue('commit op', Start.Operation = sooCommit);
          Res := Obs.LastResult();
          AssertTrue('commit succeeds',
            Res.Outcome = sooSucceeded);
          AssertTrue('tx handle committed',
            Tx.State = stCommitted);
          AssertTrue('begin finish receives the start state',
    Obs.FinishState(0) = Obs.StartState(0));
          AssertTrue('commit finish receives the start state',
    Obs.FinishState(2) = Obs.StartState(2));
        finally
          Tx.Free();
        end;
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

procedure TO2ObservedDirectTests.TestTxRollback;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Tx: TSqlTransaction;
  Start: TSqlObservationStart;
  Res: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      OpenObserved(Fake, Obs, Conn);
      try
        Tx := Conn.BeginTransaction(SqlDefaultTxOptions(),
          SqlNoDeadline());
        try
          Tx.Rollback(SqlNoDeadline());
          AssertEquals('rollback emits', 2, Obs.FinishCount());
          Start := Obs.LastStart();
          AssertTrue('rollback op',
            Start.Operation = sooRollback);
          Res := Obs.LastResult();
          AssertTrue('rollback succeeds',
            Res.Outcome = sooSucceeded);
          AssertTrue('tx handle rolled back',
            Tx.State = stRolledBack);
        finally
          Tx.Free();
        end;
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

procedure TO2ObservedDirectTests.TestTxCommitFailure;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Tx: TSqlTransaction;
  Args: TSqlParamArray;
  Failed: Boolean;
  Res: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      OpenObserved(Fake, Obs, Conn);
      try
        Tx := Conn.BeginTransaction(SqlDefaultTxOptions(),
          SqlNoDeadline());
        try
          LastSessionOf(Fake).FailAfterExec :=
            FakeError('40001', 'deadlock', sdUsable);
          Args := ZeroParams();
          Failed := False;
          try
            Tx.Exec('SELECT 1', Args, SqlNoDeadline());
          except
            on E: ESqlError do
              Failed := True;
          end;
          AssertTrue('tx exec failure raises', Failed);
          AssertTrue('tx exec failure outcome',
            Obs.LastResult().Outcome = sooFailed);
          Failed := False;
          try
            Tx.Commit(SqlNoDeadline());
          except
            on E: ESqlError do
              Failed := True;
          end;
          AssertTrue('commit after failure raises', Failed);
          Res := Obs.LastResult();
          AssertTrue('commit failure outcome',
            Res.Outcome = sooFailed);
          AssertTrue('failed commit is known',
            not Res.OutcomeUnknown);
          AssertTrue('tx needs rollback',
            Tx.State = stRollbackRequired);
        finally
          Tx.Free();
        end;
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

procedure TO2ObservedDirectTests.TestTxCommitUnknown;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Tx: TSqlTransaction;
  AckLost: Boolean;
  Res: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      OpenObserved(Fake, Obs, Conn);
      try
        Tx := Conn.BeginTransaction(SqlDefaultTxOptions(),
          SqlNoDeadline());
        try
          LastSessionOf(Fake).LoseCommitAck := True;
          AckLost := False;
          try
            Tx.Commit(SqlNoDeadline());
          except
            on E: ESqlUnknownOutcomeError do
              AckLost := True;
          end;
          AssertTrue('lost ack raises', AckLost);
          AssertTrue('unknown handle state',
            Tx.State = stUnknown);
          Res := Obs.LastResult();
          AssertTrue('lost ack outcome',
            Res.Outcome = sooFailed);
          AssertTrue('lost ack is unknown', Res.OutcomeUnknown);
        finally
          Tx.Free();
        end;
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

procedure TO2ObservedDirectTests.TestTxCommitCancelLost;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Tx: TSqlTransaction;
  Cancelled: Boolean;
  Res: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      OpenObserved(Fake, Obs, Conn);
      try
        Tx := Conn.BeginTransaction(SqlDefaultTxOptions(),
          SqlNoDeadline());
        try
          LastSessionOf(Fake).LoseCommitAckToCancel := True;
          Cancelled := False;
          try
            Tx.Commit(SqlNoDeadline());
          except
            on E: EFiberCancelled do
              Cancelled := True;
          end;
          AssertTrue('cancel reaches the caller', Cancelled);
          AssertTrue('unknown handle state',
            Tx.State = stUnknown);
          Res := Obs.LastResult();
          AssertTrue('cancel-after-send outcome',
            Res.Outcome = sooCancelled);
          AssertTrue('cancel-after-send is unknown',
            Res.OutcomeUnknown);
        finally
          Tx.Free();
        end;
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

procedure TO2ObservedDirectTests.TestThrowingObserverPreserved;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlThrowingObserver;
  Conn: TSqlConnection;
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
  Tx: TSqlTransaction;
  R: TSqlCommandResult;
  N: Int;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlThrowingObserver.Create();
    try
      UseTwoRows(Fake);
      Conn := SqlConnectObserved(Fake, SqlNoDeadline(), Obs,
        O2Target());
      try
        R := Conn.Exec('SELECT 1', ZeroParams(),
          SqlNoDeadline());
        AssertTrue('isolated failure keeps the exec result',
          R.HasRowsAffected);
        Rows := Conn.Query('SELECT 1', ZeroParams(),
          SqlNoDeadline());
        try
          Enum := Rows.GetEnumerator();
          try
            N := 0;
            while Enum.MoveNext() do
            begin
              N := N + 1;
              Enum.GetCurrent().Free();
            end;
            AssertEquals('isolated failure keeps the rows', 2, N);
          finally
            Enum.Free();
          end;
        finally
          Rows.Free();
        end;
        Tx := Conn.BeginTransaction(SqlDefaultTxOptions(),
          SqlNoDeadline());
        try
          Tx.Commit(SqlNoDeadline());
          AssertTrue('isolated failure keeps the commit',
            Tx.State = stCommitted);
        finally
          Tx.Free();
        end;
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

procedure TO2ObservedDirectTests.TestNilStateCompletes;
var
  Fake: TSqlFakeConnector;
  Obs: TSqlRecordingObserver;
  Conn: TSqlConnection;
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
begin
  Fake := TSqlFakeConnector.Create(nil);
  try
    Obs := TSqlRecordingObserver.Create(True);
    try
      UseTwoRows(Fake);
      OpenObserved(Fake, Obs, Conn);
      try
        Conn.Exec('SELECT 1', ZeroParams(), SqlNoDeadline());
        AssertTrue('completion runs on nil state',
          Obs.FinishState(0) = nil);
        Rows := Conn.Query('SELECT 1', ZeroParams(),
          SqlNoDeadline());
        try
          Enum := Rows.GetEnumerator();
          try
            while Enum.MoveNext() do
              Enum.GetCurrent().Free();
          finally
            Enum.Free();
          end;
          AssertEquals('cursor terminal on nil state', 1,
            Obs.CursorCount());
        finally
          Rows.Free();
        end;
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

initialization
  RegisterTest(TO2ObservedDirectTests);
end.
