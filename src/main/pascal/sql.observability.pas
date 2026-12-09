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
  - POST-O4 (landed below) owns the observed command-set factory
    in this unit; the CreateCommandSet overrides route through
    the base-typed receiver so the factory lands without touching
    ordinary units.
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

{ POST-O3 interim for the POST-O2 handoff shape: wrap an ordinary row
  set in the observed cursor row set above. POST-O2 owns the final
  shared handoff; converge there at merge. }
function SqlWrapObservedCursor(AInner: TSqlRowSet;
  const AQuery: TSqlObservationStart; AObserver: TSqlObserver;
  AQueryState: TSqlObserverState): TSqlRowSet;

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

  { Forward reference: the pool's AcquireObserved wraps every inner
    checkout in the pooled-connection class below. }
  TSqlObservedPooledConnection = class;

  { Observed-side pool handle. Derives from TSqlCommands, retains the
    ordinary pool (and the observer) for the attached lifetime and
    forwards the public options, diagnostics, close and drain surface.
    POST-O3 adds pool state snapshots, checkout inheritance and pooled
    event emission on top of the POST-O1 forwarding shape. Every inner
    checkout is created through AcquireObserved and wrapped in a
    TSqlObservedPooledConnection, so the local used count matches the
    inner checked-out count structurally; idle counts mirror the inner
    pool at snapshot time. Snapshots are built under the pool mutex and
    emitted after unlocking. }
  TSqlObservedPool = class(TSqlCommands)
  private
    FPool: TSqlPool;
    FObserver: TSqlObserver;
    FTarget: TSqlObservationTarget;
    FPoolName: string;
    FMutex: TMutex;
    FPoolId: Int64;
    FRevision: Int64;
    FUsed: Int;
    FPending: Int;
    FClosed: Boolean;
    procedure NoteChange(AUsedDelta, APendingDelta: Int);
    function AcquireObserved(const AOp: TSqlOperation;
      AEmitAcquire: Boolean): TSqlObservedPooledConnection;
  public
    constructor Create(APool: TSqlPool; AObserver: TSqlObserver;
      const ATarget: TSqlObservationTarget; const APoolName: string);
    destructor Destroy; override;
    function Observer: TSqlObserver;
    function ObservationTarget: TSqlObservationTarget;
    function Options: TSqlPoolOptions;
    function DefaultPattern: TSqlNamedVariablePattern;
    { Correlation id for pool snapshots (one per observed pool) and
      the latest emitted snapshot revision. }
    function PoolId: Int64;
    function Revision: Int64;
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
  { Observed-side pooled checkout. Wraps one ordinary pooled connection
    (one exclusive physical session) and reports back to the owning
    observed pool exactly once, from Close or the destructor. Holds a
    sooPoolLease scope from grant to settlement; any forwarded command
    that raises marks the lease faulted. Event emission covers prepared
    execution (through replayed inner statements) and the transaction
    handle below. }
  TSqlObservedPooledConnection = class(TSqlConnection)
  private
    FPoolback: TSqlObservedPool;
    FInner: TSqlConnection;
    FObserver: TSqlObserver;
    FTarget: TSqlObservationTarget;
    FPoolName: string;
    FLease: TSqlObservedScope;
    FLeaseStart: TSqlObservationStart;
    FFaulted: Boolean;
    FLeaseErrorType: string;
    FSettled: Boolean;
    procedure NoteFault(E: Exception);
    procedure Settle;
    function ExecPassThrough(const ASql: string;
      const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlCommandResult;
    function QueryPassThrough(const ASql: string;
      const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlRowSet;
  public
    constructor Create(APool: TSqlObservedPool;
      AInner: TSqlConnection; AObserver: TSqlObserver;
      const ATarget: TSqlObservationTarget; const APoolName: string;
      const ALeaseStart: TSqlObservationStart);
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
    property WrappedConnection: TSqlConnection read FInner;
  end;

  { Observed-side pooled transaction. Retains the inner transaction and
    the observed checkout (so the session chain outlives either handle)
    and emits begin/commit/rollback plus per-command events. All rule
    enforcement stays in the inner handle. }
  TSqlObservedPooledTransaction = class(TSqlTransaction)
  private
    FCheckout: TSqlObservedPooledConnection;
    FInnerTx: TSqlTransaction;
    FObserver: TSqlObserver;
    FTarget: TSqlObservationTarget;
    FPoolName: string;
    procedure NoteFault(E: Exception);
  public
    constructor Create(ACheckout: TSqlObservedPooledConnection;
      AInnerTx: TSqlTransaction; AObserver: TSqlObserver;
      const ATarget: TSqlObservationTarget; const APoolName: string);
    destructor Destroy; override;
    function GetNamedVariablePattern: TSqlNamedVariablePattern;
      override;
    function GetState: TSqlTxState; override;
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
    property WrappedTransaction: TSqlTransaction read FInnerTx;
  end;

  { Pool-owned observed statement. Binds locally with the inherited S1
    binder; each execution acquires an implicit checkout, replays the
    snapshot bindings onto a fresh inner statement and runs the
    ordinary path. The implicit checkout never emits sooPoolAcquire;
    its hold is covered by the sooExec/sooQuery scope and the
    grant/return snapshots. }
  TSqlObservedPoolStatement = class(TSqlStatement)
  private
    FPool: TSqlObservedPool;
    FOwner: TSqlOwner;
    function ExecOnImplicit(
      const ASnap: TSqlStatementSnapshot;
      const AOp: TSqlOperation): TSqlCommandResult;
    function QueryOnImplicit(
      const ASnap: TSqlStatementSnapshot;
      const AOp: TSqlOperation;
      const AStart: TSqlObservationStart;
      AState: TSqlObserverState): TSqlRowSet;
    function ExecCore(const AOp: TSqlOperation): TSqlCommandResult;
    function QueryCore(const AOp: TSqlOperation): TSqlRowSet;
  public
    constructor Create(APool: TSqlObservedPool; const ASql: string;
      APattern: TSqlNamedVariablePattern);
    destructor Destroy; override;
    function Query: TSqlRowSet; overload; override;
    function Query(const AOp: TSqlOperation): TSqlRowSet; overload;
      override;
    function Exec: TSqlCommandResult; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResult; overload;
      override;
  end;

  { Pool-owned observed batch. Same implicit-checkout replay per queued
    entry; one sooBatch completion per Exec with BatchSize set. }
  TSqlObservedPoolBatch = class(TBatchStatement)
  private
    FPool: TSqlObservedPool;
    FOwner: TSqlOwner;
    function RunCore(const AOp: TSqlOperation): TSqlCommandResults;
  public
    constructor Create(APool: TSqlObservedPool; const ASql: string;
      APattern: TSqlNamedVariablePattern);
    destructor Destroy; override;
    function Exec: TSqlCommandResults; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResults; overload;
      override;
  end;

  { Checkout- or transaction-owned observed statement. Retains the
    observed checkout (and the observed transaction when prepared from
    one); execution replays onto a fresh inner statement on that
    checkout or transaction handle. }
  TSqlObservedCheckoutStatement = class(TSqlStatement)
  private
    FCheckout: TSqlObservedPooledConnection;
    FTx: TSqlObservedPooledTransaction;
    FOwner: TSqlOwner;
    function ExecOnHandle(
      const ASnap: TSqlStatementSnapshot;
      const AOp: TSqlOperation): TSqlCommandResult;
    function QueryOnHandle(
      const ASnap: TSqlStatementSnapshot;
      const AOp: TSqlOperation; const AStart: TSqlObservationStart;
      AState: TSqlObserverState): TSqlRowSet;
    function ExecCore(const AOp: TSqlOperation): TSqlCommandResult;
    function QueryCore(const AOp: TSqlOperation): TSqlRowSet;
  public
    constructor Create(ACheckout: TSqlObservedPooledConnection;
      ATx: TSqlObservedPooledTransaction; const ASql: string;
      APattern: TSqlNamedVariablePattern);
    destructor Destroy; override;
    function Query: TSqlRowSet; overload; override;
    function Query(const AOp: TSqlOperation): TSqlRowSet; overload;
      override;
    function Exec: TSqlCommandResult; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResult; overload;
      override;
  end;

  { Checkout- or transaction-owned observed batch. }
  TSqlObservedCheckoutBatch = class(TBatchStatement)
  private
    FCheckout: TSqlObservedPooledConnection;
    FTx: TSqlObservedPooledTransaction;
    FOwner: TSqlOwner;
    function RunCore(const AOp: TSqlOperation): TSqlCommandResults;
  public
    constructor Create(ACheckout: TSqlObservedPooledConnection;
      ATx: TSqlObservedPooledTransaction; const ASql: string;
      APattern: TSqlNamedVariablePattern);
    destructor Destroy; override;
    function Exec: TSqlCommandResults; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResults; overload;
      override;
  end;

  { Observed cursor row set: POST-O3 interim for the POST-O2 handoff
    shape. Forwards every call to the ordinary row set, counts rows
    delivered to the enumerator and emits exactly one terminal
    CursorFinished at clean EOF, early close, destruction, or a
    terminal fetch/decode/finish failure. Retains the query state
    until that terminal callback. POST-O2 owns the final shared
    handoff; converge there at merge. }
  TSqlObservedCursorRowSet = class(TSqlRowSet)
  private
    FInner: TSqlRowSet;
    FObserver: TSqlObserver;
    FQuery: TSqlObservationStart;
    FQueryState: TSqlObserverState;
    FHandoffNs: Int64;
    FRows: Int64;
    FTerminal: Boolean;
    FEnumIssued: Boolean;
    function CursorElapsed: Int64;
    procedure EmitTerminal(const AResult: TSqlCursorResult);
    procedure NoteEof;
    procedure NoteEarlyClose;
    procedure NoteAbandon;
    procedure NoteFailure(E: Exception);
  protected
    procedure ReleaseOwnership; virtual;
  public
    constructor Create(AInner: TSqlRowSet;
      const AQuery: TSqlObservationStart; AObserver: TSqlObserver;
      AQueryState: TSqlObserverState);
    destructor Destroy; override;
    function GetColumns: TSqlColumnArray; override;
    procedure DoClose; override;
    function GetEnumerator: TSqlRowEnumerator; override;
    function ColumnCount: Int; override;
    function Column(AIndex: Int): TSqlColumn; override;
    property WrappedRowSet: TSqlRowSet read FInner;
  end;

  TSqlObservedCursorEnumerator = class(TSqlRowEnumerator)
  private
    FOwner: TSqlObservedCursorRowSet;
    FInner: TSqlRowEnumerator;
  public
    constructor Create(AOwner: TSqlObservedCursorRowSet;
      AInner: TSqlRowEnumerator);
    destructor Destroy; override;
    function MoveNext: Boolean; override;
    function GetCurrent: TSqlRow; override;
  end;

  { Pooled-query row set: the cursor wrapper above plus ownership of
    the implicit checkout until cursor settlement. The terminal
    callback runs first, then the checkout is closed (and freed when
    the pool convenience path owns it). }
  TSqlObservedPooledRowSet = class(TSqlObservedCursorRowSet)
  private
    FCheckout: TSqlObservedPooledConnection;
    FOwnsCheckout: Boolean;
  protected
    procedure ReleaseOwnership; override;
  public
    constructor Create(AInner: TSqlRowSet;
      const AQuery: TSqlObservationStart; AObserver: TSqlObserver;
      AQueryState: TSqlObserverState;
      ACheckout: TSqlObservedPooledConnection; AOwnsCheckout: Boolean);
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

{ POST-O3 helpers }

function ObsElapsed(const AStart: TSqlObservationStart): Int64;
begin
  Result := MonotonicNowNs() - AStart.StartedNs;
  if Result < 0 then
    Result := 0;
end;

function ObsRowsOf(const ARes: TSqlCommandResult): Int64;
begin
  if ARes.HasRowsAffected then
    Result := ARes.RowsAffected
  else
    Result := -1;
end;

{ Word characters for the operation-name scan. }
function IsObsWordStart(C: Int): Boolean;
begin
  Result := ((C >= Ord('a')) and (C <= Ord('z'))) or
    ((C >= Ord('A')) and (C <= Ord('Z'))) or (C = Ord('_'));
end;

function IsObsWordChar(C: Int): Boolean;
begin
  Result := IsObsWordStart(C) or ((C >= Ord('0')) and
    (C <= Ord('9')));
end;

{ First-word scan mirroring the Sql.Core lexer skipping rules:
  whitespace, line and block comments, single-quoted strings with ''
  escapes, double-quoted/backtick identifiers, bracketed identifiers
  and dollar-quoted strings never contribute the word. }
function ScanObservedFirstWord(const ASql: string): string;
var
  N, I, C, Q, TagLen, K: Int;
  Tag, Word: string;
begin
  Result := '';
  N := Length(ASql);
  I := 0;
  while I < N do
  begin
    C := OrdAt(ASql, I);
    if (C = Ord(' ')) or (C = 9) or (C = 10) or
      (C = 13) then
      I := I + 1
    else if (C = Ord(';')) or (C = Ord('(')) or (C = Ord(')')) or
      (C = Ord(',')) then
      I := I + 1
    else if (C = Ord('-')) and (I + 1 < N) and
      (OrdAt(ASql, I + 1) = Ord('-')) then
    begin
      I := I + 2;
      while (I < N) and (OrdAt(ASql, I) <> 10) do
        I := I + 1;
    end
    else if (C = Ord('/')) and (I + 1 < N) and
      (OrdAt(ASql, I + 1) = Ord('*')) then
    begin
      I := I + 2;
      while (I + 1 < N) and
        ((OrdAt(ASql, I) <> Ord('*')) or
        (OrdAt(ASql, I + 1) <> Ord('/'))) do
        I := I + 1;
      I := I + 2;
    end
    else if C = Ord('''') then
    begin
      I := I + 1;
      while I < N do
      begin
        if OrdAt(ASql, I) = Ord('''') then
        begin
          if (I + 1 < N) and (OrdAt(ASql, I + 1) = Ord('''')) then
            I := I + 2
          else
          begin
            I := I + 1;
            Break;
          end;
        end
        else
          I := I + 1;
      end;
    end
    else if (C = Ord('"')) or (C = Ord('`')) then
    begin
      Q := C;
      I := I + 1;
      while (I < N) and (OrdAt(ASql, I) <> Q) do
        I := I + 1;
      I := I + 1;
    end
    else if C = Ord('[') then
    begin
      I := I + 1;
      while (I < N) and (OrdAt(ASql, I) <> Ord(']')) do
        I := I + 1;
      I := I + 1;
    end
    else if C = Ord('$') then
    begin
      Tag := '$';
      K := I + 1;
      while (K < N) and IsObsWordChar(OrdAt(ASql, K)) do
      begin
        Tag := Tag + Chr(OrdAt(ASql, K));
        K := K + 1;
      end;
      if (K < N) and (OrdAt(ASql, K) = Ord('$')) then
      begin
        Tag := Tag + '$';
        TagLen := Length(Tag);
        I := K + 1;
        while I + TagLen <= N do
        begin
          if Copy(ASql, I, TagLen) = Tag then
          begin
            I := I + TagLen;
            Break;
          end;
          I := I + 1;
        end;
      end
      else
        I := I + 1;
    end
    else if IsObsWordStart(C) then
    begin
      Word := '';
      while (I < N) and IsObsWordChar(OrdAt(ASql, I)) do
      begin
        Word := Word + Chr(OrdAt(ASql, I));
        I := I + 1;
      end;
      Result := UpperCase(Word);
      Exit;
    end
    else
      I := I + 1;
  end;
end;

function SqlWrapObservedCursor(AInner: TSqlRowSet;
  const AQuery: TSqlObservationStart; AObserver: TSqlObserver;
  AQueryState: TSqlObserverState): TSqlRowSet;
begin
  Result := TSqlObservedCursorRowSet.Create(AInner, AQuery, AObserver,
    AQueryState);
end;

{ Replay one snapshot's bindings onto a fresh inner statement through
  the public binder. Snapshot and destination share the same SQL, so
  the replay cannot fail validation. }
procedure ReplayObservedBinds(ADest: TSqlPreparedStatement;
  const ASnap: TSqlStatementSnapshot);
var
  I: Int;
begin
  for I := 0 to High(ASnap.Bindings) do
  begin
    if ASnap.Bindings[I].IsPositional then
      ADest.Bind(ASnap.Bindings[I].Position,
        ASnap.Bindings[I].Value)
    else
      ADest.Bind(ASnap.Bindings[I].Name, ASnap.Bindings[I].Value);
  end;
end;

{ Prepare a fresh inner statement on a checkout for replay, capturing
  the wrapper's prepare-time pattern even when the checkout pattern
  changed since. The set/restore window is synchronous on a
  single-owner checkout. }
function PrepareInnerForReplay(AInner: TSqlConnection;
  const ASql: string; APattern: TSqlNamedVariablePattern):
  TSqlStatement;
var
  Saved: TSqlNamedVariablePattern;
begin
  Saved := AInner.NamedVariablePattern;
  if Saved <> APattern then
    AInner.NamedVariablePattern := APattern;
  try
    Result := AInner.Prepare(ASql);
  finally
    if Saved <> APattern then
      AInner.NamedVariablePattern := Saved;
  end;
end;

function PrepareInnerBatchForReplay(AInner: TSqlConnection;
  const ASql: string; APattern: TSqlNamedVariablePattern):
  TBatchStatement;
var
  Saved: TSqlNamedVariablePattern;
begin
  Saved := AInner.NamedVariablePattern;
  if Saved <> APattern then
    AInner.NamedVariablePattern := APattern;
  try
    Result := AInner.PrepareBatch(ASql);
  finally
    if Saved <> APattern then
      AInner.NamedVariablePattern := Saved;
  end;
end;

{ TSqlObservedPool }

constructor TSqlObservedPool.Create(APool: TSqlPool;
  AObserver: TSqlObserver; const ATarget: TSqlObservationTarget;
  const APoolName: string);
begin
  inherited Create();
  FPool := nil;
  FObserver := nil;
  FMutex := nil;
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
  FMutex := TMutex.Create();
  FPoolId := NextOwnerId();
  FRevision := 0;
  FUsed := 0;
  FPending := 0;
  FClosed := False;
  NoteChange(0, 0);
end;

destructor TSqlObservedPool.Destroy;
begin
  try
    Close();
  except
    on E: Exception do
      ;
  end;
  if FPool <> nil then
    FPool.Free();
  if FMutex <> nil then
    FMutex.Free();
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

function TSqlObservedPool.PoolId: Int64;
begin
  Result := FPoolId;
end;

function TSqlObservedPool.Revision: Int64;
begin
  if FMutex = nil then
  begin
    Result := 0;
    Exit;
  end;
  FMutex.Lock();
  try
    Result := FRevision;
  finally
    FMutex.Unlock();
  end;
end;

{ Build one snapshot under the pool mutex and emit it after unlocking:
  callbacks never run under the mutex. }
procedure TSqlObservedPool.NoteChange(AUsedDelta, APendingDelta: Int);
var
  S: TSqlPoolState;
begin
  if (FMutex = nil) or (FPool = nil) or (FObserver = nil) then
    Exit;
  FMutex.Lock();
  try
    FUsed := FUsed + AUsedDelta;
    FPending := FPending + APendingDelta;
    FRevision := FRevision + 1;
    S.Target := FTarget;
    S.PoolName := FPoolName;
    S.PoolId := FPoolId;
    S.Revision := FRevision;
    S.MaxSessions := FPool.Options.MaxSessions;
    S.IdleSessions := FPool.IdleSessions();
    S.UsedSessions := FUsed;
    S.PendingRequests := FPending;
    S.Drained := FClosed and (FUsed = 0);
  finally
    FMutex.Unlock();
  end;
  SqlEmitPoolState(FObserver, S);
end;

{ The single choke point for every inner checkout: explicit Acquire
  emits a sooPoolAcquire pair around the wait, and every path opens a
  sooPoolLease scope at grant. Failures restore the waiter count and
  map onto timeout/cancel/failure with PoolWaitTimedOut only for an
  acquire that expired waiting for pool capacity. }
function TSqlObservedPool.AcquireObserved(const AOp: TSqlOperation;
  AEmitAcquire: Boolean): TSqlObservedPooledConnection;
var
  AcqStart, LeaseStart: TSqlObservationStart;
  AcqScope: TSqlObservedScope;
  Inner: TSqlConnection;
begin
  Result := nil;
  NoteChange(0, 1);
  AcqScope := nil;
  if AEmitAcquire then
  begin
    AcqStart := SqlObservationStart(sooPoolAcquire, FTarget,
      FPoolName, '', 0);
    AcqScope := TSqlObservedScope.Create(FObserver, AcqStart);
  end;
  try
    Inner := FPool.Acquire(AOp);
  except
    on E: Exception do
    begin
      NoteChange(0, -1);
      if AcqScope <> nil then
      begin
        try
          if E is ESqlTimeoutError then
            AcqScope.Finish(SqlErrorResult(E, ObsElapsed(AcqStart),
              True))
          else
            AcqScope.Finish(SqlErrorResult(E, ObsElapsed(AcqStart),
              False));
        finally
          AcqScope.Free();
        end;
      end;
      raise;
    end;
  end;
  LeaseStart := SqlObservationStart(sooPoolLease, FTarget, FPoolName,
    '', 0);
  Result := TSqlObservedPooledConnection.Create(Self, Inner,
    FObserver, FTarget, FPoolName, LeaseStart);
  NoteChange(1, -1);
  if AcqScope <> nil then
  begin
    try
      AcqScope.Finish(SqlOkResult(-1, ObsElapsed(AcqStart)));
    finally
      AcqScope.Free();
    end;
  end;
end;

function TSqlObservedPool.Acquire(
  const AOp: TSqlOperation): TSqlConnection;
begin
  Result := AcquireObserved(AOp, True);
end;

{ Command-set routing stays on the ordinary factory until POST-O4
  lands its observed set factory in this unit; the override one-liners
  then call it with the retained ordinary handle. }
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
  Result := TSqlObservedPoolStatement.Create(Self, ASql,
    FPool.DefaultPattern());
end;

function TSqlObservedPool.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  Result := TSqlObservedPoolBatch.Create(Self, ASql,
    FPool.DefaultPattern());
end;

function TSqlObservedPool.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Checkout: TSqlObservedPooledConnection;
begin
  Start := SqlObservationStart(sooExec, FTarget, FPoolName,
    SqlObservedOperationName(ASql), 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    Checkout := AcquireObserved(AOp, False);
    try
      Result := Checkout.ExecPassThrough(ASql, AParams, AOp);
    finally
      Checkout.Close();
      Checkout.Free();
    end;
    Scope.Finish(SqlOkResult(ObsRowsOf(Result), ObsElapsed(Start)));
  except
    on E: Exception do
    begin
      Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
      raise;
    end;
  end;
  Scope.Free();
end;

function TSqlObservedPool.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Checkout: TSqlObservedPooledConnection;
  InnerRows: TSqlRowSet;
begin
  Result := nil;
  Start := SqlObservationStart(sooQuery, FTarget, FPoolName,
    SqlObservedOperationName(ASql), 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    Checkout := AcquireObserved(AOp, False);
    try
      InnerRows := Checkout.QueryPassThrough(ASql, AParams, AOp);
    except
      on E: Exception do
      begin
        Checkout.Close();
        Checkout.Free();
        raise;
      end;
    end;
    Result := TSqlObservedPooledRowSet.Create(InnerRows, Start,
      FObserver, Scope.ObserverState(), Checkout, True);
    Scope.Finish(SqlOkResult(-1, ObsElapsed(Start)));
  except
    on E: Exception do
    begin
      Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
      raise;
    end;
  end;
  Scope.Free();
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
var
  Already: Boolean;
begin
  if (FMutex = nil) or (FPool = nil) then
    Exit;
  FMutex.Lock();
  try
    Already := FClosed;
    FClosed := True;
  finally
    FMutex.Unlock();
  end;
  if Already then
  begin
    FPool.Close();
    Exit;
  end;
  NoteChange(0, 0);
  FPool.Close();
end;

function TSqlObservedPool.WaitDrained(
  const AOp: TSqlOperation): Boolean;
begin
  Result := FPool.WaitDrained(AOp);
end;

{ TSqlObservedPooledConnection }

constructor TSqlObservedPooledConnection.Create(
  APool: TSqlObservedPool; AInner: TSqlConnection;
  AObserver: TSqlObserver; const ATarget: TSqlObservationTarget;
  const APoolName: string; const ALeaseStart: TSqlObservationStart);
begin
  inherited Create();
  FPoolback := nil;
  FInner := nil;
  FObserver := nil;
  FLease := nil;
  if APool = nil then
  begin
    FailObserved('observe',
      'Observed checkout requires an owning pool');
    Exit;
  end;
  if AInner = nil then
  begin
    FailObserved('observe',
      'Observed checkout requires a wrapped connection');
    Exit;
  end;
  if AObserver = nil then
  begin
    FailObserved('observe',
      'Observed checkout requires a non-nil observer');
    Exit;
  end;
  FPoolback := APool;
  FInner := AInner;
  FObserver := AObserver;
  FTarget := ATarget;
  FPoolName := APoolName;
  FLeaseStart := ALeaseStart;
  FFaulted := False;
  FLeaseErrorType := '';
  FSettled := False;
  FLease := TSqlObservedScope.Create(AObserver, ALeaseStart);
end;

destructor TSqlObservedPooledConnection.Destroy;
begin
  try
    Settle();
  except
    on E: Exception do
      ;
  end;
  if FLease <> nil then
    FLease.Free();
  if FInner <> nil then
    FInner.Free();
  inherited Destroy();
end;

function TSqlObservedPooledConnection.Observer: TSqlObserver;
begin
  Result := FObserver;
end;

function TSqlObservedPooledConnection.ObservationTarget:
  TSqlObservationTarget;
begin
  Result := FTarget;
end;

procedure TSqlObservedPooledConnection.NoteFault(E: Exception);
begin
  if FFaulted then
    Exit;
  FFaulted := True;
  FLeaseErrorType := SqlBoundedErrorType(E);
end;

{ Exactly-once settlement: the inner close returns the session, the
  lease scope finishes faulted or clean, and the pool snapshot follows.
  Inner Close is non-raising by design; the finally still guarantees
  the pool accounting when it is not. }
procedure TSqlObservedPooledConnection.Settle;
var
  Res: TSqlObservationResult;
begin
  if FSettled then
    Exit;
  FSettled := True;
  try
    if FInner <> nil then
      FInner.Close();
  finally
    if FFaulted then
    begin
      Res.Outcome := sooFailed;
      Res.ElapsedNs := ObsElapsed(FLeaseStart);
      Res.ErrorType := FLeaseErrorType;
      Res.SqlState := '';
      Res.OutcomeUnknown := False;
      Res.RowsAffected := -1;
      Res.PoolWaitTimedOut := False;
    end
    else
      Res := SqlOkResult(-1, ObsElapsed(FLeaseStart));
    if FLease <> nil then
      FLease.Finish(Res);
    if FPoolback <> nil then
      FPoolback.NoteChange(-1, 0);
  end;
end;

procedure TSqlObservedPooledConnection.Close;
begin
  Settle();
end;

function TSqlObservedPooledConnection.ExecPassThrough(
  const ASql: string; const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  try
    Result := FInner.Exec(ASql, AParams, AOp);
  except
    on E: Exception do
    begin
      NoteFault(E);
      raise;
    end;
  end;
end;

function TSqlObservedPooledConnection.QueryPassThrough(
  const ASql: string; const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
begin
  try
    Result := FInner.Query(ASql, AParams, AOp);
  except
    on E: Exception do
    begin
      NoteFault(E);
      raise;
    end;
  end;
end;

function TSqlObservedPooledConnection.GetNamedVariablePattern:
  TSqlNamedVariablePattern;
begin
  Result := FInner.NamedVariablePattern;
end;

procedure TSqlObservedPooledConnection.SetNamedVariablePattern(
  APattern: TSqlNamedVariablePattern);
begin
  FInner.NamedVariablePattern := APattern;
end;

function TSqlObservedPooledConnection.BeginTransaction(
  const AOptions: TSqlTxOptions;
  const AOp: TSqlOperation): TSqlTransaction;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  InnerTx: TSqlTransaction;
begin
  Result := nil;
  Start := SqlObservationStart(sooBeginTransaction, FTarget,
    FPoolName, '', 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      InnerTx := FInner.BeginTransaction(AOptions, AOp);
    except
      on E: Exception do
      begin
        NoteFault(E);
        raise;
      end;
    end;
    Result := TSqlObservedPooledTransaction.Create(Self, InnerTx,
      FObserver, FTarget, FPoolName);
    Scope.Finish(SqlOkResult(-1, ObsElapsed(Start)));
  except
    on E: Exception do
    begin
      Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
      raise;
    end;
  end;
  Scope.Free();
end;

function TSqlObservedPooledConnection.Capability(
  AFactory: TSqlCapabilityFactory): TSqlCapability;
begin
  Result := FInner.Capability(AFactory);
end;

{ Command-set routing stays on the ordinary factory until POST-O4
  lands its observed set factory in this unit. }
function TSqlObservedPooledConnection.CreateCommandSet: TSqlCommandSet;
begin
  Result := BaseCommands(FInner).CreateCommandSet();
end;

function TSqlObservedPooledConnection.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
begin
  Result := BaseCommands(FInner).CreateCommandSet(ASavepointName);
end;

function TSqlObservedPooledConnection.CreateCommandSet(
  const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
begin
  Result := BaseCommands(FInner).CreateCommandSet(ASavepointName, AOp);
end;

function TSqlObservedPooledConnection.Prepare(
  const ASql: string): TSqlStatement;
begin
  Result := TSqlObservedCheckoutStatement.Create(Self, nil, ASql,
    FInner.NamedVariablePattern);
end;

function TSqlObservedPooledConnection.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  Result := TSqlObservedCheckoutBatch.Create(Self, nil, ASql,
    FInner.NamedVariablePattern);
end;

function TSqlObservedPooledConnection.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
begin
  Start := SqlObservationStart(sooExec, FTarget, FPoolName,
    SqlObservedOperationName(ASql), 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      Result := FInner.Exec(ASql, AParams, AOp);
    except
      on E: Exception do
      begin
        NoteFault(E);
        raise;
      end;
    end;
    Scope.Finish(SqlOkResult(ObsRowsOf(Result), ObsElapsed(Start)));
  except
    on E: Exception do
    begin
      Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
      raise;
    end;
  end;
  Scope.Free();
end;

function TSqlObservedPooledConnection.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  InnerRows: TSqlRowSet;
begin
  Result := nil;
  Start := SqlObservationStart(sooQuery, FTarget, FPoolName,
    SqlObservedOperationName(ASql), 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      InnerRows := FInner.Query(ASql, AParams, AOp);
    except
      on E: Exception do
      begin
        NoteFault(E);
        raise;
      end;
    end;
    Result := TSqlObservedPooledRowSet.Create(InnerRows, Start,
      FObserver, Scope.ObserverState(), Self, False);
    Scope.Finish(SqlOkResult(-1, ObsElapsed(Start)));
  except
    on E: Exception do
    begin
      Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
      raise;
    end;
  end;
  Scope.Free();
end;

{ TSqlObservedPooledTransaction }

constructor TSqlObservedPooledTransaction.Create(
  ACheckout: TSqlObservedPooledConnection; AInnerTx: TSqlTransaction;
  AObserver: TSqlObserver; const ATarget: TSqlObservationTarget;
  const APoolName: string);
begin
  inherited Create();
  FCheckout := nil;
  FInnerTx := nil;
  if ACheckout = nil then
  begin
    FailObserved('observe',
      'Observed transaction requires a checkout');
    Exit;
  end;
  if AInnerTx = nil then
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
  FCheckout := ACheckout;
  FInnerTx := AInnerTx;
  FObserver := AObserver;
  FTarget := ATarget;
  FPoolName := APoolName;
end;

destructor TSqlObservedPooledTransaction.Destroy;
begin
  if FInnerTx <> nil then
    FInnerTx.Free();
  inherited Destroy();
end;

procedure TSqlObservedPooledTransaction.NoteFault(E: Exception);
begin
  if FCheckout <> nil then
    FCheckout.NoteFault(E);
end;

function TSqlObservedPooledTransaction.GetNamedVariablePattern:
  TSqlNamedVariablePattern;
begin
  Result := FInnerTx.NamedVariablePattern;
end;

function TSqlObservedPooledTransaction.GetState: TSqlTxState;
begin
  Result := FInnerTx.State;
end;

function TSqlObservedPooledTransaction.CreateCommandSet:
  TSqlCommandSet;
begin
  Result := BaseCommands(FInnerTx).CreateCommandSet();
end;

function TSqlObservedPooledTransaction.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
begin
  Result := BaseCommands(FInnerTx).CreateCommandSet(ASavepointName);
end;

function TSqlObservedPooledTransaction.CreateCommandSet(
  const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
begin
  Result := BaseCommands(FInnerTx).CreateCommandSet(ASavepointName,
    AOp);
end;

function TSqlObservedPooledTransaction.Prepare(
  const ASql: string): TSqlStatement;
begin
  Result := TSqlObservedCheckoutStatement.Create(FCheckout, Self,
    ASql, FInnerTx.NamedVariablePattern);
end;

function TSqlObservedPooledTransaction.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  Result := TSqlObservedCheckoutBatch.Create(FCheckout, Self, ASql,
    FInnerTx.NamedVariablePattern);
end;

function TSqlObservedPooledTransaction.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
begin
  Start := SqlObservationStart(sooExec, FTarget, FPoolName,
    SqlObservedOperationName(ASql), 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      Result := FInnerTx.Exec(ASql, AParams, AOp);
    except
      on E: Exception do
      begin
        NoteFault(E);
        raise;
      end;
    end;
    Scope.Finish(SqlOkResult(ObsRowsOf(Result), ObsElapsed(Start)));
  except
    on E: Exception do
    begin
      Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
      raise;
    end;
  end;
  Scope.Free();
end;

function TSqlObservedPooledTransaction.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  InnerRows: TSqlRowSet;
begin
  Result := nil;
  Start := SqlObservationStart(sooQuery, FTarget, FPoolName,
    SqlObservedOperationName(ASql), 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      InnerRows := FInnerTx.Query(ASql, AParams, AOp);
    except
      on E: Exception do
      begin
        NoteFault(E);
        raise;
      end;
    end;
    Result := TSqlObservedPooledRowSet.Create(InnerRows, Start,
      FObserver, Scope.ObserverState(), FCheckout, False);
    Scope.Finish(SqlOkResult(-1, ObsElapsed(Start)));
  except
    on E: Exception do
    begin
      Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
      raise;
    end;
  end;
  Scope.Free();
end;

function TSqlObservedPooledTransaction.Capability(
  AFactory: TSqlCapabilityFactory): TSqlCapability;
begin
  Result := FInnerTx.Capability(AFactory);
end;

{ A commit or rollback lost to fibre cancellation may still have taken
  effect, so the outcome is unknown even though the outcome kind
  reports cancellation. Any other failure marks the checkout faulted. }
procedure TSqlObservedPooledTransaction.Commit(
  const AOp: TSqlOperation);
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Res: TSqlObservationResult;
begin
  Start := SqlObservationStart(sooCommit, FTarget, FPoolName, '', 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      FInnerTx.Commit(AOp);
    except
      on E: EFiberCancelled do
      begin
        NoteFault(E);
        Res := SqlErrorResult(E, ObsElapsed(Start), False);
        Res.OutcomeUnknown := True;
        Scope.Finish(Res);
        raise;
      end;
      on E: Exception do
      begin
        NoteFault(E);
        Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
        raise;
      end;
    end;
    Scope.Finish(SqlOkResult(-1, ObsElapsed(Start)));
  except
    on E: Exception do
    begin
      if not Scope.Finished() then
        Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
      raise;
    end;
  end;
  Scope.Free();
end;

procedure TSqlObservedPooledTransaction.Rollback(
  const AOp: TSqlOperation);
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Res: TSqlObservationResult;
begin
  Start := SqlObservationStart(sooRollback, FTarget, FPoolName, '', 0);
  Scope := TSqlObservedScope.Create(FObserver, Start);
  try
    try
      FInnerTx.Rollback(AOp);
    except
      on E: EFiberCancelled do
      begin
        NoteFault(E);
        Res := SqlErrorResult(E, ObsElapsed(Start), False);
        Res.OutcomeUnknown := True;
        Scope.Finish(Res);
        raise;
      end;
      on E: Exception do
      begin
        NoteFault(E);
        Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
        raise;
      end;
    end;
    Scope.Finish(SqlOkResult(-1, ObsElapsed(Start)));
  except
    on E: Exception do
    begin
      if not Scope.Finished() then
        Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
      raise;
    end;
  end;
  Scope.Free();
end;

procedure TSqlObservedPooledTransaction.Close;
begin
  FInnerTx.Close();
end;

{ TSqlObservedPoolStatement }

constructor TSqlObservedPoolStatement.Create(APool: TSqlObservedPool;
  const ASql: string; APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FPool := nil;
  FOwner := nil;
  if APool = nil then
  begin
    FailObserved('observe',
      'Observed pool statement requires an owning pool');
    Exit;
  end;
  FPool := APool;
  FOwner := TSqlOwner.Create(NextOwnerId());
  InitBindings(FOwner, ASql, APattern);
end;

destructor TSqlObservedPoolStatement.Destroy;
begin
  if FOwner <> nil then
    FOwner.Free();
  inherited Destroy();
end;

{ Run one snapshot on an implicit checkout: the sooExec/sooQuery scope
  covers grant through return, and the checkout wrapper reports the
  grant/return snapshots. }
function TSqlObservedPoolStatement.ExecOnImplicit(
  const ASnap: TSqlStatementSnapshot; const AOp: TSqlOperation):
  TSqlCommandResult;
var
  Checkout: TSqlObservedPooledConnection;
  InnerStmt: TSqlStatement;
begin
  Checkout := FPool.AcquireObserved(AOp, False);
  try
    InnerStmt := PrepareInnerForReplay(Checkout.WrappedConnection,
      ASnap.Sql, ASnap.Pattern);
    try
      ReplayObservedBinds(InnerStmt, ASnap);
      Result := InnerStmt.Exec(AOp);
    finally
      InnerStmt.Free();
    end;
  finally
    Checkout.Close();
    Checkout.Free();
  end;
end;

function TSqlObservedPoolStatement.QueryOnImplicit(
  const ASnap: TSqlStatementSnapshot; const AOp: TSqlOperation;
  const AStart: TSqlObservationStart;
  AState: TSqlObserverState): TSqlRowSet;
var
  Checkout: TSqlObservedPooledConnection;
  InnerStmt: TSqlStatement;
  InnerRows: TSqlRowSet;
begin
  Result := nil;
  Checkout := FPool.AcquireObserved(AOp, False);
  try
    InnerStmt := PrepareInnerForReplay(Checkout.WrappedConnection,
      ASnap.Sql, ASnap.Pattern);
    try
      ReplayObservedBinds(InnerStmt, ASnap);
      InnerRows := InnerStmt.Query(AOp);
    finally
      InnerStmt.Free();
    end;
  except
    on E: Exception do
    begin
      Checkout.Close();
      Checkout.Free();
      raise;
    end;
  end;
  { The wrapper owns the implicit checkout until cursor settlement. }
  Result := TSqlObservedPooledRowSet.Create(InnerRows, AStart,
    FPool.Observer(), AState, Checkout, True);
end;

function TSqlObservedPoolStatement.Exec: TSqlCommandResult;
begin
  Result := ExecCore(SqlNoDeadline());
end;

function TSqlObservedPoolStatement.Exec(
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result := ExecCore(AOp);
end;

function TSqlObservedPoolStatement.ExecCore(
  const AOp: TSqlOperation): TSqlCommandResult;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Snap: TSqlStatementSnapshot;
begin
  Snap := Snapshot();
  Start := SqlObservationStart(sooExec, FPool.ObservationTarget(),
    FPool.PoolName, SqlObservedOperationName(Snap.Sql), 0);
  Scope := TSqlObservedScope.Create(FPool.Observer(), Start);
  try
    Result := ExecOnImplicit(Snap, AOp);
    Scope.Finish(SqlOkResult(ObsRowsOf(Result), ObsElapsed(Start)));
  except
    on E: Exception do
    begin
      Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
      raise;
    end;
  end;
  Scope.Free();
end;

function TSqlObservedPoolStatement.Query: TSqlRowSet;
begin
  Result := QueryCore(SqlNoDeadline());
end;

function TSqlObservedPoolStatement.Query(
  const AOp: TSqlOperation): TSqlRowSet;
begin
  Result := QueryCore(AOp);
end;

function TSqlObservedPoolStatement.QueryCore(
  const AOp: TSqlOperation): TSqlRowSet;
var
  Snap: TSqlStatementSnapshot;
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
begin
  Result := nil;
  Snap := Snapshot();
  Start := SqlObservationStart(sooQuery, FPool.ObservationTarget(),
    FPool.PoolName, SqlObservedOperationName(Snap.Sql), 0);
  Scope := TSqlObservedScope.Create(FPool.Observer(), Start);
  try
    Result := QueryOnImplicit(Snap, AOp, Start,
      Scope.ObserverState());
    Scope.Finish(SqlOkResult(-1, ObsElapsed(Start)));
  except
    on E: Exception do
    begin
      Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
      raise;
    end;
  end;
  Scope.Free();
end;

{ TSqlObservedPoolBatch }

constructor TSqlObservedPoolBatch.Create(APool: TSqlObservedPool;
  const ASql: string; APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FPool := nil;
  FOwner := nil;
  if APool = nil then
  begin
    FailObserved('observe',
      'Observed pool batch requires an owning pool');
    Exit;
  end;
  FPool := APool;
  FOwner := TSqlOwner.Create(NextOwnerId());
  InitBindings(FOwner, ASql, APattern);
end;

destructor TSqlObservedPoolBatch.Destroy;
begin
  if FOwner <> nil then
    FOwner.Free();
  inherited Destroy();
end;

function TSqlObservedPoolBatch.Exec: TSqlCommandResults;
begin
  Result := RunCore(SqlNoDeadline());
end;

function TSqlObservedPoolBatch.Exec(
  const AOp: TSqlOperation): TSqlCommandResults;
begin
  Result := RunCore(AOp);
end;

function TSqlObservedPoolBatch.RunCore(
  const AOp: TSqlOperation): TSqlCommandResults;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Entries: TSqlStatementSnapshotArray;
  Checkout: TSqlObservedPooledConnection;
  InnerBatch: TBatchStatement;
  I: Int;
begin
  Result := nil;
  Entries := DetachQueue();
  if Length(Entries) = 0 then
    Start := SqlObservationStart(sooBatch, FPool.ObservationTarget(),
      FPool.PoolName, '', 0)
  else
    Start := SqlObservationStart(sooBatch, FPool.ObservationTarget(),
      FPool.PoolName,
      SqlObservedOperationName(Entries[0].Sql), Length(Entries));
  Scope := TSqlObservedScope.Create(FPool.Observer(), Start);
  try
    Checkout := FPool.AcquireObserved(AOp, False);
    try
      if Length(Entries) = 0 then
        InnerBatch := PrepareInnerBatchForReplay(
          Checkout.WrappedConnection, Snapshot().Sql,
          Snapshot().Pattern)
      else
        InnerBatch := PrepareInnerBatchForReplay(
          Checkout.WrappedConnection, Entries[0].Sql,
          Entries[0].Pattern);
      try
        for I := 0 to High(Entries) do
        begin
          ReplayObservedBinds(InnerBatch, Entries[I]);
          InnerBatch.AddBatch();
        end;
        Result := InnerBatch.Exec(AOp);
      finally
        InnerBatch.Free();
      end;
    finally
      Checkout.Close();
      Checkout.Free();
    end;
    Scope.Finish(SqlOkResult(-1, ObsElapsed(Start)));
  except
    on E: Exception do
    begin
      Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
      raise;
    end;
  end;
  Scope.Free();
end;

{ TSqlObservedCheckoutStatement }

constructor TSqlObservedCheckoutStatement.Create(
  ACheckout: TSqlObservedPooledConnection;
  ATx: TSqlObservedPooledTransaction; const ASql: string;
  APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FCheckout := nil;
  FTx := nil;
  FOwner := nil;
  if ACheckout = nil then
  begin
    FailObserved('observe',
      'Observed checkout statement requires a checkout');
    Exit;
  end;
  FCheckout := ACheckout;
  FTx := ATx;
  FOwner := TSqlOwner.Create(NextOwnerId());
  InitBindings(FOwner, ASql, APattern);
end;

destructor TSqlObservedCheckoutStatement.Destroy;
begin
  if FOwner <> nil then
    FOwner.Free();
  inherited Destroy();
end;

function TSqlObservedCheckoutStatement.ExecOnHandle(
  const ASnap: TSqlStatementSnapshot; const AOp: TSqlOperation):
  TSqlCommandResult;
var
  InnerStmt: TSqlStatement;
begin
  if FTx <> nil then
  begin
    InnerStmt := FTx.WrappedTransaction.Prepare(ASnap.Sql);
    try
      ReplayObservedBinds(InnerStmt, ASnap);
      Result := InnerStmt.Exec(AOp);
    finally
      InnerStmt.Free();
    end;
  end
  else
  begin
    InnerStmt := PrepareInnerForReplay(FCheckout.WrappedConnection,
      ASnap.Sql, ASnap.Pattern);
    try
      ReplayObservedBinds(InnerStmt, ASnap);
      Result := InnerStmt.Exec(AOp);
    finally
      InnerStmt.Free();
    end;
  end;
end;

function TSqlObservedCheckoutStatement.QueryOnHandle(
  const ASnap: TSqlStatementSnapshot; const AOp: TSqlOperation;
  const AStart: TSqlObservationStart;
  AState: TSqlObserverState): TSqlRowSet;
var
  InnerStmt: TSqlStatement;
  InnerRows: TSqlRowSet;
begin
  Result := nil;
  if FTx <> nil then
  begin
    InnerStmt := FTx.WrappedTransaction.Prepare(ASnap.Sql);
    try
      ReplayObservedBinds(InnerStmt, ASnap);
      InnerRows := InnerStmt.Query(AOp);
    finally
      InnerStmt.Free();
    end;
  end
  else
  begin
    InnerStmt := PrepareInnerForReplay(FCheckout.WrappedConnection,
      ASnap.Sql, ASnap.Pattern);
    try
      ReplayObservedBinds(InnerStmt, ASnap);
      InnerRows := InnerStmt.Query(AOp);
    finally
      InnerStmt.Free();
    end;
  end;
  Result := TSqlObservedPooledRowSet.Create(InnerRows, AStart,
    FCheckout.Observer(), AState, FCheckout, False);
end;

function TSqlObservedCheckoutStatement.Exec: TSqlCommandResult;
begin
  Result := ExecCore(SqlNoDeadline());
end;

function TSqlObservedCheckoutStatement.Exec(
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result := ExecCore(AOp);
end;

function TSqlObservedCheckoutStatement.ExecCore(
  const AOp: TSqlOperation): TSqlCommandResult;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Snap: TSqlStatementSnapshot;
begin
  Snap := Snapshot();
  Start := SqlObservationStart(sooExec, FCheckout.ObservationTarget(),
    FCheckout.FPoolback.PoolName, SqlObservedOperationName(Snap.Sql),
    0);
  Scope := TSqlObservedScope.Create(FCheckout.Observer(), Start);
  try
    try
      Result := ExecOnHandle(Snap, AOp);
    except
      on E: Exception do
      begin
        FCheckout.NoteFault(E);
        raise;
      end;
    end;
    Scope.Finish(SqlOkResult(ObsRowsOf(Result), ObsElapsed(Start)));
  except
    on E: Exception do
    begin
      Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
      raise;
    end;
  end;
  Scope.Free();
end;

function TSqlObservedCheckoutStatement.Query: TSqlRowSet;
begin
  Result := QueryCore(SqlNoDeadline());
end;

function TSqlObservedCheckoutStatement.Query(
  const AOp: TSqlOperation): TSqlRowSet;
begin
  Result := QueryCore(AOp);
end;

function TSqlObservedCheckoutStatement.QueryCore(
  const AOp: TSqlOperation): TSqlRowSet;
var
  Snap: TSqlStatementSnapshot;
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
begin
  Result := nil;
  Snap := Snapshot();
  Start := SqlObservationStart(sooQuery, FCheckout.ObservationTarget(),
    FCheckout.FPoolback.PoolName,
    SqlObservedOperationName(Snap.Sql), 0);
  Scope := TSqlObservedScope.Create(FCheckout.Observer(), Start);
  try
    try
      Result := QueryOnHandle(Snap, AOp, Start,
        Scope.ObserverState());
    except
      on E: Exception do
      begin
        FCheckout.NoteFault(E);
        raise;
      end;
    end;
    Scope.Finish(SqlOkResult(-1, ObsElapsed(Start)));
  except
    on E: Exception do
    begin
      Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
      raise;
    end;
  end;
  Scope.Free();
end;

{ TSqlObservedCheckoutBatch }

constructor TSqlObservedCheckoutBatch.Create(
  ACheckout: TSqlObservedPooledConnection;
  ATx: TSqlObservedPooledTransaction; const ASql: string;
  APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FCheckout := nil;
  FTx := nil;
  FOwner := nil;
  if ACheckout = nil then
  begin
    FailObserved('observe',
      'Observed checkout batch requires a checkout');
    Exit;
  end;
  FCheckout := ACheckout;
  FTx := ATx;
  FOwner := TSqlOwner.Create(NextOwnerId());
  InitBindings(FOwner, ASql, APattern);
end;

destructor TSqlObservedCheckoutBatch.Destroy;
begin
  if FOwner <> nil then
    FOwner.Free();
  inherited Destroy();
end;

function TSqlObservedCheckoutBatch.Exec: TSqlCommandResults;
begin
  Result := RunCore(SqlNoDeadline());
end;

function TSqlObservedCheckoutBatch.Exec(
  const AOp: TSqlOperation): TSqlCommandResults;
begin
  Result := RunCore(AOp);
end;

function TSqlObservedCheckoutBatch.RunCore(
  const AOp: TSqlOperation): TSqlCommandResults;
var
  Start: TSqlObservationStart;
  Scope: TSqlObservedScope;
  Entries: TSqlStatementSnapshotArray;
  InnerBatch: TBatchStatement;
  I: Int;
begin
  Result := nil;
  Entries := DetachQueue();
  if Length(Entries) = 0 then
    Start := SqlObservationStart(sooBatch,
      FCheckout.ObservationTarget(), FCheckout.FPoolback.PoolName, '',
      0)
  else
    Start := SqlObservationStart(sooBatch,
      FCheckout.ObservationTarget(), FCheckout.FPoolback.PoolName,
      SqlObservedOperationName(Entries[0].Sql), Length(Entries));
  Scope := TSqlObservedScope.Create(FCheckout.Observer(), Start);
  try
    try
      if FTx <> nil then
      begin
        if Length(Entries) = 0 then
          InnerBatch := FTx.WrappedTransaction.PrepareBatch(
            Snapshot().Sql)
        else
          InnerBatch := FTx.WrappedTransaction.PrepareBatch(
            Entries[0].Sql);
      end
      else if Length(Entries) = 0 then
        InnerBatch := PrepareInnerBatchForReplay(
          FCheckout.WrappedConnection, Snapshot().Sql,
          Snapshot().Pattern)
      else
        InnerBatch := PrepareInnerBatchForReplay(
          FCheckout.WrappedConnection, Entries[0].Sql,
          Entries[0].Pattern);
      try
        for I := 0 to High(Entries) do
        begin
          ReplayObservedBinds(InnerBatch, Entries[I]);
          InnerBatch.AddBatch();
        end;
        Result := InnerBatch.Exec(AOp);
      finally
        InnerBatch.Free();
      end;
    except
      on E: Exception do
      begin
        FCheckout.NoteFault(E);
        raise;
      end;
    end;
    Scope.Finish(SqlOkResult(-1, ObsElapsed(Start)));
  except
    on E: Exception do
    begin
      Scope.Finish(SqlErrorResult(E, ObsElapsed(Start), False));
      raise;
    end;
  end;
  Scope.Free();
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

{ TSqlObservedCursorRowSet }

constructor TSqlObservedCursorRowSet.Create(AInner: TSqlRowSet;
  const AQuery: TSqlObservationStart; AObserver: TSqlObserver;
  AQueryState: TSqlObserverState);
begin
  inherited Create();
  FInner := nil;
  FObserver := nil;
  if AInner = nil then
  begin
    FailObserved('observe',
      'Observed cursor requires a wrapped row set');
    Exit;
  end;
  if AObserver = nil then
  begin
    FailObserved('observe',
      'Observed cursor requires a non-nil observer');
    Exit;
  end;
  FInner := AInner;
  FObserver := AObserver;
  FQuery := AQuery;
  FQueryState := AQueryState;
  FHandoffNs := MonotonicNowNs();
  FRows := 0;
  FTerminal := False;
  FEnumIssued := False;
end;

destructor TSqlObservedCursorRowSet.Destroy;
begin
  try
    NoteAbandon();
  except
    on E: Exception do
      ;
  end;
  if FInner <> nil then
    FInner.Free();
  inherited Destroy();
end;

function TSqlObservedCursorRowSet.CursorElapsed: Int64;
begin
  Result := MonotonicNowNs() - FHandoffNs;
  if Result < 0 then
    Result := 0;
end;

procedure TSqlObservedCursorRowSet.EmitTerminal(
  const AResult: TSqlCursorResult);
begin
  if FTerminal then
    Exit;
  FTerminal := True;
  try
    SqlEmitCursor(FObserver, FQuery, AResult, FQueryState);
  finally
    try
      ReleaseOwnership();
    except
      on E: Exception do
        ;
    end;
  end;
end;

procedure TSqlObservedCursorRowSet.NoteEof;
var
  Res: TSqlCursorResult;
begin
  if FTerminal then
    Exit;
  Res.Completion := SqlOkResult(-1, CursorElapsed());
  Res.RowsDelivered := FRows;
  Res.FullyConsumed := True;
  EmitTerminal(Res);
end;

procedure TSqlObservedCursorRowSet.NoteEarlyClose;
var
  Res: TSqlCursorResult;
begin
  if FTerminal then
    Exit;
  Res.Completion := SqlOkResult(-1, CursorElapsed());
  Res.RowsDelivered := FRows;
  Res.FullyConsumed := False;
  EmitTerminal(Res);
end;

procedure TSqlObservedCursorRowSet.NoteAbandon;
var
  Res: TSqlCursorResult;
begin
  if FTerminal then
    Exit;
  Res.Completion.Outcome := sooFailed;
  Res.Completion.ElapsedNs := CursorElapsed();
  Res.Completion.ErrorType := 'TSqlObservedCursorRowSet';
  Res.Completion.SqlState := '';
  Res.Completion.OutcomeUnknown := True;
  Res.Completion.RowsAffected := -1;
  Res.Completion.PoolWaitTimedOut := False;
  Res.RowsDelivered := FRows;
  Res.FullyConsumed := False;
  EmitTerminal(Res);
end;

procedure TSqlObservedCursorRowSet.NoteFailure(E: Exception);
var
  Res: TSqlCursorResult;
begin
  if FTerminal then
    Exit;
  Res.Completion := SqlErrorResult(E, CursorElapsed(), False);
  Res.RowsDelivered := FRows;
  Res.FullyConsumed := False;
  EmitTerminal(Res);
end;

procedure TSqlObservedCursorRowSet.ReleaseOwnership;
begin
end;

function TSqlObservedCursorRowSet.GetColumns: TSqlColumnArray;
begin
  Result := FInner.GetColumns();
end;

procedure TSqlObservedCursorRowSet.DoClose;
begin
  try
    if FInner <> nil then
      FInner.Close();
  finally
    NoteEarlyClose();
  end;
end;

function TSqlObservedCursorRowSet.GetEnumerator: TSqlRowEnumerator;
begin
  if FEnumIssued then
    raise ESqlStateError.Create(
      'Row set is single-pass: a second enumerator is not allowed',
      'blaise-sql', 'enumerate', '', 0, sdRetire);
  if FTerminal then
    raise ESqlStateError.Create(
      'Row set is closed: no further iteration is possible',
      'blaise-sql', 'enumerate', '', 0, sdRetire);
  Result := TSqlObservedCursorEnumerator.Create(Self,
    FInner.GetEnumerator());
  FEnumIssued := True;
end;

function TSqlObservedCursorRowSet.ColumnCount: Int;
begin
  Result := FInner.ColumnCount();
end;

function TSqlObservedCursorRowSet.Column(
  AIndex: Int): TSqlColumn;
begin
  Result := FInner.Column(AIndex);
end;

{ TSqlObservedCursorEnumerator }

constructor TSqlObservedCursorEnumerator.Create(
  AOwner: TSqlObservedCursorRowSet; AInner: TSqlRowEnumerator);
begin
  inherited Create();
  FOwner := nil;
  FInner := nil;
  if AOwner = nil then
  begin
    FailObserved('observe',
      'Observed enumerator requires an owning row set');
    Exit;
  end;
  if AInner = nil then
  begin
    FailObserved('observe',
      'Observed enumerator requires a wrapped enumerator');
    Exit;
  end;
  FOwner := AOwner;
  FInner := AInner;
end;

destructor TSqlObservedCursorEnumerator.Destroy;
begin
  if FInner <> nil then
    FInner.Free();
  inherited Destroy();
end;

function TSqlObservedCursorEnumerator.MoveNext: Boolean;
begin
  if FOwner.FTerminal then
  begin
    Result := False;
    Exit;
  end;
  try
    Result := FInner.MoveNext();
  except
    on E: Exception do
    begin
      FOwner.NoteFailure(E);
      raise;
    end;
  end;
  if Result then
    FOwner.FRows := FOwner.FRows + 1
  else
    FOwner.NoteEof();
end;

function TSqlObservedCursorEnumerator.GetCurrent: TSqlRow;
begin
  Result := FInner.GetCurrent();
end;

{ TSqlObservedPooledRowSet }

constructor TSqlObservedPooledRowSet.Create(AInner: TSqlRowSet;
  const AQuery: TSqlObservationStart; AObserver: TSqlObserver;
  AQueryState: TSqlObserverState;
  ACheckout: TSqlObservedPooledConnection; AOwnsCheckout: Boolean);
begin
  FCheckout := nil;
  FOwnsCheckout := False;
  inherited Create(AInner, AQuery, AObserver, AQueryState);
  if ACheckout = nil then
  begin
    FailObserved('observe',
      'Observed pooled row set requires a checkout');
    Exit;
  end;
  FCheckout := ACheckout;
  FOwnsCheckout := AOwnsCheckout;
end;

{ On the pool convenience path the wrapper owns the implicit checkout
  and returns it here. On the explicit path the inner row set already
  settled the inner checkout for reuse; the observed checkout stays
  open for the caller, who closes it. }
procedure TSqlObservedPooledRowSet.ReleaseOwnership;
begin
  if FCheckout = nil then
    Exit;
  if not FOwnsCheckout then
    Exit;
  try
    FCheckout.Close();
  finally
    FCheckout.Free();
    FCheckout := nil;
  end;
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
