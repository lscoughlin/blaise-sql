{ POST-O1 observability contract (card POST-O1, over merged POST-O0).

  Unit Sql.Observability owns the SQL observation contract: the
  observed-operation/outcome records, the observation target, the
  start/result/cursor/pool-state payloads, TSqlObserverState,
  TSqlObserver with default callbacks, the SqlConnectObserved and
  SqlCreateObservedPool factory signatures, the TSqlObservedPool type
  and the observed-only dispatch helper (isolated callback emission
  plus the exactly-once TSqlObservedScope).

  Contract revision: SqlObservabilityContractRevision() = 1. Later
  cards build only against this contract; the coordinator serializes
  the staged wiring.

  Frozen ordinary units: Sql.Types, Sql.Driver, Sql.Client, Sql.Pool,
  Sql.Core, Sql.Leases, Sql.Rows, Sql.RowSets, Sql.Sets and
  Sql.Payloads see no interface or implementation change from this
  unit. The observed side wraps them by containment (the observed pool
  retains an ordinary TSqlPool, the observed connection retains an
  ordinary TSqlConnection) exactly as the POST-O0 sharing proof
  prescribes, so a plain-only consumer links zero observer code.

  Staged wiring (owned by later cards, not this one):
  - POST-O2 adds event emission to the observed direct connection and
    owns the shared observed cursor handoff in this unit.
  - POST-O3 adds pool state snapshots, checkout inheritance and the
    observed pooled-query path on top of the O2 handoff.
  - POST-O4 (landed below) owns the observed command-set factory in
    this unit; the CreateCommandSet overrides above already route
    through the base-typed receiver so the O2/O3 connection-side
    one-liners can land without touching ordinary units.
  The connection and pool wrappers still forward every call to the
  retained ordinary handle and emit no events themselves; the command
  set wrapper emits one sooCommandSet pair per Exec. The dispatch
  helper below is fully live and is what O2..O4 drive.

  Overload-group routing: CreateCommandSet is first declared on
  TSqlCommands, so every forward in this unit and every caller routes
  through the base static type (AsCommands idiom). Calling through a
  re-declaring subclass static type does not resolve on the pinned
  compiler, from source or from cache alike (see POST-O0 SEAMS.adoc).

  Test doubles shipped as fixtures for the parallel cards:
  TSqlRecordingObserver (counts, last payloads and per-start state
  pairing) and TSqlThrowingObserver (raises from every callback to
  prove isolation). }

unit Sql.Observability;

interface

uses
  async.fibers, async.mutex, Sql.Client, Sql.Driver, Sql.Pool, Sql.Types,
  SysUtils;

type
  TSqlObservedOperation = (
    sooConnect, sooPoolAcquire, sooPoolLease, sooPoolReset,
    sooExec, sooQuery, sooBatch, sooCommandSet,
    sooBeginTransaction, sooCommit, sooRollback
  );

  TSqlObservedOutcome = (
    sooSucceeded, sooFailed, sooTimedOut, sooCancelled
  );

  TSqlObservationTarget = record
    SystemName: string;
    Namespace: string;
    ServerAddress: string;
    ServerPort: Int;
  end;

  TSqlObservationStart = record
    Operation: TSqlObservedOperation;
    Target: TSqlObservationTarget;
    PoolName: string;
    StartedNs: Int64;
    OperationName: string;
    BatchSize: Int;
  end;

  TSqlObservationResult = record
    Outcome: TSqlObservedOutcome;
    ElapsedNs: Int64;
    ErrorType: string;
    SqlState: string;
    OutcomeUnknown: Boolean;
    RowsAffected: Int64;
    PoolWaitTimedOut: Boolean;
  end;

  TSqlCursorResult = record
    Completion: TSqlObservationResult;
    RowsDelivered: Int64;
    FullyConsumed: Boolean;
  end;

  TSqlPoolState = record
    Target: TSqlObservationTarget;
    PoolName: string;
    PoolId: Int64;
    Revision: Int64;
    MaxSessions: Int;
    IdleSessions: Int;
    UsedSessions: Int;
    PendingRequests: Int;
    Drained: Boolean;
  end;

  TSqlObserverState = class
  end;

  { Observation callbacks. The default start callback returns nil and
    the other callbacks do nothing; completion still runs when the
    start callback returns nil. An observer may capture tracing
    context at start and use it explicitly at completion. Callbacks run
    synchronously on the calling thread or fibre, outside pool mutexes
    and after the applicable state transition. Implementations support
    concurrent calls and return promptly without parking or re-entering
    SQL. }
  TSqlObserver = class
  public
    function OperationStarted(const AStart: TSqlObservationStart):
      TSqlObserverState; virtual;
    procedure OperationFinished(const AStart: TSqlObservationStart;
      const AResult: TSqlObservationResult;
      AState: TSqlObserverState); virtual;
    procedure CursorFinished(const AQuery: TSqlObservationStart;
      const AResult: TSqlCursorResult;
      AQueryState: TSqlObserverState); virtual;
    procedure PoolStateChanged(const AState: TSqlPoolState); virtual;
  end;

{ Contract revision owned by this card. Parallel cards assert it in
  their suites so a contract drift fails fast at the gate. }
function SqlObservabilityContractRevision: Int;

{ Build a start record stamped with the existing monotonic clock. }
function SqlObservationStart(AOperation: TSqlObservedOperation;
  const ATarget: TSqlObservationTarget;
  const APoolName, AOperationName: string;
  ABatchSize: Int): TSqlObservationStart;

{ Result builders. A successful execution carries its affected-row
  count; every error mapping carries -1 (unavailable) and the caller
  supplies the measured elapsed time. }
function SqlOkResult(ARowsAffected, AElapsedNs: Int64):
  TSqlObservationResult;
{ Abandoned scope: no error object, outcome unknown. Used by the
  scope destructor when the execution never finished. }
function SqlUnknownResult(AElapsedNs: Int64): TSqlObservationResult;
{ Map a raised exception onto the contract: ESqlTimeoutError reports a
  timeout, fibre cancellation reports cancellation, everything else
  reports failure; ESqlUnknownOutcomeError sets OutcomeUnknown; the
  error type is the bounded class name and the SQLSTATE is kept only
  when it validates. APoolWaitTimedOut is True only for an acquire
  that expired waiting for pool capacity. }
function SqlErrorResult(E: Exception; AElapsedNs: Int64;
  APoolWaitTimedOut: Boolean): TSqlObservationResult;
{ Bounded class name for ErrorType (at most 64 characters). }
function SqlBoundedErrorType(E: Exception): string;
{ Keep the SQLSTATE only when it is a valid 5-character code,
  otherwise the empty string. }
function SqlValidatedSqlState(const ASqlState: string): string;

{ Isolated callback emission: a raising observer callback is swallowed
  and start emission yields nil state, so the SQL path always proceeds
  and ownership/cleanup transitions are unaffected. }
function SqlEmitStart(AObserver: TSqlObserver;
  const AStart: TSqlObservationStart): TSqlObserverState;
procedure SqlEmitFinish(AObserver: TSqlObserver;
  const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult;
  AState: TSqlObserverState);
procedure SqlEmitCursor(AObserver: TSqlObserver;
  const AQuery: TSqlObservationStart;
  const AResult: TSqlCursorResult;
  AQueryState: TSqlObserverState);
procedure SqlEmitPoolState(AObserver: TSqlObserver;
  const AState: TSqlPoolState);

type
  { One logical observed execution. Create emits the start (isolated);
    Finish emits exactly one completion and is safe to call from
    try/finally; destroying an unfinished scope auto-completes with an
    unknown outcome so every start pairs exactly one finish. }
  TSqlObservedScope = class
  private
    FObserver: TSqlObserver;
    FStart: TSqlObservationStart;
    FState: TSqlObserverState;
    FFinished: Boolean;
  public
    constructor Create(AObserver: TSqlObserver;
      const AStart: TSqlObservationStart);
    destructor Destroy; override;
    procedure Finish(const AResult: TSqlObservationResult);
    function Finished: Boolean;
    function ObserverState: TSqlObserverState;
  end;

  { Observed-side direct handle. Retains the ordinary connection (and
    the observer) for the attached lifetime and forwards every call.
    Event emission around the forwarded calls lands with POST-O2. }
  TSqlObservedConnection = class(TSqlConnection)
  private
    FConn: TSqlConnection;
    FObserver: TSqlObserver;
    FTarget: TSqlObservationTarget;
  public
    constructor Create(AConn: TSqlConnection; AObserver: TSqlObserver;
      const ATarget: TSqlObservationTarget);
    destructor Destroy; override;
    function Observer: TSqlObserver;
    function ObservationTarget: TSqlObservationTarget;
    function GetNamedVariablePattern: TSqlNamedVariablePattern; override;
    procedure SetNamedVariablePattern(
      APattern: TSqlNamedVariablePattern); override;
    function BeginTransaction(const AOptions: TSqlTxOptions;
      const AOp: TSqlOperation): TSqlTransaction; override;
    function Capability(
      AFactory: TSqlCapabilityFactory): TSqlCapability; override;
    function CreateCommandSet: TSqlCommandSet; overload; override;
    function CreateCommandSet(const ASavepointName: string): TSqlCommandSet;
      overload; override;
    function CreateCommandSet(const ASavepointName: string;
      const AOp: TSqlOperation): TSqlCommandSet; overload; override;
    function Prepare(const ASql: string): TSqlStatement; override;
    function PrepareBatch(const ASql: string): TBatchStatement; override;
    function Exec(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlCommandResult; override;
    function Query(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlRowSet; override;
    procedure Close; override;
    property WrappedConnection: TSqlConnection read FConn;
  end;

  { Observed-side pool handle. Derives from TSqlCommands, retains the
    ordinary pool (and the observer) for the attached lifetime and
    forwards the public options, acquisition, diagnostics, close and
    drain surface. State snapshots, checkout inheritance and pooled
    event emission land with POST-O3. }
  TSqlObservedPool = class(TSqlCommands)
  private
    FPool: TSqlPool;
    FObserver: TSqlObserver;
    FTarget: TSqlObservationTarget;
    FPoolName: string;
  public
    constructor Create(APool: TSqlPool; AObserver: TSqlObserver;
      const ATarget: TSqlObservationTarget; const APoolName: string);
    destructor Destroy; override;
    function Observer: TSqlObserver;
    function ObservationTarget: TSqlObservationTarget;
    function Options: TSqlPoolOptions;
    function DefaultPattern: TSqlNamedVariablePattern;
    function Acquire(const AOp: TSqlOperation): TSqlConnection; virtual;
    function CreateCommandSet: TSqlCommandSet; overload; override;
    function CreateCommandSet(const ASavepointName: string): TSqlCommandSet;
      overload; override;
    function CreateCommandSet(const ASavepointName: string;
      const AOp: TSqlOperation): TSqlCommandSet; overload; override;
    function Prepare(const ASql: string): TSqlStatement; override;
    function PrepareBatch(const ASql: string): TBatchStatement; override;
    function Exec(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlCommandResult; override;
    function Query(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlRowSet; override;
    function ActiveSessions: Int;
    function IdleSessions: Int;
    function WaitingWaiters: Int;
    procedure Close;
    function WaitDrained(const AOp: TSqlOperation): Boolean;
    property WrappedPool: TSqlPool read FPool;
    property PoolName: string read FPoolName;
  end;

  { Observed-side command set. Retains an ordinary TSqlCommandSet
    (built by the caller through the ordinary owner handle) and the
    selected observer for the attached lifetime. Add calls forward to
    the inner set and count toward BatchSize; every Exec call emits
    exactly one sooCommandSet start/finish pair around the inner
    submission, including misuse retries that the inner set rejects.
    The finish is reported after the commit decision or recovery: on
    success it carries the summed affected-row count (-1 when any
    position is unknown); on failure it maps the raised error and
    forces OutcomeUnknown when the set outcome is scoUnknown (a commit
    acknowledgement lost to cancellation still raises EFiberCancelled
    without an unknown-outcome error). BatchSize is the number of Add
    calls; the operation name is empty because a set aggregates
    several statements. Abandonment without Exec (Close on an
    unsealed set) emits zero events, matching the ordinary engine,
    which sends nothing user-visible before submission. }
  TSqlObservedCommandSet = class(TSqlCommandSet)
  private
    FInner: TSqlCommandSet;
    FObserver: TSqlObserver;
    FTarget: TSqlObservationTarget;
    FPoolName: string;
    FAdds: Int;
    function RunObserved(const AOp: TSqlOperation;
      AHasOp: Boolean): TSqlCommandResults;
  public
    constructor Create(AInner: TSqlCommandSet;
      AObserver: TSqlObserver;
      const ATarget: TSqlObservationTarget;
      const APoolName: string);
    destructor Destroy; override;
    function Observer: TSqlObserver;
    function ObservationTarget: TSqlObservationTarget;
    function GetOutcome: TSqlCommandSetOutcome; override;
    procedure DoClose; override;
    procedure Add(const AStatement: TSqlStatement); overload; override;
    procedure Add(const ABatch: TBatchStatement); overload; override;
    function Exec: TSqlCommandResults; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResults;
      overload; override;
    property WrappedSet: TSqlCommandSet read FInner;
    property PoolName: string read FPoolName;
  end;

{ Observed command-set factory (card POST-O4). Captures the selected
  observer in the observed set. The caller builds AInner through the
  ordinary owner handle (direct connection, pool, checkout or
  transaction) and hands over ownership; the connection-side
  CreateCommandSet one-liners that call this factory belong to
  POST-O2 (direct) and POST-O3 (pool). Requires a non-nil inner set
  and observer. }
function NewObservedCommandSet(AInner: TSqlCommandSet;
  AObserver: TSqlObserver; const ATarget: TSqlObservationTarget;
  const APoolName: string): TSqlCommandSet;

function SqlConnectObserved(AConnector: TSqlConnector;
  const AOp: TSqlOperation; AObserver: TSqlObserver;
  const ATarget: TSqlObservationTarget): TSqlConnection;

function SqlCreateObservedPool(AConnector: TSqlConnector;
  const AOptions: TSqlPoolOptions; AObserver: TSqlObserver;
  const ATarget: TSqlObservationTarget;
  const APoolName: string): TSqlObservedPool;

type
  { Recording fixture for the parallel cards. Counts every callback,
    keeps the last payload of each kind, pairs each finished state with
    the state its start returned, and can return nil states on demand
    to prove completion still runs. Mutex-guarded so contention suites
    may record from several fibres. }
  TSqlRecordingObserver = class(TSqlObserver)
  private
    FMutex: TMutex;
    FReturnNilState: Boolean;
    FStarts: array of TSqlObservationStart;
    FResults: array of TSqlObservationResult;
    FStartStates: array of TSqlObserverState;
    FFinishStates: array of TSqlObserverState;
    FCursorStarts: array of TSqlObservationStart;
    FCursorResults: array of TSqlCursorResult;
    FCursorStates: array of TSqlObserverState;
    FPoolStates: array of TSqlPoolState;
    procedure AppendStart(const AStart: TSqlObservationStart;
      AState: TSqlObserverState);
    procedure AppendFinish(const AResult: TSqlObservationResult;
      AState: TSqlObserverState);
    procedure AppendCursor(const AQuery: TSqlObservationStart;
      const AResult: TSqlCursorResult;
      AQueryState: TSqlObserverState);
    procedure AppendPoolState(const AState: TSqlPoolState);
  public
    constructor Create(AReturnNilState: Boolean);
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
    function StartCount: Int;
    function FinishCount: Int;
    function CursorCount: Int;
    function PoolStateCount: Int;
    function LastStart: TSqlObservationStart;
    function LastResult: TSqlObservationResult;
    function LastCursorStart: TSqlObservationStart;
    function LastCursorResult: TSqlCursorResult;
    function LastPoolState: TSqlPoolState;
    function StartState(AIndex: Int): TSqlObserverState;
    function FinishState(AIndex: Int): TSqlObserverState;
    procedure Clear;
    property ReturnNilState: Boolean read FReturnNilState;
  end;

  { Throwing fixture for the parallel cards. Raises from every callback
    so suites can prove the SQL path still completes with the original
    result, error, transaction outcome and cancellation semantics. }
  TSqlThrowingObserver = class(TSqlObserver)
  public
    function OperationStarted(const AStart: TSqlObservationStart):
      TSqlObserverState; override;
    procedure OperationFinished(const AStart: TSqlObservationStart;
      const AResult: TSqlObservationResult;
      AState: TSqlObserverState); override;
    procedure CursorFinished(const AQuery: TSqlObservationStart;
      const AResult: TSqlCursorResult;
      AQueryState: TSqlObserverState); override;
    procedure PoolStateChanged(const AState: TSqlPoolState); override;
  end;

implementation

function SqlObservabilityContractRevision: Int;
begin
  Result := 1;
end;

function SqlObservationStart(AOperation: TSqlObservedOperation;
  const ATarget: TSqlObservationTarget;
  const APoolName, AOperationName: string;
  ABatchSize: Int): TSqlObservationStart;
begin
  Result.Operation := AOperation;
  Result.Target := ATarget;
  Result.PoolName := APoolName;
  Result.StartedNs := MonotonicNowNs();
  Result.OperationName := AOperationName;
  Result.BatchSize := ABatchSize;
end;

function SqlOkResult(ARowsAffected, AElapsedNs: Int64):
  TSqlObservationResult;
begin
  Result.Outcome := sooSucceeded;
  Result.ElapsedNs := AElapsedNs;
  Result.ErrorType := '';
  Result.SqlState := '';
  Result.OutcomeUnknown := False;
  Result.RowsAffected := ARowsAffected;
  Result.PoolWaitTimedOut := False;
end;

function SqlUnknownResult(AElapsedNs: Int64): TSqlObservationResult;
begin
  Result.Outcome := sooFailed;
  Result.ElapsedNs := AElapsedNs;
  Result.ErrorType := 'TSqlObservedScope';
  Result.SqlState := '';
  Result.OutcomeUnknown := True;
  Result.RowsAffected := -1;
  Result.PoolWaitTimedOut := False;
end;

function SqlBoundedErrorType(E: Exception): string;
begin
  if E = nil then
  begin
    Result := '';
    Exit;
  end;
  Result := E.ClassName;
  if Length(Result) > 64 then
    Result := Copy(Result, 0, 64);
end;

function IsSqlStateChar(C: Int): Boolean;
begin
  Result := ((C >= Ord('0')) and (C <= Ord('9'))) or
    ((C >= Ord('A')) and (C <= Ord('Z'))) or
    ((C >= Ord('a')) and (C <= Ord('z')));
end;

function SqlValidatedSqlState(const ASqlState: string): string;
var
  I: Int;
begin
  Result := '';
  if Length(ASqlState) <> 5 then
    Exit;
  for I := 0 to 4 do
    if not IsSqlStateChar(OrdAt(ASqlState, I)) then
      Exit;
  Result := ASqlState;
end;

function SqlErrorResult(E: Exception; AElapsedNs: Int64;
  APoolWaitTimedOut: Boolean): TSqlObservationResult;
begin
  Result.Outcome := sooFailed;
  if E is ESqlTimeoutError then
    Result.Outcome := sooTimedOut
  else if E is EFiberCancelled then
    Result.Outcome := sooCancelled;
  Result.ElapsedNs := AElapsedNs;
  Result.ErrorType := SqlBoundedErrorType(E);
  Result.SqlState := '';
  Result.OutcomeUnknown := E is ESqlUnknownOutcomeError;
  Result.RowsAffected := -1;
  Result.PoolWaitTimedOut := APoolWaitTimedOut;
  if E is ESqlError then
    Result.SqlState :=
      SqlValidatedSqlState(ESqlError(E).SqlState);
end;

function SqlEmitStart(AObserver: TSqlObserver;
  const AStart: TSqlObservationStart): TSqlObserverState;
begin
  Result := nil;
  try
    Result := AObserver.OperationStarted(AStart);
  except
    on E: Exception do
      Result := nil;
  end;
end;

procedure SqlEmitFinish(AObserver: TSqlObserver;
  const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult;
  AState: TSqlObserverState);
begin
  try
    AObserver.OperationFinished(AStart, AResult, AState);
  except
    on E: Exception do
      ;
  end;
end;

procedure SqlEmitCursor(AObserver: TSqlObserver;
  const AQuery: TSqlObservationStart;
  const AResult: TSqlCursorResult;
  AQueryState: TSqlObserverState);
begin
  try
    AObserver.CursorFinished(AQuery, AResult, AQueryState);
  except
    on E: Exception do
      ;
  end;
end;

procedure SqlEmitPoolState(AObserver: TSqlObserver;
  const AState: TSqlPoolState);
begin
  try
    AObserver.PoolStateChanged(AState);
  except
    on E: Exception do
      ;
  end;
end;

procedure FailObserved(const AOp, AMsg: string);
begin
  raise ESqlBindingError.Create(AMsg, 'blaise-sql', AOp, '', 0,
    sdUsable);
end;

{ TSqlObserver }

function TSqlObserver.OperationStarted(
  const AStart: TSqlObservationStart): TSqlObserverState;
begin
  Result := nil;
end;

procedure TSqlObserver.OperationFinished(
  const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult;
  AState: TSqlObserverState);
begin
end;

procedure TSqlObserver.CursorFinished(
  const AQuery: TSqlObservationStart;
  const AResult: TSqlCursorResult;
  AQueryState: TSqlObserverState);
begin
end;

procedure TSqlObserver.PoolStateChanged(const AState: TSqlPoolState);
begin
end;

{ TSqlObservedScope }

constructor TSqlObservedScope.Create(AObserver: TSqlObserver;
  const AStart: TSqlObservationStart);
begin
  inherited Create();
  if AObserver = nil then
  begin
    FailObserved('observe',
      'Observed scope requires a non-nil observer');
    Exit;
  end;
  FObserver := AObserver;
  FStart := AStart;
  FState := SqlEmitStart(AObserver, AStart);
  FFinished := False;
end;

destructor TSqlObservedScope.Destroy;
var
  Res: TSqlObservationResult;
begin
  if not FFinished then
  begin
    FFinished := True;
    Res := SqlUnknownResult(MonotonicNowNs() - FStart.StartedNs);
    if Res.ElapsedNs < 0 then
      Res.ElapsedNs := 0;
    SqlEmitFinish(FObserver, FStart, Res, FState);
  end;
  inherited Destroy();
end;

procedure TSqlObservedScope.Finish(
  const AResult: TSqlObservationResult);
begin
  if FFinished then
    Exit;
  FFinished := True;
  SqlEmitFinish(FObserver, FStart, AResult, FState);
end;

function TSqlObservedScope.Finished: Boolean;
begin
  Result := FFinished;
end;

function TSqlObservedScope.ObserverState: TSqlObserverState;
begin
  Result := FState;
end;

{ Base-typed routing for overload-group members. CreateCommandSet is
  first declared on TSqlCommands; a forward through a re-declaring
  subclass static type does not resolve on the pinned compiler, so
  every forward below routes through the base type. }
function BaseCommands(const DB: TSqlCommands): TSqlCommands;
begin
  Result := DB;
end;

{ TSqlObservedConnection }

constructor TSqlObservedConnection.Create(AConn: TSqlConnection;
  AObserver: TSqlObserver; const ATarget: TSqlObservationTarget);
begin
  inherited Create();
  FConn := nil;
  FObserver := nil;
  if AConn = nil then
  begin
    FailObserved('observe',
      'Observed connection requires a wrapped connection');
    Exit;
  end;
  if AObserver = nil then
  begin
    FailObserved('observe',
      'Observed connection requires a non-nil observer');
    Exit;
  end;
  FConn := AConn;
  FObserver := AObserver;
  FTarget := ATarget;
end;

destructor TSqlObservedConnection.Destroy;
begin
  if FConn <> nil then
    FConn.Free();
  inherited Destroy();
end;

function TSqlObservedConnection.Observer: TSqlObserver;
begin
  Result := FObserver;
end;

function TSqlObservedConnection.ObservationTarget: TSqlObservationTarget;
begin
  Result := FTarget;
end;

function TSqlObservedConnection.GetNamedVariablePattern:
  TSqlNamedVariablePattern;
begin
  Result := FConn.NamedVariablePattern;
end;

procedure TSqlObservedConnection.SetNamedVariablePattern(
  APattern: TSqlNamedVariablePattern);
begin
  FConn.NamedVariablePattern := APattern;
end;

function TSqlObservedConnection.BeginTransaction(
  const AOptions: TSqlTxOptions;
  const AOp: TSqlOperation): TSqlTransaction;
begin
  Result := FConn.BeginTransaction(AOptions, AOp);
end;

function TSqlObservedConnection.Capability(
  AFactory: TSqlCapabilityFactory): TSqlCapability;
begin
  Result := FConn.Capability(AFactory);
end;

function TSqlObservedConnection.CreateCommandSet: TSqlCommandSet;
begin
  Result := BaseCommands(FConn).CreateCommandSet();
end;

function TSqlObservedConnection.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
begin
  Result := BaseCommands(FConn).CreateCommandSet(ASavepointName);
end;

function TSqlObservedConnection.CreateCommandSet(
  const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
begin
  Result := BaseCommands(FConn).CreateCommandSet(ASavepointName, AOp);
end;

function TSqlObservedConnection.Prepare(
  const ASql: string): TSqlStatement;
begin
  Result := FConn.Prepare(ASql);
end;

function TSqlObservedConnection.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  Result := FConn.PrepareBatch(ASql);
end;

function TSqlObservedConnection.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result := FConn.Exec(ASql, AParams, AOp);
end;

function TSqlObservedConnection.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
begin
  Result := FConn.Query(ASql, AParams, AOp);
end;

procedure TSqlObservedConnection.Close;
begin
  FConn.Close();
end;

{ TSqlObservedPool }

constructor TSqlObservedPool.Create(APool: TSqlPool;
  AObserver: TSqlObserver; const ATarget: TSqlObservationTarget;
  const APoolName: string);
begin
  inherited Create();
  FPool := nil;
  FObserver := nil;
  if APool = nil then
  begin
    FailObserved('observe',
      'Observed pool requires a wrapped pool');
    Exit;
  end;
  if AObserver = nil then
  begin
    FailObserved('observe',
      'Observed pool requires a non-nil observer');
    Exit;
  end;
  FPool := APool;
  FObserver := AObserver;
  FTarget := ATarget;
  FPoolName := APoolName;
end;

destructor TSqlObservedPool.Destroy;
begin
  if FPool <> nil then
    FPool.Free();
  inherited Destroy();
end;

function TSqlObservedPool.Observer: TSqlObserver;
begin
  Result := FObserver;
end;

function TSqlObservedPool.ObservationTarget: TSqlObservationTarget;
begin
  Result := FTarget;
end;

function TSqlObservedPool.Options: TSqlPoolOptions;
begin
  Result := FPool.Options;
end;

function TSqlObservedPool.DefaultPattern: TSqlNamedVariablePattern;
begin
  Result := FPool.DefaultPattern();
end;

function TSqlObservedPool.Acquire(
  const AOp: TSqlOperation): TSqlConnection;
begin
  Result := FPool.Acquire(AOp);
end;

function TSqlObservedPool.CreateCommandSet: TSqlCommandSet;
begin
  Result := BaseCommands(FPool).CreateCommandSet();
end;

function TSqlObservedPool.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
begin
  Result := BaseCommands(FPool).CreateCommandSet(ASavepointName);
end;

function TSqlObservedPool.CreateCommandSet(
  const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
begin
  Result := BaseCommands(FPool).CreateCommandSet(ASavepointName, AOp);
end;

function TSqlObservedPool.Prepare(const ASql: string): TSqlStatement;
begin
  Result := FPool.Prepare(ASql);
end;

function TSqlObservedPool.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  Result := FPool.PrepareBatch(ASql);
end;

function TSqlObservedPool.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result := FPool.Exec(ASql, AParams, AOp);
end;

function TSqlObservedPool.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
begin
  Result := FPool.Query(ASql, AParams, AOp);
end;

function TSqlObservedPool.ActiveSessions: Int;
begin
  Result := FPool.ActiveSessions();
end;

function TSqlObservedPool.IdleSessions: Int;
begin
  Result := FPool.IdleSessions();
end;

function TSqlObservedPool.WaitingWaiters: Int;
begin
  Result := FPool.WaitingWaiters();
end;

procedure TSqlObservedPool.Close;
begin
  FPool.Close();
end;

function TSqlObservedPool.WaitDrained(
  const AOp: TSqlOperation): Boolean;
begin
  Result := FPool.WaitDrained(AOp);
end;

{ TSqlObservedCommandSet }

{ Sum the affected rows across the folded per-Add results; -1 when
  any position is unknown (including an empty unknown batch fold). }
function SumObservedRows(const ARes: TSqlCommandResults): Int64;
var
  I: Int;
begin
  Result := 0;
  for I := 0 to ARes.Count - 1 do
  begin
    if not ARes[I].HasRowsAffected then
    begin
      Result := -1;
      Exit;
    end;
    Result := Result + ARes[I].RowsAffected;
  end;
end;

constructor TSqlObservedCommandSet.Create(AInner: TSqlCommandSet;
  AObserver: TSqlObserver; const ATarget: TSqlObservationTarget;
  const APoolName: string);
begin
  inherited Create();
  FInner := nil;
  FObserver := nil;
  if AInner = nil then
  begin
    FailObserved('observe',
      'Observed command set requires a wrapped set');
    Exit;
  end;
  if AObserver = nil then
  begin
    FailObserved('observe',
      'Observed command set requires a non-nil observer');
    Exit;
  end;
  FInner := AInner;
  FObserver := AObserver;
  FTarget := ATarget;
  FPoolName := APoolName;
  FAdds := 0;
end;

destructor TSqlObservedCommandSet.Destroy;
begin
  if FInner <> nil then
    FInner.Free();
  inherited Destroy();
end;

function TSqlObservedCommandSet.Observer: TSqlObserver;
begin
  Result := FObserver;
end;

function TSqlObservedCommandSet.ObservationTarget:
  TSqlObservationTarget;
begin
  Result := FTarget;
end;

function TSqlObservedCommandSet.GetOutcome: TSqlCommandSetOutcome;
begin
  Result := FInner.GetOutcome();
end;

procedure TSqlObservedCommandSet.DoClose;
begin
  FInner.Close();
end;

procedure TSqlObservedCommandSet.Add(
  const AStatement: TSqlStatement);
begin
  FInner.Add(AStatement);
  FAdds := FAdds + 1;
end;

procedure TSqlObservedCommandSet.Add(const ABatch: TBatchStatement);
begin
  FInner.Add(ABatch);
  FAdds := FAdds + 1;
end;

{ One observed submission: start at submission, finish after the
  inner set's commit decision or recovery. The error mapping is
  forced to unknown-outcome when the set outcome is scoUnknown so a
  commit acknowledgement lost to cancellation (which still raises
  EFiberCancelled, not an unknown-outcome error) is never reported
  as merely cancelled or not-committed. }
function TSqlObservedCommandSet.RunObserved(
  const AOp: TSqlOperation; AHasOp: Boolean): TSqlCommandResults;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Elapsed: Int64;
  Res: TSqlObservationResult;
begin
  Result := nil;
  Start := SqlObservationStart(sooCommandSet, FTarget, FPoolName,
    '', FAdds);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      if AHasOp then
        Result := FInner.Exec(AOp)
      else
        Result := FInner.Exec();
    except
      on E: Exception do
      begin
        Elapsed := MonotonicNowNs() - Start.StartedNs;
        if Elapsed < 0 then
          Elapsed := 0;
        Res := SqlErrorResult(E, Elapsed, False);
        try
          if FInner.GetOutcome() = scoUnknown then
            Res.OutcomeUnknown := True;
        except
          on Q: Exception do
            ;
        end;
        Scope.Finish(Res);
        raise;
      end;
    end;
    Elapsed := MonotonicNowNs() - Start.StartedNs;
    if Elapsed < 0 then
      Elapsed := 0;
    Scope.Finish(SqlOkResult(SumObservedRows(Result), Elapsed));
  finally
    Scope.Free();
  end;
end;

function TSqlObservedCommandSet.Exec: TSqlCommandResults;
begin
  Result := RunObserved(SqlNoDeadline(), False);
end;

function TSqlObservedCommandSet.Exec(
  const AOp: TSqlOperation): TSqlCommandResults;
begin
  Result := RunObserved(AOp, True);
end;

function NewObservedCommandSet(AInner: TSqlCommandSet;
  AObserver: TSqlObserver; const ATarget: TSqlObservationTarget;
  const APoolName: string): TSqlCommandSet;
begin
  Result := TSqlObservedCommandSet.Create(AInner, AObserver, ATarget,
    APoolName);
end;

function SqlConnectObserved(AConnector: TSqlConnector;
  const AOp: TSqlOperation; AObserver: TSqlObserver;
  const ATarget: TSqlObservationTarget): TSqlConnection;
var
  Conn: TSqlConnection;
begin
  if AObserver = nil then
  begin
    FailObserved('observe',
      'SqlConnectObserved requires a non-nil observer');
    Exit;
  end;
  Conn := SqlConnect(AConnector, AOp);
  Result := TSqlObservedConnection.Create(Conn, AObserver, ATarget);
end;

function SqlCreateObservedPool(AConnector: TSqlConnector;
  const AOptions: TSqlPoolOptions; AObserver: TSqlObserver;
  const ATarget: TSqlObservationTarget;
  const APoolName: string): TSqlObservedPool;
var
  Pool: TSqlPool;
begin
  if AObserver = nil then
  begin
    FailObserved('observe',
      'SqlCreateObservedPool requires a non-nil observer');
    Exit;
  end;
  Pool := TSqlPool.Create(AConnector, AOptions);
  Result := TSqlObservedPool.Create(Pool, AObserver, ATarget, APoolName);
end;

{ TSqlRecordingObserver }

constructor TSqlRecordingObserver.Create(AReturnNilState: Boolean);
begin
  inherited Create();
  FMutex := TMutex.Create();
  FReturnNilState := AReturnNilState;
end;

destructor TSqlRecordingObserver.Destroy;
begin
  if FMutex <> nil then
    FMutex.Free();
  inherited Destroy();
end;

procedure TSqlRecordingObserver.AppendStart(
  const AStart: TSqlObservationStart; AState: TSqlObserverState);
begin
  FMutex.Lock();
  try
    SetLength(FStarts, Length(FStarts) + 1);
    FStarts[High(FStarts)] := AStart;
    SetLength(FStartStates, Length(FStartStates) + 1);
    FStartStates[High(FStartStates)] := AState;
  finally
    FMutex.Unlock();
  end;
end;

procedure TSqlRecordingObserver.AppendFinish(
  const AResult: TSqlObservationResult; AState: TSqlObserverState);
begin
  FMutex.Lock();
  try
    SetLength(FResults, Length(FResults) + 1);
    FResults[High(FResults)] := AResult;
    SetLength(FFinishStates, Length(FFinishStates) + 1);
    FFinishStates[High(FFinishStates)] := AState;
  finally
    FMutex.Unlock();
  end;
end;

procedure TSqlRecordingObserver.AppendCursor(
  const AQuery: TSqlObservationStart;
  const AResult: TSqlCursorResult; AQueryState: TSqlObserverState);
begin
  FMutex.Lock();
  try
    SetLength(FCursorStarts, Length(FCursorStarts) + 1);
    FCursorStarts[High(FCursorStarts)] := AQuery;
    SetLength(FCursorResults, Length(FCursorResults) + 1);
    FCursorResults[High(FCursorResults)] := AResult;
    SetLength(FCursorStates, Length(FCursorStates) + 1);
    FCursorStates[High(FCursorStates)] := AQueryState;
  finally
    FMutex.Unlock();
  end;
end;

procedure TSqlRecordingObserver.AppendPoolState(const AState: TSqlPoolState);
begin
  FMutex.Lock();
  try
    SetLength(FPoolStates, Length(FPoolStates) + 1);
    FPoolStates[High(FPoolStates)] := AState;
  finally
    FMutex.Unlock();
  end;
end;

function TSqlRecordingObserver.OperationStarted(
  const AStart: TSqlObservationStart): TSqlObserverState;
begin
  if FReturnNilState then
    Result := nil
  else
    Result := TSqlObserverState.Create();
  AppendStart(AStart, Result);
end;

procedure TSqlRecordingObserver.OperationFinished(
  const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult;
  AState: TSqlObserverState);
begin
  AppendFinish(AResult, AState);
end;

procedure TSqlRecordingObserver.CursorFinished(
  const AQuery: TSqlObservationStart;
  const AResult: TSqlCursorResult;
  AQueryState: TSqlObserverState);
begin
  AppendCursor(AQuery, AResult, AQueryState);
end;

procedure TSqlRecordingObserver.PoolStateChanged(
  const AState: TSqlPoolState);
begin
  AppendPoolState(AState);
end;

function TSqlRecordingObserver.StartCount: Int;
begin
  FMutex.Lock();
  try
    Result := Length(FStarts);
  finally
    FMutex.Unlock();
  end;
end;

function TSqlRecordingObserver.FinishCount: Int;
begin
  FMutex.Lock();
  try
    Result := Length(FResults);
  finally
    FMutex.Unlock();
  end;
end;

function TSqlRecordingObserver.CursorCount: Int;
begin
  FMutex.Lock();
  try
    Result := Length(FCursorResults);
  finally
    FMutex.Unlock();
  end;
end;

function TSqlRecordingObserver.PoolStateCount: Int;
begin
  FMutex.Lock();
  try
    Result := Length(FPoolStates);
  finally
    FMutex.Unlock();
  end;
end;

function TSqlRecordingObserver.LastStart: TSqlObservationStart;
begin
  FMutex.Lock();
  try
    if Length(FStarts) = 0 then
    begin
      Result.Operation := sooConnect;
      Result.PoolName := '';
      Result.StartedNs := 0;
      Result.OperationName := '';
      Result.BatchSize := 0;
    end
    else
      Result := FStarts[High(FStarts)];
  finally
    FMutex.Unlock();
  end;
end;

function TSqlRecordingObserver.LastResult: TSqlObservationResult;
begin
  FMutex.Lock();
  try
    if Length(FResults) = 0 then
      Result := SqlUnknownResult(0)
    else
      Result := FResults[High(FResults)];
  finally
    FMutex.Unlock();
  end;
end;

function TSqlRecordingObserver.LastCursorStart: TSqlObservationStart;
begin
  FMutex.Lock();
  try
    if Length(FCursorStarts) = 0 then
    begin
      Result.Operation := sooQuery;
      Result.PoolName := '';
      Result.StartedNs := 0;
      Result.OperationName := '';
      Result.BatchSize := 0;
    end
    else
      Result := FCursorStarts[High(FCursorStarts)];
  finally
    FMutex.Unlock();
  end;
end;

function TSqlRecordingObserver.LastCursorResult: TSqlCursorResult;
begin
  FMutex.Lock();
  try
    if Length(FCursorResults) = 0 then
    begin
      Result.Completion := SqlUnknownResult(0);
      Result.RowsDelivered := 0;
      Result.FullyConsumed := False;
    end
    else
      Result := FCursorResults[High(FCursorResults)];
  finally
    FMutex.Unlock();
  end;
end;

function TSqlRecordingObserver.LastPoolState: TSqlPoolState;
begin
  FMutex.Lock();
  try
    if Length(FPoolStates) = 0 then
    begin
      Result.PoolName := '';
      Result.PoolId := 0;
      Result.Revision := 0;
      Result.MaxSessions := 0;
      Result.IdleSessions := 0;
      Result.UsedSessions := 0;
      Result.PendingRequests := 0;
      Result.Drained := False;
    end
    else
      Result := FPoolStates[High(FPoolStates)];
  finally
    FMutex.Unlock();
  end;
end;

function TSqlRecordingObserver.StartState(AIndex: Int): TSqlObserverState;
begin
  FMutex.Lock();
  try
    if (AIndex < 0) or (AIndex >= Length(FStartStates)) then
    begin
      FailObserved('observe', 'Recording start index out of range: ' +
        IntToStr(AIndex));
      Exit;
    end;
    Result := FStartStates[AIndex];
  finally
    FMutex.Unlock();
  end;
end;

function TSqlRecordingObserver.FinishState(
  AIndex: Int): TSqlObserverState;
begin
  FMutex.Lock();
  try
    if (AIndex < 0) or (AIndex >= Length(FFinishStates)) then
    begin
      FailObserved('observe', 'Recording finish index out of range: ' +
        IntToStr(AIndex));
      Exit;
    end;
    Result := FFinishStates[AIndex];
  finally
    FMutex.Unlock();
  end;
end;

procedure TSqlRecordingObserver.Clear;
begin
  FMutex.Lock();
  try
    SetLength(FStarts, 0);
    SetLength(FResults, 0);
    SetLength(FStartStates, 0);
    SetLength(FFinishStates, 0);
    SetLength(FCursorStarts, 0);
    SetLength(FCursorResults, 0);
    SetLength(FCursorStates, 0);
    SetLength(FPoolStates, 0);
  finally
    FMutex.Unlock();
  end;
end;

{ TSqlThrowingObserver }

procedure FailThrowing(const ACallback: string);
begin
  raise ESqlStateError.Create(
    'Throwing observer rejects callback ' + ACallback,
    'blaise-sql', 'observe', '', 0, sdUsable);
end;

function TSqlThrowingObserver.OperationStarted(
  const AStart: TSqlObservationStart): TSqlObserverState;
begin
  Result := nil;
  FailThrowing('OperationStarted');
end;

procedure TSqlThrowingObserver.OperationFinished(
  const AStart: TSqlObservationStart;
  const AResult: TSqlObservationResult;
  AState: TSqlObserverState);
begin
  FailThrowing('OperationFinished');
end;

procedure TSqlThrowingObserver.CursorFinished(
  const AQuery: TSqlObservationStart;
  const AResult: TSqlCursorResult;
  AQueryState: TSqlObserverState);
begin
  FailThrowing('CursorFinished');
end;

procedure TSqlThrowingObserver.PoolStateChanged(
  const AState: TSqlPoolState);
begin
  FailThrowing('PoolStateChanged');
end;

end.
