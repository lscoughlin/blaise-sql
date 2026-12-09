{ O6 live equivalence consumer (card POST-O6).

  A clean application over the installed `blaise-sql` and
  `blaise-sql-pgsql` packages only. It runs the same traffic through
  the ordinary and the observed handles against one live PostgreSQL
  server and requires identical SQL results and errors:

  * direct queries (ordinary `SqlConnect` vs `SqlConnectObserved`),
  * pooled queries (ordinary `TSqlPool` vs `SqlCreateObservedPool`),
  * an early stream close on both sides,
  * a database error (missing table) on both sides,
  * a command set (two inserts, exercises the POST-O6 factory wiring
    on the observed connection) and a prepared batch on both sides.

  Every probe prints one deterministic `O6 live` line; the program
  ends with `O6 live done failed=0` and exits non-zero otherwise.
  Connection from the environment (same names as the live suites):
  BLAISE_PGSQL_HOST/PORT/USER/PASSWORD/DB. }

program O6Live;

uses
  Sql.Client, Sql.Driver, Sql.Observability, Sql.Pool, Sql.Types,
  SysUtils, Pgsql.Proto.Startup, Sql.Pgsql;

var
  GFailed: Int;

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

procedure Fail(const AName: string);
begin
  WriteLn('O6 live FAIL ' + AName);
  GFailed := GFailed + 1;
end;

procedure Check(ACond: Boolean; const AName: string);
begin
  if not ACond then
    Fail(AName);
end;

function ConnParams(): TPgsqlConnectionParams;
var
  PortS: string;
begin
  Result.Host := Env('BLAISE_PGSQL_HOST', '127.0.0.1');
  PortS := Env('BLAISE_PGSQL_PORT', '55432');
  Result.Port := StrToIntDef(PortS, 55432);
  Result.User := Env('BLAISE_PGSQL_USER', 'postgres');
  Result.Password := Env('BLAISE_PGSQL_PASSWORD', 'postgres');
  Result.Database := Env('BLAISE_PGSQL_DB', 'postgres');
  Result.SslMode := smPrefer;
  Result.ConnectTimeoutMs := 10000;
  Result.RequireChannelBinding := False;
end;

function O6Target(): TSqlObservationTarget;
var
  PortS: string;
begin
  Result.SystemName := 'postgresql';
  Result.Namespace := 'o6';
  Result.ServerAddress := Env('BLAISE_PGSQL_HOST', '127.0.0.1');
  PortS := Env('BLAISE_PGSQL_PORT', '55432');
  Result.ServerPort := StrToIntDef(PortS, 55432);
end;

function ZeroParams(): TSqlParamArray;
begin
  SetLength(Result, 0);
end;

{ Collect id=val; pairs in row order for one SELECT. }
function CollectAll(DB: TSqlConnection; const AWhere: string): string;
var
  Rows: TSqlRowSet;
  Row: TSqlRow;
  I: Int64;
  S: string;
begin
  Result := '';
  Rows := DB.Query(
    'select id, val from o6_probe where ' + AWhere + ' order by id',
    ZeroParams(), SqlNoDeadline());
  try
    for Row in Rows do
    begin
      if not Row.ReadInt64(0, I) then
      begin
        Fail('collect id');
        Row.Free();
        Continue;
      end;
      if not Row.ReadString(1, S) then
      begin
        Fail('collect val');
        Row.Free();
        Continue;
      end;
      Result := Result + IntToStr(I) + '=' + S + ';';
      Row.Free();
    end;
  finally
    Rows.Free();
  end;
end;

procedure ExecOne(DB: TSqlConnection; const ASql: string);
var
  Params: TSqlParamArray;
  R: TSqlCommandResult;
begin
  SetLength(Params, 0);
  R := DB.Exec(ASql, Params, SqlNoDeadline());
end;

procedure InsertRow(DB: TSqlConnection; AId: Int64; const AVal: string);
var
  Stmt: TSqlStatement;
begin
  Stmt := DB.Prepare(
    'insert into o6_probe(id, val) values (:id, :val)');
  try
    Stmt.Bind('id', AId);
    Stmt.Bind('val', AVal);
    Stmt.Exec(SqlNoDeadline());
  finally
    Stmt.Free();
  end;
end;

{ Early close after one row: returns rows seen before Close. }
function EarlyClose(DB: TSqlConnection): Int;
var
  Rows: TSqlRowSet;
  Enum: TSqlRowEnumerator;
begin
  Result := 0;
  Rows := DB.Query('select id from o6_probe order by id',
    ZeroParams(), SqlNoDeadline());
  try
    Enum := Rows.GetEnumerator();
    try
      while (Result < 1) and Enum.MoveNext() do
      begin
        Enum.GetCurrent().Free();
        Result := Result + 1;
      end;
    finally
      Enum.Free();
    end;
    Rows.Close();
  finally
    Rows.Free();
  end;
end;

{ Missing-table error: returns ClassName + ' | ' + Message. }
function CaptureError(DB: TSqlConnection): string;
var
  Rows: TSqlRowSet;
begin
  Result := 'no-error';
  try
    Rows := DB.Query('select * from o6_missing', ZeroParams(),
      SqlNoDeadline());
    try
      while Rows.GetEnumerator().MoveNext() do
      begin
      end;
    finally
      Rows.Free();
    end;
  except
    on E: Exception do
      Result := E.ClassName + ' | ' + E.Message;
  end;
end;

{ Two-insert command set: returns result count and set outcome. }
procedure RunSet(DB: TSqlConnection; ABase: Int64;
  out ACount: Int; out AOutcome: TSqlCommandSetOutcome);
var
  Sets: TSqlCommandSet;
  Res: TSqlCommandResults;
  Stmt: TSqlStatement;
begin
  ACount := -1;
  Sets := DB.CreateCommandSet();
  try
    Stmt := DB.Prepare(
      'insert into o6_probe(id, val) values (:id, :val)');
    Stmt.Bind('id', ABase);
    Stmt.Bind('val', 'set-a');
    Sets.Add(Stmt);
    Stmt := DB.Prepare(
      'insert into o6_probe(id, val) values (:id, :val)');
    Stmt.Bind('id', ABase + 1);
    Stmt.Bind('val', 'set-b');
    Sets.Add(Stmt);
    Res := Sets.Exec();
    try
      ACount := Res.Count;
    finally
      Res.Free();
    end;
    AOutcome := Sets.Outcome;
  finally
    Sets.Free();
  end;
end;

{ Two-entry prepared batch: returns result count. }
function RunBatch(DB: TSqlConnection; ABase: Int64): Int;
var
  Batch: TBatchStatement;
  Res: TSqlCommandResults;
begin
  Result := -1;
  Batch := DB.PrepareBatch(
    'insert into o6_probe(id, val) values (:id, :val)');
  try
    Batch.Bind('id', ABase);
    Batch.Bind('val', 'batch-a');
    Batch.AddBatch();
    Batch.Bind('id', ABase + 1);
    Batch.Bind('val', 'batch-b');
    Batch.AddBatch();
    Res := Batch.Exec(SqlNoDeadline());
    try
      Result := Res.Count;
    finally
      Res.Free();
    end;
  finally
    Batch.Free();
  end;
end;

var
  Connector, ObsConnector, PoolConnector, ObsPoolConnector:
    TPgsqlDriverConnector;
  DB, ObsConn: TSqlConnection;
  Pool: TSqlPool;
  ObsPool: TSqlObservedPool;
  Obs: TSqlRecordingObserver;
  Opts: TSqlPoolOptions;
  Ordinary, Observed: string;
  GotOrdinary, GotObserved: Int;
  ErrOrdinary, ErrObserved: string;
  CountOrdinary, CountObserved: Int;
  OutOrdinary, OutObserved: TSqlCommandSetOutcome;
  StartOp: TSqlObservedOperation;
  FinishesBefore: Int;

begin
  GFailed := 0;

  Connector := TPgsqlDriverConnector.Create(ConnParams(), nil);
  ObsConnector := TPgsqlDriverConnector.Create(ConnParams(), nil);
  PoolConnector := TPgsqlDriverConnector.Create(ConnParams(), nil);
  ObsPoolConnector := TPgsqlDriverConnector.Create(ConnParams(), nil);
  try
    DB := SqlConnect(Connector, SqlNoDeadline());
    Obs := TSqlRecordingObserver.Create(False);
    try
      ObsConn := SqlConnectObserved(ObsConnector, SqlNoDeadline(),
        Obs, O6Target());
      try
        ExecOne(DB, 'drop table if exists o6_probe');
        ExecOne(DB,
          'create table o6_probe(id bigint primary key, val text)');
        InsertRow(DB, 1, 'one');
        InsertRow(DB, 2, 'two');
        InsertRow(DB, 3, 'three');

        { Direct query equivalence. }
        Obs.Clear();
        Ordinary := CollectAll(DB, 'id < 10');
        Observed := CollectAll(ObsConn, 'id < 10');
        Check(Ordinary <> '', 'direct rows');
        Check(Ordinary = Observed, 'direct equivalence');
        WriteLn('O6 live direct rows=' + Ordinary);
        Check(Obs.CursorCount() = 1, 'direct one cursor');

        { Pooled query equivalence. }
        Opts := SqlDefaultPoolOptions();
        Opts.MaxSessions := 2;
        Pool := TSqlPool.Create(PoolConnector, Opts);
        PoolConnector := nil;
        try
          ObsPool := SqlCreateObservedPool(ObsPoolConnector, Opts,
            Obs, O6Target(), 'o6pool');
          ObsPoolConnector := nil;
          try
            Ordinary := CollectAll(Pool, 'id < 10');
            Observed := CollectAll(ObsPool, 'id < 10');
            Check(Ordinary = Observed, 'pool equivalence');
            WriteLn('O6 live pool rows=' + Ordinary);
          finally
            ObsPool.Free();
          end;
        finally
          Pool.Free();
        end;

        { Early stream close on both sides. }
        Obs.Clear();
        GotOrdinary := EarlyClose(DB);
        GotObserved := EarlyClose(ObsConn);
        Check((GotOrdinary = 1) and (GotObserved = 1),
          'early close rows');
        Check(Obs.CursorCount() = 1, 'early close one cursor');
        Check(not Obs.LastCursorResult().FullyConsumed,
          'early close not consumed');
        WriteLn('O6 live early rows=1 consumed=false');

        { Database error equivalence. }
        FinishesBefore := Obs.FinishCount();
        ErrOrdinary := CaptureError(DB);
        ErrObserved := CaptureError(ObsConn);
        Check(ErrOrdinary <> 'no-error', 'ordinary error raised');
        Check(ErrOrdinary = ErrObserved, 'error equivalence');
        Check(Obs.FinishCount() = FinishesBefore + 1,
          'error one finish');
        Check(Obs.LastResult().Outcome = sooFailed,
          'error outcome failed');
        WriteLn('O6 live error=' + ErrOrdinary);

        { Command-set batch equivalence (observed side runs the
          POST-O6 factory wiring on the live server). }
        Obs.Clear();
        RunSet(DB, 21, CountOrdinary, OutOrdinary);
        RunSet(ObsConn, 31, CountObserved, OutObserved);
        Check(CountOrdinary = 2, 'ordinary set count');
        Check(CountObserved = 2, 'observed set count');
        Check(OutOrdinary = scoCommitted, 'ordinary committed');
        Check(OutObserved = scoCommitted, 'observed committed');
        Check(Obs.FinishCount() = 1, 'set one finish');
        StartOp := Obs.LastStart().Operation;
        Check(StartOp = sooCommandSet, 'set operation kind');
        Check(Obs.LastResult().Outcome = sooSucceeded,
          'set outcome succeeded');
        WriteLn('O6 live set count=2 committed=true');

        { Prepared-batch equivalence. }
        Check(RunBatch(DB, 41) = 2, 'ordinary batch count');
        Obs.Clear();
        Check(RunBatch(ObsConn, 51) = 2, 'observed batch count');
        Check(Obs.FinishCount() = 1, 'batch one finish');
        WriteLn('O6 live batch count=2');

        WriteLn('O6 live events starts=' +
          IntToStr(Obs.StartCount()) + ' finishes=' +
          IntToStr(Obs.FinishCount()) + ' cursors=' +
          IntToStr(Obs.CursorCount()) + ' poolstates=' +
          IntToStr(Obs.PoolStateCount()));

        ExecOne(DB, 'drop table o6_probe');
      finally
        ObsConn.Free();
      end;
    finally
      Obs.Free();
    end;
    DB.Free();
  finally
    if PoolConnector <> nil then
      PoolConnector.Free();
    if ObsPoolConnector <> nil then
      ObsPoolConnector.Free();
    ObsConnector.Free();
    Connector.Free();
  end;
  WriteLn('O6 live done failed=' + IntToStr(GFailed));
  if GFailed <> 0 then
    Halt(1);
end.
