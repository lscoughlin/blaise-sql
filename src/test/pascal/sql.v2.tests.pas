{
  blaise-sql V2 tests: Sql.Payloads snapshots and document codecs.

  Covers binary snapshots from the current position through EOF (source
  left open, readers independent and interleaved), CLOB snapshots with
  incremental UTF-8 validation across short reads, CRLF preservation,
  malformed/truncated UTF-8 rejection, the memory-budget spill with
  cleanup on error and last release, JSON object and XML document
  snapshot/read round trips with independence from later mutation,
  shape errors (nil, empty, literal null, array root, malformed XML,
  multi-root XML) and explicit text conversions.
}

unit Sql.V2.Tests;

interface

uses
  blaise.testing, Generics.Collections, IO.Files, Json.Types, Sql.Payloads,
  Sql.Types, Streams, SysUtils, Xml.Types;

type
  { Scripted non-seekable byte source. Serves at most FChunk bytes per
    Read from a preset start offset and fails once FFailAfter bytes
    have been served. }
  TV2BytesStream = class(TInputStream, IInputStream, ICloseable)
  private
    FData: array of Byte;
    FPos: Int;
    FChunk: Int;
    FFailAfter: Int;
    FClosed: Boolean;
  public
    constructor Create(const AData: array of Byte; AStart, AChunk,
      AFailAfter: Int);
    function Read(Buf: Pointer; Count: Int): Int; override;
    procedure Close; override;
    property Closed: Boolean read FClosed;
    property Position: Int read FPos;
  end;

  TV2PayloadTests = class(TTestCase)
  published
    procedure TestBinarySnapshotFromOffset;
    procedure TestTwoInterleavedReaders;
    procedure TestEmptySnapshots;
    procedure TestSpillAboveBudget;
    procedure TestSpillCleanupAfterRelease;
    procedure TestReadFailureCleansPartialSpill;
    procedure TestUtf8SplitAcrossReads;
    procedure TestInvalidUtf8Rejected;
    procedure TestTruncatedUtf8Rejected;
    procedure TestCrlfPreserved;
    procedure TestJsonBindAndRead;
    procedure TestJsonShapes;
    procedure TestXmlBindAndRead;
    procedure TestXmlShapes;
    procedure TestNilStreamsRejected;
    procedure TestPayloadSize;
  end;

implementation

constructor TV2BytesStream.Create(const AData: array of Byte; AStart,
  AChunk, AFailAfter: Int);
var
  I: Int;
begin
  inherited Create();
  SetLength(FData, Length(AData) - AStart);
  for I := AStart to High(AData) do
    FData[I - AStart] := AData[I];
  FPos := 0;
  FChunk := AChunk;
  FFailAfter := AFailAfter;
  FClosed := False;
end;

function TV2BytesStream.Read(Buf: Pointer; Count: Int): Int;
var
  Want, I: Int;
  PB: ^Byte;
begin
  if FClosed then
  begin
    Result := 0;
    Exit;
  end;
  if (FFailAfter >= 0) and (FPos >= FFailAfter) then
    raise EStreamError.Create('Scripted read failure');
  Want := Length(FData) - FPos;
  if Want <= 0 then
  begin
    Result := 0;
    Exit;
  end;
  if (FChunk > 0) and (Want > FChunk) then
    Want := FChunk;
  if Want > Count then
    Want := Count;
  for I := 0 to Want - 1 do
  begin
    PB := Pointer(Int64(Buf) + Int64(I));
    PB^ := FData[FPos + I];
  end;
  FPos := FPos + Want;
  Result := Want;
end;

procedure TV2BytesStream.Close;
begin
  FClosed := True;
end;

function TextBytes(const S: string): TSqlByteArray;
var
  I: Int;
begin
  SetLength(Result, Length(S));
  for I := 0 to Length(S) - 1 do
    Result[I] := Byte(OrdAt(S, I) and $FF);
end;

function BytesText(const AData: array of Byte): string;
var
  I: Int;
begin
  Result := '';
  for I := 0 to High(AData) do
    Result := Result + Chr(AData[I]);
end;

function DrainStream(S: IInputStream): TSqlByteArray;
var
  Buf: array[0..1023] of Byte;
  N, Total, I: Int;
begin
  SetLength(Result, 0);
  Total := 0;
  repeat
    N := S.Read(@Buf[0], 1024);
    if N < 0 then
      raise EStreamError.Create('Drain read failed');
    if N = 0 then
      Break;
    SetLength(Result, Total + N);
    for I := 0 to N - 1 do
      Result[Total + I] := Buf[I];
    Total := Total + N;
  until False;
end;

function PayloadFileCount: Int;
var
  Dir: string;
  Files: TList<string>;
begin
  Dir := GetEnvironmentVariable('TMPDIR');
  if Dir = '' then
    Dir := '/tmp';
  Files := FindFiles(Dir, 'blaise-sql-payload-*.bin');
  try
    Result := Files.Count;
  finally
    Files.Free();
  end;
end;

function BigBytes(ACount: Int): TSqlByteArray;
var
  I: Int;
begin
  SetLength(Result, ACount);
  for I := 0 to ACount - 1 do
    Result[I] := Byte(I and $FF);
end;

{ TV2PayloadTests }

procedure TV2PayloadTests.TestBinarySnapshotFromOffset;
var
  Raw: TSqlByteArray;
  Src: TV2BytesStream;
  V: TSqlValue;
  Back: TSqlByteArray;
  Reader: IInputStream;
begin
  Raw := TextBytes('0123456789');
  Src := TV2BytesStream.Create(Raw, 3, 0, -1);
  V := SqlBinaryStream(Src);
  AssertFalse('source left open', Src.Closed);
  AssertTrue('snapshot starts at position', V.ReadStream(Reader));
  Back := DrainStream(Reader);
  Reader.Close();
  AssertEquals('snapshot length', 7, Length(Back));
  AssertEquals('snapshot body', '3456789', BytesText(Back));
  AssertEquals('payload size', Int64(7), V.PayloadSize());
  AssertFalse('small snapshot stays in memory', V.PayloadSpilled());
  Src.Close();
  AssertTrue('closed source still served readers', Length(Back) = 7);
end;

procedure TV2PayloadTests.TestTwoInterleavedReaders;
var
  Src: TV2BytesStream;
  V: TSqlValue;
  R1, R2: IInputStream;
  B1, B2: array[0..3] of Byte;
  N1, N2: Int;
  S1, S2: string;
begin
  Src := TV2BytesStream.Create(TextBytes('abcdef'), 0, 1, -1);
  V := SqlBinaryStream(Src);
  Src.Close();
  AssertTrue('first reader opens', V.ReadStream(R1));
  AssertTrue('second reader opens', V.ReadStream(R2));
  S1 := '';
  S2 := '';
  repeat
    N1 := R1.Read(@B1[0], 1);
    N2 := R2.Read(@B2[0], 2);
    if N1 > 0 then
      S1 := S1 + Chr(B1[0]);
    if N2 > 0 then
    begin
      S2 := S2 + Chr(B2[0]);
      if N2 > 1 then
        S2 := S2 + Chr(B2[1]);
    end;
  until (N1 = 0) and (N2 = 0);
  R1.Close();
  R2.Close();
  AssertEquals('first reader saw all bytes', 'abcdef', S1);
  AssertEquals('second reader saw all bytes', 'abcdef', S2);
end;

procedure TV2PayloadTests.TestEmptySnapshots;
var
  Empty: TSqlByteArray;
  Src: TV2BytesStream;
  V: TSqlValue;
  Reader: IInputStream;
  TextReader: TStreamReader;
  Buf: array[0..7] of Byte;
  S: string;
begin
  SetLength(Empty, 0);
  Src := TV2BytesStream.Create(Empty, 0, 0, -1);
  V := SqlBinaryStream(Src);
  AssertEquals('empty snapshot size', Int64(0), V.PayloadSize());
  AssertTrue('empty snapshot reads', V.ReadStream(Reader));
  AssertEquals('empty snapshot is EOF', 0, Reader.Read(@Buf[0], 8));
  Reader.Close();
  Src := TV2BytesStream.Create(Empty, 0, 0, -1);
  V := SqlTextStream(Src);
  AssertTrue('empty text snapshot reads', V.ReadString(S));
  AssertEquals('empty text is empty', '', S);
  AssertTrue('empty text reader opens', V.ReadTextStream(TextReader));
  AssertEquals('empty text reader is EOF', 0,
    TextReader.Read(@Buf[0], 8));
  TextReader.Close();
end;

procedure TV2PayloadTests.TestSpillAboveBudget;
var
  Raw: TSqlByteArray;
  Src: TV2BytesStream;
  V: TSqlValue;
  Reader: IInputStream;
  Back: TSqlByteArray;
  I: Int;
begin
  Raw := BigBytes(SqlPayloadMemoryBudget + 50000);
  Src := TV2BytesStream.Create(Raw, 0, 0, -1);
  V := SqlBinaryStream(Src);
  AssertTrue('large snapshot spills', V.PayloadSpilled());
  AssertEquals('spilled size kept', Int64(Length(Raw)), V.PayloadSize());
  AssertTrue('spilled snapshot reads', V.ReadStream(Reader));
  Back := DrainStream(Reader);
  Reader.Close();
  AssertEquals('spilled length kept', Length(Raw), Length(Back));
  for I := 0 to High(Raw) do
    if Back[I] <> Raw[I] then
    begin
      Fail('spilled byte differs at index ' + IntToStr(I));
      Exit;
    end;
end;

procedure TV2PayloadTests.TestSpillCleanupAfterRelease;
var
  Src: TV2BytesStream;
  V: TSqlValue;
  Reader: IInputStream;
  Back: TSqlByteArray;
  Before: Int;
begin
  Before := PayloadFileCount();
  Src := TV2BytesStream.Create(BigBytes(SqlPayloadMemoryBudget + 1000),
    0, 0, -1);
  V := SqlBinaryStream(Src);
  AssertTrue('spilled', V.PayloadSpilled());
  AssertTrue('reader opens', V.ReadStream(Reader));
  V := SqlMissing();
  Back := DrainStream(Reader);
  AssertEquals('reader survives value release',
    SqlPayloadMemoryBudget + 1000, Length(Back));
  Reader.Close();
  Reader := nil;
  AssertEquals('spill removed after last release', Before,
    PayloadFileCount());
end;

procedure TV2PayloadTests.TestReadFailureCleansPartialSpill;
var
  Src: TV2BytesStream;
  V: TSqlValue;
  Before: Int;
  Raised: Boolean;
begin
  Before := PayloadFileCount();
  Src := TV2BytesStream.Create(BigBytes(SqlPayloadMemoryBudget + 1000),
    0, 0, SqlPayloadMemoryBudget + 500);
  Raised := False;
  try
    V := SqlBinaryStream(Src);
  except
    on E: EStreamError do
      Raised := True;
  end;
  AssertTrue('failing source raises', Raised);
  AssertEquals('partial spill removed', Before, PayloadFileCount());
end;

procedure TV2PayloadTests.TestUtf8SplitAcrossReads;
var
  Text: string;
  Src: TV2BytesStream;
  V: TSqlValue;
  Back: string;
  Reader: TStreamReader;
begin
  Text := 'a' + Chr($C3) + Chr($A9) + 'b' + Chr($E2) + Chr($82) +
    Chr($AC) + 'c';
  Src := TV2BytesStream.Create(TextBytes(Text), 0, 1, -1);
  V := SqlTextStream(Src);
  AssertTrue('split multibyte reads', V.ReadString(Back));
  AssertEquals('split multibyte kept', Text, Back);
  AssertTrue('text reader opens', V.ReadTextStream(Reader));
  AssertEquals('reader sees full text', Text, Reader.ReadAll());
  Reader.Close();
end;

procedure TV2PayloadTests.TestInvalidUtf8Rejected;
var
  Raw: TSqlByteArray;
  Src: TV2BytesStream;
  V: TSqlValue;
  Raised: Boolean;
begin
  SetLength(Raw, 3);
  Raw[0] := Ord('a');
  Raw[1] := $FF;
  Raw[2] := Ord('b');
  Src := TV2BytesStream.Create(Raw, 0, 0, -1);
  Raised := False;
  try
    V := SqlTextStream(Src);
  except
    on E: ESqlBindingError do
      Raised := True;
  end;
  AssertTrue('invalid utf-8 rejected as binding error', Raised);
  Src := TV2BytesStream.Create(Raw, 0, 0, -1);
  V := SqlBinaryStream(Src);
  AssertEquals('binary keeps raw bytes', Int64(3), V.PayloadSize());
end;

procedure TV2PayloadTests.TestTruncatedUtf8Rejected;
var
  Raw: TSqlByteArray;
  Src: TV2BytesStream;
  V: TSqlValue;
  Raised: Boolean;
begin
  SetLength(Raw, 2);
  Raw[0] := Ord('a');
  Raw[1] := $E2;
  Src := TV2BytesStream.Create(Raw, 0, 0, -1);
  Raised := False;
  try
    V := SqlTextStream(Src);
  except
    on E: ESqlBindingError do
      Raised := True;
  end;
  AssertTrue('truncated utf-8 rejected', Raised);
end;

procedure TV2PayloadTests.TestCrlfPreserved;
var
  Text: string;
  Src: TV2BytesStream;
  V: TSqlValue;
  Back: string;
begin
  Text := 'line1' + Chr(13) + Chr(10) + 'line2' + Chr(10) + 'line3';
  Src := TV2BytesStream.Create(TextBytes(Text), 0, 2, -1);
  V := SqlTextStream(Src);
  AssertTrue('crlf text reads', V.ReadString(Back));
  AssertEquals('line endings preserved', Text, Back);
end;

procedure TV2PayloadTests.TestJsonBindAndRead;
var
  Obj, Back: TJSONObject;
  V: TSqlValue;
  S: string;
  Snapshot: string;
begin
  Obj := TJSONObject.Create();
  Obj.Add('id', Int64(7));
  Obj.Add('name', 'x');
  V := SqlJson(Obj);
  AssertTrue('json snapshot reads as text', V.ReadString(Snapshot));
  Obj.Add('extra', True);
  AssertTrue('json reads', V.ReadJSONObject(Back));
  try
    AssertTrue('json member kept', Back.GetIntegers('id') = 7);
    AssertEquals('json text member', 'x', Back.GetStrings('name'));
    AssertFalse('mutation did not leak', Back.Contains('extra'));
  finally
    Back.Free();
  end;
  AssertTrue('json as text', V.ReadString(S));
  AssertEquals('json text is snapshot', Snapshot, S);
  Obj.Free();
end;

procedure TV2PayloadTests.TestJsonShapes;
var
  V: TSqlValue;
  Obj: TJSONObject;
  RaisedCount: Int;
  Empty: TJSONObject;
begin
  RaisedCount := 0;
  Empty := TJSONObject.Create();
  V := SqlJson(Empty);
  Empty.Free();
  AssertTrue('empty object reads', V.ReadJSONObject(Obj));
  Obj.Free();
  V := SqlText('null');
  try
    V.ReadJSONObject(Obj);
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  V := SqlText('[1,2]');
  try
    V.ReadJSONObject(Obj);
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  V := SqlText('{"a":1');
  try
    V.ReadJSONObject(Obj);
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  V := SqlText('{"a":1}');
  AssertTrue('text as json reads', V.ReadJSONObject(Obj));
  AssertTrue('text as json member', Obj.GetIntegers('a') = 1);
  Obj.Free();
  V := SqlText('nope');
  try
    V.ReadJSONObject(Obj);
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  V := SqlNull(skJson);
  AssertFalse('null json reads false', V.ReadJSONObject(Obj));
  AssertTrue('null json is nil', Obj = nil);
  AssertEquals('four json shapes rejected', 4, RaisedCount);
end;

procedure TV2PayloadTests.TestXmlBindAndRead;
var
  Doc, Back: TXMLDocument;
  Root: TXMLElement;
  V: TSqlValue;
  S: string;
begin
  Doc := TXMLDocument.Create();
  Root := TXMLElement.Create('order');
  Root.SetAttribute('id', '7');
  Root.AddElement('total', '19.99');
  Doc.Root := Root;
  V := SqlXml(Doc);
  Root.SetAttribute('id', '8');
  AssertTrue('xml reads', V.ReadXMLDocument(Back));
  try
    AssertEquals('xml root kept', 'order', Back.Root.Name);
    AssertEquals('xml attribute kept', '7',
      Back.Root.GetAttribute('id'));
    AssertEquals('xml child kept', '19.99', Back.Root.ChildText('total'));
  finally
    Back.Free();
  end;
  AssertTrue('xml as text', V.ReadString(S));
  AssertTrue('xml text carries declaration', Pos('<?xml', S) = 0);
  Doc.Free();
end;

procedure TV2PayloadTests.TestXmlShapes;
var
  V: TSqlValue;
  Doc: TXMLDocument;
  RaisedCount: Int;
begin
  RaisedCount := 0;
  V := SqlText('<a/>');
  AssertTrue('empty element reads', V.ReadXMLDocument(Doc));
  try
    AssertEquals('empty element name', 'a', Doc.Root.Name);
  finally
    Doc.Free();
  end;
  V := SqlText('<a/><b/>');
  try
    V.ReadXMLDocument(Doc);
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  V := SqlText('<a>');
  try
    V.ReadXMLDocument(Doc);
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  V := SqlInt64(1);
  try
    V.ReadXMLDocument(Doc);
  except
    on E: ESqlConversionError do
      RaisedCount := RaisedCount + 1;
  end;
  AssertEquals('three xml shapes rejected', 3, RaisedCount);
end;

procedure TV2PayloadTests.TestNilStreamsRejected;
var
  V: TSqlValue;
  NilStream: IInputStream;
  RaisedCount: Int;
begin
  RaisedCount := 0;
  NilStream := nil;
  try
    V := SqlBinaryStream(NilStream);
  except
    on E: ESqlBindingError do
      RaisedCount := RaisedCount + 1;
  end;
  try
    V := SqlTextStream(NilStream);
  except
    on E: ESqlBindingError do
      RaisedCount := RaisedCount + 1;
  end;
  try
    V := SqlJson(nil);
  except
    on E: ESqlBindingError do
      RaisedCount := RaisedCount + 1;
  end;
  try
    V := SqlXml(nil);
  except
    on E: ESqlBindingError do
      RaisedCount := RaisedCount + 1;
  end;
  AssertEquals('four nil payloads rejected', 4, RaisedCount);
end;

procedure TV2PayloadTests.TestPayloadSize;
var
  V: TSqlValue;
  Raw: array of Byte;
  Src: TV2BytesStream;
begin
  SetLength(Raw, 4);
  V := SqlBytes(Raw);
  AssertEquals('literal size', Int64(4), V.PayloadSize());
  AssertFalse('literal not spilled', V.PayloadSpilled());
  V := SqlText('hello');
  AssertEquals('inline text size', Int64(5), V.PayloadSize());
  V := SqlInt64(1);
  AssertEquals('scalar has no payload', Int64(-1), V.PayloadSize());
  Src := TV2BytesStream.Create(TextBytes('hey'), 0, 0, -1);
  V := SqlTextStream(Src);
  AssertEquals('snapshot size', Int64(3), V.PayloadSize());
  AssertFalse('small snapshot not spilled', V.PayloadSpilled());
end;

initialization
  RegisterTest(TV2PayloadTests);
end.
