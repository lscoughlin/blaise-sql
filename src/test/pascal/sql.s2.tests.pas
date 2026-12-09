{
  blaise-sql S2 tests: prepared statements and batches.

  Covers Prepare/PrepareBatch on pool, connection and transaction
  (through TSqlCommands receivers, capturing the pattern at
  preparation), delayed native preparation (no driver I/O before
  first execution), ordinary single-result Exec, and the batch path:
  AddBatch snapshots plus clears, unfinished bindings rejected,
  preflight of every entry before the first send, queue consumption
  without replay, scalar fallback order, the optional driver batch
  hook for nonempty queues only, acknowledged-count and entry-index
  reporting, cancellation without replay, statement reuse, row sets
  surviving their statement, and separate commands per Exec.
}

unit Sql.S2.Tests;

interface

uses
  async.fibers, blaise.testing, Sql.Client, Sql.Core, Sql.Driver, Sql.Pool,
  Sql.Test.Driver, Sql.Types, SysUtils;

type
  TS2BatchTests = class(TTestCase)
  published
    procedure TestFactoriesThroughCommands;
    procedure TestPatternCaptureAtPrepare;
    procedure TestNoDriverIoBeforeExecution;
    procedure TestEmptyBatchNoIo;
    procedure TestUnfinishedBindingsRejected;
    procedure TestPreflightBadLastEntryZeroSends;
    procedure TestScalarFallbackOrder;
    procedure TestDriverBatchPath;
    procedure TestDriverHookSkippedWhenEmpty;
    procedure TestFailSecondEntry;
    procedure TestCancelBetweenEntries;
    procedure TestFreshEntriesAfterSubmission;
    procedure TestRepeatAfterRebind;
    procedure TestRowsSurviveStatementDrop;
    procedure TestSeparateCommandPerExec;
    procedure TestTxBatchStaysInTransaction;
    procedure TestPoolBatchChecksOutPerExecution;
  end;

implementation

function ZeroParams: TSqlParamArray;
begin
  SetLength(Result, 0);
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

procedure QueueTwo(Batch: TBatchStatement);
begin
  Batch.Bind('id', Int64(1));
  Batch.Bind('total', '10');
  Batch.AddBatch();
  Batch.Bind('id', Int64(2));
  Batch.Bind('total', '20');
  Batch.AddBatch();
end;

function ExecResultsToCounts(
  const AResults: TSqlCommandResults): string;
var
  I: Int;
begin
  Result := '';
  for I := 0 to AResults.Count - 1 do
  begin
    if I > 0 then
      Result := Result + ',';
    if AResults[I].HasRowsAffected then
      Result := Result + IntToStr(AResults[I].RowsAffected)
    else
      Result := Result + '?';
  end;
end;

{ Factories on pool, connection and transaction through a
  TSqlCommands-typed receiver return the concrete siblings. }
procedure TS2BatchTests.TestFactoriesThroughCommands;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Pool: TSqlPool;
  Tx: TSqlTransaction;
  Cmds: TSqlCommands;
  Stmt: TSqlStatement;
  Batch: TBatchStatement;
  Conn: TSqlConnection;
begin
  OpenDirect(Fake, DB);
  try
    Cmds := DB;
    Stmt := Cmds.Prepare('select :a');
    AssertTrue('conn prepare returns a statement',
      Stmt is TSqlStatement);
    Batch := Cmds.PrepareBatch('update t set a = :a');
    AssertTrue('conn prepare-batch returns a batch',
      Batch is TBatchStatement);
    Stmt := DB.Prepare('select :a');
    Batch := DB.PrepareBatch('update t set a = :a');
    AssertTrue('direct factories agree', (Stmt is TSqlStatement) and
      (Batch is TBatchStatement));
  finally
    CloseDirect(Fake, DB);
  end;
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 2);
  try
    Cmds := Pool;
    Stmt := Cmds.Prepare('select :a');
    AssertTrue('pool prepare returns a statement',
      Stmt is TSqlStatement);
    Batch := Cmds.PrepareBatch('update t set a = :a');
    AssertTrue('pool prepare-batch returns a batch',
      Batch is TBatchStatement);
    Conn := Pool.Acquire(SqlNoDeadline());
    try
      Cmds := Conn;
      Tx := Conn.BeginTransaction(SqlDefaultTxOptions(),
        SqlNoDeadline());
      try
        Cmds := Tx;
        Stmt := Cmds.Prepare('select :a');
        AssertTrue('tx prepare returns a statement',
          Stmt is TSqlStatement);
        Batch := Cmds.PrepareBatch('update t set a = :a');
        AssertTrue('tx prepare-batch returns a batch',
          Batch is TBatchStatement);
      finally
        Tx.Free();
      end;
    finally
      Conn.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

{ Prepare captures the owner's pattern; later property changes do not
  rewrite the statement. }
procedure TS2BatchTests.TestPatternCaptureAtPrepare;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Batch: TBatchStatement;
  S: TSqlFakeSession;
  Snap: TSqlStatementSnapshot;
begin
  OpenDirect(Fake, DB);
  try
    DB.NamedVariablePattern := AtPrefix;
    Stmt := DB.Prepare('select @a');
    Batch := DB.PrepareBatch('update t set a = @a');
    Snap := Stmt.Snapshot();
    AssertTrue('statement captures at-prefix',
      Snap.Pattern = AtPrefix);
    Snap := Batch.Snapshot();
    AssertTrue('batch captures at-prefix', Snap.Pattern = AtPrefix);
    DB.NamedVariablePattern := Mustash;
    Stmt.Bind('a', Int64(1));
    Stmt.Exec();
    S := Fake.LastSession();
    AssertTrue('execution sends the captured pattern',
      S.LastBindPattern = AtPrefix);
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Native preparation is delayed until execution: preparing and
  binding touch no driver handle. }
procedure TS2BatchTests.TestNoDriverIoBeforeExecution;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Batch: TBatchStatement;
begin
  OpenDirect(Fake, DB);
  try
    Stmt := DB.Prepare('select :a');
    Stmt.Bind('a', Int64(1));
    Batch := DB.PrepareBatch('update t set a = :a');
    Batch.Bind('a', Int64(2));
    Batch.AddBatch();
    AssertEquals('zero binds before execution', 0,
      Fake.KindCount(fckBind));
    AssertEquals('zero execs before execution', 0,
      Fake.KindCount(fckExec));
    AssertEquals('zero checks before execution', 0,
      Fake.KindCount(fckCheckTx));
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A clean empty Batch.Exec returns an owned empty list without I/O,
  including on first use and after consumption. }
procedure TS2BatchTests.TestEmptyBatchNoIo;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Batch: TBatchStatement;
  Res: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    Batch := DB.PrepareBatch('update t set a = :a');
    Res := Batch.Exec();
    try
      AssertEquals('first empty exec returns no results', 0,
        Res.Count);
    finally
      Res.Free();
    end;
    AssertEquals('no binds on empty batch', 0,
      Fake.KindCount(fckBind));
    AssertEquals('no execs on empty batch', 0,
      Fake.KindCount(fckExec));
    AssertEquals('driver hook untouched when empty', 0,
      Fake.KindCount(fckTryBatch));
    Batch.Bind('a', Int64(1));
    Batch.AddBatch();
    Res := Batch.Exec();
    try
      AssertEquals('one result after queueing', 1, Res.Count);
    finally
      Res.Free();
    end;
    Res := Batch.Exec();
    try
      AssertEquals('empty again after consumption', 0, Res.Count);
    finally
      Res.Free();
    end;
    AssertEquals('only the queued entry executed', 1,
      Fake.KindCount(fckExec));
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Execution with a bound but unadded entry raises before any send
  and leaves the queue intact. }
procedure TS2BatchTests.TestUnfinishedBindingsRejected;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Batch: TBatchStatement;
  Res: TSqlCommandResults;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Batch := DB.PrepareBatch('update t set a = :a');
    Batch.Bind('a', Int64(1));
    Batch.AddBatch();
    Batch.Bind('a', Int64(2));
    Raised := False;
    try
      Res := Batch.Exec();
      Res.Free();
    except
      on E: ESqlBindingError do
        Raised := True;
    end;
    AssertTrue('unfinished entry raises', Raised);
    AssertEquals('queue intact after rejection', 1,
      Batch.QueuedCount());
    AssertEquals('zero sends on unfinished entry', 0,
      Fake.KindCount(fckExec));
    AssertEquals('zero binds on unfinished entry', 0,
      Fake.KindCount(fckBind));
    Batch.AddBatch();
    Res := Batch.Exec();
    try
      AssertEquals('both entries run after AddBatch', 2, Res.Count);
    finally
      Res.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Preflight validates every entry before the first send: a bad last
  entry sends nothing and the queue stays intact. }
procedure TS2BatchTests.TestPreflightBadLastEntryZeroSends;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Batch: TBatchStatement;
  Res: TSqlCommandResults;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Batch := DB.PrepareBatch('update t set a = :a, b = :b');
    Batch.Bind('a', Int64(1));
    Batch.Bind('b', Int64(1));
    Batch.AddBatch();
    Batch.Bind('a', Int64(2));
    Batch.Bind('b', Int64(2));
    Batch.AddBatch();
    Batch.Bind('a', Int64(3));
    Batch.AddBatch();
    Raised := False;
    try
      Res := Batch.Exec();
      Res.Free();
    except
      on E: ESqlBindingError do
        Raised := True;
    end;
    AssertTrue('bad last entry raises', Raised);
    AssertEquals('zero execs on preflight failure', 0,
      Fake.KindCount(fckExec));
    AssertEquals('zero binds on preflight failure', 0,
      Fake.KindCount(fckBind));
    AssertEquals('queue intact after preflight failure', 3,
      Batch.QueuedCount());
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Scalar fallback returns per-input results in order. }
procedure TS2BatchTests.TestScalarFallbackOrder;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  S: TSqlFakeSession;
  Batch: TBatchStatement;
  Res: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    S := Fake.LastSession();
    S.RowsAffected := 3;
    Batch := DB.PrepareBatch('update t set a = :a');
    Batch.Bind('a', Int64(1));
    Batch.AddBatch();
    Batch.Bind('a', Int64(2));
    Batch.AddBatch();
    Batch.Bind('a', Int64(3));
    Batch.AddBatch();
    Res := Batch.Exec();
    try
      AssertEquals('three results in order', '3,3,3',
        ExecResultsToCounts(Res));
    finally
      Res.Free();
    end;
    AssertEquals('driver hook consulted once', 1,
      Fake.KindCount(fckTryBatch));
    AssertEquals('three scalar executions', 3,
      Fake.KindCount(fckExec));
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A driver that accepts the batch runs the whole batch itself. }
procedure TS2BatchTests.TestDriverBatchPath;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  S: TSqlFakeSession;
  Batch: TBatchStatement;
  Res: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    S := Fake.LastSession();
    S.AcceptBatch := True;
    S.RowsAffected := 2;
    Batch := DB.PrepareBatch('update t set a = :a');
    Batch.Bind('a', Int64(1));
    Batch.AddBatch();
    Batch.Bind('a', Int64(2));
    Batch.AddBatch();
    Res := Batch.Exec();
    try
      AssertEquals('driver results in order', '2,2',
        ExecResultsToCounts(Res));
    finally
      Res.Free();
    end;
    AssertEquals('driver hook ran once', 1,
      Fake.KindCount(fckTryBatch));
    AssertEquals('no scalar fallback after accept', 0,
      Fake.KindCount(fckExec));
    AssertEquals('queue consumed by driver path', 0,
      Batch.QueuedCount());
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ The optional driver path is only dispatched for nonempty queues. }
procedure TS2BatchTests.TestDriverHookSkippedWhenEmpty;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  S: TSqlFakeSession;
  Batch: TBatchStatement;
  Res: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    S := Fake.LastSession();
    S.AcceptBatch := True;
    Batch := DB.PrepareBatch('update t set a = :a');
    Res := Batch.Exec();
    try
      AssertEquals('empty stays empty', 0, Res.Count);
    finally
      Res.Free();
    end;
    AssertEquals('hook skipped when empty', 0,
      Fake.KindCount(fckTryBatch));
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A failure in the second execution reports entry index 1 with one
  acknowledged entry, consumes the queue and never replays it. }
procedure TS2BatchTests.TestFailSecondEntry;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  S: TSqlFakeSession;
  Batch: TBatchStatement;
  Res: TSqlCommandResults;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    S := Fake.LastSession();
    Batch := DB.PrepareBatch(
      'update t set total = :total where id = :id');
    QueueTwo(Batch);
    S.FailExecAt := 2;
    S.FailExecError := FakeError('XX000', 'boom', sdUsable);
    Raised := False;
    try
      Res := Batch.Exec();
      Res.Free();
    except
      on E: ESqlError do
      begin
        Raised := True;
        AssertEquals('failing entry index', 1, E.EntryIndex);
        AssertEquals('acknowledged count', 1, E.AckedEntries);
        AssertEquals('original message kept', 'boom', E.Message);
      end;
    end;
    AssertTrue('second entry failure raises', Raised);
    AssertEquals('two sends then stop', 2, Fake.KindCount(fckExec));
    AssertEquals('queue consumed on failure', 0,
      Batch.QueuedCount());
    Res := Batch.Exec();
    try
      AssertEquals('no replay of consumed queue', 0, Res.Count);
    finally
      Res.Free();
    end;
    AssertEquals('still two sends after empty retry', 2,
      Fake.KindCount(fckExec));
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Cancellation between entries preserves EFiberCancelled exactly and
  never replays the consumed entries. }
procedure TS2BatchTests.TestCancelBetweenEntries;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  S: TSqlFakeSession;
  Batch: TBatchStatement;
  Res: TSqlCommandResults;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    S := Fake.LastSession();
    Batch := DB.PrepareBatch(
      'update t set total = :total where id = :id');
    QueueTwo(Batch);
    S.FailExecCancelAt := 2;
    Raised := False;
    try
      Res := Batch.Exec();
      Res.Free();
    except
      on E: EFiberCancelled do
        Raised := True;
    end;
    AssertTrue('cancellation propagates as EFiberCancelled', Raised);
    AssertEquals('queue consumed on cancel', 0,
      Batch.QueuedCount());
    Res := Batch.Exec();
    try
      AssertEquals('no replay after cancel', 0, Res.Count);
    finally
      Res.Free();
    end;
    AssertEquals('no further sends after cancel', 2,
      Fake.KindCount(fckExec));
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Fresh entries queue normally after a submission. }
procedure TS2BatchTests.TestFreshEntriesAfterSubmission;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Batch: TBatchStatement;
  Res: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    Batch := DB.PrepareBatch('update t set a = :a');
    Batch.Bind('a', Int64(1));
    Batch.AddBatch();
    Res := Batch.Exec();
    try
      AssertEquals('first submission runs', 1, Res.Count);
    finally
      Res.Free();
    end;
    Batch.Bind('a', Int64(2));
    Batch.AddBatch();
    Batch.Bind('a', Int64(3));
    Batch.AddBatch();
    Res := Batch.Exec();
    try
      AssertEquals('fresh entries run after submission', 2,
        Res.Count);
    finally
      Res.Free();
    end;
    AssertEquals('three sends total', 3, Fake.KindCount(fckExec));
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A prepared statement repeats after rebinding. }
procedure TS2BatchTests.TestRepeatAfterRebind;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Res: TSqlCommandResult;
begin
  OpenDirect(Fake, DB);
  try
    Stmt := DB.Prepare('update t set a = :a');
    Stmt.Bind('a', Int64(1));
    Res := Stmt.Exec();
    AssertTrue('first exec known', Res.HasRowsAffected);
    Stmt.Bind('a', Int64(2));
    Res := Stmt.Exec();
    AssertTrue('rebound exec known', Res.HasRowsAffected);
    AssertEquals('two separate commands', 2, Fake.KindCount(fckExec));
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Dropping a statement leaves its row set usable. }
procedure TS2BatchTests.TestRowsSurviveStatementDrop;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Rows: TSqlRowSet;
  Row: TSqlRow;
  Count: Int;
begin
  OpenDirect(Fake, DB);
  try
    Fake.CursorColumns := FakeTwoColumns();
    Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
    Stmt := DB.Prepare('select id, total from t');
    Rows := Stmt.Query();
    Stmt.Free();
    Stmt := nil;
    try
      Count := 0;
      for Row in Rows do
        Count := Count + 1;
      AssertEquals('both rows survive the drop', 2, Count);
    finally
      Rows.Close();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Each ordinary Exec submits a separate command, even reusing SQL. }
procedure TS2BatchTests.TestSeparateCommandPerExec;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Res: TSqlCommandResult;
begin
  OpenDirect(Fake, DB);
  try
    Stmt := DB.Prepare('update t set a = :a');
    Stmt.Bind('a', Int64(1));
    Res := Stmt.Exec();
    Res := Stmt.Exec();
    AssertEquals('two commands for two execs', 2,
      Fake.KindCount(fckExec));
    AssertEquals('bound twice', 2, Fake.KindCount(fckBind));
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A transaction batch runs inside the caller transaction: no extra
  begin, and a failure marks the transaction rollback-required. }
procedure TS2BatchTests.TestTxBatchStaysInTransaction;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Batch: TBatchStatement;
  Res: TSqlCommandResults;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      Batch := Tx.PrepareBatch(
        'update t set total = :total where id = :id');
      QueueTwo(Batch);
      Res := Batch.Exec();
      try
        AssertEquals('two results in tx', 2, Res.Count);
      finally
        Res.Free();
      end;
      AssertEquals('one begin for tx and batch', 1,
        Fake.KindCount(fckBegin));
      AssertEquals('tx still active', Ord(stActive),
        Ord(Tx.State));
      Raised := False;
      try
        Batch.Bind('id', Int64(9));
        Batch.Bind('total', '90');
        Batch.AddBatch();
        Fake.LastSession().FailExecAt := 3;
        Fake.LastSession().FailExecError := FakeError('XX000',
          'tx boom', sdUsable);
        Res := Batch.Exec();
        Res.Free();
      except
        on E: ESqlError do
          Raised := True;
      end;
      AssertTrue('tx batch failure raises', Raised);
      AssertEquals('tx rollback-required after batch failure',
        Ord(stRollbackRequired), Ord(Tx.State));
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A pool batch checks out one physical session per execution. }
procedure TS2BatchTests.TestPoolBatchChecksOutPerExecution;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Batch: TBatchStatement;
  Res: TSqlCommandResults;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 2);
  try
    Batch := Pool.PrepareBatch('update t set a = :a');
    Batch.Bind('a', Int64(1));
    Batch.AddBatch();
    Res := Batch.Exec();
    try
      AssertEquals('pool batch runs', 1, Res.Count);
    finally
      Res.Free();
    end;
    AssertEquals('one session opened', 1, Fake.KindCount(fckOpen));
    Batch.Bind('a', Int64(2));
    Batch.AddBatch();
    Res := Batch.Exec();
    try
      AssertEquals('pool batch reruns', 1, Res.Count);
    finally
      Res.Free();
    end;
    AssertEquals('physical session reused', 1,
      Fake.KindCount(fckOpen));
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

initialization
  RegisterTest(TS2BatchTests);

end.
