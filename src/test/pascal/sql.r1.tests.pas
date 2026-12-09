{
  blaise-sql R1 tests: immutable rows and the base-class reader seam.

  Covers both virtual GetItem overloads, ColumnCount/Columns/Names from
  one immutable projection, fresh value enumerators, Has and every
  type-named reader through the cell API (named/ordinal vs cell reads,
  out defaults, conversion errors), duplicate labels, metadata
  immutability, zero-column rows, cell survival after row release,
  snapshot ownership, temporal reads with offsets, JSON/XML snapshot
  reads and binary payloads with PayloadSize/Spilled.
}

unit Sql.R1.Tests;

interface

uses
  blaise.testing, DateUtils, Json.Types, Numerics.Decimal, Sql.Client,
  Sql.Rows, Sql.Types, Streams, SysUtils, Uuid, Xml.Types;

type
  TR1RowTests = class(TTestCase)
  published
    procedure TestNamedOrdinalReadersMatchCells;
    procedure TestMissingLookup;
    procedure TestNullCells;
    procedure TestDuplicateLabelFirstWins;
    procedure TestMetadataAgreement;
    procedure TestMetadataImmutable;
    procedure TestZeroColumnRow;
    procedure TestInterleavedEnumerators;
    procedure TestCellSurvivesRowRelease;
    procedure TestOwnedSnapshots;
    procedure TestTemporalReads;
    procedure TestArrayReads;
    procedure TestJsonXmlSnapshotReads;
    procedure TestBinaryPayload;
    procedure TestConversionErrors;
  end;

implementation

function WideColumns: TSqlColumnArray;
begin
  SetLength(Result, 14);
  Result[0] := SqlColumn('id', 0, skInt64);
  Result[1] := SqlColumn('total', 1, skDecimal);
  Result[2] := SqlColumn('total', 2, skText);
  Result[3] := SqlColumn('flag', 3, skBoolean);
  Result[4] := SqlColumn('ratio', 4, skFloat64);
  Result[5] := SqlColumn('bign', 5, skUInt64);
  Result[6] := SqlColumn('uid', 6, skUuid);
  Result[7] := SqlColumn('day', 7, skDate);
  Result[8] := SqlColumn('tod', 8, skTime);
  Result[9] := SqlColumn('stamp', 9, skDateTime);
  Result[10] := SqlColumn('at', 10, skInstant);
  Result[11] := SqlColumn('span', 11, skDuration);
  Result[12] := SqlColumn('blob', 12, skBinary);
  Result[13] := SqlColumn('tags', 13, skArray);
end;

type
  TWideValueArray = array of TSqlValue;
  TByteArray = array of Byte;

function DrainBytes(S: IInputStream): TByteArray;
var
  Buf: array[0..1023] of Byte;
  N, Total, I: Int;
begin
  SetLength(Result, 0);
  Total := 0;
  repeat
    N := S.Read(@Buf[0], 1024);
    if N <= 0 then
      Break;
    SetLength(Result, Total + N);
    for I := 0 to N - 1 do
      Result[Total + I] := Buf[I];
    Total := Total + N;
  until False;
end;

function WideValues: TWideValueArray;
var
  Tags: array of string;
begin
  SetLength(Result, 14);
  SetLength(Tags, 2);
  Tags[0] := 'a';
  Tags[1] := 'b';
  Result[0] := SqlInt64(7);
  Result[1] := SqlDecimal(DecFromStr('19.99'));
  Result[2] := SqlText('nineteen');
  Result[3] := SqlBool(True);
  Result[4] := SqlFloat64(0.5);
  Result[5] := SqlUInt64(UInt64($FFFFFFFFFFFFFFFF));
  Result[6] := SqlUuid(
    TUuid.Parse('3f2504e0-4f89-41d3-9a0c-0305e82c3301'));
  Result[7] := SqlDate(MakeDate(2026, 12, 9));
  Result[8] := SqlTime(MakeTimeNano(13, 30, 0, 0));
  Result[9] := SqlDateTime(
    MakeDateTime(MakeDate(2026, 1, 1), MakeTimeNano(23, 59, 59, 1)));
  Result[10] := SqlInstant(MakeInstantUnix(1000000000000),
    MakeOffset(5, 30));
  Result[11] := SqlDuration(MakeDurationNanos(-9000000000));
  Result[12] := SqlBytes([1, 2, 3]);
  Result[13] := SqlArray(Tags);
end;

function WideRow: TSqlRow;
begin
  Result := NewSqlRow(WideColumns(), WideValues());
end;

procedure TR1RowTests.TestNamedOrdinalReadersMatchCells;
var
  Row: TSqlRow;
  I64: Int64;
  CellI64: Int64;
  D, CellD: TDecimal;
  S, CellS: string;
  B, CellB: Boolean;
  F, CellF: Float64;
  U, CellU: UInt64;
  Uu, CellUu: TUuid;
  Tags, CellTags: TStringArray;
  C: TSqlValue;
begin
  Row := WideRow();
  try
    AssertTrue('ordinal int64', Row.ReadInt64(0, I64));
    AssertTrue('cell int64', Row.GetItem(0).ReadInt64(CellI64));
    AssertTrue('named int64', Row.ReadInt64('id', CellI64));
    AssertEquals('int64 value', Int64(7), I64);
    AssertEquals('cell agrees', I64, CellI64);
    AssertTrue('ordinal decimal', Row.ReadDecimal(1, D));
    AssertTrue('cell decimal', Row.GetItem(1).ReadDecimal(CellD));
    AssertTrue('named decimal', Row.ReadDecimal('total', CellD));
    AssertEquals('decimal text', '19.99', D.ToString());
    AssertEquals('decimal cell agrees', D.ToString(), CellD.ToString());
    AssertTrue('named decimal hits first duplicate',
      Row.ReadDecimal('total', D));
    AssertEquals('first duplicate value', '19.99', D.ToString());
    AssertTrue('ordinal text at 2', Row.ReadString(2, S));
    AssertEquals('second total is text', 'nineteen', S);
    AssertTrue('cell text agrees',
      Row.GetItem(2).ReadString(CellS));
    AssertEquals('cell text', S, CellS);
    AssertTrue('bool reads', Row.ReadBoolean('flag', B));
    AssertTrue('cell bool agrees', Row.GetItem(3).ReadBoolean(CellB));
    AssertTrue('bool value', B and CellB);
    AssertTrue('float reads', Row.ReadFloat64(4, F));
    AssertTrue('cell float agrees', Row.GetItem('ratio').ReadFloat64(CellF));
    AssertEquals('float value', 0.5, F, 0.0);
    AssertEquals('float cell agrees', F, CellF, 0.0);
    AssertTrue('uint64 reads', Row.ReadUInt64('bign', U));
    AssertTrue('cell uint64 agrees', Row.GetItem(5).ReadUInt64(CellU));
    AssertTrue('uint64 max exact', U = UInt64($FFFFFFFFFFFFFFFF));
    AssertTrue('uint64 cell agrees', U = CellU);
    AssertTrue('uuid reads', Row.ReadUuid(6, Uu));
    AssertTrue('cell uuid agrees', Row.GetItem('uid').ReadUuid(CellUu));
    AssertTrue('uuid exact', Uu.Equals(CellUu));
    AssertTrue('array reads', Row.ReadString(13, Tags));
    AssertTrue('cell array agrees',
      Row.GetItem('tags').ReadString(CellTags));
    AssertEquals('array length', 2, Length(Tags));
    AssertEquals('array length agrees', Length(Tags), Length(CellTags));
    AssertEquals('array element', 'a', Tags[0]);
    AssertEquals('array element agrees', Tags[0], CellTags[0]);
    C := Row.GetItem('id');
    AssertEquals('cell name', 'id', C.Name);
    AssertEquals('cell ordinal', 0, C.Ordinal);
    AssertTrue('cell kind', C.SqlKind = skInt64);
  finally
    Row.Free();
  end;
end;

procedure TR1RowTests.TestMissingLookup;
var
  Row: TSqlRow;
  M: TSqlValue;
  S: string;
  I64: Int64;
  Ss: TStringArray;
begin
  Row := WideRow();
  try
    AssertFalse('negative index is missing', Row.Has(-1));
    AssertFalse('high index is missing', Row.Has(99));
    AssertFalse('unknown name is missing', Row.Has('nope'));
    M := Row.GetItem(-1);
    AssertFalse('missing does not exist', M.Exists);
    AssertFalse('missing is not null', M.IsNull);
    AssertTrue('missing kind unknown', M.SqlKind = skUnknown);
    AssertEquals('missing has no name', '', M.Name);
    AssertEquals('missing ordinal is -1', -1, M.Ordinal);
    M := Row.GetItem('nope');
    AssertFalse('unknown name does not exist', M.Exists);
    AssertFalse('unknown read is false', Row.ReadString(-1, S));
    AssertEquals('missing clears text', '', S);
    AssertFalse('missing clears int', Row.ReadInt64(99, I64));
    AssertEquals('missing int is zero', Int64(0), I64);
    AssertFalse('missing array is false', Row.ReadString('nope', Ss));
    AssertEquals('missing array is empty', 0, Length(Ss));
  finally
    Row.Free();
  end;
end;

procedure TR1RowTests.TestNullCells;
var
  Cols: TSqlColumnArray;
  Vals: TWideValueArray;
  Row: TSqlRow;
  N: TSqlValue;
  D: TDecimal;
  S: string;
begin
  Cols := WideColumns();
  Vals := WideValues();
  Vals[1] := SqlNull(skDecimal);
  Vals[2] := SqlNull(skText);
  Row := NewSqlRow(Cols, Vals);
  try
    AssertTrue('null exists', Row.Has(1));
    AssertTrue('null named exists', Row.Has('total'));
    N := Row.GetItem(1);
    AssertTrue('null cell exists', N.Exists);
    AssertTrue('null cell is null', N.IsNull);
    AssertEquals('null keeps name', 'total', N.Name);
    AssertEquals('null keeps ordinal', 1, N.Ordinal);
    AssertTrue('null keeps kind', N.SqlKind = skDecimal);
    AssertFalse('null decimal is false', Row.ReadDecimal(1, D));
    AssertEquals('null decimal writes zero', '0', D.ToString());
    AssertFalse('null named text is false', Row.ReadString('total', S));
    AssertEquals('null text writes empty', '', S);
  finally
    Row.Free();
  end;
end;

procedure TR1RowTests.TestDuplicateLabelFirstWins;
var
  Row: TSqlRow;
  C: TSqlValue;
begin
  Row := WideRow();
  try
    C := Row.GetItem('total');
    AssertEquals('first duplicate ordinal', 1, C.Ordinal);
    AssertTrue('first duplicate kind', C.SqlKind = skDecimal);
    AssertEquals('second total by ordinal', 2, Row.GetItem(2).Ordinal);
    AssertTrue('second total kind', Row.GetItem(2).SqlKind = skText);
  finally
    Row.Free();
  end;
end;

procedure TR1RowTests.TestMetadataAgreement;
var
  Row: TSqlRow;
  Cols: TSqlColumnArray;
  Names: TStringArray;
  I: Int;
  C: TSqlValue;
begin
  Row := WideRow();
  try
    Cols := Row.Columns;
    Names := Row.Names;
    AssertEquals('count matches columns', Row.ColumnCount, Length(Cols));
    AssertEquals('count matches names', Row.ColumnCount, Length(Names));
    AssertEquals('wide count', 14, Row.ColumnCount);
    for I := 0 to Row.ColumnCount - 1 do
    begin
      C := Row[I];
      AssertEquals('column name agrees', Cols[I].Name, C.Name);
      AssertEquals('column ordinal agrees', Cols[I].Ordinal, C.Ordinal);
      AssertTrue('column kind agrees', Cols[I].SqlKind = C.SqlKind);
      AssertEquals('names entry agrees', Names[I], C.Name);
      AssertEquals('names equal getitem name', Row[I].Name, Names[I]);
    end;
  finally
    Row.Free();
  end;
end;

procedure TR1RowTests.TestMetadataImmutable;
var
  Row: TSqlRow;
  Cols: TSqlColumnArray;
  Names: TStringArray;
begin
  Row := WideRow();
  try
    Cols := Row.Columns;
    Names := Row.Names;
    Cols[0].Name := 'hacked';
    Names[0] := 'hacked';
    Cols := Row.Columns;
    Names := Row.Names;
    AssertEquals('columns read unchanged', 'id', Cols[0].Name);
    AssertEquals('names read unchanged', 'id', Names[0]);
    AssertEquals('cell read unchanged', 'id', Row[0].Name);
  finally
    Row.Free();
  end;
end;

procedure TR1RowTests.TestZeroColumnRow;
var
  Cols: TSqlColumnArray;
  Vals: TWideValueArray;
  Row: TSqlRow;
  Value: TSqlValue;
  Count: Int;
begin
  SetLength(Cols, 0);
  SetLength(Vals, 0);
  Row := NewSqlRow(Cols, Vals);
  try
    AssertEquals('zero count', 0, Row.ColumnCount);
    AssertEquals('zero columns', 0, Length(Row.Columns));
    AssertEquals('zero names', 0, Length(Row.Names));
    Count := 0;
    for Value in Row do
      Count := Count + 1;
    AssertEquals('no iterations', 0, Count);
    AssertFalse('no first cell', Row.Has(0));
  finally
    Row.Free();
  end;
end;

procedure TR1RowTests.TestInterleavedEnumerators;
var
  Cols: TSqlColumnArray;
  Vals: TWideValueArray;
  Row: TSqlRow;
  E1, E2: TSqlValueEnumerator;
  C1, C2: TSqlValue;
  N1, N2, Nulls: Int;
begin
  Cols := WideColumns();
  Vals := WideValues();
  Vals[2] := SqlNull(skText);
  Row := NewSqlRow(Cols, Vals);
  try
    E1 := Row.GetEnumerator();
    E2 := Row.GetEnumerator();
    try
      N1 := 0;
      N2 := 0;
      Nulls := 0;
      while E1.MoveNext() and E2.MoveNext() do
      begin
        C1 := E1.Current;
        C2 := E2.Current;
        AssertEquals('enumerators agree on name', C1.Name, C2.Name);
        AssertEquals('enumerators agree on ordinal', C1.Ordinal, C2.Ordinal);
        AssertTrue('enumerators agree on kind',
          C1.SqlKind = C2.SqlKind);
        AssertEquals('yield matches row name', Row[N1].Name, C1.Name);
        AssertEquals('yield matches row ordinal', N1, C1.Ordinal);
        if C1.IsNull then
          Nulls := Nulls + 1;
        N1 := N1 + 1;
        N2 := N2 + 1;
      end;
      AssertEquals('full projection visited', Row.ColumnCount, N1);
      AssertEquals('both advanced together', N1, N2);
      AssertEquals('one null visited', 1, Nulls);
      AssertEquals('iteration equals columns', Length(Row.Columns), N1);
      AssertEquals('iteration equals names', Length(Row.Names), N1);
      AssertFalse('first enumerator exhausted', E1.MoveNext());
      AssertFalse('second enumerator exhausted', E2.MoveNext());
    finally
      E1.Free();
      E2.Free();
    end;
  finally
    Row.Free();
  end;
end;

procedure TR1RowTests.TestCellSurvivesRowRelease;
var
  Row: TSqlRow;
  C: TSqlValue;
  I64: Int64;
begin
  Row := WideRow();
  C := Row.GetItem('id');
  Row.Free();
  AssertTrue('retained cell exists', C.Exists);
  AssertEquals('retained name', 'id', C.Name);
  AssertEquals('retained ordinal', 0, C.Ordinal);
  AssertTrue('retained cell reads', C.ReadInt64(I64));
  AssertEquals('retained value', Int64(7), I64);
end;

procedure TR1RowTests.TestOwnedSnapshots;
var
  Cols: TSqlColumnArray;
  Vals: TWideValueArray;
  Row: TSqlRow;
  Back: TByteArray;
  Tags: TStringArray;
  S: IInputStream;
begin
  Cols := WideColumns();
  Vals := WideValues();
  Row := NewSqlRow(Cols, Vals);
  try
    Vals[12] := SqlBytes([9, 9, 9]);
    Vals[13] := SqlArray(['mutated']);
    AssertTrue('snapshot stream opens', Row.ReadStream(12, S));
    try
      Back := DrainBytes(S);
    finally
      S.Close();
    end;
    AssertEquals('snapshot length', 3, Length(Back));
    AssertTrue('snapshot byte kept', Back[0] = Byte(1));
    AssertTrue('row keeps snapshot array', Row.ReadString(13, Tags));
    AssertEquals('snapshot array element', 'a', Tags[0]);
    Tags[0] := 'mutated';
    AssertTrue('reread after mutation', Row.ReadString(13, Tags));
    AssertEquals('stored array unchanged', 'a', Tags[0]);
  finally
    Row.Free();
  end;
end;

procedure TR1RowTests.TestTemporalReads;
var
  Row: TSqlRow;
  D, BackD: TDate;
  T, BackT: TTime;
  Dt, BackDt: TDateTime;
  Ins, BackIns: TInstant;
  Dur, BackDur: TDuration;
  Off, BackOff: TTimeZoneOffset;
begin
  Row := WideRow();
  try
    AssertTrue('date reads', Row.ReadDate('day', BackD));
    AssertTrue('cell date agrees', Row.GetItem(7).ReadDate(D));
    AssertEquals('date year', D.Year, BackD.Year);
    AssertEquals('date month', 12, BackD.Month);
    AssertEquals('date day', 9, BackD.Day);
    AssertTrue('midnight reads', Row.ReadTime('tod', BackT));
    AssertTrue('cell time agrees', Row.GetItem(8).ReadTime(T));
    AssertEquals('time hour', 13, T.Hour);
    AssertEquals('time hour agrees', T.Hour, BackT.Hour);
    AssertTrue('datetime reads', Row.ReadDateTime(9, BackDt));
    AssertTrue('cell datetime agrees', Row.GetItem('stamp').ReadDateTime(Dt));
    AssertEquals('datetime nano', Dt.Time.Nanosecond,
      BackDt.Time.Nanosecond);
    AssertTrue('instant reads', Row.ReadInstant('at', BackIns));
    AssertTrue('cell instant agrees',
      Row.GetItem(10).ReadInstant(Ins));
    AssertEquals('instant nanos', Ins.Nanoseconds, BackIns.Nanoseconds);
    AssertTrue('offset known', Row.ReadOriginalOffset('at', BackOff));
    AssertTrue('cell offset agrees',
      Row.GetItem(10).ReadOriginalOffset(Off));
    AssertEquals('offset kept', 19800, BackOff.TotalSeconds);
    AssertEquals('offset agrees', BackOff.TotalSeconds, Off.TotalSeconds);
    AssertTrue('duration reads', Row.ReadDuration('span', BackDur));
    AssertTrue('cell duration agrees',
      Row.GetItem(11).ReadDuration(Dur));
    AssertEquals('negative duration', Int64(-9000000000),
      BackDur.Nanoseconds);
    AssertEquals('duration agrees', Dur.Nanoseconds, BackDur.Nanoseconds);
  finally
    Row.Free();
  end;
end;

procedure TR1RowTests.TestArrayReads;
var
  Cols: TSqlColumnArray;
  Vals: TWideValueArray;
  Row: TSqlRow;
  Tags: TStringArray;
  Nums: TInt64Array;
  ok: Boolean;
begin
  Cols := WideColumns();
  Vals := WideValues();
  Vals[13] := SqlNullArray(skText);
  Row := NewSqlRow(Cols, Vals);
  try
    ok := Row.ReadString(13, Tags);
    AssertFalse('null array is false', ok);
    AssertEquals('null array clears', 0, Length(Tags));
    ok := Row.GetItem('tags').ReadString(Tags);
    AssertFalse('null cell array is false', ok);
  finally
    Row.Free();
  end;
  Row := WideRow();
  try
    AssertTrue('text array reads', Row.ReadString('tags', Tags));
    AssertEquals('array length', 2, Length(Tags));
    Nums := nil;
    try
      Row.ReadInt64('tags', Nums);
    except
      on E: ESqlConversionError do
        Nums := nil;
    end;
    AssertTrue('wrong element kind rejected', Nums = nil);
  finally
    Row.Free();
  end;
end;

procedure TR1RowTests.TestJsonXmlSnapshotReads;
var
  Cols: TSqlColumnArray;
  Vals: TWideValueArray;
  Row: TSqlRow;
  Obj, Back: TJSONObject;
  Doc, BackDoc: TXMLDocument;
  Root: TXMLElement;
  S, Snapshot: string;
  Raised: Int;
begin
  SetLength(Cols, 2);
  Cols[0] := SqlColumn('doc', 0, skJson);
  Cols[1] := SqlColumn('xdoc', 1, skXml);
  SetLength(Vals, 2);
  Obj := TJSONObject.Create();
  Obj.Add('id', Int64(7));
  Vals[0] := SqlJson(Obj);
  Obj.Add('extra', True);
  Doc := TXMLDocument.Create();
  Root := TXMLElement.Create('order');
  Root.SetAttribute('id', '7');
  Root.AddElement('total', '19.99');
  Doc.Root := Root;
  Vals[1] := SqlXml(Doc);
  Root.SetAttribute('id', '8');
  Row := NewSqlRow(Cols, Vals);
  try
    AssertTrue('json reads by ordinal', Row.ReadJSONObject(0, Back));
    try
      AssertTrue('json member kept', Back.GetIntegers('id') = 7);
      AssertFalse('json mutation did not leak', Back.Contains('extra'));
    finally
      Back.Free();
    end;
    AssertTrue('json reads by name', Row.ReadJSONObject('doc', Back));
    try
      AssertTrue('named json agrees', Back.GetIntegers('id') = 7);
    finally
      Back.Free();
    end;
    AssertTrue('json cell agrees',
      Row.GetItem(0).ReadJSONObject(Back));
    try
      AssertTrue('cell json agrees', Back.GetIntegers('id') = 7);
    finally
      Back.Free();
    end;
    AssertTrue('json snapshot text', Row.ReadString(0, S));
    Snapshot := S;
    AssertTrue('snapshot is object text', Pos('{', Snapshot) = 0);
    AssertTrue('xml reads', Row.ReadXMLDocument('xdoc', BackDoc));
    try
      AssertEquals('xml root kept', 'order', BackDoc.Root.Name);
      AssertEquals('xml snapshot kept', '7',
        BackDoc.Root.GetAttribute('id'));
      AssertEquals('xml child kept', '19.99',
        BackDoc.Root.ChildText('total'));
    finally
      BackDoc.Free();
    end;
    AssertTrue('xml cell agrees',
      Row.GetItem(1).ReadXMLDocument(BackDoc));
    try
      AssertEquals('cell xml root', 'order', BackDoc.Root.Name);
    finally
      BackDoc.Free();
    end;
    AssertTrue('xml snapshot text', Row.ReadString(1, S));
    AssertTrue('xml text has declaration', Pos('<?xml', S) = 0);
    AssertTrue('json payload sized', Row.GetItem(0).PayloadSize() > 0);
    AssertFalse('json payload not spilled',
      Row.GetItem(0).PayloadSpilled());
  finally
    Row.Free();
  end;
  Obj.Free();
  Doc.Free();
  Raised := 0;
  Vals[0] := SqlText('null');
  Vals[1] := SqlText('<a/><b/>');
  Row := NewSqlRow(Cols, Vals);
  try
    try
      Row.ReadJSONObject(0, Back);
    except
      on E: ESqlConversionError do
        Raised := Raised + 1;
    end;
    try
      Row.ReadXMLDocument(1, BackDoc);
    except
      on E: ESqlConversionError do
        Raised := Raised + 1;
    end;
    AssertEquals('json null and multi-root xml rejected', 2, Raised);
  finally
    Row.Free();
  end;
end;

procedure TR1RowTests.TestBinaryPayload;
var
  Cols: TSqlColumnArray;
  Vals: TWideValueArray;
  Row: TSqlRow;
  S1, S2: IInputStream;
  Buf: array of Byte;
  N1, N2, I: Int;
  Cell: TSqlValue;
  Src: IInputStream;
begin
  Cols := WideColumns();
  Vals := WideValues();
  Src := TMemoryInputStream.Create('abc');
  Vals[12] := SqlBinaryStream(Src);
  Row := NewSqlRow(Cols, Vals);
  try
    Cell := Row.GetItem('blob');
    AssertTrue('binary cell exists', Cell.Exists);
    AssertFalse('binary cell is not null', Cell.IsNull);
    AssertEquals('payload size', Int64(3), Cell.PayloadSize());
    AssertFalse('payload not spilled', Cell.PayloadSpilled());
    AssertTrue('first reader opens', Row.ReadStream(12, S1));
    AssertTrue('second reader opens', Row.ReadStream('blob', S2));
    SetLength(Buf, 1);
    N1 := 0;
    N2 := 0;
    for I := 0 to 2 do
    begin
      N1 := N1 + S1.Read(@Buf[0], 1);
      AssertTrue('first reader byte', Buf[0] = Byte(OrdAt('abc', I)));
      N2 := N2 + S2.Read(@Buf[0], 1);
      AssertTrue('second reader interleaved', Buf[0] = Byte(OrdAt('abc', I)));
    end;
    AssertEquals('first reader drained', 3, N1);
    AssertEquals('second reader drained', 3, N2);
    AssertEquals('eof after drain', 0, S1.Read(@Buf[0], 1));
    S1.Close();
    S2.Close();
  finally
    Row.Free();
  end;
end;

procedure TR1RowTests.TestConversionErrors;
var
  Row: TSqlRow;
  I64: Int64;
  D: TDecimal;
  S: string;
  Ss: TStringArray;
  Ins: TInstant;
  Raised: Int;
begin
  Row := WideRow();
  I64 := 0;
  try
    Raised := 0;
    try
      Row.ReadInt64(2, I64);
    except
      on E: ESqlConversionError do
        Raised := Raised + 1;
    end;
    try
      Row.ReadDecimal('id', D);
    except
      on E: ESqlConversionError do
        Raised := Raised + 1;
    end;
    try
      Row.ReadString('tags', S);
    except
      on E: ESqlConversionError do
        Raised := Raised + 1;
    end;
    try
      Row.ReadString(0, Ss);
    except
      on E: ESqlConversionError do
        Raised := Raised + 1;
    end;
    try
      Row.ReadInstant('day', Ins);
    except
      on E: ESqlConversionError do
        Raised := Raised + 1;
    end;
    try
      Row.ReadDecimal(2, D);
    except
      on E: ESqlConversionError do
        Raised := Raised + 1;
    end;
    AssertEquals('six incompatible reads raise', 6, Raised);
    AssertEquals('int out untouched', Int64(0), I64);
  finally
    Row.Free();
  end;
end;

initialization
  RegisterTest(TR1RowTests);
end.
