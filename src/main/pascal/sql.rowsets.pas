{
  blaise-sql — cursor-backed row sets.

  Unit Sql.RowSets supplies the concrete TSqlRowSet and TSqlRowEnumerator
  subclasses. A set streams one cursor on one checkout lease checkout: Columns
  is available before the first fetch, each fetched row is snapshotted into an
  owned TSqlImmutableRow (so a driver fetch-buffer reuse cannot change a
  retained row), clean EOF and empty results call the terminal Finish and
  return the checkout for reuse, and a late fetch or Finish failure retires the
  checkout with its disposition before the original error propagates. Iteration
  is single-use. Close and BREAK abandon unread output without raising, so an
  already-unwinding caller exception is preserved; destruction is best-effort
  and never raises.

  Design context: docs/design.adoc in this repository. }

unit Sql.RowSets;

interface

uses
  Sql.Client, Sql.Core, Sql.Driver, Sql.Leases, Sql.Rows, Sql.Types,
  SysUtils;

type
  TSqlCursorRowSet = class;

  { Single-pass traversal of one cursor row set. Holds the set alive. }
  TSqlCursorRowEnumerator = class(TSqlRowEnumerator)
  private
    FRowSet: TSqlCursorRowSet;
    FCurrent: TSqlRow;
    FStarted: Boolean;
    FDone: Boolean;
    function FetchNext: Boolean;
  public
    constructor Create(ARowSet: TSqlCursorRowSet);
    function MoveNext: Boolean; override;
    function GetCurrent: TSqlRow; override;
  end;

  { Live result streaming a driver cursor on one checkout. The checkout
    supplies the single active wire operation and the single attached
    cursor; EOF, Close or destruction settles it (reusable on the clean
    path, retired on driver failure). }
  TSqlCursorRowSet = class(TSqlRowSet)
  private
    FCheckout: TSqlCheckout;
    FCursor: TSqlDriverCursor;
    FColumns: TSqlColumnArray;
    FOp: TSqlOperation;
    FEnumIssued: Boolean;
    FTerminal: Boolean;
    FClosed: Boolean;
    procedure CheckIterable(const AOperation: string);
    procedure FinishClean;
    procedure FailStream(E: Exception);
    procedure CloseQuietly;
  public
    constructor Create(ACheckout: TSqlCheckout;
      ACursor: TSqlDriverCursor;
      const AColumns: TSqlColumnArray; const AOp: TSqlOperation);
    destructor Destroy; override;
    function GetColumns: TSqlColumnArray; override;
    procedure DoClose; override;
    function GetEnumerator: TSqlRowEnumerator; override;
    function ColumnCount: Int; override;
    function Column(AIndex: Int): TSqlColumn; override;
  end;

{ Wrap a cursor in a row set. The checkout must be live; construction
  acquires its single wire operation and cursor slot. The row set retains
  both handles. }
function NewSqlRowSet(ACheckout: TSqlCheckout;
  ACursor: TSqlDriverCursor; const AColumns: TSqlColumnArray;
  const AOp: TSqlOperation): TSqlRowSet;

implementation

procedure SwallowException(E: Exception);
begin
end;

function ColumnRangeError(AIndex, ACount: Int): ESqlBindingError;
begin
  Result := ESqlBindingError.Create(
    'Column index ' + IntToStr(AIndex) + ' out of range for ' +
    IntToStr(ACount) + ' projected columns', 'blaise-sql', 'rowset',
    '', 0, sdUsable);
end;

function StreamStateError(const AMsg: string): ESqlStateError;
begin
  Result := ESqlStateError.Create(AMsg, 'blaise-sql', 'rowset', '', 0,
    sdRetire);
end;

{ TSqlCursorRowSet }

constructor TSqlCursorRowSet.Create(ACheckout: TSqlCheckout;
  ACursor: TSqlDriverCursor; const AColumns: TSqlColumnArray;
  const AOp: TSqlOperation);
var
  I: Int;
begin
  inherited Create();
  if ACheckout = nil then
    raise StreamStateError('Cannot stream a cursor without a checkout');
  if ACursor = nil then
    raise StreamStateError('Cannot stream a nil cursor');
  ACheckout.CheckLive('open-rowset');
  SetLength(FColumns, Length(AColumns));
  for I := 0 to High(AColumns) do
    FColumns[I] := AColumns[I];
  FCheckout := ACheckout;
  FCursor := ACursor;
  FOp := AOp;
  FEnumIssued := False;
  FTerminal := False;
  FClosed := False;
  FCheckout.BeginWire('fetch');
  FCheckout.AttachCursor('open-rowset');
end;

destructor TSqlCursorRowSet.Destroy;
begin
  try
    CloseQuietly();
  except
    on E: Exception do
      SwallowException(E);
  end;
  inherited Destroy();
end;

function TSqlCursorRowSet.GetColumns: TSqlColumnArray;
var
  I: Int;
begin
  SetLength(Result, Length(FColumns));
  for I := 0 to High(FColumns) do
    Result[I] := FColumns[I];
end;

procedure TSqlCursorRowSet.DoClose;
begin
  try
    CloseQuietly();
  except
    on E: Exception do
      SwallowException(E);
  end;
end;

function TSqlCursorRowSet.GetEnumerator: TSqlRowEnumerator;
begin
  if FEnumIssued then
    raise StreamStateError(
      'Row set is single-pass: a second enumerator is not allowed');
  CheckIterable('enumerate');
  FEnumIssued := True;
  Result := TSqlCursorRowEnumerator.Create(Self);
end;

function TSqlCursorRowSet.ColumnCount: Int;
begin
  Result := Length(FColumns);
end;

function TSqlCursorRowSet.Column(AIndex: Int): TSqlColumn;
begin
  if (AIndex < 0) or (AIndex >= Length(FColumns)) then
    raise ColumnRangeError(AIndex, Length(FColumns));
  Result := FColumns[AIndex];
end;

procedure TSqlCursorRowSet.CheckIterable(const AOperation: string);
begin
  if FTerminal or FClosed then
    raise StreamStateError(
      'Row set is closed: no further iteration is possible');
  FCheckout.CheckLive(AOperation);
end;

procedure TSqlCursorRowSet.FinishClean;
begin
  FCursor.Finish(FOp);
  FCheckout.DetachCursor();
  FCheckout.EndWire();
  FCheckout.ReleaseReusable(FOp);
  FTerminal := True;
end;

procedure TSqlCursorRowSet.FailStream(E: Exception);
begin
  try
    try
      FCursor.Finish(FOp);
    except
      on F: Exception do
        SwallowException(F);
    end;
    { Classify the failure: poisoned sessions retire, usable ones return
      for reuse. Secondary cleanup failures never mask E. }
    FCheckout.FailWire(E);
    if FCheckout.State = lsActive then
    begin
      try
        FCheckout.ReleaseReusable(FOp);
      except
        on R: Exception do
          SwallowException(R);
      end;
    end;
  except
    on F: Exception do
      SwallowException(F);
  end;
  FTerminal := True;
end;

procedure TSqlCursorRowSet.CloseQuietly;
begin
  if FTerminal then
    Exit;
  FTerminal := True;
  FClosed := True;
  try
    try
      FCursor.Finish(FOp);
    except
      on F: Exception do
      begin
        FCheckout.FailWire(F);
        SwallowException(F);
        Exit;
      end;
    end;
    FCheckout.DetachCursor();
    FCheckout.EndWire();
    try
      FCheckout.ReleaseReusable(FOp);
    except
      on R: Exception do
      begin
        FCheckout.FailWire(R);
        SwallowException(R);
      end;
    end;
  except
    on E: Exception do
      SwallowException(E);
  end;
end;

{ TSqlCursorRowEnumerator }

constructor TSqlCursorRowEnumerator.Create(ARowSet: TSqlCursorRowSet);
begin
  inherited Create();
  if ARowSet = nil then
    raise StreamStateError('Cannot enumerate a nil row set');
  FRowSet := ARowSet;
  FCurrent := nil;
  FStarted := False;
  FDone := False;
end;

function TSqlCursorRowEnumerator.MoveNext: Boolean;
begin
  if FDone then
  begin
    Result := False;
    Exit;
  end;
  Result := FetchNext();
end;

function TSqlCursorRowEnumerator.GetCurrent: TSqlRow;
begin
  if (not FStarted) or FDone or (FCurrent = nil) then
    raise StreamStateError(
      'Row enumerator is not positioned on a row');
  Result := FCurrent;
end;

function TSqlCursorRowEnumerator.FetchNext: Boolean;
var
  HasRow: Boolean;
  Values: array of TSqlValue;
  I: Int;
begin
  if FRowSet.FClosed then
  begin
    FDone := True;
    Result := False;
    Exit;
  end;
  FRowSet.FCheckout.CheckLive('fetch');
  try
    HasRow := FRowSet.FCursor.Fetch(FRowSet.FOp);
  except
    on E: Exception do
    begin
      FRowSet.FailStream(E);
      FDone := True;
      raise;
    end;
  end;
  if not HasRow then
  begin
    try
      FRowSet.FinishClean();
    except
      on E: Exception do
      begin
        FRowSet.FailStream(E);
        FDone := True;
        raise;
      end;
    end;
    FDone := True;
    Result := False;
    Exit;
  end;
  SetLength(Values, Length(FRowSet.FColumns));
  for I := 0 to High(Values) do
    Values[I] := FRowSet.FCursor.Value(I);
  FStarted := True;
  FCurrent := NewSqlRow(FRowSet.FColumns, Values);
  Result := True;
end;

{ Factory }

function NewSqlRowSet(ACheckout: TSqlCheckout;
  ACursor: TSqlDriverCursor; const AColumns: TSqlColumnArray;
  const AOp: TSqlOperation): TSqlRowSet;
begin
  Result := TSqlCursorRowSet.Create(ACheckout, ACursor, AColumns, AOp);
end;

end.
