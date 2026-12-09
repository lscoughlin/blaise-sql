{ POST-O5 Slog adapter example (card POST-O5, over merged POST-O1).

  Unit Sql.O5.Slog maps SQL observation payloads onto Slog-shaped log
  entries without depending on any Slog package: the level table, the
  scope name, the entry text shape and the recording sink below are the
  example, and the Slog.Api wiring is one constructor call per entry
  (see probe/POST-O5/README.adoc). The mapping consumes only the
  POST-O1 contract (records, TSqlObserver, the dispatch helper and the
  result builders), so it keeps working unchanged once POST-O2..O4 add
  event emission: every rule below is driven by payloads the contract
  already publishes.

  Level table (mirrors Slog.Api TLogLevel):
  - a succeeded execution logs at Info;
  - a failed execution logs at Error;
  - a timed-out or cancelled execution, or any execution whose outcome
    is unknown, logs at Warn: the run may not have happened;
  - a terminal cursor event reuses the table on its completion, so a
    cursor that ends in failure logs at Error and stays correlated
    with its query through the shared correlation id;
  - pool snapshots log at Debug: they are diagnostics, not results.

  Entry text carries only bounded observation fields (operation,
  pool, operation name, outcome, elapsed time, rows, error type,
  SQLSTATE, correlation id). It never carries SQL text, bound values,
  credentials, exception messages or exception objects: the contract
  payloads have no such fields, and the renderer takes no other input.

  Caller-context capture follows the contract note: the observer
  captures its correlation id at start (in the returned state) and
  uses it explicitly at completion. A foreign or nil query state on
  the cursor path records an uncorrelated entry instead of failing. }

{ Installed-package mirror of src/test/pascal/sql.o5.slog.pas:
  identical mapping rules, renamed unit for the consumer build over
  installed blaise-sql. The Slog.Api wiring (one constructor call per
  entry) is shown in probe/POST-O5/README.adoc. }

unit O5Slog;

interface

uses
  async.fibers, async.mutex, Sql.Observability, SysUtils;

type
  { Slog.Api TLogLevel mirrored without the dependency. Ordinal order
    matches Slog.Api (llTrace..llError) so a mechanical IsEnabled
    check keeps working when the entry is forwarded. }
  TSqlO5LogLevel = (ollTrace, ollDebug, ollInfo, ollWarn, ollError);

  { One mapped log entry: the Slog.Api TLogRecord shape reduced to the
    fields the observation contract can fill. Scope is always the
    O5ScopeName below; TimestampNs is the finish instant on the
    existing monotonic clock. }
  TSqlO5LogEntry = record
    Scope: string;
    Level: TSqlO5LogLevel;
    TimestampNs: Int64;
    Text: string;
    CorrelationId: string;
  end;

  TSqlO5LogEntries = array of TSqlO5LogEntry;

  { Per-start observer state: the correlation id captured at start and
    used explicitly at completion. }
  TSqlO5SlogState = class(TSqlObserverState)
  public
    CorrelationId: string;
  end;

{ Scope name used for every entry this adapter emits. }
function O5SlogScope: string;

{ Level table. }
function O5SlogLevelFor(AOutcome: TSqlObservedOutcome;
  AOutcomeUnknown: Boolean): TSqlO5LogLevel;

{ Bound any free-form label value to the contract width (64). }
function O5BoundedLabel(const AValue: string): string;

{ Deterministic entry text for a finished execution. Carries only
  bounded observation fields, never SQL text or values. }
function O5SlogText(const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult;
  const ACorrelationId: string): string;

{ Deterministic entry text for a terminal cursor event. }
function O5SlogCursorText(const AQuery: TSqlObservationStart;
  const AResult: TSqlCursorResult;
  const ACorrelationId: string): string;

{ Deterministic entry text for a pool snapshot. }
function O5SlogPoolText(const AState: TSqlPoolState): string;

type
  { Recording Slog adapter. Subclasses the installed TSqlObserver, so
    the same class runs inside the library gates and, through the
    installed units, in the probe consumer. Mutex-guarded so
    contention suites may record from several fibres. }
  TSqlO5SlogObserver = class(TSqlObserver)
  private
    FMutex: TMutex;
    FNextId: Int;
    FEntries: TSqlO5LogEntries;
    procedure Append(const AEntry: TSqlO5LogEntry);
    function NextCorrelationId: string;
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
    function EntryCount: Int;
    function LastEntry: TSqlO5LogEntry;
    function Entries: TSqlO5LogEntries;
    procedure Clear;
  end;

implementation

function O5SlogScope: string;
begin
  Result := 'sql.observability';
end;

function O5SlogLevelFor(AOutcome: TSqlObservedOutcome;
  AOutcomeUnknown: Boolean): TSqlO5LogLevel;
begin
  if AOutcomeUnknown then
  begin
    Result := ollWarn;
    Exit;
  end;
  if AOutcome = sooSucceeded then
    Result := ollInfo
  else if AOutcome = sooFailed then
    Result := ollError
  else
    Result := ollWarn;
end;

function O5BoundedLabel(const AValue: string): string;
begin
  Result := AValue;
  if Length(Result) > 64 then
    Result := Copy(Result, 0, 64);
end;

function O5OperationLabel(AOperation: TSqlObservedOperation): string;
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

function O5OutcomeLabel(AOutcome: TSqlObservedOutcome): string;
begin
  if AOutcome = sooSucceeded then
    Result := 'succeeded'
  else if AOutcome = sooFailed then
    Result := 'failed'
  else if AOutcome = sooTimedOut then
    Result := 'timed-out'
  else
    Result := 'cancelled';
end;

function O5SlogText(const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult;
  const ACorrelationId: string): string;
begin
  Result := 'sql ' + O5OperationLabel(AStart.Operation) +
    ' pool=' + O5BoundedLabel(AStart.PoolName) +
    ' op=' + O5BoundedLabel(AStart.OperationName) +
    ' outcome=' + O5OutcomeLabel(AResult.Outcome) +
    ' elapsed_ns=' + IntToStr(AResult.ElapsedNs) +
    ' rows=' + IntToStr(AResult.RowsAffected) +
    ' error=' + O5BoundedLabel(AResult.ErrorType) +
    ' sqlstate=' + SqlValidatedSqlState(AResult.SqlState) +
    ' id=' + O5BoundedLabel(ACorrelationId);
  if AResult.OutcomeUnknown then
    Result := Result + ' unknown=true';
  if AResult.PoolWaitTimedOut then
    Result := Result + ' pool_wait_timeout=true';
  if AStart.Operation = sooBatch then
    Result := Result + ' batch_size=' + IntToStr(AStart.BatchSize);
end;

function O5SlogCursorText(const AQuery: TSqlObservationStart;
  const AResult: TSqlCursorResult;
  const ACorrelationId: string): string;
begin
  Result := 'sql cursor op=' +
    O5BoundedLabel(AQuery.OperationName) +
    ' outcome=' + O5OutcomeLabel(AResult.Completion.Outcome) +
    ' rows=' + IntToStr(AResult.RowsDelivered) +
    ' error=' + O5BoundedLabel(AResult.Completion.ErrorType) +
    ' sqlstate=' +
    SqlValidatedSqlState(AResult.Completion.SqlState) +
    ' id=' + O5BoundedLabel(ACorrelationId);
  if AResult.FullyConsumed then
    Result := Result + ' consumed=true'
  else
    Result := Result + ' consumed=false';
  if AResult.Completion.OutcomeUnknown then
    Result := Result + ' unknown=true';
end;

function O5SlogPoolText(const AState: TSqlPoolState): string;
begin
  Result := 'sql pool pool=' + O5BoundedLabel(AState.PoolName) +
    ' revision=' + IntToStr(AState.Revision) +
    ' max=' + IntToStr(AState.MaxSessions) +
    ' idle=' + IntToStr(AState.IdleSessions) +
    ' used=' + IntToStr(AState.UsedSessions) +
    ' pending=' + IntToStr(AState.PendingRequests);
  if AState.Drained then
    Result := Result + ' drained=true'
  else
    Result := Result + ' drained=false';
end;

function O5CorrelationOf(AState: TSqlObserverState): string;
begin
  Result := '';
  if (AState <> nil) and (AState is TSqlO5SlogState) then
    Result := TSqlO5SlogState(AState).CorrelationId;
end;

{ TSqlO5SlogObserver }

constructor TSqlO5SlogObserver.Create;
begin
  inherited Create();
  FMutex := TMutex.Create();
  FNextId := 0;
end;

destructor TSqlO5SlogObserver.Destroy;
begin
  if FMutex <> nil then
    FMutex.Free();
  inherited Destroy();
end;

procedure TSqlO5SlogObserver.Append(const AEntry: TSqlO5LogEntry);
begin
  FMutex.Lock();
  try
    SetLength(FEntries, Length(FEntries) + 1);
    FEntries[High(FEntries)] := AEntry;
  finally
    FMutex.Unlock();
  end;
end;

function TSqlO5SlogObserver.NextCorrelationId: string;
begin
  FMutex.Lock();
  try
    FNextId := FNextId + 1;
    Result := 'op-' + IntToStr(FNextId);
  finally
    FMutex.Unlock();
  end;
end;

function TSqlO5SlogObserver.OperationStarted(
  const AStart: TSqlObservationStart): TSqlObserverState;
var
  State: TSqlO5SlogState;
begin
  State := TSqlO5SlogState.Create();
  State.CorrelationId := NextCorrelationId();
  Result := State;
end;

procedure TSqlO5SlogObserver.OperationFinished(
  const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult;
  AState: TSqlObserverState);
var
  Entry: TSqlO5LogEntry;
begin
  Entry.Scope := O5SlogScope();
  Entry.Level := O5SlogLevelFor(AResult.Outcome,
    AResult.OutcomeUnknown);
  Entry.TimestampNs := MonotonicNowNs();
  Entry.CorrelationId := O5CorrelationOf(AState);
  Entry.Text := O5SlogText(AStart, AResult, Entry.CorrelationId);
  Append(Entry);
end;

procedure TSqlO5SlogObserver.CursorFinished(
  const AQuery: TSqlObservationStart;
  const AResult: TSqlCursorResult;
  AQueryState: TSqlObserverState);
var
  Entry: TSqlO5LogEntry;
begin
  Entry.Scope := O5SlogScope();
  Entry.Level := O5SlogLevelFor(AResult.Completion.Outcome,
    AResult.Completion.OutcomeUnknown);
  Entry.TimestampNs := MonotonicNowNs();
  Entry.CorrelationId := O5CorrelationOf(AQueryState);
  Entry.Text := O5SlogCursorText(AQuery, AResult,
    Entry.CorrelationId);
  Append(Entry);
end;

procedure TSqlO5SlogObserver.PoolStateChanged(
  const AState: TSqlPoolState);
var
  Entry: TSqlO5LogEntry;
begin
  Entry.Scope := O5SlogScope();
  Entry.Level := ollDebug;
  Entry.TimestampNs := MonotonicNowNs();
  Entry.CorrelationId := '';
  Entry.Text := O5SlogPoolText(AState);
  Append(Entry);
end;

function TSqlO5SlogObserver.EntryCount: Int;
begin
  FMutex.Lock();
  try
    Result := Length(FEntries);
  finally
    FMutex.Unlock();
  end;
end;

function TSqlO5SlogObserver.LastEntry: TSqlO5LogEntry;
begin
  FMutex.Lock();
  try
    Result := FEntries[High(FEntries)];
  finally
    FMutex.Unlock();
  end;
end;

function TSqlO5SlogObserver.Entries: TSqlO5LogEntries;
begin
  FMutex.Lock();
  try
    Result := FEntries;
  finally
    FMutex.Unlock();
  end;
end;

procedure TSqlO5SlogObserver.Clear;
begin
  FMutex.Lock();
  try
    SetLength(FEntries, 0);
  finally
    FMutex.Unlock();
  end;
end;

end.
