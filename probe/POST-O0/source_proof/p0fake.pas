{ POST-O0 probe fake driver (canonical copy).

  A minimal in-probe TSqlConnector/TSqlDriverSession/TSqlDriverCursor
  used only by the POST-O0 baseline consumers. It binds by echoing the
  caller SQL and bind-order values, reports no affected rows, and opens
  an empty cursor. Both consumers link their own copy of this file so
  each stays a self-contained clean application over the installed
  blaise-sql package; the copies must stay byte-identical. }

unit P0Fake;

interface

uses
  Sql.Driver, Sql.Types, SysUtils;

type
  TP0FakeCursor = class(TSqlDriverCursor)
  public
    function ColumnCount: Int; override;
    function Column(AIndex: Int): TSqlColumn; override;
    function Fetch(const AOp: TSqlOperation): Boolean; override;
    function Value(AIndex: Int): TSqlValue; override;
    procedure Finish(const AOp: TSqlOperation); override;
  end;

  TP0FakeSession = class(TSqlDriverSession)
  public
    function BindCommand(const ASql: string;
      APattern: TSqlNamedVariablePattern;
      const ABindings: array of TSqlBinding): TSqlBoundCommand;
      override;
    function Exec(const ACmd: TSqlBoundCommand;
      const AOp: TSqlOperation): TSqlCommandResult; override;
    function OpenCursor(const ACmd: TSqlBoundCommand;
      const AOp: TSqlOperation): TSqlDriverCursor; override;
    procedure CheckTransactional(const ACmd: TSqlBoundCommand;
      const AOp: TSqlOperation); override;
    procedure BeginTx(const AOptions: TSqlTxOptions;
      const AOp: TSqlOperation); override;
    procedure CreateSavepoint(const AName: string;
      const AOp: TSqlOperation); override;
    procedure RollbackToSavepoint(const AName: string;
      const AOp: TSqlOperation); override;
    procedure ReleaseSavepoint(const AName: string;
      const AOp: TSqlOperation); override;
    procedure Commit(const AOp: TSqlOperation); override;
    procedure Rollback(const AOp: TSqlOperation); override;
    procedure ResetForReuse(const AOp: TSqlOperation); override;
    procedure Discard; override;
  end;

  TP0FakeConnector = class(TSqlConnector)
  public
    function Open(const AOp: TSqlOperation): TSqlDriverSession;
      override;
  end;

implementation

{ TP0FakeCursor }

function TP0FakeCursor.ColumnCount: Int;
begin
  Result := 0;
end;

function TP0FakeCursor.Column(AIndex: Int): TSqlColumn;
begin
  Result.Name := 'c' + IntToStr(AIndex);
  Result.Ordinal := AIndex;
  Result.SqlKind := skInt64;
  Result.NativeType := 'int8';
  Result.Precision := 0;
  Result.Scale := 0;
  Result.Nullable := True;
end;

function TP0FakeCursor.Fetch(const AOp: TSqlOperation): Boolean;
begin
  Result := False;
end;

function TP0FakeCursor.Value(AIndex: Int): TSqlValue;
begin
  Result := SqlInt64(0);
end;

procedure TP0FakeCursor.Finish(const AOp: TSqlOperation);
begin
end;

{ TP0FakeSession }

function TP0FakeSession.BindCommand(const ASql: string;
  APattern: TSqlNamedVariablePattern;
  const ABindings: array of TSqlBinding): TSqlBoundCommand;
var
  I: Int;
begin
  Result.Sql := ASql;
  Result.Pattern := APattern;
  SetLength(Result.Binds, Length(ABindings));
  for I := 0 to High(ABindings) do
    Result.Binds[I] := ABindings[I].Value;
end;

function TP0FakeSession.Exec(const ACmd: TSqlBoundCommand;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result.HasRowsAffected := False;
  Result.RowsAffected := 0;
end;

function TP0FakeSession.OpenCursor(const ACmd: TSqlBoundCommand;
  const AOp: TSqlOperation): TSqlDriverCursor;
begin
  Result := TP0FakeCursor.Create();
end;

procedure TP0FakeSession.CheckTransactional(
  const ACmd: TSqlBoundCommand; const AOp: TSqlOperation);
begin
end;

procedure TP0FakeSession.BeginTx(const AOptions: TSqlTxOptions;
  const AOp: TSqlOperation);
begin
end;

procedure TP0FakeSession.CreateSavepoint(const AName: string;
  const AOp: TSqlOperation);
begin
end;

procedure TP0FakeSession.RollbackToSavepoint(const AName: string;
  const AOp: TSqlOperation);
begin
end;

procedure TP0FakeSession.ReleaseSavepoint(const AName: string;
  const AOp: TSqlOperation);
begin
end;

procedure TP0FakeSession.Commit(const AOp: TSqlOperation);
begin
end;

procedure TP0FakeSession.Rollback(const AOp: TSqlOperation);
begin
end;

procedure TP0FakeSession.ResetForReuse(const AOp: TSqlOperation);
begin
end;

procedure TP0FakeSession.Discard;
begin
end;

{ TP0FakeConnector }

function TP0FakeConnector.Open(const AOp: TSqlOperation): TSqlDriverSession;
begin
  Result := TP0FakeSession.Create();
end;

end.
