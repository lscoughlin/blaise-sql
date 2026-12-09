{
  blaise-sql R2 tests: cursor-backed row sets.

  Covers Columns before the first fetch (including zero-row queries),
  single-use iteration, owned row snapshots under driver fetch-buffer
  reuse, binary reader survival across fetches, Close and lease reuse,
  retained rows after Close and reuse, second-enumerator rejection,
  late fetch/finish errors with retirement, early Close preserving the
  caller's exception, BREAK handling and parent-close revocation.
}

unit Sql.R2.Tests;

interface

uses
  blaise.testing, Sql.Client, Sql.Core, Sql.Driver, Sql.Leases, Sql.RowSets,
  Sql.Rows, Sql.Test.Driver, Sql.Types, Streams, SysUtils;

type
  TR2RowSetTests = class(TTestCase)
  published
    procedure TestColumnsBeforeFetch;
    procedure TestEmptyResult;
    procedure TestBufferReuseSurvival;
    procedure TestRetainedRowAfterCloseAndReuse;
    procedure TestSecondEnumeratorRaises;
    procedure TestLateFetchErrorRetires;
    procedure TestFailingFinishRetires;
    procedure TestEarlyClosePreservesCallerException;
    procedure TestBreakThenCloseReuses;
    procedure TestCurrentPositionErrors;
    procedure TestParentCloseRevokesStream;
  end;

implementation

type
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

{ Fetch cursor that reuses one buffer slot per column. Each Fetch
  overwrites the same two slots, so a lazy row set would observe row 1
  change under it once row 2 arrives. }
type
  TReuseCursor = class(TSqlDriverCursor)
  private
    FColumns: TSqlColumnArray;
    FBuf: array of TSqlValue;
    FRaw: array of Byte;
    FCalls: Int;
    FMaxRows: Int;
    FFinished: Boolean;
    FFailFinish: Boolean;
  public
    constructor Create(const AColumns: TSqlColumnArray; AMaxRows: Int);
    property FailFinish: Boolean write FFailFinish;
    function ColumnCount: Int; override;
    function Column(AIndex: Int): TSqlColumn; override;
    function Fetch(const AOp: TSqlOperation): Boolean; override;
    function Value(AIndex: Int): TSqlValue; override;
    procedure Finish(const AOp: TSqlOperation); override;
  end;

constructor TReuseCursor.Create(const AColumns: TSqlColumnArray;
  AMaxRows: Int);
var
  I: Int;
begin
  inherited Create();
  SetLength(FColumns, Length(AColumns));
  for I := 0 to High(AColumns) do
    FColumns[I] := AColumns[I];
  SetLength(FBuf, Length(AColumns));
  SetLength(FRaw, 3);
  FCalls := 0;
  FMaxRows := AMaxRows;
  FFinished := False;
  FFailFinish := False;
end;

function TReuseCursor.ColumnCount: Int;
begin
  Result := Length(FColumns);
end;

function TReuseCursor.Column(AIndex: Int): TSqlColumn;
begin
  Result := FColumns[AIndex];
end;

function TReuseCursor.Fetch(const AOp: TSqlOperation): Boolean;
begin
  if FFinished then
  begin
    Result := False;
    Exit;
  end;
  FCalls := FCalls + 1;
  if FCalls > FMaxRows then
  begin
    FFinished := True;
    Result := False;
    Exit;
  end;
  FRaw[0] := Byte(FCalls);
  FRaw[1] := Byte(FCalls + 10);
  FRaw[2] := Byte(FCalls + 20);
  FBuf[0] := SqlCell(FColumns[0], SqlInt64(FCalls));
  FBuf[1] := SqlCell(FColumns[1], SqlBytes(FRaw));
  Result := True;
end;

function TReuseCursor.Value(AIndex: Int): TSqlValue;
begin
  if (FCalls < 1) or (FCalls > FMaxRows) then
    raise ESqlStateError.Create('Cursor is not positioned on a row',
      'r2-test', 'value', '', 0, sdUsable);
  Result := FBuf[AIndex];
end;

procedure TReuseCursor.Finish(const AOp: TSqlOperation);
begin
  if FFailFinish then
    raise ESqlError.Create('finish blew up', 'r2-test', 'finish',
      '', 0, sdRetire);
  FFinished := True;
end;

function ReuseColumns: TSqlColumnArray;
begin
  SetLength(Result, 2);
  Result[0] := SqlColumn('id', 0, skInt64);
  Result[1] := SqlColumn('raw', 1, skBinary);
end;

function EmptyCmd(const ASql: string): TSqlBoundCommand;
begin
  Result.Sql := ASql;
  Result.Pattern := ColonPrefix;
  SetLength(Result.Binds, 0);
end;

function FakeSetup(out Conn: TSqlFakeConnector; out Owner: TSqlOwner;
  out C: TSqlCheckout; out S: TSqlFakeSession): TSqlDriverCursor;
begin
  Conn := TSqlFakeConnector.Create(nil);
  Conn.CursorColumns := FakeTwoColumns();
  Conn.CursorRows := FakeTwoRows(Conn.CursorColumns);
  Owner := TSqlOwner.Create(NextOwnerId());
  S := TSqlFakeSession(Conn.Open(SqlNoDeadline()));
  C := TSqlCheckout.Create(S, Owner, 1);
  Result := S.OpenCursor(EmptyCmd('select id, total'), SqlNoDeadline());
end;

function ReuseSetup(AMaxRows: Int; out Conn: TSqlFakeConnector;
  out Owner: TSqlOwner; out C: TSqlCheckout;
  out S: TSqlFakeSession): TReuseCursor;
begin
  Conn := TSqlFakeConnector.Create(nil);
  Owner := TSqlOwner.Create(NextOwnerId());
  S := TSqlFakeSession(Conn.Open(SqlNoDeadline()));
  C := TSqlCheckout.Create(S, Owner, 1);
  Result := TReuseCursor.Create(ReuseColumns(), AMaxRows);
end;

procedure TR2RowSetTests.TestColumnsBeforeFetch;
var
  Conn: TSqlFakeConnector;
  Owner: TSqlOwner;
  C: TSqlCheckout;
  S: TSqlFakeSession;
  Cur: TSqlDriverCursor;
  Rows: TSqlRowSet;
  Cols: TSqlColumnArray;
  I: Int;
  Row: TSqlRow;
  Count: Int;
begin
  Cur := FakeSetup(Conn, Owner, C, S);
  try
    Rows := NewSqlRowSet(C, Cur, Conn.CursorColumns, SqlNoDeadline());
    try
      Cols := Rows.Columns;
      AssertEquals('descriptor count', 2, Length(Cols));
      AssertEquals('count agrees', Rows.ColumnCount(), Length(Cols));
      for I := 0 to 1 do
      begin
        AssertEquals('label agrees', Cols[I].Name, Rows.Column(I).Name);
        AssertEquals('ordinal agrees', Cols[I].Ordinal,
          Rows.Column(I).Ordinal);
        AssertTrue('kind agrees',
          Cols[I].SqlKind = Rows.Column(I).SqlKind);
      end;
      AssertEquals('first label', 'id', Rows.Column(0).Name);
      AssertTrue('first kind', Rows.Column(0).SqlKind = skInt64);
      Count := 0;
      for Row in Rows do
      begin
        Count := Count + 1;
      end;
      AssertEquals('two rows streamed', 2, Count);
      AssertTrue('eof returned checkout', C.State = lsReleased);
      AssertTrue('reset for reuse', Conn.KindCount(fckReset) = 1);
      AssertTrue('terminal finish logged', Conn.KindCount(fckFinish) = 1);
    finally
      Rows.Free();
    end;
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TR2RowSetTests.TestEmptyResult;
var
  Conn: TSqlFakeConnector;
  Owner: TSqlOwner;
  C: TSqlCheckout;
  S: TSqlFakeSession;
  Cur: TReuseCursor;
  Rows: TSqlRowSet;
  E: TSqlRowEnumerator;
begin
  Cur := ReuseSetup(0, Conn, Owner, C, S);
  try
    Rows := NewSqlRowSet(C, Cur, ReuseColumns(), SqlNoDeadline());
    try
      AssertEquals('empty count', 2, Rows.ColumnCount());
      AssertEquals('empty columns', 2, Length(Rows.Columns));
      AssertEquals('descriptor label', 'id', Rows.Column(0).Name);
      AssertEquals('second label', 'raw', Rows.Column(1).Name);
      E := Rows.GetEnumerator();
      try
        AssertFalse('empty set exhausts', E.MoveNext());
      finally
        E.Free();
      end;
      AssertTrue('eof released checkout', C.State = lsReleased);
      AssertTrue('no session discarded', Conn.KindCount(fckDiscard) = 0);
    finally
      Rows.Free();
    end;
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TR2RowSetTests.TestBufferReuseSurvival;
var
  Conn: TSqlFakeConnector;
  Owner: TSqlOwner;
  C, C2: TSqlCheckout;
  S: TSqlFakeSession;
  Cur: TReuseCursor;
  Rows: TSqlRowSet;
  E: TSqlRowEnumerator;
  R1, R2: TSqlRow;
  S1, S2: IInputStream;
  B1, B2: TByteArray;
  I: Int;
  Id: Int64;
begin
  Cur := ReuseSetup(2, Conn, Owner, C, S);
  try
    Rows := NewSqlRowSet(C, Cur, ReuseColumns(), SqlNoDeadline());
    try
      E := Rows.GetEnumerator();
      try
        AssertTrue('row 1 arrives', E.MoveNext());
        R1 := E.GetCurrent();
        AssertTrue('reader one opens', R1.ReadStream(1, S1));
        AssertTrue('reader two opens', R1.ReadStream('raw', S2));
        AssertTrue('row 2 arrives', E.MoveNext());
        R2 := E.GetCurrent();
        AssertTrue('row 2 id', R2.ReadInt64(0, Id));
        AssertEquals('row 2 second', Int64(2), Id);
        AssertFalse('eof after row 2', E.MoveNext());
        AssertTrue('eof released checkout', C.State = lsReleased);
        AssertTrue('row 1 intact', R1.ReadInt64('id', Id));
        AssertEquals('row 1 id kept', Int64(1), Id);
        B1 := DrainBytes(S1);
        S1.Close();
        B2 := DrainBytes(S2);
        S2.Close();
        AssertEquals('reader one length', 3, Length(B1));
        AssertEquals('reader two length', 3, Length(B2));
        for I := 0 to 2 do
        begin
          AssertTrue('reader one byte kept',
            B1[I] = Byte(I * 10 + 1));
          AssertTrue('reader two byte kept',
            B2[I] = Byte(I * 10 + 1));
        end;
      finally
        E.Free();
      end;
      C2 := TSqlCheckout.Create(S, Owner, 2);
      try
        AssertTrue('reused lease live', C2.State = lsActive);
        AssertTrue('retained row survives reuse',
          R1.ReadInt64(0, Id));
        AssertEquals('retained value kept', Int64(1), Id);
      finally
        C2.Free();
      end;
    finally
      Rows.Free();
    end;
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TR2RowSetTests.TestRetainedRowAfterCloseAndReuse;
var
  Conn: TSqlFakeConnector;
  Owner: TSqlOwner;
  C, C2: TSqlCheckout;
  S: TSqlFakeSession;
  Cur: TReuseCursor;
  Rows: TSqlRowSet;
  E: TSqlRowEnumerator;
  R1: TSqlRow;
  Value: TSqlValue;
  Count: Int;
  Id: Int64;
begin
  Cur := ReuseSetup(2, Conn, Owner, C, S);
  try
    Rows := NewSqlRowSet(C, Cur, ReuseColumns(), SqlNoDeadline());
    try
      E := Rows.GetEnumerator();
      try
        AssertTrue('row 1 arrives', E.MoveNext());
        R1 := E.GetCurrent();
      finally
        E.Free();
      end;
      Rows.Close();
      AssertTrue('close released checkout', C.State = lsReleased);
      AssertTrue('reset for reuse', Conn.KindCount(fckReset) = 1);
      C2 := TSqlCheckout.Create(S, Owner, 2);
      try
        Count := 0;
        for Value in R1 do
        begin
          Count := Count + 1;
        end;
        AssertEquals('retained row re-enumerated', 2, Count);
        AssertTrue('retained cell reads', R1.ReadInt64('id', Id));
        AssertEquals('retained value kept', Int64(1), Id);
      finally
        C2.Free();
      end;
    finally
      Rows.Free();
    end;
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TR2RowSetTests.TestSecondEnumeratorRaises;
var
  Conn: TSqlFakeConnector;
  Owner: TSqlOwner;
  C: TSqlCheckout;
  S: TSqlFakeSession;
  Cur: TReuseCursor;
  Rows: TSqlRowSet;
  E1: TSqlRowEnumerator;
  Raised: Int;
begin
  Cur := ReuseSetup(2, Conn, Owner, C, S);
  try
    Rows := NewSqlRowSet(C, Cur, ReuseColumns(), SqlNoDeadline());
    try
      E1 := Rows.GetEnumerator();
      try
        Raised := 0;
        try
          Rows.GetEnumerator();
        except
          on Ex: ESqlStateError do
            Raised := Raised + 1;
        end;
        AssertEquals('second enumerator rejected', 1, Raised);
        while E1.MoveNext() do
        begin
        end;
        try
          Rows.GetEnumerator();
        except
          on Ex: ESqlStateError do
            Raised := Raised + 1;
        end;
        AssertEquals('no enumerator after use', 2, Raised);
      finally
        E1.Free();
      end;
    finally
      Rows.Free();
    end;
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TR2RowSetTests.TestLateFetchErrorRetires;
var
  Conn: TSqlFakeConnector;
  Owner: TSqlOwner;
  C: TSqlCheckout;
  S: TSqlFakeSession;
  Cur: TSqlDriverCursor;
  Rows: TSqlRowSet;
  E: TSqlRowEnumerator;
  Msg: string;
  Raised: Int;
begin
  Cur := FakeSetup(Conn, Owner, C, S);
  try
    S.FailFetchAt := 1;
    S.FailFetchError := FakeError('XX000', 'late failure', sdRetire);
    Rows := NewSqlRowSet(C, Cur, Conn.CursorColumns, SqlNoDeadline());
    try
      E := Rows.GetEnumerator();
      try
        AssertTrue('row 0 arrives', E.MoveNext());
        Msg := '';
        Raised := 0;
        try
          E.MoveNext();
        except
          on Ex: ESqlError do
          begin
            Raised := Raised + 1;
            Msg := Ex.Message;
          end;
        end;
        AssertEquals('late error surfaces', 1, Raised);
        AssertEquals('original error kept', 'late failure', Msg);
        AssertTrue('poisoned checkout retires', C.State = lsRetired);
        AssertTrue('retire disposition', C.Disposition = sdRetire);
        AssertTrue('session discarded', Conn.KindCount(fckDiscard) = 1);
        AssertFalse('stream is done', E.MoveNext());
      finally
        E.Free();
      end;
    finally
      Rows.Free();
    end;
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TR2RowSetTests.TestFailingFinishRetires;
var
  Conn: TSqlFakeConnector;
  Owner: TSqlOwner;
  C: TSqlCheckout;
  S: TSqlFakeSession;
  Cur: TReuseCursor;
  Rows: TSqlRowSet;
  E: TSqlRowEnumerator;
  Msg: string;
  Raised: Int;
begin
  Cur := ReuseSetup(1, Conn, Owner, C, S);
  try
    Cur.FailFinish := True;
    Rows := NewSqlRowSet(C, Cur, ReuseColumns(), SqlNoDeadline());
    try
      E := Rows.GetEnumerator();
      try
        AssertTrue('row arrives', E.MoveNext());
        Msg := '';
        Raised := 0;
        try
          E.MoveNext();
        except
          on Ex: ESqlError do
          begin
            Raised := Raised + 1;
            Msg := Ex.Message;
          end;
        end;
        AssertEquals('finish error surfaces', 1, Raised);
        AssertEquals('original finish error kept', 'finish blew up', Msg);
        AssertTrue('checkout retires', C.State = lsRetired);
        AssertTrue('session discarded', Conn.KindCount(fckDiscard) = 1);
      finally
        E.Free();
      end;
    finally
      Rows.Free();
    end;
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TR2RowSetTests.TestEarlyClosePreservesCallerException;
var
  Conn: TSqlFakeConnector;
  Owner: TSqlOwner;
  C: TSqlCheckout;
  S: TSqlFakeSession;
  Cur: TReuseCursor;
  Rows: TSqlRowSet;
  Row: TSqlRow;
  Caught: string;
begin
  Cur := ReuseSetup(2, Conn, Owner, C, S);
  try
    Cur.FailFinish := True;
    Rows := NewSqlRowSet(C, Cur, ReuseColumns(), SqlNoDeadline());
    try
      Caught := '';
      try
        try
          for Row in Rows do
          begin
            raise ESqlError.Create('caller boom', 'test', 'body',
              '', 0, sdUsable);
          end;
        finally
          Rows.Close();
        end;
      except
        on Ex: ESqlError do
          Caught := Ex.Message;
      end;
      AssertEquals('caller error preserved', 'caller boom', Caught);
      AssertTrue('poisoned session retires',
        Conn.KindCount(fckDiscard) = 1);
    finally
      Rows.Free();
    end;
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TR2RowSetTests.TestBreakThenCloseReuses;
var
  Conn: TSqlFakeConnector;
  Owner: TSqlOwner;
  C: TSqlCheckout;
  S: TSqlFakeSession;
  Cur: TReuseCursor;
  Rows: TSqlRowSet;
  Row: TSqlRow;
  Count: Int;
begin
  Cur := ReuseSetup(2, Conn, Owner, C, S);
  try
    Rows := NewSqlRowSet(C, Cur, ReuseColumns(), SqlNoDeadline());
    try
      Count := 0;
      for Row in Rows do
      begin
        Count := Count + 1;
        Break;
      end;
      AssertEquals('one row before break', 1, Count);
      Rows.Close();
      AssertTrue('break then close reuses', C.State = lsReleased);
      AssertTrue('reset logged', Conn.KindCount(fckReset) = 1);
      AssertTrue('no discard', Conn.KindCount(fckDiscard) = 0);
      Rows.Close();
      AssertTrue('second close harmless', Conn.KindCount(fckReset) = 1);
    finally
      Rows.Free();
    end;
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TR2RowSetTests.TestCurrentPositionErrors;
var
  Conn: TSqlFakeConnector;
  Owner: TSqlOwner;
  C: TSqlCheckout;
  S: TSqlFakeSession;
  Cur: TReuseCursor;
  Rows: TSqlRowSet;
  E: TSqlRowEnumerator;
  R: TSqlRow;
  Raised: Int;
begin
  Cur := ReuseSetup(1, Conn, Owner, C, S);
  try
    Rows := NewSqlRowSet(C, Cur, ReuseColumns(), SqlNoDeadline());
    try
      E := Rows.GetEnumerator();
      try
        Raised := 0;
        try
          R := E.GetCurrent();
        except
          on Ex: ESqlStateError do
            Raised := Raised + 1;
        end;
        AssertTrue('first row arrives', E.MoveNext());
        R := E.GetCurrent();
        AssertTrue('positioned row readable', R.Has(0));
        AssertFalse('eof ends', E.MoveNext());
        try
          R := E.GetCurrent();
        except
          on Ex: ESqlStateError do
            Raised := Raised + 1;
        end;
        AssertEquals('two position errors', 2, Raised);
        AssertTrue('unused row escapes check', R.Has(0));
      finally
        E.Free();
      end;
    finally
      Rows.Free();
    end;
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

procedure TR2RowSetTests.TestParentCloseRevokesStream;
var
  Conn: TSqlFakeConnector;
  Owner: TSqlOwner;
  C: TSqlCheckout;
  S: TSqlFakeSession;
  Cur: TSqlDriverCursor;
  Rows: TSqlRowSet;
  E: TSqlRowEnumerator;
  Raised: Int;
begin
  Cur := FakeSetup(Conn, Owner, C, S);
  try
    Rows := NewSqlRowSet(C, Cur, Conn.CursorColumns, SqlNoDeadline());
    try
      E := Rows.GetEnumerator();
      try
        AssertTrue('row 0 arrives', E.MoveNext());
        C.Retire(sdUsable);
        Raised := 0;
        try
          E.MoveNext();
        except
          on Ex: ESqlStateError do
            Raised := Raised + 1;
        end;
        AssertEquals('revoked stream raises', 1, Raised);
        Rows.Close();
        AssertEquals('close after revoke harmless', 1, Raised);
      finally
        E.Free();
      end;
    finally
      Rows.Free();
    end;
  finally
    C.Free();
    Owner.Free();
    Conn.Free();
  end;
end;

initialization
  RegisterTest(TR2RowSetTests);
end.
