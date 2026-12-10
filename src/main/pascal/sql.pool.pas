{ blaise-sql — shareable connection pool.

  Unit Sql.Pool publishes TSqlPoolOptions and TSqlPool. One pool uses one
  connector and authentication identity, bounds the number of physical
  sessions, resets returned sessions when safe and retires sessions that
  cannot be proved reusable. Every checkout starts with the configured
  named-variable pattern, including when a physical session is reused.

  Pool creation and reset/retire work occur outside the accounting
  mutex. Waiters are handed sessions in order, closing wakes all waiters,
  and cancellation cannot lose or duplicate a reserved session. A pooled
  connection keeps one exclusive physical session for one checkout.

  Acquire(AOp) takes an explicit operation. The parameterless Acquire
  overload uses TSqlPoolOptions.DefaultOperation, or a deadline freshly
  computed from DefaultAcquireTimeoutMs when that option is non-negative.
  A pooled checkout inherits the pool default operation for its own
  parameterless operations.

  Design context: docs/design.adoc. Application use: docs/userguide.adoc. }

unit Sql.Pool;

interface

uses
  async.collections, async.fibers, async.mutex, Sql.Client, Sql.Core,
  Sql.Driver, Sql.Leases, Sql.Sets, Sql.Types, SysUtils;

type
  TSqlPoolOptions = record
    NamedVariablePattern: TSqlNamedVariablePattern;
    MaxSessions: Int;
    { Default operation for the parameterless Acquire: used verbatim
      when DefaultAcquireTimeoutMs is negative (the default). }
    DefaultOperation: TSqlOperation;
    { When >= 0, Acquire() builds a fresh deadline this many
      milliseconds from the call instead of using DefaultOperation
      (an absolute operation stored in options would expire while
      the pool lives). Set from config key acquire_timeout_ms. }
    DefaultAcquireTimeoutMs: Int64;
  end;

  { Shareable subclass of TSqlCommands. The pool is the object intended
    for simultaneous use; every other handle has exactly one logical
    owner at a time. Card P1 implements Acquire, the convenience
    command factories, Close and WaitDrained. }
  TSqlPool = class(TSqlCommands)
  private
    FConnector: TSqlConnector;
    FOptions: TSqlPoolOptions;
    FOwner: TSqlOwner;
    FMutex: TMutex;
    FReady: IBlockingQueue<TSqlDriverSession>;
    FTotal: Int;
    FCheckedOut: Int;
    FWaiters: Int;
    FClosed: Boolean;
    function PoolMax: Int;
    function TryTakeIdle(out ASession: TSqlDriverSession): Boolean;
    procedure ReleaseCreationSlot;
    procedure LeaveWaiter;
    procedure NoteRetired;
    procedure NoteAcquired;
    procedure NoteSettled;
    function RemainingMs(const AOp: TSqlOperation;
      out HasDeadline: Boolean): Int64;
    procedure PushIdle(ASession: TSqlDriverSession);
    procedure Forget(ASession: TSqlDriverSession);
    function AcquireSession(const AOp: TSqlOperation): TSqlDriverSession;
  public
    constructor Create(AConnector: TSqlConnector;
      const AOptions: TSqlPoolOptions);
    destructor Destroy; override;
    property Options: TSqlPoolOptions read FOptions;
    function DefaultPattern: TSqlNamedVariablePattern;
    { Pool-owned convenience factories. Each execution checks out one
      physical session and returns it afterwards. Acquire stays
      virtual so test doubles can override it. }
    function GetDefaultOperation: TSqlOperation; override;
    function Acquire(const AOp: TSqlOperation): TSqlConnection;
      overload; virtual;
    { Acquire with the pool's default operation (see options). }
    function Acquire: TSqlConnection; overload;
    { The operation Acquire() will use, built fresh at call time. }
    function AcquireOperationForDefault: TSqlOperation;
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
    { Stop admission and wake every waiter. Outstanding leases retire
      on return. Idempotent. }
    procedure Close;
    { Diagnostic accounting for shutdown and tests: sessions owned by
      the pool (checked out, idle or quarantined), idle sessions
      waiting for reuse, and threads parked in Acquire. }
    function ActiveSessions: Int;
    function IdleSessions: Int;
    function WaitingWaiters: Int;
    { Wait until every checked-out session has returned or been
      discarded. Returns True when drained, False when the operation
      deadline expires first. }
    function WaitDrained(const AOp: TSqlOperation): Boolean;
      overload;
    { Wait with the pool's default operation. }
    function WaitDrained: Boolean; overload;
  end;

function SqlDefaultPoolOptions: TSqlPoolOptions;

implementation

uses
  Sql.RowSets;

type
  TSqlPooledTransaction = class;

  { One exclusive pooled checkout: one physical session owned by one
    caller until Close. A fresh L1 checkout is minted whenever the
    previous one settled, so row sets and transactions share one
    ownership graph with the pool. }
  TSqlPooledConnection = class(TSqlConnection)
  private
    FPool: TSqlPool;
    FSession: TSqlDriverSession;
    FPort: TSqlSessionPort;
    FOwner: TSqlOwner;
    FCheckout: TSqlCheckout;
    FPattern: TSqlNamedVariablePattern;
    FTx: TSqlPooledTransaction;
    FSetBusy: Boolean;
    FClosed: Boolean;
    FReturned: Boolean;
    procedure EnsureCheckout(const AOperation: string);
    procedure RequireOpen(const AOperation: string);
    procedure RequireIdle(const AOperation: string);
    procedure RequireNoTx(const AOperation: string);
    procedure PoisonOnError(E: Exception);
    procedure PoisonNow(ADisposition: TSqlSessionDisposition);
    function ExecOnCheckout(const ASnap: TSqlStatementSnapshot;
      const AOp: TSqlOperation): TSqlCommandResult;
    function OpenOnCheckout(const ASnap: TSqlStatementSnapshot;
      const AOp: TSqlOperation): TSqlDriverCursor;
    procedure SettleForReturn;
  public
    constructor Create(APool: TSqlPool; ASession: TSqlDriverSession);
    destructor Destroy; override;
    function GetNamedVariablePattern: TSqlNamedVariablePattern;
      override;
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
  end;

  { Statement bound to one pooled connection (or its transaction).
    A pool-owned statement checks out one physical session per
    execution instead. }
  TSqlPooledConnStatement = class(TSqlStatement)
  private
    FConn: TSqlPooledConnection;
    FTx: TSqlPooledTransaction;
    procedure CheckTxUsable(const AOperation: string);
  public
    constructor Create(AConn: TSqlPooledConnection;
      ATx: TSqlPooledTransaction; AOwner: TSqlOwner;
      const ASql: string; APattern: TSqlNamedVariablePattern);
    function Query: TSqlRowSet; overload; override;
    function Query(const AOp: TSqlOperation): TSqlRowSet; overload;
      override;
    function Exec: TSqlCommandResult; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResult; overload;
      override;
  end;

  TSqlPooledConnBatch = class(TBatchStatement)
  private
    FConn: TSqlPooledConnection;
    FTx: TSqlPooledTransaction;
    procedure CheckTxUsable(const AOperation: string);
    function RunEntries(const AEntries: TSqlStatementSnapshotArray;
      const AOp: TSqlOperation): TSqlCommandResultArray;
    function RunOp(const AOp: TSqlOperation): TSqlCommandResultArray;
  public
    constructor Create(AConn: TSqlPooledConnection;
      ATx: TSqlPooledTransaction; AOwner: TSqlOwner;
      const ASql: string; APattern: TSqlNamedVariablePattern);
    function Exec: TSqlCommandResultArray; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResultArray; overload;
      override;
  end;

  { Pool-owned statement: each execution checks out one physical
    session and returns it afterwards. }
  TSqlPoolStatement = class(TSqlStatement)
  private
    FPool: TSqlPool;
    function ExecOnFresh(const ASnap: TSqlStatementSnapshot;
      const AOp: TSqlOperation): TSqlCommandResult;
    function QueryOp(const AOp: TSqlOperation): TSqlRowSet;
  public
    constructor Create(APool: TSqlPool; const ASql: string;
      APattern: TSqlNamedVariablePattern);
    function Query: TSqlRowSet; overload; override;
    function Query(const AOp: TSqlOperation): TSqlRowSet; overload;
      override;
    function Exec: TSqlCommandResult; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResult; overload;
      override;
  end;

  TSqlPoolBatch = class(TBatchStatement)
  private
    FPool: TSqlPool;
    function RunEntries(const AEntries: TSqlStatementSnapshotArray;
      const AOp: TSqlOperation): TSqlCommandResultArray;
    function RunOp(const AOp: TSqlOperation): TSqlCommandResultArray;
  public
    constructor Create(APool: TSqlPool; const ASql: string;
      APattern: TSqlNamedVariablePattern);
    function Exec: TSqlCommandResultArray; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResultArray; overload;
      override;
  end;

  { Transaction on a pooled checkout. Captures the checkout's pattern
    at begin; shares the T1 state machine with direct transactions. }
  TSqlPooledTransaction = class(TSqlTransaction)
  private
    FConn: TSqlPooledConnection;
    FOwner: TSqlOwner;
    FPattern: TSqlNamedVariablePattern;
    FTracker: TSqlTxTracker;
    FSavepoints: TSqlSavepointTracker;
    FParentGone: Boolean;
    procedure CheckParent(const AOperation: string);
    procedure CheckUsable(const AOperation: string);
    procedure DetachFromParent;
    procedure PoisonParentOnUnknown;
  public
    constructor Create(AConn: TSqlPooledConnection;
      APattern: TSqlNamedVariablePattern);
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
  end;

  { Row set that owns its pooled connection: EOF or Close returns the
    checkout, a failure retires it. Used by the pool-owned
    convenience Query path. }
  TSqlOwningRowSet = class(TSqlRowSet)
  private
    FInner: TSqlRowSet;
    FConn: TSqlPooledConnection;
    FDone: Boolean;
    procedure FinishOwned;
  public
    constructor Create(AInner: TSqlRowSet; AConn: TSqlPooledConnection);
    destructor Destroy; override;
    function GetColumns: TSqlColumnArray; override;
    procedure DoClose; override;
    function GetEnumerator: TSqlRowEnumerator; override;
    function ColumnCount: Int; override;
    function Column(AIndex: Int): TSqlColumn; override;
  end;

  TSqlOwningRowEnumerator = class(TSqlRowEnumerator)
  private
    FOwner: TSqlOwningRowSet;
    FInner: TSqlRowEnumerator;
  public
    constructor Create(AOwner: TSqlOwningRowSet;
      AInner: TSqlRowEnumerator);
    destructor Destroy; override;
    function MoveNext: Boolean; override;
    function GetCurrent: TSqlRow; override;
  end;

  { Set leases over pooled checkouts (cards C1/C2). The pool-target
    lease acquires a pooled connection (lazily for unnamed sets,
    immediately for named ones); the joined lease runs on a live
    pooled transaction. }
  TSqlPooledSetLease = class(TSqlSetLease)
  private
    FPool: TSqlPool;
    FConn: TSqlPooledConnection;
    FOwnsConn: Boolean;
    FName: string;
    FTxBegun: Boolean;
    FEstablished: Boolean;
    procedure EnsureConn(const AOp: TSqlOperation);
  public
    constructor Create(APool: TSqlPool; AEager: Boolean;
      const AOp: TSqlOperation; const AName: string);
    constructor CreateForConn(AConn: TSqlPooledConnection;
      const AName: string);
    destructor Destroy; override;
    function LeaseSession: TSqlDriverSession; override;
    function LeaseGuard: TSqlLeaseGuard; override;
    function IsJoined: Boolean; override;
    procedure EnsureAcquired(const AOp: TSqlOperation); override;
    procedure BeginOwnedTx(const AOp: TSqlOperation); override;
    procedure CommitOwnedTx(const AOp: TSqlOperation); override;
    procedure RollbackOwnedTx(const AOp: TSqlOperation); override;
    function HasSavepoint: Boolean; override;
    function SavepointName: string; override;
    procedure EstablishSavepoint(const AOp: TSqlOperation); override;
    procedure RecoverToSavepoint(const AOp: TSqlOperation); override;
    procedure ReleaseSavepointScope(const AOp: TSqlOperation); override;
    procedure AbandonSavepointScope(const AOp: TSqlOperation); override;
    procedure NoteJoinedFailure; override;
    function LeaseLive: Boolean; override;
    procedure ReleaseLease; override;
    procedure RetireLease(ADisposition: TSqlSessionDisposition);
      override;
  end;

  TSqlPooledJoinedLease = class(TSqlSetLease)
  private
    FTx: TSqlPooledTransaction;
    FName: string;
  public
    constructor Create(ATx: TSqlPooledTransaction; const AName: string);
    function LeaseSession: TSqlDriverSession; override;
    function LeaseGuard: TSqlLeaseGuard; override;
    function IsJoined: Boolean; override;
    procedure EnsureAcquired(const AOp: TSqlOperation); override;
    procedure BeginOwnedTx(const AOp: TSqlOperation); override;
    procedure CommitOwnedTx(const AOp: TSqlOperation); override;
    procedure RollbackOwnedTx(const AOp: TSqlOperation); override;
    function HasSavepoint: Boolean; override;
    function SavepointName: string; override;
    procedure EstablishSavepoint(const AOp: TSqlOperation); override;
    procedure RecoverToSavepoint(const AOp: TSqlOperation); override;
    procedure ReleaseSavepointScope(const AOp: TSqlOperation); override;
    procedure AbandonSavepointScope(const AOp: TSqlOperation); override;
    procedure NoteJoinedFailure; override;
    function LeaseLive: Boolean; override;
    procedure ReleaseLease; override;
    procedure RetireLease(ADisposition: TSqlSessionDisposition);
      override;
  end;

function SqlDefaultPoolOptions: TSqlPoolOptions;
begin
  Result.NamedVariablePattern := ColonPrefix;
  Result.MaxSessions := 10;
  Result.DefaultOperation := SqlNoDeadline();
  Result.DefaultAcquireTimeoutMs := -1;
end;

procedure SwallowException(E: Exception);
begin
end;

procedure FailPoolClosed(const AOp: string);
begin
  raise ESqlStateError.Create('Pool is closed', 'blaise-sql', AOp,
    '', 0, sdUsable);
end;

procedure FailPoolTimeout(const AOp: string);
begin
  raise ESqlTimeoutError.Create(
    'Timed out waiting for a pooled session', 'blaise-sql', AOp,
    '', 0, sdUsable);
end;

function PoolSnapshot(AOwner: TSqlOwner; const ASql: string;
  APattern: TSqlNamedVariablePattern;
  const AParams: array of TSqlParam): TSqlStatementSnapshot;
var
  I: Int;
begin
  SqlCheckNoDuplicateParams(AParams);
  SetLength(Result.Bindings, Length(AParams));
  Result.Sql := ASql;
  Result.Pattern := APattern;
  Result.Owner := AOwner;
  for I := 0 to High(AParams) do
  begin
    if AParams[I].Name = '' then
      raise ESqlBindingError.Create(
        'One-shot call requires a non-empty parameter name',
        'blaise-sql', 'bind', '', 0, sdUsable);
    if not AParams[I].Value.Exists then
      raise ESqlBindingError.Create(
        'Cannot bind Missing as a SQL parameter: ' + AParams[I].Name,
        'blaise-sql', 'bind', '', 0, sdUsable);
    Result.Bindings[I] := SqlNamedBinding(AParams[I].Name,
      AParams[I].Value);
  end;
end;

{ TSqlPool }

constructor TSqlPool.Create(AConnector: TSqlConnector;
  const AOptions: TSqlPoolOptions);
begin
  inherited Create();
  { Managed handles start safe so Destroy tolerates a failed
    construction. A nil connector is allowed here for contract
    doubles; the first real acquisition dereferences it. }
  FConnector := nil;
  FOwner := nil;
  FMutex := nil;
  FReady := nil;
  FTotal := 0;
  FCheckedOut := 0;
  FWaiters := 0;
  FClosed := False;
  if AOptions.MaxSessions < 1 then
    raise ESqlBindingError.Create(
      'Pool MaxSessions must be at least one', 'blaise-sql', 'pool',
      '', 0, sdUsable);
  FConnector := AConnector;
  FOptions := AOptions;
  FOwner := TSqlOwner.Create(NextOwnerId());
  FMutex := TMutex.Create();
  FReady := TBlockingQueue<TSqlDriverSession>.Create(
    Int32(AOptions.MaxSessions));
end;

destructor TSqlPool.Destroy;
begin
  try
    Close();
  except
    on E: Exception do
      SwallowException(E);
  end;
  FReady := nil;
  if FMutex <> nil then
    FMutex.Free();
  if FOwner <> nil then
    FOwner.Free();
  inherited Destroy();
end;

function TSqlPool.DefaultPattern: TSqlNamedVariablePattern;
begin
  Result := FOptions.NamedVariablePattern;
end;

function TSqlPool.PoolMax: Int;
begin
  Result := FOptions.MaxSessions;
end;

function TSqlPool.TryTakeIdle(
  out ASession: TSqlDriverSession): Boolean;
begin
  Result := FReady.TryTake(ASession);
end;

procedure TSqlPool.ReleaseCreationSlot;
begin
  FMutex.Lock();
  try
    FTotal := FTotal - 1;
  finally
    FMutex.Unlock();
  end;
end;

{ Remaining milliseconds under the operation's absolute monotonic
  deadline. HasDeadline is False for a wait without a deadline. }
function TSqlPool.RemainingMs(const AOp: TSqlOperation;
  out HasDeadline: Boolean): Int64;
begin
  HasDeadline := AOp.HasDeadline;
  if not HasDeadline then
  begin
    Result := 0;
    Exit;
  end;
  Result := (AOp.DeadlineNs - MonotonicNowNs()) div Int64(1000000);
end;

procedure TSqlPool.PushIdle(ASession: TSqlDriverSession);
var
  Open: Boolean;
begin
  FMutex.Lock();
  try
    Open := not FClosed;
  finally
    FMutex.Unlock();
  end;
  if Open then
  begin
    try
      FReady.Put(ASession);
      Exit;
    except
      on E: Exception do
        SwallowException(E);
    end;
  end;
  Forget(ASession);
end;

procedure TSqlPool.Forget(ASession: TSqlDriverSession);
begin
  try
    ASession.Discard();
  except
    on E: Exception do
      SwallowException(E);
  end;
  NoteRetired();
end;

{ Restore one unit of the monotonic creation budget. The session
  behind it is already gone (discarded by a checkout retirement or
  never created); this only fixes the accounting. }
procedure TSqlPool.NoteRetired;
begin
  FMutex.Lock();
  try
    FTotal := FTotal - 1;
  finally
    FMutex.Unlock();
  end;
end;

{ One more session handed out: it stays outstanding until the
  checkout that owns it settles. }
procedure TSqlPool.NoteAcquired;
begin
  FMutex.Lock();
  try
    FCheckedOut := FCheckedOut + 1;
  finally
    FMutex.Unlock();
  end;
end;

{ A checkout settled (returned for reuse or discarded): its session
  is no longer outstanding. Exactly once per checkout. }
procedure TSqlPool.NoteSettled;
begin
  FMutex.Lock();
  try
    if FCheckedOut > 0 then
      FCheckedOut := FCheckedOut - 1;
  finally
    FMutex.Unlock();
  end;
end;

{ Acquire one physical session: reuse an idle one (reset outside the
  mutex), create a new one under the monotonic budget, or wait behind
  the other waiters. Only accounting ever holds the mutex: TryTake is
  non-parking, and Take/TakeWithin/Open/ResetForReuse all run outside
  it. A newcomer never steals an idle session while other waiters are
  parked. Cancellation propagates as the delivered-once
  EFiberCancelled; closing the pool wakes every waiter with a
  closed-pool error. A reservation or reset failure restores the
  budget before propagating. }
function TSqlPool.AcquireSession(
  const AOp: TSqlOperation): TSqlDriverSession;
var
  S: TSqlDriverSession;
  AmWaiter: Boolean;
  HasDeadline: Boolean;
  Rem: Int64;
  Slice: Int32;
  Got: Boolean;
  Took, Reserved, ResetOk: Boolean;
begin
  Result := nil;
  AmWaiter := False;
  while True do
  begin
    { Accounting phase: short, never parks, never touches the
      driver. }
    FMutex.Lock();
    if FClosed then
    begin
      if AmWaiter then
        FWaiters := FWaiters - 1;
      FMutex.Unlock();
      FailPoolClosed('acquire');
      Exit;
    end;
    Took := False;
    if (FWaiters = 0) or (AmWaiter and (FWaiters = 1)) then
      Took := TryTakeIdle(S);
    Reserved := False;
    if (not Took) and (FTotal < PoolMax()) then
    begin
      FTotal := FTotal + 1;
      Reserved := True;
    end;
    if (not Took) and (not Reserved) and (not AmWaiter) then
    begin
      AmWaiter := True;
      FWaiters := FWaiters + 1;
    end;
    if AmWaiter and (Took or Reserved) then
    begin
      FWaiters := FWaiters - 1;
      AmWaiter := False;
    end;
    Rem := RemainingMs(AOp, HasDeadline);
    if (not Took) and (not Reserved) and HasDeadline and (Rem <= 0) then
    begin
      FWaiters := FWaiters - 1;
      AmWaiter := False;
      FMutex.Unlock();
      FailPoolTimeout('acquire');
      Exit;
    end;
    FMutex.Unlock();
    { Action phase outside the mutex. }
    if Took then
    begin
      ResetOk := True;
      try
        S.ResetForReuse(SqlNoDeadline());
      except
        on E: Exception do
        begin
          Forget(S);
          ResetOk := False;
        end;
      end;
      if not ResetOk then
        Continue;
      FMutex.Lock();
      if FClosed then
      begin
        FMutex.Unlock();
        Forget(S);
        FailPoolClosed('acquire');
        Exit;
      end;
      FMutex.Unlock();
      NoteAcquired();
      Result := S;
      Exit;
    end;
    if Reserved then
    begin
      try
        S := FConnector.Open(AOp);
      except
        on E: Exception do
        begin
          ReleaseCreationSlot();
          raise;
        end;
      end;
      { A close racing the connect must not leak the session: it is
        discarded and the budget restored before reporting closed. }
      FMutex.Lock();
      if FClosed then
      begin
        FMutex.Unlock();
        Forget(S);
        FailPoolClosed('acquire');
        Exit;
      end;
      FMutex.Unlock();
      NoteAcquired();
      Result := S;
      Exit;
    end;
    if not HasDeadline then
    begin
      try
        S := FReady.Take();
      except
        on E: EFiberCancelled do
        begin
          LeaveWaiter();
          raise;
        end;
        on E: Exception do
        begin
          LeaveWaiter();
          FailPoolClosed('acquire');
          Exit;
        end;
      end;
      LeaveWaiter();
      AmWaiter := False;
      ResetOk := True;
      try
        S.ResetForReuse(SqlNoDeadline());
      except
        on E: Exception do
        begin
          Forget(S);
          ResetOk := False;
        end;
      end;
      if not ResetOk then
        Continue;
      FMutex.Lock();
      if FClosed then
      begin
        FMutex.Unlock();
        Forget(S);
        FailPoolClosed('acquire');
        Exit;
      end;
      FMutex.Unlock();
      NoteAcquired();
      Result := S;
      Exit;
    end;
    if Rem > 60000 then
      Slice := 60000
    else
      Slice := Int32(Rem);
    try
      Got := FReady.TakeWithin(Slice, S);
    except
      on E: EFiberCancelled do
      begin
        LeaveWaiter();
        raise;
      end;
      on E: Exception do
      begin
        LeaveWaiter();
        FailPoolClosed('acquire');
        Exit;
      end;
    end;
    if Got then
    begin
      LeaveWaiter();
      AmWaiter := False;
      ResetOk := True;
      try
        S.ResetForReuse(SqlNoDeadline());
      except
        on E: Exception do
        begin
          Forget(S);
          ResetOk := False;
        end;
      end;
      if not ResetOk then
        Continue;
      FMutex.Lock();
      if FClosed then
      begin
        FMutex.Unlock();
        Forget(S);
        FailPoolClosed('acquire');
        Exit;
      end;
      FMutex.Unlock();
      NoteAcquired();
      Result := S;
      Exit;
    end;
  end;
end;

{ Drop one waiter registration. Called when a parked wait ends for
  any reason (item, timeout slice, cancellation, close). }
procedure TSqlPool.LeaveWaiter;
begin
  FMutex.Lock();
  try
    if FWaiters > 0 then
      FWaiters := FWaiters - 1;
  finally
    FMutex.Unlock();
  end;
end;

function TSqlPool.Acquire(const AOp: TSqlOperation): TSqlConnection;
begin
  Result := TSqlPooledConnection.Create(Self, AcquireSession(AOp));
  { A pooled checkout inherits the pool's default operation for its
    own parameterless calls (BeginTransaction). }
  Result.DefaultOperation := FOptions.DefaultOperation;
end;

function TSqlPool.GetDefaultOperation: TSqlOperation;
begin
  Result := AcquireOperationForDefault();
end;

function TSqlPool.AcquireOperationForDefault: TSqlOperation;
begin
  if FOptions.DefaultAcquireTimeoutMs >= 0 then
    Result := SqlDeadline(MonotonicNowNs() +
      FOptions.DefaultAcquireTimeoutMs * Int64(1000000))
  else
    Result := FOptions.DefaultOperation;
end;

function TSqlPool.Acquire: TSqlConnection;
begin
  Result := Acquire(AcquireOperationForDefault());
end;

function TSqlPool.CreateCommandSet: TSqlCommandSet;
var
  Lease: TSqlPooledSetLease;
begin
  Lease := TSqlPooledSetLease.Create(Self, False, AcquireOperationForDefault(),
    '');
  Result := NewCommandSet(Lease, FOwner, '', AcquireOperationForDefault());
end;

function TSqlPool.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
var
  Lease: TSqlPooledSetLease;
begin
  { Named overloads reject an empty name up front (and enforce
    the portable length limit) with zero driver calls. }
  SqlCheckSavepointName(ASavepointName);
  Lease := TSqlPooledSetLease.Create(Self, True, AcquireOperationForDefault(),
    ASavepointName);
  Result := NewCommandSet(Lease, FOwner, ASavepointName,
    AcquireOperationForDefault());
end;

function TSqlPool.CreateCommandSet(const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
var
  Lease: TSqlPooledSetLease;
begin
  { Named overloads reject an empty name up front (and enforce
    the portable length limit) with zero driver calls. }
  SqlCheckSavepointName(ASavepointName);
  Lease := TSqlPooledSetLease.Create(Self, True, AOp,
    ASavepointName);
  Result := NewCommandSet(Lease, FOwner, ASavepointName, AOp);
end;

function TSqlPool.Prepare(const ASql: string): TSqlStatement;
begin
  Result := TSqlPoolStatement.Create(Self, ASql,
    FOptions.NamedVariablePattern);
end;

function TSqlPool.PrepareBatch(const ASql: string): TBatchStatement;
begin
  Result := TSqlPoolBatch.Create(Self, ASql,
    FOptions.NamedVariablePattern);
end;

function TSqlPool.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
var
  Conn: TSqlPooledConnection;
begin
  Conn := TSqlPooledConnection.Create(Self, AcquireSession(AOp));
  try
    Result := Conn.ExecOnCheckout(PoolSnapshot(Conn.FOwner, ASql,
      FOptions.NamedVariablePattern, AParams), AOp);
  finally
    Conn.Free();
  end;
end;

function TSqlPool.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
var
  Conn: TSqlPooledConnection;
  Inner: TSqlRowSet;
  Cursor: TSqlDriverCursor;
begin
  Conn := TSqlPooledConnection.Create(Self, AcquireSession(AOp));
  try
    Cursor := Conn.OpenOnCheckout(PoolSnapshot(Conn.FOwner, ASql,
      FOptions.NamedVariablePattern, AParams), AOp);
    Inner := NewSqlRowSet(Conn.FCheckout, Cursor,
      DriverColumns(Cursor), AOp);
    Result := TSqlOwningRowSet.Create(Inner, Conn);
  except
    on E: Exception do
    begin
      Conn.Free();
      raise;
    end;
  end;
end;

procedure TSqlPool.Close;
var
  S: TSqlDriverSession;
begin
  if (FMutex = nil) or (FReady = nil) then
    Exit;
  FMutex.Lock();
  try
    if FClosed then
      Exit;
    FClosed := True;
  finally
    FMutex.Unlock();
  end;
  { Wake every waiter outside the mutex; a closed queue drains before
    reporting empty, and every waiter re-checks FClosed. }
  try
    FReady.Close();
  except
    on E: Exception do
      SwallowException(E);
  end;
  { Discard idle sessions: a closed pool never lends again. A waiter
    racing the drain still ends consistently: it either takes a
    session and discards it on the closed check, or takes nothing. }
  while FReady.TryTake(S) do
  begin
    try
      S.Discard();
    except
      on E: Exception do
        SwallowException(E);
    end;
    NoteRetired();
  end;
end;

function TSqlPool.ActiveSessions: Int;
begin
  if FMutex = nil then
  begin
    Result := 0;
    Exit;
  end;
  FMutex.Lock();
  try
    Result := FTotal;
  finally
    FMutex.Unlock();
  end;
end;

function TSqlPool.IdleSessions: Int;
begin
  if FReady = nil then
  begin
    Result := 0;
    Exit;
  end;
  Result := FReady.Count;
end;

function TSqlPool.WaitingWaiters: Int;
begin
  if FMutex = nil then
  begin
    Result := 0;
    Exit;
  end;
  FMutex.Lock();
  try
    Result := FWaiters;
  finally
    FMutex.Unlock();
  end;
end;

{ Wait until no checkout is outstanding: every acquired session
  has been returned for reuse or discarded. Idle sessions do not
  block the drain. }
function TSqlPool.WaitDrained: Boolean;
begin
  Result := WaitDrained(AcquireOperationForDefault());
end;

function TSqlPool.WaitDrained(const AOp: TSqlOperation): Boolean;
var
  HasDeadline: Boolean;
  Empty: Boolean;
begin
  while True do
  begin
    FMutex.Lock();
    try
      Empty := FCheckedOut = 0;
    finally
      FMutex.Unlock();
    end;
    if Empty then
    begin
      Result := True;
      Exit;
    end;
    if RemainingMs(AOp, HasDeadline) <= 0 then
    begin
      if not HasDeadline then
      begin
        Sleep(5);
        Continue;
      end;
      Result := False;
      Exit;
    end;
    Sleep(5);
  end;
end;

{ Projected columns of a freshly opened driver cursor. }
function DriverColumns(ACursor: TSqlDriverCursor): TSqlColumnArray;
var
  I: Int;
begin
  SetLength(Result, ACursor.ColumnCount());
  for I := 0 to High(Result) do
    Result[I] := ACursor.Column(I);
end;

{ TSqlPooledConnection }

constructor TSqlPooledConnection.Create(APool: TSqlPool;
  ASession: TSqlDriverSession);
begin
  inherited Create();
  FPool := APool;
  FSession := ASession;
  FPort := TSqlSessionPort.Create(ASession);
  FOwner := TSqlOwner.Create(NextOwnerId());
  FCheckout := nil;
  FPattern := APool.DefaultPattern();
  FTx := nil;
  FSetBusy := False;
  FClosed := False;
  FReturned := False;
end;

destructor TSqlPooledConnection.Destroy;
begin
  try
    Close();
  except
    on E: Exception do
      SwallowException(E);
  end;
  if FCheckout <> nil then
    FCheckout.Free();
  FPort.Free();
  FOwner.Free();
  inherited Destroy();
end;

{ Mint a fresh L1 checkout whenever the previous one settled, so a
  consumed row set never wedges the connection. The old checkout
  stays alive for whoever retains it. }
procedure TSqlPooledConnection.EnsureCheckout(
  const AOperation: string);
var
  Old: TSqlCheckout;
begin
  if (FCheckout <> nil) and (FCheckout.State = lsActive) then
    Exit;
  Old := FCheckout;
  FCheckout := TSqlCheckout.Create(FSession, FOwner, 1);
  { A generation minted under an active transaction stays reset-free:
    row sets closing on it settle without touching the tx-owned
    session (card T1 over card R2). }
  if FTx <> nil then
    FCheckout.SuppressReset := True;
  if Old <> nil then
    Old.Free();
end;

procedure TSqlPooledConnection.RequireOpen(const AOperation: string);
begin
  if FClosed or FReturned then
    raise ESqlStateError.Create('Connection is closed', 'blaise-sql',
      AOperation, '', 0, sdUsable);
end;

procedure TSqlPooledConnection.RequireIdle(const AOperation: string);
begin
  EnsureCheckout(AOperation);
  FCheckout.CheckLive(AOperation);
  if FCheckout.CursorAttached then
    raise ESqlStateError.Create(
      'Connection has an open row set; close it before issuing another command',
      'blaise-sql', AOperation, '', 0, sdUsable);
  if FSetBusy then
    raise ESqlStateError.Create(
      'Connection is executing a command set', 'blaise-sql',
      AOperation, '', 0, sdUsable);
end;

procedure TSqlPooledConnection.RequireNoTx(const AOperation: string);
begin
  if FTx <> nil then
    raise ESqlStateError.Create(
      'Connection has an active transaction; use the transaction handle',
      'blaise-sql', AOperation, '', 0, sdUsable);
end;

{ Classify a failed wire call: poisoned sessions retire the
  connection, usable ones keep it. A retired checkout already
  discarded its session, so only the budget is restored for it. }
procedure TSqlPooledConnection.PoisonOnError(E: Exception);
var
  Disposition: TSqlSessionDisposition;
begin
  if E is ESqlError then
    Disposition := ESqlError(E).Disposition
  else
    Disposition := sdRetire;
  if FCheckout <> nil then
  begin
    try
      FCheckout.FailWire(E);
    except
      on F: Exception do
        SwallowException(F);
    end;
  end;
  if (Disposition <> sdUsable) and (not FReturned) then
  begin
    FClosed := True;
    FReturned := True;
    if (FCheckout <> nil) and (FCheckout.State = lsRetired) then
      FPool.NoteRetired()
    else
      FPool.Forget(FSession);
    FPool.NoteSettled();
  end;
end;

function TSqlPooledConnection.ExecOnCheckout(
  const ASnap: TSqlStatementSnapshot;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  RequireOpen('exec');
  RequireIdle('exec');
  try
    Result := FPort.ExecCommand(FOwner, FCheckout.Guard, ASnap, AOp);
  except
    on E: Exception do
    begin
      PoisonOnError(E);
      raise;
    end;
  end;
end;

function TSqlPooledConnection.OpenOnCheckout(
  const ASnap: TSqlStatementSnapshot;
  const AOp: TSqlOperation): TSqlDriverCursor;
begin
  RequireOpen('query');
  RequireIdle('query');
  try
    Result := FPort.OpenCursor(FOwner, FCheckout.Guard, ASnap, AOp);
  except
    on E: Exception do
    begin
      PoisonOnError(E);
      raise;
    end;
  end;
end;

{ Return the session to the pool: reset it for reuse when the
  checkout finished clean, discard it otherwise. A retired checkout
  already discarded its session, so only the budget is restored for
  it. Non-raising so Close and destruction stay safe. }
procedure TSqlPooledConnection.SettleForReturn;
var
  Released, Gone: Boolean;
begin
  Released := False;
  Gone := False;
  if FCheckout = nil then
  begin
      Released := True;
  end
  else if FCheckout.State = lsActive then
  begin
    if FCheckout.CursorAttached then
    begin
      { Live rows at Close: the session cannot be drained safely. }
          try
        FCheckout.Retire(sdRetire);
      except
        on E: Exception do
          SwallowException(E);
      end;
      Gone := True;
    end
    else
    begin
          try
        NonCancellable(procedure
          begin
            FCheckout.ReleaseReusable(SqlNoDeadline());
          end);
        Released := True;
      except
        on E: Exception do
          SwallowException(E);
      end;
      if not Released then
      begin
              Gone := True;
      end;
    end;
  end
  else if FCheckout.State = lsReleased then
  begin
      Released := True;
  end
  else
  begin
      Gone := True;
  end;
  if Released then
    FPool.PushIdle(FSession)
  else
  begin
    if not Gone then
      FPool.Forget(FSession)
    else
      FPool.NoteRetired();
  end;
  FPool.NoteSettled();
  FReturned := True;
end;

{ Discard the session immediately with retire semantics: used when a
  command set decides the reservation is unrecoverable. The budget
  is restored without a second discard. }
procedure TSqlPooledConnection.PoisonNow(
  ADisposition: TSqlSessionDisposition);
begin
  FSetBusy := False;
  if FReturned then
  begin
    FClosed := True;
    Exit;
  end;
  FReturned := True;
  FClosed := True;
  if (FCheckout <> nil) and (FCheckout.State = lsActive) then
  begin
    try
      FCheckout.Retire(ADisposition);
    except
      on E: Exception do
        SwallowException(E);
    end;
    FPool.NoteRetired();
  end
  else if (FCheckout <> nil) and (FCheckout.State = lsReleased) then
  begin
    try
      FSession.Discard();
    except
      on E: Exception do
        SwallowException(E);
    end;
    FPool.NoteRetired();
  end
  else if FCheckout = nil then
    FPool.Forget(FSession)
  else
    FPool.NoteRetired();
  FPool.NoteSettled();
end;

function TSqlPooledConnection.GetNamedVariablePattern:
  TSqlNamedVariablePattern;
begin
  Result := FPattern;
end;

procedure TSqlPooledConnection.SetNamedVariablePattern(
  APattern: TSqlNamedVariablePattern);
begin
  FPattern := APattern;
end;

function TSqlPooledConnection.BeginTransaction(
  const AOptions: TSqlTxOptions;
  const AOp: TSqlOperation): TSqlTransaction;
var
  Tx: TSqlPooledTransaction;
begin
  RequireOpen('begin');
  RequireIdle('begin');
  RequireNoTx('begin');
  FSession.BeginTx(AOptions, AOp);
  Tx := TSqlPooledTransaction.Create(Self, FPattern);
  Tx.SetBeginOperation(AOp);
  FTx := Tx;
  { The session is now transaction-owned: row sets closing on the
    live checkout settle without resetting it. }
  if FCheckout <> nil then
    FCheckout.SuppressReset := True;
  Result := Tx;
end;

function TSqlPooledConnection.Capability(
  AFactory: TSqlCapabilityFactory): TSqlCapability;
begin
  RequireOpen('capability');
  EnsureCheckout('capability');
  if AFactory = nil then
    raise ESqlBindingError.Create('Capability factory is nil',
      'blaise-sql', 'capability', '', 0, sdUsable);
  Result := FCheckout.Capability(AFactory);
end;

function TSqlPooledConnection.CreateCommandSet: TSqlCommandSet;
var
  Lease: TSqlPooledSetLease;
begin
  RequireOpen('create-command-set');
  RequireIdle('create-command-set');
  RequireNoTx('create-command-set');
  Lease := TSqlPooledSetLease.CreateForConn(Self, '');
  Result := NewCommandSet(Lease, FOwner, '', DefaultOperation);
end;

function TSqlPooledConnection.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
var
  Lease: TSqlPooledSetLease;
begin
  { Named overloads reject an empty name up front (and enforce
    the portable length limit) with zero driver calls. }
  SqlCheckSavepointName(ASavepointName);
  RequireOpen('create-command-set');
  RequireIdle('create-command-set');
  RequireNoTx('create-command-set');
  Lease := TSqlPooledSetLease.CreateForConn(Self, ASavepointName);
  Result := NewCommandSet(Lease, FOwner, ASavepointName,
    DefaultOperation);
end;

function TSqlPooledConnection.CreateCommandSet(
  const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
var
  Lease: TSqlPooledSetLease;
begin
  { Named overloads reject an empty name up front (and enforce
    the portable length limit) with zero driver calls. }
  SqlCheckSavepointName(ASavepointName);
  RequireOpen('create-command-set');
  RequireIdle('create-command-set');
  RequireNoTx('create-command-set');
  Lease := TSqlPooledSetLease.CreateForConn(Self, ASavepointName);
  Result := NewCommandSet(Lease, FOwner, ASavepointName, AOp);
end;

function TSqlPooledConnection.Prepare(
  const ASql: string): TSqlStatement;
begin
  RequireOpen('prepare');
  RequireNoTx('prepare');
  Result := TSqlPooledConnStatement.Create(Self, nil, FOwner, ASql,
    FPattern);
end;

function TSqlPooledConnection.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  RequireOpen('prepare');
  RequireNoTx('prepare');
  Result := TSqlPooledConnBatch.Create(Self, nil, FOwner, ASql,
    FPattern);
end;

function TSqlPooledConnection.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  RequireNoTx('exec');
  Result := ExecOnCheckout(PoolSnapshot(FOwner, ASql, FPattern,
    AParams), AOp);
end;

function TSqlPooledConnection.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
var
  Cursor: TSqlDriverCursor;
begin
  RequireNoTx('query');
  Cursor := OpenOnCheckout(PoolSnapshot(FOwner, ASql, FPattern,
    AParams), AOp);
  Result := NewSqlRowSet(FCheckout, Cursor, DriverColumns(Cursor),
    AOp);
end;

procedure TSqlPooledConnection.Close;
var
  Tx: TSqlPooledTransaction;
begin
  if FReturned then
    Exit;
  if (FPool = nil) or (FSession = nil) then
  begin
    FReturned := True;
    FClosed := True;
    Exit;
  end;
  Tx := FTx;
  FTx := nil;
  if Tx <> nil then
  begin
    Tx.FParentGone := True;
    try
      Tx.FTracker.MarkRolledBack();
    except
      on E: Exception do
        SwallowException(E);
    end;
  end;
  try
    SettleForReturn();
  except
    on E: Exception do
      SwallowException(E);
  end;
  FClosed := True;
end;

{ TSqlPooledConnStatement }

constructor TSqlPooledConnStatement.Create(
  AConn: TSqlPooledConnection; ATx: TSqlPooledTransaction;
  AOwner: TSqlOwner; const ASql: string;
  APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FConn := AConn;
  FTx := ATx;
  if ATx <> nil then
    InitBindings(AOwner, ASql, APattern)
  else
    InitBindings(AConn.FOwner, ASql, APattern);
end;

procedure TSqlPooledConnStatement.CheckTxUsable(const AOperation: string);
begin
  if FTx <> nil then
    FTx.CheckUsable(AOperation);
end;

function TSqlPooledConnStatement.Exec: TSqlCommandResult;
begin
  CheckTxUsable('exec');
  try
    Result := FConn.ExecOnCheckout(Snapshot(), SqlNoDeadline());
  except
    on E: Exception do
    begin
      if FTx <> nil then
        FTx.FTracker.NoteCommandFailure();
      raise;
    end;
  end;
end;

function TSqlPooledConnStatement.Exec(
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  CheckTxUsable('exec');
  try
    Result := FConn.ExecOnCheckout(Snapshot(), AOp);
  except
    on E: Exception do
    begin
      if FTx <> nil then
        FTx.FTracker.NoteCommandFailure();
      raise;
    end;
  end;
end;

function TSqlPooledConnStatement.Query: TSqlRowSet;
var
  Cursor: TSqlDriverCursor;
begin
  CheckTxUsable('query');
  Cursor := FConn.OpenOnCheckout(Snapshot(), SqlNoDeadline());
  Result := NewSqlRowSet(FConn.FCheckout, Cursor,
    DriverColumns(Cursor), SqlNoDeadline());
end;

function TSqlPooledConnStatement.Query(
  const AOp: TSqlOperation): TSqlRowSet;
var
  Cursor: TSqlDriverCursor;
begin
  CheckTxUsable('query');
  Cursor := FConn.OpenOnCheckout(Snapshot(), AOp);
  Result := NewSqlRowSet(FConn.FCheckout, Cursor,
    DriverColumns(Cursor), AOp);
end;

{ TSqlPooledConnBatch }

constructor TSqlPooledConnBatch.Create(AConn: TSqlPooledConnection;
  ATx: TSqlPooledTransaction; AOwner: TSqlOwner; const ASql: string;
  APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FConn := AConn;
  FTx := ATx;
  if ATx <> nil then
    InitBindings(AOwner, ASql, APattern)
  else
    InitBindings(AConn.FOwner, ASql, APattern);
end;

procedure TSqlPooledConnBatch.CheckTxUsable(const AOperation: string);
begin
  if FTx <> nil then
    FTx.CheckUsable(AOperation);
end;

function TSqlPooledConnBatch.RunEntries(
  const AEntries: TSqlStatementSnapshotArray;
  const AOp: TSqlOperation): TSqlCommandResultArray;
var
  Bound: array of TSqlBoundCommand;
  I: Int;
begin
  Result := nil;
  SetLength(Bound, Length(AEntries));
  for I := 0 to High(AEntries) do
  begin
    try
      Bound[I] := SqlBindEntry(FConn.FSession, AEntries[I], AOp);
    except
      on E: Exception do
      begin
        if FTx <> nil then
          FTx.FTracker.NoteCommandFailure();
        SqlNoteBatchFailure(E, I, 0);
        raise;
      end;
    end;
  end;
  try
    Result := SqlRunBatchEntries(FConn.FSession, Bound, AOp);
  except
    on E: Exception do
    begin
      if FTx <> nil then
        FTx.FTracker.NoteCommandFailure();
      raise;
    end;
  end;
end;

function TSqlPooledConnBatch.Exec: TSqlCommandResultArray;
begin
  Result := RunOp(SqlNoDeadline());
end;

function TSqlPooledConnBatch.Exec(
  const AOp: TSqlOperation): TSqlCommandResultArray;
begin
  Result := RunOp(AOp);
end;

function TSqlPooledConnBatch.RunOp(
  const AOp: TSqlOperation): TSqlCommandResultArray;
var
  Entries: TSqlStatementSnapshotArray;
  I: Int;
begin
  CheckTxUsable('batch-exec');
  FConn.RequireOpen('batch-exec');
  FConn.RequireIdle('batch-exec');
  if Length(FBindings) > 0 then
    raise ESqlBindingError.Create(
      'Batch has an unfinished entry: call AddBatch() before Exec()',
      'blaise-sql', 'batch-exec', '', 0, sdUsable);
  for I := 0 to High(FQueue) do
    SqlValidateEntryPure(FQueue[I]);
  Entries := DetachQueue();
  Result := RunEntries(Entries, AOp);
end;

{ TSqlPoolStatement }

constructor TSqlPoolStatement.Create(APool: TSqlPool;
  const ASql: string; APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FPool := APool;
  InitBindings(APool.FOwner, ASql, APattern);
end;

function TSqlPoolStatement.ExecOnFresh(
  const ASnap: TSqlStatementSnapshot;
  const AOp: TSqlOperation): TSqlCommandResult;
var
  Conn: TSqlPooledConnection;
begin
  Conn := TSqlPooledConnection.Create(FPool,
    FPool.AcquireSession(AOp));
  try
    Result := Conn.ExecOnCheckout(ASnap, AOp);
  finally
    Conn.Free();
  end;
end;

function TSqlPoolStatement.Exec: TSqlCommandResult;
begin
  Result := ExecOnFresh(Snapshot(), SqlNoDeadline());
end;

function TSqlPoolStatement.Exec(
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result := ExecOnFresh(Snapshot(), AOp);
end;

function TSqlPoolStatement.Query: TSqlRowSet;
begin
  Result := QueryOp(SqlNoDeadline());
end;

function TSqlPoolStatement.Query(const AOp: TSqlOperation): TSqlRowSet;
begin
  Result := QueryOp(AOp);
end;

function TSqlPoolStatement.QueryOp(const AOp: TSqlOperation): TSqlRowSet;
var
  Conn: TSqlPooledConnection;
  Inner: TSqlRowSet;
  Cursor: TSqlDriverCursor;
begin
  Conn := TSqlPooledConnection.Create(FPool,
    FPool.AcquireSession(AOp));
  try
    Cursor := Conn.OpenOnCheckout(Snapshot(), AOp);
    Inner := NewSqlRowSet(Conn.FCheckout, Cursor,
      DriverColumns(Cursor), AOp);
    Result := TSqlOwningRowSet.Create(Inner, Conn);
  except
    on E: Exception do
    begin
      Conn.Free();
      raise;
    end;
  end;
end;

{ TSqlPoolBatch }

constructor TSqlPoolBatch.Create(APool: TSqlPool; const ASql: string;
  APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FPool := APool;
  InitBindings(APool.FOwner, ASql, APattern);
end;

function TSqlPoolBatch.RunEntries(
  const AEntries: TSqlStatementSnapshotArray;
  const AOp: TSqlOperation): TSqlCommandResultArray;
var
  Conn: TSqlPooledConnection;
  Bound: array of TSqlBoundCommand;
  I: Int;
begin
  Result := nil;
  { An empty batch returns an owned empty list without I/O: no
    checkout is even acquired. }
  if Length(AEntries) = 0 then
  begin
    SetLength(Result, 0);
    Exit;
  end;
  Conn := TSqlPooledConnection.Create(FPool,
    FPool.AcquireSession(AOp));
  try
    try
      Conn.RequireIdle('batch-exec');
      SetLength(Bound, Length(AEntries));
      for I := 0 to High(AEntries) do
        Bound[I] := SqlBindEntry(Conn.FSession, AEntries[I], AOp);
      Result := SqlRunBatchEntries(Conn.FSession, Bound, AOp);
    except
      on E: Exception do
      begin
        Conn.PoisonOnError(E);
        raise;
      end;
    end;
  finally
    Conn.Free();
  end;
end;

function TSqlPoolBatch.Exec: TSqlCommandResultArray;
begin
  Result := RunOp(SqlNoDeadline());
end;

function TSqlPoolBatch.Exec(
  const AOp: TSqlOperation): TSqlCommandResultArray;
begin
  Result := RunOp(AOp);
end;

function TSqlPoolBatch.RunOp(
  const AOp: TSqlOperation): TSqlCommandResultArray;
var
  Entries: TSqlStatementSnapshotArray;
  I: Int;
begin
  if Length(FBindings) > 0 then
    raise ESqlBindingError.Create(
      'Batch has an unfinished entry: call AddBatch() before Exec()',
      'blaise-sql', 'batch-exec', '', 0, sdUsable);
  for I := 0 to High(FQueue) do
    SqlValidateEntryPure(FQueue[I]);
  Entries := DetachQueue();
  Result := RunEntries(Entries, AOp);
end;

{ TSqlPooledTransaction }

constructor TSqlPooledTransaction.Create(AConn: TSqlPooledConnection;
  APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FConn := AConn;
  FOwner := TSqlOwner.Create(NextOwnerId());
  FPattern := APattern;
  FTracker := TSqlTxTracker.Create();
  FSavepoints := TSqlSavepointTracker.Create();
  FParentGone := False;
end;

destructor TSqlPooledTransaction.Destroy;
begin
  try
    Close();
  except
    on E: Exception do
      SwallowException(E);
  end;
  FSavepoints.Free();
  FTracker.Free();
  FOwner.Free();
  inherited Destroy();
end;

procedure TSqlPooledTransaction.CheckParent(const AOperation: string);
begin
  if FParentGone or FConn.FClosed or FConn.FReturned or
    (FConn.FTx <> Self) then
    raise ESqlStateError.Create(
      'Transaction handle is no longer usable', 'blaise-sql',
      AOperation, '', 0, sdRetire);
end;

procedure TSqlPooledTransaction.CheckUsable(const AOperation: string);
begin
  CheckParent(AOperation);
  FTracker.CheckUsable(AOperation);
end;

procedure TSqlPooledTransaction.DetachFromParent;
begin
  if (not FParentGone) and (FConn.FTx = Self) then
  begin
    FConn.FTx := nil;
    { The session is transaction-owned no longer: later row-set
      closes may reset it for reuse again. }
    if FConn.FCheckout <> nil then
      FConn.FCheckout.SuppressReset := False;
  end;
  FSavepoints.InvalidateAll();
end;

procedure TSqlPooledTransaction.PoisonParentOnUnknown;
begin
  DetachFromParent();
  FConn.PoisonNow(sdUnknown);
end;

function TSqlPooledTransaction.GetNamedVariablePattern:
  TSqlNamedVariablePattern;
begin
  Result := FPattern;
end;

function TSqlPooledTransaction.GetState: TSqlTxState;
begin
  Result := FTracker.State;
end;

function TSqlPooledTransaction.CreateCommandSet: TSqlCommandSet;
var
  Lease: TSqlPooledJoinedLease;
begin
  CheckUsable('create-command-set');
  Lease := TSqlPooledJoinedLease.Create(Self, '');
  Result := NewCommandSet(Lease, FOwner, '', BeginOperation);
end;

function TSqlPooledTransaction.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
var
  Lease: TSqlPooledJoinedLease;
begin
  { Named overloads reject an empty name up front (and enforce
    the portable length limit) with zero driver calls. }
  SqlCheckSavepointName(ASavepointName);
  CheckUsable('create-command-set');
  Lease := TSqlPooledJoinedLease.Create(Self, ASavepointName);
  Result := NewCommandSet(Lease, FOwner, ASavepointName,
    BeginOperation);
end;

function TSqlPooledTransaction.CreateCommandSet(
  const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
var
  Lease: TSqlPooledJoinedLease;
begin
  { Named overloads reject an empty name up front (and enforce
    the portable length limit) with zero driver calls. }
  SqlCheckSavepointName(ASavepointName);
  CheckUsable('create-command-set');
  Lease := TSqlPooledJoinedLease.Create(Self, ASavepointName);
  Result := NewCommandSet(Lease, FOwner, ASavepointName, AOp);
end;

function TSqlPooledTransaction.Prepare(
  const ASql: string): TSqlStatement;
begin
  CheckUsable('prepare');
  Result := TSqlPooledConnStatement.Create(FConn, Self, FOwner,
    ASql, FPattern);
end;

function TSqlPooledTransaction.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  CheckUsable('prepare');
  Result := TSqlPooledConnBatch.Create(FConn, Self, FOwner, ASql,
    FPattern);
end;

function TSqlPooledTransaction.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
var
  Snap: TSqlStatementSnapshot;
begin
  CheckUsable('exec');
  FConn.RequireOpen('exec');
  FConn.RequireIdle('exec');
  Snap := PoolSnapshot(FOwner, ASql, FPattern, AParams);
  try
    FConn.EnsureCheckout('exec');
    Result := FConn.FPort.ExecCommand(FOwner, FConn.FCheckout.Guard,
      Snap, AOp);
  except
    on E: Exception do
    begin
      FTracker.NoteCommandFailure();
      FConn.PoisonOnError(E);
      raise;
    end;
  end;
end;

function TSqlPooledTransaction.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
var
  Cursor: TSqlDriverCursor;
  Snap: TSqlStatementSnapshot;
begin
  CheckUsable('query');
  FConn.RequireOpen('query');
  FConn.RequireIdle('query');
  Snap := PoolSnapshot(FOwner, ASql, FPattern, AParams);
  try
    FConn.EnsureCheckout('query');
    Cursor := FConn.FPort.OpenCursor(FOwner, FConn.FCheckout.Guard,
      Snap, AOp);
  except
    on E: Exception do
    begin
      FTracker.NoteCommandFailure();
      FConn.PoisonOnError(E);
      raise;
    end;
  end;
  Result := NewSqlRowSet(FConn.FCheckout, Cursor,
    DriverColumns(Cursor), AOp);
end;

function TSqlPooledTransaction.Capability(
  AFactory: TSqlCapabilityFactory): TSqlCapability;
begin
  CheckUsable('capability');
  FConn.RequireOpen('capability');
  FConn.EnsureCheckout('capability');
  if AFactory = nil then
    raise ESqlBindingError.Create('Capability factory is nil',
      'blaise-sql', 'capability', '', 0, sdUsable);
  Result := FConn.FCheckout.Capability(AFactory);
end;

procedure TSqlPooledTransaction.Commit(const AOp: TSqlOperation);
begin
  CheckParent('commit');
  FTracker.CheckCommitAllowed('commit');
  FConn.RequireOpen('commit');
  FConn.RequireIdle('commit');
  try
    FConn.FSession.Commit(AOp);
  except
    on E: ESqlUnknownOutcomeError do
    begin
      FTracker.MarkUnknown();
      PoisonParentOnUnknown();
      raise;
    end;
    on E: EFiberCancelled do
    begin
      { Same unknown-outcome rule as the command-set path: a cancel
        after COMMIT reached the wire is unknown, never rolled back. }
      if (FConn <> nil) and (FConn.FSession <> nil) and
        FConn.FSession.CommitLostToCancel() then
      begin
        FTracker.MarkUnknown();
        PoisonParentOnUnknown();
      end
      else
        FTracker.NoteCommandFailure();
      raise;
    end;
    on E: Exception do
    begin
      FTracker.NoteCommandFailure();
      FConn.PoisonOnError(E);
      raise;
    end;
  end;
  FTracker.MarkCommitted();
  DetachFromParent();
end;

procedure TSqlPooledTransaction.Rollback(const AOp: TSqlOperation);
begin
  CheckParent('rollback');
  if (FTracker.State <> stActive) and
    (FTracker.State <> stRollbackRequired) then
    Exit;
  FConn.FSession.Rollback(AOp);
  FTracker.MarkRolledBack();
  DetachFromParent();
end;

procedure TSqlPooledTransaction.Close;
begin
  if (FTracker.State <> stActive) and
    (FTracker.State <> stRollbackRequired) then
    Exit;
  if FParentGone or FConn.FClosed or FConn.FReturned then
  begin
    FTracker.MarkRolledBack();
    DetachFromParent();
    Exit;
  end;
  try
    NonCancellable(procedure
      begin
        FConn.FSession.Rollback(SqlNoDeadline());
      end);
  except
    on E: Exception do
    begin
      FConn.PoisonNow(sdRetire);
      FTracker.MarkRolledBack();
      DetachFromParent();
      raise;
    end;
  end;
  FTracker.MarkRolledBack();
  DetachFromParent();
end;

{ TSqlOwningRowSet }

constructor TSqlOwningRowSet.Create(AInner: TSqlRowSet;
  AConn: TSqlPooledConnection);
begin
  inherited Create();
  FInner := AInner;
  FConn := AConn;
  FDone := False;
end;

destructor TSqlOwningRowSet.Destroy;
begin
  try
    DoClose();
  except
    on E: Exception do
      SwallowException(E);
  end;
  FInner.Free();
  inherited Destroy();
end;

procedure TSqlOwningRowSet.FinishOwned;
begin
  if FDone then
    Exit;
  FDone := True;
  if FConn <> nil then
  begin
    try
      FConn.Close();
    except
      on E: Exception do
        SwallowException(E);
    end;
    FConn.Free();
    FConn := nil;
  end;
end;

function TSqlOwningRowSet.GetColumns: TSqlColumnArray;
begin
  Result := FInner.Columns;
end;

procedure TSqlOwningRowSet.DoClose;
begin
  try
    FInner.Close();
  except
    on E: Exception do
      SwallowException(E);
  end;
  FinishOwned();
end;

function TSqlOwningRowSet.GetEnumerator: TSqlRowEnumerator;
begin
  Result := TSqlOwningRowEnumerator.Create(Self,
    FInner.GetEnumerator());
end;

function TSqlOwningRowSet.ColumnCount: Int;
begin
  Result := FInner.ColumnCount();
end;

function TSqlOwningRowSet.Column(AIndex: Int): TSqlColumn;
begin
  Result := FInner.Column(AIndex);
end;

{ TSqlOwningRowEnumerator }

constructor TSqlOwningRowEnumerator.Create(AOwner: TSqlOwningRowSet;
  AInner: TSqlRowEnumerator);
begin
  inherited Create();
  FOwner := AOwner;
  FInner := AInner;
end;

destructor TSqlOwningRowEnumerator.Destroy;
begin
  FInner.Free();
  inherited Destroy();
end;

function TSqlOwningRowEnumerator.MoveNext: Boolean;
begin
  try
    Result := FInner.MoveNext();
  except
    on E: Exception do
    begin
      FOwner.FInner.Close();
      FOwner.FinishOwned();
      raise;
    end;
  end;
  if not Result then
    FOwner.FinishOwned();
end;

function TSqlOwningRowEnumerator.GetCurrent: TSqlRow;
begin
  Result := FInner.GetCurrent();
end;

{ TSqlPooledSetLease }

constructor TSqlPooledSetLease.Create(APool: TSqlPool;
  AEager: Boolean; const AOp: TSqlOperation; const AName: string);
begin
  inherited Create();
  FPool := APool;
  FConn := nil;
  FOwnsConn := True;
  FName := AName;
  FTxBegun := False;
  FEstablished := False;
  if AEager then
    EnsureConn(AOp);
end;

constructor TSqlPooledSetLease.CreateForConn(
  AConn: TSqlPooledConnection; const AName: string);
begin
  inherited Create();
  FPool := AConn.FPool;
  FConn := AConn;
  FOwnsConn := False;
  FName := AName;
  FTxBegun := False;
  FEstablished := False;
end;

destructor TSqlPooledSetLease.Destroy;
begin
  try
    if FOwnsConn and (FConn <> nil) then
      FConn.Free();
  except
    on E: Exception do
      SwallowException(E);
  end;
  inherited Destroy();
end;

procedure TSqlPooledSetLease.EnsureConn(const AOp: TSqlOperation);
begin
  if FConn = nil then
    FConn := TSqlPooledConnection.Create(FPool,
      FPool.AcquireSession(AOp));
end;

function TSqlPooledSetLease.LeaseSession: TSqlDriverSession;
begin
  Result := FConn.FSession;
end;

function TSqlPooledSetLease.LeaseGuard: TSqlLeaseGuard;
begin
  FConn.RequireOpen('exec');
  FConn.EnsureCheckout('exec');
  Result := FConn.FCheckout.Guard;
end;

function TSqlPooledSetLease.IsJoined: Boolean;
begin
  Result := False;
end;

procedure TSqlPooledSetLease.EnsureAcquired(const AOp: TSqlOperation);
begin
  EnsureConn(AOp);
  FConn.RequireOpen('exec');
  FConn.RequireIdle('exec');
  FConn.RequireNoTx('exec');
  FConn.FSetBusy := True;
end;

procedure TSqlPooledSetLease.BeginOwnedTx(const AOp: TSqlOperation);
begin
  if FTxBegun then
    raise ESqlStateError.Create(
      'Set-owned transaction already began', 'blaise-sql',
      'begin', '', 0, sdUsable);
  { The reservation (factory checks plus EnsureAcquired) already
    verified parent idleness; re-checking it here would reject the
    set's own reservation. }
  FConn.RequireOpen('begin');
  FConn.RequireNoTx('begin');
  FConn.FSession.BeginTx(SqlDefaultTxOptions(), AOp);
  FTxBegun := True;
end;

procedure TSqlPooledSetLease.CommitOwnedTx(const AOp: TSqlOperation);
begin
  FConn.FSession.Commit(AOp);
  FTxBegun := False;
end;

procedure TSqlPooledSetLease.RollbackOwnedTx(const AOp: TSqlOperation);
begin
  if not FTxBegun then
    Exit;
  try
    NonCancellable(procedure
      begin
        FConn.FSession.Rollback(AOp);
      end);
  finally
    FTxBegun := False;
  end;
end;

function TSqlPooledSetLease.HasSavepoint: Boolean;
begin
  Result := FName <> '';
end;

function TSqlPooledSetLease.SavepointName: string;
begin
  Result := FName;
end;

procedure TSqlPooledSetLease.EstablishSavepoint(
  const AOp: TSqlOperation);
begin
  if FName = '' then
    raise ESqlStateError.Create(
      'Unnamed set lease has no savepoint', 'blaise-sql',
      'savepoint', '', 0, sdUsable);
  if FEstablished then
    raise ESqlStateError.Create('Savepoint already established',
      'blaise-sql', 'savepoint', '', 0, sdUsable);
  FConn.FSession.CreateSavepoint(FName, AOp);
  FEstablished := True;
end;

procedure TSqlPooledSetLease.RecoverToSavepoint(
  const AOp: TSqlOperation);
begin
  raise ESqlStateError.Create(
    'Owned set lease recovers through full rollback', 'blaise-sql',
    'savepoint', '', 0, sdUsable);
end;

procedure TSqlPooledSetLease.ReleaseSavepointScope(
  const AOp: TSqlOperation);
begin
  if not FEstablished then
    Exit;
  FConn.FSession.ReleaseSavepoint(FName, AOp);
  FEstablished := False;
end;

procedure TSqlPooledSetLease.AbandonSavepointScope(
  const AOp: TSqlOperation);
begin
  if not FEstablished then
    Exit;
  try
    try
      FConn.FSession.RollbackToSavepoint(FName, AOp);
    except
      on E: Exception do
      begin
      end;
    end;
    try
      FConn.FSession.ReleaseSavepoint(FName, AOp);
    except
      on E: Exception do
      begin
      end;
    end;
  finally
    FEstablished := False;
  end;
end;

procedure TSqlPooledSetLease.NoteJoinedFailure;
begin
end;

function TSqlPooledSetLease.LeaseLive: Boolean;
begin
  if FConn = nil then
  begin
    FPool.FMutex.Lock();
    try
      Result := not FPool.FClosed;
    finally
      FPool.FMutex.Unlock();
    end;
    Exit;
  end;
  Result := not FConn.FClosed;
end;

procedure TSqlPooledSetLease.ReleaseLease;
begin
  if FConn = nil then
    Exit;
  try
    RollbackOwnedTx(SqlNoDeadline());
  except
    on E: Exception do
    begin
    end;
  end;
  FConn.FSetBusy := False;
  if FOwnsConn then
  begin
    try
      FConn.Close();
    except
      on E: Exception do
      begin
      end;
    end;
    FConn.Free();
    FConn := nil;
  end;
end;

procedure TSqlPooledSetLease.RetireLease(
  ADisposition: TSqlSessionDisposition);
begin
  if FConn = nil then
    Exit;
  FTxBegun := False;
  FEstablished := False;
  FConn.FSetBusy := False;
  if FOwnsConn then
  begin
    FConn.PoisonNow(ADisposition);
    FConn.Free();
    FConn := nil;
  end
  else
    FConn.PoisonNow(ADisposition);
end;

{ TSqlPooledJoinedLease }

constructor TSqlPooledJoinedLease.Create(
  ATx: TSqlPooledTransaction; const AName: string);
begin
  inherited Create();
  FTx := ATx;
  FName := AName;
end;

function TSqlPooledJoinedLease.LeaseSession: TSqlDriverSession;
begin
  Result := FTx.FConn.FSession;
end;

function TSqlPooledJoinedLease.LeaseGuard: TSqlLeaseGuard;
begin
  FTx.CheckUsable('exec');
  FTx.FConn.EnsureCheckout('exec');
  Result := FTx.FConn.FCheckout.Guard;
end;

function TSqlPooledJoinedLease.IsJoined: Boolean;
begin
  Result := True;
end;

procedure TSqlPooledJoinedLease.EnsureAcquired(
  const AOp: TSqlOperation);
begin
  FTx.CheckUsable('exec');
  FTx.FConn.RequireOpen('exec');
  FTx.FConn.RequireIdle('exec');
end;

procedure TSqlPooledJoinedLease.BeginOwnedTx(const AOp: TSqlOperation);
begin
end;

procedure TSqlPooledJoinedLease.CommitOwnedTx(const AOp: TSqlOperation);
begin
end;

procedure TSqlPooledJoinedLease.RollbackOwnedTx(const AOp: TSqlOperation);
begin
end;

function TSqlPooledJoinedLease.HasSavepoint: Boolean;
begin
  Result := FName <> '';
end;

function TSqlPooledJoinedLease.SavepointName: string;
begin
  Result := FName;
end;

procedure TSqlPooledJoinedLease.EstablishSavepoint(
  const AOp: TSqlOperation);
begin
  FTx.FSavepoints.Register(FName);
  try
    FTx.FConn.FSession.CreateSavepoint(FName, AOp);
  except
    on E: Exception do
    begin
      FTx.FSavepoints.Unregister(FName);
      raise;
    end;
  end;
end;

procedure TSqlPooledJoinedLease.RecoverToSavepoint(
  const AOp: TSqlOperation);
begin
  FTx.FConn.FSession.RollbackToSavepoint(FName, AOp);
  try
    FTx.FConn.FSession.ReleaseSavepoint(FName, AOp);
  except
    on E: Exception do
    begin
      raise ESqlSavepointReleaseError.Create(
        'Savepoint release failed after a successful rollback-to; ' +
        'the caller transaction recovered and remains usable: ' +
        E.Message, 'blaise-sql', 'release-savepoint', '', 0,
        sdUsable);
    end;
  end;
  FTx.FSavepoints.Unregister(FName);
end;

procedure TSqlPooledJoinedLease.ReleaseSavepointScope(
  const AOp: TSqlOperation);
begin
  FTx.FConn.FSession.ReleaseSavepoint(FName, AOp);
  FTx.FSavepoints.Unregister(FName);
end;

procedure TSqlPooledJoinedLease.AbandonSavepointScope(
  const AOp: TSqlOperation);
var
  RolledBack: Boolean;
begin
  RolledBack := False;
  try
    FTx.FConn.FSession.RollbackToSavepoint(FName, AOp);
    RolledBack := True;
  except
    on E: Exception do
    begin
    end;
  end;
  if RolledBack then
  begin
    try
      FTx.FConn.FSession.ReleaseSavepoint(FName, AOp);
    except
      on E: Exception do
        RolledBack := False;
    end;
  end;
  if RolledBack then
    FTx.FSavepoints.Unregister(FName);
end;

procedure TSqlPooledJoinedLease.NoteJoinedFailure;
begin
  FTx.FTracker.NoteCommandFailure();
end;

function TSqlPooledJoinedLease.LeaseLive: Boolean;
begin
  try
    FTx.CheckUsable('exec');
  except
    on E: Exception do
    begin
      Result := False;
      Exit;
    end;
  end;
  Result := not FTx.FConn.FClosed;
end;

procedure TSqlPooledJoinedLease.ReleaseLease;
begin
end;

procedure TSqlPooledJoinedLease.RetireLease(
  ADisposition: TSqlSessionDisposition);
begin
end;

end.
