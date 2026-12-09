{ POST-O5 OpenTelemetry mapping example (card POST-O5, over POST-O1).

  Unit Sql.O5.Otel maps SQL observation payloads onto the
  OpenTelemetry database-client shape without depending on any OTel
  SDK: spans, duration histograms, pool wait/use/timeout signals and
  two recording sinks (spans + metric samples) that suites and the
  probe consumer assert against. The mapping consumes only the POST-O1
  contract, so it keeps working unchanged once POST-O2..O4 add event
  emission: every rule below is driven by payloads the contract
  already publishes.

  Timing boundary (one rule for spans and histograms): a finished
  logical execution appends exactly one span and exactly one
  `db.client.operation.duration` sample, both carrying the same
  duration. DurationNs is the caller-measured ElapsedNs; DurationS
  converts it with OtelSeconds (nanoseconds to seconds). A logical
  batch still completes once: one span and one duration sample with
  the batch size as an attribute, never one sample per entry.

  Pool mapping: a successful sooPoolAcquire finish appends a
  `db.client.pool.wait_time` sample with the acquisition time; a
  sooPoolLease finish appends a `db.client.pool.use_time` sample with
  the checkout lifetime; an acquire that expired waiting for pool
  capacity (PoolWaitTimedOut) increments
  `db.client.pool.timeout_count` by one and appends no wait_time
  sample. Pool metric names follow the OpenTelemetry database-metrics
  Development set; the span attributes follow the database-client-span
  set (observability.adoc links both).

  Caller-context capture follows the contract note: the observer
  captures TraceId/SpanId at start (in the returned state) and uses
  them explicitly at completion. The cursor path correlates through
  the query state: a terminal cursor link carries the query span
  ids, so a cursor failure joins the query span. A foreign or nil
  query state records an uncorrelated link instead of failing.

  Labels use bounded dimensions only: system, operation, outcome and
  (when present) error type and SQLSTATE. Pool ids, revisions, SQL
  text, bound values, credentials and exception objects never reach a
  label: the contract payloads have no such fields, and the renderer
  takes no other input. }

{ Installed-package mirror of src/test/pascal/sql.o5.otel.pas:
  identical mapping rules, renamed unit for the consumer build over
  installed blaise-sql. Metric and span names follow the
  OpenTelemetry database-metrics / database-client-span sets. }

unit O5Otel;

interface

uses
  async.fibers, async.mutex, Sql.Observability, SysUtils;

{ Metric names (OpenTelemetry database-metrics set, Development). }
function OtelDurationMetric: string;
function OtelPoolWaitMetric: string;
function OtelPoolUseMetric: string;
function OtelPoolTimeoutMetric: string;

{ Convert nanoseconds to seconds for the duration histogram. }
function OtelSeconds(AElapsedNs: Int64): Float;

{ Bound any free-form label value to the contract width (64). }
function OtelBoundedLabel(const AValue: string): string;

{ Operation and outcome label spellings used in span names and in
  every rendered label set. }
function OtelOperationName(AOperation: TSqlObservedOperation): string;
function OtelOutcomeLabel(AOutcome: TSqlObservedOutcome): string;

{ Span status for a finished execution: Ok on success, Error
  otherwise (timeouts, cancellations and unknown outcomes count as
  errors so they stay visible). }
function OtelSpanStatus(AOutcome: TSqlObservedOutcome): string;

{ Rendered label set for a span or duration sample: bounded
  db.system, db.operation.name, outcome and (when present) error
  type / SQLSTATE. Fixed key order, empty values dropped. }
function OtelAttrs(const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult): string;

type
  { One mapped client span. StartNs comes from the observation start
    stamp; EndNs derives from it plus the caller-measured ElapsedNs,
    so span and histogram share one timing boundary. }
  TOtelSpan = record
    TraceId: string;
    SpanId: string;
    Name: string;
    System: string;
    Namespace: string;
    ServerAddress: string;
    ServerPort: Int;
    Operation: string;
    OperationName: string;
    PoolName: string;
    BatchSize: Int;
    Status: string;
    ErrorType: string;
    SqlState: string;
    OutcomeUnknown: Boolean;
    StartNs: Int64;
    EndNs: Int64;
    DurationNs: Int64;
    DurationS: Float;
    RowsAffected: Int64;
  end;

  TOtelSpans = array of TOtelSpan;

  { One mapped metric sample: a histogram sample (seconds) or a
    counter increment (count 1). Attrs is the OtelAttrs rendering. }
  TOtelMetricSample = record
    Name: string;
    Value: Float;
    UnitName: string;
    Attrs: string;
  end;

  TOtelMetricSamples = array of TOtelMetricSample;

  { One terminal cursor link: the cursor completion correlated with
    its query span through the query state's ids. }
  TOtelCursorLink = record
    TraceId: string;
    SpanId: string;
    OperationName: string;
    RowsDelivered: Int64;
    FullyConsumed: Boolean;
    Status: string;
    ErrorType: string;
    SqlState: string;
    OutcomeUnknown: Boolean;
  end;

  TOtelCursorLinks = array of TOtelCursorLink;

  { One observed pool snapshot, kept so consumers can ignore older
    concurrent deliveries by revision. }
  TOtelPoolSnapshot = record
    PoolName: string;
    Revision: Int64;
    MaxSessions: Int;
    IdleSessions: Int;
    UsedSessions: Int;
    PendingRequests: Int;
    Drained: Boolean;
  end;

  TOtelPoolSnapshots = array of TOtelPoolSnapshot;

  { Per-start observer state: the tracing context captured at start
    and used explicitly at completion. }
  TSqlO5SpanState = class(TSqlObserverState)
  public
    TraceId: string;
    SpanId: string;
    StartNs: Int64;
  end;

  { Recording OTel adapter. Subclasses the installed TSqlObserver, so
    the same class runs inside the library gates and, through the
    installed units, in the probe consumer. Mutex-guarded so
    contention suites may record from several fibres. }
  TSqlO5OtelObserver = class(TSqlObserver)
  private
    FMutex: TMutex;
    FNextTrace: Int;
    FNextSpan: Int;
    FSpans: TOtelSpans;
    FMetrics: TOtelMetricSamples;
    FCursors: TOtelCursorLinks;
    FPools: TOtelPoolSnapshots;
    function NextTraceId: string;
    function NextSpanId: string;
    procedure AppendSpan(const ASpan: TOtelSpan);
    procedure AppendMetric(const AName: string; AValue: Float;
      const AUnit, AAttrs: string);
  public
    constructor Create;
    destructor Destroy; override;
    function OperationStarted(const AStart: TSqlObservationStart):
      TSqlObserverState; override;
    procedure OperationFinished(const AStart: TSqlObservationStart;
      const AResult: TSqlObservationResult;
      AState: TSqlObserverState); override;
    procedure CursorFinished(const AQuery: TSqlObservationStart;
      const AResult: TSqlCursorResult;
      AQueryState: TSqlObserverState); override;
    procedure PoolStateChanged(const AState: TSqlPoolState); override;
    function SpanCount: Int;
    function MetricCount: Int;
    function CursorCount: Int;
    function PoolSnapshotCount: Int;
    function LastSpan: TOtelSpan;
    function SamplesNamed(const AName: string): TOtelMetricSamples;
    function LastCursor: TOtelCursorLink;
    function LastPoolSnapshot: TOtelPoolSnapshot;
    procedure Clear;
  end;

implementation

function OtelDurationMetric: string;
begin
  Result := 'db.client.operation.duration';
end;

function OtelPoolWaitMetric: string;
begin
  Result := 'db.client.pool.wait_time';
end;

function OtelPoolUseMetric: string;
begin
  Result := 'db.client.pool.use_time';
end;

function OtelPoolTimeoutMetric: string;
begin
  Result := 'db.client.pool.timeout_count';
end;

function OtelSeconds(AElapsedNs: Int64): Float;
begin
  Result := AElapsedNs / 1000000000;
end;

function OtelBoundedLabel(const AValue: string): string;
begin
  Result := AValue;
  if Length(Result) > 64 then
    Result := Copy(Result, 0, 64);
end;

function OtelOperationName(
  AOperation: TSqlObservedOperation): string;
begin
  if AOperation = sooConnect then
    Result := 'connect'
  else if AOperation = sooPoolAcquire then
    Result := 'pool.acquire'
  else if AOperation = sooPoolLease then
    Result := 'pool.lease'
  else if AOperation = sooPoolReset then
    Result := 'pool.reset'
  else if AOperation = sooExec then
    Result := 'exec'
  else if AOperation = sooQuery then
    Result := 'query'
  else if AOperation = sooBatch then
    Result := 'batch'
  else if AOperation = sooCommandSet then
    Result := 'command-set'
  else if AOperation = sooBeginTransaction then
    Result := 'tx.begin'
  else if AOperation = sooCommit then
    Result := 'tx.commit'
  else
    Result := 'tx.rollback';
end;

function OtelOutcomeLabel(AOutcome: TSqlObservedOutcome): string;
begin
  if AOutcome = sooSucceeded then
    Result := 'success'
  else if AOutcome = sooFailed then
    Result := 'failure'
  else if AOutcome = sooTimedOut then
    Result := 'timeout'
  else
    Result := 'cancelled';
end;

function OtelSpanStatus(AOutcome: TSqlObservedOutcome): string;
begin
  if AOutcome = sooSucceeded then
    Result := 'Ok'
  else
    Result := 'Error';
end;

function OtelSpanName(const AStart: TSqlObservationStart): string;
begin
  if AStart.OperationName <> '' then
    Result := OtelBoundedLabel(AStart.OperationName)
  else
    Result := OtelOperationName(AStart.Operation);
end;

function OtelAttrs(const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult): string;
begin
  Result := 'db.system=' +
    OtelBoundedLabel(AStart.Target.SystemName) +
    ',db.operation.name=' + OtelOperationName(AStart.Operation) +
    ',outcome=' + OtelOutcomeLabel(AResult.Outcome);
  if AResult.ErrorType <> '' then
    Result := Result + ',error.type=' +
      OtelBoundedLabel(AResult.ErrorType);
  if SqlValidatedSqlState(AResult.SqlState) <> '' then
    Result := Result + ',db.response.status_code=' +
      SqlValidatedSqlState(AResult.SqlState);
end;

function OtelStateOf(AState: TSqlObserverState): TSqlO5SpanState;
begin
  Result := nil;
  if (AState <> nil) and (AState is TSqlO5SpanState) then
    Result := TSqlO5SpanState(AState);
end;

{ TSqlO5OtelObserver }

constructor TSqlO5OtelObserver.Create;
begin
  inherited Create();
  FMutex := TMutex.Create();
  FNextTrace := 0;
  FNextSpan := 0;
end;

destructor TSqlO5OtelObserver.Destroy;
begin
  if FMutex <> nil then
    FMutex.Free();
  inherited Destroy();
end;

function TSqlO5OtelObserver.NextTraceId: string;
begin
  FMutex.Lock();
  try
    FNextTrace := FNextTrace + 1;
    Result := 'trace-' + IntToStr(FNextTrace);
  finally
    FMutex.Unlock();
  end;
end;

function TSqlO5OtelObserver.NextSpanId: string;
begin
  FMutex.Lock();
  try
    FNextSpan := FNextSpan + 1;
    Result := 'span-' + IntToStr(FNextSpan);
  finally
    FMutex.Unlock();
  end;
end;

procedure TSqlO5OtelObserver.AppendSpan(const ASpan: TOtelSpan);
begin
  FMutex.Lock();
  try
    SetLength(FSpans, Length(FSpans) + 1);
    FSpans[High(FSpans)] := ASpan;
  finally
    FMutex.Unlock();
  end;
end;

procedure TSqlO5OtelObserver.AppendMetric(const AName: string;
  AValue: Float; const AUnit, AAttrs: string);
var
  Sample: TOtelMetricSample;
begin
  Sample.Name := AName;
  Sample.Value := AValue;
  Sample.UnitName := AUnit;
  Sample.Attrs := AAttrs;
  FMutex.Lock();
  try
    SetLength(FMetrics, Length(FMetrics) + 1);
    FMetrics[High(FMetrics)] := Sample;
  finally
    FMutex.Unlock();
  end;
end;

function TSqlO5OtelObserver.OperationStarted(
  const AStart: TSqlObservationStart): TSqlObserverState;
var
  State: TSqlO5SpanState;
begin
  State := TSqlO5SpanState.Create();
  State.TraceId := NextTraceId();
  State.SpanId := NextSpanId();
  State.StartNs := AStart.StartedNs;
  Result := State;
end;

procedure TSqlO5OtelObserver.OperationFinished(
  const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult;
  AState: TSqlObserverState);
var
  Span: TOtelSpan;
  Owned: TSqlO5SpanState;
  Attrs: string;
begin
  Owned := OtelStateOf(AState);
  Span.TraceId := '';
  Span.SpanId := '';
  Span.StartNs := AStart.StartedNs;
  if Owned <> nil then
  begin
    Span.TraceId := Owned.TraceId;
    Span.SpanId := Owned.SpanId;
    Span.StartNs := Owned.StartNs;
  end;
  Span.Name := OtelSpanName(AStart);
  Span.System := OtelBoundedLabel(AStart.Target.SystemName);
  Span.Namespace := OtelBoundedLabel(AStart.Target.Namespace);
  Span.ServerAddress :=
    OtelBoundedLabel(AStart.Target.ServerAddress);
  Span.ServerPort := AStart.Target.ServerPort;
  Span.Operation := OtelOperationName(AStart.Operation);
  Span.OperationName := OtelBoundedLabel(AStart.OperationName);
  Span.PoolName := OtelBoundedLabel(AStart.PoolName);
  Span.BatchSize := AStart.BatchSize;
  Span.Status := OtelSpanStatus(AResult.Outcome);
  if AResult.OutcomeUnknown and (AResult.Outcome = sooSucceeded)
  then
    Span.Status := 'Error';
  Span.ErrorType := OtelBoundedLabel(AResult.ErrorType);
  Span.SqlState := SqlValidatedSqlState(AResult.SqlState);
  Span.OutcomeUnknown := AResult.OutcomeUnknown;
  Span.EndNs := Span.StartNs + AResult.ElapsedNs;
  Span.DurationNs := AResult.ElapsedNs;
  Span.DurationS := OtelSeconds(AResult.ElapsedNs);
  Span.RowsAffected := AResult.RowsAffected;
  AppendSpan(Span);
  Attrs := OtelAttrs(AStart, AResult);
  AppendMetric(OtelDurationMetric(), Span.DurationS, 's', Attrs);
  if AStart.Operation = sooPoolAcquire then
  begin
    if AResult.PoolWaitTimedOut then
      AppendMetric(OtelPoolTimeoutMetric(), 1.0, '{timeout}', Attrs)
    else if AResult.Outcome = sooSucceeded then
      AppendMetric(OtelPoolWaitMetric(), Span.DurationS, 's',
        Attrs);
  end
  else if AStart.Operation = sooPoolLease then
  begin
    if AResult.Outcome = sooSucceeded then
      AppendMetric(OtelPoolUseMetric(), Span.DurationS, 's', Attrs);
  end;
end;

procedure TSqlO5OtelObserver.CursorFinished(
  const AQuery: TSqlObservationStart;
  const AResult: TSqlCursorResult;
  AQueryState: TSqlObserverState);
var
  Link: TOtelCursorLink;
  Owned: TSqlO5SpanState;
begin
  Owned := OtelStateOf(AQueryState);
  Link.TraceId := '';
  Link.SpanId := '';
  if Owned <> nil then
  begin
    Link.TraceId := Owned.TraceId;
    Link.SpanId := Owned.SpanId;
  end;
  Link.OperationName := OtelBoundedLabel(AQuery.OperationName);
  Link.RowsDelivered := AResult.RowsDelivered;
  Link.FullyConsumed := AResult.FullyConsumed;
  Link.Status := OtelSpanStatus(AResult.Completion.Outcome);
  Link.ErrorType :=
    OtelBoundedLabel(AResult.Completion.ErrorType);
  Link.SqlState :=
    SqlValidatedSqlState(AResult.Completion.SqlState);
  Link.OutcomeUnknown := AResult.Completion.OutcomeUnknown;
  FMutex.Lock();
  try
    SetLength(FCursors, Length(FCursors) + 1);
    FCursors[High(FCursors)] := Link;
  finally
    FMutex.Unlock();
  end;
end;

procedure TSqlO5OtelObserver.PoolStateChanged(
  const AState: TSqlPoolState);
var
  Snap: TOtelPoolSnapshot;
begin
  Snap.PoolName := OtelBoundedLabel(AState.PoolName);
  Snap.Revision := AState.Revision;
  Snap.MaxSessions := AState.MaxSessions;
  Snap.IdleSessions := AState.IdleSessions;
  Snap.UsedSessions := AState.UsedSessions;
  Snap.PendingRequests := AState.PendingRequests;
  Snap.Drained := AState.Drained;
  FMutex.Lock();
  try
    SetLength(FPools, Length(FPools) + 1);
    FPools[High(FPools)] := Snap;
  finally
    FMutex.Unlock();
  end;
end;

function TSqlO5OtelObserver.SpanCount: Int;
begin
  FMutex.Lock();
  try
    Result := Length(FSpans);
  finally
    FMutex.Unlock();
  end;
end;

function TSqlO5OtelObserver.MetricCount: Int;
begin
  FMutex.Lock();
  try
    Result := Length(FMetrics);
  finally
    FMutex.Unlock();
  end;
end;

function TSqlO5OtelObserver.CursorCount: Int;
begin
  FMutex.Lock();
  try
    Result := Length(FCursors);
  finally
    FMutex.Unlock();
  end;
end;

function TSqlO5OtelObserver.PoolSnapshotCount: Int;
begin
  FMutex.Lock();
  try
    Result := Length(FPools);
  finally
    FMutex.Unlock();
  end;
end;

function TSqlO5OtelObserver.LastSpan: TOtelSpan;
begin
  FMutex.Lock();
  try
    Result := FSpans[High(FSpans)];
  finally
    FMutex.Unlock();
  end;
end;

function TSqlO5OtelObserver.SamplesNamed(
  const AName: string): TOtelMetricSamples;
var
  I: Int;
begin
  SetLength(Result, 0);
  FMutex.Lock();
  try
    for I := 0 to High(FMetrics) do
      if FMetrics[I].Name = AName then
      begin
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := FMetrics[I];
      end;
  finally
    FMutex.Unlock();
  end;
end;

function TSqlO5OtelObserver.LastCursor: TOtelCursorLink;
begin
  FMutex.Lock();
  try
    Result := FCursors[High(FCursors)];
  finally
    FMutex.Unlock();
  end;
end;

function TSqlO5OtelObserver.LastPoolSnapshot: TOtelPoolSnapshot;
begin
  FMutex.Lock();
  try
    Result := FPools[High(FPools)];
  finally
    FMutex.Unlock();
  end;
end;

procedure TSqlO5OtelObserver.Clear;
begin
  FMutex.Lock();
  try
    SetLength(FSpans, 0);
    SetLength(FMetrics, 0);
    SetLength(FCursors, 0);
    SetLength(FPools, 0);
  finally
    FMutex.Unlock();
  end;
end;

end.
