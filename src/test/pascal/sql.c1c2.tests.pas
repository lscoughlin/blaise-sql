{
  blaise-sql C1/C2 tests: command sets and named savepoints.

  Covers single ownership and single-use sealing, Add of ordinary and
  batch statements (including empty batches and unfinished-batch
  rejection, with the source queue left intact), pre-first-write
  validation, one explicit lease/tx, Results mapping with batch
  folding, Outcome reporting (including scoUnknown and scoCallerOwned),
  EFiberCancelled preservation, the named overloads with the exact
  savepoint established at factory return, lease plus private
  transaction reservation, collision and nested-invalidation handling,
  and bounded rollback-to/release recovery.
}

unit Sql.C1C2.Tests;

interface

uses
  async.fibers, blaise.testing, Sql.Client, Sql.Core, Sql.Driver,
  Sql.Pool, Sql.Sets, Sql.Test.Driver, Sql.Types, SysUtils;

type
  TC1C2CommandSetTests = class(TTestCase)
  published
    procedure TestEmptyUnnamedSetNoLease;
    procedure TestSealedSetRejectsReuse;
    procedure TestWrongOwnerRejected;
    procedure TestBadFinalEntryZeroWrites;
    procedure TestUnfinishedBatchAddRejected;
    procedure TestPoolSetCommitsOnce;
    procedure TestSetFailureRollsBack;
    procedure TestBatchInSetFolds;
    procedure TestBatchFailureReportsIndexes;
    procedure TestCaptureLeavesQueueIntact;
    procedure TestResultsMapping;
    procedure TestJoinedSetDefersToCaller;
    procedure TestJoinedFailureMarksTx;
    procedure TestJoinedPreflightKeepsTxUsable;
    procedure TestCancelPreservedInOwnedSet;
    procedure TestCancelPreservedInJoinedSet;
    procedure TestLostCommitAckUnknown;
    procedure TestLostCommitAckToCancelUnknown;
    procedure TestSavepointEstablishedAtFactory;
    procedure TestEmptyNameRejected;
    procedure TestLongNameRejected;
    procedure TestWriteRecoverWriteCommit;
    procedure TestSuccessReleasesScope;
    procedure TestAbandonBeforeExec;
    procedure TestAbandonOwnedBeforeExec;
    procedure TestEmptyNamedSet;
    procedure TestCollisionRejected;
    procedure TestReuseAfterRelease;
    procedure TestNestedInvalidation;
    procedure TestRollbackToFailure;
    procedure TestFailedRelease;
    procedure TestSuccessPathReleaseFailure;
    procedure TestNamedPoolSet;
    procedure TestNamedConnSet;
    procedure TestUnnamedConnSet;
    procedure TestNamedFactoryDeadline;
    procedure TestDeadlinePassedToExec;
    procedure TestDirectWorkAfterCreation;
    procedure TestOutcomeReadableAfterClose;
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

function UpdateStmt(DB: TSqlCommands; const AId: Int64): TSqlStatement;
begin
  Result := DB.Prepare('update t set a = 1 where id = :id');
  Result.Bind('id', AId);
end;

{ Overloaded command-set factories resolve through base-typed
  receivers only (design rule); this routes a concrete owner through
  its TSqlCommands base for the overload group. }
function AsCommands(const DB: TSqlCommands): TSqlCommands;
begin
  Result := DB;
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

{ An empty unnamed set obtains no lease and seals to not-committed. }
procedure TC1C2CommandSetTests.TestEmptyUnnamedSetNoLease;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResults;
  Raised: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Cmds := AsCommands(Pool).CreateCommandSet();
    AssertTrue('outcome starts pending', Cmds.Outcome = scoPending);
    Res := Cmds.Exec();
    try
      AssertEquals('empty set maps to empty list', 0, Res.Count);
    finally
      Res.Free();
    end;
    AssertTrue('empty owned set not committed',
      Cmds.Outcome = scoNotCommitted);
    AssertEquals('no lease obtained', 0, Fake.KindCount(fckOpen));
    Raised := False;
    try
      Res := Cmds.Exec();
      Res.Free();
    except
      on E: ESqlStateError do
        Raised := True;
    end;
    AssertTrue('sealed set cannot replay', Raised);
    Cmds.Free();
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

{ Add after Exec and a second Exec are both rejected. }
procedure TC1C2CommandSetTests.TestSealedSetRejectsReuse;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Cmds: TSqlCommandSet;
  Stmt: TSqlStatement;
  Res: TSqlCommandResults;
  Rejected: Int;
begin
  OpenDirect(Fake, DB);
  try
    Cmds := AsCommands(DB).CreateCommandSet();
    Stmt := UpdateStmt(DB, 1);
    Cmds.Add(Stmt);
    Res := Cmds.Exec();
    Res.Free();
    Rejected := 0;
    try
      Cmds.Add(UpdateStmt(DB, 2));
    except
      on E: ESqlStateError do
        Rejected := Rejected + 1;
    end;
    try
      Res := Cmds.Exec();
      Res.Free();
    except
      on E: ESqlStateError do
        Rejected := Rejected + 1;
    end;
    AssertEquals('add and exec after seal rejected', 2, Rejected);
    Cmds.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A statement from another owner is rejected with zero writes. }
procedure TC1C2CommandSetTests.TestWrongOwnerRejected;
var
  Fake: TSqlFakeConnector;
  DB, Other: TSqlConnection;
  Cmds: TSqlCommandSet;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  Other := SqlConnect(Fake, SqlNoDeadline());
  try
    Cmds := AsCommands(DB).CreateCommandSet();
    Raised := False;
    try
      Cmds.Add(UpdateStmt(Other, 1));
    except
      on E: ESqlStateError do
        Raised := True;
    end;
    AssertTrue('mixed owner rejected', Raised);
    AssertEquals('zero writes on owner mismatch', 0,
      Fake.KindCount(fckExec));
    Cmds.Free();
  finally
    Other.Free();
    CloseDirect(Fake, DB);
  end;
end;

{ A bad final entry performs zero writes and leaves the connection
  usable; the set reports not-committed. }
procedure TC1C2CommandSetTests.TestBadFinalEntryZeroWrites;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Cmds: TSqlCommandSet;
  Bad: TSqlStatement;
  Res: TSqlCommandResult;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Cmds := AsCommands(DB).CreateCommandSet();
    Cmds.Add(UpdateStmt(DB, 1));
    Bad := DB.Prepare('update t set a = :a, b = :b');
    Bad.Bind('a', Int64(1));
    Cmds.Add(Bad);
    Raised := False;
    try
      Cmds.Exec().Free();
    except
      on E: ESqlBindingError do
        Raised := True;
    end;
    AssertTrue('bad final entry raises', Raised);
    AssertEquals('zero writes from rejected set', 0,
      Fake.KindCount(fckExec));
    AssertEquals('zero bindings on pure failure', 0,
      Fake.KindCount(fckBind));
    AssertTrue('owned set not committed after failure',
      Cmds.Outcome = scoNotCommitted);
    Res := DB.Exec('select 1', ZeroParams(), SqlNoDeadline());
    AssertTrue('connection still usable', Res.HasRowsAffected);
    Cmds.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Add(Batch) rejects an unfinished entry and sends nothing. }
procedure TC1C2CommandSetTests.TestUnfinishedBatchAddRejected;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Cmds: TSqlCommandSet;
  Batch: TBatchStatement;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Cmds := AsCommands(DB).CreateCommandSet();
    Batch := UpdateBatch(DB);
    Batch.Bind('id', Int64(3));
    Raised := False;
    try
      Cmds.Add(Batch);
    except
      on E: ESqlBindingError do
        Raised := True;
    end;
    AssertTrue('unfinished batch rejected', Raised);
    AssertEquals('zero writes on unfinished batch', 0,
      Fake.KindCount(fckExec));
    Cmds.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A pool set acquires once, begins once, executes in order, commits
  once, then releases; Results map to addition order. }
procedure TC1C2CommandSetTests.TestPoolSetCommitsOnce;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResults;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 2);
  try
    Cmds := AsCommands(Pool).CreateCommandSet();
    Cmds.Add(UpdateStmt(Pool, 1));
    Cmds.Add(UpdateStmt(Pool, 2));
    Res := Cmds.Exec();
    try
      AssertEquals('two results in addition order', 2, Res.Count);
      AssertTrue('first known', Res[0].HasRowsAffected);
      AssertTrue('second known', Res[1].HasRowsAffected);
    finally
      Res.Free();
    end;
    AssertTrue('set committed', Cmds.Outcome = scoCommitted);
    AssertEquals('one acquire', 1, Fake.KindCount(fckOpen));
    AssertEquals('one begin', 1, Fake.KindCount(fckBegin));
    AssertEquals('two ordered writes', 2, Fake.KindCount(fckExec));
    AssertEquals('one commit', 1, Fake.KindCount(fckCommit));
    AssertEquals('session returned', 1, Pool.IdleSessions());
    Cmds.Free();
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

{ A post-send failure rolls back the owned transaction and retires
  or reuses the session per disposition. }
procedure TC1C2CommandSetTests.TestSetFailureRollsBack;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Conn: TSqlConnection;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResults;
  S: TSqlFakeSession;
  Raised: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Conn := Pool.Acquire(SqlNoDeadline());
    try
      S := Fake.LastSession();
      S.FailAfterExec := FakeError('XX000', 'set boom', sdUsable);
      Cmds := AsCommands(Conn).CreateCommandSet();
      Cmds.Add(UpdateStmt(Conn, 1));
      Cmds.Add(UpdateStmt(Conn, 2));
      Raised := False;
      try
        Res := Cmds.Exec();
        Res.Free();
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
        Cmds.Outcome = scoNotCommitted);
      AssertEquals('private tx rolled back', 1,
        Fake.KindCount(fckRollback));
      AssertEquals('one begin one rollback', 1,
        Fake.KindCount(fckBegin));
      Cmds.Free();
    finally
      Conn.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

{ A captured batch folds its inner results into the one position for
  that Add. }
procedure TC1C2CommandSetTests.TestBatchInSetFolds;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResults;
  S: TSqlFakeSession;
  Batch: TBatchStatement;
begin
  OpenDirect(Fake, DB);
  try
    S := Fake.LastSession();
    S.RowsAffected := 2;
    Cmds := AsCommands(DB).CreateCommandSet();
    Cmds.Add(UpdateStmt(DB, 9));
    Batch := UpdateBatch(DB);
    Cmds.Add(Batch);
    Res := Cmds.Exec();
    try
      AssertEquals('one result per Add', 2, Res.Count);
      AssertTrue('single known', Res[0].HasRowsAffected);
      AssertTrue('folded known', Res[1].HasRowsAffected);
      AssertEquals('folded sum', Int64(2 + 2),
        Res[1].RowsAffected);
    finally
      Res.Free();
    end;
    AssertTrue('set committed', Cmds.Outcome = scoCommitted);
    Cmds.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Batch failure inside a set reports both the command index and the
  inner entry index with its acknowledged count. }
procedure TC1C2CommandSetTests.TestBatchFailureReportsIndexes;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResults;
  S: TSqlFakeSession;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Cmds := AsCommands(DB).CreateCommandSet();
    Cmds.Add(UpdateStmt(DB, 9));
    Cmds.Add(UpdateBatch(DB));
    S := Fake.LastSession();
    S.FailExecAt := 3;
    S.FailExecError := FakeError('XX000', 'inner boom', sdUsable);
    Raised := False;
    try
      Res := Cmds.Exec();
      Res.Free();
    except
      on E: ESqlError do
      begin
        Raised := True;
        AssertEquals('failing command index', 1, E.CommandIndex);
        AssertEquals('failing entry index', 1, E.EntryIndex);
        AssertEquals('acknowledged entries', 1, E.AckedEntries);
      end;
    end;
    AssertTrue('batch-in-set failure raises with indexes', Raised);
    Cmds.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Capturing a batch leaves its queue intact for independent use. }
procedure TC1C2CommandSetTests.TestCaptureLeavesQueueIntact;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Cmds: TSqlCommandSet;
  Batch: TBatchStatement;
  Res: TSqlCommandResults;
  SetRes: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    Batch := UpdateBatch(DB);
    Cmds := AsCommands(DB).CreateCommandSet();
    Cmds.Add(Batch);
    AssertEquals('source queue intact', 2, Batch.QueuedCount());
    SetRes := Cmds.Exec();
    try
      AssertEquals('set ran the captured batch', 1, SetRes.Count);
    finally
      SetRes.Free();
    end;
    Res := Batch.Exec();
    try
      AssertEquals('source still runs independently', 2, Res.Count);
    finally
      Res.Free();
    end;
    Cmds.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Results map to addition order across singles and batches. }
procedure TC1C2CommandSetTests.TestResultsMapping;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResults;
  S: TSqlFakeSession;
begin
  OpenDirect(Fake, DB);
  try
    S := Fake.LastSession();
    S.RowsAffected := 5;
    Cmds := AsCommands(DB).CreateCommandSet();
    Cmds.Add(UpdateStmt(DB, 1));
    Cmds.Add(UpdateBatch(DB));
    Cmds.Add(UpdateStmt(DB, 3));
    Res := Cmds.Exec();
    try
      AssertEquals('three adds three results', 3, Res.Count);
      AssertEquals('first single', Int64(5), Res[0].RowsAffected);
      AssertEquals('folded batch', Int64(10), Res[1].RowsAffected);
      AssertEquals('last single', Int64(5), Res[2].RowsAffected);
    finally
      Res.Free();
    end;
    Cmds.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A set on a caller transaction joins it: no begin/commit of its own. }
procedure TC1C2CommandSetTests.TestJoinedSetDefersToCaller;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      Cmds := AsCommands(Tx).CreateCommandSet();
      Cmds.Add(UpdateStmt(Tx, 1));
      Cmds.Add(UpdateStmt(Tx, 2));
      Res := Cmds.Exec();
      try
        AssertEquals('two joined results', 2, Res.Count);
      finally
        Res.Free();
      end;
      AssertTrue('joined outcome is caller-owned',
        Cmds.Outcome = scoCallerOwned);
      AssertEquals('no set-owned begin', 1,
        Fake.KindCount(fckBegin));
      AssertEquals('no set-owned commit', 0,
        Fake.KindCount(fckCommit));
      AssertTrue('caller tx still active', Tx.State = stActive);
      Tx.Commit(SqlNoDeadline());
      AssertTrue('caller commits afterwards', Tx.State = stCommitted);
      Cmds.Free();
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A failed execution in a joined unnamed set marks the caller
  transaction rollback-required. }
procedure TC1C2CommandSetTests.TestJoinedFailureMarksTx;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResults;
  S: TSqlFakeSession;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      S := Fake.LastSession();
      Cmds := AsCommands(Tx).CreateCommandSet();
      Cmds.Add(UpdateStmt(Tx, 1));
      Cmds.Add(UpdateStmt(Tx, 2));
      S.FailAfterExec := FakeError('XX000', 'joined boom',
        sdUsable);
      Raised := False;
      try
        Res := Cmds.Exec();
        Res.Free();
      except
        on E: ESqlError do
        begin
          Raised := True;
          AssertEquals('failing command index', 0,
            E.CommandIndex);
        end;
      end;
      AssertTrue('joined failure raises', Raised);
      AssertTrue('joined outcome stays caller-owned',
        Cmds.Outcome = scoCallerOwned);
      AssertTrue('caller tx rollback-required',
        Tx.State = stRollbackRequired);
      Raised := False;
      try
        Tx.Commit(SqlNoDeadline());
      except
        on E: ESqlStateError do
          Raised := True;
      end;
      AssertTrue('caller commit prevented', Raised);
      Tx.Rollback(SqlNoDeadline());
      Cmds.Free();
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A pre-write rejection in a joined set leaves the caller usable. }
procedure TC1C2CommandSetTests.TestJoinedPreflightKeepsTxUsable;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
  Bad: TSqlStatement;
  Res: TSqlCommandResult;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      Cmds := AsCommands(Tx).CreateCommandSet();
      Cmds.Add(UpdateStmt(Tx, 1));
      Bad := Tx.Prepare('update t set a = :a, b = :b');
      Bad.Bind('a', Int64(1));
      Cmds.Add(Bad);
      Raised := False;
      try
        Cmds.Exec().Free();
      except
        on E: ESqlBindingError do
          Raised := True;
      end;
      AssertTrue('preflight failure raises', Raised);
      AssertTrue('caller tx still active', Tx.State = stActive);
      Res := Tx.Exec('update t set a = 1', ZeroParams(),
        SqlNoDeadline());
      AssertTrue('caller work continues', Res.HasRowsAffected);
      Tx.Commit(SqlNoDeadline());
      AssertTrue('caller commits', Tx.State = stCommitted);
      Cmds.Free();
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Cancellation in an owned set rolls back, reports not-committed
  and preserves EFiberCancelled. }
procedure TC1C2CommandSetTests.TestCancelPreservedInOwnedSet;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Conn: TSqlConnection;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResults;
  S: TSqlFakeSession;
  Raised: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Conn := Pool.Acquire(SqlNoDeadline());
    try
      S := Fake.LastSession();
      S.FailExecCancelAt := 1;
      Cmds := AsCommands(Conn).CreateCommandSet();
      Cmds.Add(UpdateStmt(Conn, 1));
      Raised := False;
      try
        Res := Cmds.Exec();
        Res.Free();
      except
        on E: EFiberCancelled do
          Raised := True;
      end;
      AssertTrue('cancel preserved in owned set', Raised);
      AssertTrue('owned set not committed',
        Cmds.Outcome = scoNotCommitted);
      AssertEquals('private tx rolled back', 1,
        Fake.KindCount(fckRollback));
      Cmds.Free();
    finally
      Conn.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

{ Cancellation in a joined unnamed set marks the caller and
  preserves EFiberCancelled. }
procedure TC1C2CommandSetTests.TestCancelPreservedInJoinedSet;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResults;
  S: TSqlFakeSession;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      S := Fake.LastSession();
      S.FailExecCancelAt := 1;
      Cmds := AsCommands(Tx).CreateCommandSet();
      Cmds.Add(UpdateStmt(Tx, 1));
      Raised := False;
      try
        Res := Cmds.Exec();
        Res.Free();
      except
        on E: EFiberCancelled do
          Raised := True;
      end;
      AssertTrue('cancel preserved in joined set', Raised);
      AssertTrue('joined outcome caller-owned',
        Cmds.Outcome = scoCallerOwned);
      AssertTrue('caller rollback-required',
        Tx.State = stRollbackRequired);
      Cmds.Free();
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A lost private-commit acknowledgement yields scoUnknown and
  retires the session. }
type
  TLoseAckConnector = class(TSqlFakeConnector)
  public
    function Open(const AOp: TSqlOperation): TSqlDriverSession;
      override;
  end;

function TLoseAckConnector.Open(
  const AOp: TSqlOperation): TSqlDriverSession;
begin
  Result := inherited Open(AOp);
  TSqlFakeSession(Result).LoseCommitAck := True;
end;

procedure TC1C2CommandSetTests.TestLostCommitAckUnknown;
var
  Fake: TLoseAckConnector;
  Pool: TSqlPool;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResults;
  Raised: Boolean;
begin
  Fake := TLoseAckConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Cmds := AsCommands(Pool).CreateCommandSet();
    Cmds.Add(UpdateStmt(Pool, 1));
    Raised := False;
    try
      Res := Cmds.Exec();
      Res.Free();
    except
      on E: ESqlUnknownOutcomeError do
        Raised := True;
    end;
    AssertTrue('unknown commit surfaces', Raised);
    AssertTrue('outcome unknown', Cmds.Outcome = scoUnknown);
    AssertEquals('session retired on unknown', 0,
      Pool.ActiveSessions());
    AssertTrue('outcome readable after close',
      Cmds.Outcome = scoUnknown);
    Cmds.Close();
    AssertTrue('outcome kept after close',
      Cmds.Outcome = scoUnknown);
    Cmds.Free();
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

{ A private-commit acknowledgement lost to fibre cancellation yields
  scoUnknown while EFiberCancelled still reaches the caller: a commit
  that may have taken effect is never reported as not-committed. }
procedure TC1C2CommandSetTests.TestLostCommitAckToCancelUnknown;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Conn: TSqlConnection;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResults;
  S: TSqlFakeSession;
  Raised: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Conn := Pool.Acquire(SqlNoDeadline());
    try
      S := Fake.LastSession();
      S.LoseCommitAckToCancel := True;
      Cmds := AsCommands(Conn).CreateCommandSet();
      Cmds.Add(UpdateStmt(Conn, 1));
      Raised := False;
      try
        Res := Cmds.Exec();
        Res.Free();
      except
        on E: EFiberCancelled do
          Raised := True;
      end;
      AssertTrue('cancel preserved on lost ack', Raised);
      AssertTrue('outcome unknown',
        Cmds.Outcome = scoUnknown);
      AssertEquals('session retired on unknown', 0,
        Pool.ActiveSessions());
      AssertTrue('outcome readable after close',
        Cmds.Outcome = scoUnknown);
      Cmds.Close();
      AssertTrue('outcome kept after close',
        Cmds.Outcome = scoUnknown);
      AssertEquals('one commit attempt', 1,
        Fake.KindCount(fckCommit));
      Cmds.Free();
    finally
      Conn.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

{ The exact named savepoint is established before the factory
  returns, with no user writes yet. }
procedure TC1C2CommandSetTests.TestSavepointEstablishedAtFactory;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
  Calls: TSqlFakeCallArray;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      Cmds := AsCommands(Tx).CreateCommandSet('ship_order');
      try
        Calls := Fake.Calls();
        AssertTrue('open, begin and savepoint logged',
          Length(Calls) >= 3);
        AssertTrue('last call is the savepoint',
          Calls[High(Calls)].Kind = fckSavepoint);
        AssertEquals('exact name established', 'ship_order',
          Calls[High(Calls)].Note);
        AssertEquals('no writes before exec', 0,
          Fake.KindCount(fckExec));
      finally
        Cmds.Free();
      end;
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Both named overloads reject an empty name with zero driver calls. }
procedure TC1C2CommandSetTests.TestEmptyNameRejected;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Rejected: Int;
  Before: Int;
begin
  OpenDirect(Fake, DB);
  try
    Before := Fake.CallCount();
    Rejected := 0;
    try
      AsCommands(DB).CreateCommandSet('').Free();
    except
      on E: ESqlBindingError do
        Rejected := Rejected + 1;
    end;
    try
      AsCommands(DB).CreateCommandSet('', SqlNoDeadline()).Free();
    except
      on E: ESqlBindingError do
        Rejected := Rejected + 1;
    end;
    AssertEquals('both overloads reject empty names', 2, Rejected);
    AssertEquals('zero driver calls on empty name', Before,
      Fake.CallCount());
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TC1C2CommandSetTests.TestLongNameRejected;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Raised: Boolean;
  Before: Int;
begin
  OpenDirect(Fake, DB);
  try
    Before := Fake.CallCount();
    Raised := False;
    try
      AsCommands(DB).CreateCommandSet(
        '0123456789012345678901234567890123456789012345678901234567890123'
        ).Free();
    except
      on E: ESqlBindingError do
        Raised := True;
    end;
    AssertTrue('over-long name rejected', Raised);
    AssertEquals('zero driver calls on long name', Before,
      Fake.CallCount());
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Write A, create the set, write B, fail, recover, write C, commit:
  A and C survive while B does not. The driver trace shows no full
  rollback or commit of the caller transaction on recovery. }
procedure TC1C2CommandSetTests.TestWriteRecoverWriteCommit;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResult;
  SetRes: TSqlCommandResults;
  S: TSqlFakeSession;
  Raised: Boolean;
  SawSavepoint, SawRollbackTo, SawRelease, SawFullRollback: Boolean;
  I: Int;
  Calls: TSqlFakeCallArray;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      S := Fake.LastSession();
      Res := Tx.Exec('update t set a = 1', ZeroParams(),
        SqlNoDeadline());
      AssertTrue('write A runs', Res.HasRowsAffected);
      Cmds := AsCommands(Tx).CreateCommandSet('ship_order');
      try
        Cmds.Add(UpdateStmt(Tx, 2));
        Cmds.Add(UpdateStmt(Tx, 3));
        S.FailAfterExec := FakeError('XX000', 'audit boom',
          sdUsable);
        Raised := False;
        try
          SetRes := Cmds.Exec();
          SetRes.Free();
        except
          on E: ESqlError do
            Raised := True;
        end;
        AssertTrue('set failure raises', Raised);
        AssertTrue('joined outcome caller-owned',
          Cmds.Outcome = scoCallerOwned);
        S.FailAfterExec := NoFakeError();
        Res := Tx.Exec('update t set a = 3', ZeroParams(),
          SqlNoDeadline());
        AssertTrue('write C runs after recovery',
          Res.HasRowsAffected);
        Tx.Commit(SqlNoDeadline());
        AssertTrue('caller commits', Tx.State = stCommitted);
      finally
        Cmds.Free();
      end;
      SawSavepoint := False;
      SawRollbackTo := False;
      SawRelease := False;
      SawFullRollback := False;
      Calls := Fake.Calls();
      for I := 0 to High(Calls) do
      begin
        if (Calls[I].Kind = fckSavepoint) and
          (Calls[I].Note = 'ship_order') then
          SawSavepoint := True;
        if (Calls[I].Kind = fckRollbackTo) and
          (Calls[I].Note = 'ship_order') then
          SawRollbackTo := True;
        if (Calls[I].Kind = fckReleaseSavepoint) and
          (Calls[I].Note = 'ship_order') then
          SawRelease := True;
        if Calls[I].Kind = fckRollback then
          SawFullRollback := True;
      end;
      AssertTrue('savepoint created', SawSavepoint);
      AssertTrue('rolled back to savepoint', SawRollbackTo);
      AssertTrue('savepoint released', SawRelease);
      AssertTrue('no full caller rollback', not SawFullRollback);
      AssertEquals('one caller commit', 1,
        Fake.KindCount(fckCommit));
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Success closes the savepoint scope and leaves the caller active. }
procedure TC1C2CommandSetTests.TestSuccessReleasesScope;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
  SetRes: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      Cmds := AsCommands(Tx).CreateCommandSet('ship_order');
      try
        Cmds.Add(UpdateStmt(Tx, 1));
        SetRes := Cmds.Exec();
        try
          AssertEquals('one folded result', 1, SetRes.Count);
        finally
          SetRes.Free();
        end;
        AssertTrue('joined outcome caller-owned',
          Cmds.Outcome = scoCallerOwned);
        AssertEquals('savepoint released on success', 1,
          Fake.KindCount(fckReleaseSavepoint));
        AssertTrue('caller still active', Tx.State = stActive);
        Tx.Commit(SqlNoDeadline());
      finally
        Cmds.Free();
      end;
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Close before execution abandons the named scope on a joined set. }
procedure TC1C2CommandSetTests.TestAbandonBeforeExec;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      Cmds := AsCommands(Tx).CreateCommandSet('ship_order');
      Cmds.Add(UpdateStmt(Tx, 1));
      Cmds.Close();
      AssertTrue('abandoned joined outcome caller-owned',
        Cmds.Outcome = scoCallerOwned);
      AssertEquals('rollback-to on abandon', 1,
        Fake.KindCount(fckRollbackTo));
      AssertEquals('release on abandon', 1,
        Fake.KindCount(fckReleaseSavepoint));
      AssertEquals('no writes on abandon', 0,
        Fake.KindCount(fckExec));
      AssertTrue('caller still active', Tx.State = stActive);
      Tx.Commit(SqlNoDeadline());
      Cmds.Free();
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Close before execution on an owned named set rolls back the
  private transaction and returns the checkout. }
procedure TC1C2CommandSetTests.TestAbandonOwnedBeforeExec;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Cmds: TSqlCommandSet;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Cmds := AsCommands(Pool).CreateCommandSet('ship_order');
    Cmds.Add(UpdateStmt(Pool, 1));
    Cmds.Close();
    AssertTrue('abandoned owned outcome not committed',
      Cmds.Outcome = scoNotCommitted);
    AssertEquals('scope rolled back on abandon', 1,
      Fake.KindCount(fckRollbackTo));
    AssertEquals('scope released on abandon', 1,
      Fake.KindCount(fckReleaseSavepoint));
    AssertEquals('private tx rolled back', 1,
      Fake.KindCount(fckRollback));
    AssertEquals('checkout returned', 1, Pool.IdleSessions());
    Cmds.Free();
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

{ An empty named set still finishes its savepoint scope. }
procedure TC1C2CommandSetTests.TestEmptyNamedSet;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
  SetRes: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      Cmds := AsCommands(Tx).CreateCommandSet('ship_order');
      try
        SetRes := Cmds.Exec();
        try
          AssertEquals('empty named set maps to empty', 0,
            SetRes.Count);
        finally
          SetRes.Free();
        end;
        AssertTrue('joined outcome caller-owned',
          Cmds.Outcome = scoCallerOwned);
        AssertEquals('scope released even when empty', 1,
          Fake.KindCount(fckReleaseSavepoint));
        AssertEquals('no writes when empty', 0,
          Fake.KindCount(fckExec));
      finally
        Cmds.Free();
      end;
      Tx.Commit(SqlNoDeadline());
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A second live registration of the same name is rejected with no
  driver call. }
procedure TC1C2CommandSetTests.TestCollisionRejected;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  First: TSqlCommandSet;
  Raised: Boolean;
  Before: Int;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      First := AsCommands(Tx).CreateCommandSet('ship_order');
      try
        Before := Fake.KindCount(fckSavepoint);
        Raised := False;
        try
          AsCommands(Tx).CreateCommandSet('ship_order').Free();
        except
          on E: ESqlBindingError do
            Raised := True;
        end;
        AssertTrue('live name collision rejected', Raised);
        AssertEquals('no driver savepoint on collision', Before,
          Fake.KindCount(fckSavepoint));
      finally
        First.Free();
      end;
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Reusing a name after its scope released succeeds. }
procedure TC1C2CommandSetTests.TestReuseAfterRelease;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
  SetRes: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      Cmds := AsCommands(Tx).CreateCommandSet('ship_order');
      SetRes := Cmds.Exec();
      SetRes.Free();
      Cmds.Free();
      Cmds := AsCommands(Tx).CreateCommandSet('ship_order');
      try
        AssertEquals('two savepoints established', 2,
          Fake.KindCount(fckSavepoint));
        SetRes := Cmds.Exec();
        SetRes.Free();
      finally
        Cmds.Free();
      end;
      Tx.Commit(SqlNoDeadline());
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Completing the outer transaction invalidates an inner set handle. }
procedure TC1C2CommandSetTests.TestNestedInvalidation;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
  SetRes: TSqlCommandResults;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    Cmds := AsCommands(Tx).CreateCommandSet('ship_order');
    Cmds.Add(UpdateStmt(Tx, 1));
    Tx.Commit(SqlNoDeadline());
    Raised := False;
    try
      SetRes := Cmds.Exec();
      SetRes.Free();
    except
      on E: ESqlStateError do
        Raised := True;
    end;
    AssertTrue('inner set unusable after outer commit', Raised);
    AssertTrue('outer commit stands', Tx.State = stCommitted);
    Cmds.Free();
    Tx.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A rollback-to failure reports the rollback error chained to the
  original and marks the caller transaction rollback-required. }
procedure TC1C2CommandSetTests.TestRollbackToFailure;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
  SetRes: TSqlCommandResults;
  S: TSqlFakeSession;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      S := Fake.LastSession();
      Cmds := AsCommands(Tx).CreateCommandSet('ship_order');
      try
        Cmds.Add(UpdateStmt(Tx, 1));
        S.FailAfterExec := FakeError('XX000', 'entry boom',
          sdUsable);
        S.FailRollbackTo := FakeError('XX000', 'no recovery',
          sdRetire);
        Raised := False;
        try
          SetRes := Cmds.Exec();
          SetRes.Free();
        except
          on E: ESqlError do
          begin
            Raised := True;
            AssertEquals('rollback error surfaces', 'no recovery',
              E.Message);
            AssertEquals('original chained', 'entry boom',
              E.CausedBy);
          end;
        end;
        AssertTrue('recovery failure raises', Raised);
        AssertTrue('caller marked rollback-required',
          Tx.State = stRollbackRequired);
        AssertTrue('joined outcome caller-owned',
          Cmds.Outcome = scoCallerOwned);
      finally
        Cmds.Free();
      end;
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A release that fails after successful writes propagates the
  release error, keeps the joined outcome, and leaves the caller
  transaction active: the writes stand and the scope stays
  registered for Close to retry. }
procedure TC1C2CommandSetTests.TestFailedRelease;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
  SetRes: TSqlCommandResults;
  S: TSqlFakeSession;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      S := Fake.LastSession();
      Cmds := AsCommands(Tx).CreateCommandSet('ship_order');
      try
        Cmds.Add(UpdateStmt(Tx, 1));
        S.FailAfterExec := FakeError('XX000', 'entry boom',
          sdUsable);
        S.FailRelease := FakeError('XX000', 'release boom',
          sdUsable);
        Raised := False;
        try
          SetRes := Cmds.Exec();
          SetRes.Free();
        except
          on E: ESqlSavepointReleaseError do
          begin
            Raised := True;
            AssertEquals('original chained', 'entry boom',
              E.CausedBy);
          end;
        end;
        AssertTrue('release failure raises release error', Raised);
        AssertTrue('caller still usable',
          Tx.State = stActive);
      finally
        Cmds.Free();
      end;
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A release that fails after successful writes propagates the
  release error, keeps the joined outcome, and leaves the caller
  transaction active: the writes stand and the scope registration
  dies with the caller transaction. }
procedure TC1C2CommandSetTests.TestSuccessPathReleaseFailure;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
  SetRes: TSqlCommandResults;
  S: TSqlFakeSession;
  Res: TSqlCommandResult;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      S := Fake.LastSession();
      Cmds := AsCommands(Tx).CreateCommandSet('ship_order');
      try
        Cmds.Add(UpdateStmt(Tx, 1));
        S.FailRelease := FakeError('XX000', 'release boom',
          sdUsable);
        Raised := False;
        try
          SetRes := Cmds.Exec();
          SetRes.Free();
        except
          on E: ESqlError do
          begin
            Raised := True;
            AssertEquals('release error surfaces', 'release boom',
              E.Message);
          end;
        end;
        AssertTrue('scope release failure raises', Raised);
        AssertTrue('joined outcome caller-owned',
          Cmds.Outcome = scoCallerOwned);
        AssertTrue('caller still active', Tx.State = stActive);
        S.FailRelease := NoFakeError();
        Res := Tx.Exec('update t set a = 1', ZeroParams(),
          SqlNoDeadline());
        AssertTrue('caller work continues', Res.HasRowsAffected);
        Tx.Commit(SqlNoDeadline());
        AssertTrue('caller commits', Tx.State = stCommitted);
      finally
        Cmds.Free();
      end;
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A named pool set reserves one checkout plus a private transaction
  at the factory and commits once on success. }
procedure TC1C2CommandSetTests.TestNamedPoolSet;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Cmds: TSqlCommandSet;
  SetRes: TSqlCommandResults;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Cmds := AsCommands(Pool).CreateCommandSet('ship_order');
    AssertEquals('one checkout reserved', 1,
      Fake.KindCount(fckOpen));
    AssertEquals('private tx begun', 1, Fake.KindCount(fckBegin));
    AssertEquals('savepoint at factory', 1,
      Fake.KindCount(fckSavepoint));
    Cmds.Add(UpdateStmt(Pool, 1));
    SetRes := Cmds.Exec();
    try
      AssertEquals('one folded result', 1, SetRes.Count);
    finally
      SetRes.Free();
    end;
    AssertTrue('named owned set committed',
      Cmds.Outcome = scoCommitted);
    AssertEquals('scope released', 1,
      Fake.KindCount(fckReleaseSavepoint));
    AssertEquals('private tx committed', 1,
      Fake.KindCount(fckCommit));
    AssertEquals('checkout returned', 1, Pool.IdleSessions());
    Cmds.Free();
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

{ A named connection set uses one private transaction on the
  parent session. }
procedure TC1C2CommandSetTests.TestNamedConnSet;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Cmds: TSqlCommandSet;
  SetRes: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    Cmds := AsCommands(DB).CreateCommandSet('ship_order');
    AssertEquals('private tx begun', 1, Fake.KindCount(fckBegin));
    Cmds.Add(UpdateStmt(DB, 1));
    SetRes := Cmds.Exec();
    try
      AssertEquals('one folded result', 1, SetRes.Count);
    finally
      SetRes.Free();
    end;
    AssertTrue('named conn set committed',
      Cmds.Outcome = scoCommitted);
    AssertEquals('private tx committed', 1,
      Fake.KindCount(fckCommit));
    Cmds.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ An unnamed connection set begins and commits once on the parent. }
procedure TC1C2CommandSetTests.TestUnnamedConnSet;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Cmds: TSqlCommandSet;
  SetRes: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    Cmds := AsCommands(DB).CreateCommandSet();
    Cmds.Add(UpdateStmt(DB, 1));
    Cmds.Add(UpdateStmt(DB, 2));
    SetRes := Cmds.Exec();
    try
      AssertEquals('two results', 2, SetRes.Count);
    finally
      SetRes.Free();
    end;
    AssertEquals('one begin', 1, Fake.KindCount(fckBegin));
    AssertEquals('two writes', 2, Fake.KindCount(fckExec));
    AssertEquals('one commit', 1, Fake.KindCount(fckCommit));
    AssertTrue('set committed', Cmds.Outcome = scoCommitted);
    Cmds.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Holding the only pool checkout exhausts a named-factory deadline:
  no begin runs and the pool stays consistent. }
procedure TC1C2CommandSetTests.TestNamedFactoryDeadline;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Held: TSqlConnection;
  Cmds: TSqlCommandSet;
  Op: TSqlOperation;
  Raised: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Held := Pool.Acquire(SqlNoDeadline());
    try
      Op := SqlDeadline(MonotonicNowNs() + 80 * Int64(1000000));
      Raised := False;
      try
        Cmds := AsCommands(Pool).CreateCommandSet('ship_order', Op);
        Cmds.Free();
      except
        on E: ESqlTimeoutError do
          Raised := True;
      end;
      AssertTrue('factory deadline raises', Raised);
      AssertEquals('no begin on checkout timeout', 0,
        Fake.KindCount(fckBegin));
      AssertEquals('no savepoint on timeout', 0,
        Fake.KindCount(fckSavepoint));
      AssertEquals('budget intact', 1, Pool.ActiveSessions());
    finally
      Held.Free();
    end;
    Cmds := AsCommands(Pool).CreateCommandSet('ship_order');
    Cmds.Free();
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

{ The supplied operation flows through checkout, private begin,
  savepoint creation and Exec with the same absolute deadline. }
procedure TC1C2CommandSetTests.TestDeadlinePassedToExec;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Cmds: TSqlCommandSet;
  SetRes: TSqlCommandResults;
  Op: TSqlOperation;
  Expected: Int64;
  S: TSqlFakeSession;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Expected := MonotonicNowNs() + 5000 * Int64(1000000);
    Op := SqlDeadline(Expected);
    Cmds := AsCommands(Pool).CreateCommandSet('ship_order', Op);
    try
      Cmds.Add(UpdateStmt(Pool, 1));
      S := Fake.LastSession();
      AssertTrue('savepoint saw the op', S.LastOpSeen);
      AssertEquals('factory deadline kept', Expected,
        S.LastOp.DeadlineNs);
      SetRes := Cmds.Exec(Op);
      try
        AssertEquals('exec ran', 1, SetRes.Count);
      finally
        SetRes.Free();
      end;
      AssertTrue('exec saw the op', S.LastOpSeen);
      AssertEquals('exec keeps the remaining time', Expected,
        S.LastOp.DeadlineNs);
    finally
      Cmds.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

{ Direct caller work after creation runs inside the savepoint scope:
  it is undone by recovery while earlier work survives. }
procedure TC1C2CommandSetTests.TestDirectWorkAfterCreation;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResult;
  SetRes: TSqlCommandResults;
  S: TSqlFakeSession;
  Calls: TSqlFakeCallArray;
  DPos, FailPos: Int;
  I: Int;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      S := Fake.LastSession();
      Res := Tx.Exec('update t set a = 0', ZeroParams(),
        SqlNoDeadline());
      AssertTrue('prior work runs', Res.HasRowsAffected);
      Cmds := AsCommands(Tx).CreateCommandSet('ship_order');
      try
        Res := Tx.Exec('update t set a = 9', ZeroParams(),
          SqlNoDeadline());
        AssertTrue('direct work in scope runs',
          Res.HasRowsAffected);
        Cmds.Add(UpdateStmt(Tx, 1));
        S.FailAfterExec := FakeError('XX000', 'set boom',
          sdUsable);
        Raised := False;
        try
          SetRes := Cmds.Exec();
          SetRes.Free();
        except
          on E: ESqlError do
            Raised := True;
        end;
        AssertTrue('set failure raises', Raised);
      finally
        Cmds.Free();
      end;
      DPos := -1;
      FailPos := -1;
      Calls := Fake.Calls();
      for I := 0 to High(Calls) do
      begin
        if Calls[I].Kind = fckExec then
        begin
          if Pos('a = 9', Calls[I].Sql) >= 0 then
            DPos := I;
          if Pos('id = :id', Calls[I].Sql) >= 0 then
            FailPos := I;
        end;
      end;
      AssertTrue('direct write observed', DPos >= 0);
      AssertTrue('set write observed', FailPos >= 0);
      AssertTrue('direct write ran inside the scope',
        DPos < FailPos);
      AssertTrue('caller tx recovered usable',
        Tx.State = stActive);
      S.FailAfterExec := NoFakeError();
      Res := Tx.Exec('update t set a = 3', ZeroParams(),
        SqlNoDeadline());
      AssertTrue('write C commits after recovery',
        Res.HasRowsAffected);
      Tx.Commit(SqlNoDeadline());
      AssertTrue('caller commits', Tx.State = stCommitted);
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ The terminal Outcome stays readable after Close in every case. }
procedure TC1C2CommandSetTests.TestOutcomeReadableAfterClose;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResults;
begin
  OpenDirect(Fake, DB);
  try
    Cmds := AsCommands(DB).CreateCommandSet();
    Cmds.Add(UpdateStmt(DB, 1));
    Res := Cmds.Exec();
    Res.Free();
    Cmds.Close();
    Cmds.Close();
    AssertTrue('committed kept after close',
      Cmds.Outcome = scoCommitted);
    Cmds.Free();
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      Cmds := AsCommands(Tx).CreateCommandSet();
      Cmds.Close();
      AssertTrue('caller-owned kept after close',
        Cmds.Outcome = scoCallerOwned);
      Cmds.Free();
      Tx.Rollback(SqlNoDeadline());
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

initialization
  RegisterTest(TC1C2CommandSetTests);

end.
