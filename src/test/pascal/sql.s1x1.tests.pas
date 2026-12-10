{
  blaise-sql — statement-binding and direct-execution tests.

  binding proves every Bind overload converts through the shared binder with
  owned snapshots: named and zero-based positional binds for typed
  arrays and TSqlValue on both statement siblings, atomic replace,
  exact case, repeated-bind replacement, typed NULL versus Missing,
  failed stream/document conversion preserving the prior binding,
  source mutation isolation, AddBatch snapshot-plus-clear and one-shot
  duplicate rejection.

  direct-execution proves direct-connection wiring through the fake driver:
  checkout property capture, Exec/Query with default and explicit operations,
  preflight and dialect validation with zero submissions on rejection, driver
  binding observation, row-count and unknown-count shape, result lifetime (rows
  outlive the statement, die with the connection), single-active-cursor
  enforcement and native-marker ambiguity rejection.}

unit Sql.S1X1.Tests;

interface

uses
  blaise.testing, DateUtils, Json.Types, Numerics.Decimal, Sql.Client,
  Sql.Core, Sql.Driver, Sql.Payloads, Sql.Test.Driver, Sql.Types,
  Streams, SysUtils, Uuid, Xml.Types;

type
  { Minimal in-memory byte source for bind tests. }
  TS1MemStream = class(TInputStream, IInputStream, ICloseable)
  private
    FData: array of Byte;
    FPos: Int;
    FClosed: Boolean;
  public
    constructor Create(const AData: array of Byte);
    function Read(Buf: Pointer; Count: Int): Int; override;
    procedure Close; override;
  end;

  TS1BindingTests = class(TTestCase)
  published
    procedure TestNamedScalarBinds;
    procedure TestPositionalUuidBind;
    procedure TestFluentBindChain;
    procedure TestPositionalAndRepeatedMarkers;
    procedure TestOrderLatestWins;
    procedure TestBindValidation;
    procedure TestReplaceKeepsOrderAndAtomicity;
    procedure TestSourceMutationIsolation;
    procedure TestAddBatchSnapshotClear;
    procedure TestOneShotDuplicateNames;
    procedure TestMissingAndExtraBinds;
    procedure TestLexMarkers;
  end;

  TX1ExecutionTests = class(TTestCase)
  published
    procedure TestDirectConnectPatternCapture;
    procedure TestExecCounts;
    procedure TestMissingBindsZeroSubmissions;
    procedure TestDialectValidation;
    procedure TestLiteralAndCommentWordsPass;
    procedure TestNativeAmbiguity;
    procedure TestQueryLifecycle;
    procedure TestEmptySelect;
    procedure TestLateFetchError;
    procedure TestCloseParentWithLiveRows;
    procedure TestBusyConnection;
    procedure TestAtPrefixEndToEnd;
    procedure TestMustacheEndToEnd;
  end;

implementation

constructor TS1MemStream.Create(const AData: array of Byte);
var
  I: Int;
begin
  inherited Create();
  SetLength(FData, Length(AData));
  for I := 0 to High(AData) do
    FData[I] := AData[I];
  FPos := 0;
  FClosed := False;
end;

function TS1MemStream.Read(Buf: Pointer; Count: Int): Int;
var
  Want, I: Int;
  PB: ^Byte;
begin
  if FClosed then
  begin
    Result := 0;
    Exit;
  end;
  Want := Length(FData) - FPos;
  if Want <= 0 then
  begin
    Result := 0;
    Exit;
  end;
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

procedure TS1MemStream.Close;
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

procedure OpenDirect(out AFake: TSqlFakeConnector;
  out ADB: TSqlConnection);
begin
  AFake := TSqlFakeConnector.Create(nil);
  ADB := SqlConnect(AFake, SqlNoDeadline());
end;

procedure CloseDirect(AFake: TSqlFakeConnector; ADB: TSqlConnection);
begin
  ADB.Free();
  AFake.Free();
end;

function ZeroParams: TSqlParamArray;
begin
  SetLength(Result, 0);
end;

{ TS1BindingTests }

procedure TS1BindingTests.TestNamedScalarBinds;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  S: TSqlFakeSession;
  D: TDate;
  T: TTime;
  DT: TDateTime;
  Ins: TInstant;
  Dur: TDuration;
  U: TUuid;
  Dec: TDecimal;
  Obj: TJSONObject;
  Doc: TXMLDocument;
  Root: TXMLElement;
  Src: TS1MemStream;
  Raw: array of Byte;
  Flag: Boolean;
  I: Int64;
  Uu: UInt64;
  F: Float64;
  St: string;
begin
  OpenDirect(Fake, DB);
  try
    Stmt := DB.Prepare(
      'update t set a=:a,b=:b,c=:c,d=:d,e=:e,f=:f,g=:g,h=:h,i=:i,j=:j,' +
      'k=:k,l=:l,m=:m,n=:n,o=:o,p=:p,q=:q,r=:r,s=:s,t=:t');
    Stmt.Bind('a', True);
    Stmt.Bind('b', Int64(-42));
    Stmt.Bind('c', UInt64(42));
    Stmt.Bind('d', 1.5);
    Stmt.Bind('e', 'hi');
    SetLength(Raw, 2);
    Raw[0] := 7;
    Raw[1] := 8;
    Stmt.Bind('f', Raw);
    Dec := DecFromStr('19.99');
    Stmt.Bind('g', Dec);
    U := TUuid.Parse('123e4567-e89b-12d3-a456-426614174000');
    Stmt.Bind('h', U);
    D := MakeDate(2026, 12, 9);
    Stmt.Bind('i', D);
    T := MakeTimeNano(9, 30, 5, 123);
    Stmt.Bind('j', T);
    DT.Date := D;
    DT.Time := T;
    Stmt.Bind('k', DT);
    Ins.Nanoseconds := 123456789;
    Stmt.Bind('l', Ins);
    Dur.Nanoseconds := 5000;
    Stmt.Bind('m', Dur);
    Obj := TJSONObject.Create();
    Obj.Add('id', Int64(7));
    Stmt.Bind('n', Obj);
    Doc := TXMLDocument.Create();
    Root := TXMLElement.Create('order');
    Doc.Root := Root;
    Stmt.Bind('o', Doc);
    Src := TS1MemStream.Create(TextBytes('blob'));
    Stmt.Bind('p', Src);
    Src := TS1MemStream.Create(TextBytes('clob'));
    Stmt.BindTextStream('q', Src);
    Stmt.Bind('r', SqlNull(skInt64));
    Stmt.Bind('s', SqlBool(False));
    Stmt.Bind('t', SqlText('tv'));
    Stmt.Exec();
    S := Fake.LastSession();
    AssertNotNull('session recorded', S);
    AssertEquals('twenty binds submitted', 20, Length(S.LastBindings));
    AssertEquals('first name kept', 'a', S.LastBindings[0].Name);
    AssertTrue('bool kind', S.LastBindings[0].Value.SqlKind = skBoolean);
    AssertTrue('bool reads',
      S.LastBindings[0].Value.ReadBoolean(Flag) and Flag);
    AssertTrue('int kind', S.LastBindings[1].Value.SqlKind = skInt64);
    AssertTrue('int reads', S.LastBindings[1].Value.ReadInt64(I));
    AssertEquals('int value', Int64(-42), I);
    AssertTrue('uint kind', S.LastBindings[2].Value.SqlKind = skUInt64);
    AssertTrue('uint reads', S.LastBindings[2].Value.ReadUInt64(Uu));
    AssertEquals('uint value', Int64(42), Int64(Uu));
    AssertTrue('float kind', S.LastBindings[3].Value.SqlKind = skFloat64);
    AssertTrue('float reads', S.LastBindings[3].Value.ReadFloat64(F));
    AssertTrue('string kind', S.LastBindings[4].Value.SqlKind = skText);
    AssertTrue('string reads', S.LastBindings[4].Value.ReadString(St));
    AssertEquals('string value', 'hi', St);
    AssertEquals('bytes payload', Int64(2),
      S.LastBindings[5].Value.PayloadSize());
    AssertTrue('decimal kind', S.LastBindings[6].Value.SqlKind = skDecimal);
    AssertTrue('uuid kind', S.LastBindings[7].Value.SqlKind = skUuid);
    AssertTrue('date kind', S.LastBindings[8].Value.SqlKind = skDate);
    AssertTrue('time kind', S.LastBindings[9].Value.SqlKind = skTime);
    AssertTrue('datetime kind', S.LastBindings[10].Value.SqlKind = skDateTime);
    AssertTrue('instant kind', S.LastBindings[11].Value.SqlKind = skInstant);
    AssertTrue('duration kind', S.LastBindings[12].Value.SqlKind = skDuration);
    AssertTrue('json kind', S.LastBindings[13].Value.SqlKind = skJson);
    AssertTrue('xml kind', S.LastBindings[14].Value.SqlKind = skXml);
    AssertTrue('binary kind', S.LastBindings[15].Value.SqlKind = skBinary);
    AssertTrue('text stream kind', S.LastBindings[16].Value.SqlKind = skText);
    AssertTrue('typed null kept',
      S.LastBindings[17].Value.IsNull and
      (S.LastBindings[17].Value.SqlKind = skInt64));
    AssertTrue('value bool kept',
      S.LastBindings[18].Value.SqlKind = skBoolean);
    AssertTrue('value text kept',
      S.LastBindings[19].Value.SqlKind = skText);
    AssertTrue('pattern sent', S.LastBindPattern = ColonPrefix);
    Obj.Free();
    Doc.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TS1BindingTests.TestPositionalUuidBind;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Batch: TBatchStatement;
  S: TSqlFakeSession;
  Snap: TSqlStatementSnapshot;
  U, Back: TUuid;
  Markers: TStringArray;
  Entries: array of TSqlBinding;
  Ordered: TSqlValueArray;
  Raised: Int;
begin
  OpenDirect(Fake, DB);
  try
    U := TUuid.Parse('123e4567-e89b-12d3-a456-426614174000');
    Stmt := DB.Prepare('select :u, :u');
    Stmt.Bind(0, U);
    Stmt.Exec();
    S := Fake.LastSession();
    AssertEquals('one positional bind submitted', 1,
      Length(S.LastBindings));
    AssertTrue('bind is positional', S.LastBindings[0].IsPositional);
    AssertEquals('bind position', 0, S.LastBindings[0].Position);
    AssertTrue('uuid kind', S.LastBindings[0].Value.SqlKind = skUuid);
    AssertTrue('uuid reads back',
      S.LastBindings[0].Value.ReadUuid(Back));
    AssertEquals('uuid round trips', U.ToString(), Back.ToString());
    Markers := SqlLexMarkers('select :u', ColonPrefix);
    SetLength(Entries, 1);
    Entries[0] := S.LastBindings[0];
    Ordered := SqlOrderBinds(Markers, Entries);
    AssertEquals('one ordered slot', 1, Length(Ordered));
    AssertTrue('ordered uuid reads', Ordered[0].ReadUuid(Back));
    AssertEquals('ordered uuid kept', U.ToString(), Back.ToString());
    Raised := 0;
    try
      Stmt.Bind(-1, U);
    except
      on E: ESqlBindingError do
        Raised := Raised + 1;
    end;
    AssertEquals('negative position rejected', 1, Raised);
    Batch := DB.PrepareBatch('select :u');
    Batch.Bind(0, U);
    Batch.AddBatch();
    AssertEquals('batch entry queued', 1, Batch.QueuedCount());
    Snap := Batch.QueuedEntry(0);
    AssertTrue('batch uuid reads',
      Snap.Bindings[0].Value.ReadUuid(Back));
    AssertEquals('batch uuid kept', U.ToString(), Back.ToString());
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TS1BindingTests.TestFluentBindChain;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Batch: TBatchStatement;
  S: TSqlFakeSession;
  U: TUuid;
  Back: TUuid;
  I: Int64;
begin
  OpenDirect(Fake, DB);
  try
    U := TUuid.Parse('123e4567-e89b-12d3-a456-426614174000');
    Stmt := DB.Prepare('select :u, :n');
    { Bind is fluent: every call returns the statement. }
    Stmt.Bind(0, U).Bind(1, SqlInt64(7));
    Stmt.Exec();
    S := Fake.LastSession();
    AssertEquals('two chained binds submitted', 2,
      Length(S.LastBindings));
    AssertTrue('chained uuid reads',
      S.LastBindings[0].Value.ReadUuid(Back));
    AssertEquals('chained uuid kept', U.ToString(), Back.ToString());
    AssertTrue('chained int reads',
      S.LastBindings[1].Value.ReadInt64(I));
    AssertEquals('chained int kept', Int64(7), I);
    { AddBatch is fluent too and returns the batch. }
    Batch := DB.PrepareBatch('select :u');
    Batch.Bind(0, U).AddBatch();
    AssertEquals('fluent addbatch queued', 1, Batch.QueuedCount());
    AssertTrue('fluent batch uuid reads',
      Batch.QueuedEntry(0).Bindings[0].Value.ReadUuid(Back));
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TS1BindingTests.TestPositionalAndRepeatedMarkers;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Batch: TBatchStatement;
  S: TSqlFakeSession;
  Tags: TStringArray;
  Ids: TInt64Array;
  Markers: TStringArray;
  Ordered: TSqlValueArray;
  Entries: array of TSqlBinding;
  Snap: TSqlStatementSnapshot;
  V: TSqlValue;
  Got: TStringArray;
  GotIds: TInt64Array;
  G: Int64;
begin
  OpenDirect(Fake, DB);
  try
    SetLength(Tags, 2);
    Tags[0] := 'a';
    Tags[1] := 'b';
    SetLength(Ids, 1);
    Ids[0] := 7;
    Stmt := DB.Prepare('select :tags, :id, :tags');
    Stmt.Bind(0, Tags);
    Stmt.Bind(1, Ids);
    Stmt.Exec();
    S := Fake.LastSession();
    AssertEquals('two bind-order entries', 2, Length(S.LastBindings));
    AssertTrue('first entry positional', S.LastBindings[0].IsPositional);
    AssertEquals('first entry position', 0, S.LastBindings[0].Position);
    Markers := SqlLexMarkers('select :tags, :id, :tags', ColonPrefix);
    AssertEquals('two distinct markers', 2, Length(Markers));
    AssertEquals('first marker', 'tags', Markers[0]);
    AssertEquals('second marker', 'id', Markers[1]);
    SetLength(Entries, 2);
    Entries[0] := SqlPositionalBinding(0, SqlArray(Tags));
    Entries[1] := SqlPositionalBinding(1, SqlArray(Ids));
    Ordered := SqlOrderBinds(Markers, Entries);
    AssertEquals('two slots', 2, Length(Ordered));
    AssertTrue('slot 0 reads tags', Ordered[0].ReadString(Got));
    AssertEquals('tag count', 2, Length(Got));
    AssertEquals('tag kept', 'b', Got[1]);
    AssertTrue('slot 1 reads ids', Ordered[1].ReadInt64(GotIds));
    AssertEquals('id kept', Int64(7), GotIds[0]);
    Batch := DB.PrepareBatch('select :tags, :id, :tags');
    Batch.Bind(0, Tags);
    Batch.Bind(1, Ids);
    Snap := Batch.Snapshot();
    V := Snap.Bindings[1].Value;
    AssertTrue('batch snapshot reads', V.ReadInt64(GotIds));
    AssertEquals('batch id kept', Int64(7), GotIds[0]);
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TS1BindingTests.TestOrderLatestWins;
var
  Markers: TStringArray;
  Entries: array of TSqlBinding;
  Ordered: TSqlValueArray;
  I: Int64;
begin
  SetLength(Markers, 2);
  Markers[0] := 'a';
  Markers[1] := 'b';
  SetLength(Entries, 3);
  Entries[0] := SqlNamedBinding('a', SqlInt64(1));
  Entries[1] := SqlPositionalBinding(0, SqlInt64(2));
  Entries[2] := SqlNamedBinding('b', SqlInt64(3));
  Ordered := SqlOrderBinds(Markers, Entries);
  AssertTrue('slot 0 reads', Ordered[0].ReadInt64(I));
  AssertEquals('position wins over earlier name', Int64(2), I);
  AssertTrue('slot 1 reads', Ordered[1].ReadInt64(I));
  AssertEquals('name fills its slot', Int64(3), I);
  SetLength(Entries, 3);
  Entries[0] := SqlNamedBinding('a', SqlInt64(1));
  Entries[1] := SqlPositionalBinding(1, SqlInt64(9));
  Entries[2] := SqlNamedBinding('b', SqlInt64(8));
  Ordered := SqlOrderBinds(Markers, Entries);
  AssertTrue('slot 1 rereads', Ordered[1].ReadInt64(I));
  AssertEquals('later name wins over position', Int64(8), I);
end;

procedure TS1BindingTests.TestBindValidation;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Raised: Int;
  Bad: TDate;
  NilSrc: IInputStream;
  Raw: TSqlByteArray;
  Src: TS1MemStream;
begin
  OpenDirect(Fake, DB);
  try
    Raised := 0;
    Stmt := DB.Prepare('select :a');
    try
      Stmt.Bind(-1, SqlInt64(1));
    except
      on E: ESqlBindingError do
        Raised := Raised + 1;
    end;
    try
      Stmt.Bind('', SqlInt64(1));
    except
      on E: ESqlBindingError do
        Raised := Raised + 1;
    end;
    try
      Stmt.Bind('a', SqlMissing());
    except
      on E: ESqlBindingError do
        Raised := Raised + 1;
    end;
    try
      Stmt.Bind(-1, ['x']);
    except
      on E: ESqlBindingError do
        Raised := Raised + 1;
    end;
    Bad.Year := 2026;
    Bad.Month := 13;
    Bad.Day := 1;
    try
      Stmt.Bind('a', Bad);
    except
      on E: ESqlBindingError do
        Raised := Raised + 1;
    end;
    NilSrc := nil;
    try
      Stmt.Bind('a', NilSrc);
    except
      on E: ESqlBindingError do
        Raised := Raised + 1;
    end;
    SetLength(Raw, 2);
    Raw[0] := 255;
    Raw[1] := 254;
    Src := TS1MemStream.Create(Raw);
    try
      Stmt.BindTextStream('a', Src);
    except
      on E: ESqlBindingError do
        Raised := Raised + 1;
    end;
    AssertEquals('all seven rejections raise', 7, Raised);
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TS1BindingTests.TestReplaceKeepsOrderAndAtomicity;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Snap: TSqlStatementSnapshot;
  I: Int64;
  Raised: Boolean;
  Raw: TSqlByteArray;
  Src: TS1MemStream;
begin
  OpenDirect(Fake, DB);
  try
    Stmt := DB.Prepare('select :x, :y');
    Stmt.Bind('x', Int64(1));
    Stmt.Bind('y', Int64(2));
    Stmt.Bind('x', Int64(3));
    Snap := Stmt.Snapshot();
    AssertEquals('two slots after replace', 2, Length(Snap.Bindings));
    AssertEquals('order kept', 'x', Snap.Bindings[0].Name);
    AssertTrue('latest wins', Snap.Bindings[0].Value.ReadInt64(I));
    AssertEquals('replaced value', Int64(3), I);
    SetLength(Raw, 2);
    Raw[0] := 255;
    Raw[1] := 254;
    Src := TS1MemStream.Create(Raw);
    Raised := False;
    try
      Stmt.BindTextStream('x', Src);
    except
      on E: ESqlBindingError do
        Raised := True;
    end;
    AssertTrue('bad stream raises', Raised);
    Snap := Stmt.Snapshot();
    AssertEquals('slot count intact', 2, Length(Snap.Bindings));
    AssertTrue('prior value kept', Snap.Bindings[0].Value.ReadInt64(I));
    AssertEquals('prior value is 3', Int64(3), I);
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TS1BindingTests.TestSourceMutationIsolation;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Snap: TSqlStatementSnapshot;
  Tags: TStringArray;
  Got: TStringArray;
  B: TSqlByteArray;
  Src: TS1MemStream;
  V: TSqlValue;
  N: Int;
  Buf: array of Byte;
  R: IInputStream;
  Obj: TJSONObject;
  S: string;
  Ins: TInstant;
  Off, Back: TTimeZoneOffset;
  Has: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Stmt := DB.Prepare('select :a, :b, :c, :d');
    SetLength(Tags, 2);
    Tags[0] := 'a';
    Tags[1] := 'b';
    Stmt.Bind('a', Tags);
    Tags[0] := 'zz';
    SetLength(B, 3);
    B[0] := 1;
    B[1] := 2;
    B[2] := 3;
    Src := TS1MemStream.Create(B);
    Stmt.Bind('b', Src);
    Src.Close();
    B[0] := 9;
    Obj := TJSONObject.Create();
    Obj.Add('id', Int64(7));
    Stmt.Bind('c', Obj);
    Obj.Add('extra', True);
    Ins.Nanoseconds := 100;
    Off.TotalSeconds := 3600;
    Stmt.Bind('d', Ins, Off);
    Snap := Stmt.Snapshot();
    AssertEquals('four bindings', 4, Length(Snap.Bindings));
    AssertTrue('array reads', Snap.Bindings[0].Value.ReadString(Got));
    AssertEquals('array isolated', 'a', Got[0]);
    V := Snap.Bindings[1].Value;
    AssertEquals('stream bytes kept', Int64(3), V.PayloadSize());
    AssertTrue('stream reads', V.ReadStream(R));
    SetLength(Buf, 8);
    N := R.Read(@Buf[0], 8);
    AssertEquals('three bytes', 3, N);
    AssertTrue('first byte kept', Buf[0] = 1);
    AssertTrue('json reads as text', Snap.Bindings[2].Value.ReadString(S));
    AssertTrue('mutation did not leak', Pos('extra', S) < 0);
    Has := Snap.Bindings[3].Value.ReadOriginalOffset(Back);
    AssertTrue('offset present', Has);
    AssertEquals('offset kept', 3600, Back.TotalSeconds);
    Obj.Free();
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TS1BindingTests.TestAddBatchSnapshotClear;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Batch: TBatchStatement;
  E0, E1: TSqlStatementSnapshot;
  Ins: TInstant;
  Off, Back: TTimeZoneOffset;
  S: string;
  Detached: TSqlStatementSnapshotArray;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Batch := DB.PrepareBatch('update t set v=:v, w=:w');
    Ins.Nanoseconds := 1;
    Batch.Bind('v', Ins);
    Batch.Bind('w', 'a');
    Batch.AddBatch();
    AssertEquals('one entry queued', 1, Batch.QueuedCount());
    AssertEquals('bindings cleared', 0, Length(Batch.Snapshot().Bindings));
    Ins.Nanoseconds := 2;
    Off.TotalSeconds := 0;
    Batch.Bind('v', Ins, Off);
    Batch.Bind('w', 'b');
    Batch.AddBatch();
    AssertEquals('two entries queued', 2, Batch.QueuedCount());
    E0 := Batch.QueuedEntry(0);
    E1 := Batch.QueuedEntry(1);
    AssertFalse('first entry has no offset',
      E0.Bindings[0].Value.ReadOriginalOffset(Back));
    AssertTrue('second entry has offset',
      E1.Bindings[0].Value.ReadOriginalOffset(Back));
    AssertEquals('zero offset is present', 0, Back.TotalSeconds);
    AssertTrue('first w kept', E0.Bindings[1].Value.ReadString(S));
    AssertEquals('first w is a', 'a', S);
    AssertTrue('second w kept', E1.Bindings[1].Value.ReadString(S));
    AssertEquals('second w is b', 'b', S);
    Detached := Batch.DetachQueue();
    AssertEquals('detach returns two', 2, Length(Detached));
    AssertEquals('detach clears', 0, Batch.QueuedCount());
    Raised := False;
    try
      Batch.QueuedEntry(0);
    except
      on E: ESqlStateError do
        Raised := True;
    end;
    AssertTrue('empty queue rejects index', Raised);
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TS1BindingTests.TestOneShotDuplicateNames;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Params: array of TSqlParam;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    SetLength(Params, 2);
    Params[0] := SqlParam('id', SqlInt64(1));
    Params[1] := SqlParam('id', SqlInt64(2));
    Raised := False;
    try
      DB.Exec('update t set a = :id', Params, SqlNoDeadline());
    except
      on E: ESqlBindingError do
        Raised := True;
    end;
    AssertTrue('duplicate one-shot names raise', Raised);
    AssertEquals('zero binds submitted', 0, Fake.KindCount(fckBind));
    AssertEquals('zero execs submitted', 0, Fake.KindCount(fckExec));
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TS1BindingTests.TestMissingAndExtraBinds;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Raised: Int;
begin
  OpenDirect(Fake, DB);
  try
    Raised := 0;
    Stmt := DB.Prepare('select :a, :b');
    Stmt.Bind('a', Int64(1));
    try
      Stmt.Exec();
    except
      on E: ESqlBindingError do
        Raised := Raised + 1;
    end;
    AssertEquals('zero binds on missing', 0, Fake.KindCount(fckBind));
    Stmt.Bind('zzz', Int64(2));
    try
      Stmt.Exec();
    except
      on E: ESqlBindingError do
        Raised := Raised + 1;
    end;
    Stmt := DB.Prepare('select :a, :b');
    Stmt.Bind(2, SqlInt64(1));
    try
      Stmt.Exec();
    except
      on E: ESqlBindingError do
        Raised := Raised + 1;
    end;
    AssertEquals('missing, extra and range raise', 3, Raised);
    AssertEquals('zero execs submitted', 0, Fake.KindCount(fckExec));
    AssertEquals('zero checks submitted', 0, Fake.KindCount(fckCheckTx));
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TS1BindingTests.TestLexMarkers;
var
  M: TStringArray;
begin
  M := SqlLexMarkers('select '':x'', :x::integer /* :ignored */',
    ColonPrefix);
  AssertEquals('one marker past literal, cast and comment', 1, Length(M));
  AssertEquals('marker name', 'x', M[0]);
  M := SqlLexMarkers('select `$x`, [x], :ok -- :nope', ColonPrefix);
  AssertEquals('quoted and comment markers skipped', 1, Length(M));
  AssertEquals('plain marker kept', 'ok', M[0]);
  M := SqlLexMarkers('select $tag$ :x $tag$, $1', ColonPrefix);
  AssertEquals('dollar quote hides marker', 0, Length(M));
  AssertTrue('dollar digit is native',
    SqlHasNativeMarkers('select $1', ColonPrefix));
  AssertFalse('no natives here',
    SqlHasNativeMarkers('select :x::integer', ColonPrefix));
  M := SqlLexMarkers('select data @> @filter, @@ROWCOUNT, @id', AtPrefix);
  AssertEquals('two at markers', 2, Length(M));
  AssertEquals('operator skipped', 'filter', M[0]);
  AssertEquals('id kept', 'id', M[1]);
  M := SqlLexMarkers('select {{id}}, {{ x}}', Mustash);
  AssertEquals('spaced mustache is literal', 1, Length(M));
  AssertEquals('tight mustache kept', 'id', M[0]);
  M := SqlLexMarkers('select :a, :b, :a', ColonPrefix);
  AssertEquals('repeated marker once', 2, Length(M));
  AssertEquals('first occurrence order', 'a', M[0]);
  AssertEquals('second marker', 'b', M[1]);
end;

{ TX1ExecutionTests }

procedure TX1ExecutionTests.TestDirectConnectPatternCapture;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Snap: TSqlStatementSnapshot;
  S: TSqlFakeSession;
begin
  OpenDirect(Fake, DB);
  try
    AssertTrue('default is colon prefix',
      DB.NamedVariablePattern = ColonPrefix);
    Stmt := DB.Prepare('select :a');
    Snap := Stmt.Snapshot();
    AssertTrue('prepare captures default', Snap.Pattern = ColonPrefix);
    DB.NamedVariablePattern := AtPrefix;
    AssertTrue('override sticks', DB.NamedVariablePattern = AtPrefix);
    Stmt := DB.Prepare('select @b');
    Snap := Stmt.Snapshot();
    AssertTrue('prepare captures override', Snap.Pattern = AtPrefix);
    Stmt.Bind('b', Int64(1));
    Stmt.Exec();
    S := Fake.LastSession();
    AssertTrue('execution sends captured pattern',
      S.LastBindPattern = AtPrefix);
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TX1ExecutionTests.TestExecCounts;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Res: TSqlCommandResult;
  S: TSqlFakeSession;
  P1: TSqlParamArray;
  Got: string;
begin
  OpenDirect(Fake, DB);
  try
    S := Fake.LastSession();
    S.RowsAffected := 5;
    S.UnknownCount := False;
    Res := DB.Exec('update t set a = 1', ZeroParams(), SqlNoDeadline());
    AssertTrue('known count flagged', Res.HasRowsAffected);
    AssertEquals('count carried', Int64(5), Res.RowsAffected);
    S.UnknownCount := True;
    Res := DB.Exec('update t set a = 2', ZeroParams(), SqlNoDeadline());
    AssertFalse('unknown count distinct from zero', Res.HasRowsAffected);
    SetLength(P1, 2);
    P1[0] := SqlParam('a', SqlText('x'));
    P1[1] := SqlParam('b', SqlNull(skInt64));
    Res := DB.Exec('update t set a = :a, b = :b', P1, SqlNoDeadline());
    AssertEquals('one-shot binds sent', 2, Length(S.LastBindings));
    AssertEquals('one-shot name kept', 'a', S.LastBindings[0].Name);
    AssertTrue('one-shot null kept', S.LastBindings[1].Value.IsNull);
    AssertTrue('one-shot null hint kept',
      S.LastBindings[1].Value.SqlKind = skInt64);
    AssertTrue('one-shot text reads',
      S.LastBindings[0].Value.ReadString(Got));
    AssertEquals('one-shot text kept', 'x', Got);
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TX1ExecutionTests.TestMissingBindsZeroSubmissions;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Stmt := DB.Prepare('select :a, :b');
    Raised := False;
    try
      Stmt.Exec();
    except
      on E: ESqlBindingError do
        Raised := True;
    end;
    AssertTrue('missing binds raise before send', Raised);
    AssertEquals('zero binds', 0, Fake.KindCount(fckBind));
    AssertEquals('zero checks', 0, Fake.KindCount(fckCheckTx));
    AssertEquals('zero execs', 0, Fake.KindCount(fckExec));
    AssertEquals('zero cursors', 0, Fake.KindCount(fckOpenCursor));
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TX1ExecutionTests.TestDialectValidation;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Rows: TSqlRowSet;
  Raised: Int;
  Res: TSqlCommandResult;
begin
  OpenDirect(Fake, DB);
  try
    Raised := 0;
    try
      DB.Exec('BEGIN', ZeroParams(), SqlNoDeadline());
    except
      on E: ESqlBindingError do
        Raised := Raised + 1;
    end;
    try
      DB.Exec('COMMIT', ZeroParams(), SqlNoDeadline());
    except
      on E: ESqlBindingError do
        Raised := Raised + 1;
    end;
    try
      Rows := DB.Query('ROLLBACK', ZeroParams(), SqlNoDeadline());
      Rows.Free();
    except
      on E: ESqlBindingError do
        Raised := Raised + 1;
    end;
    Stmt := DB.Prepare('SAVEPOINT sp1');
    try
      Stmt.Exec();
    except
      on E: ESqlBindingError do
        Raised := Raised + 1;
    end;
    AssertEquals('four tx-control forms raise', 4, Raised);
    AssertEquals('zero execs submitted', 0, Fake.KindCount(fckExec));
    AssertEquals('zero cursors submitted', 0, Fake.KindCount(fckOpenCursor));
    AssertEquals('zero binds submitted', 0, Fake.KindCount(fckBind));
    Res := DB.Exec('select 1', ZeroParams(), SqlNoDeadline());
    AssertEquals('session still usable', 1, Fake.KindCount(fckExec));
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TX1ExecutionTests.TestLiteralAndCommentWordsPass;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Res: TSqlCommandResult;
  Rows: TSqlRowSet;
begin
  { Core preflight ignores transaction words inside literals, quoted
    identifiers and comments. The fake driver's own crude substring
    check cannot see that distinction, so driver-level submission uses
    words the fake does not screen (release/abort) plus a CASE..END. }
  SqlCheckUserSql('select ''commit'', x from t where note = ''rollback''');
  SqlCheckUserSql('select 1 /* begin savepoint */');
  SqlCheckUserSql('select "commit" from t');
  OpenDirect(Fake, DB);
  try
    Res := DB.Exec(
      'update t set note = ''release'' where id = 1 /* abort */',
      ZeroParams(), SqlNoDeadline());
    AssertEquals('literal and comment words pass', 1,
      Fake.KindCount(fckExec));
    Rows := DB.Query(
      'select case when a = 1 then 0 else 1 end from t',
      ZeroParams(), SqlNoDeadline());
    try
      AssertEquals('case-end passes', 1, Fake.KindCount(fckOpenCursor));
    finally
      Rows.Close();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TX1ExecutionTests.TestNativeAmbiguity;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Raised: Boolean;
  Res: TSqlCommandResult;
begin
  OpenDirect(Fake, DB);
  try
    Stmt := DB.Prepare('select :a, $1');
    Stmt.Bind('a', Int64(1));
    Raised := False;
    try
      Stmt.Exec();
    except
      on E: ESqlBindingError do
        Raised := True;
    end;
    AssertTrue('mixed markers raise', Raised);
    AssertEquals('zero binds on ambiguity', 0, Fake.KindCount(fckBind));
    Res := DB.Exec('select $1', ZeroParams(), SqlNoDeadline());
    AssertEquals('pure native passes through', 1, Fake.KindCount(fckExec));
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TX1ExecutionTests.TestQueryLifecycle;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  Rows: TSqlRowSet;
  Row: TSqlRow;
  Value: TSqlValue;
  RowCount, ValueCount: Int;
  I: Int64;
  Raised: Boolean;
  Res: TSqlCommandResult;
  Second: TSqlRowEnumerator;
begin
  OpenDirect(Fake, DB);
  try
    Fake.CursorColumns := FakeTwoColumns();
    Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
    Stmt := DB.Prepare('select id, total from t order by id');
    Rows := Stmt.Query();
    AssertEquals('columns before fetch', 2, Length(Rows.Columns));
    AssertEquals('column count matches', 2, Rows.ColumnCount());
    AssertEquals('first label', 'id', Rows.Column(0).Name);
    AssertEquals('descriptor matches', 'id', Rows.Columns[0].Name);
    Stmt.Free();
    RowCount := 0;
    ValueCount := 0;
    for Row in Rows do
    begin
      RowCount := RowCount + 1;
      AssertEquals('row width matches', 2, Row.ColumnCount);
      for Value in Row do
        ValueCount := ValueCount + 1;
      AssertTrue('id reads', Row[0].ReadInt64(I));
      AssertEquals('id value', Int64(RowCount), I);
    end;
    AssertEquals('two rows visited', 2, RowCount);
    AssertEquals('four cells visited', 4, ValueCount);
    Row := nil;
    Raised := False;
    try
      Second := Rows.GetEnumerator();
    except
      on E: ESqlStateError do
        Raised := True;
    end;
    AssertTrue('second enumerator raises', Raised);
    Rows.Close();
    Rows.Close();
    Res := DB.Exec('select 1', ZeroParams(), SqlNoDeadline());
    AssertEquals('connection reusable after rows', 1,
      Fake.KindCount(fckExec));
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TX1ExecutionTests.TestEmptySelect;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Cols: TSqlColumnArray;
  Rows: TSqlRowSet;
  Row: TSqlRow;
  RowCount: Int;
  Empty: TSqlFakeRows;
begin
  OpenDirect(Fake, DB);
  try
    Cols := FakeTwoColumns();
    Fake.CursorColumns := Cols;
    SetLength(Empty, 0);
    Fake.CursorRows := Empty;
    Rows := DB.Query('select id, total from t where 1 = 0',
      ZeroParams(), SqlNoDeadline());
    try
      AssertEquals('columns without rows', 2, Rows.ColumnCount());
      AssertEquals('descriptors present', 2, Length(Rows.Columns));
      AssertEquals('second label', 'total', Rows.Column(1).Name);
      RowCount := 0;
      for Row in Rows do
        RowCount := RowCount + 1;
      AssertEquals('zero iterations', 0, RowCount);
    finally
      Rows.Close();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TX1ExecutionTests.TestLateFetchError;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  S: TSqlFakeSession;
  Rows: TSqlRowSet;
  Row: TSqlRow;
  RowCount: Int;
  Raised: Boolean;
  Res: TSqlCommandResult;
begin
  OpenDirect(Fake, DB);
  try
    Fake.CursorColumns := FakeTwoColumns();
    Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
    S := Fake.LastSession();
    S.FailFetchAt := 1;
    S.FailFetchError := FakeError('XX000', 'boom', sdUsable);
    Rows := DB.Query('select id, total from t', ZeroParams(),
      SqlNoDeadline());
    try
      RowCount := 0;
      Raised := False;
      try
        for Row in Rows do
          RowCount := RowCount + 1;
      except
        on E: ESqlError do
          Raised := True;
      end;
      AssertTrue('late fetch error surfaces', Raised);
      AssertEquals('one row before failure', 1, RowCount);
    finally
      Rows.Close();
    end;
    Res := DB.Exec('select 1', ZeroParams(), SqlNoDeadline());
    AssertEquals('session usable after fetch error', 1,
      Fake.KindCount(fckExec));
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TX1ExecutionTests.TestCloseParentWithLiveRows;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Rows: TSqlRowSet;
  Row: TSqlRow;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    Fake.CursorColumns := FakeTwoColumns();
    Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
    Rows := DB.Query('select id, total from t', ZeroParams(),
      SqlNoDeadline());
    try
      DB.Close();
      Raised := False;
      try
        for Row in Rows do
        begin
        end;
      except
        on E: ESqlStateError do
          Raised := True;
      end;
      AssertTrue('live rows fail after close', Raised);
    finally
      Rows.Close();
    end;
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TX1ExecutionTests.TestBusyConnection;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Rows: TSqlRowSet;
  Raised: Boolean;
  Res: TSqlCommandResult;
begin
  OpenDirect(Fake, DB);
  try
    Fake.CursorColumns := FakeTwoColumns();
    Fake.CursorRows := FakeTwoRows(Fake.CursorColumns);
    Rows := DB.Query('select id, total from t', ZeroParams(),
      SqlNoDeadline());
    try
      Raised := False;
      try
        Res := DB.Exec('select 1', ZeroParams(), SqlNoDeadline());
      except
        on E: ESqlStateError do
          Raised := True;
      end;
      AssertTrue('exec while rows open raises', Raised);
      Raised := False;
      try
        Rows := DB.Query('select 1', ZeroParams(), SqlNoDeadline());
      except
        on E: ESqlStateError do
          Raised := True;
      end;
      AssertTrue('second query while rows open raises', Raised);
    finally
      Rows.Close();
    end;
    Res := DB.Exec('select 1', ZeroParams(), SqlNoDeadline());
    AssertEquals('idle again after close', 1, Fake.KindCount(fckExec));
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TX1ExecutionTests.TestAtPrefixEndToEnd;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  S: TSqlFakeSession;
begin
  OpenDirect(Fake, DB);
  try
    DB.NamedVariablePattern := AtPrefix;
    Stmt := DB.Prepare('select a from t where x = @id and y @> @filter');
    Stmt.Bind('id', Int64(3));
    Stmt.Bind('filter', 'g');
    Stmt.Exec();
    S := Fake.LastSession();
    AssertTrue('at pattern sent', S.LastBindPattern = AtPrefix);
    AssertEquals('two binds sent', 2, Length(S.LastBindings));
    AssertEquals('operator skipped', 'filter', S.LastBindings[1].Name);
  finally
    CloseDirect(Fake, DB);
  end;
end;

procedure TX1ExecutionTests.TestMustacheEndToEnd;
var
  Fake: TSqlFakeConnector;
  DB: TSqlConnection;
  Stmt: TSqlStatement;
  S: TSqlFakeSession;
  Raised: Boolean;
begin
  OpenDirect(Fake, DB);
  try
    DB.NamedVariablePattern := Mustash;
    Stmt := DB.Prepare('select {{id}}');
    Stmt.Bind('id', Int64(3));
    Stmt.Exec();
    S := Fake.LastSession();
    AssertTrue('mustache pattern sent', S.LastBindPattern = Mustash);
    AssertEquals('one bind sent', 1, Length(S.LastBindings));
    Stmt := DB.Prepare('select {{ x}}');
    Raised := False;
    try
      Stmt.Bind('x', Int64(1));
      Stmt.Exec();
    except
      on E: ESqlBindingError do
        Raised := True;
    end;
    AssertTrue('spaced mustache is literal, bind is extra', Raised);
  finally
    CloseDirect(Fake, DB);
  end;
end;

initialization
  RegisterTest(TS1BindingTests);
  RegisterTest(TX1ExecutionTests);

end.
