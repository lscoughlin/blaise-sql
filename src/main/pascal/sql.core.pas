{
  blaise-sql — internal ownership and execution seam.

  Unit Sql.Core is implementation-only: public wrappers live in Sql.Client
  and Sql.Pool, which use this unit behind their interfaces so no interface
  uses cycle can form (this unit never uses Client or Pool). Application
  code must not depend on it directly; driver authors receive the lease
  guard through their capability factory.

  Frozen here: checkout-generation guard, owner identity, immutable bound
  argument snapshots and the guarded execution port every owner path (direct
  connection, transaction, pool checkout, command set) funnels through. Pool,
  transaction and command-set wiring belongs to implementation areas
  direct-execution, transaction, pool, command-set and named-savepoint.

  This unit adds the shared marker lexer, user-SQL preflight, binding
  validation and the session-bound port implementation.

  Design context: docs/design.adoc in this repository. }

unit Sql.Core;

interface

uses
  Sql.Driver, Sql.Types, SysUtils;

type
  { Core-owned lease guard. One guard is minted per checkout generation;
    every capability handle retains it and checks it on every call, so a
    retained handle can never operate on a later borrow of the same
    physical session. Revocation is terminal. }
  TSqlLeaseGuard = class
  private
    FGeneration: Int64;
    FOwnerId: Int64;
    FRevoked: Boolean;
  public
    constructor Create(AGeneration, AOwnerId: Int64);
    property Generation: Int64 read FGeneration;
    property OwnerId: Int64 read FOwnerId;
    function IsCurrent(AGeneration, AOwnerId: Int64): Boolean;
    procedure Check;
    procedure Revoke;
  end;

  { Owner identity. Each pool, connection and transaction mints one owner;
    every prepared statement and command set retains its originating owner,
    and cross-owner additions are rejected by identity comparison. }
  TSqlOwner = class
  private
    FId: Int64;
  public
    constructor Create(AId: Int64);
    property Id: Int64 read FId;
    function IsSame(AOther: TSqlOwner): Boolean;
  end;

  { Immutable snapshot of one logical command: the caller's SQL, the
    named-variable pattern captured at prepare time, and the owned bindings
    in bind order. Snapshots are detached from the mutable statement, so
    rebinding after Add leaves queued entries intact. Owner is the handle
    that prepared the snapshot (pool, connection or transaction); command
    sets compare it to reject mixed-owner additions. }
  TSqlStatementSnapshot = record
    Sql: string;
    Pattern: TSqlNamedVariablePattern;
    Bindings: array of TSqlBinding;
    Owner: TSqlOwner;
  end;

  { Internal guarded execution port. The direct-connection route (card X1)
    establishes a lease-carrying execution here; later pool, transaction
    and command-set paths call the same entry points instead of issuing
    driver calls directly. }
  TSqlExecutionPort = class
    function ExecCommand(AOwner: TSqlOwner; AGuard: TSqlLeaseGuard;
      const ASnapshot: TSqlStatementSnapshot;
      const AOp: TSqlOperation): TSqlCommandResult; virtual; abstract;
    function OpenCursor(AOwner: TSqlOwner; AGuard: TSqlLeaseGuard;
      const ASnapshot: TSqlStatementSnapshot;
      const AOp: TSqlOperation): TSqlDriverCursor; virtual; abstract;
  end;

type
  { Ordered bound values, one per distinct marker in SQL order. The port
    validates with these and still hands the driver the raw bind-order
    entries so a real driver can resolve aliases in its own dialect. }
  TSqlValueArray = array of TSqlValue;

  { Immutable snapshots detached from prepared statements, for batch
    queues and command-set capture. S1 owns the binder that fills them;
    S2/C1 own queue consumption. }
  TSqlStatementSnapshotArray = array of TSqlStatementSnapshot;

{ Distinct bind-marker names in first-occurrence SQL order for the
  checkout's pattern. Quoted text, comments (including dollar-quoted
  strings), casts and dialect operators never contribute markers. }
function SqlLexMarkers(const ASql: string;
  APattern: TSqlNamedVariablePattern): TStringArray;

{ True when the SQL carries native bind slots ($n, bare ?) outside
  literals and comments. Mixed shared and native markers in binding
  positions are ambiguous and rejected at preflight. }
function SqlHasNativeMarkers(const ASql: string;
  APattern: TSqlNamedVariablePattern): Boolean;

{ Reject caller SQL that starts/ends a transaction or manipulates
  savepoints (BEGIN, COMMIT, ROLLBACK, SAVEPOINT, RELEASE, ABORT, START
  TRANSACTION/WORK, PREPARE TRANSACTION, or a leading END). Words inside
  literals, quoted identifiers and comments are ignored, so a SELECT
  mentioning those words as data still passes. }
procedure SqlCheckUserSql(const ASql: string);

{ Reject duplicate names in one one-shot parameter array. }
procedure SqlCheckNoDuplicateParams(const AParams: array of TSqlParam);

{ Order bind-order entries onto distinct-marker slots. The latest entry
  wins when a name and a position resolve to the same slot. Raises a
  binding error on unknown names, out-of-range positions and markers
  left without a value. }
function SqlOrderBinds(const AMarkers: TStringArray;
  const ABindings: array of TSqlBinding): TSqlValueArray;

{ Validate without ordering (same errors as SqlOrderBinds). }
procedure SqlValidateBindings(const AMarkers: TStringArray;
  const ABindings: array of TSqlBinding);

type
{ Shared T1 transaction state machine. Both the direct and the pooled
  transaction handle use this so the active, rollback-required,
  committed, rolled-back and unknown states behave identically. Any
  command failure (including cancellation) moves an active transaction
  to rollback-required; terminal states never change again. }
TSqlTxTracker = class
private
  FState: TSqlTxState;
public
  constructor Create;
  property State: TSqlTxState read FState;
  { Raise ESqlStateError unless the transaction can still run commands
    (active or rollback-required). }
  procedure CheckUsable(const AOperation: string);
  { Raise ESqlStateError unless the transaction may commit now: an
    active transaction commits, a rollback-required one must roll
    back first, and a finished one is unusable. }
  procedure CheckCommitAllowed(const AOperation: string);
  { Record a failed or cancelled command: an active transaction
    becomes rollback-required. Never raises. }
  procedure NoteCommandFailure;
  procedure MarkCommitted;
  procedure MarkRolledBack;
  procedure MarkUnknown;
end;

{ Reject an empty or over-long savepoint name before any driver call.
  The driver quotes the name on the wire; the core enforces only the
  portable shape (non-empty, at most 63 characters). }
procedure SqlCheckSavepointName(const AName: string);

{ Pure per-entry preflight shared by batch and command-set paths: caller
  SQL check, marker lex, native-marker ambiguity check and binding
  validation. No driver call, so a rejection sends nothing. }
procedure SqlValidateEntryPure(const ASnap: TSqlStatementSnapshot);

{ Driver preflight for one already pure-validated entry: BindCommand
  plus the transactional eligibility check. May raise a pre-send
  failure before any Exec reaches the wire. }
function SqlBindEntry(ASession: TSqlDriverSession;
  const ASnap: TSqlStatementSnapshot;
  const AOp: TSqlOperation): TSqlBoundCommand;

{ Dispatch already-bound entries: the optional driver batch path for a
  nonempty list, otherwise one Exec per entry in order. Returns an
  owned result list with one entry per input. An empty input returns
  an empty list without touching the driver. On failure the list is
  freed and the zero-based batch entry index plus the acknowledged
  count are recorded on the error when known (a driver-path failure
  carries neither); EFiberCancelled propagates untouched. }
function SqlRunBatchEntries(ASession: TSqlDriverSession;
  const ABound: array of TSqlBoundCommand;
  const AOp: TSqlOperation): TSqlCommandResultArray;

{ Record the dispatch context on a SQL error without touching its
  message or class: the zero-based command index for a command-set
  failure, or the entry index plus acknowledged count for a batch
  failure. Non-SQL exceptions pass through unchanged. }
procedure SqlNoteCommandFailure(E: Exception; ACommand: Int);
procedure SqlNoteBatchFailure(E: Exception; AEntry, AAcked: Int);

type
  { Guarded session-bound port. One instance wraps the physical session
    of one checkout; every call checks the lease guard, runs the core
    preflight (user-SQL check, marker lex, binding validation), hands
    the raw bind-order entries to the driver's BindCommand, applies the
    driver's transactional check and dispatches. }
  TSqlSessionPort = class(TSqlExecutionPort)
  private
    FSession: TSqlDriverSession;
    procedure Preflight(AOwner: TSqlOwner; AGuard: TSqlLeaseGuard;
      const ASnapshot: TSqlStatementSnapshot; const AOp: TSqlOperation;
      var ABound: TSqlBoundCommand);
  public
    constructor Create(ASession: TSqlDriverSession);
    function ExecCommand(AOwner: TSqlOwner; AGuard: TSqlLeaseGuard;
      const ASnapshot: TSqlStatementSnapshot;
      const AOp: TSqlOperation): TSqlCommandResult; override;
    function OpenCursor(AOwner: TSqlOwner; AGuard: TSqlLeaseGuard;
      const ASnapshot: TSqlStatementSnapshot;
      const AOp: TSqlOperation): TSqlDriverCursor; override;
  end;

function NextOwnerId: Int64;

implementation

uses
  async.fibers;

type
  { Single-pass dialect-aware scanner. Collects the distinct shared
    markers for one pattern in first-occurrence order, reports native
    bind slots, and separately collects whole words for the
    transaction-control check. Single-quoted strings use '' escapes
    (PostgreSQL semantics: a backslash is literal); double-quoted,
    backtick and bracket identifiers, line/block comments and
    dollar-quoted strings are skipped. Code units come from OrdAt and
    are compared as integers against Ord() of ASCII delimiters. }
  TSqlScan = record
    Sql: string;
    Pattern: TSqlNamedVariablePattern;
    N: Int;
    I: Int;
    Markers: TStringArray;
    HasNative: Boolean;
    Words: TStringArray;
    procedure Init(const ASql: string; APattern: TSqlNamedVariablePattern);
    function At(P: Int): Int;
    procedure AddMarker(const AName: string);
    procedure AddWord(const AWord: string);
    procedure SkipSingleQuoted;
    procedure SkipQuoted(Q: Int);
    procedure SkipBracketed;
    procedure SkipLineComment;
    procedure SkipBlockComment;
    procedure ScanDollar;
    procedure ScanColon;
    procedure ScanAt;
    procedure ScanMustache;
    procedure ScanQuestion;
    procedure RunMarkers;
    procedure RunWords;
  end;

var
  GOwnerSeq: Int64 = 0;

procedure FailBindCore(const AOp, AMsg: string);
begin
  raise ESqlBindingError.Create(AMsg, 'blaise-sql', AOp, '', 0,
    sdUsable);
end;

function IsMarkerStart(C: Int): Boolean;
begin
  Result := ((C >= Ord('a')) and (C <= Ord('z'))) or
    ((C >= Ord('A')) and (C <= Ord('Z'))) or (C = Ord('_'));
end;

function IsMarkerChar(C: Int): Boolean;
begin
  Result := IsMarkerStart(C) or ((C >= Ord('0')) and (C <= Ord('9')));
end;

function MarkerIndex(const AMarkers: TStringArray;
  const AName: string): Int;
var
  I: Int;
begin
  for I := 0 to High(AMarkers) do
    if AMarkers[I] = AName then
    begin
      Result := I;
      Exit;
    end;
  Result := -1;
end;

procedure TSqlScan.Init(const ASql: string;
  APattern: TSqlNamedVariablePattern);
begin
  Sql := ASql;
  Pattern := APattern;
  N := Length(ASql);
  I := 0;
  SetLength(Markers, 0);
  HasNative := False;
  SetLength(Words, 0);
end;

function TSqlScan.At(P: Int): Int;
begin
  Result := OrdAt(Sql, P);
end;

procedure TSqlScan.AddMarker(const AName: string);
begin
  if MarkerIndex(Markers, AName) < 0 then
  begin
    SetLength(Markers, Length(Markers) + 1);
    Markers[High(Markers)] := AName;
  end;
end;

procedure TSqlScan.AddWord(const AWord: string);
begin
  SetLength(Words, Length(Words) + 1);
  Words[High(Words)] := AWord;
end;

procedure TSqlScan.SkipSingleQuoted;
begin
  I := I + 1;
  while I < N do
  begin
    if At(I) = Ord('''') then
    begin
      if (I + 1 < N) and (At(I + 1) = Ord('''')) then
        I := I + 2
      else
      begin
        I := I + 1;
        Exit;
      end;
    end
    else
      I := I + 1;
  end;
end;

procedure TSqlScan.SkipQuoted(Q: Int);
begin
  I := I + 1;
  while I < N do
  begin
    if At(I) = Q then
    begin
      if (I + 1 < N) and (At(I + 1) = Q) then
        I := I + 2
      else
      begin
        I := I + 1;
        Exit;
      end;
    end
    else
      I := I + 1;
  end;
end;

procedure TSqlScan.SkipBracketed;
begin
  I := I + 1;
  while I < N do
  begin
    if At(I) = Ord(']') then
    begin
      if (I + 1 < N) and (At(I + 1) = Ord(']')) then
        I := I + 2
      else
      begin
        I := I + 1;
        Exit;
      end;
    end
    else
      I := I + 1;
  end;
end;

procedure TSqlScan.SkipLineComment;
begin
  while (I < N) and (At(I) <> 10) do
    I := I + 1;
end;

procedure TSqlScan.SkipBlockComment;
begin
  I := I + 2;
  while I < N do
  begin
    if (At(I) = Ord('*')) and (I + 1 < N) and (At(I + 1) = Ord('/')) then
    begin
      I := I + 2;
      Exit;
    end;
    I := I + 1;
  end;
end;

procedure TSqlScan.ScanDollar;
var
  P, K, Q: Int;
  Tag: string;
begin
  if (I + 1 < N) and (At(I + 1) >= Ord('0')) and
    (At(I + 1) <= Ord('9')) then
  begin
    HasNative := True;
    I := I + 1;
    while (I < N) and (At(I) >= Ord('0')) and (At(I) <= Ord('9')) do
      I := I + 1;
    Exit;
  end;
  P := I + 1;
  while (P < N) and IsMarkerChar(At(P)) do
    P := P + 1;
  if (P >= N) or (At(P) <> Ord('$')) then
  begin
    I := I + 1;
    Exit;
  end;
  if (P - I - 1 > 0) and (not IsMarkerStart(At(I + 1))) then
  begin
    I := I + 1;
    Exit;
  end;
  Tag := '';
  Q := I;
  while Q <= P do
  begin
    Tag := Tag + Chr(At(Q));
    Q := Q + 1;
  end;
  K := P + 1;
  while K < N do
  begin
    if At(K) = Ord('$') then
    begin
      Q := 0;
      while (Q < Length(Tag)) and (K + Q < N) and
        (At(K + Q) = OrdAt(Tag, Q)) do
        Q := Q + 1;
      if Q = Length(Tag) then
      begin
        I := K + Q;
        Exit;
      end;
    end;
    K := K + 1;
  end;
  I := N;
end;

procedure TSqlScan.ScanColon;
var
  Start, K: Int;
  Name: string;
begin
  if (I + 1 < N) and (At(I + 1) = Ord(':')) then
  begin
    I := I + 2;
    Exit;
  end;
  if (I + 1 < N) and (At(I + 1) = Ord('=')) then
  begin
    I := I + 2;
    Exit;
  end;
  if (I + 1 < N) and IsMarkerStart(At(I + 1)) then
  begin
    Start := I + 1;
    K := Start;
    while (K < N) and IsMarkerChar(At(K)) do
      K := K + 1;
    Name := '';
    while Start < K do
    begin
      Name := Name + Chr(At(Start));
      Start := Start + 1;
    end;
    AddMarker(Name);
    I := K;
    Exit;
  end;
  I := I + 1;
end;

procedure TSqlScan.ScanAt;
var
  Start, K: Int;
  Name: string;
begin
  if (I > 0) and (At(I - 1) = Ord('@')) then
  begin
    I := I + 1;
    Exit;
  end;
  if (I + 1 < N) and IsMarkerStart(At(I + 1)) then
  begin
    Start := I + 1;
    K := Start;
    while (K < N) and IsMarkerChar(At(K)) do
      K := K + 1;
    Name := '';
    while Start < K do
    begin
      Name := Name + Chr(At(Start));
      Start := Start + 1;
    end;
    AddMarker(Name);
    I := K;
    Exit;
  end;
  I := I + 1;
end;

procedure TSqlScan.ScanMustache;
var
  Start, K: Int;
  Name: string;
begin
  if (I + 1 >= N) or (At(I + 1) <> Ord('{')) then
  begin
    I := I + 1;
    Exit;
  end;
  if (I + 2 >= N) or (not IsMarkerStart(At(I + 2))) then
  begin
    I := I + 1;
    Exit;
  end;
  Start := I + 2;
  K := Start;
  while (K < N) and IsMarkerChar(At(K)) do
    K := K + 1;
  if (K + 1 < N) and (At(K) = Ord('}')) and (At(K + 1) = Ord('}')) then
  begin
    Name := '';
    while Start < K do
    begin
      Name := Name + Chr(At(Start));
      Start := Start + 1;
    end;
    AddMarker(Name);
    I := K + 2;
    Exit;
  end;
  I := I + 2;
end;

procedure TSqlScan.ScanQuestion;
begin
  if (I + 1 < N) and ((At(I + 1) = Ord('?')) or (At(I + 1) = Ord('|')) or
    (At(I + 1) = Ord('&'))) then
  begin
    while (I < N) and ((At(I) = Ord('?')) or (At(I) = Ord('|')) or
      (At(I) = Ord('&'))) do
      I := I + 1;
    Exit;
  end;
  HasNative := True;
  I := I + 1;
end;

procedure TSqlScan.RunMarkers;
var
  C: Int;
begin
  while I < N do
  begin
    C := At(I);
    if C = Ord('''') then
      SkipSingleQuoted()
    else if (C = Ord('"')) or (C = Ord('`')) then
      SkipQuoted(C)
    else if C = Ord('[') then
      SkipBracketed()
    else if (C = Ord('-')) and (I + 1 < N) and (At(I + 1) = Ord('-')) then
    begin
      I := I + 2;
      SkipLineComment();
    end
    else if (C = Ord('/')) and (I + 1 < N) and (At(I + 1) = Ord('*')) then
      SkipBlockComment()
    else if C = Ord('$') then
      ScanDollar()
    else if C = Ord('?') then
      ScanQuestion()
    else if (C = Ord(':')) and (Pattern = ColonPrefix) then
      ScanColon()
    else if (C = Ord('@')) and (Pattern = AtPrefix) then
      ScanAt()
    else if (C = Ord('{')) and (Pattern = Mustash) then
      ScanMustache()
    else
      I := I + 1;
  end;
end;

procedure TSqlScan.RunWords;
var
  C: Int;
  Word: string;
begin
  while I < N do
  begin
    C := At(I);
    if C = Ord('''') then
      SkipSingleQuoted()
    else if (C = Ord('"')) or (C = Ord('`')) then
      SkipQuoted(C)
    else if C = Ord('[') then
      SkipBracketed()
    else if (C = Ord('-')) and (I + 1 < N) and (At(I + 1) = Ord('-')) then
    begin
      I := I + 2;
      SkipLineComment();
    end
    else if (C = Ord('/')) and (I + 1 < N) and (At(I + 1) = Ord('*')) then
      SkipBlockComment()
    else if C = Ord('$') then
    begin
      I := I + 1;
      while (I < N) and (IsMarkerChar(At(I)) or (At(I) = Ord('$'))) do
        I := I + 1;
    end
    else if IsMarkerStart(C) then
    begin
      Word := '';
      while (I < N) and IsMarkerChar(At(I)) do
      begin
        Word := Word + Chr(At(I));
        I := I + 1;
      end;
      AddWord(UpperCase(Word));
    end
    else
      I := I + 1;
  end;
end;

function SqlLexMarkers(const ASql: string;
  APattern: TSqlNamedVariablePattern): TStringArray;
var
  Scan: TSqlScan;
begin
  Scan.Init(ASql, APattern);
  Scan.RunMarkers();
  Result := Scan.Markers;
end;

function SqlHasNativeMarkers(const ASql: string;
  APattern: TSqlNamedVariablePattern): Boolean;
var
  Scan: TSqlScan;
begin
  Scan.Init(ASql, APattern);
  Scan.RunMarkers();
  Result := Scan.HasNative;
end;

procedure SqlCheckUserSql(const ASql: string);
var
  Scan: TSqlScan;
  I: Int;
  W, Next: string;
begin
  Scan.Init(ASql, ColonPrefix);
  Scan.RunWords();
  for I := 0 to High(Scan.Words) do
  begin
    W := Scan.Words[I];
    if I + 1 <= High(Scan.Words) then
      Next := Scan.Words[I + 1]
    else
      Next := '';
    if (W = 'BEGIN') or (W = 'COMMIT') or (W = 'ROLLBACK') or
      (W = 'SAVEPOINT') or (W = 'RELEASE') or (W = 'ABORT') then
    begin
      FailBindCore('preflight',
        'Transaction-control SQL is rejected; use the driver transaction hooks: ' +
        W);
      Exit;
    end;
    if (W = 'START') and ((Next = 'TRANSACTION') or (Next = 'WORK')) then
    begin
      FailBindCore('preflight',
        'Transaction-control SQL is rejected; use the driver transaction hooks: START');
      Exit;
    end;
    if (W = 'PREPARE') and (Next = 'TRANSACTION') then
    begin
      FailBindCore('preflight',
        'Transaction-control SQL is rejected; use the driver transaction hooks: PREPARE');
      Exit;
    end;
    if (I = 0) and (W = 'END') then
    begin
      FailBindCore('preflight',
        'Transaction-control SQL is rejected; use the driver transaction hooks: END');
      Exit;
    end;
  end;
end;

procedure SqlCheckNoDuplicateParams(const AParams: array of TSqlParam);
var
  I, J: Int;
begin
  for I := 0 to High(AParams) do
    for J := 0 to I - 1 do
      if AParams[J].Name = AParams[I].Name then
      begin
        FailBindCore('bind',
          'Duplicate parameter name in one call: ' + AParams[I].Name);
        Exit;
      end;
end;

function SqlOrderBinds(const AMarkers: TStringArray;
  const ABindings: array of TSqlBinding): TSqlValueArray;
var
  Filled: array of Boolean;
  I, Slot: Int;
begin
  SetLength(Result, Length(AMarkers));
  SetLength(Filled, Length(AMarkers));
  for I := 0 to High(Filled) do
    Filled[I] := False;
  for I := 0 to High(ABindings) do
  begin
    if ABindings[I].IsPositional then
    begin
      Slot := ABindings[I].Position;
      if (Slot < 0) or (Slot >= Length(AMarkers)) then
      begin
        FailBindCore('preflight',
          'Bind position out of range: ' + IntToStr(Slot));
        Exit;
      end;
    end
    else
    begin
      Slot := MarkerIndex(AMarkers, ABindings[I].Name);
      if Slot < 0 then
      begin
        FailBindCore('preflight',
          'Unknown bind parameter: ' + ABindings[I].Name);
        Exit;
      end;
    end;
    Result[Slot] := ABindings[I].Value;
    Filled[Slot] := True;
  end;
  for Slot := 0 to High(AMarkers) do
    if not Filled[Slot] then
    begin
      FailBindCore('preflight',
        'Missing bind value for parameter: ' + AMarkers[Slot]);
      Exit;
    end;
end;

procedure SqlValidateBindings(const AMarkers: TStringArray;
  const ABindings: array of TSqlBinding);
var
  Ordered: TSqlValueArray;
begin
  Ordered := SqlOrderBinds(AMarkers, ABindings);
end;

{ TSqlTxTracker }

constructor TSqlTxTracker.Create;
begin
  inherited Create();
  FState := stActive;
end;

procedure TSqlTxTracker.CheckUsable(const AOperation: string);
begin
  if (FState <> stActive) and (FState <> stRollbackRequired) then
    raise ESqlStateError.Create(
      'Transaction handle is no longer usable', 'blaise-sql',
      AOperation, '', 0, sdRetire);
end;

procedure TSqlTxTracker.CheckCommitAllowed(const AOperation: string);
begin
  if FState = stRollbackRequired then
    raise ESqlStateError.Create(
      'Transaction requires rollback after a failed command; commit is ' +
      'not allowed', 'blaise-sql', AOperation, '', 0, sdUsable);
  CheckUsable(AOperation);
end;

procedure TSqlTxTracker.NoteCommandFailure;
begin
  if FState = stActive then
    FState := stRollbackRequired;
end;

procedure TSqlTxTracker.MarkCommitted;
begin
  FState := stCommitted;
end;

procedure TSqlTxTracker.MarkRolledBack;
begin
  FState := stRolledBack;
end;

procedure TSqlTxTracker.MarkUnknown;
begin
  FState := stUnknown;
end;

procedure SqlCheckSavepointName(const AName: string);
begin
  if AName = '' then
  begin
    FailBindCore('savepoint',
      'Savepoint name must not be empty');
    Exit;
  end;
  if Length(AName) > 63 then
  begin
    FailBindCore('savepoint',
      'Savepoint name exceeds the 63-character portable limit: ' +
      AName);
    Exit;
  end;
end;

procedure SqlValidateEntryPure(const ASnap: TSqlStatementSnapshot);
var
  Markers: TStringArray;
begin
  SqlCheckUserSql(ASnap.Sql);
  Markers := SqlLexMarkers(ASnap.Sql, ASnap.Pattern);
  if (Length(Markers) > 0) and
    SqlHasNativeMarkers(ASnap.Sql, ASnap.Pattern) then
  begin
    FailBindCore('preflight',
      'Ambiguous bind markers: shared and native markers cannot mix');
    Exit;
  end;
  SqlValidateBindings(Markers, ASnap.Bindings);
end;

function SqlBindEntry(ASession: TSqlDriverSession;
  const ASnap: TSqlStatementSnapshot;
  const AOp: TSqlOperation): TSqlBoundCommand;
begin
  Result := ASession.BindCommand(ASnap.Sql, ASnap.Pattern,
    ASnap.Bindings);
  ASession.CheckTransactional(Result, AOp);
end;

procedure SqlNoteCommandFailure(E: Exception; ACommand: Int);
begin
  if E is ESqlError then
    ESqlError(E).CommandIndex := ACommand;
end;

procedure SqlNoteBatchFailure(E: Exception; AEntry, AAcked: Int);
begin
  if E is ESqlError then
  begin
    ESqlError(E).EntryIndex := AEntry;
    ESqlError(E).AckedEntries := AAcked;
  end;
end;

function SqlRunBatchEntries(ASession: TSqlDriverSession;
  const ABound: array of TSqlBoundCommand;
  const AOp: TSqlOperation): TSqlCommandResultArray;
var
  Results: TSqlCommandResultArray;
  Batched: TSqlCommandResultArray;
  I: Int;
  UsedDriverPath: Boolean;
begin
  SetLength(Result, 0);
  if Length(ABound) = 0 then
    Exit;
  { The optional driver path runs the whole batch itself. A failure
    there carries no per-entry acknowledgement, so it propagates
    unprefixed ("when known" does not apply). }
  try
    if ASession.TryExecBatch(ABound, AOp, Batched) then
      UsedDriverPath := True
    else
      UsedDriverPath := False;
  except
    on E: Exception do
    begin
      raise;
    end;
  end;
  if UsedDriverPath then
  begin
    try
      if (Batched = nil) or (Length(Batched) <> Length(ABound)) then
        raise ESqlBindingError.Create(
          'Driver batch hook accepted ' + IntToStr(Length(ABound)) +
          ' entries but did not return one result per entry',
          'blaise-sql', 'batch', '', 0, sdUsable);
      for I := 0 to Length(Batched) - 1 do
        SqlAppendCommandResult(Result, Batched[I]);
    except
      on E: Exception do
      begin
        if Batched <> nil then
        raise;
      end;
    end;
    Exit;
  end;
  I := 0;
  while I <= High(ABound) do
  begin
    try
      SqlAppendCommandResult(Result, ASession.Exec(ABound[I], AOp));
    except
      on E: EFiberCancelled do
      begin
        raise;
      end;
      on E: Exception do
      begin
        SqlNoteBatchFailure(E, I, I);
        raise;
      end;
    end;
    I := I + 1;
  end;
end;

{ TSqlSessionPort }

constructor TSqlSessionPort.Create(ASession: TSqlDriverSession);
begin
  inherited Create();
  FSession := ASession;
end;

procedure TSqlSessionPort.Preflight(AOwner: TSqlOwner;
  AGuard: TSqlLeaseGuard; const ASnapshot: TSqlStatementSnapshot;
  const AOp: TSqlOperation; var ABound: TSqlBoundCommand);
var
  Markers: TStringArray;
begin
  AGuard.Check();
  SqlCheckUserSql(ASnapshot.Sql);
  Markers := SqlLexMarkers(ASnapshot.Sql, ASnapshot.Pattern);
  if (Length(Markers) > 0) and
    SqlHasNativeMarkers(ASnapshot.Sql, ASnapshot.Pattern) then
  begin
    FailBindCore('preflight',
      'Ambiguous bind markers: shared and native markers cannot mix');
    Exit;
  end;
  SqlValidateBindings(Markers, ASnapshot.Bindings);
  ABound := FSession.BindCommand(ASnapshot.Sql, ASnapshot.Pattern,
    ASnapshot.Bindings);
  FSession.CheckTransactional(ABound, AOp);
end;

function TSqlSessionPort.ExecCommand(AOwner: TSqlOwner;
  AGuard: TSqlLeaseGuard; const ASnapshot: TSqlStatementSnapshot;
  const AOp: TSqlOperation): TSqlCommandResult;
var
  Bound: TSqlBoundCommand;
begin
  Preflight(AOwner, AGuard, ASnapshot, AOp, Bound);
  Result := FSession.Exec(Bound, AOp);
end;

function TSqlSessionPort.OpenCursor(AOwner: TSqlOwner;
  AGuard: TSqlLeaseGuard; const ASnapshot: TSqlStatementSnapshot;
  const AOp: TSqlOperation): TSqlDriverCursor;
var
  Bound: TSqlBoundCommand;
begin
  Preflight(AOwner, AGuard, ASnapshot, AOp, Bound);
  Result := FSession.OpenCursor(Bound, AOp);
end;

function NextOwnerId: Int64;
begin
  GOwnerSeq := GOwnerSeq + 1;
  Result := GOwnerSeq;
end;

constructor TSqlLeaseGuard.Create(AGeneration, AOwnerId: Int64);
begin
  inherited Create();
  FGeneration := AGeneration;
  FOwnerId := AOwnerId;
  FRevoked := False;
end;

function TSqlLeaseGuard.IsCurrent(AGeneration, AOwnerId: Int64): Boolean;
begin
  Result := (not FRevoked) and (AGeneration = FGeneration) and
    (AOwnerId = FOwnerId);
end;

procedure TSqlLeaseGuard.Check;
begin
  if FRevoked then
    raise ESqlStateError.Create(
      'Checkout handle is stale: its lease was revoked', 'blaise-sql',
      'guard', '', 0, sdRetire);
end;

procedure TSqlLeaseGuard.Revoke;
begin
  FRevoked := True;
end;

constructor TSqlOwner.Create(AId: Int64);
begin
  inherited Create();
  FId := AId;
end;

function TSqlOwner.IsSame(AOther: TSqlOwner): Boolean;
begin
  Result := (AOther <> nil) and (AOther.FId = FId);
end;

end.
