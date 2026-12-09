{
  blaise-sql F0 tests: fake driver and fixture self-test.

  Asserts one explicit begin, known cursor metadata with SqlCell-stamped
  cells, stale-handle rejection after reset, distinguishable pre/post
  send failures, gates that resume without sleeps, the driver-owned
  implicit cursor transaction, the failed explicit transaction, per
  session SQL attribution, savepoint logging and the lost commit
  acknowledgement.
}

unit Sql.F0.Tests;

interface

uses
  blaise.testing, Numerics.Decimal, Sql.Driver, Sql.Test.Driver, Sql.Types,
  SysUtils;

type
  TF0FakeTests = class(TTestCase)
  published
    procedure TestOneBegin;
    procedure TestKnownCursorMetadata;
    procedure TestStaleHandleRejection;
    procedure TestPrePostSendFailures;
    procedure TestGatesResumeWithoutSleeps;
    procedure TestImplicitCursorTransaction;
    procedure TestFailedExplicitTransaction;
    procedure TestWhichSqlOnWhichSession;
    procedure TestSavepointRoundTrip;
    procedure TestLostCommitAck;
  end;

implementation

function OpenSession(AConn: TSqlFakeConnector): TSqlFakeSession;
begin
  Result := TSqlFakeSession(AConn.Open(SqlNoDeadline()));
end;

function EmptyCmd(const ASql: string): TSqlBoundCommand;
begin
  Result.Sql := ASql;
  Result.Pattern := ColonPrefix;
  SetLength(Result.Binds, 0);
end;

function ExecCount(const ACalls: TSqlFakeCallArray;
  const ASql: string): Int;
var
  I: Int;
begin
  Result := 0;
  for I := 0 to High(ACalls) do
    if (ACalls[I].Kind = fckExec) and (ACalls[I].Sql = ASql) then
      Result := Result + 1;
end;

function ExecNoteCount(const ACalls: TSqlFakeCallArray;
  const ANote: string): Int;
var
  I: Int;
begin
  Result := 0;
  for I := 0 to High(ACalls) do
    if (ACalls[I].Kind = fckExec) and (ACalls[I].Note = ANote) then
      Result := Result + 1;
end;

procedure TF0FakeTests.TestOneBegin;
var
  Clock: TSqlFakeClock;
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
begin
  Clock := TSqlFakeClock.Create(1000);
  Conn := TSqlFakeConnector.Create(Clock);
  try
    S := OpenSession(Conn);
    S.BeginTx(SqlDefaultTxOptions(), SqlNoDeadline());
    AssertTrue('explicit tx active', S.TxActive);
    S.Commit(SqlNoDeadline());
    AssertFalse('tx closed', S.TxActive);
    AssertEquals('exactly one begin', 1, Conn.KindCount(fckBegin));
    AssertEquals('one commit', 1, Conn.KindCount(fckCommit));
  finally
    Conn.Free();
  end;
end;

procedure TF0FakeTests.TestKnownCursorMetadata;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Cur: TSqlFakeCursor;
  Col: TSqlColumn;
  V: TSqlValue;
  D: TDecimal;
  RowCount: Int;
begin
  Conn := TSqlFakeConnector.Create(nil);
  try
    Conn.CursorColumns := FakeTwoColumns();
    Conn.CursorRows := FakeTwoRows(Conn.CursorColumns);
    S := OpenSession(Conn);
    Cur := TSqlFakeCursor(S.OpenCursor(EmptyCmd('select id, total'),
      SqlNoDeadline()));
    try
      AssertEquals('two projected columns', 2, Cur.ColumnCount());
      Col := Cur.Column(0);
      AssertEquals('first label', 'id', Col.Name);
      AssertEquals('first ordinal', 0, Col.Ordinal);
      AssertTrue('first kind', Col.SqlKind = skInt64);
      Col := Cur.Column(1);
      AssertEquals('second label', 'total', Col.Name);
      RowCount := 0;
      while Cur.Fetch(SqlNoDeadline()) do
      begin
        RowCount := RowCount + 1;
        V := Cur.Value(0);
        AssertEquals('id label', 'id', V.Name);
        AssertEquals('id ordinal', 0, V.Ordinal);
        AssertTrue('id kind', V.SqlKind = skInt64);
        if RowCount = 1 then
        begin
          AssertEquals('first id', Int64(1), V.AsInt64());
          V := Cur.Value(1);
          AssertTrue('first total reads', V.ReadDecimal(D));
          AssertEquals('first total kept', '19.99', D.ToString());
        end
        else
        begin
          AssertEquals('second id', Int64(2), V.AsInt64());
          V := Cur.Value(1);
          AssertTrue('second total is null', V.IsNull);
          AssertFalse('null total reads false', V.ReadDecimal(D));
        end;
      end;
      AssertEquals('two rows fetched', 2, RowCount);
      Cur.Finish(SqlNoDeadline());
    finally
      Cur.Free();
    end;
  finally
    Conn.Free();
  end;
end;

procedure TF0FakeTests.TestStaleHandleRejection;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Cur, Fresh: TSqlFakeCursor;
  StaleCount: Int;
begin
  Conn := TSqlFakeConnector.Create(nil);
  try
    Conn.CursorColumns := FakeTwoColumns();
    Conn.CursorRows := FakeTwoRows(Conn.CursorColumns);
    S := OpenSession(Conn);
    Cur := TSqlFakeCursor(S.OpenCursor(EmptyCmd('select 1'),
      SqlNoDeadline()));
    try
      AssertTrue('first fetch works', Cur.Fetch(SqlNoDeadline()));
      S.ResetForReuse(SqlNoDeadline());
      StaleCount := 0;
      try
        Cur.Fetch(SqlNoDeadline());
      except
        on E: ESqlStateError do
          StaleCount := StaleCount + 1;
      end;
      try
        Cur.Value(0);
      except
        on E: ESqlStateError do
          StaleCount := StaleCount + 1;
      end;
      AssertEquals('stale cursor rejected twice', 2, StaleCount);
      Fresh := TSqlFakeCursor(S.OpenCursor(EmptyCmd('select 1'),
        SqlNoDeadline()));
      try
        AssertTrue('fresh cursor works', Fresh.Fetch(SqlNoDeadline()));
        Fresh.Finish(SqlNoDeadline());
      finally
        Fresh.Free();
      end;
    finally
      Cur.Free();
    end;
  finally
    Conn.Free();
  end;
end;

procedure TF0FakeTests.TestPrePostSendFailures;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  PreState, PostState: string;
  All: TSqlFakeCallArray;
  Res: TSqlCommandResult;
begin
  Conn := TSqlFakeConnector.Create(nil);
  try
    S := OpenSession(Conn);
    S.FailBeforeSend := FakeError('F0PRE', 'boom before send', sdUsable);
    PreState := '';
    try
      Res := S.Exec(EmptyCmd('update t set a = 1'), SqlNoDeadline());
    except
      on E: ESqlError do
        PreState := E.SqlState;
    end;
    AssertEquals('pre-send sqlstate', 'F0PRE', PreState);
    S.FailBeforeSend := NoFakeError();
    S.FailAfterExec := FakeError('F0POST', 'boom after send', sdRetire);
    PostState := '';
    try
      Res := S.Exec(EmptyCmd('update t set a = 1'), SqlNoDeadline());
    except
      on E: ESqlError do
        PostState := E.SqlState;
    end;
    AssertEquals('post-send sqlstate', 'F0POST', PostState);
    AssertTrue('failures distinguishable', PreState <> PostState);
    All := Conn.Calls();
    AssertEquals('both attempts logged', 2, ExecCount(All,
      'update t set a = 1'));
    AssertEquals('only the post-send attempt sent', 1,
      ExecNoteCount(All, 'sent'));
    AssertEquals('pre-send logged as rejected', 1,
      ExecNoteCount(All, 'rejected pre-send'));
  finally
    Conn.Free();
  end;
end;

procedure TF0FakeTests.TestGatesResumeWithoutSleeps;
var
  Gate: TSqlFakeGate;
begin
  Gate := TSqlFakeGate.Create(False);
  try
    AssertFalse('unreleased gate does not pass', Gate.Wait());
    Gate.Release();
    AssertTrue('released gate passes', Gate.Wait());
    AssertTrue('gate stays released', Gate.IsReleased());
  finally
    Gate.Free();
  end;
end;

procedure TF0FakeTests.TestImplicitCursorTransaction;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Cur: TSqlFakeCursor;
begin
  Conn := TSqlFakeConnector.Create(nil);
  try
    Conn.CursorColumns := FakeTwoColumns();
    Conn.CursorRows := FakeTwoRows(Conn.CursorColumns);
    S := OpenSession(Conn);
    S.ImplicitTx := True;
    Cur := TSqlFakeCursor(S.OpenCursor(EmptyCmd('select id'),
      SqlNoDeadline()));
    try
      AssertTrue('implicit tx opens with cursor', S.TxActive);
      AssertEquals('implicit begin logged', 1, Conn.KindCount(fckBegin));
      while Cur.Fetch(SqlNoDeadline()) do
      begin
      end;
      Cur.Finish(SqlNoDeadline());
      AssertFalse('implicit tx commits at finish', S.TxActive);
      AssertEquals('implicit commit logged', 1, Conn.KindCount(fckCommit));
    finally
      Cur.Free();
    end;
  finally
    Conn.Free();
  end;
end;

procedure TF0FakeTests.TestFailedExplicitTransaction;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Res: TSqlCommandResult;
  Failed, CommitRejected: Boolean;
begin
  Conn := TSqlFakeConnector.Create(nil);
  try
    S := OpenSession(Conn);
    S.BeginTx(SqlDefaultTxOptions(), SqlNoDeadline());
    S.FailAfterExec := FakeError('23505', 'duplicate key', sdRetire);
    Failed := False;
    try
      Res := S.Exec(EmptyCmd('insert into t values (1)'),
        SqlNoDeadline());
    except
      on E: ESqlError do
        Failed := True;
    end;
    AssertTrue('exec failed', Failed);
    AssertTrue('transaction marked failed', S.TxFailed);
    CommitRejected := False;
    try
      S.Commit(SqlNoDeadline());
    except
      on E: ESqlStateError do
        CommitRejected := True;
    end;
    AssertTrue('commit after failure rejected', CommitRejected);
    S.Rollback(SqlNoDeadline());
    AssertFalse('rollback clears failure', S.TxFailed);
    AssertFalse('rollback ends tx', S.TxActive);
  finally
    Conn.Free();
  end;
end;

procedure TF0FakeTests.TestWhichSqlOnWhichSession;
var
  Conn: TSqlFakeConnector;
  S1, S2: TSqlFakeSession;
  Res: TSqlCommandResult;
  C1, C2: TSqlFakeCallArray;
begin
  Conn := TSqlFakeConnector.Create(nil);
  try
    S1 := OpenSession(Conn);
    S2 := OpenSession(Conn);
    AssertTrue('distinct sessions', S1.SessionId <> S2.SessionId);
    Res := S1.Exec(EmptyCmd('select one'), SqlNoDeadline());
    Res := S2.Exec(EmptyCmd('select two'), SqlNoDeadline());
    C1 := Conn.CallsForSession(S1.SessionId);
    C2 := Conn.CallsForSession(S2.SessionId);
    AssertEquals('session one ran one exec', 1,
      ExecCount(C1, 'select one'));
    AssertEquals('session one ran nothing else', 0,
      ExecCount(C1, 'select two'));
    AssertEquals('session two ran one exec', 1,
      ExecCount(C2, 'select two'));
  finally
    Conn.Free();
  end;
end;

procedure TF0FakeTests.TestSavepointRoundTrip;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Raised: Boolean;
begin
  Conn := TSqlFakeConnector.Create(nil);
  try
    S := OpenSession(Conn);
    S.BeginTx(SqlDefaultTxOptions(), SqlNoDeadline());
    S.CreateSavepoint('sp1', SqlNoDeadline());
    S.RollbackToSavepoint('sp1', SqlNoDeadline());
    S.ReleaseSavepoint('sp1', SqlNoDeadline());
    AssertEquals('savepoint logged', 1, Conn.KindCount(fckSavepoint));
    AssertEquals('rollback-to logged', 1, Conn.KindCount(fckRollbackTo));
    S.FailRollbackTo := FakeError('F0RB', 'cannot roll back', sdRetire);
    Raised := False;
    try
      S.RollbackToSavepoint('sp1', SqlNoDeadline());
    except
      on E: ESqlError do
        Raised := True;
    end;
    AssertTrue('failed rollback-to raises', Raised);
    AssertEquals('failed rollback-to still logged', 2,
      Conn.KindCount(fckRollbackTo));
    S.Discard();
    Raised := False;
    try
      S.Commit(SqlNoDeadline());
    except
      on E: ESqlStateError do
        Raised := True;
    end;
    AssertTrue('discarded session rejected', Raised);
  finally
    Conn.Free();
  end;
end;

procedure TF0FakeTests.TestLostCommitAck;
var
  Conn: TSqlFakeConnector;
  S: TSqlFakeSession;
  Raised: Boolean;
begin
  Conn := TSqlFakeConnector.Create(nil);
  try
    S := OpenSession(Conn);
    S.BeginTx(SqlDefaultTxOptions(), SqlNoDeadline());
    S.LoseCommitAck := True;
    Raised := False;
    try
      S.Commit(SqlNoDeadline());
    except
      on E: ESqlUnknownOutcomeError do
        Raised := True;
    end;
    AssertTrue('lost ack raises unknown outcome', Raised);
    AssertFalse('tx no longer active', S.TxActive);
  finally
    Conn.Free();
  end;
end;

initialization
  RegisterTest(TF0FakeTests);
end.
