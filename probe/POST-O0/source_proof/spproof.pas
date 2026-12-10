{ Source-built sharing proof: the deriving half of the sharing shape.

  Built from source alongside the ordinary units (the shape used by
  Sql.Observability inside the library build): P0Inherit derives from the existing
  TSqlCommands/TSqlConnection, and this program drives identical
  traffic through ordinary and derived handles. Run by the adjacent probe script with the same compiler. }

program SrcProof;

uses
  P0Fake, P0Inherit, Sql.Client, Sql.Driver, Sql.Pool, Sql.Types,
  SysUtils;

var
  GFailed: Int;

procedure Fail(const AName: string);
begin
  WriteLn('P0 srcproof FAIL ' + AName);
  GFailed := GFailed + 1;
end;

procedure NoArgs(out AArgs: TSqlParamArray);
begin
  SetLength(AArgs, 0);
end;

procedure RunExec(ACmds: TSqlCommands; const ATag: string;
  out AAffected: Int64);
var
  Args: TSqlParamArray;
  R: TSqlCommandResult;
begin
  NoArgs(Args);
  R := ACmds.Exec('SELECT 1', Args, SqlNoDeadline());
  WriteLn('P0 srcproof exec ' + ATag +
    ' affected=' + IntToStr(R.RowsAffected));
  if R.HasRowsAffected then
    Fail(ATag + ' affected-known');
  AAffected := R.RowsAffected;
end;

var
  Fake: TP0FakeConnector;
  DB: TSqlConnection;
  ObsDB: TInheritObservedConnection;
  Pool: TSqlPool;
  ObsPool: TInheritObservedPool;
  Opts: TSqlPoolOptions;
  AOrd, AObs: Int64;

begin
  GFailed := 0;
  Fake := TP0FakeConnector.Create();
  try
    DB := SqlConnect(Fake, SqlNoDeadline());
    ObsDB := TInheritObservedConnection.Create(DB);
    try
      RunExec(DB, 'direct', AOrd);
      RunExec(ObsDB, 'observed-direct', AObs);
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
    ObsPool := TInheritObservedPool.Create(Pool);
    try
      RunExec(Pool, 'pool', AOrd);
      RunExec(ObsPool, 'observed-pool', AObs);
      if AObs <> AOrd then
        Fail('pool exec parity');
      if ObsPool.WrappedPool <> Pool then
        Fail('pool wrap identity');
    finally
      ObsPool.Free();
      Pool.Free();
    end;
  finally
    Fake.Free();
  end;
  WriteLn('P0 srcproof done failed=' + IntToStr(GFailed));
  if GFailed <> 0 then
    Halt(1);
end.
