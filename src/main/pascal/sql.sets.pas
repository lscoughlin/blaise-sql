{
  blaise-sql — command sets and named savepoints (cards C1, C2).

  Unit Sql.Sets implements the single-owner, single-use command-set
  engine shared by the pool, connection and transaction factories in
  Sql.Client and Sql.Pool. Each factory builds a TSqlSetLease
  reservation from its own internals (session, guard, checkout or
  joined transaction) and hands it to NewCommandSet; the engine drives
  the lease without knowing which owner it is.

  Execution rules (from the design): one explicit lease/tx per set; a
  pool or connection owner begins once, executes in order, commits
  once; a transaction owner is joined without begin/commit. Every
  entry (including eligibility) is validated before the first user
  write; an empty unnamed set obtains no lease. The first Add maps to
  Results[0]; a captured batch folds its inner results into the one
  position for that Add. Failures stop at the first error and report
  the zero-based command index (plus the batch entry index when
  known). The terminal Outcome is published before returning or
  raising and stays readable after Close. EFiberCancelled is
  preserved. Named sets establish the exact savepoint before the
  factory returns and recover through rollback-to/release.
}

unit Sql.Sets;

interface

uses
  Generics.Collections, Sql.Client, Sql.Core, Sql.Driver, Sql.Leases,
  Sql.Types, SysUtils;

type
  { Uniform session reservation behind one command set. Concrete
    leases live in the factory's unit (Sql.Client or Sql.Pool) where
    the owner's internals are visible. }
  TSqlSetLease = class
  public
    { Physical session and lease guard for the guarded execution
      path. Valid after EnsureAcquired returns. }
    function LeaseSession: TSqlDriverSession; virtual; abstract;
    function LeaseGuard: TSqlLeaseGuard; virtual; abstract;
    { True when the set joins a caller transaction: no private
      begin/commit, failures mark the caller rollback-required. }
    function IsJoined: Boolean; virtual; abstract;
    { Reserve the session for an unnamed set (acquire a checkout for
      a pool owner, re-check parent idleness for a direct owner).
      No-op when the factory already reserved it. }
    procedure EnsureAcquired(const AOp: TSqlOperation); virtual; abstract;
    { Begin/commit/rollback the set-owned private transaction.
      No-ops for a joined lease. }
    procedure BeginOwnedTx(const AOp: TSqlOperation); virtual; abstract;
    procedure CommitOwnedTx(const AOp: TSqlOperation); virtual; abstract;
    procedure RollbackOwnedTx(const AOp: TSqlOperation); virtual; abstract;
    { Savepoint scope. For a joined lease these act on the caller
      transaction; for an owned lease on the private transaction. }
    function HasSavepoint: Boolean; virtual; abstract;
    function SavepointName: string; virtual; abstract;
    procedure EstablishSavepoint(const AOp: TSqlOperation);
      virtual; abstract;
    procedure RecoverToSavepoint(const AOp: TSqlOperation);
      virtual; abstract;
    procedure ReleaseSavepointScope(const AOp: TSqlOperation);
      virtual; abstract;
    procedure AbandonSavepointScope(const AOp: TSqlOperation);
      virtual; abstract;
    { Mark the joined transaction rollback-required after a failure
      that already reached the wire. No-op for an owned lease. }
    procedure NoteJoinedFailure; virtual; abstract;
    { True when the underlying handle can still run the set. }
    function LeaseLive: Boolean; virtual; abstract;
    { Give up the reservation: return the checkout or unmark the
      parent busy. Idempotent, never raises. }
    procedure ReleaseLease; virtual; abstract;
    { Discard the reservation after an unrecoverable failure.
      Idempotent, never raises. }
    procedure RetireLease(ADisposition: TSqlSessionDisposition);
      virtual; abstract;
  end;

  { Release-after-recovery failure: the rollback-to succeeded (the
    caller transaction recovered and remains usable) but releasing
    the savepoint scope failed. Carries the release error; callers
    chain the original failure as a note. }
  ESqlSavepointReleaseError = class(ESqlError)
  end;

  { Live managed-savepoint registry for one transaction. The
    transaction owns it; each named set registers at the factory and
    unregisters when its scope ends. A second live registration of
    the same name is rejected; completing the transaction invalidates
    every remaining handle. Exact names: registration compares the
    supplied spelling byte for byte. }
  TSqlSavepointTracker = class
  private
    FNames: TList<string>;
    FInvalidated: Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Register(const AName: string);
    procedure Unregister(const AName: string);
    function IsLive(const AName: string): Boolean;
    procedure InvalidateAll;
  end;

{ Build a command set over a reservation. AOwner is the creator's
  owner identity used to validate every Add. ASavepointName is ''
  for unnamed sets. ADefaultOp is the owner's default operation (or
  the supplied absolute deadline) used for reservation steps and for
  parameterless Exec.

  For a named set the private transaction (owned lease) or the
  savepoint registration (joined lease) happens here, before the
  factory returns: a failed construction cleans up its partial scope
  and raises without returning a handle. The set takes ownership of
  ALease and frees it on destruction. }
function NewCommandSet(ALease: TSqlSetLease; AOwner: TSqlOwner;
  const ASavepointName: string;
  const ADefaultOp: TSqlOperation): TSqlCommandSet;

implementation

uses
  async.fibers;

procedure SwallowException(E: Exception);
begin
end;

{ True when the set's session transmitted COMMIT and lost the
  acknowledgement to fibre cancellation. Never raises: an unreadable
  lease reads as not-lost, preserving the pre-commit cancel outcome. }
function SetCommitLostToCancel(ALease: TSqlSetLease): Boolean;
var
  S: TSqlDriverSession;
begin
  Result := False;
  try
    if ALease = nil then
      Exit;
    S := ALease.LeaseSession();
    if S <> nil then
      Result := S.CommitLostToCancel();
  except
    on E: Exception do
      Result := False;
  end;
end;

type
  TSqlSetEntry = record
    IsBatch: Boolean;
    Single: TSqlStatementSnapshot;
    Batch: TSqlStatementSnapshotArray;
  end;

  { Single-owner, single-use command set. Captures snapshots at Add,
    validates everything before the first user write, runs one
    explicit lease/tx and folds each Addition into one result. }
  TSqlCommandSetImpl = class(TSqlCommandSet)
  private
    FLease: TSqlSetLease;
    FOwner: TSqlOwner;
    FSavepoint: string;
    FDefaultOp: TSqlOperation;
    FEntries: array of TSqlSetEntry;
    FSealed: Boolean;
    FClosed: Boolean;
    FOutcome: TSqlCommandSetOutcome;
    FLeaseReleased: Boolean;
    FDead: Boolean;
    procedure SetOutcome(AOutcome: TSqlCommandSetOutcome);
    procedure RequireOpenForAdd(const AOperation: string);
    procedure CheckEntryOwner(const ASnap: TSqlStatementSnapshot;
      const AOperation: string);
    procedure ValidateAllPure;
    procedure AbandonScopeQuietly(const AOp: TSqlOperation);
    procedure RecoverJoinedFailure(E: Exception;
      const AOp: TSqlOperation);
    procedure GiveUpLease(ARetire: Boolean;
      ADisposition: TSqlSessionDisposition);
    function BindAllEntries(const AOp: TSqlOperation):
      TSqlBoundCommandArray;
    function DispatchBound(const ABound: array of TSqlBoundCommand;
      const AOp: TSqlOperation): TSqlCommandResults;
    function RunExec(const AOp: TSqlOperation): TSqlCommandResults;
  public
    constructor Create(ALease: TSqlSetLease; AOwner: TSqlOwner;
      const ASavepointName: string; const ADefaultOp: TSqlOperation);
    destructor Destroy; override;
    function GetOutcome: TSqlCommandSetOutcome; override;
    procedure DoClose; override;
    procedure Add(const AStatement: TSqlStatement); overload; override;
    procedure Add(const ABatch: TBatchStatement); overload; override;
    function Exec: TSqlCommandResults; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResults;
      overload; override;
  end;

procedure TSqlCommandSetImpl.SetOutcome(AOutcome: TSqlCommandSetOutcome);
begin
  FOutcome := AOutcome;
end;

procedure TSqlCommandSetImpl.RequireOpenForAdd(const AOperation: string);
begin
  if FClosed then
    raise ESqlStateError.Create('Command set is closed', 'blaise-sql',
      AOperation, '', 0, sdUsable);
  if FSealed then
    raise ESqlStateError.Create(
      'Command set is sealed: no further additions after Exec',
      'blaise-sql', AOperation, '', 0, sdUsable);
end;

procedure TSqlCommandSetImpl.CheckEntryOwner(
  const ASnap: TSqlStatementSnapshot; const AOperation: string);
begin
  if (ASnap.Owner = nil) or (FOwner = nil) or
    (not ASnap.Owner.IsSame(FOwner)) then
    raise ESqlStateError.Create(
      'Command-set addition belongs to a different owner',
      'blaise-sql', AOperation, '', 0, sdUsable);
end;

{ Validate every captured entry (including eligibility-neutral pure
  checks; driver eligibility runs after the lease is reserved) before
  any user write. A rejection here sends nothing. }
procedure TSqlCommandSetImpl.ValidateAllPure;
var
  I, J: Int;
begin
  for I := 0 to High(FEntries) do
  begin
    if FEntries[I].IsBatch then
    begin
      for J := 0 to High(FEntries[I].Batch) do
        SqlValidateEntryPure(FEntries[I].Batch[J]);
    end
    else
      SqlValidateEntryPure(FEntries[I].Single);
  end;
end;

{ Best-effort scope abandonment for Close and pre-write failures:
  roll back to the savepoint and release it (joined), or roll back
  the private transaction (owned). Never raises. }
procedure TSqlCommandSetImpl.AbandonScopeQuietly(const AOp: TSqlOperation);
begin
  try
    if FSavepoint <> '' then
      FLease.AbandonSavepointScope(AOp);
  except
    on E: Exception do
      SwallowException(E);
  end;
end;

{ Named joined failure after the first write: roll back to the
  savepoint and release the scope, then propagate the original
  error. A successful recovery leaves the caller transaction
  usable, so only a failed rollback-to marks it rollback-required.
  A release that fails after a successful rollback-to propagates as
  ESqlSavepointReleaseError without marking the transaction. }
procedure TSqlCommandSetImpl.RecoverJoinedFailure(E: Exception;
  const AOp: TSqlOperation);
var
  Orig: string;
begin
  Orig := E.Message;
  try
    FLease.RecoverToSavepoint(AOp);
  except
    on R: ESqlSavepointReleaseError do
    begin
      R.CausedBy := Orig;
      SetOutcome(scoCallerOwned);
      raise R;
    end;
    on R: Exception do
    begin
      FLease.NoteJoinedFailure();
      SetOutcome(scoCallerOwned);
      if R is ESqlError then
        ESqlError(R).CausedBy := Orig;
      raise R;
    end;
  end;
  SetOutcome(scoCallerOwned);
end;

procedure TSqlCommandSetImpl.GiveUpLease(ARetire: Boolean;
  ADisposition: TSqlSessionDisposition);
begin
  if FLeaseReleased then
    Exit;
  FLeaseReleased := True;
  try
    if ARetire then
      FLease.RetireLease(ADisposition)
    else
      FLease.ReleaseLease();
  except
    on E: Exception do
      SwallowException(E);
  end;
end;

constructor TSqlCommandSetImpl.Create(ALease: TSqlSetLease;
  AOwner: TSqlOwner; const ASavepointName: string;
  const ADefaultOp: TSqlOperation);
begin
  inherited Create();
  FLease := ALease;
  FOwner := AOwner;
  FSavepoint := ASavepointName;
  FDefaultOp := ADefaultOp;
  SetLength(FEntries, 0);
  FSealed := False;
  FClosed := False;
  FOutcome := scoPending;
  FLeaseReleased := False;
  FDead := False;
end;

destructor TSqlCommandSetImpl.Destroy;
begin
  try
    DoClose();
  except
    on E: Exception do
      SwallowException(E);
  end;
  FLease.Free();
  inherited Destroy();
end;

function TSqlCommandSetImpl.GetOutcome: TSqlCommandSetOutcome;
begin
  Result := FOutcome;
end;

procedure TSqlCommandSetImpl.DoClose;
begin
  if FClosed then
    Exit;
  FClosed := True;
  if FDead then
    Exit;
  try
    if not FSealed then
    begin
      { Abandoned before submission: clean the named scope, give up
        an eager reservation, and record the terminal outcome. }
      FSealed := True;
      AbandonScopeQuietly(FDefaultOp);
      if FSavepoint <> '' then
        GiveUpLease(False, sdUsable);
      if FLease.IsJoined() then
        SetOutcome(scoCallerOwned)
      else
        SetOutcome(scoNotCommitted);
    end;
  except
    on E: Exception do
      SwallowException(E);
  end;
end;

procedure TSqlCommandSetImpl.Add(const AStatement: TSqlStatement);
var
  Entry: TSqlSetEntry;
begin
  RequireOpenForAdd('add');
  if AStatement = nil then
    raise ESqlBindingError.Create(
      'Cannot add a nil statement to a command set', 'blaise-sql',
      'add', '', 0, sdUsable);
  Entry.IsBatch := False;
  Entry.Single := AStatement.Snapshot();
  SetLength(Entry.Batch, 0);
  CheckEntryOwner(Entry.Single, 'add');
  SetLength(FEntries, Length(FEntries) + 1);
  FEntries[High(FEntries)] := Entry;
end;

procedure TSqlCommandSetImpl.Add(const ABatch: TBatchStatement);
var
  Entry: TSqlSetEntry;
  Snap: TSqlStatementSnapshot;
  I: Int;
begin
  RequireOpenForAdd('add-batch');
  if ABatch = nil then
    raise ESqlBindingError.Create(
      'Cannot add a nil batch to a command set', 'blaise-sql',
      'add-batch', '', 0, sdUsable);
  { An unfinished entry (bound but not added) is rejected; the
    queued snapshots are copied so the source keeps its queue. }
  Snap := ABatch.Snapshot();
  if Length(Snap.Bindings) > 0 then
    raise ESqlBindingError.Create(
      'Batch has an unfinished entry: call AddBatch() before adding ' +
      'it to a command set', 'blaise-sql', 'add-batch', '', 0,
      sdUsable);
  Entry.IsBatch := True;
  SetLength(Entry.Batch, ABatch.QueuedCount());
  for I := 0 to ABatch.QueuedCount() - 1 do
    Entry.Batch[I] := ABatch.QueuedEntry(I);
  CheckEntryOwner(Snap, 'add-batch');
  SetLength(FEntries, Length(FEntries) + 1);
  FEntries[High(FEntries)] := Entry;
end;

{ Fold one captured batch into the single result for its Add: the
  sum of the per-entry counts when all are known, otherwise an
  unknown count (zero for an empty batch is known). }
function FoldBatchResults(const AResults: TSqlCommandResults):
  TSqlCommandResult;
var
  I: Int;
begin
  Result.HasRowsAffected := True;
  Result.RowsAffected := 0;
  for I := 0 to AResults.Count - 1 do
  begin
    if not AResults[I].HasRowsAffected then
    begin
      Result.HasRowsAffected := False;
      Result.RowsAffected := 0;
      Exit;
    end;
    Result.RowsAffected := Result.RowsAffected +
      AResults[I].RowsAffected;
  end;
end;

{ Bind every captured entry (including driver eligibility) before
  the first user write. A rejection here sends nothing user-visible.
  Failures carry the zero-based command index (see
  SqlNoteCommandFailure). }
function TSqlCommandSetImpl.BindAllEntries(
  const AOp: TSqlOperation): TSqlBoundCommandArray;
var
  Session: TSqlDriverSession;
  C, J, Total: Int;
begin
  Session := FLease.LeaseSession();
  Total := 0;
  for C := 0 to High(FEntries) do
  begin
    if FEntries[C].IsBatch then
      Total := Total + Length(FEntries[C].Batch)
    else
      Total := Total + 1;
  end;
  SetLength(Result, Total);
  Total := 0;
  for C := 0 to High(FEntries) do
  begin
    try
      if FEntries[C].IsBatch then
      begin
        for J := 0 to High(FEntries[C].Batch) do
        begin
          Result[Total] := SqlBindEntry(Session,
            FEntries[C].Batch[J], AOp);
          Total := Total + 1;
        end;
      end
      else
      begin
        Result[Total] := SqlBindEntry(Session, FEntries[C].Single,
          AOp);
        Total := Total + 1;
      end;
    except
      on E: EFiberCancelled do
        raise;
      on E: Exception do
      begin
        SqlNoteCommandFailure(E, C);
        raise;
      end;
    end;
  end;
end;

{ Dispatch already-bound commands in addition order: singles through
  the guarded session path, captured batches through the captured
  batch execution path on the reserved lease. Batch results fold
  into the single position for that Add. }
function TSqlCommandSetImpl.DispatchBound(
  const ABound: array of TSqlBoundCommand;
  const AOp: TSqlOperation): TSqlCommandResults;
var
  Session: TSqlDriverSession;
  Slice: array of TSqlBoundCommand;
  Inner: TSqlCommandResults;
  C, K, Need: Int;
begin
  Result := TSqlCommandResults.Create();
  Session := FLease.LeaseSession();
  Need := 0;
  for C := 0 to High(FEntries) do
  begin
    if FEntries[C].IsBatch then
    begin
      try
        SetLength(Slice, Length(FEntries[C].Batch));
        for K := 0 to High(Slice) do
          Slice[K] := ABound[Need + K];
        Inner := SqlRunBatchEntries(Session, Slice, AOp);
        try
          Result.Add(FoldBatchResults(Inner));
        finally
          Inner.Free();
        end;
        Need := Need + Length(FEntries[C].Batch);
      except
        on E: EFiberCancelled do
        begin
          Result.Free();
          raise;
        end;
        on E: Exception do
        begin
          SqlNoteCommandFailure(E, C);
          Result.Free();
          raise;
        end;
      end;
    end
    else
    begin
      try
        Result.Add(Session.Exec(ABound[Need], AOp));
      except
        on E: EFiberCancelled do
        begin
          Result.Free();
          raise;
        end;
        on E: Exception do
        begin
          SqlNoteCommandFailure(E, C);
          Result.Free();
          raise;
        end;
      end;
      Need := Need + 1;
    end;
  end;
end;

{ Run the sealed set: reserve, validate, dispatch, settle. Every
  terminal path publishes the Outcome before returning or raising.
  Bind/dispatch failures (before vs after the first user write) get
  different transaction dispositions: a rejection that sent nothing
  leaves a caller transaction usable, while anything that reached
  the wire marks it rollback-required. }
function TSqlCommandSetImpl.RunExec(
  const AOp: TSqlOperation): TSqlCommandResults;
var
  Owned: Boolean;
  Bound: TSqlBoundCommandArray;
  Disposition: TSqlSessionDisposition;
begin
  Result := nil;
  Owned := not FLease.IsJoined();
  try
    if FClosed then
      raise ESqlStateError.Create('Command set is closed',
        'blaise-sql', 'exec', '', 0, sdUsable);
    { An empty unnamed set obtains no lease and returns an empty
      list. A named set already owns its savepoint scope and must
      finish it even when empty. }
    if (Length(FEntries) = 0) and (FSavepoint = '') then
    begin
      Result := TSqlCommandResults.Create();
      if Owned then
        SetOutcome(scoNotCommitted)
      else
        SetOutcome(scoCallerOwned);
      Exit;
    end;
    FLease.EnsureAcquired(AOp);
    try
      ValidateAllPure();
      Bound := BindAllEntries(AOp);
    except
      on E: EFiberCancelled do
      begin
        AbandonScopeQuietly(AOp);
        GiveUpLease(False, sdUsable);
        if Owned then
          SetOutcome(scoNotCommitted)
        else
          SetOutcome(scoCallerOwned);
        raise;
      end;
      on E: Exception do
      begin
        AbandonScopeQuietly(AOp);
        GiveUpLease(False, sdUsable);
        if Owned then
          SetOutcome(scoNotCommitted)
        else
          SetOutcome(scoCallerOwned);
        raise;
      end;
    end;
    { An unnamed owned set begins its private transaction here, after
      validation and before the first write. A named owned set began
      its private transaction at the factory. }
    if Owned and (FSavepoint = '') then
      FLease.BeginOwnedTx(AOp);
    try
      Result := DispatchBound(Bound, AOp);
    except
      on E: EFiberCancelled do
      begin
        if Owned then
        begin
          try
            FLease.RollbackOwnedTx(AOp);
          except
            on R: Exception do
              SwallowException(R);
          end;
          SetOutcome(scoNotCommitted);
          GiveUpLease(False, sdUsable);
        end
        else if FSavepoint <> '' then
        begin
          { Bounded savepoint recovery on cancellation: the caller
            transaction stays usable when rollback-to succeeds. }
          try
            FLease.RecoverToSavepoint(AOp);
          except
            on R: Exception do
            begin
              FLease.NoteJoinedFailure();
              SwallowException(R);
            end;
          end;
          SetOutcome(scoCallerOwned);
        end
        else
        begin
          FLease.NoteJoinedFailure();
          SetOutcome(scoCallerOwned);
        end;
        raise;
      end;
      on E: Exception do
      begin
        if E is ESqlError then
          Disposition := ESqlError(E).Disposition
        else
          Disposition := sdRetire;
        if Owned then
        begin
          try
            FLease.RollbackOwnedTx(AOp);
          except
            on R: Exception do
            begin
              Disposition := sdRetire;
              SwallowException(R);
            end;
          end;
          SetOutcome(scoNotCommitted);
          if (Disposition = sdRetire) or (Disposition = sdUnknown) then
            GiveUpLease(True, Disposition)
          else
            GiveUpLease(False, sdUsable);
        end
        else if FSavepoint <> '' then
          RecoverJoinedFailure(E, AOp)
        else
        begin
          FLease.NoteJoinedFailure();
          SetOutcome(scoCallerOwned);
        end;
        raise;
      end;
    end;
    if Owned then
    begin
      if FSavepoint <> '' then
      begin
        try
          FLease.ReleaseSavepointScope(AOp);
        except
          on E: Exception do
          begin
            { Scope completion failed after successful writes: roll
              back the private transaction and settle the lease per
              the failure disposition. }
            if E is ESqlError then
              Disposition := ESqlError(E).Disposition
            else
              Disposition := sdRetire;
            try
              FLease.RollbackOwnedTx(AOp);
            except
              on R: Exception do
              begin
                Disposition := sdRetire;
                SwallowException(R);
              end;
            end;
            SetOutcome(scoNotCommitted);
            if (Disposition = sdRetire) or
              (Disposition = sdUnknown) then
              GiveUpLease(True, Disposition)
            else
              GiveUpLease(False, sdUsable);
            raise;
          end;
        end;
      end;
      try
        FLease.CommitOwnedTx(AOp);
      except
        on E: ESqlUnknownOutcomeError do
        begin
          SetOutcome(scoUnknown);
          GiveUpLease(True, sdUnknown);
          raise;
        end;
        on E: EFiberCancelled do
        begin
          { A cancel that landed after COMMIT reached the wire leaves
            the outcome unknown: reporting not-committed would hide a
            commit that may have taken effect. The driver records the
            lost acknowledgement on the session (CommitLostToCancel);
            anything else is a pre-commit cancel with nothing sent. }
          if SetCommitLostToCancel(FLease) then
          begin
            SetOutcome(scoUnknown);
            GiveUpLease(True, sdUnknown);
          end
          else
          begin
            SetOutcome(scoNotCommitted);
            GiveUpLease(True, sdRetire);
          end;
          raise;
        end;
        on E: Exception do
        begin
          SetOutcome(scoNotCommitted);
          if E is ESqlError then
            Disposition := ESqlError(E).Disposition
          else
            Disposition := sdRetire;
          if (Disposition = sdRetire) or (Disposition = sdUnknown) then
            GiveUpLease(True, Disposition)
          else
            GiveUpLease(False, sdUsable);
          raise;
        end;
      end;
      SetOutcome(scoCommitted);
      GiveUpLease(False, sdUsable);
    end
    else
    begin
      if FSavepoint <> '' then
      begin
        try
          FLease.ReleaseSavepointScope(AOp);
        except
          on E: Exception do
          begin
            { The writes stand; only scope cleanup failed. The scope
              stays registered until the caller transaction ends. }
            SetOutcome(scoCallerOwned);
            raise;
          end;
        end;
      end;
      SetOutcome(scoCallerOwned);
    end;
  except
    on E: EFiberCancelled do
      raise;
    on E: Exception do
    begin
      { Reservation, validation and scope-completion failures land
        here when no outcome was published yet: the set ran nothing
        user-visible. }
      if FOutcome = scoPending then
      begin
        AbandonScopeQuietly(AOp);
        if Owned then
          SetOutcome(scoNotCommitted)
        else
          SetOutcome(scoCallerOwned);
        GiveUpLease(False, sdUsable);
      end;
      raise;
    end;
  end;
end;

function TSqlCommandSetImpl.Exec: TSqlCommandResults;
begin
  if FSealed then
    raise ESqlStateError.Create('Command set is sealed: Exec runs once',
      'blaise-sql', 'exec', '', 0, sdUsable);
  FSealed := True;
  Result := RunExec(FDefaultOp);
end;

function TSqlCommandSetImpl.Exec(
  const AOp: TSqlOperation): TSqlCommandResults;
begin
  if FSealed then
    raise ESqlStateError.Create('Command set is sealed: Exec runs once',
      'blaise-sql', 'exec', '', 0, sdUsable);
  FSealed := True;
  Result := RunExec(AOp);
end;

{ Factory }

function NewCommandSet(ALease: TSqlSetLease; AOwner: TSqlOwner;
  const ASavepointName: string;
  const ADefaultOp: TSqlOperation): TSqlCommandSet;
var
  Impl: TSqlCommandSetImpl;
begin
  if ALease = nil then
    raise ESqlStateError.Create('Command set needs a lease',
      'blaise-sql', 'create-command-set', '', 0, sdUsable);
  if ASavepointName <> '' then
    SqlCheckSavepointName(ASavepointName);
  Impl := TSqlCommandSetImpl.Create(ALease, AOwner, ASavepointName,
    ADefaultOp);
  Result := Impl;
  Impl.FDead := False;
  if ASavepointName <> '' then
  begin
    { The exact named savepoint is established before the factory
      returns. A failed construction releases the eager reservation
      (rolling back a begun private transaction) and returns no
      handle; the scope itself was never established, so there is
      nothing to abandon. }
    try
      if not ALease.IsJoined() then
        ALease.BeginOwnedTx(ADefaultOp);
      ALease.EstablishSavepoint(ADefaultOp);
    except
      on E: Exception do
      begin
        Impl.FDead := True;
        try
          Impl.GiveUpLease(False, sdUsable);
        except
          on R: Exception do
            SwallowException(R);
        end;
        Result.Free();
        Result := nil;
        raise;
      end;
    end;
  end;
end;

{ TSqlSavepointTracker }

constructor TSqlSavepointTracker.Create;
begin
  inherited Create();
  FNames := TList<string>.Create();
  FInvalidated := False;
end;

destructor TSqlSavepointTracker.Destroy;
begin
  FNames.Free();
  inherited Destroy();
end;

procedure TSqlSavepointTracker.Register(const AName: string);
begin
  if FInvalidated then
    raise ESqlStateError.Create(
      'Transaction scope is no longer usable for savepoints',
      'blaise-sql', 'savepoint', '', 0, sdRetire);
  if IsLive(AName) then
    raise ESqlBindingError.Create(
      'Savepoint name collides with a live managed savepoint: ' +
      AName, 'blaise-sql', 'savepoint', '', 0, sdUsable);
  FNames.Add(AName);
end;

procedure TSqlSavepointTracker.Unregister(const AName: string);
var
  I: Int;
begin
  for I := 0 to FNames.Count - 1 do
    if FNames[I] = AName then
    begin
      FNames.Delete(I);
      Exit;
    end;
end;

function TSqlSavepointTracker.IsLive(const AName: string): Boolean;
var
  I: Int;
begin
  if FInvalidated then
  begin
    Result := False;
    Exit;
  end;
  for I := 0 to FNames.Count - 1 do
    if FNames[I] = AName then
    begin
      Result := True;
      Exit;
    end;
  Result := False;
end;

procedure TSqlSavepointTracker.InvalidateAll;
begin
  FInvalidated := True;
  FNames.Clear();
end;

end.
