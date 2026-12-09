{ POST-O4 observed command-set tests (card POST-O4).

  Covers the observed command-set factory in Sql.Observability: the
  factory captures the selected observer and rejects nil handles, and
  the wrapper emits exactly one sooCommandSet start/finish pair per
  Exec after the commit decision or recovery. Suites drive the factory
  directly through ordinary owner handles (direct, pool checkout and
  transaction), which is the POST-O0 parallel-development seam: the
  connection-side CreateCommandSet one-liners belong to POST-O2/O3.

  Cases: owned and joined success, named savepoint recovery, preflight
  rejection, partial failure, cancellation, lost commit
  acknowledgement (both the unknown-outcome error and the
  cancellation-raised variant), observer retention, nil-state
  completion, state pairing, batch folding, empty submission,
  abandonment without Exec, and throwing-observer isolation. Every
  failure case asserts the original result or error plus the public
  set outcome. Suite registration belongs to the coordinator
  (POST-O6); this unit self-registers like the other suites. }

unit Sql.O4.Tests;

interface

uses
  async.fibers, blaise.testing, Sql.Client, Sql.Driver,
  Sql.Observability, Sql.Pool, Sql.Test.Driver, Sql.Types, SysUtils;

type
  TO4ObservedSetTests = class(TTestCase)
  published
    procedure TestContractRevision;
    procedure TestFactoryRejectsNil;
    procedure TestObserverRetainedPastFactoryScope;
    procedure TestOwnedDirectSuccess;
    procedure TestPoolOwnedSuccess;
    procedure TestJoinedDefersToCaller;
    procedure TestNamedSavepointRecovery;
    procedure TestPreflightRejection;
    procedure TestPartialFailure;
    procedure TestCancelOwned;
    procedure TestLostAckToCancelUnknown;
    procedure TestLostAckUnknown;
    procedure TestBatchFoldSums;
    procedure TestEmptySetExec;
    procedure TestAbandonWithoutExecEmitsNothing;
    procedure TestThrowingObserverPreserved;
    procedure TestNilStateCompletes;
    procedure TestStatePairedToFinish;
  end;

implementation

function O4Target: TSqlObservationTarget;
begin
  Result.SystemName := 'postgresql';
  Result.Namespace := 'o4';
  Result.ServerAddress := '127.0.0.1';
  Result.ServerPort := 5432;
end;

function ZeroParams: TSqlParamArray;
begin
  SetLength(Result, 0);
end;

{ Overloaded command-set factories resolve through base-typed
  receivers only (design rule); this routes a concrete owner through
  its TSqlCommands base for the overload group. }
function AsCommands(const DB: TSqlCommands): TSqlCommands;
begin
  Result := DB;
end;

procedure OpenDirect(out AFake: TSqlFakeConnector;
  out ADB: TSqlConnection);
begin
  AFake := TSqlFakeConnector.Create(nil);
  ADB := SqlConnect(AFake, SqlNoDeadline());
end;

procedure CloseDirect(AFake: TSqlFakeConnector; ADB: TSqlConnection);
begin
  ADB.Free();
  AFake.Free();
end;

function PoolOfSize(AFake: TSqlFakeConnector; AMax: Int): TSqlPool;
var
  Opts: TSqlPoolOptions;
begin
  Opts := SqlDefaultPoolOptions();
  Opts.MaxSessions := AMax;
  Result := TSqlPool.Create(AFake, Opts);
end;

function UpdateStmt(DB: TSqlCommands; const AId: Int64): TSqlStatement;
begin
  Result := DB.Prepare('update t set a = 1 where id = :id');
  Result.Bind('id', AId);
end;

function UpdateBatch(DB: TSqlCommands): TBatchStatement;
begin
  Result := DB.PrepareBatch(
    'update t set total = :total where id = :id');
  Result.Bind('id', Int64(1));
  Result.Bind('total', '10');
  Result.AddBatch();
  Result.Bind('id', Int64(2));
  Result.Bind('total', '20');
  Result.AddBatch();
end;

{ Build a wrapped set whose observer local dies with this function:
  only ARC retention by the set keeps it reachable. }
function MakeObservedSet(ADb: TSqlCommands;
  const APoolName: string): TSqlCommandSet;
var
  OwnObserver: TSqlRecordingObserver;
begin
  OwnObserver := TSqlRecordingObserver.Create(False);
  Result := NewObservedCommandSet(AsCommands(ADb).CreateCommandSet(),
    OwnObserver, O4Target(), APoolName);
end;

{ A lost private-commit acknowledgement yields scoUnknown and retires
  the session; shared with the unknown-outcome test below. }
type
  TO4LoseAckConnector = class(TSqlFakeConnector)
  public
    function Open(const AOp: TSqlOperation): TSqlDriverSession;
      override;
  end;

function TO4LoseAckConnector.Open(
  const AOp: TSqlOperation): TSqlDriverSession;
begin
  Result := inherited Open(AOp);
  TSqlFakeSession(Result).LoseCommitAck := True;
end;

{ TO4ObservedSetTests }

procedure TO4ObservedSetTests.TestContractRevision;
begin
  AssertEquals('POST-O4 builds on contract revision 1', 1,
    SqlObservabilityContractRevision());
end;

procedure TO4ObservedSetTests.TestFactoryRejectsNil;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Obs: TSqlRecordingObserver;
  Inner: TSqlCommandSet;
  RejectedInner, RejectedObserver: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      RejectedInner := False;
      try
        NewObservedCommandSet(nil, Obs, O4Target(), '');
      except
        on E: ESqlBindingError do
          RejectedInner := True;
      end;
      AssertTrue('factory rejects nil inner', RejectedInner);
      Inner := AsCommands(DB).CreateCommandSet();
      try
        RejectedObserver := False;
        try
          NewObservedCommandSet(Inner, nil, O4Target(), '');
        except
          on E: ESqlBindingError do
            RejectedObserver := True;
        end;
        AssertTrue('factory rejects nil observer',
          RejectedObserver);
      finally
        Inner.Free();
      end;
      AssertEquals('no events from rejected factories', 0,
        Obs.StartCount());
      AssertEquals('no finishes from rejected factories', 0,
        Obs.FinishCount());
    finally
      Obs.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TO4ObservedSetTests.TestObserverRetainedPastFactoryScope;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Sets: TSqlCommandSet;
  Res: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    Sets := MakeObservedSet(DB, 'o4pool');
    try
      AssertTrue('observer retained past factory scope',
        TSqlObservedCommandSet(Sets).Observer() <> nil);
      Sets.Add(UpdateStmt(DB, 1));
      Res := Sets.Exec();
      try
        AssertEquals('one wrapped result', 1, Res.Count);
      finally
        Res.Free();
      end;
      AssertEquals('events flow through retained observer', 1,
        TSqlRecordingObserver(
          TSqlObservedCommandSet(Sets).Observer()).FinishCount());
    finally
      Sets.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TO4ObservedSetTests.TestOwnedDirectSuccess;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Obs: TSqlRecordingObserver;
  Sets: TSqlCommandSet;
  Res: TSqlCommandResults;
  Start: TSqlObservationStart;
  Got: TSqlObservationResult;
begin
  OpenDirect(Fake, DB);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Sets := NewObservedCommandSet(
        AsCommands(DB).CreateCommandSet(), Obs, O4Target(), '');
      try
        AssertTrue('observed handle keeps its shape',
          Sets is TSqlObservedCommandSet);
        Sets.Add(UpdateStmt(DB, 1));
        Sets.Add(UpdateStmt(DB, 2));
        AssertEquals('adds emit no events', 0,
          Obs.StartCount());
        Res := Sets.Exec();
        try
          AssertEquals('two results in addition order', 2,
            Res.Count);
          AssertTrue('first known', Res[0].HasRowsAffected);
          AssertTrue('second known', Res[1].HasRowsAffected);
        finally
          Res.Free();
        end;
        AssertTrue('set committed', Sets.Outcome = scoCommitted);
        AssertEquals('one start per submission', 1,
          Obs.StartCount());
        AssertEquals('one finish per submission', 1,
          Obs.FinishCount());
        Start := Obs.LastStart();
        AssertTrue('command-set operation',
          Start.Operation = sooCommandSet);
        AssertEquals('batch size counts adds', 2, Start.BatchSize);
        AssertEquals('set name is empty', '', Start.OperationName);
        AssertEquals('direct pool name empty', '', Start.PoolName);
        AssertEquals('target system', 'postgresql',
          Start.Target.SystemName);
        AssertEquals('target namespace', 'o4',
          Start.Target.Namespace);
        Got := Obs.LastResult();
        AssertTrue('success outcome',
          Got.Outcome = sooSucceeded);
        AssertEquals('summed affected rows', Int64(2),
          Got.RowsAffected);
        AssertTrue('no unknown flag', not Got.OutcomeUnknown);
        AssertTrue('no pool wait flag',
          not Got.PoolWaitTimedOut);
        AssertTrue('elapsed is non-negative',
          Got.ElapsedNs >= Int64(0));
      finally
        Sets.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TO4ObservedSetTests.TestPoolOwnedSuccess;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Conn: TSqlConnection;
  Obs: TSqlRecordingObserver;
  Sets: TSqlCommandSet;
  Res: TSqlCommandResults;
  Start: TSqlObservationStart;
  Got: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 2);
  try
    Conn := Pool.Acquire(SqlNoDeadline());
    try
      Obs := TSqlRecordingObserver.Create(False);
      try
        Sets := NewObservedCommandSet(
          AsCommands(Conn).CreateCommandSet(), Obs, O4Target(),
          'o4pool');
        try
          Sets.Add(UpdateStmt(Conn, 1));
          Sets.Add(UpdateStmt(Conn, 2));
          Res := Sets.Exec(SqlNoDeadline());
          try
            AssertEquals('two pooled results', 2, Res.Count);
          finally
            Res.Free();
          end;
          AssertTrue('pooled set committed',
            Sets.Outcome = scoCommitted);
          AssertEquals('one begin one commit', 1,
            Fake.KindCount(fckBegin));
          AssertEquals('one commit', 1,
            Fake.KindCount(fckCommit));
          Start := Obs.LastStart();
          AssertEquals('pool name carried', 'o4pool',
            Start.PoolName);
          Got := Obs.LastResult();
          AssertTrue('pooled success',
            Got.Outcome = sooSucceeded);
          AssertEquals('pooled rows summed', Int64(2),
            Got.RowsAffected);
        finally
          Sets.Free();
        end;
      finally
        Obs.Free();
      end;
    finally
      Conn.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TO4ObservedSetTests.TestJoinedDefersToCaller;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Obs: TSqlRecordingObserver;
  Sets: TSqlCommandSet;
  Res: TSqlCommandResults;
  Got: TSqlObservationResult;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      Obs := TSqlRecordingObserver.Create(False);
      try
        Sets := NewObservedCommandSet(
          AsCommands(Tx).CreateCommandSet(), Obs, O4Target(),
          '');
        try
          Sets.Add(UpdateStmt(Tx, 1));
          Sets.Add(UpdateStmt(Tx, 2));
          Res := Sets.Exec();
          try
            AssertEquals('two joined results', 2, Res.Count);
          finally
            Res.Free();
          end;
          AssertTrue('joined outcome is caller-owned',
            Sets.Outcome = scoCallerOwned);
          Got := Obs.LastResult();
          AssertTrue('joined success',
            Got.Outcome = sooSucceeded);
          AssertEquals('joined rows summed', Int64(2),
            Got.RowsAffected);
          AssertTrue('caller tx still active',
            Tx.State = stActive);
          Tx.Commit(SqlNoDeadline());
          AssertTrue('caller commits afterwards',
            Tx.State = stCommitted);
        finally
          Sets.Free();
        end;
      finally
        Obs.Free();
      end;
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TO4ObservedSetTests.TestNamedSavepointRecovery;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Obs: TSqlRecordingObserver;
  Sets: TSqlCommandSet;
  S: TSqlFakeSession;
  Res: TSqlCommandResult;
  Raised: Boolean;
  Start: TSqlObservationStart;
  Got: TSqlObservationResult;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      S := Fake.LastSession();
      Obs := TSqlRecordingObserver.Create(False);
      try
        Sets := NewObservedCommandSet(
          AsCommands(Tx).CreateCommandSet('ship_order'), Obs,
          O4Target(), '');
        try
          Sets.Add(UpdateStmt(Tx, 2));
          Sets.Add(UpdateStmt(Tx, 3));
          S.FailAfterExec := FakeError('XX000', 'audit boom',
            sdUsable);
          Raised := False;
          try
            Sets.Exec().Free();
          except
            on E: ESqlError do
            begin
              Raised := True;
              AssertEquals('original message kept', 'audit boom',
                E.Message);
            end;
          end;
          AssertTrue('set failure raises', Raised);
          AssertTrue('joined outcome caller-owned',
            Sets.Outcome = scoCallerOwned);
          AssertEquals('one completion after recovery', 1,
            Obs.FinishCount());
          Start := Obs.LastStart();
          AssertTrue('recovery operation is command-set',
            Start.Operation = sooCommandSet);
          Got := Obs.LastResult();
          AssertTrue('recovery finish failed',
            Got.Outcome = sooFailed);
          AssertEquals('recovery error type', 'ESqlError',
            Got.ErrorType);
          AssertEquals('recovery sqlstate kept', 'XX000',
            Got.SqlState);
          AssertEquals('recovery rows unavailable', Int64(-1),
            Got.RowsAffected);
          AssertTrue('recovery outcome known',
            not Got.OutcomeUnknown);
          S.FailAfterExec := NoFakeError();
          Res := Tx.Exec('update t set a = 3', ZeroParams(),
            SqlNoDeadline());
          AssertTrue('write runs after recovery',
            Res.HasRowsAffected);
          Tx.Commit(SqlNoDeadline());
          AssertTrue('caller commits after recovery',
            Tx.State = stCommitted);
        finally
          Sets.Free();
        end;
      finally
        Obs.Free();
      end;
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TO4ObservedSetTests.TestPreflightRejection;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Obs: TSqlRecordingObserver;
  Sets: TSqlCommandSet;
  Bad: TSqlStatement;
  Res: TSqlCommandResult;
  Raised: Boolean;
  Got: TSqlObservationResult;
begin
  OpenDirect(Fake, DB);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Sets := NewObservedCommandSet(
        AsCommands(DB).CreateCommandSet(), Obs, O4Target(), '');
      try
        Sets.Add(UpdateStmt(DB, 1));
        Bad := DB.Prepare('update t set a = :a, b = :b');
        Bad.Bind('a', Int64(1));
        Sets.Add(Bad);
        Raised := False;
        try
          Sets.Exec().Free();
        except
          on E: ESqlBindingError do
            Raised := True;
        end;
        AssertTrue('preflight failure raises', Raised);
        AssertEquals('zero writes from rejected set', 0,
          Fake.KindCount(fckExec));
        AssertEquals('zero bindings on pure failure', 0,
          Fake.KindCount(fckBind));
        AssertTrue('owned set not committed after failure',
          Sets.Outcome = scoNotCommitted);
        AssertEquals('one completion after rejection', 1,
          Obs.FinishCount());
        Got := Obs.LastResult();
        AssertTrue('rejection finish failed',
          Got.Outcome = sooFailed);
        AssertEquals('rejection error type', 'ESqlBindingError',
          Got.ErrorType);
        AssertEquals('rejection rows unavailable', Int64(-1),
          Got.RowsAffected);
        Res := DB.Exec('select 1', ZeroParams(),
          SqlNoDeadline());
        AssertTrue('connection still usable',
          Res.HasRowsAffected);
      finally
        Sets.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TO4ObservedSetTests.TestPartialFailure;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Conn: TSqlConnection;
  Obs: TSqlRecordingObserver;
  Sets: TSqlCommandSet;
  S: TSqlFakeSession;
  Raised: Boolean;
  Got: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Conn := Pool.Acquire(SqlNoDeadline());
    try
      S := Fake.LastSession();
      S.FailAfterExec := FakeError('XX000', 'set boom',
        sdUsable);
      Obs := TSqlRecordingObserver.Create(False);
      try
        Sets := NewObservedCommandSet(
          AsCommands(Conn).CreateCommandSet(), Obs, O4Target(),
          'o4pool');
        try
          Sets.Add(UpdateStmt(Conn, 1));
          Sets.Add(UpdateStmt(Conn, 2));
          Raised := False;
          try
            Sets.Exec().Free();
          except
            on E: ESqlError do
            begin
              Raised := True;
              AssertEquals('failing command index', 0,
                E.CommandIndex);
            end;
          end;
          AssertTrue('set failure raises', Raised);
          AssertTrue('owned set not committed',
            Sets.Outcome = scoNotCommitted);
          AssertEquals('one completion after partial failure',
            1, Obs.FinishCount());
          Got := Obs.LastResult();
          AssertTrue('partial failure finish failed',
            Got.Outcome = sooFailed);
          AssertEquals('partial failure type', 'ESqlError',
            Got.ErrorType);
          AssertEquals('partial failure sqlstate', 'XX000',
            Got.SqlState);
        finally
          Sets.Free();
        end;
      finally
        Obs.Free();
      end;
    finally
      Conn.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TO4ObservedSetTests.TestCancelOwned;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Conn: TSqlConnection;
  Obs: TSqlRecordingObserver;
  Sets: TSqlCommandSet;
  S: TSqlFakeSession;
  Raised: Boolean;
  Got: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Conn := Pool.Acquire(SqlNoDeadline());
    try
      S := Fake.LastSession();
      S.FailExecCancelAt := 1;
      Obs := TSqlRecordingObserver.Create(False);
      try
        Sets := NewObservedCommandSet(
          AsCommands(Conn).CreateCommandSet(), Obs, O4Target(),
          'o4pool');
        try
          Sets.Add(UpdateStmt(Conn, 1));
          Raised := False;
          try
            Sets.Exec().Free();
          except
            on E: EFiberCancelled do
              Raised := True;
          end;
          AssertTrue('cancel preserved in observed set',
            Raised);
          AssertTrue('owned set not committed',
            Sets.Outcome = scoNotCommitted);
          AssertEquals('one completion after cancel', 1,
            Obs.FinishCount());
          Got := Obs.LastResult();
          AssertTrue('cancel finish cancelled',
            Got.Outcome = sooCancelled);
          AssertTrue('cancel outcome is known',
            not Got.OutcomeUnknown);
          AssertEquals('cancel rows unavailable', Int64(-1),
            Got.RowsAffected);
        finally
          Sets.Free();
        end;
      finally
        Obs.Free();
      end;
    finally
      Conn.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TO4ObservedSetTests.TestLostAckToCancelUnknown;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Conn: TSqlConnection;
  Obs: TSqlRecordingObserver;
  Sets: TSqlCommandSet;
  S: TSqlFakeSession;
  Raised: Boolean;
  Got: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Conn := Pool.Acquire(SqlNoDeadline());
    try
      S := Fake.LastSession();
      S.LoseCommitAckToCancel := True;
      Obs := TSqlRecordingObserver.Create(False);
      try
        Sets := NewObservedCommandSet(
          AsCommands(Conn).CreateCommandSet(), Obs, O4Target(),
          'o4pool');
        try
          Sets.Add(UpdateStmt(Conn, 1));
          Raised := False;
          try
            Sets.Exec().Free();
          except
            on E: EFiberCancelled do
              Raised := True;
          end;
          AssertTrue('cancel preserved on lost ack', Raised);
          AssertTrue('outcome unknown',
            Sets.Outcome = scoUnknown);
          AssertEquals('one completion after lost ack', 1,
            Obs.FinishCount());
          Got := Obs.LastResult();
          AssertTrue('lost ack finish cancelled',
            Got.Outcome = sooCancelled);
          AssertTrue('lost ack finish is unknown-outcome',
            Got.OutcomeUnknown);
          AssertEquals('lost ack rows unavailable', Int64(-1),
            Got.RowsAffected);
        finally
          Sets.Free();
        end;
      finally
        Obs.Free();
      end;
    finally
      Conn.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TO4ObservedSetTests.TestLostAckUnknown;
var
  Fake: TO4LoseAckConnector;
  Pool: TSqlPool;
  Obs: TSqlRecordingObserver;
  Sets: TSqlCommandSet;
  Raised: Boolean;
  Got: TSqlObservationResult;
begin
  Fake := TO4LoseAckConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Sets := NewObservedCommandSet(
        AsCommands(Pool).CreateCommandSet(), Obs, O4Target(),
        'o4pool');
      try
        Sets.Add(UpdateStmt(Pool, 1));
        Raised := False;
        try
          Sets.Exec().Free();
        except
          on E: ESqlUnknownOutcomeError do
            Raised := True;
        end;
        AssertTrue('unknown commit surfaces', Raised);
        AssertTrue('outcome unknown',
          Sets.Outcome = scoUnknown);
        AssertEquals('one completion after unknown commit', 1,
          Obs.FinishCount());
        Got := Obs.LastResult();
        AssertTrue('unknown finish failed',
          Got.Outcome = sooFailed);
        AssertTrue('unknown finish flagged',
          Got.OutcomeUnknown);
      finally
        Sets.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TO4ObservedSetTests.TestBatchFoldSums;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Obs: TSqlRecordingObserver;
  Sets: TSqlCommandSet;
  S: TSqlFakeSession;
  Res: TSqlCommandResults;
  Got: TSqlObservationResult;
begin
  OpenDirect(Fake, DB);
  try
    S := Fake.LastSession();
    S.RowsAffected := 2;
    Obs := TSqlRecordingObserver.Create(False);
    try
      Sets := NewObservedCommandSet(
        AsCommands(DB).CreateCommandSet(), Obs, O4Target(), '');
      try
        Sets.Add(UpdateStmt(DB, 9));
        Sets.Add(UpdateBatch(DB));
        Res := Sets.Exec();
        try
          AssertEquals('one result per Add', 2, Res.Count);
          AssertTrue('single known', Res[0].HasRowsAffected);
          AssertTrue('folded known', Res[1].HasRowsAffected);
        finally
          Res.Free();
        end;
        AssertTrue('set committed',
          Sets.Outcome = scoCommitted);
        Got := Obs.LastResult();
        AssertTrue('batch success', Got.Outcome = sooSucceeded);
        AssertEquals('folded sum across adds', Int64(2 + 2 + 2),
          Got.RowsAffected);
      finally
        Sets.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TO4ObservedSetTests.TestEmptySetExec;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Obs: TSqlRecordingObserver;
  Sets: TSqlCommandSet;
  Res: TSqlCommandResults;
  Start: TSqlObservationStart;
  Got: TSqlObservationResult;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Sets := NewObservedCommandSet(
        AsCommands(Pool).CreateCommandSet(), Obs, O4Target(),
        'o4pool');
      try
        Res := Sets.Exec();
        try
          AssertEquals('empty set maps to empty list', 0,
            Res.Count);
        finally
          Res.Free();
        end;
        AssertTrue('empty owned set not committed',
          Sets.Outcome = scoNotCommitted);
        AssertEquals('one start for empty submission', 1,
          Obs.StartCount());
        AssertEquals('one finish for empty submission', 1,
          Obs.FinishCount());
        Start := Obs.LastStart();
        AssertEquals('empty batch size', 0, Start.BatchSize);
        Got := Obs.LastResult();
        AssertTrue('empty success', Got.Outcome = sooSucceeded);
        AssertEquals('empty rows zero', Int64(0),
          Got.RowsAffected);
        AssertEquals('empty set obtains no lease', 0,
          Fake.KindCount(fckOpen));
      finally
        Sets.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

procedure TO4ObservedSetTests.TestAbandonWithoutExecEmitsNothing;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Obs: TSqlRecordingObserver;
  Sets: TSqlCommandSet;
begin
  OpenDirect(Fake, DB);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Sets := NewObservedCommandSet(
        AsCommands(DB).CreateCommandSet(), Obs, O4Target(), '');
      try
        Sets.Add(UpdateStmt(DB, 1));
        Sets.Close();
        AssertEquals('abandon emits no starts', 0,
          Obs.StartCount());
        AssertEquals('abandon emits no finishes', 0,
          Obs.FinishCount());
        AssertTrue('abandoned owned set not committed',
          Sets.Outcome = scoNotCommitted);
      finally
        Sets.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TO4ObservedSetTests.TestThrowingObserverPreserved;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Obs: TSqlThrowingObserver;
  Sets: TSqlCommandSet;
  Res: TSqlCommandResults;
  S: TSqlFakeSession;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    S := Fake.LastSession();
    Obs := TSqlThrowingObserver.Create();
    try
      Sets := NewObservedCommandSet(
        AsCommands(DB).CreateCommandSet(), Obs, O4Target(), '');
      try
        Sets.Add(UpdateStmt(DB, 1));
        Sets.Add(UpdateStmt(DB, 2));
        Res := Sets.Exec();
        try
          AssertEquals('results intact under throwing observer',
            2, Res.Count);
        finally
          Res.Free();
        end;
        AssertTrue('outcome intact under throwing observer',
          Sets.Outcome = scoCommitted);
      finally
        Sets.Free();
      end;
      S.FailAfterExec := FakeError('XX000', 'throwing boom',
        sdUsable);
      Sets := NewObservedCommandSet(
        AsCommands(DB).CreateCommandSet(), Obs, O4Target(), '');
      try
        Sets.Add(UpdateStmt(DB, 1));
        Raised := False;
        try
          Sets.Exec().Free();
        except
          on E: ESqlError do
          begin
            Raised := True;
            AssertEquals('original command index kept', 0,
              E.CommandIndex);
            AssertEquals('original message kept', 'throwing boom',
              E.Message);
          end;
        end;
        AssertTrue('error intact under throwing observer',
          Raised);
        AssertTrue('failure outcome intact',
          Sets.Outcome = scoNotCommitted);
      finally
        Sets.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TO4ObservedSetTests.TestNilStateCompletes;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Obs: TSqlRecordingObserver;
  Sets: TSqlCommandSet;
  Res: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    Obs := TSqlRecordingObserver.Create(True);
    try
      Sets := NewObservedCommandSet(
        AsCommands(DB).CreateCommandSet(), Obs, O4Target(), '');
      try
        Sets.Add(UpdateStmt(DB, 1));
        Res := Sets.Exec();
        try
          AssertEquals('one result under nil-state observer', 1,
            Res.Count);
        finally
          Res.Free();
        end;
        AssertEquals('completion runs on nil state', 1,
          Obs.FinishCount());
        AssertTrue('finish sees nil state',
          Obs.FinishState(0) = nil);
      finally
        Sets.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TO4ObservedSetTests.TestStatePairedToFinish;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Obs: TSqlRecordingObserver;
  Sets: TSqlCommandSet;
  Res: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    Obs := TSqlRecordingObserver.Create(False);
    try
      Sets := NewObservedCommandSet(
        AsCommands(DB).CreateCommandSet(), Obs, O4Target(), '');
      try
        Sets.Add(UpdateStmt(DB, 1));
        Res := Sets.Exec();
        Res.Free();
        AssertTrue('finish receives the start state',
          Obs.FinishState(0) = Obs.StartState(0));
        AssertTrue('paired state is live',
          Obs.StartState(0) <> nil);
      finally
        Sets.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

initialization
  RegisterTest(TO4ObservedSetTests);
end.
