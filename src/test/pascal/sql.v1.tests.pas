{
  blaise-sql V1 tests: Sql.Types value bodies.

  Covers scalar constructors and round trips (including UInt64 bounds
  and integer overflow-shaped mismatches), Boolean/Float64/UTF-8 text,
  binary ownership, UUID, exact decimals with scale, the five temporal
  constructors with bind-time calendar/clock validation, typed readers
  with the Missing/NULL lookup table, strict kind checks, arrays with
  element kinds (empty, null, copies, mismatches), SqlNullArray, the
  SqlColumn/SqlCell metadata factories and the strict AsInt64 accessor.
}

unit Sql.V1.Tests;

interface

uses
  blaise.testing, DateUtils, Json.Types, Numerics.Decimal, Sql.Types,
  Streams, SysUtils, Uuid, Xml.Types;

type
  TV1ValueTests = class(TTestCase)
  published
    procedure TestMissingDefaults;
    procedure TestMissingReadsClearOutputs;
    procedure TestTypedNull;
    procedure TestNullArray;
    procedure TestIntBounds;
    procedure TestCrossKindReadsRaise;
    procedure TestBoolFloatRoundTrip;
    procedure TestTextBinaryRoundTrip;
    procedure TestBinaryOwnsStorage;
    procedure TestUuidRoundTrip;
    procedure TestDecimalRoundTrip;
    procedure TestTemporalRoundTrips;
    procedure TestTemporalBindValidation;
    procedure TestOriginalOffset;
    procedure TestAsInt64Strict;
    procedure TestArrayRoundTrips;
    procedure TestEmptyAndNullArrays;
    procedure TestArrayCopiesIndependent;
    procedure TestArrayMismatchesRaise;
    procedure TestMetadataFactories;
    procedure TestOpaquePayloadRetained;
  end;

implementation

{ TV1ValueTests }

procedure TV1ValueTests.TestMissingDefaults;
var
  M: TSqlValue;
begin
  M := SqlMissing();
  AssertFalse('missing does not exist', M.Exists);
  AssertFalse('missing is not null', M.IsNull);
  AssertEquals('missing name is empty', '', M.Name);
  AssertEquals('missing ordinal is -1', -1, M.Ordinal);
  AssertTrue('missing kind is unknown', M.SqlKind = skUnknown);
end;

procedure TV1ValueTests.TestMissingReadsClearOutputs;
var
  M: TSqlValue;
  S: string;
  B: Boolean;
  I: Int64;
  U: UInt64;
  F: Float64;
  D: TDecimal;
  Uu: TUuid;
  Dt: TDate;
  Tm: TTime;
  Dtm: TDateTime;
  Ins: TInstant;
  Dur: TDuration;
  Off: TTimeZoneOffset;
  Ss: TStringArray;
  Stream: IInputStream;
  Reader: TStreamReader;
  Obj: TJSONObject;
  Doc: TXMLDocument;
begin
  M := SqlMissing();
  AssertFalse('missing string clears', M.ReadString(S));
  AssertEquals('missing string is empty', '', S);
  AssertFalse('missing bool clears', M.ReadBoolean(B));
  AssertFalse('missing bool is false', B);
  AssertFalse('missing int clears', M.ReadInt64(I));
  AssertEquals('missing int is zero', Int64(0), I);
  AssertFalse('missing uint clears', M.ReadUInt64(U));
  AssertTrue('missing uint is zero', U = UInt64(0));
  AssertFalse('missing float clears', M.ReadFloat64(F));
  AssertTrue('missing float is zero', F = 0.0);
  AssertFalse('missing decimal clears', M.ReadDecimal(D));
  AssertTrue('missing decimal is zero', D.IsZero());
  AssertFalse('missing uuid clears', M.ReadUuid(Uu));
  AssertTrue('missing uuid is empty', Uu.IsEmpty());
  AssertFalse('missing date clears', M.ReadDate(Dt));
  AssertEquals('missing date year is zero', 0, Dt.Year);
  AssertFalse('missing time clears', M.ReadTime(Tm));
  AssertEquals('missing time hour is zero', 0, Tm.Hour);
  AssertFalse('missing datetime clears', M.ReadDateTime(Dtm));
  AssertEquals('missing datetime year is zero', 0, Dtm.Date.Year);
  AssertFalse('missing instant clears', M.ReadInstant(Ins));
  AssertEquals('missing instant is zero', Int64(0), Ins.Nanoseconds);
  AssertFalse('missing duration clears', M.ReadDuration(Dur));
  AssertEquals('missing duration is zero', Int64(0), Dur.Nanoseconds);
  AssertFalse('missing offset clears', M.ReadOriginalOffset(Off));
  AssertEquals('missing offset is zero', 0, Off.TotalSeconds);
  AssertFalse('missing string array clears', M.ReadString(Ss));
  AssertEquals('missing string array is empty', 0, Length(Ss));
  AssertFalse('missing stream clears', M.ReadStream(Stream));
  AssertTrue('missing stream is nil', Stream = nil);
  AssertFalse('missing text stream clears', M.ReadTextStream(Reader));
  AssertTrue('missing reader is nil', Reader = nil);
  AssertFalse('missing json clears', M.ReadJSONObject(Obj));
  AssertTrue('missing json is nil', Obj = nil);
  AssertFalse('missing xml clears', M.ReadXMLDocument(Doc));
  AssertTrue('missing xml is nil', Doc = nil);
end;

procedure TV1ValueTests.TestTypedNull;
var
  N: TSqlValue;
  I: Int64;
  S: string;
  D: TDecimal;
  Raised: Boolean;
begin
  N := SqlNull(skInt64);
  AssertTrue('null exists', N.Exists);
  AssertTrue('null is null', N.IsNull);
  AssertTrue('null keeps hint', N.SqlKind = skInt64);
  AssertFalse('null int reads false', N.ReadInt64(I));
  AssertEquals('null int writes zero', Int64(0), I);
  AssertFalse('null string reads false', N.ReadString(S));
  AssertFalse('null decimal reads false', N.ReadDecimal(D));
  AssertTrue('null decimal writes zero', D.IsZero());
  Raised := False;
  try
    N.AsInt64();
  except
    on E: ESqlConversionError do
      Raised := True;
  end;
  AssertTrue('null AsInt64 raises', Raised);
end;

procedure TV1ValueTests.TestNullArray;
var
  N: TSqlValue;
  Ss: TStringArray;
  I: Int64;
begin
  N := SqlNullArray(skText);
  AssertTrue('null array exists', N.Exists);
  AssertTrue('null array is null', N.IsNull);
  AssertTrue('null array kind', N.SqlKind = skArray);
  AssertTrue('null array element kind', N.ElementKind = skText);
  AssertFalse('null array reads false', N.ReadString(Ss));
  AssertEquals('null array is empty', 0, Length(Ss));
  AssertFalse('null array scalar reads false', N.ReadInt64(I));
  AssertEquals('null array scalar writes zero', Int64(0), I);
end;

procedure TV1ValueTests.TestIntBounds;
var
  V: TSqlValue;
  I: Int64;
  U: UInt64;
  MaxI: Int64;
  MinI: Int64;
  MaxU: UInt64;
  Raised: Boolean;
begin
  MaxI := 9223372036854775807;
  MinI := -9223372036854775807 - 1;
  MaxU := UInt64($FFFFFFFFFFFFFFFF);
  V := SqlInt64(MaxI);
  AssertTrue('max int64 round trips', V.ReadInt64(I));
  AssertEquals('max int64 exact', MaxI, I);
  V := SqlInt64(MinI);
  AssertTrue('min int64 round trips', V.ReadInt64(I));
  AssertEquals('min int64 exact', MinI, I);
  V := SqlUInt64(MaxU);
  AssertTrue('max uint64 round trips', V.ReadUInt64(U));
  AssertTrue('max uint64 exact', U = MaxU);
  Raised := False;
  try
    V.ReadInt64(I);
  except
    on E: ESqlConversionError do
      Raised := True;
  end;
  AssertTrue('uint64 max overflows int64 read', Raised);
  V := SqlInt64(-1);
  Raised := False;
  try
    V.ReadUInt64(U);
  except
    on E: ESqlConversionError do
      Raised := True;
  end;
  AssertTrue('negative int64 is not a uint64', Raised);
end;

procedure TV1ValueTests.TestCrossKindReadsRaise;
var
  V: TSqlValue;
  I: Int64;
  S: string;
  B: Boolean;
  RaisedCount: Int;
begin
  RaisedCount := 0;
  V := SqlBool(True);
  try
    V.ReadInt64(I);
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  try
    V.ReadString(S);
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  V := SqlText('42');
  try
    V.ReadBoolean(B);
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  V := SqlInt64(7);
  try
    V.ReadString(S);
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  AssertEquals('four incompatible reads raise', 4, RaisedCount);
end;

procedure TV1ValueTests.TestBoolFloatRoundTrip;
var
  V: TSqlValue;
  B: Boolean;
  F: Float64;
begin
  V := SqlBool(True);
  AssertTrue('true round trips', V.ReadBoolean(B));
  AssertTrue('true is true', B);
  V := SqlBool(False);
  AssertTrue('false round trips', V.ReadBoolean(B));
  AssertFalse('false is false', B);
  V := SqlFloat64(0.5);
  AssertTrue('half round trips', V.ReadFloat64(F));
  AssertEquals('half exact', 0.5, F, 0.0);
end;

procedure TV1ValueTests.TestTextBinaryRoundTrip;
var
  V: TSqlValue;
  S: string;
  Stream: IInputStream;
  Buf: array[0..15] of Byte;
  Empty: array of Byte;
  N: Int;
begin
  V := SqlText('');
  AssertTrue('empty string is present', V.ReadString(S));
  AssertEquals('empty string reads empty', '', S);
  AssertTrue('empty string is not a null', not V.IsNull);
  V := SqlText('hello');
  AssertTrue('text round trips', V.ReadString(S));
  AssertEquals('text exact', 'hello', S);
  SetLength(Empty, 0);
  V := SqlBytes(Empty);
  AssertTrue('empty binary is present', V.ReadStream(Stream));
  N := Stream.Read(@Buf[0], 16);
  AssertEquals('empty binary reads EOF', 0, N);
  Stream.Close();
end;

procedure TV1ValueTests.TestBinaryOwnsStorage;
var
  Src: array of Byte;
  V: TSqlValue;
  Stream: IInputStream;
  Buf: array[0..3] of Byte;
  N: Int;
begin
  SetLength(Src, 2);
  Src[0] := 1;
  Src[1] := 2;
  V := SqlBytes(Src);
  Src[0] := 9;
  AssertTrue('binary reads', V.ReadStream(Stream));
  N := Stream.Read(@Buf[0], 4);
  AssertEquals('binary length kept', 2, N);
  AssertEquals('binary first byte kept', Int(1), Int(Buf[0]));
  AssertEquals('binary second byte kept', Int(2), Int(Buf[1]));
  Stream.Close();
end;

procedure TV1ValueTests.TestUuidRoundTrip;
var
  V: TSqlValue;
  U, Back: TUuid;
begin
  U := TUuid.Parse('3f2504e0-4f89-41d3-9a0c-0305e82c3301');
  V := SqlUuid(U);
  AssertTrue('uuid round trips', V.ReadUuid(Back));
  AssertTrue('uuid exact', Back.Equals(U));
  AssertEquals('uuid text', '3f2504e0-4f89-41d3-9a0c-0305e82c3301',
    Back.ToString());
end;

procedure TV1ValueTests.TestDecimalRoundTrip;
var
  V: TSqlValue;
  D, Back: TDecimal;
begin
  D := DecFromStr('1.2300');
  V := SqlDecimal(D);
  AssertTrue('decimal round trips', V.ReadDecimal(Back));
  AssertTrue('decimal value exact', Back.Equals(D));
  AssertEquals('decimal scale kept', 4, Back.Scale());
  AssertEquals('decimal text', '1.2300', Back.ToString());
  V := SqlDecimal(DecFromInt(0));
  AssertTrue('zero decimal reads true', V.ReadDecimal(Back));
  AssertTrue('zero decimal is zero', Back.IsZero());
end;

procedure TV1ValueTests.TestTemporalRoundTrips;
var
  V: TSqlValue;
  D, BackD: TDate;
  T, BackT: TTime;
  Dt, BackDt: TDateTime;
  Ins, BackIns: TInstant;
  Dur, BackDur: TDuration;
begin
  D := MakeDate(2026, 12, 9);
  V := SqlDate(D);
  AssertTrue('date round trips', V.ReadDate(BackD));
  AssertEquals('date year', 2026, BackD.Year);
  AssertEquals('date month', 12, BackD.Month);
  AssertEquals('date day', 9, BackD.Day);
  T := MakeTimeNano(0, 0, 0, 0);
  V := SqlTime(T);
  AssertTrue('midnight round trips', V.ReadTime(BackT));
  AssertEquals('midnight hour', 0, BackT.Hour);
  AssertEquals('midnight nano', 0, BackT.Nanosecond);
  Dt := MakeDateTime(MakeDate(2026, 1, 1), MakeTimeNano(23, 59, 59, 1));
  V := SqlDateTime(Dt);
  AssertTrue('datetime round trips', V.ReadDateTime(BackDt));
  AssertEquals('datetime nano', 1, BackDt.Time.Nanosecond);
  Ins := MakeInstantUnix(0);
  V := SqlInstant(Ins);
  AssertTrue('epoch round trips', V.ReadInstant(BackIns));
  AssertEquals('epoch nanos', Int64(0), BackIns.Nanoseconds);
  Dur := MakeDurationNanos(0);
  V := SqlDuration(Dur);
  AssertTrue('zero duration round trips', V.ReadDuration(BackDur));
  AssertEquals('zero duration nanos', Int64(0), BackDur.Nanoseconds);
  Dur := MakeDurationNanos(-9000000000);
  V := SqlDuration(Dur);
  AssertTrue('negative duration round trips', V.ReadDuration(BackDur));
  AssertEquals('negative duration kept', Int64(-9000000000),
    BackDur.Nanoseconds);
end;

procedure TV1ValueTests.TestTemporalBindValidation;
var
  RaisedCount: Int;
  Bad: TDate;
  BadT: TTime;
begin
  RaisedCount := 0;
  try
    SqlDate(MakeDate(2026, 13, 1));
  except
    on E: ESqlBindingError do
      RaisedCount := RaisedCount + 1;
  end;
  Bad.Year := 2023;
  Bad.Month := 2;
  Bad.Day := 29;
  try
    SqlDate(Bad);
  except
    on E: ESqlBindingError do
      RaisedCount := RaisedCount + 1;
  end;
  AssertTrue('leap day ok', SqlDate(MakeDate(2024, 2, 29)).Exists);
  BadT.Hour := 24;
  BadT.Minute := 0;
  BadT.Second := 0;
  BadT.Nanosecond := 0;
  try
    SqlTime(BadT);
  except
    on E: ESqlBindingError do
      RaisedCount := RaisedCount + 1;
  end;
  BadT.Hour := 12;
  BadT.Nanosecond := 1000000000;
  try
    SqlTime(BadT);
  except
    on E: ESqlBindingError do
      RaisedCount := RaisedCount + 1;
  end;
  AssertEquals('four temporal binds rejected', 4, RaisedCount);
end;

procedure TV1ValueTests.TestOriginalOffset;
var
  V: TSqlValue;
  Ins: TInstant;
  Off, Back: TTimeZoneOffset;
begin
  Ins := MakeInstantUnix(1000);
  V := SqlInstant(Ins);
  AssertFalse('no offset recorded', V.ReadOriginalOffset(Off));
  AssertEquals('absent offset writes zero', 0, Off.TotalSeconds);
  Off := MakeOffset(5, 30);
  V := SqlInstant(Ins, Off);
  AssertTrue('offset recorded', V.ReadOriginalOffset(Back));
  AssertEquals('offset kept', 19800, Back.TotalSeconds);
  AssertTrue('instant intact', V.ReadInstant(Ins));
  AssertEquals('instant not shifted', Int64(1000000000000), Ins.Nanoseconds);
  Off := MakeOffset(0, 0);
  V := SqlInstant(Ins, Off);
  AssertTrue('zero offset is known', V.ReadOriginalOffset(Back));
  AssertEquals('zero offset kept', 0, Back.TotalSeconds);
end;

procedure TV1ValueTests.TestAsInt64Strict;
var
  V: TSqlValue;
  RaisedCount: Int;
begin
  V := SqlInt64(42);
  AssertEquals('int64 strict reads', Int64(42), V.AsInt64());
  RaisedCount := 0;
  V := SqlMissing();
  try
    V.AsInt64();
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  V := SqlNull(skInt64);
  try
    V.AsInt64();
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  V := SqlText('42');
  try
    V.AsInt64();
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  AssertEquals('missing null and text raise', 3, RaisedCount);
end;

procedure TV1ValueTests.TestArrayRoundTrips;
var
  V: TSqlValue;
  Ss, BackSs: TStringArray;
  Bs, BackBs: TBooleanArray;
  Gs, BackGs: TInt64Array;
  Us, BackUs: TUInt64Array;
  Dd, BackDd: TDecimalArray;
  Uu, BackUu: TUuidArray;
begin
  SetLength(Ss, 3);
  Ss[0] := 'a';
  Ss[1] := 'b';
  Ss[2] := 'c';
  V := SqlArray(Ss);
  AssertTrue('array kind', V.SqlKind = skArray);
  AssertTrue('element kind', V.ElementKind = skText);
  AssertTrue('string array round trips', V.ReadString(BackSs));
  AssertEquals('string array length', 3, Length(BackSs));
  AssertEquals('string array order', 'b', BackSs[1]);
  SetLength(Bs, 2);
  Bs[0] := True;
  Bs[1] := False;
  V := SqlArray(Bs);
  AssertTrue('bool array round trips', V.ReadBoolean(BackBs));
  AssertEquals('bool array length', 2, Length(BackBs));
  AssertTrue('bool array first', BackBs[0]);
  SetLength(Gs, 2);
  Gs[0] := -5;
  Gs[1] := 6;
  V := SqlArray(Gs);
  AssertTrue('int array round trips', V.ReadInt64(BackGs));
  AssertEquals('int array second', Int64(6), BackGs[1]);
  SetLength(Us, 1);
  Us[0] := UInt64($FFFFFFFFFFFFFFFF);
  V := SqlArray(Us);
  AssertTrue('uint array round trips', V.ReadUInt64(BackUs));
  AssertTrue('uint array max', BackUs[0] = UInt64($FFFFFFFFFFFFFFFF));
  SetLength(Dd, 1);
  Dd[0] := DecFromStr('2.50');
  V := SqlArray(Dd);
  AssertTrue('decimal array round trips', V.ReadDecimal(BackDd));
  AssertEquals('decimal array scale', 2, BackDd[0].Scale());
  SetLength(Uu, 1);
  Uu[0] := TUuid.Parse('3f2504e0-4f89-41d3-9a0c-0305e82c3301');
  V := SqlArray(Uu);
  AssertTrue('uuid array round trips', V.ReadUuid(BackUu));
  AssertTrue('uuid array exact', BackUu[0].Equals(Uu[0]));
end;

procedure TV1ValueTests.TestEmptyAndNullArrays;
var
  V: TSqlValue;
  Empty: TStringArray;
  Back: TStringArray;
  I: Int64;
begin
  SetLength(Empty, 0);
  V := SqlArray(Empty);
  AssertTrue('empty array exists', V.Exists);
  AssertFalse('empty array is not null', V.IsNull);
  AssertTrue('empty array reads true', V.ReadString(Back));
  AssertEquals('empty array length zero', 0, Length(Back));
  V := SqlNullArray(skInt64);
  AssertFalse('typed null array scalar reads false', V.ReadInt64(I));
  AssertEquals('typed null array scalar writes zero', Int64(0), I);
end;

procedure TV1ValueTests.TestArrayCopiesIndependent;
var
  Src, Back: TInt64Array;
  V: TSqlValue;
begin
  SetLength(Src, 2);
  Src[0] := 1;
  Src[1] := 2;
  V := SqlArray(Src);
  Src[0] := 99;
  AssertTrue('array reads', V.ReadInt64(Back));
  AssertEquals('bind copied the array', Int64(1), Back[0]);
  Back[0] := 100;
  AssertTrue('array re-reads', V.ReadInt64(Back));
  AssertEquals('reads are fresh copies', Int64(1), Back[0]);
end;

procedure TV1ValueTests.TestArrayMismatchesRaise;
var
  V: TSqlValue;
  Gs: TInt64Array;
  Ss: TStringArray;
  I: Int64;
  RaisedCount: Int;
begin
  RaisedCount := 0;
  SetLength(Gs, 1);
  Gs[0] := 1;
  V := SqlArray(Gs);
  try
    V.ReadInt64(I);
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  try
    V.ReadString(Ss);
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  V := SqlInt64(3);
  try
    V.ReadInt64(Gs);
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  AssertEquals('scalar/array mismatches raise', 3, RaisedCount);
end;

procedure TV1ValueTests.TestMetadataFactories;
var
  C: TSqlColumn;
  V, Cell: TSqlValue;
  M: TSqlValue;
begin
  C := SqlColumn('total', 3, skDecimal);
  AssertEquals('column name', 'total', C.Name);
  AssertEquals('column ordinal', 3, C.Ordinal);
  AssertTrue('column kind', C.SqlKind = skDecimal);
  V := SqlDecimal(DecFromStr('1.5'));
  AssertEquals('standalone has no name', '', V.Name);
  AssertEquals('standalone has no ordinal', -1, V.Ordinal);
  Cell := SqlCell(C, V);
  AssertTrue('cell exists', Cell.Exists);
  AssertEquals('cell name from column', 'total', Cell.Name);
  AssertEquals('cell ordinal from column', 3, Cell.Ordinal);
  AssertTrue('cell kind from column', Cell.SqlKind = skDecimal);
  M := SqlCell(C, SqlMissing());
  AssertFalse('missing stays missing', M.Exists);
  AssertEquals('missing name stays empty', '', M.Name);
end;

procedure TV1ValueTests.TestOpaquePayloadRetained;
var
  P: TObject;
  V: TSqlValue;
  Ss: TStringArray;
  Raised: Boolean;
begin
  P := TObject.Create();
  V := SqlOpaqueValue(skArray, P);
  AssertTrue('opaque exists', V.Exists);
  AssertFalse('opaque is not null', V.IsNull);
  AssertTrue('opaque kind kept', V.SqlKind = skArray);
  Raised := False;
  try
    V.ReadString(Ss);
  except
    on E: ESqlConversionError do
      Raised := True;
  end;
  AssertTrue('opaque array rejects typed reads', Raised);
  P.Free();
end;

initialization
  RegisterTest(TV1ValueTests);
end.
