{ Observability adapter consumer: external proof over installed units.

  A clean application built only against the installed blaise-sql
  package. It drives the structured-log example adapter and the
  OpenTelemetry mapping in this consumer through the installed dispatch
  helper (TSqlObservedScope plus the isolated emitters), the same
  emission path the suites cover in-tree. No fake driver is needed:
  the adapters consume observation payloads, and the scope path is
  real end to end. Prints deterministic adapter result lines and exits non-zero on failure. }

program Adapters;

uses
  O5Otel, O5Slog, Sql.Observability, Sql.Types, SysUtils;

var
  GFailed: Int;

procedure Fail(const AName: string);
begin
  WriteLn('O5 adapters FAIL ' + AName);
  GFailed := GFailed + 1;
end;

function O5Target: TSqlObservationTarget;
begin
  Result.SystemName := 'postgresql';
  Result.Namespace := 'o5probe';
  Result.ServerAddress := '127.0.0.1';
  Result.ServerPort := 5432;
end;

function O5Start(AOperation: TSqlObservedOperation;
  const APoolName, AOperationName: string;
  ABatchSize: Int): TSqlObservationStart;
begin
  Result := SqlObservationStart(AOperation, O5Target(),
    APoolName, AOperationName, ABatchSize);
end;

function TimeoutResult(AElapsedNs: Int64): TSqlObservationResult;
var
  E: ESqlTimeoutError;
begin
  E := ESqlTimeoutError.Create('timed out', 'fake', 'acquire', '',
    0, sdUsable);
  try
    Result := SqlErrorResult(E, AElapsedNs, True);
  finally
    E.Free();
  end;
end;

procedure CheckSlog;
var
  Obs: TSqlO5SlogObserver;
  Scope: TSqlObservedScope;
  Start: TSqlObservationStart;
  Entry: TSqlO5LogEntry;
  CRes: TSqlCursorResult;
  PState: TSqlPoolState;
begin
  Obs := TSqlO5SlogObserver.Create();
  try
    Start := O5Start(sooExec, 'main', 'lookup', 0);
    Scope := TSqlObservedScope.Create(Obs, Start);
    try
      Scope.Finish(SqlOkResult(3, 7));
    finally
      Scope.Free();
    end;
    if Obs.EntryCount() <> 1 then
      Fail('slog success count');
    Entry := Obs.LastEntry();
    WriteLn('O5 slog success [' + Entry.Text + ']');
    if Entry.Text <>
      'sql exec pool=main op=lookup outcome=succeeded ' +
      'elapsed_ns=7 rows=3 error= sqlstate= id=op-1' then
      Fail('slog success text');
    Start := O5Start(sooBatch, 'main', 'bulk-insert', 25);
    Scope := TSqlObservedScope.Create(Obs, Start);
    try
      Scope.Finish(SqlOkResult(-1, 1000000000));
    finally
      Scope.Free();
    end;
    Entry := Obs.LastEntry();
    WriteLn('O5 slog batch [' + Entry.Text + ']');
    if Entry.Level <> ollInfo then
      Fail('slog batch level');
    Start := O5Start(sooPoolAcquire, 'main', '', 0);
    Scope := TSqlObservedScope.Create(Obs, Start);
    try
      Scope.Finish(TimeoutResult(900000000));
    finally
      Scope.Free();
    end;
    Entry := Obs.LastEntry();
    if Entry.Level <> ollWarn then
      Fail('slog timeout level');
    WriteLn('O5 slog timeout level=warn');
    Start := O5Start(sooQuery, 'main', 'stream-rows', 0);
    CRes.Completion := SqlOkResult(0, 1);
    CRes.RowsDelivered := Int64(0);
    CRes.FullyConsumed := True;
    SqlEmitCursor(Obs, Start, CRes, nil);
    Entry := Obs.LastEntry();
    if Entry.Level <> ollInfo then
      Fail('slog cursor ok level');
    CRes.Completion := TimeoutResult(9);
    CRes.RowsDelivered := Int64(3);
    CRes.FullyConsumed := False;
    SqlEmitCursor(Obs, Start, CRes, nil);
    Entry := Obs.LastEntry();
    if Entry.Level <> ollWarn then
      Fail('slog cursor timeout level');
    WriteLn('O5 slog cursor [' + Entry.Text + ']');
    PState.Target := O5Target();
    PState.PoolName := 'main';
    PState.PoolId := Int64(7);
    PState.Revision := Int64(4);
    PState.MaxSessions := 2;
    PState.IdleSessions := 1;
    PState.UsedSessions := 1;
    PState.PendingRequests := 0;
    PState.Drained := False;
    SqlEmitPoolState(Obs, PState);
    Entry := Obs.LastEntry();
    if Entry.Level <> ollDebug then
      Fail('slog pool level');
    WriteLn('O5 slog entries=' + IntToStr(Obs.EntryCount()));
  finally
    Obs.Free();
  end;
end;

procedure CheckOtel;
var
  Obs: TSqlO5OtelObserver;
  Scope: TSqlObservedScope;
  Start: TSqlObservationStart;
  State: TSqlObserverState;
  Span: TOtelSpan;
  Samples: TOtelMetricSamples;
  CRes: TSqlCursorResult;
  Link: TOtelCursorLink;
begin
  Obs := TSqlO5OtelObserver.Create();
  try
    Start := O5Start(sooBatch, 'main', 'bulk-insert', 25);
    Scope := TSqlObservedScope.Create(Obs, Start);
    try
      Scope.Finish(SqlOkResult(-1, 1000000000));
    finally
      Scope.Free();
    end;
    if Obs.SpanCount() <> 1 then
      Fail('otel batch spans');
    Span := Obs.LastSpan();
    Samples := Obs.SamplesNamed(OtelDurationMetric());
    if Length(Samples) <> 1 then
      Fail('otel batch samples');
    if Span.DurationS <> Samples[0].Value then
      Fail('otel span histogram alignment');
    if Span.DurationS <> 1.0 then
      Fail('otel batch seconds');
    WriteLn('O5 otel batch spans=1 samples=1 seconds=1.0');
    Start := O5Start(sooPoolAcquire, 'main', '', 0);
    State := Obs.OperationStarted(Start);
    Obs.OperationFinished(Start, SqlOkResult(-1, 500000000),
      State);
    if Length(Obs.SamplesNamed(OtelPoolWaitMetric())) <> 1 then
      Fail('otel wait sample');
    WriteLn('O5 otel wait metric=1');
    Start := O5Start(sooPoolLease, 'main', '', 0);
    State := Obs.OperationStarted(Start);
    Obs.OperationFinished(Start, SqlOkResult(-1, 250000000),
      State);
    if Length(Obs.SamplesNamed(OtelPoolUseMetric())) <> 1 then
      Fail('otel use sample');
    Start := O5Start(sooPoolAcquire, 'main', '', 0);
    State := Obs.OperationStarted(Start);
    Obs.OperationFinished(Start, TimeoutResult(900000000),
      State);
    if Length(Obs.SamplesNamed(OtelPoolTimeoutMetric())) <> 1
    then
      Fail('otel timeout counter');
    WriteLn('O5 otel timeout counter=1');
    Start := O5Start(sooQuery, 'main', 'stream-rows', 0);
    State := Obs.OperationStarted(Start);
    Obs.OperationFinished(Start, SqlOkResult(-1, 6), State);
    Span := Obs.LastSpan();
    CRes.Completion := SqlOkResult(0, 1);
    CRes.RowsDelivered := Int64(0);
    CRes.FullyConsumed := True;
    Obs.CursorFinished(Start, CRes, State);
    if Obs.CursorCount() <> 1 then
      Fail('otel cursor links');
    Link := Obs.LastCursor();
    if (Link.TraceId <> Span.TraceId) or
      (Link.SpanId <> Span.SpanId) then
      Fail('otel cursor correlation');
    WriteLn('O5 otel cursor correlated=true');
    WriteLn('O5 otel spans=' + IntToStr(Obs.SpanCount()) +
      ' metrics=' + IntToStr(Obs.MetricCount()));
  finally
    Obs.Free();
  end;
end;

begin
  GFailed := 0;
  if SqlObservabilityContractRevision() <> 1 then
    Fail('contract-revision');
  WriteLn('O5 adapters contract revision=1');
  CheckSlog();
  CheckOtel();
  WriteLn('O5 adapters done failed=' + IntToStr(GFailed));
  if GFailed <> 0 then
    Halt(1);
end.
