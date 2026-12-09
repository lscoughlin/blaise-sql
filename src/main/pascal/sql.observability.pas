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

  Staged wiring:
  - POST-O2 (landed): event emission on the observed direct
    connection, its statements, batches and transactions, plus the
    shared observed cursor handoff in this unit (SqlWrapObservedRowSet).
    The observed CreateCommandSet overrides still forward to the
    retained ordinary handle; POST-O4 replaces those one-liners with
    its factory call.
  - POST-O3 adds pool state snapshots, checkout inheritance and the
    observed pooled-query path on top of the O2 handoff.
  - POST-O4 owns the observed command-set factory in this unit; the
    CreateCommandSet overrides already route through the base-typed
    receiver so the O4 factory can land without touching ordinary
    units.
  The dispatch helper below is fully live and is what O2..O4 drive.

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
  async.fibers, async.mutex, Sql.Client, Sql.Core, Sql.Driver, Sql.Pool,
  Sql.Types, SysUtils;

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

{ Operation-name allowlist (owned by POST-O2, confirm the labels with
  POST-O5). Returns the uppercase leading SQL verb when it
  unambiguously names the operation (SELECT, INSERT, UPDATE, DELETE,
  MERGE) and the empty string otherwise. WITH, bare VALUES/TABLE,
  parenthesised heads and leading comments stay empty: the text alone
  cannot name them. Batch entries name the batch only when every entry
  agrees; pass the empty string for mixed batches. }
function SqlObservedOperationName(const ASql: string): string;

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

  { Shared observed cursor handoff (owned by POST-O2, binding on
    POST-O3). Wraps the ordinary row set returned by an observed query
    path so the cursor sends one terminal event: at clean EOF
    (FullyConsumed True), at explicit early close or destruction
    (abandoned, FullyConsumed False), or at a terminal fetch, decode or
    finish failure (the mapped error, FullyConsumed False). Cursor
    duration runs from this handoff, not from the query start. The
    query state is retained until that terminal callback. An already
    observed row set passes through unwrapped so a path can never emit
    twice. POST-O3 calls this from the observed pooled-query path. }
function SqlWrapObservedRowSet(AObserver: TSqlObserver;
  const AQuery: TSqlObservationStart; AQueryState: TSqlObserverState;
  ARowSet: TSqlRowSet): TSqlRowSet;

type
  { Observed row set over one ordinary row set. Forwards columns and
    single-pass iteration; the observing enumerator counts delivered
    rows and the set fires the single terminal cursor event. After the
    terminal event late fetches still run the ordinary path (a closed
    set stays quiet, a retired checkout still raises) without emitting
    again. Destruction of an unsettled set closes the ordinary handle
    (preserving abandonment cleanup) and then fires the terminal. }
  TSqlObservedRowSet = class(TSqlRowSet)
  private
    FInner: TSqlRowSet;
    FObserver: TSqlObserver;
    FQuery: TSqlObservationStart;
    FQueryState: TSqlObserverState;
    FHandoffNs: Int64;
    FDelivered: Int64;
    FTerminal: Boolean;
    procedure FireTerminal(AFullyConsumed: Boolean;
      const ACompletion: TSqlObservationResult);
  public
    constructor Create(AInner: TSqlRowSet; AObserver: TSqlObserver;
      const AQuery: TSqlObservationStart;
      AQueryState: TSqlObserverState; AHandoffNs: Int64);
    destructor Destroy; override;
    function GetColumns: TSqlColumnArray; override;
    procedure DoClose; override;
    function GetEnumerator: TSqlRowEnumerator; override;
    function ColumnCount: Int; override;
    function Column(AIndex: Int): TSqlColumn; override;
  end;

  { Observing enumerator over one ordinary enumerator. Each successful
    MoveNext hands the ordinary row through untouched and counts it;
    clean EOF, a raising fetch/decode/finish, and the set's close or
    destruction each resolve to the set's single terminal event. }
  TSqlObservedRowEnumerator = class(TSqlRowEnumerator)
  private
    FSet: TSqlObservedRowSet;
    FInner: TSqlRowEnumerator;
    FDone: Boolean;
  public
    constructor Create(ASet: TSqlObservedRowSet;
      AInner: TSqlRowEnumerator);
    destructor Destroy; override;
    function MoveNext: Boolean; override;
    function GetCurrent: TSqlRow; override;
  end;

  { Observed statement over one ordinary statement. Binding uses the
    inherited store (in-memory binds emit zero events); each Exec or
    Query replays that store into the ordinary handle and runs the
    ordinary call inside one observed scope, so prepared execution
    reports exactly like the equivalent one-shot. }
  TSqlObservedStatement = class(TSqlStatement)
  private
    FStmt: TSqlStatement;
    FObserver: TSqlObserver;
    FTarget: TSqlObservationTarget;
    FSql: string;
    procedure SyncBindings;
    function RunExec(const AOp: TSqlOperation): TSqlCommandResult;
    function RunQuery(const AOp: TSqlOperation): TSqlRowSet;
  public
    constructor Create(AStmt: TSqlStatement; AObserver: TSqlObserver;
      const ATarget: TSqlObservationTarget; const ASql: string;
      APattern: TSqlNamedVariablePattern);
    destructor Destroy; override;
    function Query: TSqlRowSet; overload; override;
    function Query(const AOp: TSqlOperation): TSqlRowSet; overload;
      override;
    function Exec: TSqlCommandResult; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResult; overload;
      override;
  end;

  { Observed batch over one ordinary batch. AddBatch and the queue use
    the inherited store (zero events); Exec detaches the wrapper queue,
    replays every entry into the ordinary batch and runs the whole
    logical batch — scalar fallback or native dispatch alike — inside
    one observed scope carrying the entry count. }
  TSqlObservedBatch = class(TBatchStatement)
  private
    FBatch: TBatchStatement;
    FObserver: TSqlObserver;
    FTarget: TSqlObservationTarget;
    FSql: string;
    function RunBatch(const AOp: TSqlOperation): TSqlCommandResults;
  public
    constructor Create(ABatch: TBatchStatement; AObserver: TSqlObserver;
      const ATarget: TSqlObservationTarget; const ASql: string;
      APattern: TSqlNamedVariablePattern);
    destructor Destroy; override;
    function Exec: TSqlCommandResults; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResults; overload;
      override;
  end;

  { Observed transaction over one ordinary transaction. Reports begin
    (from the owning connection), commit and rollback through their own
    operation kinds; Exec, Query and preparation run the observed
    statement paths above. A commit cancelled after the wire send (or a
    lost acknowledgement) still reports OutcomeUnknown: the ordinary
    handle reaches stUnknown and the observed finish follows it. }
  TSqlObservedTransaction = class(TSqlTransaction)
  private
    FTx: TSqlTransaction;
    FObserver: TSqlObserver;
    FTarget: TSqlObservationTarget;
  public
    constructor Create(ATx: TSqlTransaction; AObserver: TSqlObserver;
      const ATarget: TSqlObservationTarget);
    destructor Destroy; override;
  protected
    function GetNamedVariablePattern: TSqlNamedVariablePattern;
      override;
    function GetState: TSqlTxState; override;
  public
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
    function Capability(
      AFactory: TSqlCapabilityFactory): TSqlCapability; override;
    procedure Commit(const AOp: TSqlOperation); override;
    procedure Rollback(const AOp: TSqlOperation); override;
    procedure Close; override;
  end;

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

function IsOpNameLetter(C: Int): Boolean;
begin
  Result := ((C >= Ord('A')) and (C <= Ord('Z'))) or
    ((C >= Ord('a')) and (C <= Ord('z')));
end;

function SqlObservedOperationName(const ASql: string): string;
var
  I, N, First: Int;
  Word: string;
begin
  Result := '';
  N := Length(ASql);
  I := 0;
  while (I < N) and (OrdAt(ASql, I) <= 32) do
    I := I + 1;
  First := I;
  while (I < N) and IsOpNameLetter(OrdAt(ASql, I)) do
    I := I + 1;
  if I = First then
    Exit;
  Word := UpperCase(Copy(ASql, First, I - First));
  if (Word = 'SELECT') or (Word = 'INSERT') or (Word = 'UPDATE') or
    (Word = 'DELETE') or (Word = 'MERGE') then
    Result := Word;
end;

{ Elapsed nanoseconds since AStartNs, never negative. }
function ElapsedSince(AStartNs: Int64): Int64;
begin
  Result := MonotonicNowNs() - AStartNs;
  if Result < 0 then
    Result := 0;
end;

{ Affected-row count for a successful execution: the driver count when
  known, -1 when unavailable. }
function ObservedRows(const AResult: TSqlCommandResult): Int64;
begin
  if AResult.HasRowsAffected then
    Result := AResult.RowsAffected
  else
    Result := Int64(-1);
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
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Tx: TSqlTransaction;
begin
  Start := SqlObservationStart(sooBeginTransaction, FTarget, '', '', 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      Tx := FConn.BeginTransaction(AOptions, AOp);
      Scope.Finish(SqlOkResult(-1, ElapsedSince(Start.StartedNs)));
      Result := TSqlObservedTransaction.Create(Tx, FObserver, FTarget);
    except
      on E: Exception do
      begin
        Scope.Finish(SqlErrorResult(E, ElapsedSince(Start.StartedNs),
          False));
        raise;
      end;
    end;
  finally
    Scope.Free();
  end;
end;

function TSqlObservedConnection.Capability(
  AFactory: TSqlCapabilityFactory): TSqlCapability;
begin
  Result := FConn.Capability(AFactory);
end;

{ POST-O4 hook: these overrides call the O4 command-set factory with
  the retained ordinary owner handle once it lands. Until then they
  forward to the ordinary owner, preserving behavior. }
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
  { In-memory preparation emits zero events; the observed wrapper
    reports each later Exec or Query like the equivalent one-shot. }
  Result := TSqlObservedStatement.Create(FConn.Prepare(ASql), FObserver,
    FTarget, ASql, FConn.NamedVariablePattern);
end;

function TSqlObservedConnection.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  { Queueing emits zero events; the observed wrapper reports the whole
    logical batch on Exec. }
  Result := TSqlObservedBatch.Create(FConn.PrepareBatch(ASql), FObserver,
    FTarget, ASql, FConn.NamedVariablePattern);
end;

function TSqlObservedConnection.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
begin
  Start := SqlObservationStart(sooExec, FTarget, '',
    SqlObservedOperationName(ASql), 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      Result := FConn.Exec(ASql, AParams, AOp);
      Scope.Finish(SqlOkResult(ObservedRows(Result),
        ElapsedSince(Start.StartedNs)));
    except
      on E: Exception do
      begin
        Scope.Finish(SqlErrorResult(E, ElapsedSince(Start.StartedNs),
          False));
        raise;
      end;
    end;
  finally
    Scope.Free();
  end;
end;

function TSqlObservedConnection.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Rows: TSqlRowSet;
begin
  Start := SqlObservationStart(sooQuery, FTarget, '',
    SqlObservedOperationName(ASql), 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      Rows := FConn.Query(ASql, AParams, AOp);
      { The query finish runs at handoff with no delivered rows yet;
        the cursor reports separately through SqlWrapObservedRowSet. }
      Scope.Finish(SqlOkResult(-1, ElapsedSince(Start.StartedNs)));
      Result := SqlWrapObservedRowSet(FObserver, Start,
        Scope.ObserverState(), Rows);
    except
      on E: Exception do
      begin
        Scope.Finish(SqlErrorResult(E, ElapsedSince(Start.StartedNs),
          False));
        raise;
      end;
    end;
  finally
    Scope.Free();
  end;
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

function SqlConnectObserved(AConnector: TSqlConnector;
  const AOp: TSqlOperation; AObserver: TSqlObserver;
  const ATarget: TSqlObservationTarget): TSqlConnection;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Conn: TSqlConnection;
begin
  if AObserver = nil then
  begin
    FailObserved('observe',
      'SqlConnectObserved requires a non-nil observer');
    Exit;
  end;
  Start := SqlObservationStart(sooConnect, ATarget, '', '', 0);
  Scope := TSqlObservedScope.Create(AObserver, Start);
  try
    try
      Conn := SqlConnect(AConnector, AOp);
      Scope.Finish(SqlOkResult(-1, ElapsedSince(Start.StartedNs)));
      Result := TSqlObservedConnection.Create(Conn, AObserver, ATarget);
    except
      on E: Exception do
      begin
        Scope.Finish(SqlErrorResult(E, ElapsedSince(Start.StartedNs),
          False));
        raise;
      end;
    end;
  finally
    Scope.Free();
  end;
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

{ TSqlObservedRowSet }

constructor TSqlObservedRowSet.Create(AInner: TSqlRowSet;
  AObserver: TSqlObserver; const AQuery: TSqlObservationStart;
  AQueryState: TSqlObserverState; AHandoffNs: Int64);
begin
  inherited Create();
  FInner := nil;
  FObserver := nil;
  if AInner = nil then
  begin
    FailObserved('observe',
      'Observed row set requires a wrapped row set');
    Exit;
  end;
  if AObserver = nil then
  begin
    FailObserved('observe',
      'Observed row set requires a non-nil observer');
    Exit;
  end;
  FInner := AInner;
  FObserver := AObserver;
  FQuery := AQuery;
  FQueryState := AQueryState;
  FHandoffNs := AHandoffNs;
  FDelivered := 0;
  FTerminal := False;
end;

destructor TSqlObservedRowSet.Destroy;
var
  Res: TSqlObservationResult;
begin
  try
    if not FTerminal then
    begin
      try
        FInner.Close();
      except
        on E: Exception do
        begin
        end;
      end;
      Res := SqlOkResult(-1, ElapsedSince(FHandoffNs));
      FireTerminal(False, Res);
    end;
  except
    on E: Exception do
    begin
    end;
  end;
  try
    FInner.Free();
  except
    on E: Exception do
    begin
    end;
  end;
  inherited Destroy();
end;

procedure TSqlObservedRowSet.FireTerminal(AFullyConsumed: Boolean;
  const ACompletion: TSqlObservationResult);
var
  Res: TSqlCursorResult;
begin
  if FTerminal then
    Exit;
  FTerminal := True;
  Res.Completion := ACompletion;
  Res.RowsDelivered := FDelivered;
  Res.FullyConsumed := AFullyConsumed;
  SqlEmitCursor(FObserver, FQuery, Res, FQueryState);
end;

function TSqlObservedRowSet.GetColumns: TSqlColumnArray;
begin
  Result := FInner.Columns;
end;

procedure TSqlObservedRowSet.DoClose;
begin
  { The state transition (ordinary close) runs first; the terminal
    reports after it. TSqlRowSet.Close calls this exactly once per
    close and the destructor path is guarded by FTerminal. }
  FInner.Close();
  FireTerminal(False, SqlOkResult(-1, ElapsedSince(FHandoffNs)));
end;

function TSqlObservedRowSet.GetEnumerator: TSqlRowEnumerator;
begin
  Result := TSqlObservedRowEnumerator.Create(Self,
    FInner.GetEnumerator());
end;

function TSqlObservedRowSet.ColumnCount: Int;
begin
  Result := FInner.ColumnCount();
end;

function TSqlObservedRowSet.Column(AIndex: Int): TSqlColumn;
begin
  Result := FInner.Column(AIndex);
end;

{ TSqlObservedRowEnumerator }

constructor TSqlObservedRowEnumerator.Create(ASet: TSqlObservedRowSet;
  AInner: TSqlRowEnumerator);
begin
  inherited Create();
  FSet := nil;
  FInner := nil;
  if ASet = nil then
  begin
    FailObserved('observe',
      'Observed enumerator requires a row set');
    Exit;
  end;
  if AInner = nil then
  begin
    FailObserved('observe',
      'Observed enumerator requires a wrapped enumerator');
    Exit;
  end;
  FSet := ASet;
  FInner := AInner;
  FDone := False;
end;

destructor TSqlObservedRowEnumerator.Destroy;
begin
  try
    FInner.Free();
  except
    on E: Exception do
    begin
    end;
  end;
  inherited Destroy();
end;

function TSqlObservedRowEnumerator.MoveNext: Boolean;
var
  Res: TSqlObservationResult;
begin
  if FDone then
  begin
    { After the terminal event the ordinary path still decides: a
      closed set stays quiet, a retired checkout still raises. }
    Result := FInner.MoveNext();
    Exit;
  end;
  try
    Result := FInner.MoveNext();
  except
    on E: Exception do
    begin
      { Terminal fetch, decode or finish failure: report the mapped
        error, keep the original exception for the caller. }
      FDone := True;
      Res := SqlErrorResult(E, ElapsedSince(FSet.FHandoffNs), False);
      FSet.FireTerminal(False, Res);
      raise;
    end;
  end;
  if Result then
    FSet.FDelivered := FSet.FDelivered + 1
  else
  begin
    FDone := True;
    FSet.FireTerminal(True,
      SqlOkResult(-1, ElapsedSince(FSet.FHandoffNs)));
  end;
end;

function TSqlObservedRowEnumerator.GetCurrent: TSqlRow;
begin
  Result := FInner.GetCurrent();
end;

function SqlWrapObservedRowSet(AObserver: TSqlObserver;
  const AQuery: TSqlObservationStart; AQueryState: TSqlObserverState;
  ARowSet: TSqlRowSet): TSqlRowSet;
begin
  if AObserver = nil then
  begin
    FailObserved('observe',
      'Observed cursor handoff requires a non-nil observer');
    Exit;
  end;
  if ARowSet = nil then
  begin
    FailObserved('observe',
      'Observed cursor handoff requires a row set');
    Exit;
  end;
  if ARowSet is TSqlObservedRowSet then
  begin
    Result := ARowSet;
    Exit;
  end;
  Result := TSqlObservedRowSet.Create(ARowSet, AObserver, AQuery,
    AQueryState, MonotonicNowNs());
end;

{ TSqlObservedStatement }

constructor TSqlObservedStatement.Create(AStmt: TSqlStatement;
  AObserver: TSqlObserver; const ATarget: TSqlObservationTarget;
  const ASql: string; APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FStmt := nil;
  FObserver := nil;
  if AStmt = nil then
  begin
    FailObserved('observe',
      'Observed statement requires a wrapped statement');
    Exit;
  end;
  if AObserver = nil then
  begin
    FailObserved('observe',
      'Observed statement requires a non-nil observer');
    Exit;
  end;
  { The wrapper keeps its own binding store through the inherited
    binder: capture the checkout pattern at preparation so the batch
    preflight lexes markers exactly like the ordinary handle. The
    store carries no owner: replay moves every entry into the ordinary
    handle at execution. }
  InitBindings(nil, ASql, APattern);
  FStmt := AStmt;
  FObserver := AObserver;
  FTarget := ATarget;
  FSql := ASql;
end;

destructor TSqlObservedStatement.Destroy;
begin
  try
    FStmt.Free();
  except
    on E: Exception do
    begin
    end;
  end;
  inherited Destroy();
end;

procedure TSqlObservedStatement.SyncBindings;
var
  Snap: TSqlStatementSnapshot;
  I: Int;
begin
  Snap := Snapshot();
  for I := 0 to High(Snap.Bindings) do
  begin
    if Snap.Bindings[I].IsPositional then
      FStmt.Bind(Snap.Bindings[I].Position, Snap.Bindings[I].Value)
    else
      FStmt.Bind(Snap.Bindings[I].Name, Snap.Bindings[I].Value);
  end;
end;

function TSqlObservedStatement.RunExec(
  const AOp: TSqlOperation): TSqlCommandResult;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
begin
  Start := SqlObservationStart(sooExec, FTarget, '',
    SqlObservedOperationName(FSql), 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      SyncBindings();
      Result := FStmt.Exec(AOp);
      Scope.Finish(SqlOkResult(ObservedRows(Result),
        ElapsedSince(Start.StartedNs)));
    except
      on E: Exception do
      begin
        Scope.Finish(SqlErrorResult(E, ElapsedSince(Start.StartedNs),
          False));
        raise;
      end;
    end;
  finally
    Scope.Free();
  end;
end;

function TSqlObservedStatement.RunQuery(
  const AOp: TSqlOperation): TSqlRowSet;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Rows: TSqlRowSet;
begin
  Start := SqlObservationStart(sooQuery, FTarget, '',
    SqlObservedOperationName(FSql), 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      SyncBindings();
      Rows := FStmt.Query(AOp);
      Scope.Finish(SqlOkResult(-1, ElapsedSince(Start.StartedNs)));
      Result := SqlWrapObservedRowSet(FObserver, Start,
        Scope.ObserverState(), Rows);
    except
      on E: Exception do
      begin
        Scope.Finish(SqlErrorResult(E, ElapsedSince(Start.StartedNs),
          False));
        raise;
      end;
    end;
  finally
    Scope.Free();
  end;
end;

function TSqlObservedStatement.Query: TSqlRowSet;
begin
  Result := RunQuery(SqlNoDeadline());
end;

function TSqlObservedStatement.Query(
  const AOp: TSqlOperation): TSqlRowSet;
begin
  Result := RunQuery(AOp);
end;

function TSqlObservedStatement.Exec: TSqlCommandResult;
begin
  Result := RunExec(SqlNoDeadline());
end;

function TSqlObservedStatement.Exec(
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result := RunExec(AOp);
end;

{ TSqlObservedBatch }

constructor TSqlObservedBatch.Create(ABatch: TBatchStatement;
  AObserver: TSqlObserver; const ATarget: TSqlObservationTarget;
  const ASql: string; APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FBatch := nil;
  FObserver := nil;
  if ABatch = nil then
  begin
    FailObserved('observe',
      'Observed batch requires a wrapped batch');
    Exit;
  end;
  if AObserver = nil then
  begin
    FailObserved('observe',
      'Observed batch requires a non-nil observer');
    Exit;
  end;
  InitBindings(nil, ASql, APattern);
  FBatch := ABatch;
  FObserver := AObserver;
  FTarget := ATarget;
  FSql := ASql;
end;

destructor TSqlObservedBatch.Destroy;
begin
  try
    FBatch.Free();
  except
    on E: Exception do
    begin
    end;
  end;
  inherited Destroy();
end;

function TSqlObservedBatch.RunBatch(
  const AOp: TSqlOperation): TSqlCommandResults;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Entries: TSqlStatementSnapshotArray;
  I, J: Int;
  OpName: string;
begin
  { Name the batch from the intact queue, then open the scope so even
    a preflight rejection reports one start/finish pair. Preflight runs
    over the intact queue (zero sends, entries kept for retry),
    mirroring the ordinary batch contract; only then consume the queue
    so a submission can never replay. }
  if QueuedCount() > 0 then
  begin
    OpName := SqlObservedOperationName(QueuedEntry(0).Sql);
    for I := 1 to QueuedCount() - 1 do
      if SqlObservedOperationName(QueuedEntry(I).Sql) <> OpName then
        OpName := '';
  end
  else
    OpName := '';
  Start := SqlObservationStart(sooBatch, FTarget, '', OpName,
    QueuedCount());
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      for I := 0 to QueuedCount() - 1 do
        SqlValidateEntryPure(QueuedEntry(I));
      Entries := DetachQueue();
      for I := 0 to High(Entries) do
      begin
        for J := 0 to High(Entries[I].Bindings) do
        begin
          if Entries[I].Bindings[J].IsPositional then
            FBatch.Bind(Entries[I].Bindings[J].Position,
              Entries[I].Bindings[J].Value)
          else
            FBatch.Bind(Entries[I].Bindings[J].Name,
              Entries[I].Bindings[J].Value);
        end;
        FBatch.AddBatch();
      end;
      Result := FBatch.Exec(AOp);
      Scope.Finish(SqlOkResult(-1, ElapsedSince(Start.StartedNs)));
    except
      on E: Exception do
      begin
        Scope.Finish(SqlErrorResult(E, ElapsedSince(Start.StartedNs),
          False));
        raise;
      end;
    end;
  finally
    Scope.Free();
  end;
end;

function TSqlObservedBatch.Exec: TSqlCommandResults;
begin
  Result := RunBatch(SqlNoDeadline());
end;

function TSqlObservedBatch.Exec(
  const AOp: TSqlOperation): TSqlCommandResults;
begin
  Result := RunBatch(AOp);
end;

{ TSqlObservedTransaction }

constructor TSqlObservedTransaction.Create(ATx: TSqlTransaction;
  AObserver: TSqlObserver; const ATarget: TSqlObservationTarget);
begin
  inherited Create();
  FTx := nil;
  FObserver := nil;
  if ATx = nil then
  begin
    FailObserved('observe',
      'Observed transaction requires a wrapped transaction');
    Exit;
  end;
  if AObserver = nil then
  begin
    FailObserved('observe',
      'Observed transaction requires a non-nil observer');
    Exit;
  end;
  FTx := ATx;
  FObserver := AObserver;
  FTarget := ATarget;
end;

destructor TSqlObservedTransaction.Destroy;
begin
  try
    FTx.Free();
  except
    on E: Exception do
    begin
    end;
  end;
  inherited Destroy();
end;

function TSqlObservedTransaction.GetNamedVariablePattern:
  TSqlNamedVariablePattern;
begin
  Result := FTx.NamedVariablePattern;
end;

function TSqlObservedTransaction.GetState: TSqlTxState;
begin
  Result := FTx.State;
end;

function TSqlObservedTransaction.CreateCommandSet: TSqlCommandSet;
begin
  { POST-O4 hook: call the O4 factory with the retained ordinary owner
    handle once it lands; until then forward, preserving behavior. }
  Result := BaseCommands(FTx).CreateCommandSet();
end;

function TSqlObservedTransaction.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
begin
  Result := BaseCommands(FTx).CreateCommandSet(ASavepointName);
end;

function TSqlObservedTransaction.CreateCommandSet(
  const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
begin
  Result := BaseCommands(FTx).CreateCommandSet(ASavepointName, AOp);
end;

function TSqlObservedTransaction.Prepare(
  const ASql: string): TSqlStatement;
begin
  Result := TSqlObservedStatement.Create(FTx.Prepare(ASql), FObserver,
    FTarget, ASql, FTx.NamedVariablePattern);
end;

function TSqlObservedTransaction.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  Result := TSqlObservedBatch.Create(FTx.PrepareBatch(ASql), FObserver,
    FTarget, ASql, FTx.NamedVariablePattern);
end;

function TSqlObservedTransaction.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
begin
  Start := SqlObservationStart(sooExec, FTarget, '',
    SqlObservedOperationName(ASql), 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      Result := FTx.Exec(ASql, AParams, AOp);
      Scope.Finish(SqlOkResult(ObservedRows(Result),
        ElapsedSince(Start.StartedNs)));
    except
      on E: Exception do
      begin
        Scope.Finish(SqlErrorResult(E, ElapsedSince(Start.StartedNs),
          False));
        raise;
      end;
    end;
  finally
    Scope.Free();
  end;
end;

function TSqlObservedTransaction.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Rows: TSqlRowSet;
begin
  Start := SqlObservationStart(sooQuery, FTarget, '',
    SqlObservedOperationName(ASql), 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      Rows := FTx.Query(ASql, AParams, AOp);
      Scope.Finish(SqlOkResult(-1, ElapsedSince(Start.StartedNs)));
      Result := SqlWrapObservedRowSet(FObserver, Start,
        Scope.ObserverState(), Rows);
    except
      on E: Exception do
      begin
        Scope.Finish(SqlErrorResult(E, ElapsedSince(Start.StartedNs),
          False));
        raise;
      end;
    end;
  finally
    Scope.Free();
  end;
end;

function TSqlObservedTransaction.Capability(
  AFactory: TSqlCapabilityFactory): TSqlCapability;
begin
  Result := FTx.Capability(AFactory);
end;

procedure TSqlObservedTransaction.Commit(const AOp: TSqlOperation);
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Res: TSqlObservationResult;
begin
  Start := SqlObservationStart(sooCommit, FTarget, '', '', 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      FTx.Commit(AOp);
      Scope.Finish(SqlOkResult(-1, ElapsedSince(Start.StartedNs)));
    except
      on E: Exception do
      begin
        Res := SqlErrorResult(E, ElapsedSince(Start.StartedNs), False);
        { A cancelled or unacknowledged commit leaves the ordinary
          handle in stUnknown; the observed finish follows it so the
          outcome is never reported as not-committed. }
        if FTx.State = stUnknown then
          Res.OutcomeUnknown := True;
        Scope.Finish(Res);
        raise;
      end;
    end;
  finally
    Scope.Free();
  end;
end;

procedure TSqlObservedTransaction.Rollback(const AOp: TSqlOperation);
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
begin
  Start := SqlObservationStart(sooRollback, FTarget, '', '', 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      FTx.Rollback(AOp);
      Scope.Finish(SqlOkResult(-1, ElapsedSince(Start.StartedNs)));
    except
      on E: Exception do
      begin
        Scope.Finish(SqlErrorResult(E, ElapsedSince(Start.StartedNs),
          False));
        raise;
      end;
    end;
  finally
    Scope.Free();
  end;
end;

procedure TSqlObservedTransaction.Close;
begin
  FTx.Close();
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
