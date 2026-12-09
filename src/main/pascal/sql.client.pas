{
  blaise-sql — public commands and handles (card K0).

  Unit Sql.Client publishes the class-typed factories, command set, row
  set, rows, both enumerator classes, the connector-owned checkout types
  and the guarded capability base. Bodies belong to the leaf cards
  (S1, S2, X1, T1, C1, C2 own execution; R1, R2 own rows and row sets);
  every stub raises ESqlNotImplemented. The three one-line delegations
  (default indexer, both Close methods) are real.
}

unit Sql.Client;

interface

uses
  DateUtils, Json.Types, Numerics.Decimal, Sql.Core, Sql.Driver, Sql.Types,
  Streams, SysUtils, Uuid, Xml.Types;

type
  TSqlValueEnumerator = class
  public
    function MoveNext: Boolean; virtual; abstract;
    function GetCurrent: TSqlValue; virtual; abstract;
    property Current: TSqlValue read GetCurrent;
  end;

  TSqlRow = class
  private
    function GetIndexedItem(AIndex: Int): TSqlValue;
  protected
    function GetColumnCount: Int; virtual; abstract;
    function GetColumns: TSqlColumnArray; virtual; abstract;
    function GetNames: TStringArray; virtual; abstract;
  public
    property ColumnCount: Int read GetColumnCount;
    property Columns: TSqlColumnArray read GetColumns;
    property Names: TStringArray read GetNames;
    function GetEnumerator: TSqlValueEnumerator; virtual; abstract;
    function GetItem(AIndex: Int): TSqlValue; overload; virtual; abstract;
    function GetItem(const AName: string): TSqlValue; overload;
      virtual; abstract;
    property Items[AIndex: Int]: TSqlValue read GetIndexedItem; default;

    function Has(AIndex: Int): Boolean; overload;
    function Has(const AName: string): Boolean; overload;
    function ReadString(AIndex: Int; out AValue: string): Boolean; overload;
    function ReadString(const AName: string; out AValue: string): Boolean;
      overload;
    function ReadString(AIndex: Int; out AValues: TStringArray): Boolean;
      overload;
    function ReadString(const AName: string; out AValues: TStringArray): Boolean;
      overload;
    function ReadBoolean(AIndex: Int; out AValue: Boolean): Boolean; overload;
    function ReadBoolean(const AName: string; out AValue: Boolean): Boolean;
      overload;
    function ReadBoolean(AIndex: Int; out AValues: TBooleanArray): Boolean;
      overload;
    function ReadBoolean(const AName: string; out AValues: TBooleanArray): Boolean;
      overload;
    function ReadInt64(AIndex: Int; out AValue: Int64): Boolean; overload;
    function ReadInt64(const AName: string; out AValue: Int64): Boolean;
      overload;
    function ReadInt64(AIndex: Int; out AValues: TInt64Array): Boolean;
      overload;
    function ReadInt64(const AName: string; out AValues: TInt64Array): Boolean;
      overload;
    function ReadUInt64(AIndex: Int; out AValue: UInt64): Boolean; overload;
    function ReadUInt64(const AName: string; out AValue: UInt64): Boolean;
      overload;
    function ReadUInt64(AIndex: Int; out AValues: TUInt64Array): Boolean;
      overload;
    function ReadUInt64(const AName: string; out AValues: TUInt64Array): Boolean;
      overload;
    function ReadFloat64(AIndex: Int; out AValue: Float64): Boolean; overload;
    function ReadFloat64(const AName: string; out AValue: Float64): Boolean;
      overload;
    function ReadFloat64(AIndex: Int; out AValues: TFloat64Array): Boolean;
      overload;
    function ReadFloat64(const AName: string; out AValues: TFloat64Array): Boolean;
      overload;
    function ReadDecimal(AIndex: Int; out ADecimal: TDecimal): Boolean;
      overload;
    function ReadDecimal(const AName: string; out ADecimal: TDecimal): Boolean;
      overload;
    function ReadDecimal(AIndex: Int; out AValues: TDecimalArray): Boolean;
      overload;
    function ReadDecimal(const AName: string; out AValues: TDecimalArray): Boolean;
      overload;
    function ReadUuid(AIndex: Int; out AValue: TUuid): Boolean; overload;
    function ReadUuid(const AName: string; out AValue: TUuid): Boolean;
      overload;
    function ReadUuid(AIndex: Int; out AValues: TUuidArray): Boolean; overload;
    function ReadUuid(const AName: string; out AValues: TUuidArray): Boolean;
      overload;
    function ReadDate(AIndex: Int; out AValue: TDate): Boolean; overload;
    function ReadDate(const AName: string; out AValue: TDate): Boolean;
      overload;
    function ReadDate(AIndex: Int; out AValues: TDateArray): Boolean; overload;
    function ReadDate(const AName: string; out AValues: TDateArray): Boolean;
      overload;
    function ReadTime(AIndex: Int; out AValue: TTime): Boolean; overload;
    function ReadTime(const AName: string; out AValue: TTime): Boolean;
      overload;
    function ReadTime(AIndex: Int; out AValues: TTimeArray): Boolean; overload;
    function ReadTime(const AName: string; out AValues: TTimeArray): Boolean;
      overload;
    function ReadDateTime(AIndex: Int; out AValue: TDateTime): Boolean;
      overload;
    function ReadDateTime(const AName: string; out AValue: TDateTime): Boolean;
      overload;
    function ReadDateTime(AIndex: Int; out AValues: TDateTimeArray): Boolean;
      overload;
    function ReadDateTime(const AName: string; out AValues: TDateTimeArray): Boolean;
      overload;
    function ReadInstant(AIndex: Int; out AValue: TInstant): Boolean; overload;
    function ReadInstant(const AName: string; out AValue: TInstant): Boolean;
      overload;
    function ReadInstant(AIndex: Int; out AValues: TInstantArray): Boolean;
      overload;
    function ReadInstant(const AName: string; out AValues: TInstantArray): Boolean;
      overload;
    function ReadDuration(AIndex: Int; out AValue: TDuration): Boolean;
      overload;
    function ReadDuration(const AName: string; out AValue: TDuration): Boolean;
      overload;
    function ReadDuration(AIndex: Int; out AValues: TDurationArray): Boolean;
      overload;
    function ReadDuration(const AName: string; out AValues: TDurationArray): Boolean;
      overload;
    function ReadOriginalOffset(AIndex: Int;
      out AValue: TTimeZoneOffset): Boolean; overload;
    function ReadOriginalOffset(const AName: string;
      out AValue: TTimeZoneOffset): Boolean; overload;
    function ReadStream(AIndex: Int; out AValue: IInputStream): Boolean;
      overload;
    function ReadStream(const AName: string;
      out AValue: IInputStream): Boolean; overload;
    function ReadTextStream(AIndex: Int; out AValue: TStreamReader): Boolean;
      overload;
    function ReadTextStream(const AName: string;
      out AValue: TStreamReader): Boolean; overload;
    function ReadJSONObject(AIndex: Int; out AValue: TJSONObject): Boolean;
      overload;
    function ReadJSONObject(const AName: string;
      out AValue: TJSONObject): Boolean; overload;
    function ReadXMLDocument(AIndex: Int; out AValue: TXMLDocument): Boolean;
      overload;
    function ReadXMLDocument(const AName: string;
      out AValue: TXMLDocument): Boolean; overload;
  end;

  TSqlRowEnumerator = class
  public
    function MoveNext: Boolean; virtual; abstract;
    function GetCurrent: TSqlRow; virtual; abstract;
    property Current: TSqlRow read GetCurrent;
  end;

  TSqlRowSet = class(TObject, ICloseable)
  protected
    function GetColumns: TSqlColumnArray; virtual; abstract;
    procedure DoClose; virtual; abstract;
  public
    procedure Close;
    property Columns: TSqlColumnArray read GetColumns;
    function GetEnumerator: TSqlRowEnumerator; virtual; abstract;
    function ColumnCount: Int; virtual; abstract;
    function Column(AIndex: Int): TSqlColumn; virtual; abstract;
  end;

  { Shared binder. Implemented once here (card S1 owns the bodies);
    both statement siblings inherit every overload. The statement keeps
    the originating owner, the SQL, the marker pattern captured at
    preparation and the current bindings in bind order. Every Bind
    converts its typed argument first and replaces the slot atomically:
    a failed conversion or stream snapshot leaves the prior binding
    intact. Binding Missing raises; typed NULL binds intentionally. }
  TSqlPreparedStatement = class
  protected
    FOwner: TSqlOwner;
    FSql: string;
    FPattern: TSqlNamedVariablePattern;
    FBindings: array of TSqlBinding;
    constructor Create;
    procedure InitBindings(AOwner: TSqlOwner; const ASql: string;
      APattern: TSqlNamedVariablePattern);
    procedure SetBinding(const ABinding: TSqlBinding);
    procedure ClearBindings;
  public
    { Detached capture of the SQL, captured pattern and current bindings
      in bind order. Rebasing, AddBatch and command-set Add all build on
      this; rebinding afterwards leaves the snapshot intact. }
    function Snapshot: TSqlStatementSnapshot;
    procedure Bind(APosition: Int; const AValue: TSqlValue); overload;
    procedure Bind(APosition: Int; const AValues: array of string); overload;
    procedure Bind(const AName: string; const AValues: array of string);
      overload;
    procedure Bind(APosition: Int; const AValues: array of Boolean); overload;
    procedure Bind(const AName: string; const AValues: array of Boolean);
      overload;
    procedure Bind(APosition: Int; const AValues: array of Int64); overload;
    procedure Bind(const AName: string; const AValues: array of Int64);
      overload;
    procedure Bind(APosition: Int; const AValues: array of UInt64); overload;
    procedure Bind(const AName: string; const AValues: array of UInt64);
      overload;
    procedure Bind(APosition: Int; const AValues: array of Float64); overload;
    procedure Bind(const AName: string; const AValues: array of Float64);
      overload;
    procedure Bind(APosition: Int; const AValues: array of TDecimal); overload;
    procedure Bind(const AName: string; const AValues: array of TDecimal);
      overload;
    procedure Bind(APosition: Int; const AValues: array of TUuid); overload;
    procedure Bind(const AName: string; const AValues: array of TUuid);
      overload;
    procedure Bind(APosition: Int; const AValues: array of TDate); overload;
    procedure Bind(const AName: string; const AValues: array of TDate);
      overload;
    procedure Bind(APosition: Int; const AValues: array of TTime); overload;
    procedure Bind(const AName: string; const AValues: array of TTime);
      overload;
    procedure Bind(APosition: Int; const AValues: array of TDateTime);
      overload;
    procedure Bind(const AName: string; const AValues: array of TDateTime);
      overload;
    procedure Bind(APosition: Int; const AValues: array of TInstant); overload;
    procedure Bind(const AName: string; const AValues: array of TInstant);
      overload;
    procedure Bind(APosition: Int; const AValues: array of TDuration);
      overload;
    procedure Bind(const AName: string; const AValues: array of TDuration);
      overload;
    procedure Bind(const AName: string; const AValue: TSqlValue); overload;
    procedure Bind(const AName: string; AValue: Boolean); overload;
    procedure Bind(const AName: string; AValue: Int64); overload;
    procedure Bind(const AName: string; AValue: UInt64); overload;
    procedure Bind(const AName: string; AValue: Float64); overload;
    procedure Bind(const AName: string; const AValue: string); overload;
    procedure Bind(const AName: string; const AValue: array of Byte); overload;
    procedure Bind(const AName: string; const AValue: TDecimal); overload;
    procedure Bind(const AName: string; const AValue: TUuid); overload;
    procedure Bind(const AName: string; const AValue: TDate); overload;
    procedure Bind(const AName: string; const AValue: TTime); overload;
    procedure Bind(const AName: string; const AValue: TDateTime); overload;
    procedure Bind(const AName: string; const AValue: TInstant); overload;
    procedure Bind(const AName: string; const AValue: TDuration); overload;
    procedure Bind(const AName: string; const AValue: TInstant;
      const AOriginalOffset: TTimeZoneOffset); overload;
    procedure Bind(const AName: string; const AValue: IInputStream); overload;
    procedure BindTextStream(const AName: string; const AValue: IInputStream);
    procedure Bind(const AName: string; const AValue: TJSONObject); overload;
    procedure Bind(const AName: string; const AValue: TXMLDocument); overload;
  end;

  TSqlStatement = class(TSqlPreparedStatement)
  public
    function Query: TSqlRowSet; overload; virtual; abstract;
    function Query(const AOp: TSqlOperation): TSqlRowSet; overload;
      virtual; abstract;
    function Exec: TSqlCommandResult; overload; virtual; abstract;
    function Exec(const AOp: TSqlOperation): TSqlCommandResult; overload;
      virtual; abstract;
  end;

  TBatchStatement = class(TSqlPreparedStatement)
  private
    constructor Create;
    FQueue: TSqlStatementSnapshotArray;
  public
    { Append an owned snapshot of the current bindings, then clear them.
      Performs no I/O. Card S2 owns batch execution; card C1 owns
      set-level capture of the queue. }
    procedure AddBatch;
    { Number of queued entries. }
    function QueuedCount: Int;
    { One queued entry by zero-based position. }
    function QueuedEntry(AIndex: Int): TSqlStatementSnapshot;
    { Take the whole queue and clear it. Batch Exec consumes entries
      through this so a submission can never replay. }
    function DetachQueue: TSqlStatementSnapshotArray;
    function Exec: TSqlCommandResults; overload;
    function Exec(const AOp: TSqlOperation): TSqlCommandResults; overload;
  end;

  TSqlCommandSet = class(TObject, ICloseable)
  protected
    procedure DoClose; virtual; abstract;
  public
    procedure Close;
    function GetOutcome: TSqlCommandSetOutcome; virtual; abstract;
    property Outcome: TSqlCommandSetOutcome read GetOutcome;
    procedure Add(const AStatement: TSqlStatement); overload; virtual; abstract;
    procedure Add(const ABatch: TBatchStatement); overload; virtual; abstract;
    function Exec: TSqlCommandResults; overload; virtual; abstract;
    function Exec(const AOp: TSqlOperation): TSqlCommandResults; overload;
      virtual; abstract;
  end;

  { Driver-supplied extension factory. The factory receives the core-owned
    lease guard for the checkout and mints a capability handle bound to
    that generation; a retained handle goes stale with its checkout. }
  TSqlCapability = class
  protected
    FGuard: TSqlLeaseGuard;
    procedure RequireLive;
  public
    constructor Create(AGuard: TSqlLeaseGuard);
  end;

  TSqlCapabilityFactory = class
    function CreateCapability(AGuard: TSqlLeaseGuard): TSqlCapability;
      virtual; abstract;
  end;

  TSqlTransaction = class;

  TSqlCommands = class
  public
    function CreateCommandSet: TSqlCommandSet; overload; virtual; abstract;
    function CreateCommandSet(const ASavepointName: string): TSqlCommandSet;
      overload; virtual; abstract;
    function CreateCommandSet(const ASavepointName: string;
      const AOp: TSqlOperation): TSqlCommandSet; overload; virtual; abstract;
    function Prepare(const ASql: string): TSqlStatement; virtual; abstract;
    function PrepareBatch(const ASql: string): TBatchStatement;
      virtual; abstract;
    function Exec(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlCommandResult; virtual; abstract;
    function Query(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlRowSet; virtual; abstract;
  end;

  { One exclusive checkout: either a pooled borrow or a directly opened
    session. The pattern selects the spelling for ordinary SQL on this
    checkout; prepares capture it at preparation time. }
  TSqlConnection = class(TSqlCommands)
  protected
    function GetNamedVariablePattern: TSqlNamedVariablePattern;
      virtual; abstract;
    procedure SetNamedVariablePattern(
      APattern: TSqlNamedVariablePattern); virtual; abstract;
  public
    property NamedVariablePattern: TSqlNamedVariablePattern
      read GetNamedVariablePattern write SetNamedVariablePattern;
    function BeginTransaction(const AOptions: TSqlTxOptions;
      const AOp: TSqlOperation): TSqlTransaction; virtual; abstract;
    function Capability(
      AFactory: TSqlCapabilityFactory): TSqlCapability; virtual; abstract;
    procedure Close; virtual; abstract;
  end;

  { Carries the right to commit or roll back. Captures the checkout's
    pattern at begin; the transaction handle also carries the terminal
    commit/rollback/unknown state (card T1). }
  TSqlTransaction = class(TSqlCommands)
  protected
    function GetNamedVariablePattern: TSqlNamedVariablePattern;
      virtual; abstract;
    function GetState: TSqlTxState; virtual; abstract;
  public
    property NamedVariablePattern: TSqlNamedVariablePattern
      read GetNamedVariablePattern;
    property State: TSqlTxState read GetState;
    function Capability(
      AFactory: TSqlCapabilityFactory): TSqlCapability; virtual; abstract;
    procedure Commit(const AOp: TSqlOperation); virtual; abstract;
    procedure Rollback(const AOp: TSqlOperation); virtual; abstract;
    procedure Close; virtual; abstract;
  end;

function SqlConnect(AConnector: TSqlConnector;
  const AOp: TSqlOperation): TSqlConnection;

implementation

type
  { Direct (non-pooled) checkout. Owns one physical session, its lease
    guard, owner identity and a session-bound execution port. Card X1
    owns this route; pool, transaction and command-set owners arrive
    with cards P1, T1, C1/C2 and reuse the same port. }
  TSqlDirectConnection = class(TSqlConnection)
  private
    FConnector: TSqlConnector;
    FSession: TSqlDriverSession;
    FPort: TSqlSessionPort;
    FGuard: TSqlLeaseGuard;
    FOwner: TSqlOwner;
    FPattern: TSqlNamedVariablePattern;
    FActiveCursors: Int;
    FClosed: Boolean;
  public
    constructor Create(AConnector: TSqlConnector;
      ASession: TSqlDriverSession; APattern: TSqlNamedVariablePattern);
    destructor Destroy; override;
    procedure RequireOpen(const AOp: string);
    procedure RequireIdle(const AOp: string);
    procedure CursorOpened;
    procedure CursorReleased;
    function ExecSnapshot(const ASnap: TSqlStatementSnapshot;
      const AOp: TSqlOperation): TSqlCommandResult;
    function OpenSnapshot(const ASnap: TSqlStatementSnapshot;
      const AOp: TSqlOperation): TSqlDriverCursor;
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
    function GetNamedVariablePattern: TSqlNamedVariablePattern; override;
    procedure SetNamedVariablePattern(
      APattern: TSqlNamedVariablePattern); override;
    function BeginTransaction(const AOptions: TSqlTxOptions;
      const AOp: TSqlOperation): TSqlTransaction; override;
    function Capability(
      AFactory: TSqlCapabilityFactory): TSqlCapability; override;
    procedure Close; override;
  end;

  { Statement bound to one direct checkout generation. Uses the inherited
    S1 bindings; execution goes through the checkout's guarded port. }
  TSqlDirectStatement = class(TSqlStatement)
  private
    FConn: TSqlDirectConnection;
  public
    constructor Create(AConn: TSqlDirectConnection; const ASql: string;
      APattern: TSqlNamedVariablePattern);
    function Query: TSqlRowSet; overload; override;
    function Query(const AOp: TSqlOperation): TSqlRowSet; overload;
      override;
    function Exec: TSqlCommandResult; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResult; overload;
      override;
  end;

  { Batch sibling bound to one direct checkout generation. AddBatch is
    the shared S1 primitive; Exec stays a stub for card S2. }
  TSqlDirectBatch = class(TBatchStatement)
  private
    FConn: TSqlDirectConnection;
  public
    constructor Create(AConn: TSqlDirectConnection; const ASql: string;
      APattern: TSqlNamedVariablePattern);
  end;

  { Minimal cursor-backed row for the X1 query path. Carries its own
    projected columns and owned cells; it stays readable after the row
    set closes and after the statement is released. Card R1 owns the
    full row contract and reader bodies. }
  TSqlDirectRow = class(TSqlRow)
  private
    FColumns: TSqlColumnArray;
    FValues: array of TSqlValue;
  public
    constructor Create(const AColumns: TSqlColumnArray;
      const AValues: array of TSqlValue);
    function GetColumnCount: Int; override;
    function GetColumns: TSqlColumnArray; override;
    function GetNames: TStringArray; override;
    function GetEnumerator: TSqlValueEnumerator; override;
    function GetItem(AIndex: Int): TSqlValue; overload; override;
    function GetItem(const AName: string): TSqlValue; overload; override;
  end;

  TSqlDirectValueEnumerator = class(TSqlValueEnumerator)
  private
    FRow: TSqlRow;
    FValues: array of TSqlValue;
    FPos: Int;
  public
    constructor Create(ARow: TSqlRow;
      const AValues: array of TSqlValue);
    function MoveNext: Boolean; override;
    function GetCurrent: TSqlValue; override;
  end;

  { Minimal streaming row set for the X1 query path. Columns are
    available before the first fetch. A late fetch or finish failure
    surfaces on the fetching call. Early Close abandons unread output.
    The set holds the connection (and its lease guard) so rows outlive
    the initiating statement; closing the connection revokes the guard
    and every later fetch raises. Card R2 owns the full row-set
    contract. }
  TSqlDirectRowSet = class(TSqlRowSet)
  private
    FConn: TSqlDirectConnection;
    FCursor: TSqlDriverCursor;
    FGuard: TSqlLeaseGuard;
    FOp: TSqlOperation;
    FColumns: TSqlColumnArray;
    FIssued: Boolean;
    FClosed: Boolean;
    FFinished: Boolean;
    FReleased: Boolean;
    procedure ReleaseParent;
  public
    constructor Create(AConn: TSqlDirectConnection;
      ACursor: TSqlDriverCursor; AGuard: TSqlLeaseGuard;
      const AOp: TSqlOperation);
    destructor Destroy; override;
    function GetColumns: TSqlColumnArray; override;
    procedure DoClose; override;
    function GetEnumerator: TSqlRowEnumerator; override;
    function ColumnCount: Int; override;
    function Column(AIndex: Int): TSqlColumn; override;
    function FetchNext(out ARow: TSqlRow): Boolean;
  end;

  TSqlDirectRowEnumerator = class(TSqlRowEnumerator)
  private
    FSet: TSqlDirectRowSet;
    FRow: TSqlRow;
  public
    constructor Create(ASet: TSqlDirectRowSet);
    function MoveNext: Boolean; override;
    function GetCurrent: TSqlRow; override;
  end;

procedure FailBindClient(const AOp, AMsg: string);
begin
  raise ESqlBindingError.Create(AMsg, 'blaise-sql', AOp, '', 0,
    sdUsable);
end;

procedure CheckBindName(const AName: string; const AOp: string);
begin
  if AName = '' then
  begin
    FailBindClient(AOp, 'Bind requires a non-empty parameter name');
    Exit;
  end;
end;

procedure CheckBindPosition(APosition: Int; const AOp: string);
begin
  if APosition < 0 then
  begin
    FailBindClient(AOp,
      'Bind position out of range: ' + IntToStr(APosition));
    Exit;
  end;
end;

procedure CheckBindDates(const AValues: array of TDate);
var
  I: Int;
  Probe: TSqlValue;
begin
  for I := 0 to High(AValues) do
    Probe := SqlDate(AValues[I]);
end;

procedure CheckBindTimes(const AValues: array of TTime);
var
  I: Int;
  Probe: TSqlValue;
begin
  for I := 0 to High(AValues) do
    Probe := SqlTime(AValues[I]);
end;

procedure CheckBindDateTimes(const AValues: array of TDateTime);
var
  I: Int;
  Probe: TSqlValue;
begin
  for I := 0 to High(AValues) do
    Probe := SqlDateTime(AValues[I]);
end;

{ Snapshot one one-shot parameter array: duplicate names, empty names
  and Missing values are rejected before any driver call. }
function ParamsSnapshot(const ASql: string;
  APattern: TSqlNamedVariablePattern;
  const AParams: array of TSqlParam): TSqlStatementSnapshot;
var
  I: Int;
begin
  SqlCheckNoDuplicateParams(AParams);
  SetLength(Result.Bindings, Length(AParams));
  Result.Sql := ASql;
  Result.Pattern := APattern;
  for I := 0 to High(AParams) do
  begin
    if AParams[I].Name = '' then
    begin
      FailBindClient('bind',
        'One-shot call requires a non-empty parameter name');
      Exit;
    end;
    if not AParams[I].Value.Exists then
    begin
      FailBindClient('bind', 'Cannot bind Missing as a SQL parameter: ' +
        AParams[I].Name);
      Exit;
    end;
    Result.Bindings[I] := SqlNamedBinding(AParams[I].Name,
      AParams[I].Value);
  end;
end;

function NotYet(const AWhat: string): ESqlNotImplemented;
begin
  Result := ESqlNotImplemented.Create(AWhat + ' is not implemented yet',
    'blaise-sql', AWhat, '', 0, sdUsable);
end;

function SqlConnect(AConnector: TSqlConnector;
  const AOp: TSqlOperation): TSqlConnection;
var
  Session: TSqlDriverSession;
begin
  Session := AConnector.Open(AOp);
  Result := TSqlDirectConnection.Create(AConnector, Session, ColonPrefix);
end;

constructor TSqlCapability.Create(AGuard: TSqlLeaseGuard);
begin
  inherited Create();
  FGuard := AGuard;
end;

procedure TSqlCapability.RequireLive;
begin
  if FGuard = nil then
    raise ESqlStateError.Create('Capability has no checkout guard',
      'blaise-sql', 'capability', '', 0, sdRetire);
  FGuard.Check();
end;

function TSqlRow.GetIndexedItem(AIndex: Int): TSqlValue;
begin
  Result := GetItem(AIndex);
end;

procedure TSqlRowSet.Close;
begin
  DoClose();
end;

procedure TSqlCommandSet.Close;
begin
  DoClose();
end;

constructor TSqlPreparedStatement.Create;
begin
  inherited Create();
end;

constructor TBatchStatement.Create;
begin
  inherited Create();
end;

{ S1 binder: every overload converts first, then replaces one slot
  atomically. A failed conversion or stream snapshot raises before
  SetBinding runs, so the prior binding survives. }

procedure TSqlPreparedStatement.InitBindings(AOwner: TSqlOwner;
  const ASql: string; APattern: TSqlNamedVariablePattern);
begin
  FOwner := AOwner;
  FSql := ASql;
  FPattern := APattern;
  SetLength(FBindings, 0);
end;

procedure TSqlPreparedStatement.SetBinding(const ABinding: TSqlBinding);
var
  I: Int;
begin
  for I := 0 to High(FBindings) do
  begin
    if ABinding.IsPositional and FBindings[I].IsPositional and
      (FBindings[I].Position = ABinding.Position) then
    begin
      FBindings[I].Value := ABinding.Value;
      Exit;
    end;
    if (not ABinding.IsPositional) and (not FBindings[I].IsPositional) and
      (FBindings[I].Name = ABinding.Name) then
    begin
      FBindings[I].Value := ABinding.Value;
      Exit;
    end;
  end;
  SetLength(FBindings, Length(FBindings) + 1);
  FBindings[High(FBindings)] := ABinding;
end;

procedure TSqlPreparedStatement.ClearBindings;
begin
  SetLength(FBindings, 0);
end;

function TSqlPreparedStatement.Snapshot: TSqlStatementSnapshot;
var
  I: Int;
begin
  Result.Sql := FSql;
  Result.Pattern := FPattern;
  SetLength(Result.Bindings, Length(FBindings));
  for I := 0 to High(FBindings) do
    Result.Bindings[I] := FBindings[I];
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValue: TSqlValue);
begin
  CheckBindPosition(APosition, 'Bind');
  if not AValue.Exists then
  begin
    FailBindClient('Bind', 'Cannot bind Missing as a SQL parameter');
    Exit;
  end;
  SetBinding(SqlPositionalBinding(APosition, AValue));
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of string);
begin
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of string);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of Boolean);
begin
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of Boolean);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of Int64);
begin
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of Int64);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of UInt64);
begin
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of UInt64);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of Float64);
begin
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of Float64);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TDecimal);
begin
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TDecimal);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TUuid);
begin
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TUuid);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TDate);
begin
  CheckBindPosition(APosition, 'Bind');
  CheckBindDates(AValues);
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TDate);
begin
  CheckBindName(AName, 'Bind');
  CheckBindDates(AValues);
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TTime);
begin
  CheckBindPosition(APosition, 'Bind');
  CheckBindTimes(AValues);
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TTime);
begin
  CheckBindName(AName, 'Bind');
  CheckBindTimes(AValues);
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TDateTime);
begin
  CheckBindPosition(APosition, 'Bind');
  CheckBindDateTimes(AValues);
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TDateTime);
begin
  CheckBindName(AName, 'Bind');
  CheckBindDateTimes(AValues);
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TInstant);
begin
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TInstant);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TDuration);
begin
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TDuration);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TSqlValue);
begin
  CheckBindName(AName, 'Bind');
  if not AValue.Exists then
  begin
    FailBindClient('Bind', 'Cannot bind Missing as a SQL parameter');
    Exit;
  end;
  SetBinding(SqlNamedBinding(AName, AValue));
end;

procedure TSqlPreparedStatement.Bind(const AName: string; AValue: Boolean);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlBool(AValue)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string; AValue: Int64);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlInt64(AValue)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string; AValue: UInt64);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlUInt64(AValue)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string; AValue: Float64);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlFloat64(AValue)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: string);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlText(AValue)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: array of Byte);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlBytes(AValue)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TDecimal);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlDecimal(AValue)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TUuid);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlUuid(AValue)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TDate);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlDate(AValue)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TTime);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlTime(AValue)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TDateTime);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlDateTime(AValue)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TInstant);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlInstant(AValue)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TDuration);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlDuration(AValue)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TInstant; const AOriginalOffset: TTimeZoneOffset);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlInstant(AValue, AOriginalOffset)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: IInputStream);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlBinaryStream(AValue)));
end;

procedure TSqlPreparedStatement.BindTextStream(const AName: string;
  const AValue: IInputStream);
begin
  CheckBindName(AName, 'BindTextStream');
  SetBinding(SqlNamedBinding(AName, SqlTextStream(AValue)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TJSONObject);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlJson(AValue)));
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TXMLDocument);
begin
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlXml(AValue)));
end;

procedure TBatchStatement.AddBatch;
begin
  SetLength(FQueue, Length(FQueue) + 1);
  FQueue[High(FQueue)] := Snapshot();
  ClearBindings();
end;

function TBatchStatement.QueuedCount: Int;
begin
  Result := Length(FQueue);
end;

function TBatchStatement.QueuedEntry(AIndex: Int): TSqlStatementSnapshot;
begin
  if (AIndex < 0) or (AIndex >= Length(FQueue)) then
    raise ESqlStateError.Create(
      'Batch queue index out of range: ' + IntToStr(AIndex),
      'blaise-sql', 'queue', '', 0, sdUsable);
  Result := FQueue[AIndex];
end;

function TBatchStatement.DetachQueue: TSqlStatementSnapshotArray;
var
  I: Int;
begin
  SetLength(Result, Length(FQueue));
  for I := 0 to High(FQueue) do
    Result[I] := FQueue[I];
  SetLength(FQueue, 0);
end;

function TBatchStatement.Exec: TSqlCommandResults;
begin
  raise NotYet('TBatchStatement.Exec');
end;

function TBatchStatement.Exec(const AOp: TSqlOperation): TSqlCommandResults;
begin
  raise NotYet('TBatchStatement.Exec with op');
end;

function TSqlRow.Has(AIndex: Int): Boolean;
begin
  Result := GetItem(AIndex).Exists;
end;

function TSqlRow.Has(const AName: string): Boolean;
begin
  Result := GetItem(AName).Exists;
end;

function TSqlRow.ReadString(AIndex: Int; out AValue: string): Boolean;
begin
  Result := GetItem(AIndex).ReadString(AValue);
end;

function TSqlRow.ReadString(const AName: string; out AValue: string): Boolean;
begin
  Result := GetItem(AName).ReadString(AValue);
end;

function TSqlRow.ReadString(AIndex: Int;
  out AValues: TStringArray): Boolean;
begin
  Result := GetItem(AIndex).ReadString(AValues);
end;

function TSqlRow.ReadString(const AName: string;
  out AValues: TStringArray): Boolean;
begin
  Result := GetItem(AName).ReadString(AValues);
end;

function TSqlRow.ReadBoolean(AIndex: Int; out AValue: Boolean): Boolean;
begin
  Result := GetItem(AIndex).ReadBoolean(AValue);
end;

function TSqlRow.ReadBoolean(const AName: string;
  out AValue: Boolean): Boolean;
begin
  Result := GetItem(AName).ReadBoolean(AValue);
end;

function TSqlRow.ReadBoolean(AIndex: Int;
  out AValues: TBooleanArray): Boolean;
begin
  Result := GetItem(AIndex).ReadBoolean(AValues);
end;

function TSqlRow.ReadBoolean(const AName: string;
  out AValues: TBooleanArray): Boolean;
begin
  Result := GetItem(AName).ReadBoolean(AValues);
end;

function TSqlRow.ReadInt64(AIndex: Int; out AValue: Int64): Boolean;
begin
  Result := GetItem(AIndex).ReadInt64(AValue);
end;

function TSqlRow.ReadInt64(const AName: string; out AValue: Int64): Boolean;
begin
  Result := GetItem(AName).ReadInt64(AValue);
end;

function TSqlRow.ReadInt64(AIndex: Int; out AValues: TInt64Array): Boolean;
begin
  Result := GetItem(AIndex).ReadInt64(AValues);
end;

function TSqlRow.ReadInt64(const AName: string;
  out AValues: TInt64Array): Boolean;
begin
  Result := GetItem(AName).ReadInt64(AValues);
end;

function TSqlRow.ReadUInt64(AIndex: Int; out AValue: UInt64): Boolean;
begin
  Result := GetItem(AIndex).ReadUInt64(AValue);
end;

function TSqlRow.ReadUInt64(const AName: string;
  out AValue: UInt64): Boolean;
begin
  Result := GetItem(AName).ReadUInt64(AValue);
end;

function TSqlRow.ReadUInt64(AIndex: Int;
  out AValues: TUInt64Array): Boolean;
begin
  Result := GetItem(AIndex).ReadUInt64(AValues);
end;

function TSqlRow.ReadUInt64(const AName: string;
  out AValues: TUInt64Array): Boolean;
begin
  Result := GetItem(AName).ReadUInt64(AValues);
end;

function TSqlRow.ReadFloat64(AIndex: Int; out AValue: Float64): Boolean;
begin
  Result := GetItem(AIndex).ReadFloat64(AValue);
end;

function TSqlRow.ReadFloat64(const AName: string;
  out AValue: Float64): Boolean;
begin
  Result := GetItem(AName).ReadFloat64(AValue);
end;

function TSqlRow.ReadFloat64(AIndex: Int;
  out AValues: TFloat64Array): Boolean;
begin
  Result := GetItem(AIndex).ReadFloat64(AValues);
end;

function TSqlRow.ReadFloat64(const AName: string;
  out AValues: TFloat64Array): Boolean;
begin
  Result := GetItem(AName).ReadFloat64(AValues);
end;

function TSqlRow.ReadDecimal(AIndex: Int; out ADecimal: TDecimal): Boolean;
begin
  Result := GetItem(AIndex).ReadDecimal(ADecimal);
end;

function TSqlRow.ReadDecimal(const AName: string;
  out ADecimal: TDecimal): Boolean;
begin
  Result := GetItem(AName).ReadDecimal(ADecimal);
end;

function TSqlRow.ReadDecimal(AIndex: Int;
  out AValues: TDecimalArray): Boolean;
begin
  Result := GetItem(AIndex).ReadDecimal(AValues);
end;

function TSqlRow.ReadDecimal(const AName: string;
  out AValues: TDecimalArray): Boolean;
begin
  Result := GetItem(AName).ReadDecimal(AValues);
end;

function TSqlRow.ReadUuid(AIndex: Int; out AValue: TUuid): Boolean;
begin
  Result := GetItem(AIndex).ReadUuid(AValue);
end;

function TSqlRow.ReadUuid(const AName: string; out AValue: TUuid): Boolean;
begin
  Result := GetItem(AName).ReadUuid(AValue);
end;

function TSqlRow.ReadUuid(AIndex: Int; out AValues: TUuidArray): Boolean;
begin
  Result := GetItem(AIndex).ReadUuid(AValues);
end;

function TSqlRow.ReadUuid(const AName: string;
  out AValues: TUuidArray): Boolean;
begin
  Result := GetItem(AName).ReadUuid(AValues);
end;

function TSqlRow.ReadDate(AIndex: Int; out AValue: TDate): Boolean;
begin
  Result := GetItem(AIndex).ReadDate(AValue);
end;

function TSqlRow.ReadDate(const AName: string; out AValue: TDate): Boolean;
begin
  Result := GetItem(AName).ReadDate(AValue);
end;

function TSqlRow.ReadDate(AIndex: Int; out AValues: TDateArray): Boolean;
begin
  Result := GetItem(AIndex).ReadDate(AValues);
end;

function TSqlRow.ReadDate(const AName: string;
  out AValues: TDateArray): Boolean;
begin
  Result := GetItem(AName).ReadDate(AValues);
end;

function TSqlRow.ReadTime(AIndex: Int; out AValue: TTime): Boolean;
begin
  Result := GetItem(AIndex).ReadTime(AValue);
end;

function TSqlRow.ReadTime(const AName: string; out AValue: TTime): Boolean;
begin
  Result := GetItem(AName).ReadTime(AValue);
end;

function TSqlRow.ReadTime(AIndex: Int; out AValues: TTimeArray): Boolean;
begin
  Result := GetItem(AIndex).ReadTime(AValues);
end;

function TSqlRow.ReadTime(const AName: string;
  out AValues: TTimeArray): Boolean;
begin
  Result := GetItem(AName).ReadTime(AValues);
end;

function TSqlRow.ReadDateTime(AIndex: Int; out AValue: TDateTime): Boolean;
begin
  Result := GetItem(AIndex).ReadDateTime(AValue);
end;

function TSqlRow.ReadDateTime(const AName: string;
  out AValue: TDateTime): Boolean;
begin
  Result := GetItem(AName).ReadDateTime(AValue);
end;

function TSqlRow.ReadDateTime(AIndex: Int;
  out AValues: TDateTimeArray): Boolean;
begin
  Result := GetItem(AIndex).ReadDateTime(AValues);
end;

function TSqlRow.ReadDateTime(const AName: string;
  out AValues: TDateTimeArray): Boolean;
begin
  Result := GetItem(AName).ReadDateTime(AValues);
end;

function TSqlRow.ReadInstant(AIndex: Int; out AValue: TInstant): Boolean;
begin
  Result := GetItem(AIndex).ReadInstant(AValue);
end;

function TSqlRow.ReadInstant(const AName: string;
  out AValue: TInstant): Boolean;
begin
  Result := GetItem(AName).ReadInstant(AValue);
end;

function TSqlRow.ReadInstant(AIndex: Int;
  out AValues: TInstantArray): Boolean;
begin
  Result := GetItem(AIndex).ReadInstant(AValues);
end;

function TSqlRow.ReadInstant(const AName: string;
  out AValues: TInstantArray): Boolean;
begin
  Result := GetItem(AName).ReadInstant(AValues);
end;

function TSqlRow.ReadDuration(AIndex: Int; out AValue: TDuration): Boolean;
begin
  Result := GetItem(AIndex).ReadDuration(AValue);
end;

function TSqlRow.ReadDuration(const AName: string;
  out AValue: TDuration): Boolean;
begin
  Result := GetItem(AName).ReadDuration(AValue);
end;

function TSqlRow.ReadDuration(AIndex: Int;
  out AValues: TDurationArray): Boolean;
begin
  Result := GetItem(AIndex).ReadDuration(AValues);
end;

function TSqlRow.ReadDuration(const AName: string;
  out AValues: TDurationArray): Boolean;
begin
  Result := GetItem(AName).ReadDuration(AValues);
end;

function TSqlRow.ReadOriginalOffset(AIndex: Int;
  out AValue: TTimeZoneOffset): Boolean;
begin
  Result := GetItem(AIndex).ReadOriginalOffset(AValue);
end;

function TSqlRow.ReadOriginalOffset(const AName: string;
  out AValue: TTimeZoneOffset): Boolean;
begin
  Result := GetItem(AName).ReadOriginalOffset(AValue);
end;

function TSqlRow.ReadStream(AIndex: Int; out AValue: IInputStream): Boolean;
begin
  Result := GetItem(AIndex).ReadStream(AValue);
end;

function TSqlRow.ReadStream(const AName: string;
  out AValue: IInputStream): Boolean;
begin
  Result := GetItem(AName).ReadStream(AValue);
end;

function TSqlRow.ReadTextStream(AIndex: Int;
  out AValue: TStreamReader): Boolean;
begin
  Result := GetItem(AIndex).ReadTextStream(AValue);
end;

function TSqlRow.ReadTextStream(const AName: string;
  out AValue: TStreamReader): Boolean;
begin
  Result := GetItem(AName).ReadTextStream(AValue);
end;

function TSqlRow.ReadJSONObject(AIndex: Int;
  out AValue: TJSONObject): Boolean;
begin
  Result := GetItem(AIndex).ReadJSONObject(AValue);
end;

function TSqlRow.ReadJSONObject(const AName: string;
  out AValue: TJSONObject): Boolean;
begin
  Result := GetItem(AName).ReadJSONObject(AValue);
end;

function TSqlRow.ReadXMLDocument(AIndex: Int;
  out AValue: TXMLDocument): Boolean;
begin
  Result := GetItem(AIndex).ReadXMLDocument(AValue);
end;

function TSqlRow.ReadXMLDocument(const AName: string;
  out AValue: TXMLDocument): Boolean;
begin
  Result := GetItem(AName).ReadXMLDocument(AValue);
end;

{ ---- X1: direct connection and statement wiring ---- }

constructor TSqlDirectConnection.Create(AConnector: TSqlConnector;
  ASession: TSqlDriverSession; APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FConnector := AConnector;
  FSession := ASession;
  FOwner := TSqlOwner.Create(NextOwnerId());
  FGuard := TSqlLeaseGuard.Create(1, FOwner.Id);
  FPort := TSqlSessionPort.Create(ASession);
  FPattern := APattern;
  FActiveCursors := 0;
  FClosed := False;
end;

destructor TSqlDirectConnection.Destroy;
begin
  try
    Close();
  except
    on E: Exception do
    begin
    end;
  end;
  FPort.Free();
  FGuard.Free();
  FOwner.Free();
  inherited Destroy();
end;

procedure TSqlDirectConnection.RequireOpen(const AOp: string);
begin
  if FClosed then
    raise ESqlStateError.Create('Connection is closed', 'blaise-sql',
      AOp, '', 0, sdUsable);
end;

procedure TSqlDirectConnection.RequireIdle(const AOp: string);
begin
  if FActiveCursors > 0 then
    raise ESqlStateError.Create(
      'Connection has an open row set; close it before issuing another command',
      'blaise-sql', AOp, '', 0, sdUsable);
end;

procedure TSqlDirectConnection.CursorOpened;
begin
  FActiveCursors := FActiveCursors + 1;
end;

procedure TSqlDirectConnection.CursorReleased;
begin
  if FActiveCursors > 0 then
    FActiveCursors := FActiveCursors - 1;
end;

function TSqlDirectConnection.ExecSnapshot(
  const ASnap: TSqlStatementSnapshot;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  RequireOpen('exec');
  RequireIdle('exec');
  Result := FPort.ExecCommand(FOwner, FGuard, ASnap, AOp);
end;

function TSqlDirectConnection.OpenSnapshot(
  const ASnap: TSqlStatementSnapshot;
  const AOp: TSqlOperation): TSqlDriverCursor;
begin
  RequireOpen('query');
  RequireIdle('query');
  Result := FPort.OpenCursor(FOwner, FGuard, ASnap, AOp);
end;

function TSqlDirectConnection.CreateCommandSet: TSqlCommandSet;
begin
  raise NotYet('TSqlDirectConnection.CreateCommandSet (card C1)');
end;

function TSqlDirectConnection.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
begin
  raise NotYet('TSqlDirectConnection.CreateCommandSet (card C1)');
end;

function TSqlDirectConnection.CreateCommandSet(
  const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
begin
  raise NotYet('TSqlDirectConnection.CreateCommandSet (card C1)');
end;

function TSqlDirectConnection.Prepare(const ASql: string): TSqlStatement;
begin
  RequireOpen('prepare');
  Result := TSqlDirectStatement.Create(Self, ASql, FPattern);
end;

function TSqlDirectConnection.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  RequireOpen('prepare');
  Result := TSqlDirectBatch.Create(Self, ASql, FPattern);
end;

function TSqlDirectConnection.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result := ExecSnapshot(ParamsSnapshot(ASql, FPattern, AParams), AOp);
end;

function TSqlDirectConnection.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
var
  Cursor: TSqlDriverCursor;
begin
  Cursor := OpenSnapshot(ParamsSnapshot(ASql, FPattern, AParams), AOp);
  Result := TSqlDirectRowSet.Create(Self, Cursor, FGuard, AOp);
  CursorOpened();
end;

function TSqlDirectConnection.GetNamedVariablePattern:
  TSqlNamedVariablePattern;
begin
  Result := FPattern;
end;

procedure TSqlDirectConnection.SetNamedVariablePattern(
  APattern: TSqlNamedVariablePattern);
begin
  FPattern := APattern;
end;

function TSqlDirectConnection.BeginTransaction(
  const AOptions: TSqlTxOptions;
  const AOp: TSqlOperation): TSqlTransaction;
begin
  raise NotYet('TSqlDirectConnection.BeginTransaction (card T1)');
end;

function TSqlDirectConnection.Capability(
  AFactory: TSqlCapabilityFactory): TSqlCapability;
begin
  raise NotYet('TSqlDirectConnection.Capability');
end;

procedure TSqlDirectConnection.Close;
begin
  if FClosed then
    Exit;
  FClosed := True;
  FGuard.Revoke();
  FSession.Discard();
end;

{ TSqlDirectStatement }

constructor TSqlDirectStatement.Create(AConn: TSqlDirectConnection;
  const ASql: string; APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FConn := AConn;
  InitBindings(AConn.FOwner, ASql, APattern);
end;

function TSqlDirectStatement.Query: TSqlRowSet;
var
  Cursor: TSqlDriverCursor;
  Op: TSqlOperation;
begin
  Op := SqlNoDeadline();
  Cursor := FConn.OpenSnapshot(Snapshot(), Op);
  Result := TSqlDirectRowSet.Create(FConn, Cursor, FConn.FGuard, Op);
  FConn.CursorOpened();
end;

function TSqlDirectStatement.Query(const AOp: TSqlOperation): TSqlRowSet;
var
  Cursor: TSqlDriverCursor;
begin
  Cursor := FConn.OpenSnapshot(Snapshot(), AOp);
  Result := TSqlDirectRowSet.Create(FConn, Cursor, FConn.FGuard, AOp);
  FConn.CursorOpened();
end;

function TSqlDirectStatement.Exec: TSqlCommandResult;
begin
  Result := FConn.ExecSnapshot(Snapshot(), SqlNoDeadline());
end;

function TSqlDirectStatement.Exec(
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result := FConn.ExecSnapshot(Snapshot(), AOp);
end;

{ TSqlDirectBatch }

constructor TSqlDirectBatch.Create(AConn: TSqlDirectConnection;
  const ASql: string; APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FConn := AConn;
  InitBindings(AConn.FOwner, ASql, APattern);
end;

{ TSqlDirectRow }

constructor TSqlDirectRow.Create(const AColumns: TSqlColumnArray;
  const AValues: array of TSqlValue);
var
  I: Int;
begin
  inherited Create();
  SetLength(FColumns, Length(AColumns));
  for I := 0 to High(AColumns) do
    FColumns[I] := AColumns[I];
  SetLength(FValues, Length(AValues));
  for I := 0 to High(AValues) do
    FValues[I] := AValues[I];
end;

function TSqlDirectRow.GetColumnCount: Int;
begin
  Result := Length(FColumns);
end;

function TSqlDirectRow.GetColumns: TSqlColumnArray;
var
  I: Int;
begin
  SetLength(Result, Length(FColumns));
  for I := 0 to High(FColumns) do
    Result[I] := FColumns[I];
end;

function TSqlDirectRow.GetNames: TStringArray;
var
  I: Int;
begin
  SetLength(Result, Length(FColumns));
  for I := 0 to High(FColumns) do
    Result[I] := FColumns[I].Name;
end;

function TSqlDirectRow.GetEnumerator: TSqlValueEnumerator;
begin
  Result := TSqlDirectValueEnumerator.Create(Self, FValues);
end;

function TSqlDirectRow.GetItem(AIndex: Int): TSqlValue;
begin
  if (AIndex < 0) or (AIndex >= Length(FValues)) then
  begin
    Result := SqlMissing();
    Exit;
  end;
  Result := FValues[AIndex];
end;

function TSqlDirectRow.GetItem(const AName: string): TSqlValue;
var
  I: Int;
begin
  for I := 0 to High(FValues) do
    if FValues[I].Name = AName then
    begin
      Result := FValues[I];
      Exit;
    end;
  Result := SqlMissing();
end;

{ TSqlDirectValueEnumerator }

constructor TSqlDirectValueEnumerator.Create(ARow: TSqlRow;
  const AValues: array of TSqlValue);
var
  I: Int;
begin
  inherited Create();
  FRow := ARow;
  SetLength(FValues, Length(AValues));
  for I := 0 to High(AValues) do
    FValues[I] := AValues[I];
  FPos := -1;
end;

function TSqlDirectValueEnumerator.MoveNext: Boolean;
begin
  FPos := FPos + 1;
  Result := FPos <= High(FValues);
end;

function TSqlDirectValueEnumerator.GetCurrent: TSqlValue;
begin
  if (FPos < 0) or (FPos > High(FValues)) then
    raise ESqlStateError.Create(
      'Value enumerator is not positioned on a cell', 'blaise-sql',
      'current', '', 0, sdUsable);
  Result := FValues[FPos];
end;

{ TSqlDirectRowSet }

constructor TSqlDirectRowSet.Create(AConn: TSqlDirectConnection;
  ACursor: TSqlDriverCursor; AGuard: TSqlLeaseGuard;
  const AOp: TSqlOperation);
var
  I: Int;
begin
  inherited Create();
  FConn := AConn;
  FCursor := ACursor;
  FGuard := AGuard;
  FOp := AOp;
  SetLength(FColumns, ACursor.ColumnCount());
  for I := 0 to High(FColumns) do
    FColumns[I] := ACursor.Column(I);
  FIssued := False;
  FClosed := False;
  FFinished := False;
  FReleased := False;
end;

destructor TSqlDirectRowSet.Destroy;
begin
  try
    DoClose();
  except
    on E: Exception do
    begin
    end;
  end;
  inherited Destroy();
end;

procedure TSqlDirectRowSet.ReleaseParent;
begin
  if not FReleased then
  begin
    FReleased := True;
    FConn.CursorReleased();
  end;
end;

function TSqlDirectRowSet.GetColumns: TSqlColumnArray;
var
  I: Int;
begin
  SetLength(Result, Length(FColumns));
  for I := 0 to High(FColumns) do
    Result[I] := FColumns[I];
end;

procedure TSqlDirectRowSet.DoClose;
var
  Live: Boolean;
begin
  if FClosed then
    Exit;
  FClosed := True;
  try
    { A revoked guard means the parent already discarded the session:
      there is nothing left to finish, so just detach. }
    Live := True;
    try
      FGuard.Check();
    except
      on E: ESqlStateError do
        Live := False;
    end;
    if Live and (not FFinished) then
    begin
      FFinished := True;
      FCursor.Finish(FOp);
    end
    else
      FFinished := True;
  finally
    ReleaseParent();
  end;
end;

function TSqlDirectRowSet.GetEnumerator: TSqlRowEnumerator;
begin
  if FClosed then
    raise ESqlStateError.Create('Row set is closed', 'blaise-sql',
      'enumerate', '', 0, sdUsable);
  if FIssued then
    raise ESqlStateError.Create('Row set is single-use', 'blaise-sql',
      'enumerate', '', 0, sdUsable);
  FIssued := True;
  Result := TSqlDirectRowEnumerator.Create(Self);
end;

function TSqlDirectRowSet.ColumnCount: Int;
begin
  Result := Length(FColumns);
end;

function TSqlDirectRowSet.Column(AIndex: Int): TSqlColumn;
begin
  if (AIndex < 0) or (AIndex >= Length(FColumns)) then
    raise ESqlStateError.Create(
      'Column index out of range: ' + IntToStr(AIndex), 'blaise-sql',
      'column', '', 0, sdUsable);
  Result := FColumns[AIndex];
end;

function TSqlDirectRowSet.FetchNext(out ARow: TSqlRow): Boolean;
var
  I: Int;
  Vals: array of TSqlValue;
begin
  ARow := nil;
  if FClosed then
    raise ESqlStateError.Create('Row set is closed', 'blaise-sql',
      'fetch', '', 0, sdUsable);
  FGuard.Check();
  if FFinished then
  begin
    Result := False;
    Exit;
  end;
  if not FCursor.Fetch(FOp) then
  begin
    FFinished := True;
    try
      FCursor.Finish(FOp);
    finally
      ReleaseParent();
    end;
    Result := False;
    Exit;
  end;
  SetLength(Vals, Length(FColumns));
  for I := 0 to High(Vals) do
    Vals[I] := FCursor.Value(I);
  ARow := TSqlDirectRow.Create(FColumns, Vals);
  Result := True;
end;

{ TSqlDirectRowEnumerator }

constructor TSqlDirectRowEnumerator.Create(ASet: TSqlDirectRowSet);
begin
  inherited Create();
  FSet := ASet;
  FRow := nil;
end;

function TSqlDirectRowEnumerator.MoveNext: Boolean;
var
  Next: TSqlRow;
begin
  if FSet.FetchNext(Next) then
  begin
    FRow := Next;
    Result := True;
    Exit;
  end;
  Result := False;
end;

function TSqlDirectRowEnumerator.GetCurrent: TSqlRow;
begin
  if FRow = nil then
    raise ESqlStateError.Create(
      'Row enumerator is not positioned on a row', 'blaise-sql',
      'current', '', 0, sdUsable);
  Result := FRow;
end;

end.
