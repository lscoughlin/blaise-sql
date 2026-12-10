{ blaise-sql — observability adapter tests.

  Covers the Slog example and the OpenTelemetry mapping against the observation
  contract only: one duration sample per logical batch, span and histogram
  timing alignment, pool wait/use/timeout mapping, caller-context capture,
  cursor failure correlation, and payload and label limits. The suite also
  drives both adapters through the real observation dispatch helper
  (TSqlObservedScope and the isolated emitters) so the mapping is proven on the
  emission path observed connection, pool and command-set paths uses.

  The suite self-registers during initialization; this unit
  self-registers and is pulled in once the test suite lists it in
  Test.Registry. }

unit Sql.O5.Tests;

interface

uses
  blaise.testing, Sql.O5.Otel, Sql.O5.Slog, Sql.Observability,
  Sql.Types;

type
  TO5ObservabilityTests = class(TTestCase)
  published
    procedure TestContractRevision;
    procedure TestBatchSingleDurationSample;
    procedure TestSpanHistogramTimingAlignment;
    procedure TestPoolWaitUseTimeoutMapping;
    procedure TestCallerContextCapture;
    procedure TestCursorFailureCorrelation;
    procedure TestPayloadAndLabelLimits;
    procedure TestSlogLevelsAndText;
    procedure TestSlogStatePairing;
    procedure TestSinkAllocationDiscipline;
    procedure TestObservedScopeDrivesAdapters;
  end;

implementation

function O5Target: TSqlObservationTarget;
begin
  Result.SystemName := 'postgresql';
  Result.Namespace := 'o5';
  Result.ServerAddress := '127.0.0.1';
  Result.ServerPort := 5432;
end;

function O5Start(AOperation: TSqlObservedOperation;
  const APoolName, AOperationName: string;
  ABatchSize: Int): TSqlObservationStart;
begin
  Result.Operation := AOperation;
  Result.Target := O5Target();
  Result.PoolName := APoolName;
  Result.StartedNs := Int64(1000000000);
  Result.OperationName := AOperationName;
  Result.BatchSize := ABatchSize;
end;

function O5Failed(AElapsedNs: Int64): TSqlObservationResult;
var
  E: ESqlError;
begin
  E := ESqlError.Create('bad row', 'fake', 'exec', '23505', 0,
    sdRetire);
  try
    Result := SqlErrorResult(E, AElapsedNs, False);
  finally
    E.Free();
  end;
end;

function O5Timeout(AElapsedNs: Int64): TSqlObservationResult;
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

function O5PoolState(ARevision: Int64): TSqlPoolState;
begin
  Result.Target := O5Target();
  Result.PoolName := 'main';
  Result.PoolId := Int64(7);
  Result.Revision := ARevision;
  Result.MaxSessions := 2;
  Result.IdleSessions := 1;
  Result.UsedSessions := 1;
  Result.PendingRequests := 0;
  Result.Drained := False;
end;

function Repeat16(ATimes: Int): string;
var
  I: Int;
begin
  Result := '';
  for I := 1 to ATimes do
    Result := Result + '0123456789ABCDEF';
end;

{ Finish one logical execution through an observer: start captures
  the caller context, finish uses it explicitly. States stay owned by
  the test, mirroring the O1 suites. }
procedure OtelFinish(AObs: TSqlO5OtelObserver;
  const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult);
var
  State: TSqlObserverState;
begin
  State := AObs.OperationStarted(AStart);
  AObs.OperationFinished(AStart, AResult, State);
end;

procedure SlogFinish(AObs: TSqlO5SlogObserver;
  const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult);
var
  State: TSqlObserverState;
begin
  State := AObs.OperationStarted(AStart);
  AObs.OperationFinished(AStart, AResult, State);
end;

{ TO5ObservabilityTests }

procedure TO5ObservabilityTests.TestContractRevision;
begin
  AssertEquals('POST-O5 builds against contract revision 1', 1,
    SqlObservabilityContractRevision());
end;

procedure TO5ObservabilityTests.TestBatchSingleDurationSample;
var
  Obs: TSqlO5OtelObserver;
  Start: TSqlObservationStart;
  Span: TOtelSpan;
  Samples: TOtelMetricSamples;
begin
  Obs := TSqlO5OtelObserver.Create();
  try
    Start := O5Start(sooBatch, 'main', 'bulk-insert', 25);
    OtelFinish(Obs, Start, SqlOkResult(-1, 1000000000));
    AssertEquals('batch finish appends one span', 1,
      Obs.SpanCount());
    Span := Obs.LastSpan();
    AssertEquals('batch size rides the span', 25, Span.BatchSize);
    AssertEquals('batch span duration ns', Int64(1000000000),
      Span.DurationNs);
    AssertEquals('batch span duration s', 1.0, Span.DurationS,
      0.0);
    Samples := Obs.SamplesNamed(OtelDurationMetric());
    AssertEquals('one duration sample per logical batch', 1,
      Length(Samples));
    AssertEquals('histogram aligns with the span', Span.DurationS,
      Samples[0].Value, 0.0);
    AssertEquals('histogram unit is seconds', 's',
      Samples[0].UnitName);
  finally
    Obs.Free();
  end;
end;

procedure TO5ObservabilityTests.TestSpanHistogramTimingAlignment;
var
  I: Int;
  Elapsed: Int64;
  Expected: Float;
  Obs: TSqlO5OtelObserver;
  Start: TSqlObservationStart;
  Span: TOtelSpan;
  Samples: TOtelMetricSamples;
begin
  Obs := TSqlO5OtelObserver.Create();
  try
    for I := 0 to 3 do
    begin
      if I = 0 then
      begin
        Elapsed := Int64(1000000000);
        Expected := 1.0;
      end
      else if I = 1 then
      begin
        Elapsed := Int64(500000000);
        Expected := 0.5;
      end
      else if I = 2 then
      begin
        Elapsed := Int64(250000000);
        Expected := 0.25;
      end
      else
      begin
        Elapsed := Int64(0);
        Expected := 0.0;
      end;
      AssertEquals('ns to seconds conversion', Expected,
        OtelSeconds(Elapsed), 0.0);
      Start := O5Start(sooExec, 'main', 'lookup', 0);
      OtelFinish(Obs, Start, SqlOkResult(1, Elapsed));
      Span := Obs.LastSpan();
      AssertEquals('span duration matches conversion', Expected,
        Span.DurationS, 0.0);
      Samples := Obs.SamplesNamed(OtelDurationMetric());
      AssertEquals('histogram sample matches the span', Expected,
        Samples[High(Samples)].Value, 0.0);
    end;
    AssertEquals('every finish carries its duration sample', 4,
      Length(Obs.SamplesNamed(OtelDurationMetric())));
  finally
    Obs.Free();
  end;
end;

procedure TO5ObservabilityTests.TestPoolWaitUseTimeoutMapping;
var
  Obs: TSqlO5OtelObserver;
  Start: TSqlObservationStart;
  WaitSamples: TOtelMetricSamples;
  UseSamples: TOtelMetricSamples;
  TimeoutSamples: TOtelMetricSamples;
begin
  Obs := TSqlO5OtelObserver.Create();
  try
    Start := O5Start(sooPoolAcquire, 'main', '', 0);
    OtelFinish(Obs, Start, SqlOkResult(-1, 500000000));
    WaitSamples := Obs.SamplesNamed(OtelPoolWaitMetric());
    AssertEquals('successful acquire records wait time', 1,
      Length(WaitSamples));
    AssertEquals('wait time is the acquisition time', 0.5,
      WaitSamples[0].Value, 0.0);
    AssertEquals('no timeout on success', 0,
      Length(Obs.SamplesNamed(OtelPoolTimeoutMetric())));
    Start := O5Start(sooPoolLease, 'main', '', 0);
    OtelFinish(Obs, Start, SqlOkResult(-1, 250000000));
    UseSamples := Obs.SamplesNamed(OtelPoolUseMetric());
    AssertEquals('checkout lifetime records use time', 1,
      Length(UseSamples));
    AssertEquals('use time is the checkout lifetime', 0.25,
      UseSamples[0].Value, 0.0);
    Start := O5Start(sooPoolAcquire, 'main', '', 0);
    OtelFinish(Obs, Start, O5Timeout(900000000));
    TimeoutSamples := Obs.SamplesNamed(OtelPoolTimeoutMetric());
    AssertEquals('capacity wait timeout bumps the counter', 1,
      Length(TimeoutSamples));
    AssertEquals('timeout counter increments by one', 1.0,
      TimeoutSamples[0].Value, 0.0);
    AssertEquals('timed-out acquire records no wait time', 1,
      Length(Obs.SamplesNamed(OtelPoolWaitMetric())));
    Start := O5Start(sooPoolAcquire, 'main', '', 0);
    OtelFinish(Obs, Start, O5Failed(3));
    AssertEquals('failed acquire records no wait time', 1,
      Length(Obs.SamplesNamed(OtelPoolWaitMetric())));
    AssertEquals('failed acquire is not a capacity timeout', 1,
      Length(Obs.SamplesNamed(OtelPoolTimeoutMetric())));
  finally
    Obs.Free();
  end;
end;

procedure TO5ObservabilityTests.TestCallerContextCapture;
var
  Obs: TSqlO5OtelObserver;
  First, Second: TSqlObservationStart;
  FirstState, SecondState: TSqlObserverState;
  Span: TOtelSpan;
begin
  Obs := TSqlO5OtelObserver.Create();
  try
    First := O5Start(sooExec, 'main', 'first', 0);
    Second := O5Start(sooExec, 'main', 'second', 0);
    FirstState := Obs.OperationStarted(First);
    SecondState := Obs.OperationStarted(Second);
    AssertTrue('start captures tracing context',
      (FirstState <> nil) and (FirstState is TSqlO5SpanState));
    AssertTrue('concurrent starts capture distinct spans',
      TSqlO5SpanState(FirstState).SpanId <>
      TSqlO5SpanState(SecondState).SpanId);
    Obs.OperationFinished(Second, SqlOkResult(1, 4),
      SecondState);
    Span := Obs.LastSpan();
    AssertEquals('finish uses the start context trace',
      TSqlO5SpanState(SecondState).TraceId, Span.TraceId);
    AssertEquals('finish uses the start context span',
      TSqlO5SpanState(SecondState).SpanId, Span.SpanId);
    AssertEquals('span name is the caller operation name',
      'second', Span.Name);
    Obs.OperationFinished(First, SqlOkResult(1, 5), FirstState);
    Span := Obs.LastSpan();
    AssertEquals('earlier start keeps its own context',
      TSqlO5SpanState(FirstState).SpanId, Span.SpanId);
  finally
    Obs.Free();
  end;
end;

procedure TO5ObservabilityTests.TestCursorFailureCorrelation;
var
  Obs: TSqlO5OtelObserver;
  Query: TSqlObservationStart;
  QueryState: TSqlObserverState;
  CRes: TSqlCursorResult;
  Link: TOtelCursorLink;
  Span: TOtelSpan;
begin
  Obs := TSqlO5OtelObserver.Create();
  try
    Query := O5Start(sooQuery, 'main', 'stream-rows', 0);
    QueryState := Obs.OperationStarted(Query);
    Obs.OperationFinished(Query, SqlOkResult(-1, 6), QueryState);
    Span := Obs.LastSpan();
    CRes.Completion := O5Failed(9);
    CRes.RowsDelivered := Int64(3);
    CRes.FullyConsumed := False;
    Obs.CursorFinished(Query, CRes, QueryState);
    AssertEquals('one terminal cursor link', 1,
      Obs.CursorCount());
    Link := Obs.LastCursor();
    AssertEquals('cursor links the query trace', Span.TraceId,
      Link.TraceId);
    AssertEquals('cursor links the query span', Span.SpanId,
      Link.SpanId);
    AssertEquals('cursor carries the failure type', 'ESqlError',
      Link.ErrorType);
    AssertEquals('cursor carries the sqlstate', '23505',
      Link.SqlState);
    AssertEquals('cursor rows delivered', Int64(3),
      Link.RowsDelivered);
    AssertTrue('cursor not fully consumed',
      not Link.FullyConsumed);
    AssertEquals('cursor status is error', 'Error',
      Link.Status);
    CRes.Completion := SqlOkResult(0, 1);
    CRes.RowsDelivered := Int64(0);
    CRes.FullyConsumed := True;
    Obs.CursorFinished(Query, CRes, nil);
    AssertEquals('nil query state still records', 2,
      Obs.CursorCount());
    AssertEquals('nil query state stays uncorrelated', '',
      Obs.LastCursor().TraceId);
  finally
    Obs.Free();
  end;
end;

procedure TO5ObservabilityTests.TestPayloadAndLabelLimits;
var
  Obs: TSqlO5OtelObserver;
  Start: TSqlObservationStart;
  Res: TSqlObservationResult;
  Long: string;
  Bounded: string;
  Span: TOtelSpan;
  Samples: TOtelMetricSamples;
  Snap: TOtelPoolSnapshot;
begin
  Long := Repeat16(13);
  Bounded := Copy(Long, 0, 64);
  AssertTrue('probe value exceeds the bound', Length(Long) > 64);
  AssertEquals('probe bound is four blocks', 64, Length(Bounded));
  Obs := TSqlO5OtelObserver.Create();
  try
    Start := O5Start(sooExec, Long, Long, 0);
    Start.Target.SystemName := Long;
    Res.Outcome := sooFailed;
    Res.ElapsedNs := Int64(11);
    Res.ErrorType := Long;
    Res.SqlState := '23!05';
    Res.OutcomeUnknown := False;
    Res.RowsAffected := -1;
    Res.PoolWaitTimedOut := False;
    OtelFinish(Obs, Start, Res);
    Span := Obs.LastSpan();
    AssertEquals('pool name bounded', Bounded, Span.PoolName);
    AssertEquals('operation name bounded', Bounded,
      Span.OperationName);
    AssertEquals('system bounded', Bounded, Span.System);
    AssertEquals('error type bounded', Bounded, Span.ErrorType);
    AssertEquals('invalid sqlstate dropped', '', Span.SqlState);
    AssertEquals('operation label stays enumerated', 'exec',
      Span.Operation);
    Samples := Obs.SamplesNamed(OtelDurationMetric());
    AssertEquals('hostile finish still samples once', 1,
      Length(Samples));
    AssertEquals('labels bounded and free of pool ids',
      'db.system=' + Bounded +
      ',db.operation.name=exec,outcome=failure,error.type=' +
      Bounded,
      Samples[0].Attrs);
    SqlEmitPoolState(Obs, O5PoolState(9));
    SqlEmitPoolState(Obs, O5PoolState(10));
    AssertEquals('snapshots keep revision order', 2,
      Obs.PoolSnapshotCount());
    Snap := Obs.LastPoolSnapshot();
    AssertEquals('latest revision wins', Int64(10),
      Snap.Revision);
    AssertEquals('snapshot pool name', 'main', Snap.PoolName);
  finally
    Obs.Free();
  end;
end;

procedure TO5ObservabilityTests.TestSlogLevelsAndText;
var
  Obs: TSqlO5SlogObserver;
  Start: TSqlObservationStart;
  Entry: TSqlO5LogEntry;
  CRes: TSqlCursorResult;
begin
  Obs := TSqlO5SlogObserver.Create();
  try
    AssertEquals('success maps to info', Ord(ollInfo),
      Ord(O5SlogLevelFor(sooSucceeded, False)));
    AssertEquals('failure maps to error', Ord(ollError),
      Ord(O5SlogLevelFor(sooFailed, False)));
    AssertEquals('timeout maps to warn', Ord(ollWarn),
      Ord(O5SlogLevelFor(sooTimedOut, False)));
    AssertEquals('cancel maps to warn', Ord(ollWarn),
      Ord(O5SlogLevelFor(sooCancelled, False)));
    AssertEquals('unknown maps to warn', Ord(ollWarn),
      Ord(O5SlogLevelFor(sooSucceeded, True)));
    Start := O5Start(sooExec, 'main', 'lookup', 0);
    SlogFinish(Obs, Start, SqlOkResult(3, 7));
    AssertEquals('success entry recorded', 1,
      Obs.EntryCount());
    Entry := Obs.LastEntry();
    AssertEquals('entry scope', 'sql.observability',
      Entry.Scope);
    AssertTrue('entry level is info', Entry.Level = ollInfo);
    AssertEquals('entry text shape',
      'sql exec pool=main op=lookup outcome=succeeded ' +
      'elapsed_ns=7 rows=3 error= sqlstate= id=op-1',
      Entry.Text);
    AssertEquals('entry correlation', 'op-1',
      Entry.CorrelationId);
    SlogFinish(Obs, Start, O5Failed(9));
    Entry := Obs.LastEntry();
    AssertTrue('failure entry level is error',
      Entry.Level = ollError);
    AssertEquals('failure text carries type and state',
      'sql exec pool=main op=lookup outcome=failed ' +
      'elapsed_ns=9 rows=-1 error=ESqlError sqlstate=23505 ' +
      'id=op-2',
      Entry.Text);
    CRes.Completion := O5Failed(9);
    CRes.RowsDelivered := Int64(2);
    CRes.FullyConsumed := False;
    Obs.CursorFinished(Start, CRes, nil);
    Entry := Obs.LastEntry();
    AssertTrue('cursor failure level is error',
      Entry.Level = ollError);
    AssertEquals('cursor text shape',
      'sql cursor op=lookup outcome=failed rows=2 ' +
      'error=ESqlError sqlstate=23505 id= consumed=false',
      Entry.Text);
    SqlEmitPoolState(Obs, O5PoolState(4));
    Entry := Obs.LastEntry();
    AssertTrue('pool snapshot level is debug',
      Entry.Level = ollDebug);
    AssertEquals('pool text shape',
      'sql pool pool=main revision=4 max=2 idle=1 used=1 ' +
      'pending=0 drained=false',
      Entry.Text);
  finally
    Obs.Free();
  end;
end;

procedure TO5ObservabilityTests.TestSlogStatePairing;
var
  Obs: TSqlO5SlogObserver;
  Start: TSqlObservationStart;
  State: TSqlObserverState;
  Entry: TSqlO5LogEntry;
begin
  Obs := TSqlO5SlogObserver.Create();
  try
    Start := O5Start(sooQuery, 'main', 'stream', 0);
    State := Obs.OperationStarted(Start);
    AssertTrue('slog start captures context',
      (State <> nil) and (State is TSqlO5SlogState));
    Obs.OperationFinished(Start, SqlOkResult(-1, 5), State);
    Entry := Obs.LastEntry();
    AssertEquals('finish uses the captured context',
      TSqlO5SlogState(State).CorrelationId,
      Entry.CorrelationId);
  finally
    Obs.Free();
  end;
end;

procedure TO5ObservabilityTests.TestSinkAllocationDiscipline;
var
  Otel: TSqlO5OtelObserver;
  Slog: TSqlO5SlogObserver;
  Start: TSqlObservationStart;
  I: Int;
begin
  Otel := TSqlO5OtelObserver.Create();
  Slog := TSqlO5SlogObserver.Create();
  try
    Start := O5Start(sooExec, 'main', 'lookup', 0);
    for I := 1 to 5 do
    begin
      OtelFinish(Otel, Start, SqlOkResult(1, I));
      SlogFinish(Slog, Start, SqlOkResult(1, I));
    end;
    AssertEquals('five finishes append five spans', 5,
      Otel.SpanCount());
    AssertEquals('five finishes append five samples', 5,
      Otel.MetricCount());
    AssertEquals('five finishes append five entries', 5,
      Slog.EntryCount());
    Otel.Clear();
    Slog.Clear();
    AssertEquals('otel spans cleared', 0, Otel.SpanCount());
    AssertEquals('otel metrics cleared', 0, Otel.MetricCount());
    AssertEquals('slog entries cleared', 0, Slog.EntryCount());
  finally
    Otel.Free();
    Slog.Free();
  end;
end;

procedure TO5ObservabilityTests.TestObservedScopeDrivesAdapters;
var
  Otel: TSqlO5OtelObserver;
  Slog: TSqlO5SlogObserver;
  Scope: TSqlObservedScope;
  SpanState: TSqlO5SpanState;
  Span: TOtelSpan;
  Entry: TSqlO5LogEntry;
begin
  Otel := TSqlO5OtelObserver.Create();
  Slog := TSqlO5SlogObserver.Create();
  try
    Scope := TSqlObservedScope.Create(Otel,
      O5Start(sooExec, 'main', 'scoped', 0));
    SpanState := nil;
    if (Scope.ObserverState() <> nil) and
      (Scope.ObserverState() is TSqlO5SpanState) then
      SpanState := TSqlO5SpanState(Scope.ObserverState());
    AssertTrue('scope state carries tracing context',
      SpanState <> nil);
    try
      Scope.Finish(SqlOkResult(2, 1000000000));
    finally
      Scope.Free();
    end;
    AssertEquals('scope finish appends one span', 1,
      Otel.SpanCount());
    Span := Otel.LastSpan();
    AssertEquals('scope span aligns', 1.0, Span.DurationS, 0.0);
    AssertEquals('scope span name', 'scoped', Span.Name);
    AssertEquals('scope span pairs state', SpanState.SpanId,
      Span.SpanId);
    Scope := TSqlObservedScope.Create(Slog,
      O5Start(sooCommit, 'main', '', 0));
    Scope.Free();
    AssertEquals('abandoned scope still logs once', 1,
      Slog.EntryCount());
    Entry := Slog.LastEntry();
    AssertTrue('abandoned scope logs at warn',
      Entry.Level = ollWarn);
  finally
    Otel.Free();
    Slog.Free();
  end;
end;

initialization
  RegisterTest(TO5ObservabilityTests);
end.
