{ POST-O3 external observed-pool proof.

  A clean application built only against the installed blaise-sql
  package. It drives the observed pool end to end over a minimal
  in-probe fake driver: explicit acquisition, checkout exec, a
  commit transaction, explicit and pool-convenience queries with full
  cursor consumption, prepared and batch replay, and close/drain.
  An external observer subclass records every callback through the
  cached interface. }

program PoolObserved;

uses
  O3Fake, Sql.Client, Sql.Driver, Sql.Observability, Sql.Pool,
  Sql.Types, SysUtils;

var
  GFailed: Int;

procedure Fail(const AName: string);
begin
  WriteLn('P3 observed FAIL ' + AName);
  GFailed := GFailed + 1;
end;

{ Base-typed routing for overload-group members, the same AsCommands
  idiom the library suites use on the pinned compiler. }
function AsCommands(const DB: TSqlCommands): TSqlCommands;
begin
  Result := DB;
end;

type
  { External subclass of the installed observer contract. Records
    every callback so the proof can assert event coverage. }
  TExternalPoolObserver = class(TSqlObserver)
  public
    Starts: Int;
    Finishes: Int;
    Cursors: Int;
    PoolStates: Int;
    LastCursorRows: Int64;
    LastCursorConsumed: Boolean;
    function OperationStarted(const AStart: TSqlObservationStart):
      TSqlObserverState; override;
    procedure OperationFinished(const AStart: TSqlObservationStart;
      const AResult: TSqlObservationResult;
      AState: TSqlObserverState); override;
    procedure CursorFinished(const AQuery: TSqlObservationStart;
      const AResult: TSqlCursorResult;
      AQueryState: TSqlObserverState); override;
    procedure PoolStateChanged(const AState: TSqlPoolState);
      override;
  end;

function TExternalPoolObserver.OperationStarted(
  const AStart: TSqlObservationStart): TSqlObserverState;
begin
  Starts := Starts + 1;
  Result := TSqlObserverState.Create();
end;

procedure TExternalPoolObserver.OperationFinished(
  const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult;
  AState: TSqlObserverState);
begin
  Finishes := Finishes + 1;
  if AState = nil then
    GFailed := GFailed + 1;
end;

procedure TExternalPoolObserver.CursorFinished(
  const AQuery: TSqlObservationStart;
  const AResult: TSqlCursorResult;
  AQueryState: TSqlObserverState);
begin
  Cursors := Cursors + 1;
  LastCursorRows := AResult.RowsDelivered;
  LastCursorConsumed := AResult.FullyConsumed;
  if AQueryState = nil then
    GFailed := GFailed + 1;
end;

procedure TExternalPoolObserver.PoolStateChanged(
  const AState: TSqlPoolState);
begin
  PoolStates := PoolStates + 1;
end;

function O3Target: TSqlObservationTarget;
begin
  Result.SystemName := 'postgresql';
  Result.Namespace := 'o3probe';
  Result.ServerAddress := '127.0.0.1';
  Result.ServerPort := 5432;
end;

function O3Opts(AMax: Int): TSqlPoolOptions;
begin
  Result := SqlDefaultPoolOptions();
  Result.MaxSessions := AMax;
end;

function NoParams: TSqlParamArray;
begin
  SetLength(Result, 0);
end;

function ConsumeAll(ARows: TSqlRowSet): Int64;
var
  Row: TSqlRow;
  V: Int64;
  Total: Int64;
begin
  Total := 0;
  for Row in ARows do
  begin
    if Row.ReadInt64(0, V) then
      Total := Total + V;
    Row.Free();
  end;
  Result := Total;
end;

var
  Fake: TO3FakeConnector;
  Obs: TExternalPoolObserver;
  Target: TSqlObservationTarget;
  Pool: TSqlObservedPool;
  Conn: TSqlConnection;
  Tx: TSqlTransaction;
  TxOpts: TSqlTxOptions;
  Args: TSqlParamArray;
  R: TSqlCommandResult;
  Rows: TSqlRowSet;
  Stmt: TSqlStatement;
  Batch: TBatchStatement;
  Results: TSqlCommandResults;
  Sets: TSqlCommandSet;

begin
  GFailed := 0;
  Fake := TO3FakeConnector.Create();
  try
    if SqlObservabilityContractRevision() <> 1 then
      Fail('contract-revision');
    WriteLn('P3 observed contract revision=1');
    Target := O3Target();
    Obs := TExternalPoolObserver.Create();
    try
      Args := NoParams();
      Pool := SqlCreateObservedPool(Fake, O3Opts(1), Obs, Target,
        'o3probe');
      try
        Conn := Pool.Acquire(SqlNoDeadline());
        try
          R := Conn.Exec('update t set a = 1', Args,
            SqlNoDeadline());
          if (not R.HasRowsAffected) or (R.RowsAffected <>
            Int64(1)) then
            Fail('checkout exec rows');
          TxOpts.Isolation := siDriverDefault;
          TxOpts.ReadOnly := False;
          Tx := Conn.BeginTransaction(TxOpts, SqlNoDeadline());
          try
            R := Tx.Exec('update t set a = 2', Args,
              SqlNoDeadline());
            if not R.HasRowsAffected then
              Fail('tx exec rows');
            Tx.Commit(SqlNoDeadline());
          finally
            Tx.Free();
          end;
          Rows := Conn.Query('select id from t', Args,
            SqlNoDeadline());
          try
            if ConsumeAll(Rows) <> Int64(3) then
              Fail('checkout query rows');
          finally
            Rows.Free();
          end;
        finally
          Conn.Free();
        end;
        WriteLn('P3 observed explicit checkout ok');
        R := Pool.Exec('update t set a = 3', Args,
          SqlNoDeadline());
        if (not R.HasRowsAffected) or (R.RowsAffected <>
          Int64(1)) then
          Fail('pool exec rows');
        Rows := Pool.Query('select id from t', Args,
          SqlNoDeadline());
        try
          if ConsumeAll(Rows) <> Int64(3) then
            Fail('pool query rows');
        finally
          Rows.Free();
        end;
        Stmt := Pool.Prepare('update t set a = :a');
        try
          Stmt.Bind('a', Int64(9));
          R := Stmt.Exec(SqlNoDeadline());
          if not R.HasRowsAffected then
            Fail('prepared exec rows');
        finally
          Stmt.Free();
        end;
        Batch := Pool.PrepareBatch('update t set a = :a');
        try
          Batch.Bind('a', Int64(1));
          Batch.AddBatch();
          Batch.Bind('a', Int64(2));
          Batch.AddBatch();
          Results := Batch.Exec(SqlNoDeadline());
          try
            if Results.Count <> 2 then
              Fail('batch count');
          finally
            Results.Free();
          end;
        finally
          Batch.Free();
        end;
        Sets := AsCommands(Pool).CreateCommandSet();
        Sets.Free();
        WriteLn('P3 observed pool convenience ok');
        if Obs.Starts = 0 then
          Fail('no starts');
        if Obs.Finishes = 0 then
          Fail('no finishes');
        if Obs.Cursors <> 2 then
          Fail('cursor count');
        if Obs.LastCursorRows <> Int64(2) then
          Fail('cursor rows');
        if not Obs.LastCursorConsumed then
          Fail('cursor consumed');
        if Obs.PoolStates = 0 then
          Fail('no pool states');
        if Pool.ActiveSessions() <> 1 then
          Fail('active sessions');
        if Pool.IdleSessions() <> 1 then
          Fail('idle sessions');
        if Pool.WaitingWaiters() <> 0 then
          Fail('waiters');
        WriteLn('P3 observed events starts=' +
          IntToStr(Obs.Starts) + ' finishes=' +
          IntToStr(Obs.Finishes) + ' cursors=' +
          IntToStr(Obs.Cursors) + ' poolstates=' +
          IntToStr(Obs.PoolStates));
        Pool.Close();
        if not Pool.WaitDrained(SqlNoDeadline()) then
          Fail('pool drain');
        WriteLn('P3 observed drain ok');
      finally
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
  WriteLn('P3 observed done failed=' + IntToStr(GFailed));
  if GFailed <> 0 then
    Halt(1);
end.
