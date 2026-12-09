{
  blaise-sql — driver-neutral SQL library, core contract scaffold (card K0).

  Unit Sql.Types owns the shared signatures: logical kinds, column metadata,
  the TSqlValue record surface, one-shot parameters, command results,
  operations, transaction options and the error/disposition vocabulary.
  Value bodies, constructors beyond the frozen seams and reader semantics
  belong to card V1; streaming/document payloads belong to card V2. Every
  stub below raises ESqlNotImplemented until its owning card lands.
}

unit Sql.Types;

interface

uses
  DateUtils, Generics.Collections, Json.Types, Numerics.Decimal, Streams,
  SysUtils, Uuid, Xml.Types;

type
  { Logical SQL kinds. The driver translates between these and its native
    type identity at the backend boundary. skUnknown marks a present column
    the driver cannot identify (Exists still distinguishes it from Missing)
    and a standalone value with no usable type information. skArray carries
    its element kind; see TSqlValue.ElementKind. }
  TSqlKind = (skUnknown, skBoolean, skInt64, skUInt64, skFloat64, skText,
    skBinary, skUuid, skDecimal, skDate, skTime, skDateTime, skInstant,
    skDuration, skJson, skXml, skArray);

  { TSqlColumn — immutable descriptor of one projected result column. }
  TSqlColumn = record
    Name: string;
    Ordinal: Int;
    SqlKind: TSqlKind;
    NativeType: string;
    Precision: Int;
    Scale: Int;
    Nullable: Boolean;
  end;

  { Ordered projection metadata; Length(Columns) always equals ColumnCount. }
  TSqlColumnArray = array of TSqlColumn;

  TStringArray = array of string;
  TBooleanArray = array of Boolean;
  TInt64Array = array of Int64;
  TUInt64Array = array of UInt64;
  TFloat64Array = array of Float64;
  TDecimalArray = array of TDecimal;
  TUuidArray = array of TUuid;
  TDateArray = array of TDate;
  TTimeArray = array of TTime;
  TDateTimeArray = array of TDateTime;
  TInstantArray = array of TInstant;
  TDurationArray = array of TDuration;

  { TSqlValue — one cell, including the Missing and SQL NULL states.
    The record's payload is private to Sql.Types. A present column keeps
    Name/Ordinal/SqlKind from its descriptor; Missing has Name = '',
    Ordinal = -1 and SqlKind = skUnknown; a standalone parameter value has
    no result-column name or ordinal but carries its logical kind. }
  TSqlValue = record
  private
    FName: string;
    FSqlKind: TSqlKind;
    FOrdinal: Int;
    FExists: Boolean;
    FIsNull: Boolean;
    FElementKind: TSqlKind;
    FBool: Boolean;
    FInt: Int64;
    FUInt: UInt64;
    FFloat: Float64;
    FText: string;
    FBytes: array of Byte;
    FDecimal: TDecimal;
    FUuid: TUuid;
    FDate: TDate;
    FTime: TTime;
    FDateTime: TDateTime;
    FInstant: TInstant;
    FDuration: TDuration;
    FOffset: TTimeZoneOffset;
    FHasOffset: Boolean;
    FPayload: TObject;
  public
    property Name: string read FName;
    property SqlKind: TSqlKind read FSqlKind;
    property Ordinal: Int read FOrdinal;
    property Exists: Boolean read FExists;
    property IsNull: Boolean read FIsNull;
    property ElementKind: TSqlKind read FElementKind;
    function ReadString(out AValue: string): Boolean; overload;
    function ReadString(out AValues: TStringArray): Boolean; overload;
    function ReadBoolean(out AValue: Boolean): Boolean; overload;
    function ReadBoolean(out AValues: TBooleanArray): Boolean; overload;
    function ReadInt64(out AValue: Int64): Boolean; overload;
    function ReadInt64(out AValues: TInt64Array): Boolean; overload;
    function ReadUInt64(out AValue: UInt64): Boolean; overload;
    function ReadUInt64(out AValues: TUInt64Array): Boolean; overload;
    function ReadFloat64(out AValue: Float64): Boolean; overload;
    function ReadFloat64(out AValues: TFloat64Array): Boolean; overload;
    function ReadDecimal(out ADecimal: TDecimal): Boolean; overload;
    function ReadDecimal(out AValues: TDecimalArray): Boolean; overload;
    function ReadUuid(out AValue: TUuid): Boolean; overload;
    function ReadUuid(out AValues: TUuidArray): Boolean; overload;
    function ReadDate(out AValue: TDate): Boolean; overload;
    function ReadDate(out AValues: TDateArray): Boolean; overload;
    function ReadTime(out AValue: TTime): Boolean; overload;
    function ReadTime(out AValues: TTimeArray): Boolean; overload;
    function ReadDateTime(out AValue: TDateTime): Boolean; overload;
    function ReadDateTime(out AValues: TDateTimeArray): Boolean; overload;
    function ReadInstant(out AValue: TInstant): Boolean; overload;
    function ReadInstant(out AValues: TInstantArray): Boolean; overload;
    function ReadDuration(out AValue: TDuration): Boolean; overload;
    function ReadDuration(out AValues: TDurationArray): Boolean; overload;
    function ReadOriginalOffset(out AValue: TTimeZoneOffset): Boolean;
    function ReadStream(out AValue: IInputStream): Boolean;
    function ReadTextStream(out AValue: TStreamReader): Boolean;
    function ReadJSONObject(out AValue: TJSONObject): Boolean;
    function ReadXMLDocument(out AValue: TXMLDocument): Boolean;
    function AsInt64: Int64;
  end;

  { TSqlCommandResult — outcome of one executed command. An unknown
    affected count is distinct from zero: HasRowsAffected is False. }
  TSqlCommandResult = record
    HasRowsAffected: Boolean;
    RowsAffected: Int64;
  end;

  TSqlCommandResults = TList<TSqlCommandResult>;

  { TSqlParam — one named one-shot argument. The bind marker name lives
    here, not on TSqlValue. Duplicate names in one argument array are
    rejected by the caller path. }
  TSqlParam = record
    Name: string;
    Value: TSqlValue;
  end;

  { TSqlOperation — optional absolute monotonic deadline. A query retains
    the operation through the final fetch; a batch spans all its entries. }
  TSqlOperation = record
    HasDeadline: Boolean;
    DeadlineNs: Int64;
  end;

  TSqlIsolation = (siDriverDefault, siReadCommitted, siRepeatableRead,
    siSerializable);

  { Portable transaction request. Unsupported guarantees are rejected
    before user SQL runs. }
  TSqlTxOptions = record
    Isolation: TSqlIsolation;
    ReadOnly: Boolean;
  end;

  TSqlTxState = (stActive, stRollbackRequired, stCommitted, stRolledBack,
    stUnknown);

  { Who owns the commit decision and what the set knows about it. }
  TSqlCommandSetOutcome = (scoPending, scoNotCommitted, scoCommitted,
    scoCallerOwned, scoUnknown);

  TSqlNamedVariablePattern = (ColonPrefix, AtPrefix, Mustash);

  { How the session behind a failed call should be treated. }
  TSqlSessionDisposition = (sdUsable, sdRetire, sdUnknown);

  { Base SQL failure. Disposition guides pool reset-or-retire; SqlState
    carries the backend SQLSTATE when supplied. }
  ESqlError = class(Exception)
  public
    DriverName: string;
    Operation: string;
    SqlState: string;
    NativeCode: Int;
    Disposition: TSqlSessionDisposition;
    constructor Create(const AMsg, ADriver, AOperation, ASqlState: string;
      ANativeCode: Int; ADisposition: TSqlSessionDisposition);
  end;

  ESqlBindingError = class(ESqlError)
  end;

  ESqlConversionError = class(ESqlError)
  end;

  { Busy, closed, stale-generation or revoked-handle misuse. }
  ESqlStateError = class(ESqlError)
  end;

  ESqlUnsupportedError = class(ESqlError)
  end;

  ESqlTimeoutError = class(ESqlError)
  end;

  { Commit acknowledgement lost: the write may have taken effect. }
  ESqlUnknownOutcomeError = class(ESqlError)
  end;

  { Scaffold seam marker. Raised by every K0 stub body until its owning
    card (V1, V2, R1, R2, S1, S2, X1, T1, P1, C1, C2) lands. }
  ESqlNotImplemented = class(ESqlError)
  end;

function SqlMissing: TSqlValue;
function SqlNull(AKind: TSqlKind): TSqlValue;
function SqlOpaqueValue(AKind: TSqlKind; APayload: TObject): TSqlValue;
function SqlBool(AValue: Boolean): TSqlValue;
function SqlInt64(AValue: Int64): TSqlValue;
function SqlUInt64(AValue: UInt64): TSqlValue;
function SqlFloat64(AValue: Float64): TSqlValue;
function SqlText(const AValue: string): TSqlValue;
function SqlBytes(const AValue: array of Byte): TSqlValue;
function SqlDecimal(const AValue: TDecimal): TSqlValue;
function SqlUuid(const AValue: TUuid): TSqlValue;
function SqlDate(AValue: TDate): TSqlValue;
function SqlTime(AValue: TTime): TSqlValue;
function SqlDateTime(AValue: TDateTime): TSqlValue;
function SqlInstant(AValue: TInstant): TSqlValue; overload;
function SqlInstant(AValue: TInstant;
  const AOriginalOffset: TTimeZoneOffset): TSqlValue; overload;
function SqlDuration(AValue: TDuration): TSqlValue;
function SqlParam(const AName: string; const AValue: TSqlValue): TSqlParam;
function SqlNoDeadline: TSqlOperation;
function SqlDeadline(ADeadlineNs: Int64): TSqlOperation;
function SqlDefaultTxOptions: TSqlTxOptions;

implementation

constructor ESqlError.Create(const AMsg, ADriver, AOperation,
  ASqlState: string; ANativeCode: Int;
  ADisposition: TSqlSessionDisposition);
begin
  inherited Create(AMsg);
  DriverName := ADriver;
  Operation := AOperation;
  SqlState := ASqlState;
  NativeCode := ANativeCode;
  Disposition := ADisposition;
end;

function NotYet(const AWhat: string): ESqlNotImplemented;
begin
  Result := ESqlNotImplemented.Create(AWhat + ' is not implemented yet',
    'blaise-sql', AWhat, '', 0, sdUsable);
end;

function SqlMissing: TSqlValue;
begin
  Result.FName := '';
  Result.FSqlKind := skUnknown;
  Result.FOrdinal := -1;
  Result.FExists := False;
  Result.FIsNull := False;
  Result.FElementKind := skUnknown;
  Result.FPayload := nil;
end;

function SqlNull(AKind: TSqlKind): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := AKind;
  Result.FExists := True;
  Result.FIsNull := True;
end;

function SqlOpaqueValue(AKind: TSqlKind; APayload: TObject): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := AKind;
  Result.FExists := True;
  Result.FIsNull := False;
  Result.FPayload := APayload;
end;

function SqlBool(AValue: Boolean): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skBoolean;
  Result.FExists := True;
end;

function SqlInt64(AValue: Int64): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skInt64;
  Result.FExists := True;
end;

function SqlUInt64(AValue: UInt64): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skUInt64;
  Result.FExists := True;
end;

function SqlFloat64(AValue: Float64): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skFloat64;
  Result.FExists := True;
end;

function SqlText(const AValue: string): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skText;
  Result.FExists := True;
end;

function SqlBytes(const AValue: array of Byte): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skBinary;
  Result.FExists := True;
end;

function SqlDecimal(const AValue: TDecimal): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skDecimal;
  Result.FExists := True;
end;

function SqlUuid(const AValue: TUuid): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skUuid;
  Result.FExists := True;
end;

function SqlDate(AValue: TDate): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skDate;
  Result.FExists := True;
end;

function SqlTime(AValue: TTime): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skTime;
  Result.FExists := True;
end;

function SqlDateTime(AValue: TDateTime): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skDateTime;
  Result.FExists := True;
end;

function SqlInstant(AValue: TInstant): TSqlValue; overload;
begin
  Result := SqlMissing();
  Result.FSqlKind := skInstant;
  Result.FExists := True;
  Result.FHasOffset := False;
end;

function SqlInstant(AValue: TInstant;
  const AOriginalOffset: TTimeZoneOffset): TSqlValue; overload;
begin
  Result := SqlMissing();
  Result.FSqlKind := skInstant;
  Result.FExists := True;
  Result.FHasOffset := True;
end;

function SqlDuration(AValue: TDuration): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skDuration;
  Result.FExists := True;
end;

function SqlParam(const AName: string; const AValue: TSqlValue): TSqlParam;
begin
  Result.Name := AName;
  Result.Value := AValue;
end;

function SqlNoDeadline: TSqlOperation;
begin
  Result.HasDeadline := False;
  Result.DeadlineNs := 0;
end;

function SqlDeadline(ADeadlineNs: Int64): TSqlOperation;
begin
  Result.HasDeadline := True;
  Result.DeadlineNs := ADeadlineNs;
end;

function SqlDefaultTxOptions: TSqlTxOptions;
begin
  Result.Isolation := siDriverDefault;
  Result.ReadOnly := False;
end;

function TSqlValue.ReadString(out AValue: string): Boolean;
begin
  raise NotYet('TSqlValue.ReadString');
end;

function TSqlValue.ReadString(out AValues: TStringArray): Boolean;
begin
  raise NotYet('TSqlValue.ReadString array');
end;

function TSqlValue.ReadBoolean(out AValue: Boolean): Boolean;
begin
  raise NotYet('TSqlValue.ReadBoolean');
end;

function TSqlValue.ReadBoolean(out AValues: TBooleanArray): Boolean;
begin
  raise NotYet('TSqlValue.ReadBoolean array');
end;

function TSqlValue.ReadInt64(out AValue: Int64): Boolean;
begin
  raise NotYet('TSqlValue.ReadInt64');
end;

function TSqlValue.ReadInt64(out AValues: TInt64Array): Boolean;
begin
  raise NotYet('TSqlValue.ReadInt64 array');
end;

function TSqlValue.ReadUInt64(out AValue: UInt64): Boolean;
begin
  raise NotYet('TSqlValue.ReadUInt64');
end;

function TSqlValue.ReadUInt64(out AValues: TUInt64Array): Boolean;
begin
  raise NotYet('TSqlValue.ReadUInt64 array');
end;

function TSqlValue.ReadFloat64(out AValue: Float64): Boolean;
begin
  raise NotYet('TSqlValue.ReadFloat64');
end;

function TSqlValue.ReadFloat64(out AValues: TFloat64Array): Boolean;
begin
  raise NotYet('TSqlValue.ReadFloat64 array');
end;

function TSqlValue.ReadDecimal(out ADecimal: TDecimal): Boolean;
begin
  raise NotYet('TSqlValue.ReadDecimal');
end;

function TSqlValue.ReadDecimal(out AValues: TDecimalArray): Boolean;
begin
  raise NotYet('TSqlValue.ReadDecimal array');
end;

function TSqlValue.ReadUuid(out AValue: TUuid): Boolean;
begin
  raise NotYet('TSqlValue.ReadUuid');
end;

function TSqlValue.ReadUuid(out AValues: TUuidArray): Boolean;
begin
  raise NotYet('TSqlValue.ReadUuid array');
end;

function TSqlValue.ReadDate(out AValue: TDate): Boolean;
begin
  raise NotYet('TSqlValue.ReadDate');
end;

function TSqlValue.ReadDate(out AValues: TDateArray): Boolean;
begin
  raise NotYet('TSqlValue.ReadDate array');
end;

function TSqlValue.ReadTime(out AValue: TTime): Boolean;
begin
  raise NotYet('TSqlValue.ReadTime');
end;

function TSqlValue.ReadTime(out AValues: TTimeArray): Boolean;
begin
  raise NotYet('TSqlValue.ReadTime array');
end;

function TSqlValue.ReadDateTime(out AValue: TDateTime): Boolean;
begin
  raise NotYet('TSqlValue.ReadDateTime');
end;

function TSqlValue.ReadDateTime(out AValues: TDateTimeArray): Boolean;
begin
  raise NotYet('TSqlValue.ReadDateTime array');
end;

function TSqlValue.ReadInstant(out AValue: TInstant): Boolean;
begin
  raise NotYet('TSqlValue.ReadInstant');
end;

function TSqlValue.ReadInstant(out AValues: TInstantArray): Boolean;
begin
  raise NotYet('TSqlValue.ReadInstant array');
end;

function TSqlValue.ReadDuration(out AValue: TDuration): Boolean;
begin
  raise NotYet('TSqlValue.ReadDuration');
end;

function TSqlValue.ReadDuration(out AValues: TDurationArray): Boolean;
begin
  raise NotYet('TSqlValue.ReadDuration array');
end;

function TSqlValue.ReadOriginalOffset(out AValue: TTimeZoneOffset): Boolean;
begin
  raise NotYet('TSqlValue.ReadOriginalOffset');
end;

function TSqlValue.ReadStream(out AValue: IInputStream): Boolean;
begin
  raise NotYet('TSqlValue.ReadStream');
end;

function TSqlValue.ReadTextStream(out AValue: TStreamReader): Boolean;
begin
  raise NotYet('TSqlValue.ReadTextStream');
end;

function TSqlValue.ReadJSONObject(out AValue: TJSONObject): Boolean;
begin
  raise NotYet('TSqlValue.ReadJSONObject');
end;

function TSqlValue.ReadXMLDocument(out AValue: TXMLDocument): Boolean;
begin
  raise NotYet('TSqlValue.ReadXMLDocument');
end;

function TSqlValue.AsInt64: Int64;
begin
  raise NotYet('TSqlValue.AsInt64');
end;

end.
