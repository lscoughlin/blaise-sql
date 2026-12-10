{
  blaise-sql — transaction tests.

  Covers beginning on the existing checkout, capture of the checkout's
  pattern at begin, isolation/read-only pass-through, the
  active/rollback-required/committed/rolled-back/unknown states,
  rejection of concurrent parent commands and active cursors,
  bounded-rollback Close, repeated Close, unusable previous handles,
  lost commit acknowledgement, cleanup failure, recovery after a
  recoverable error, and EFiberCancelled preservation. }

unit Sql.T1.Tests;

interface

uses
  async.fibers, blaise.testing, Sql.Client, Sql.Core, Sql.Driver, Sql.Pool,
  Sql.Test.Driver, Sql.Types, SysUtils;

type
  TT1TransactionTests = class(TTestCase)
  published
    procedure TestBeginTransactionDefaultsAndCommitOp;
    procedure TestOpOptionalOverloads;
    procedure TestBeginCapturesPattern;
    procedure TestOptionsPassThrough;
    procedure TestCommitAndParentReuse;
    procedure TestRollback;
    procedure TestRepeatedCloseHarmless;
    procedure TestFailureMarksRollbackRequired;
    procedure TestCommitAfterFailureRejected;
    procedure TestLostCommitAckUnknown;
    procedure TestLostCommitAckToCancelUnknown;
    procedure TestPooledLostCommitAckToCancelUnknown;
    procedure TestCommitWithUnreadRowsRejected;
    procedure TestBeginWithCursorRejected;
    procedure TestParentRejectsDuringTx;
    procedure TestHandlesDeadAfterCompletion;
    procedure TestCancelPreserved;
    procedure TestCloseRollsBack;
    procedure TestPooledTxLifecycle;
    procedure TestPooledTxFailureAndReuse;
    procedure TestPooledTxQueryCloseThenCommit;
  end;

implementation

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

function ZeroParamsShim: TSqlParamArray;
begin
  SetLength(Result, 0);
end;

{ Parameterless BeginTransaction uses the connection's default
  tx options and default operation; parameterless Commit commits
  with the operation the transaction was created with. }
procedure TT1TransactionTests.TestBeginTransactionDefaultsAndCommitOp;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  S: TSqlFakeSession;
  Opts: TSqlTxOptions;
begin
  OpenDirect(Fake, DB);
  try
    Opts.Isolation := siSerializable;
    Opts.ReadOnly := True;
    DB.DefaultTxOptions := Opts;
    DB.DefaultOperation := SqlDeadline(424242);
    Tx := DB.BeginTransaction();
    try
      S := Fake.LastSession();
      AssertTrue('default isolation used',
        S.LastTxOptions.Isolation = siSerializable);
      AssertTrue('default read-only used', S.LastTxOptions.ReadOnly);
      AssertTrue('creation op remembered',
        Tx.BeginOperation.HasDeadline and
        (Tx.BeginOperation.DeadlineNs = 424242));
      Tx.Commit();
      AssertTrue('commit used creation op',
        S.LastOp.HasDeadline and (S.LastOp.DeadlineNs = 424242));
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Op is optional everywhere: one-shot Exec without an operation
  uses the connection default, BeginTransaction(Op) uses default tx
  options, Rollback() uses the creation operation, a named command
  set is created with the owner default, and WaitDrained() needs no
  operation. }
procedure TT1TransactionTests.TestOpOptionalOverloads;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  S: TSqlFakeSession;
  Cmds: TSqlCommandSet;
  Pool: TSqlPool;
  Res: TSqlCommandResult;
begin
  OpenDirect(Fake, DB);
  try
    DB.DefaultOperation := SqlDeadline(555);
    Res := DB.Exec('update t set a = 1', ZeroParamsShim());
    S := Fake.LastSession();
    AssertTrue('one-shot exec used connection default',
      S.LastOp.HasDeadline and (S.LastOp.DeadlineNs = 555));
    Tx := DB.BeginTransaction(SqlDeadline(557));
    try
      AssertTrue('begin with op only remembered it',
        Tx.BeginOperation.DeadlineNs = 557);
      Tx.Rollback();
      AssertTrue('rollback used creation op',
        S.LastOp.DeadlineNs = 557);
      AssertTrue('tx rolled back', Tx.State = stRolledBack);
    finally
      Tx.Free();
    end;
    DB.DefaultOperation := SqlDeadline(559);
    Cmds := DB.CreateCommandSet('sp_op');
    try
      AssertTrue('named set created with owner default',
        S.LastOp.DeadlineNs = 559);
    finally
      Cmds.Free();
    end;
    Pool := PoolOfSize(Fake, 1);
    try
      AssertTrue('wait drained without op', Pool.WaitDrained());
    finally
      Pool.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Begin captures the checkout's pattern; later property changes do
  not affect the transaction. }
procedure TT1TransactionTests.TestBeginCapturesPattern;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
begin
  OpenDirect(Fake, DB);
  try
    DB.NamedVariablePattern := AtPrefix;
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      AssertTrue('tx captures at-prefix',
        Tx.NamedVariablePattern = AtPrefix);
      AssertTrue('tx starts active', Tx.State = stActive);
      DB.NamedVariablePattern := Mustash;
      AssertTrue('tx keeps captured pattern',
        Tx.NamedVariablePattern = AtPrefix);
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Isolation and read-only intent reach the driver before user SQL. }
procedure TT1TransactionTests.TestOptionsPassThrough;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Opts: TSqlTxOptions;
  S: TSqlFakeSession;
begin
  OpenDirect(Fake, DB);
  try
    Opts.Isolation := siSerializable;
    Opts.ReadOnly := True;
    Tx := DB.BeginTransaction(Opts, SqlNoDeadline());
    try
      S := Fake.LastSession();
      AssertTrue('options recorded by driver', S.LastTxOptionsSeen);
      AssertTrue('isolation passed through',
        S.LastTxOptions.Isolation = siSerializable);
      AssertTrue('read-only passed through', S.LastTxOptions.ReadOnly);
      AssertEquals('begin logged once', 1,
        Fake.KindCount(fckBegin));
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Commit ends the transaction; the parent checkout stays usable. }
procedure TT1TransactionTests.TestCommitAndParentReuse;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Res: TSqlCommandResult;
  Params: array of TSqlParam;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    SetLength(Params, 1);
    Params[0] := SqlParam('id', SqlInt64(1));
    Res := Tx.Exec('update t set a = 1 where id = :id', Params,
      SqlNoDeadline());
    AssertTrue('tx exec known', Res.HasRowsAffected);
    Tx.Commit(SqlNoDeadline());
    AssertTrue('tx committed', Tx.State = stCommitted);
    Tx.Free();
    Res := DB.Exec('select 1', ZeroParamsShim(), SqlNoDeadline());
    AssertTrue('parent reusable after commit',
      Res.HasRowsAffected);
    AssertEquals('one begin one commit', 1,
      Fake.KindCount(fckBegin));
    AssertEquals('commit logged', 1, Fake.KindCount(fckCommit));
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Explicit rollback reports failures and ends the transaction. }
procedure TT1TransactionTests.TestRollback;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Res: TSqlCommandResult;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    Res := Tx.Exec('update t set a = 1', ZeroParamsShim(),
      SqlNoDeadline());
    Tx.Rollback(SqlNoDeadline());
    AssertTrue('tx rolled back', Tx.State = stRolledBack);
    AssertEquals('rollback logged', 1,
      Fake.KindCount(fckRollback));
    try
      Tx.Rollback(SqlNoDeadline());
      AssertTrue('second rollback rejected', False);
    except
      on E: ESqlStateError do
        AssertTrue('finished handle unusable', True);
    end;
    Tx.Free();
    Res := DB.Exec('select 1', ZeroParamsShim(), SqlNoDeadline());
    AssertTrue('parent reusable after rollback',
      Res.HasRowsAffected);
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Repeated Close is harmless and never raises. }
procedure TT1TransactionTests.TestRepeatedCloseHarmless;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    Tx.Close();
    AssertTrue('close rolls back', Tx.State = stRolledBack);
    Tx.Close();
    Tx.Close();
    AssertTrue('repeated close harmless', Tx.State = stRolledBack);
    AssertEquals('one rollback for three closes', 1,
      Fake.KindCount(fckRollback));
    Tx.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A recoverable command error marks the transaction
  rollback-required but keeps the session usable. }
procedure TT1TransactionTests.TestFailureMarksRollbackRequired;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  S: TSqlFakeSession;
  Res: TSqlCommandResult;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    S := Fake.LastSession();
    S.FailAfterExec := FakeError('XX000', 'recoverable',
      sdUsable);
    Raised := False;
    try
      Res := Tx.Exec('update t set a = 1', ZeroParamsShim(),
        SqlNoDeadline());
    except
      on E: ESqlError do
        Raised := True;
    end;
    AssertTrue('command failure surfaces', Raised);
    AssertTrue('tx rollback-required', Tx.State = stRollbackRequired);
    S.FailAfterExec := NoFakeError();
    Raised := False;
    try
      Res := Tx.Exec('update t set a = 2', ZeroParamsShim(),
        SqlNoDeadline());
    except
      on E: ESqlError do
        Raised := True;
    end;
    AssertTrue('tx still usable for rollback path', not Raised);
    Tx.Rollback(SqlNoDeadline());
    AssertTrue('rollback after failure', Tx.State = stRolledBack);
    Tx.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Commit is rejected while rollback is required. }
procedure TT1TransactionTests.TestCommitAfterFailureRejected;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  S: TSqlFakeSession;
  Res: TSqlCommandResult;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    S := Fake.LastSession();
    S.FailAfterExec := FakeError('XX000', 'fatal', sdUsable);
    try
      Res := Tx.Exec('update t set a = 1', ZeroParamsShim(),
        SqlNoDeadline());
    except
      on E: ESqlError do
      begin
      end;
    end;
    Raised := False;
    try
      Tx.Commit(SqlNoDeadline());
    except
      on E: ESqlStateError do
        Raised := True;
    end;
    AssertTrue('commit rejected when rollback required', Raised);
    AssertEquals('no commit sent', 0, Fake.KindCount(fckCommit));
    AssertTrue('still rollback-required', Tx.State = stRollbackRequired);
    Tx.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A lost commit acknowledgement yields an unknown outcome and
  retires the session without replay. }
procedure TT1TransactionTests.TestLostCommitAckUnknown;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  S: TSqlFakeSession;
  Res: TSqlCommandResult;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    S := Fake.LastSession();
    S.LoseCommitAck := True;
    Raised := False;
    try
      Tx.Commit(SqlNoDeadline());
    except
      on E: ESqlUnknownOutcomeError do
        Raised := True;
    end;
    AssertTrue('unknown outcome surfaces', Raised);
    AssertTrue('tx unknown', Tx.State = stUnknown);
    Raised := False;
    try
      Res := DB.Exec('select 1', ZeroParamsShim(), SqlNoDeadline());
    except
      on E: ESqlStateError do
        Raised := True;
    end;
    AssertTrue('retired parent rejects use', Raised);
    Tx.Close();
    AssertTrue('close preserves unknown', Tx.State = stUnknown);
    AssertEquals('one commit attempt', 1, Fake.KindCount(fckCommit));
    Tx.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ A commit acknowledgement lost to fibre cancellation is unknown,
  never reported as rolled back: EFiberCancelled still propagates and
  the session retires without replay. }
procedure TT1TransactionTests.TestLostCommitAckToCancelUnknown;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  S: TSqlFakeSession;
  Res: TSqlCommandResult;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    S := Fake.LastSession();
    S.LoseCommitAckToCancel := True;
    Raised := False;
    try
      Tx.Commit(SqlNoDeadline());
    except
      on E: EFiberCancelled do
        Raised := True;
    end;
    AssertTrue('cancel preserved', Raised);
    AssertTrue('tx unknown', Tx.State = stUnknown);
    Raised := False;
    try
      Res := DB.Exec('select 1', ZeroParamsShim(), SqlNoDeadline());
    except
      on E: ESqlStateError do
        Raised := True;
    end;
    AssertTrue('retired parent rejects use', Raised);
    Tx.Close();
    AssertTrue('close preserves unknown', Tx.State = stUnknown);
    AssertEquals('one commit attempt', 1, Fake.KindCount(fckCommit));
    Tx.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ The pooled transaction path applies the same unknown rule when the
  commit acknowledgement is lost to cancellation. }
procedure TT1TransactionTests.TestPooledLostCommitAckToCancelUnknown;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Conn: TSqlConnection;
  Tx: TSqlTransaction;
  S: TSqlFakeSession;
  Raised: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Conn := Pool.Acquire(SqlNoDeadline());
    try
      Tx := Conn.BeginTransaction(SqlDefaultTxOptions(),
        SqlNoDeadline());
      S := Fake.LastSession();
      S.LoseCommitAckToCancel := True;
      Raised := False;
      try
        Tx.Commit(SqlNoDeadline());
      except
        on E: EFiberCancelled do
          Raised := True;
      end;
      AssertTrue('cancel preserved', Raised);
      AssertTrue('tx unknown', Tx.State = stUnknown);
      AssertEquals('session retired on unknown', 0,
        Pool.ActiveSessions());
      AssertEquals('one commit attempt', 1,
        Fake.KindCount(fckCommit));
      Tx.Close();
      AssertTrue('close preserves unknown', Tx.State = stUnknown);
    finally
      Conn.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

{ Commit with an open row set is rejected. }
procedure TT1TransactionTests.TestCommitWithUnreadRowsRejected;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Rows: TSqlRowSet;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Fake.CursorColumns := FakeTwoColumns();
    Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      Rows := Tx.Query('select id, total from t', ZeroParamsShim(),
        SqlNoDeadline());
      try
        Raised := False;
        try
          Tx.Commit(SqlNoDeadline());
        except
          on E: ESqlStateError do
            Raised := True;
        end;
        AssertTrue('commit with unread rows raises', Raised);
        AssertEquals('no commit sent', 0,
          Fake.KindCount(fckCommit));
        AssertTrue('tx still active', Tx.State = stActive);
      finally
        Rows.Close();
      end;
      Tx.Commit(SqlNoDeadline());
      AssertTrue('commit after close', Tx.State = stCommitted);
    finally
      Tx.Free();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Begin with an open cursor is rejected. }
procedure TT1TransactionTests.TestBeginWithCursorRejected;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Rows: TSqlRowSet;
  Tx: TSqlTransaction;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Fake.CursorColumns := FakeTwoColumns();
    Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
    Rows := DB.Query('select id, total from t', ZeroParamsShim(),
      SqlNoDeadline());
    try
      Raised := False;
      try
        Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
          SqlNoDeadline());
        Tx.Free();
      except
        on E: ESqlStateError do
          Raised := True;
      end;
      AssertTrue('begin with open cursor raises', Raised);
      AssertEquals('no begin sent', 0, Fake.KindCount(fckBegin));
    finally
      Rows.Close();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ The parent connection rejects commands until its transaction ends. }
procedure TT1TransactionTests.TestParentRejectsDuringTx;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Res: TSqlCommandResult;
  Rejected: Int;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      Rejected := 0;
      try
        Res := DB.Exec('select 1', ZeroParamsShim(),
          SqlNoDeadline());
      except
        on E: ESqlStateError do
          Rejected := Rejected + 1;
      end;
      try
        DB.Prepare('select 1').Free();
      except
        on E: ESqlStateError do
          Rejected := Rejected + 1;
      end;
      try
        DB.BeginTransaction(SqlDefaultTxOptions(),
          SqlNoDeadline()).Free();
      except
        on E: ESqlStateError do
          Rejected := Rejected + 1;
      end;
      AssertEquals('parent commands rejected', 3, Rejected);
      Tx.Commit(SqlNoDeadline());
    finally
      Tx.Free();
    end;
    Res := DB.Exec('select 1', ZeroParamsShim(), SqlNoDeadline());
    AssertTrue('parent usable after commit', Res.HasRowsAffected);
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Previous transaction handles are unusable after completion. }
procedure TT1TransactionTests.TestHandlesDeadAfterCompletion;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Stmt: TSqlStatement;
  Res: TSqlCommandResult;
  Dead: Int;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    Stmt := Tx.Prepare('select :a');
    Stmt.Bind('a', Int64(1));
    Tx.Commit(SqlNoDeadline());
    Dead := 0;
    try
      Res := Tx.Exec('select 1', ZeroParamsShim(), SqlNoDeadline());
    except
      on E: ESqlStateError do
        Dead := Dead + 1;
    end;
    try
      Res := Stmt.Exec();
    except
      on E: ESqlStateError do
        Dead := Dead + 1;
    end;
    try
      Tx.Prepare('select 1').Free();
    except
      on E: ESqlStateError do
        Dead := Dead + 1;
    end;
    AssertEquals('old handles unusable', 3, Dead);
    Stmt.Free();
    Tx.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Cancellation preserves EFiberCancelled and marks the transaction. }
procedure TT1TransactionTests.TestCancelPreserved;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  S: TSqlFakeSession;
  Res: TSqlCommandResult;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    S := Fake.LastSession();
    S.FailExecCancelAt := 1;
    Raised := False;
    try
      Res := Tx.Exec('update t set a = 1', ZeroParamsShim(),
        SqlNoDeadline());
    except
      on E: EFiberCancelled do
        Raised := True;
    end;
    AssertTrue('cancel preserved exactly', Raised);
    AssertTrue('tx rollback-required after cancel',
      Tx.State = stRollbackRequired);
    Tx.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Close on an unfinished transaction performs bounded rollback. }
procedure TT1TransactionTests.TestCloseRollsBack;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Tx: TSqlTransaction;
  Res: TSqlCommandResult;
begin
  OpenDirect(Fake, DB);
  try
    Tx := DB.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    Res := Tx.Exec('update t set a = 1', ZeroParamsShim(),
      SqlNoDeadline());
    AssertTrue('exec ran', Res.HasRowsAffected);
    Tx.Close();
    AssertTrue('close rolled back', Tx.State = stRolledBack);
    AssertEquals('rollback sent once', 1,
      Fake.KindCount(fckRollback));
    Tx.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

{ Pooled transaction lifecycle: begin on a checkout, commit, reuse. }
procedure TT1TransactionTests.TestPooledTxLifecycle;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Conn: TSqlConnection;
  Tx: TSqlTransaction;
  Res: TSqlCommandResult;
  FirstId: Int;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 2);
  try
    Conn := Pool.Acquire(SqlNoDeadline());
    FirstId := Fake.LastSession().SessionId;
    Tx := Conn.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      AssertTrue('pooled tx captures pool pattern',
        Tx.NamedVariablePattern = ColonPrefix);
      Res := Tx.Exec('update t set a = 1', ZeroParamsShim(),
        SqlNoDeadline());
      AssertTrue('pooled tx exec known', Res.HasRowsAffected);
      Tx.Commit(SqlNoDeadline());
      AssertTrue('pooled tx committed', Tx.State = stCommitted);
    finally
      Tx.Free();
    end;
    Conn.Free();
    AssertEquals('session returned after tx', 1, Pool.IdleSessions());
    Conn := Pool.Acquire(SqlNoDeadline());
    try
      AssertEquals('physical session reused', FirstId,
        Fake.LastSession().SessionId);
    finally
      Conn.Free();
    end;
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

{ A pooled transaction failure retires poisoned sessions and reuses
  clean ones; the pool budget returns to baseline. }
procedure TT1TransactionTests.TestPooledTxFailureAndReuse;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Conn: TSqlConnection;
  Tx: TSqlTransaction;
  S: TSqlFakeSession;
  Res: TSqlCommandResult;
  Raised: Boolean;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Conn := Pool.Acquire(SqlNoDeadline());
    S := Fake.LastSession();
    Tx := Conn.BeginTransaction(SqlDefaultTxOptions(),
      SqlNoDeadline());
    try
      S.FailAfterExec := FakeError('XX000', 'fatal', sdRetire);
      Raised := False;
      try
        Res := Tx.Exec('update t set a = 1', ZeroParamsShim(),
          SqlNoDeadline());
      except
        on E: ESqlError do
          Raised := True;
      end;
      AssertTrue('poisoning failure surfaces', Raised);
      AssertTrue('tx rollback-required', Tx.State = stRollbackRequired);
    finally
      Tx.Free();
    end;
    Conn.Free();
    AssertEquals('poisoned session retired', 0, Pool.IdleSessions());
    AssertEquals('budget restored', 0, Pool.ActiveSessions());
    Conn := Pool.Acquire(SqlNoDeadline());
    try
      Res := Conn.Exec('select 1', ZeroParamsShim(),
        SqlNoDeadline());
      AssertTrue('pool usable after retire', Res.HasRowsAffected);
    finally
      Conn.Free();
    end;
    AssertEquals('new session opened', 2, Fake.KindCount(fckOpen));
  finally
    Pool.Free();
    Fake.Free();
  end;
end;

{ A pooled transaction can close a query row set and still commit:
  the row-set close settles its checkout without resetting the
  tx-owned session (merge seam T1 over R2). }
procedure TT1TransactionTests.TestPooledTxQueryCloseThenCommit;
var
  Fake: TSqlFakeConnector;
  Pool: TSqlPool;
  Conn: TSqlConnection;
  Tx: TSqlTransaction;
  Rows: TSqlRowSet;
begin
  Fake := TSqlFakeConnector.Create(nil);
  Pool := PoolOfSize(Fake, 1);
  try
    Conn := Pool.Acquire(SqlNoDeadline());
    try
      Tx := Conn.BeginTransaction(SqlDefaultTxOptions(),
        SqlNoDeadline());
      try
        Fake.CursorColumns := FakeTwoColumns();
        Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
        Rows := Tx.Query('select id, total from t', ZeroParamsShim(),
          SqlNoDeadline());
        Rows.Close();
        AssertTrue('session still in tx after rowset close',
          Fake.LastSession().TxActive);
        Tx.Commit(SqlNoDeadline());
        AssertTrue('pooled tx committed after rowset close',
          Tx.State = stCommitted);
        AssertEquals('one commit sent', 1,
          Fake.KindCount(fckCommit));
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

initialization
  RegisterTest(TT1TransactionTests);

end.
