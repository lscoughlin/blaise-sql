{ POST-O0 plain-only baseline consumer.

  A clean application built only against the installed blaise-sql
  package. It exercises the ordinary direct and pooled attachment
  modes in one process (direct Exec/Query, prepared Exec,
  transaction Commit, pool Acquire Exec/Query, pool convenience Exec)
  and prints deterministic P0 lines plus the public-record layout
  sizes the zero-overhead gate compares. It links zero observer code:
  the linked-symbols probe asserts that. }

program Plain;

uses
  P0Fake, Sql.Client, Sql.Driver, Sql.Pool, Sql.Types, SysUtils;

var
  GFailed: Int;

procedure Fail(const AName: string);
begin
  WriteLn('P0 plain FAIL ' + AName);
  GFailed := GFailed + 1;
end;

procedure NoArgs(out AArgs: TSqlParamArray);
begin
  SetLength(AArgs, 0);
end;

procedure CheckExec(ACmds: TSqlCommands; const ATag: string);
var
  Args: TSqlParamArray;
  R: TSqlCommandResult;
begin
  NoArgs(Args);
  R := ACmds.Exec('SELECT 1', Args, SqlNoDeadline());
  WriteLn('P0 plain exec ' + ATag +
    ' affected=' + IntToStr(R.RowsAffected));
  if R.HasRowsAffected then
    Fail(ATag + ' affected-known');
  if R.RowsAffected <> 0 then
    Fail(ATag + ' affected-value');
end;

procedure CheckQuery(ACmds: TSqlCommands; const ATag: string);
var
  Args: TSqlParamArray;
  Rows: TSqlRowSet;
  Row: TSqlRow;
  N: Int;
begin
  NoArgs(Args);
  Rows := ACmds.Query('SELECT 1', Args, SqlNoDeadline());
  try
    N := 0;
    for Row in Rows do
    begin
      N := N + 1;
      Row.Free();
    end;
    WriteLn('P0 plain query ' + ATag + ' rows=' + IntToStr(N));
    if N <> 0 then
      Fail(ATag + ' row-count');
  finally
    Rows.Free();
  end;
end;

procedure CheckPrepared(ADB: TSqlConnection);
var
  Stmt: TSqlStatement;
  R: TSqlCommandResult;
begin
  Stmt := ADB.Prepare('SELECT 1');
  try
    R := Stmt.Exec();
    WriteLn('P0 plain prepared affected=' +
      IntToStr(R.RowsAffected));
    if R.HasRowsAffected then
      Fail('prepared affected-known');
  finally
    Stmt.Free();
  end;
end;

procedure CheckTx(ADB: TSqlConnection);
var
  Tx: TSqlTransaction;
  Args: TSqlParamArray;
  R: TSqlCommandResult;
begin
  Tx := ADB.BeginTransaction(SqlDefaultTxOptions(),
    SqlNoDeadline());
  try
    NoArgs(Args);
    R := Tx.Exec('SELECT 1', Args, SqlNoDeadline());
    if R.HasRowsAffected then
      Fail('tx affected-known');
    Tx.Commit(SqlNoDeadline());
    if Tx.State <> stCommitted then
      Fail('tx state');
    WriteLn('P0 plain tx committed');
  finally
    Tx.Free();
  end;
end;

procedure PrintLayouts;
begin
  WriteLn('P0 layout TSqlPoolOptions=' +
    IntToStr(SizeOf(TSqlPoolOptions)));
  WriteLn('P0 layout TSqlOperation=' +
    IntToStr(SizeOf(TSqlOperation)));
  WriteLn('P0 layout TSqlCommandResult=' +
    IntToStr(SizeOf(TSqlCommandResult)));
  WriteLn('P0 layout TSqlBinding=' +
    IntToStr(SizeOf(TSqlBinding)));
  WriteLn('P0 layout TSqlBoundCommand=' +
    IntToStr(SizeOf(TSqlBoundCommand)));
  WriteLn('P0 layout TSqlValue=' +
    IntToStr(SizeOf(TSqlValue)));
  WriteLn('P0 layout TSqlParam=' +
    IntToStr(SizeOf(TSqlParam)));
  WriteLn('P0 layout TSqlTxOptions=' +
    IntToStr(SizeOf(TSqlTxOptions)));
  WriteLn('P0 layout TSqlColumn=' +
    IntToStr(SizeOf(TSqlColumn)));
end;

var
  Fake: TP0FakeConnector;
  DB: TSqlConnection;
  Pool: TSqlPool;
  Opts: TSqlPoolOptions;
  C: TSqlConnection;

begin
  GFailed := 0;
  Fake := TP0FakeConnector.Create();
  try
    DB := SqlConnect(Fake, SqlNoDeadline());
    try
      CheckExec(DB, 'direct');
      CheckQuery(DB, 'direct');
      CheckPrepared(DB);
      CheckTx(DB);
    finally
      DB.Free();
    end;
    Opts := SqlDefaultPoolOptions();
    Pool := TSqlPool.Create(Fake, Opts);
    try
      C := Pool.Acquire(SqlNoDeadline());
      try
        CheckExec(C, 'checkout');
        CheckQuery(C, 'checkout');
      finally
        C.Free();
      end;
      CheckExec(Pool, 'pool');
      CheckQuery(Pool, 'pool');
      WriteLn('P0 plain pool active=' +
        IntToStr(Pool.ActiveSessions()) + ' idle=' +
        IntToStr(Pool.IdleSessions()) + ' waiters=' +
        IntToStr(Pool.WaitingWaiters()));
      if Pool.ActiveSessions() <> 1 then
        Fail('pool active');
      if Pool.IdleSessions() <> 1 then
        Fail('pool idle');
      if Pool.WaitingWaiters() <> 0 then
        Fail('pool waiters');
    finally
      Pool.Free();
    end;
    PrintLayouts();
  finally
    Fake.Free();
  end;
  WriteLn('P0 plain done failed=' + IntToStr(GFailed));
  if GFailed <> 0 then
    Halt(1);
end.
