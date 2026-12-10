{ Mixed ordinary/observed baseline consumer.

  A clean application built only against the installed blaise-sql
  package. It runs both attachment modes in one process — an ordinary
  direct connection plus its observed-side wrapper, and an ordinary
  pool plus its observed-side wrapper — and drives identical Exec/Query
  traffic through all four handles. The wrappers come from the
  separate P0Observed unit, which shares the existing public types
  (field, parameter and return types) with the ordinary
  implementation without any change to the ordinary units. Identical
  traffic through ordinary and wrapped handles must print identical
  results; the inheritance half of the sharing shape (deriving from
  the public command types) is proved from source by source_proof/. }

program Mixed;

uses
  P0Fake, P0Observed, Sql.Client, Sql.Driver, Sql.Pool, Sql.Types,
  SysUtils;

var
  GFailed: Int;

procedure Fail(const AName: string);
begin
  WriteLn('P0 mixed FAIL ' + AName);
  GFailed := GFailed + 1;
end;

procedure NoArgs(out AArgs: TSqlParamArray);
begin
  SetLength(AArgs, 0);
end;

{ A base-typed receiver: the ordinary pool substitutes for
  TSqlCommands here, proving the ordinary handles share the commands
  contract the observed wrappers forward to. }
procedure RunExec(ACmds: TSqlCommands; const ATag: string;
  out AAffected: Int64);
var
  Args: TSqlParamArray;
  R: TSqlCommandResult;
begin
  NoArgs(Args);
  R := ACmds.Exec('SELECT 1', Args, SqlNoDeadline());
  WriteLn('P0 mixed exec ' + ATag +
    ' affected=' + IntToStr(R.RowsAffected));
  if R.HasRowsAffected then
    Fail(ATag + ' affected-known');
  AAffected := R.RowsAffected;
end;

procedure RunObsExecPool(AObs: TProofObservedPool; const ATag: string;
  out AAffected: Int64);
var
  Args: TSqlParamArray;
  R: TSqlCommandResult;
begin
  NoArgs(Args);
  R := AObs.Exec('SELECT 1', Args, SqlNoDeadline());
  WriteLn('P0 mixed exec ' + ATag +
    ' affected=' + IntToStr(R.RowsAffected));
  if R.HasRowsAffected then
    Fail(ATag + ' affected-known');
  AAffected := R.RowsAffected;
end;

procedure RunObsExecConn(AObs: TProofObservedConnection;
  const ATag: string; out AAffected: Int64);
var
  Args: TSqlParamArray;
  R: TSqlCommandResult;
begin
  NoArgs(Args);
  R := AObs.Exec('SELECT 1', Args, SqlNoDeadline());
  WriteLn('P0 mixed exec ' + ATag +
    ' affected=' + IntToStr(R.RowsAffected));
  if R.HasRowsAffected then
    Fail(ATag + ' affected-known');
  AAffected := R.RowsAffected;
end;

procedure RunQuery(ACmds: TSqlCommands; const ATag: string;
  out ARows: Int);
var
  Args: TSqlParamArray;
  Rows: TSqlRowSet;
  Row: TSqlRow;
begin
  NoArgs(Args);
  Rows := ACmds.Query('SELECT 1', Args, SqlNoDeadline());
  try
    ARows := 0;
    for Row in Rows do
    begin
      ARows := ARows + 1;
      Row.Free();
    end;
    WriteLn('P0 mixed query ' + ATag + ' rows=' + IntToStr(ARows));
  finally
    Rows.Free();
  end;
end;

var
  Fake: TP0FakeConnector;
  DB: TSqlConnection;
  ObsDB: TProofObservedConnection;
  Pool: TSqlPool;
  ObsPool: TProofObservedPool;
  Opts: TSqlPoolOptions;
  C: TSqlConnection;
  ObsC: TProofObservedConnection;
  AOrd, AObs: Int64;
  NOrd, NObs: Int;

begin
  GFailed := 0;
  Fake := TP0FakeConnector.Create();
  try
    DB := SqlConnect(Fake, SqlNoDeadline());
    ObsDB := TProofObservedConnection.Create(DB);
    try
      RunExec(DB, 'direct', AOrd);
      RunQuery(DB, 'direct', NOrd);
      RunObsExecConn(ObsDB, 'observed-direct', AObs);
      if AObs <> AOrd then
        Fail('direct exec parity');
      if ObsDB.WrappedConnection <> DB then
        Fail('direct wrap identity');
    finally
      ObsDB.Free();
      DB.Free();
    end;
    Opts := SqlDefaultPoolOptions();
    Pool := TSqlPool.Create(Fake, Opts);
    ObsPool := TProofObservedPool.Create(Pool);
    try
      RunExec(Pool, 'pool', AOrd);
      RunQuery(Pool, 'pool', NOrd);
      RunObsExecPool(ObsPool, 'observed-pool', AObs);
      if AObs <> AOrd then
        Fail('pool exec parity');
      if ObsPool.WrappedPool <> Pool then
        Fail('pool wrap identity');
      C := Pool.Acquire(SqlNoDeadline());
      ObsC := TProofObservedConnection.Create(C);
      try
        RunExec(C, 'checkout', AOrd);
        RunObsExecConn(ObsC, 'observed-checkout', AObs);
        if AObs <> AOrd then
          Fail('checkout exec parity');
      finally
        ObsC.Free();
        C.Free();
      end;
    finally
      ObsPool.Free();
      Pool.Free();
    end;
  finally
    Fake.Free();
  end;
  WriteLn('P0 mixed done failed=' + IntToStr(GFailed));
  if GFailed <> 0 then
    Halt(1);
end.
