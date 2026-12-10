{
  blaise-sql — immutable rows.

  Unit Sql.Rows supplies the concrete TSqlRow and TSqlValueEnumerator
  subclasses. An immutable row owns stamped, deep-copied cells and shares
  one immutable column projection; every alias, kind and ordinal survives
  closure. The base class TSqlRow (in Sql.Client) implements Has and all
  type-named readers once by selecting a cell and delegating to its
  record API.

  Design context: docs/design.adoc in this repository. }

unit Sql.Rows;

interface

uses
  Sql.Client, Sql.Types, SysUtils;

type
  { Immutable row with an owned cell per projected ordinal. The column
    descriptors are shared with sibling rows; the cells are stamped with
    SqlCell and deep-copied with SqlSnapshotValue, so later mutation of
    the caller's arrays or a driver fetch-buffer reuse cannot change a
    retained row. }
  TSqlImmutableRow = class(TSqlRow)
  private
    FColumns: TSqlColumnArray;
    FCells: array of TSqlValue;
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

  { Fresh traversal of one immutable row. Retains the row and visits its
    projected ordinals in order, so interleaved enumerators and post-close
    traversal of a retained row both work. }
  TSqlRowValueEnumerator = class(TSqlValueEnumerator)
  private
    FRow: TSqlRow;
    FPos: Int;
  public
    constructor Create(ARow: TSqlRow);
    function MoveNext: Boolean; override;
    function GetCurrent: TSqlValue; override;
  end;

{ Build an owned row from a projection and one value per column. Raises
  ESqlBindingError when the arities disagree. }
function NewSqlRow(const AColumns: TSqlColumnArray;
  const AValues: array of TSqlValue): TSqlRow;

implementation

function ArityError(AColumns, AValues: Int): ESqlBindingError;
begin
  Result := ESqlBindingError.Create(
    'Row arity mismatch: ' + IntToStr(AColumns) + ' columns but ' +
    IntToStr(AValues) + ' values', 'blaise-sql', 'row', '', 0, sdUsable);
end;

function PositionError(const AWhat: string): ESqlStateError;
begin
  Result := ESqlStateError.Create(AWhat, 'blaise-sql', 'row-enumerator',
    '', 0, sdUsable);
end;

{ TSqlImmutableRow }

constructor TSqlImmutableRow.Create(const AColumns: TSqlColumnArray;
  const AValues: array of TSqlValue);
var
  I: Int;
begin
  inherited Create();
  if Length(AValues) <> Length(AColumns) then
    raise ArityError(Length(AColumns), Length(AValues));
  FColumns := AColumns;
  SetLength(FCells, Length(AColumns));
  for I := 0 to High(AColumns) do
    FCells[I] := SqlSnapshotValue(SqlCell(AColumns[I], AValues[I]));
end;

function TSqlImmutableRow.GetColumnCount: Int;
begin
  Result := Length(FColumns);
end;

function TSqlImmutableRow.GetColumns: TSqlColumnArray;
var
  I: Int;
begin
  SetLength(Result, Length(FColumns));
  for I := 0 to High(FColumns) do
    Result[I] := FColumns[I];
end;

function TSqlImmutableRow.GetNames: TStringArray;
var
  I: Int;
begin
  SetLength(Result, Length(FColumns));
  for I := 0 to High(FColumns) do
    Result[I] := FColumns[I].Name;
end;

function TSqlImmutableRow.GetEnumerator: TSqlValueEnumerator;
begin
  Result := TSqlRowValueEnumerator.Create(Self);
end;

function TSqlImmutableRow.GetItem(AIndex: Int): TSqlValue;
begin
  if (AIndex < 0) or (AIndex >= Length(FCells)) then
  begin
    Result := SqlMissing();
    Exit;
  end;
  Result := FCells[AIndex];
end;

function TSqlImmutableRow.GetItem(const AName: string): TSqlValue;
var
  I: Int;
begin
  for I := 0 to High(FColumns) do
    if FColumns[I].Name = AName then
    begin
      Result := FCells[I];
      Exit;
    end;
  Result := SqlMissing();
end;

{ TSqlRowValueEnumerator }

constructor TSqlRowValueEnumerator.Create(ARow: TSqlRow);
begin
  inherited Create();
  if ARow = nil then
    raise PositionError(
      'Cannot enumerate the values of a nil row');
  FRow := ARow;
  FPos := -1;
end;

function TSqlRowValueEnumerator.MoveNext: Boolean;
begin
  FPos := FPos + 1;
  Result := FPos < FRow.ColumnCount;
end;

function TSqlRowValueEnumerator.GetCurrent: TSqlValue;
begin
  if (FPos < 0) or (FPos >= FRow.ColumnCount) then
    raise PositionError(
      'Value enumerator is not positioned on a cell');
  Result := FRow.GetItem(FPos);
end;

{ Factory }

function NewSqlRow(const AColumns: TSqlColumnArray;
  const AValues: array of TSqlValue): TSqlRow;
begin
  Result := TSqlImmutableRow.Create(AColumns, AValues);
end;

end.
