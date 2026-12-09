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

  { Shared binder. Implemented once here (card S1 fills in the bodies);
    both statement siblings inherit every overload. }
  TSqlPreparedStatement = class
  protected
    constructor Create;
  public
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
  public
    procedure AddBatch;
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

function NotYet(const AWhat: string): ESqlNotImplemented;
begin
  Result := ESqlNotImplemented.Create(AWhat + ' is not implemented yet',
    'blaise-sql', AWhat, '', 0, sdUsable);
end;

function SqlConnect(AConnector: TSqlConnector;
  const AOp: TSqlOperation): TSqlConnection;
begin
  raise NotYet('SqlConnect');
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

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValue: TSqlValue);
begin
  raise NotYet('TSqlPreparedStatement.Bind positional value');
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of string);
begin
  raise NotYet('TSqlPreparedStatement.Bind positional strings');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of string);
begin
  raise NotYet('TSqlPreparedStatement.Bind named strings');
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of Boolean);
begin
  raise NotYet('TSqlPreparedStatement.Bind positional booleans');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of Boolean);
begin
  raise NotYet('TSqlPreparedStatement.Bind named booleans');
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of Int64);
begin
  raise NotYet('TSqlPreparedStatement.Bind positional int64s');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of Int64);
begin
  raise NotYet('TSqlPreparedStatement.Bind named int64s');
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of UInt64);
begin
  raise NotYet('TSqlPreparedStatement.Bind positional uint64s');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of UInt64);
begin
  raise NotYet('TSqlPreparedStatement.Bind named uint64s');
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of Float64);
begin
  raise NotYet('TSqlPreparedStatement.Bind positional float64s');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of Float64);
begin
  raise NotYet('TSqlPreparedStatement.Bind named float64s');
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TDecimal);
begin
  raise NotYet('TSqlPreparedStatement.Bind positional decimals');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TDecimal);
begin
  raise NotYet('TSqlPreparedStatement.Bind named decimals');
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TUuid);
begin
  raise NotYet('TSqlPreparedStatement.Bind positional uuids');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TUuid);
begin
  raise NotYet('TSqlPreparedStatement.Bind named uuids');
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TDate);
begin
  raise NotYet('TSqlPreparedStatement.Bind positional dates');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TDate);
begin
  raise NotYet('TSqlPreparedStatement.Bind named dates');
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TTime);
begin
  raise NotYet('TSqlPreparedStatement.Bind positional times');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TTime);
begin
  raise NotYet('TSqlPreparedStatement.Bind named times');
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TDateTime);
begin
  raise NotYet('TSqlPreparedStatement.Bind positional datetimes');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TDateTime);
begin
  raise NotYet('TSqlPreparedStatement.Bind named datetimes');
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TInstant);
begin
  raise NotYet('TSqlPreparedStatement.Bind positional instants');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TInstant);
begin
  raise NotYet('TSqlPreparedStatement.Bind named instants');
end;

procedure TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TDuration);
begin
  raise NotYet('TSqlPreparedStatement.Bind positional durations');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TDuration);
begin
  raise NotYet('TSqlPreparedStatement.Bind named durations');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TSqlValue);
begin
  raise NotYet('TSqlPreparedStatement.Bind named value');
end;

procedure TSqlPreparedStatement.Bind(const AName: string; AValue: Boolean);
begin
  raise NotYet('TSqlPreparedStatement.Bind boolean');
end;

procedure TSqlPreparedStatement.Bind(const AName: string; AValue: Int64);
begin
  raise NotYet('TSqlPreparedStatement.Bind int64');
end;

procedure TSqlPreparedStatement.Bind(const AName: string; AValue: UInt64);
begin
  raise NotYet('TSqlPreparedStatement.Bind uint64');
end;

procedure TSqlPreparedStatement.Bind(const AName: string; AValue: Float64);
begin
  raise NotYet('TSqlPreparedStatement.Bind float64');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: string);
begin
  raise NotYet('TSqlPreparedStatement.Bind string');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: array of Byte);
begin
  raise NotYet('TSqlPreparedStatement.Bind bytes');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TDecimal);
begin
  raise NotYet('TSqlPreparedStatement.Bind decimal');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TUuid);
begin
  raise NotYet('TSqlPreparedStatement.Bind uuid');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TDate);
begin
  raise NotYet('TSqlPreparedStatement.Bind date');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TTime);
begin
  raise NotYet('TSqlPreparedStatement.Bind time');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TDateTime);
begin
  raise NotYet('TSqlPreparedStatement.Bind datetime');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TInstant);
begin
  raise NotYet('TSqlPreparedStatement.Bind instant');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TDuration);
begin
  raise NotYet('TSqlPreparedStatement.Bind duration');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TInstant; const AOriginalOffset: TTimeZoneOffset);
begin
  raise NotYet('TSqlPreparedStatement.Bind instant with offset');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: IInputStream);
begin
  raise NotYet('TSqlPreparedStatement.Bind stream');
end;

procedure TSqlPreparedStatement.BindTextStream(const AName: string;
  const AValue: IInputStream);
begin
  raise NotYet('TSqlPreparedStatement.BindTextStream');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TJSONObject);
begin
  raise NotYet('TSqlPreparedStatement.Bind json');
end;

procedure TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TXMLDocument);
begin
  raise NotYet('TSqlPreparedStatement.Bind xml');
end;

procedure TBatchStatement.AddBatch;
begin
  raise NotYet('TBatchStatement.AddBatch');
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
  raise NotYet('TSqlRow.Has');
end;

function TSqlRow.Has(const AName: string): Boolean;
begin
  raise NotYet('TSqlRow.Has named');
end;

function TSqlRow.ReadString(AIndex: Int; out AValue: string): Boolean;
begin
  raise NotYet('TSqlRow.ReadString');
end;

function TSqlRow.ReadString(const AName: string; out AValue: string): Boolean;
begin
  raise NotYet('TSqlRow.ReadString named');
end;

function TSqlRow.ReadString(AIndex: Int;
  out AValues: TStringArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadString array');
end;

function TSqlRow.ReadString(const AName: string;
  out AValues: TStringArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadString named array');
end;

function TSqlRow.ReadBoolean(AIndex: Int; out AValue: Boolean): Boolean;
begin
  raise NotYet('TSqlRow.ReadBoolean');
end;

function TSqlRow.ReadBoolean(const AName: string;
  out AValue: Boolean): Boolean;
begin
  raise NotYet('TSqlRow.ReadBoolean named');
end;

function TSqlRow.ReadBoolean(AIndex: Int;
  out AValues: TBooleanArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadBoolean array');
end;

function TSqlRow.ReadBoolean(const AName: string;
  out AValues: TBooleanArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadBoolean named array');
end;

function TSqlRow.ReadInt64(AIndex: Int; out AValue: Int64): Boolean;
begin
  raise NotYet('TSqlRow.ReadInt64');
end;

function TSqlRow.ReadInt64(const AName: string; out AValue: Int64): Boolean;
begin
  raise NotYet('TSqlRow.ReadInt64 named');
end;

function TSqlRow.ReadInt64(AIndex: Int; out AValues: TInt64Array): Boolean;
begin
  raise NotYet('TSqlRow.ReadInt64 array');
end;

function TSqlRow.ReadInt64(const AName: string;
  out AValues: TInt64Array): Boolean;
begin
  raise NotYet('TSqlRow.ReadInt64 named array');
end;

function TSqlRow.ReadUInt64(AIndex: Int; out AValue: UInt64): Boolean;
begin
  raise NotYet('TSqlRow.ReadUInt64');
end;

function TSqlRow.ReadUInt64(const AName: string;
  out AValue: UInt64): Boolean;
begin
  raise NotYet('TSqlRow.ReadUInt64 named');
end;

function TSqlRow.ReadUInt64(AIndex: Int;
  out AValues: TUInt64Array): Boolean;
begin
  raise NotYet('TSqlRow.ReadUInt64 array');
end;

function TSqlRow.ReadUInt64(const AName: string;
  out AValues: TUInt64Array): Boolean;
begin
  raise NotYet('TSqlRow.ReadUInt64 named array');
end;

function TSqlRow.ReadFloat64(AIndex: Int; out AValue: Float64): Boolean;
begin
  raise NotYet('TSqlRow.ReadFloat64');
end;

function TSqlRow.ReadFloat64(const AName: string;
  out AValue: Float64): Boolean;
begin
  raise NotYet('TSqlRow.ReadFloat64 named');
end;

function TSqlRow.ReadFloat64(AIndex: Int;
  out AValues: TFloat64Array): Boolean;
begin
  raise NotYet('TSqlRow.ReadFloat64 array');
end;

function TSqlRow.ReadFloat64(const AName: string;
  out AValues: TFloat64Array): Boolean;
begin
  raise NotYet('TSqlRow.ReadFloat64 named array');
end;

function TSqlRow.ReadDecimal(AIndex: Int; out ADecimal: TDecimal): Boolean;
begin
  raise NotYet('TSqlRow.ReadDecimal');
end;

function TSqlRow.ReadDecimal(const AName: string;
  out ADecimal: TDecimal): Boolean;
begin
  raise NotYet('TSqlRow.ReadDecimal named');
end;

function TSqlRow.ReadDecimal(AIndex: Int;
  out AValues: TDecimalArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadDecimal array');
end;

function TSqlRow.ReadDecimal(const AName: string;
  out AValues: TDecimalArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadDecimal named array');
end;

function TSqlRow.ReadUuid(AIndex: Int; out AValue: TUuid): Boolean;
begin
  raise NotYet('TSqlRow.ReadUuid');
end;

function TSqlRow.ReadUuid(const AName: string; out AValue: TUuid): Boolean;
begin
  raise NotYet('TSqlRow.ReadUuid named');
end;

function TSqlRow.ReadUuid(AIndex: Int; out AValues: TUuidArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadUuid array');
end;

function TSqlRow.ReadUuid(const AName: string;
  out AValues: TUuidArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadUuid named array');
end;

function TSqlRow.ReadDate(AIndex: Int; out AValue: TDate): Boolean;
begin
  raise NotYet('TSqlRow.ReadDate');
end;

function TSqlRow.ReadDate(const AName: string; out AValue: TDate): Boolean;
begin
  raise NotYet('TSqlRow.ReadDate named');
end;

function TSqlRow.ReadDate(AIndex: Int; out AValues: TDateArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadDate array');
end;

function TSqlRow.ReadDate(const AName: string;
  out AValues: TDateArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadDate named array');
end;

function TSqlRow.ReadTime(AIndex: Int; out AValue: TTime): Boolean;
begin
  raise NotYet('TSqlRow.ReadTime');
end;

function TSqlRow.ReadTime(const AName: string; out AValue: TTime): Boolean;
begin
  raise NotYet('TSqlRow.ReadTime named');
end;

function TSqlRow.ReadTime(AIndex: Int; out AValues: TTimeArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadTime array');
end;

function TSqlRow.ReadTime(const AName: string;
  out AValues: TTimeArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadTime named array');
end;

function TSqlRow.ReadDateTime(AIndex: Int; out AValue: TDateTime): Boolean;
begin
  raise NotYet('TSqlRow.ReadDateTime');
end;

function TSqlRow.ReadDateTime(const AName: string;
  out AValue: TDateTime): Boolean;
begin
  raise NotYet('TSqlRow.ReadDateTime named');
end;

function TSqlRow.ReadDateTime(AIndex: Int;
  out AValues: TDateTimeArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadDateTime array');
end;

function TSqlRow.ReadDateTime(const AName: string;
  out AValues: TDateTimeArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadDateTime named array');
end;

function TSqlRow.ReadInstant(AIndex: Int; out AValue: TInstant): Boolean;
begin
  raise NotYet('TSqlRow.ReadInstant');
end;

function TSqlRow.ReadInstant(const AName: string;
  out AValue: TInstant): Boolean;
begin
  raise NotYet('TSqlRow.ReadInstant named');
end;

function TSqlRow.ReadInstant(AIndex: Int;
  out AValues: TInstantArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadInstant array');
end;

function TSqlRow.ReadInstant(const AName: string;
  out AValues: TInstantArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadInstant named array');
end;

function TSqlRow.ReadDuration(AIndex: Int; out AValue: TDuration): Boolean;
begin
  raise NotYet('TSqlRow.ReadDuration');
end;

function TSqlRow.ReadDuration(const AName: string;
  out AValue: TDuration): Boolean;
begin
  raise NotYet('TSqlRow.ReadDuration named');
end;

function TSqlRow.ReadDuration(AIndex: Int;
  out AValues: TDurationArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadDuration array');
end;

function TSqlRow.ReadDuration(const AName: string;
  out AValues: TDurationArray): Boolean;
begin
  raise NotYet('TSqlRow.ReadDuration named array');
end;

function TSqlRow.ReadOriginalOffset(AIndex: Int;
  out AValue: TTimeZoneOffset): Boolean;
begin
  raise NotYet('TSqlRow.ReadOriginalOffset');
end;

function TSqlRow.ReadOriginalOffset(const AName: string;
  out AValue: TTimeZoneOffset): Boolean;
begin
  raise NotYet('TSqlRow.ReadOriginalOffset named');
end;

function TSqlRow.ReadStream(AIndex: Int; out AValue: IInputStream): Boolean;
begin
  raise NotYet('TSqlRow.ReadStream');
end;

function TSqlRow.ReadStream(const AName: string;
  out AValue: IInputStream): Boolean;
begin
  raise NotYet('TSqlRow.ReadStream named');
end;

function TSqlRow.ReadTextStream(AIndex: Int;
  out AValue: TStreamReader): Boolean;
begin
  raise NotYet('TSqlRow.ReadTextStream');
end;

function TSqlRow.ReadTextStream(const AName: string;
  out AValue: TStreamReader): Boolean;
begin
  raise NotYet('TSqlRow.ReadTextStream named');
end;

function TSqlRow.ReadJSONObject(AIndex: Int;
  out AValue: TJSONObject): Boolean;
begin
  raise NotYet('TSqlRow.ReadJSONObject');
end;

function TSqlRow.ReadJSONObject(const AName: string;
  out AValue: TJSONObject): Boolean;
begin
  raise NotYet('TSqlRow.ReadJSONObject named');
end;

function TSqlRow.ReadXMLDocument(AIndex: Int;
  out AValue: TXMLDocument): Boolean;
begin
  raise NotYet('TSqlRow.ReadXMLDocument');
end;

function TSqlRow.ReadXMLDocument(const AName: string;
  out AValue: TXMLDocument): Boolean;
begin
  raise NotYet('TSqlRow.ReadXMLDocument named');
end;

end.
