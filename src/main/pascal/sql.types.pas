{
  blaise-sql — driver-neutral SQL library, shared value contracts (K0)
  with value bodies (V1) and streaming/document payload wiring (V2).

  Unit Sql.Types owns the logical kinds, column metadata, the TSqlValue
  record surface, one-shot parameters, command results, operations,
  transaction options and the error/disposition vocabulary.

  V1 implements every scalar constructor (with calendar/clock validation
  on bind), the array constructors with element kinds, immutable array
  snapshots, typed readers with strict kind checks, SqlCell/SqlColumn
  metadata factories and the strict AsInt64 accessor. V2 wires the
  stream and document readers to Sql.Payloads snapshots (the K0
  integrator seam): binary/text snapshots, independent readers, spill
  accounting and JSON/XML document reads. Only Sql.Payloads knows bytes
  and files; this unit only knows values.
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
    FStrArray: TStringArray;
    FBoolArray: TBooleanArray;
    FIntArray: TInt64Array;
    FUIntArray: TUInt64Array;
    FFloatArray: TFloat64Array;
    FDecArray: TDecimalArray;
    FUuidArray: TUuidArray;
    FDateArray: TDateArray;
    FTimeArray: TTimeArray;
    FDateTimeArray: TDateTimeArray;
    FInstantArray: TInstantArray;
    FDurArray: TDurationArray;
  public
    property Name: string read FName;
    property SqlKind: TSqlKind read FSqlKind;
    property Ordinal: Int read FOrdinal;
    property Exists: Boolean read FExists;
    property IsNull: Boolean read FIsNull;
    property ElementKind: TSqlKind read FElementKind;
    { Byte length of a binary/text payload snapshot, of a SqlBytes
      literal, or of inline text (skText, skJson, skXml); -1 when the
      cell holds no binary/text payload. Drivers use this for
      length-prefixed sends. }
    function PayloadSize: Int64;
    { True when the snapshot behind this cell spilled to a temp file. }
    function PayloadSpilled: Boolean;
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

  { Explicit array of command results (one per batch entry / set
    addition, in order). A dynamic array, not a TList alias: results
    are owned by the caller via ARC and need no Free. }
  TSqlCommandResultArray = array of TSqlCommandResult;

  { TSqlParam — one named one-shot argument. The bind marker name lives
    here, not on TSqlValue. Duplicate names in one argument array are
    rejected by the caller path. }
  TSqlParam = record
    Name: string;
    Value: TSqlValue;
  end;

  TSqlParamArray = array of TSqlParam;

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
    carries the backend SQLSTATE when supplied. The dispatch context
    fields (cards S2/C1/C2) report where a batch or command-set
    failure stopped: all three are -1 (CausedBy empty) when unknown
    or not applicable. }
  ESqlError = class(Exception)
  public
    DriverName: string;
    Operation: string;
    SqlState: string;
    NativeCode: Int;
    Disposition: TSqlSessionDisposition;
    { Zero-based command index for a command-set failure. }
    CommandIndex: Int;
    { Zero-based batch entry index for a batch failure. }
    EntryIndex: Int;
    { Acknowledged entry count before a batch failure. }
    AckedEntries: Int;
    { Original failure message when this error supersedes another one
      (for example a rollback-to failure during savepoint recovery). }
    CausedBy: string;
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
    card (R1, R2, S1, S2, X1, T1, P1, C1, C2) lands. }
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
function SqlJson(const AValue: TJSONObject): TSqlValue;
function SqlXml(const AValue: TXMLDocument): TSqlValue;
function SqlArray(const AValues: array of string): TSqlValue; overload;
function SqlArray(const AValues: array of Boolean): TSqlValue; overload;
function SqlArray(const AValues: array of Int64): TSqlValue; overload;
function SqlArray(const AValues: array of UInt64): TSqlValue; overload;
function SqlArray(const AValues: array of Float64): TSqlValue; overload;
function SqlArray(const AValues: array of TDecimal): TSqlValue; overload;
function SqlArray(const AValues: array of TUuid): TSqlValue; overload;
function SqlArray(const AValues: array of TDate): TSqlValue; overload;
function SqlArray(const AValues: array of TTime): TSqlValue; overload;
function SqlArray(const AValues: array of TDateTime): TSqlValue; overload;
function SqlArray(const AValues: array of TInstant): TSqlValue; overload;
function SqlArray(const AValues: array of TDuration): TSqlValue; overload;
function SqlNullArray(AElementKind: TSqlKind): TSqlValue;
function SqlBinaryStream(AValue: IInputStream): TSqlValue;
function SqlTextStream(AValue: IInputStream): TSqlValue;
{ Column descriptor with default native metadata (empty native type,
  zero precision/scale, nullable). }
function SqlColumn(const AName: string; AOrdinal: Int;
  AKind: TSqlKind): TSqlColumn;
{ Column descriptor with full native metadata. }
function SqlColumnEx(const AName: string; AOrdinal: Int; AKind: TSqlKind;
  const ANativeType: string; APrecision, AScale: Int;
  ANullable: Boolean): TSqlColumn;
{ Stamp a value with result-column metadata. Name, Ordinal and SqlKind
  come from the column so the cell agrees with Rows.Column(I); the
  stored payload is shared, never copied. Missing stays Missing. }
function SqlCell(const AColumn: TSqlColumn;
  const AValue: TSqlValue): TSqlValue;
{ Deep snapshot of one cell for row ownership (card R1/R2 seam). Mutable
  dynamic-array payloads (binary bytes and every typed array) are copied
  so a driver fetch-buffer reuse cannot mutate a retained row. Strings,
  decimals and payload storage are shared: strings are made unique on
  write, decimals are immutable values and storage is immutable by
  contract. Metadata (name, ordinal, kind) is preserved. }
function SqlSnapshotValue(const AValue: TSqlValue): TSqlValue;
function SqlParam(const AName: string; const AValue: TSqlValue): TSqlParam;
{ Append one command result to a result array (batch/set builders). }
procedure SqlAppendCommandResult(var AResults: TSqlCommandResultArray;
  const AValue: TSqlCommandResult);
function SqlNoDeadline: TSqlOperation;
function SqlDeadline(ADeadlineNs: Int64): TSqlOperation;
function SqlDefaultTxOptions: TSqlTxOptions;

implementation

uses
  Json.Reader, Sql.Payloads, Xml.Reader;

procedure FailBind(const AOp, AMsg: string);
begin
  raise ESqlBindingError.Create(AMsg, 'blaise-sql', AOp, '', 0, sdUsable);
end;

procedure FailConv(const AOp, AMsg: string);
begin
  raise ESqlConversionError.Create(AMsg, 'blaise-sql', AOp, '', 0,
    sdUsable);
end;

function KindLabel(AKind: TSqlKind): string;
begin
  Result := 'kind #' + IntToStr(Ord(AKind));
end;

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
  CommandIndex := -1;
  EntryIndex := -1;
  AckedEntries := -1;
  CausedBy := '';
end;

function NotYet(const AWhat: string): ESqlNotImplemented;
begin
  Result := ESqlNotImplemented.Create(AWhat + ' is not implemented yet',
    'blaise-sql', AWhat, '', 0, sdUsable);
end;

procedure CheckDateParts(const ADate: TDate; const AWhat: string);
begin
  if (ADate.Month < 1) or (ADate.Month > 12) then
  begin
    FailBind(AWhat, 'Invalid month in date bind: ' +
      IntToStr(ADate.Month));
    Exit;
  end;
  if (ADate.Day < 1) or (ADate.Day > DaysInMonth(ADate.Year, ADate.Month)) then
  begin
    FailBind(AWhat, 'Invalid day in date bind: ' + IntToStr(ADate.Day));
    Exit;
  end;
end;

procedure CheckTimeParts(const ATime: TTime; const AWhat: string);
begin
  if (ATime.Hour < 0) or (ATime.Hour > 23) then
  begin
    FailBind(AWhat, 'Invalid hour in time bind: ' + IntToStr(ATime.Hour));
    Exit;
  end;
  if (ATime.Minute < 0) or (ATime.Minute > 59) then
  begin
    FailBind(AWhat, 'Invalid minute in time bind: ' +
      IntToStr(ATime.Minute));
    Exit;
  end;
  if (ATime.Second < 0) or (ATime.Second > 59) then
  begin
    FailBind(AWhat, 'Invalid second in time bind: ' +
      IntToStr(ATime.Second));
    Exit;
  end;
  if (ATime.Nanosecond < 0) or (ATime.Nanosecond > 999999999) then
  begin
    FailBind(AWhat, 'Invalid nanosecond in time bind: ' +
      IntToStr(ATime.Nanosecond));
    Exit;
  end;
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
  Result.FBool := AValue;
end;

function SqlInt64(AValue: Int64): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skInt64;
  Result.FExists := True;
  Result.FInt := AValue;
end;

function SqlUInt64(AValue: UInt64): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skUInt64;
  Result.FExists := True;
  Result.FUInt := AValue;
end;

function SqlFloat64(AValue: Float64): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skFloat64;
  Result.FExists := True;
  Result.FFloat := AValue;
end;

function SqlText(const AValue: string): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skText;
  Result.FExists := True;
  Result.FText := AValue;
end;

function SqlBytes(const AValue: array of Byte): TSqlValue;
var
  I: Int;
begin
  Result := SqlMissing();
  Result.FSqlKind := skBinary;
  Result.FExists := True;
  SetLength(Result.FBytes, Length(AValue));
  for I := 0 to High(AValue) do
    Result.FBytes[I] := AValue[I];
end;

function SqlDecimal(const AValue: TDecimal): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skDecimal;
  Result.FExists := True;
  Result.FDecimal := AValue;
end;

function SqlUuid(const AValue: TUuid): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skUuid;
  Result.FExists := True;
  Result.FUuid := AValue;
end;

function SqlDate(AValue: TDate): TSqlValue;
begin
  CheckDateParts(AValue, 'SqlDate');
  Result := SqlMissing();
  Result.FSqlKind := skDate;
  Result.FExists := True;
  Result.FDate := AValue;
end;

function SqlTime(AValue: TTime): TSqlValue;
begin
  CheckTimeParts(AValue, 'SqlTime');
  Result := SqlMissing();
  Result.FSqlKind := skTime;
  Result.FExists := True;
  Result.FTime := AValue;
end;

function SqlDateTime(AValue: TDateTime): TSqlValue;
begin
  CheckDateParts(AValue.Date, 'SqlDateTime');
  CheckTimeParts(AValue.Time, 'SqlDateTime');
  Result := SqlMissing();
  Result.FSqlKind := skDateTime;
  Result.FExists := True;
  Result.FDateTime := AValue;
end;

function SqlInstant(AValue: TInstant): TSqlValue; overload;
begin
  Result := SqlMissing();
  Result.FSqlKind := skInstant;
  Result.FExists := True;
  Result.FInstant := AValue;
  Result.FHasOffset := False;
end;

function SqlInstant(AValue: TInstant;
  const AOriginalOffset: TTimeZoneOffset): TSqlValue; overload;
begin
  Result := SqlMissing();
  Result.FSqlKind := skInstant;
  Result.FExists := True;
  Result.FInstant := AValue;
  Result.FOffset := AOriginalOffset;
  Result.FHasOffset := True;
end;

function SqlDuration(AValue: TDuration): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skDuration;
  Result.FExists := True;
  Result.FDuration := AValue;
end;

function SqlJson(const AValue: TJSONObject): TSqlValue;
begin
  if AValue = nil then
  begin
    FailBind('SqlJson', 'Cannot bind a nil JSON object; use SqlNull');
    Exit;
  end;
  Result := SqlMissing();
  Result.FSqlKind := skJson;
  Result.FExists := True;
  Result.FText := AValue.AsJSON();
end;

function SqlXml(const AValue: TXMLDocument): TSqlValue;
begin
  if AValue = nil then
  begin
    FailBind('SqlXml', 'Cannot bind a nil XML document; use SqlNull');
    Exit;
  end;
  Result := SqlMissing();
  Result.FSqlKind := skXml;
  Result.FExists := True;
  Result.FText := AValue.AsXML();
end;

function SqlArray(const AValues: array of string): TSqlValue; overload;
var
  I: Int;
begin
  Result := SqlMissing();
  Result.FSqlKind := skArray;
  Result.FElementKind := skText;
  Result.FExists := True;
  SetLength(Result.FStrArray, Length(AValues));
  for I := 0 to High(AValues) do
    Result.FStrArray[I] := AValues[I];
end;

function SqlArray(const AValues: array of Boolean): TSqlValue; overload;
var
  I: Int;
begin
  Result := SqlMissing();
  Result.FSqlKind := skArray;
  Result.FElementKind := skBoolean;
  Result.FExists := True;
  SetLength(Result.FBoolArray, Length(AValues));
  for I := 0 to High(AValues) do
    Result.FBoolArray[I] := AValues[I];
end;

function SqlArray(const AValues: array of Int64): TSqlValue; overload;
var
  I: Int;
begin
  Result := SqlMissing();
  Result.FSqlKind := skArray;
  Result.FElementKind := skInt64;
  Result.FExists := True;
  SetLength(Result.FIntArray, Length(AValues));
  for I := 0 to High(AValues) do
    Result.FIntArray[I] := AValues[I];
end;

function SqlArray(const AValues: array of UInt64): TSqlValue; overload;
var
  I: Int;
begin
  Result := SqlMissing();
  Result.FSqlKind := skArray;
  Result.FElementKind := skUInt64;
  Result.FExists := True;
  SetLength(Result.FUIntArray, Length(AValues));
  for I := 0 to High(AValues) do
    Result.FUIntArray[I] := AValues[I];
end;

function SqlArray(const AValues: array of Float64): TSqlValue; overload;
var
  I: Int;
begin
  Result := SqlMissing();
  Result.FSqlKind := skArray;
  Result.FElementKind := skFloat64;
  Result.FExists := True;
  SetLength(Result.FFloatArray, Length(AValues));
  for I := 0 to High(AValues) do
    Result.FFloatArray[I] := AValues[I];
end;

function SqlArray(const AValues: array of TDecimal): TSqlValue; overload;
var
  I: Int;
begin
  Result := SqlMissing();
  Result.FSqlKind := skArray;
  Result.FElementKind := skDecimal;
  Result.FExists := True;
  SetLength(Result.FDecArray, Length(AValues));
  for I := 0 to High(AValues) do
    Result.FDecArray[I] := AValues[I];
end;

function SqlArray(const AValues: array of TUuid): TSqlValue; overload;
var
  I: Int;
begin
  Result := SqlMissing();
  Result.FSqlKind := skArray;
  Result.FElementKind := skUuid;
  Result.FExists := True;
  SetLength(Result.FUuidArray, Length(AValues));
  for I := 0 to High(AValues) do
    Result.FUuidArray[I] := AValues[I];
end;

function SqlArray(const AValues: array of TDate): TSqlValue; overload;
var
  I: Int;
begin
  Result := SqlMissing();
  Result.FSqlKind := skArray;
  Result.FElementKind := skDate;
  Result.FExists := True;
  SetLength(Result.FDateArray, Length(AValues));
  for I := 0 to High(AValues) do
    Result.FDateArray[I] := AValues[I];
end;

function SqlArray(const AValues: array of TTime): TSqlValue; overload;
var
  I: Int;
begin
  Result := SqlMissing();
  Result.FSqlKind := skArray;
  Result.FElementKind := skTime;
  Result.FExists := True;
  SetLength(Result.FTimeArray, Length(AValues));
  for I := 0 to High(AValues) do
    Result.FTimeArray[I] := AValues[I];
end;

function SqlArray(const AValues: array of TDateTime): TSqlValue; overload;
var
  I: Int;
begin
  Result := SqlMissing();
  Result.FSqlKind := skArray;
  Result.FElementKind := skDateTime;
  Result.FExists := True;
  SetLength(Result.FDateTimeArray, Length(AValues));
  for I := 0 to High(AValues) do
    Result.FDateTimeArray[I] := AValues[I];
end;

function SqlArray(const AValues: array of TInstant): TSqlValue; overload;
var
  I: Int;
begin
  Result := SqlMissing();
  Result.FSqlKind := skArray;
  Result.FElementKind := skInstant;
  Result.FExists := True;
  SetLength(Result.FInstantArray, Length(AValues));
  for I := 0 to High(AValues) do
    Result.FInstantArray[I] := AValues[I];
end;

function SqlArray(const AValues: array of TDuration): TSqlValue; overload;
var
  I: Int;
begin
  Result := SqlMissing();
  Result.FSqlKind := skArray;
  Result.FElementKind := skDuration;
  Result.FExists := True;
  SetLength(Result.FDurArray, Length(AValues));
  for I := 0 to High(AValues) do
    Result.FDurArray[I] := AValues[I];
end;

function SqlNullArray(AElementKind: TSqlKind): TSqlValue;
begin
  Result := SqlMissing();
  Result.FSqlKind := skArray;
  Result.FElementKind := AElementKind;
  Result.FExists := True;
  Result.FIsNull := True;
end;

function SqlBinaryStream(AValue: IInputStream): TSqlValue;
var
  Storage: TSqlPayloadStorage;
begin
  if AValue = nil then
  begin
    FailBind('SqlBinaryStream',
      'Cannot bind a nil binary stream; use SqlNull');
    Exit;
  end;
  try
    Storage := SnapshotBinary(AValue);
  except
    on E: ESqlPayloadError do
    begin
      FailBind('SqlBinaryStream', E.Message);
      Exit;
    end;
  end;
  Result := SqlMissing();
  Result.FSqlKind := skBinary;
  Result.FExists := True;
  Result.FPayload := Storage;
end;

function SqlTextStream(AValue: IInputStream): TSqlValue;
var
  Storage: TSqlPayloadStorage;
begin
  if AValue = nil then
  begin
    FailBind('SqlTextStream',
      'Cannot bind a nil text stream; use SqlNull');
    Exit;
  end;
  try
    Storage := SnapshotText(AValue);
  except
    on E: ESqlPayloadError do
    begin
      FailBind('SqlTextStream', E.Message);
      Exit;
    end;
  end;
  Result := SqlMissing();
  Result.FSqlKind := skText;
  Result.FExists := True;
  Result.FPayload := Storage;
end;

function SqlColumn(const AName: string; AOrdinal: Int;
  AKind: TSqlKind): TSqlColumn;
begin
  Result.Name := AName;
  Result.Ordinal := AOrdinal;
  Result.SqlKind := AKind;
  Result.NativeType := '';
  Result.Precision := 0;
  Result.Scale := 0;
  Result.Nullable := True;
end;

function SqlColumnEx(const AName: string; AOrdinal: Int; AKind: TSqlKind;
  const ANativeType: string; APrecision, AScale: Int;
  ANullable: Boolean): TSqlColumn;
begin
  Result.Name := AName;
  Result.Ordinal := AOrdinal;
  Result.SqlKind := AKind;
  Result.NativeType := ANativeType;
  Result.Precision := APrecision;
  Result.Scale := AScale;
  Result.Nullable := ANullable;
end;

function SqlCell(const AColumn: TSqlColumn;
  const AValue: TSqlValue): TSqlValue;
begin
  if not AValue.FExists then
  begin
    Result := SqlMissing();
    Exit;
  end;
  Result := AValue;
  Result.FName := AColumn.Name;
  Result.FOrdinal := AColumn.Ordinal;
  Result.FSqlKind := AColumn.SqlKind;
end;

function SqlSnapshotValue(const AValue: TSqlValue): TSqlValue;
var
  I: Int;
begin
  Result := AValue;
  SetLength(Result.FBytes, Length(AValue.FBytes));
  for I := 0 to High(AValue.FBytes) do
    Result.FBytes[I] := AValue.FBytes[I];
  SetLength(Result.FStrArray, Length(AValue.FStrArray));
  for I := 0 to High(AValue.FStrArray) do
    Result.FStrArray[I] := AValue.FStrArray[I];
  SetLength(Result.FBoolArray, Length(AValue.FBoolArray));
  for I := 0 to High(AValue.FBoolArray) do
    Result.FBoolArray[I] := AValue.FBoolArray[I];
  SetLength(Result.FIntArray, Length(AValue.FIntArray));
  for I := 0 to High(AValue.FIntArray) do
    Result.FIntArray[I] := AValue.FIntArray[I];
  SetLength(Result.FUIntArray, Length(AValue.FUIntArray));
  for I := 0 to High(AValue.FUIntArray) do
    Result.FUIntArray[I] := AValue.FUIntArray[I];
  SetLength(Result.FFloatArray, Length(AValue.FFloatArray));
  for I := 0 to High(AValue.FFloatArray) do
    Result.FFloatArray[I] := AValue.FFloatArray[I];
  SetLength(Result.FDecArray, Length(AValue.FDecArray));
  for I := 0 to High(AValue.FDecArray) do
    Result.FDecArray[I] := AValue.FDecArray[I];
  SetLength(Result.FUuidArray, Length(AValue.FUuidArray));
  for I := 0 to High(AValue.FUuidArray) do
    Result.FUuidArray[I] := AValue.FUuidArray[I];
  SetLength(Result.FDateArray, Length(AValue.FDateArray));
  for I := 0 to High(AValue.FDateArray) do
    Result.FDateArray[I] := AValue.FDateArray[I];
  SetLength(Result.FTimeArray, Length(AValue.FTimeArray));
  for I := 0 to High(AValue.FTimeArray) do
    Result.FTimeArray[I] := AValue.FTimeArray[I];
  SetLength(Result.FDateTimeArray, Length(AValue.FDateTimeArray));
  for I := 0 to High(AValue.FDateTimeArray) do
    Result.FDateTimeArray[I] := AValue.FDateTimeArray[I];
  SetLength(Result.FInstantArray, Length(AValue.FInstantArray));
  for I := 0 to High(AValue.FInstantArray) do
    Result.FInstantArray[I] := AValue.FInstantArray[I];
  SetLength(Result.FDurArray, Length(AValue.FDurArray));
  for I := 0 to High(AValue.FDurArray) do
    Result.FDurArray[I] := AValue.FDurArray[I];
end;

function SqlParam(const AName: string; const AValue: TSqlValue): TSqlParam;
begin
  Result.Name := AName;
  Result.Value := AValue;
end;

procedure SqlAppendCommandResult(var AResults: TSqlCommandResultArray;
  const AValue: TSqlCommandResult);
begin
  SetLength(AResults, Length(AResults) + 1);
  AResults[High(AResults)] := AValue;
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

function TSqlValue.PayloadSize: Int64;
begin
  if FPayload is TSqlPayloadStorage then
  begin
    Result := (FPayload as TSqlPayloadStorage).Size;
    Exit;
  end;
  if FSqlKind = skBinary then
  begin
    Result := Int64(Length(FBytes));
    Exit;
  end;
  if (FSqlKind = skText) or (FSqlKind = skJson) or (FSqlKind = skXml) then
  begin
    Result := Int64(Length(FText));
    Exit;
  end;
  Result := -1;
end;

function TSqlValue.PayloadSpilled: Boolean;
begin
  Result := (FPayload is TSqlPayloadStorage) and
    (FPayload as TSqlPayloadStorage).Spilled;
end;

function TSqlValue.ReadString(out AValue: string): Boolean;
begin
  if (not FExists) or FIsNull then
  begin
    AValue := '';
    Result := False;
    Exit;
  end;
  if FPayload is TSqlPayloadStorage then
  begin
    if FSqlKind <> skText then
    begin
      FailConv('TSqlValue.ReadString', 'Cannot read ' +
        KindLabel(FSqlKind) + ' as text');
      Exit;
    end;
    AValue := (FPayload as TSqlPayloadStorage).ToText();
    Result := True;
    Exit;
  end;
  if (FSqlKind = skText) or (FSqlKind = skJson) or (FSqlKind = skXml) then
  begin
    AValue := FText;
    Result := True;
    Exit;
  end;
  FailConv('TSqlValue.ReadString', 'Cannot read ' + KindLabel(FSqlKind) +
    ' as text');
  Result := False;
end;

function TSqlValue.ReadString(out AValues: TStringArray): Boolean;
var
  I: Int;
begin
  if (not FExists) or FIsNull then
  begin
    SetLength(AValues, 0);
    Result := False;
    Exit;
  end;
  if (FSqlKind <> skArray) or (FElementKind <> skText) or
    (FPayload <> nil) then
  begin
    FailConv('TSqlValue.ReadString array', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as a text array');
    Exit;
  end;
  SetLength(AValues, Length(FStrArray));
  for I := 0 to High(FStrArray) do
    AValues[I] := FStrArray[I];
  Result := True;
end;

function TSqlValue.ReadBoolean(out AValue: Boolean): Boolean;
begin
  if (not FExists) or FIsNull then
  begin
    AValue := False;
    Result := False;
    Exit;
  end;
  if FSqlKind <> skBoolean then
  begin
    FailConv('TSqlValue.ReadBoolean', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as Boolean');
    Exit;
  end;
  AValue := FBool;
  Result := True;
end;

function TSqlValue.ReadBoolean(out AValues: TBooleanArray): Boolean;
var
  I: Int;
begin
  if (not FExists) or FIsNull then
  begin
    SetLength(AValues, 0);
    Result := False;
    Exit;
  end;
  if (FSqlKind <> skArray) or (FElementKind <> skBoolean) or
    (FPayload <> nil) then
  begin
    FailConv('TSqlValue.ReadBoolean array', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as a Boolean array');
    Exit;
  end;
  SetLength(AValues, Length(FBoolArray));
  for I := 0 to High(FBoolArray) do
    AValues[I] := FBoolArray[I];
  Result := True;
end;

function TSqlValue.ReadInt64(out AValue: Int64): Boolean;
begin
  if (not FExists) or FIsNull then
  begin
    AValue := 0;
    Result := False;
    Exit;
  end;
  if FSqlKind <> skInt64 then
  begin
    FailConv('TSqlValue.ReadInt64', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as Int64');
    Exit;
  end;
  AValue := FInt;
  Result := True;
end;

function TSqlValue.ReadInt64(out AValues: TInt64Array): Boolean;
var
  I: Int;
begin
  if (not FExists) or FIsNull then
  begin
    SetLength(AValues, 0);
    Result := False;
    Exit;
  end;
  if (FSqlKind <> skArray) or (FElementKind <> skInt64) or
    (FPayload <> nil) then
  begin
    FailConv('TSqlValue.ReadInt64 array', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as an Int64 array');
    Exit;
  end;
  SetLength(AValues, Length(FIntArray));
  for I := 0 to High(FIntArray) do
    AValues[I] := FIntArray[I];
  Result := True;
end;

function TSqlValue.ReadUInt64(out AValue: UInt64): Boolean;
begin
  if (not FExists) or FIsNull then
  begin
    AValue := 0;
    Result := False;
    Exit;
  end;
  if FSqlKind <> skUInt64 then
  begin
    FailConv('TSqlValue.ReadUInt64', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as UInt64');
    Exit;
  end;
  AValue := FUInt;
  Result := True;
end;

function TSqlValue.ReadUInt64(out AValues: TUInt64Array): Boolean;
var
  I: Int;
begin
  if (not FExists) or FIsNull then
  begin
    SetLength(AValues, 0);
    Result := False;
    Exit;
  end;
  if (FSqlKind <> skArray) or (FElementKind <> skUInt64) or
    (FPayload <> nil) then
  begin
    FailConv('TSqlValue.ReadUInt64 array', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as a UInt64 array');
    Exit;
  end;
  SetLength(AValues, Length(FUIntArray));
  for I := 0 to High(FUIntArray) do
    AValues[I] := FUIntArray[I];
  Result := True;
end;

function TSqlValue.ReadFloat64(out AValue: Float64): Boolean;
begin
  if (not FExists) or FIsNull then
  begin
    AValue := 0.0;
    Result := False;
    Exit;
  end;
  if FSqlKind <> skFloat64 then
  begin
    FailConv('TSqlValue.ReadFloat64', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as Float64');
    Exit;
  end;
  AValue := FFloat;
  Result := True;
end;

function TSqlValue.ReadFloat64(out AValues: TFloat64Array): Boolean;
var
  I: Int;
begin
  if (not FExists) or FIsNull then
  begin
    SetLength(AValues, 0);
    Result := False;
    Exit;
  end;
  if (FSqlKind <> skArray) or (FElementKind <> skFloat64) or
    (FPayload <> nil) then
  begin
    FailConv('TSqlValue.ReadFloat64 array', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as a Float64 array');
    Exit;
  end;
  SetLength(AValues, Length(FFloatArray));
  for I := 0 to High(FFloatArray) do
    AValues[I] := FFloatArray[I];
  Result := True;
end;

function TSqlValue.ReadDecimal(out ADecimal: TDecimal): Boolean;
begin
  if (not FExists) or FIsNull then
  begin
    ADecimal := DecFromInt(0);
    Result := False;
    Exit;
  end;
  if FSqlKind <> skDecimal then
  begin
    FailConv('TSqlValue.ReadDecimal', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as Decimal');
    Exit;
  end;
  ADecimal := FDecimal;
  Result := True;
end;

function TSqlValue.ReadDecimal(out AValues: TDecimalArray): Boolean;
var
  I: Int;
begin
  if (not FExists) or FIsNull then
  begin
    SetLength(AValues, 0);
    Result := False;
    Exit;
  end;
  if (FSqlKind <> skArray) or (FElementKind <> skDecimal) or
    (FPayload <> nil) then
  begin
    FailConv('TSqlValue.ReadDecimal array', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as a Decimal array');
    Exit;
  end;
  SetLength(AValues, Length(FDecArray));
  for I := 0 to High(FDecArray) do
    AValues[I] := FDecArray[I];
  Result := True;
end;

function TSqlValue.ReadUuid(out AValue: TUuid): Boolean;
begin
  if (not FExists) or FIsNull then
  begin
    AValue := TUuid.Empty();
    Result := False;
    Exit;
  end;
  if FSqlKind <> skUuid then
  begin
    FailConv('TSqlValue.ReadUuid', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as UUID');
    Exit;
  end;
  AValue := FUuid;
  Result := True;
end;

function TSqlValue.ReadUuid(out AValues: TUuidArray): Boolean;
var
  I: Int;
begin
  if (not FExists) or FIsNull then
  begin
    SetLength(AValues, 0);
    Result := False;
    Exit;
  end;
  if (FSqlKind <> skArray) or (FElementKind <> skUuid) or
    (FPayload <> nil) then
  begin
    FailConv('TSqlValue.ReadUuid array', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as a UUID array');
    Exit;
  end;
  SetLength(AValues, Length(FUuidArray));
  for I := 0 to High(FUuidArray) do
    AValues[I] := FUuidArray[I];
  Result := True;
end;

function TSqlValue.ReadDate(out AValue: TDate): Boolean;
begin
  if (not FExists) or FIsNull then
  begin
    AValue.Year := 0;
    AValue.Month := 0;
    AValue.Day := 0;
    Result := False;
    Exit;
  end;
  if FSqlKind <> skDate then
  begin
    FailConv('TSqlValue.ReadDate', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as Date');
    Exit;
  end;
  AValue := FDate;
  Result := True;
end;

function TSqlValue.ReadDate(out AValues: TDateArray): Boolean;
var
  I: Int;
begin
  if (not FExists) or FIsNull then
  begin
    SetLength(AValues, 0);
    Result := False;
    Exit;
  end;
  if (FSqlKind <> skArray) or (FElementKind <> skDate) or
    (FPayload <> nil) then
  begin
    FailConv('TSqlValue.ReadDate array', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as a Date array');
    Exit;
  end;
  SetLength(AValues, Length(FDateArray));
  for I := 0 to High(FDateArray) do
    AValues[I] := FDateArray[I];
  Result := True;
end;

function TSqlValue.ReadTime(out AValue: TTime): Boolean;
begin
  if (not FExists) or FIsNull then
  begin
    AValue.Hour := 0;
    AValue.Minute := 0;
    AValue.Second := 0;
    AValue.Nanosecond := 0;
    Result := False;
    Exit;
  end;
  if FSqlKind <> skTime then
  begin
    FailConv('TSqlValue.ReadTime', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as Time');
    Exit;
  end;
  AValue := FTime;
  Result := True;
end;

function TSqlValue.ReadTime(out AValues: TTimeArray): Boolean;
var
  I: Int;
begin
  if (not FExists) or FIsNull then
  begin
    SetLength(AValues, 0);
    Result := False;
    Exit;
  end;
  if (FSqlKind <> skArray) or (FElementKind <> skTime) or
    (FPayload <> nil) then
  begin
    FailConv('TSqlValue.ReadTime array', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as a Time array');
    Exit;
  end;
  SetLength(AValues, Length(FTimeArray));
  for I := 0 to High(FTimeArray) do
    AValues[I] := FTimeArray[I];
  Result := True;
end;

function TSqlValue.ReadDateTime(out AValue: TDateTime): Boolean;
begin
  if (not FExists) or FIsNull then
  begin
    AValue.Date.Year := 0;
    AValue.Date.Month := 0;
    AValue.Date.Day := 0;
    AValue.Time.Hour := 0;
    AValue.Time.Minute := 0;
    AValue.Time.Second := 0;
    AValue.Time.Nanosecond := 0;
    Result := False;
    Exit;
  end;
  if FSqlKind <> skDateTime then
  begin
    FailConv('TSqlValue.ReadDateTime', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as DateTime');
    Exit;
  end;
  AValue := FDateTime;
  Result := True;
end;

function TSqlValue.ReadDateTime(out AValues: TDateTimeArray): Boolean;
var
  I: Int;
begin
  if (not FExists) or FIsNull then
  begin
    SetLength(AValues, 0);
    Result := False;
    Exit;
  end;
  if (FSqlKind <> skArray) or (FElementKind <> skDateTime) or
    (FPayload <> nil) then
  begin
    FailConv('TSqlValue.ReadDateTime array', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as a DateTime array');
    Exit;
  end;
  SetLength(AValues, Length(FDateTimeArray));
  for I := 0 to High(FDateTimeArray) do
    AValues[I] := FDateTimeArray[I];
  Result := True;
end;

function TSqlValue.ReadInstant(out AValue: TInstant): Boolean;
begin
  if (not FExists) or FIsNull then
  begin
    AValue.Nanoseconds := 0;
    Result := False;
    Exit;
  end;
  if FSqlKind <> skInstant then
  begin
    FailConv('TSqlValue.ReadInstant', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as Instant');
    Exit;
  end;
  AValue := FInstant;
  Result := True;
end;

function TSqlValue.ReadInstant(out AValues: TInstantArray): Boolean;
var
  I: Int;
begin
  if (not FExists) or FIsNull then
  begin
    SetLength(AValues, 0);
    Result := False;
    Exit;
  end;
  if (FSqlKind <> skArray) or (FElementKind <> skInstant) or
    (FPayload <> nil) then
  begin
    FailConv('TSqlValue.ReadInstant array', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as an Instant array');
    Exit;
  end;
  SetLength(AValues, Length(FInstantArray));
  for I := 0 to High(FInstantArray) do
    AValues[I] := FInstantArray[I];
  Result := True;
end;

function TSqlValue.ReadDuration(out AValue: TDuration): Boolean;
begin
  if (not FExists) or FIsNull then
  begin
    AValue.Nanoseconds := 0;
    Result := False;
    Exit;
  end;
  if FSqlKind <> skDuration then
  begin
    FailConv('TSqlValue.ReadDuration', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as Duration');
    Exit;
  end;
  AValue := FDuration;
  Result := True;
end;

function TSqlValue.ReadDuration(out AValues: TDurationArray): Boolean;
var
  I: Int;
begin
  if (not FExists) or FIsNull then
  begin
    SetLength(AValues, 0);
    Result := False;
    Exit;
  end;
  if (FSqlKind <> skArray) or (FElementKind <> skDuration) or
    (FPayload <> nil) then
  begin
    FailConv('TSqlValue.ReadDuration array', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as a Duration array');
    Exit;
  end;
  SetLength(AValues, Length(FDurArray));
  for I := 0 to High(FDurArray) do
    AValues[I] := FDurArray[I];
  Result := True;
end;

function TSqlValue.ReadOriginalOffset(out AValue: TTimeZoneOffset): Boolean;
begin
  if (not FExists) or FIsNull then
  begin
    AValue.TotalSeconds := 0;
    Result := False;
    Exit;
  end;
  if FSqlKind <> skInstant then
  begin
    FailConv('TSqlValue.ReadOriginalOffset', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as an instant offset');
    Exit;
  end;
  if not FHasOffset then
  begin
    AValue.TotalSeconds := 0;
    Result := False;
    Exit;
  end;
  AValue := FOffset;
  Result := True;
end;

function StoredText(const AValue: TSqlValue): string;
begin
  if AValue.FPayload is TSqlPayloadStorage then
    Result := (AValue.FPayload as TSqlPayloadStorage).ToText()
  else
    Result := AValue.FText;
end;

function TSqlValue.ReadStream(out AValue: IInputStream): Boolean;
var
  Storage: TSqlPayloadStorage;
begin
  if (not FExists) or FIsNull then
  begin
    AValue := nil;
    Result := False;
    Exit;
  end;
  if FSqlKind <> skBinary then
  begin
    FailConv('TSqlValue.ReadStream', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as a binary stream');
    Exit;
  end;
  if FPayload is TSqlPayloadStorage then
    AValue := (FPayload as TSqlPayloadStorage).OpenStream()
  else
  begin
    Storage := TSqlPayloadStorage.CreateMemory(FBytes, Length(FBytes));
    AValue := Storage.OpenStream();
  end;
  Result := True;
end;

function TSqlValue.ReadTextStream(out AValue: TStreamReader): Boolean;
begin
  if (not FExists) or FIsNull then
  begin
    AValue := nil;
    Result := False;
    Exit;
  end;
  if FSqlKind <> skText then
  begin
    FailConv('TSqlValue.ReadTextStream', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as a text stream');
    Exit;
  end;
  if FPayload is TSqlPayloadStorage then
    AValue := (FPayload as TSqlPayloadStorage).OpenTextReader()
  else
    AValue := TStreamReader.Create(TMemoryInputStream.Create(FText));
  Result := True;
end;

function TSqlValue.ReadJSONObject(out AValue: TJSONObject): Boolean;
var
  Data: TJSONData;
begin
  if (not FExists) or FIsNull then
  begin
    AValue := nil;
    Result := False;
    Exit;
  end;
  if (FSqlKind <> skJson) and (FSqlKind <> skText) then
  begin
    FailConv('TSqlValue.ReadJSONObject', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as a JSON object');
    Exit;
  end;
  try
    Data := GetJSON(StoredText(Self));
  except
    on E: Exception do
    begin
      FailConv('TSqlValue.ReadJSONObject', 'Malformed JSON: ' + E.Message);
      Exit;
    end;
  end;
  if not (Data is TJSONObject) then
  begin
    Data.Free();
    FailConv('TSqlValue.ReadJSONObject',
      'JSON value is not an object; arrays, scalars and null need ' +
      'their own shape');
    Exit;
  end;
  AValue := Data as TJSONObject;
  Result := True;
end;

function TSqlValue.ReadXMLDocument(out AValue: TXMLDocument): Boolean;
var
  Doc: TXMLDocument;
begin
  if (not FExists) or FIsNull then
  begin
    AValue := nil;
    Result := False;
    Exit;
  end;
  if (FSqlKind <> skXml) and (FSqlKind <> skText) then
  begin
    FailConv('TSqlValue.ReadXMLDocument', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as an XML document');
    Exit;
  end;
  try
    Doc := GetXML(StoredText(Self));
  except
    on E: Exception do
    begin
      FailConv('TSqlValue.ReadXMLDocument', 'Malformed XML: ' + E.Message);
      Exit;
    end;
  end;
  if (Doc = nil) or (Doc.Root = nil) then
  begin
    if Doc <> nil then
      Doc.Free();
    FailConv('TSqlValue.ReadXMLDocument',
      'XML document has no root element');
    Exit;
  end;
  AValue := Doc;
  Result := True;
end;

function TSqlValue.AsInt64: Int64;
begin
  if not FExists then
  begin
    FailConv('TSqlValue.AsInt64',
      'Cannot read a Missing value as Int64');
    Exit;
  end;
  if FIsNull then
  begin
    FailConv('TSqlValue.AsInt64', 'Cannot read SQL NULL as Int64');
    Exit;
  end;
  if FSqlKind <> skInt64 then
  begin
    FailConv('TSqlValue.AsInt64', 'Cannot read ' +
      KindLabel(FSqlKind) + ' as Int64');
    Exit;
  end;
  Result := FInt;
end;

end.
