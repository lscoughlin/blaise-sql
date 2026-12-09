{ POST-O0 probe fake driver (canonical copy).

  A minimal in-probe TSqlConnector/TSqlDriverSession/TSqlDriverCursor
  used only by the POST-O1 observed consumer. It binds by echoing the
  caller SQL and bind-order values, reports no affected rows, and opens
  an empty cursor. Both consumers link their own copy of this file so
  each stays a self-contained clean application over the installed
  blaise-sql package; the driver surface mirrors the POST-O0 probe fake. }

unit O1Fake;

interface

uses
  Sql.Driver, Sql.Types, SysUtils;

type
  TO1FakeCursor = class(TSqlDriverCursor)
  public
    function ColumnCount: Int; override;
    function Column(AIndex: Int): TSqlColumn; override;
    function Fetch(const AOp: TSqlOperation): Boolean; override;
    function Value(AIndex: Int): TSqlValue; override;
    procedure Finish(const AOp: TSqlOperation); override;
  end;

  TO1FakeSession = class(TSqlDriverSession)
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

  TO1FakeConnector = class(TSqlConnector)
  public
    function Open(const AOp: TSqlOperation): TSqlDriverSession;
      override;
  end;

implementation

{ TO1FakeCursor }

function TO1FakeCursor.ColumnCount: Int;
begin
  Result := 0;
end;

function TO1FakeCursor.Column(AIndex: Int): TSqlColumn;
begin
  Result.Name := 'c' + IntToStr(AIndex);
  Result.Ordinal := AIndex;
  Result.SqlKind := skInt64;
  Result.NativeType := 'int8';
  Result.Precision := 0;
  Result.Scale := 0;
  Result.Nullable := True;
end;

function TO1FakeCursor.Fetch(const AOp: TSqlOperation): Boolean;
begin
  Result := False;
end;

function TO1FakeCursor.Value(AIndex: Int): TSqlValue;
begin
  Result := SqlInt64(0);
end;

procedure TO1FakeCursor.Finish(const AOp: TSqlOperation);
begin
end;

{ TO1FakeSession }

function TO1FakeSession.BindCommand(const ASql: string;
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

function TO1FakeSession.Exec(const ACmd: TSqlBoundCommand;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result.HasRowsAffected := False;
  Result.RowsAffected := 0;
end;

function TO1FakeSession.OpenCursor(const ACmd: TSqlBoundCommand;
  const AOp: TSqlOperation): TSqlDriverCursor;
begin
  Result := TO1FakeCursor.Create();
end;

procedure TO1FakeSession.CheckTransactional(
  const ACmd: TSqlBoundCommand; const AOp: TSqlOperation);
begin
end;

procedure TO1FakeSession.BeginTx(const AOptions: TSqlTxOptions;
  const AOp: TSqlOperation);
begin
end;

procedure TO1FakeSession.CreateSavepoint(const AName: string;
  const AOp: TSqlOperation);
begin
end;

procedure TO1FakeSession.RollbackToSavepoint(const AName: string;
  const AOp: TSqlOperation);
begin
end;

procedure TO1FakeSession.ReleaseSavepoint(const AName: string;
  const AOp: TSqlOperation);
begin
end;

procedure TO1FakeSession.Commit(const AOp: TSqlOperation);
begin
end;

procedure TO1FakeSession.Rollback(const AOp: TSqlOperation);
begin
end;

procedure TO1FakeSession.ResetForReuse(const AOp: TSqlOperation);
begin
end;

procedure TO1FakeSession.Discard;
begin
end;

{ TO1FakeConnector }

function TO1FakeConnector.Open(const AOp: TSqlOperation): TSqlDriverSession;
begin
  Result := TO1FakeSession.Create();
end;

end.
