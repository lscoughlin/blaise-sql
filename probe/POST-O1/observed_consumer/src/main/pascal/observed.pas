{ POST-O1 external derived-observer proof.

  A clean application built only against the installed blaise-sql
  package. It derives an external observer from the installed
  TSqlObserver (proving the contract subclasses cleanly through the
  cached interface), drives the isolated dispatch helper through that
  subclass, and exercises both observed factories end to end over a
  minimal in-probe fake driver. }

program Observed;

uses
  O1Fake, Sql.Client, Sql.Driver, Sql.Observability, Sql.Pool,
  Sql.Types, SysUtils;

var
  GFailed: Int;

procedure Fail(const AName: string);
begin
  WriteLn('P1 observed FAIL ' + AName);
  GFailed := GFailed + 1;
end;

{ Base-typed routing for overload-group members, the same AsCommands
  idiom the library suites use on the pinned compiler. }
function AsCommands(const DB: TSqlCommands): TSqlCommands;
begin
  Result := DB;
end;

type
  { External subclass of the installed observer contract. Returns a
    live state and counts both callbacks. }
  TExternalObserver = class(TSqlObserver)
  public
    Starts: Int;
    Finishes: Int;
    function OperationStarted(const AStart: TSqlObservationStart):
      TSqlObserverState; override;
    procedure OperationFinished(const AStart: TSqlObservationStart;
      const AResult: TSqlObservationResult;
      AState: TSqlObserverState); override;
  end;

function TExternalObserver.OperationStarted(
  const AStart: TSqlObservationStart): TSqlObserverState;
begin
  Starts := Starts + 1;
  Result := TSqlObserverState.Create();
end;

procedure TExternalObserver.OperationFinished(
  const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult;
  AState: TSqlObserverState);
begin
  Finishes := Finishes + 1;
  if AState = nil then
    GFailed := GFailed + 1;
end;

function O1Target: TSqlObservationTarget;
begin
  Result.SystemName := 'postgresql';
  Result.Namespace := 'o1probe';
  Result.ServerAddress := '127.0.0.1';
  Result.ServerPort := 5432;
end;

var
  Fake: TO1FakeConnector;
  Obs: TExternalObserver;
  Target: TSqlObservationTarget;
  Conn: TSqlConnection;
  Pool: TSqlObservedPool;
  C: TSqlConnection;
  Sets: TSqlCommandSet;
  Args: TSqlParamArray;
  R: TSqlCommandResult;
  Rows: TSqlRowSet;
  Row: TSqlRow;
  N: Int;
  Scope: TSqlObservedScope;
  Start: TSqlObservationStart;
  Opts: TSqlPoolOptions;

begin
  GFailed := 0;
  Fake := TO1FakeConnector.Create();
  try
    if SqlObservabilityContractRevision() <> 1 then
      Fail('contract-revision');
    WriteLn('P1 observed contract revision=1');
    Target := O1Target();
    Obs := TExternalObserver.Create();
    try
      Start := SqlObservationStart(sooExec, Target, 'o1probe',
        'exec', 0);
      Scope := TSqlObservedScope.Create(Obs, Start);
      try
        Scope.Finish(SqlOkResult(0, 1));
      finally
        Scope.Free();
      end;
      if Obs.Starts <> 1 then
        Fail('external-starts');
      if Obs.Finishes <> 1 then
        Fail('external-finishes');
      WriteLn('P1 observed external dispatch starts=1 finishes=1');
      SetLength(Args, 0);
      Conn := SqlConnectObserved(Fake, SqlNoDeadline(), Obs,
        Target);
      try
        R := Conn.Exec('SELECT 1', Args, SqlNoDeadline());
        if R.HasRowsAffected then
          Fail('direct affected-known');
        Rows := Conn.Query('SELECT 1', Args, SqlNoDeadline());
        try
          N := 0;
          for Row in Rows do
          begin
            N := N + 1;
            Row.Free();
          end;
          if N <> 0 then
            Fail('direct row-count');
        finally
          Rows.Free();
        end;
        WriteLn('P1 observed direct exec+query ok');
      finally
        Conn.Free();
      end;
      Opts := SqlDefaultPoolOptions();
      Pool := SqlCreateObservedPool(Fake, Opts, Obs, Target,
        'o1probe');
      try
        C := Pool.Acquire(SqlNoDeadline());
        try
          R := C.Exec('SELECT 1', Args, SqlNoDeadline());
          if R.HasRowsAffected then
            Fail('checkout affected-known');
        finally
          C.Free();
        end;
        Sets := AsCommands(Pool).CreateCommandSet();
        Sets.Free();
        WriteLn('P1 observed pool active=' +
          IntToStr(Pool.ActiveSessions()) + ' idle=' +
          IntToStr(Pool.IdleSessions()) + ' waiters=' +
          IntToStr(Pool.WaitingWaiters()));
        Pool.Close();
        if not Pool.WaitDrained(SqlNoDeadline()) then
          Fail('pool drain');
        WriteLn('P1 observed pool exec+drain ok');
      finally
        Pool.Free();
      end;
    finally
      Obs.Free();
    end;
  finally
    Fake.Free();
  end;
  WriteLn('P1 observed done failed=' + IntToStr(GFailed));
  if GFailed <> 0 then
    Halt(1);
end.
