{ POST-O3 probe fake driver (canonical copy for this probe).

  A minimal in-probe TSqlConnector/TSqlDriverSession/TSqlDriverCursor
  used only by the POST-O3 observed-pool consumer. Exec reports one
  affected row; every cursor streams two int64 rows (1, 2) over one
  int64 column so the consumer can prove rows-delivered and full
  consumption. The consumer links its own copy of this file so it
  stays a self-contained clean application over the installed
  blaise-sql package. }

unit O3Fake;

interface

uses
  Sql.Driver, Sql.Types, SysUtils;

type
  TO3FakeCursor = class(TSqlDriverCursor)
  private
    FPos: Int;
  public
    constructor Create;
    function ColumnCount: Int; override;
    function Column(AIndex: Int): TSqlColumn; override;
    function Fetch(const AOp: TSqlOperation): Boolean; override;
    function Value(AIndex: Int): TSqlValue; override;
    procedure Finish(const AOp: TSqlOperation); override;
  end;

  TO3FakeSession = class(TSqlDriverSession)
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

  TO3FakeConnector = class(TSqlConnector)
  public
    function Open(const AOp: TSqlOperation): TSqlDriverSession;
      override;
  end;

implementation

function O3FakeColumn: TSqlColumn;
begin
  Result := SqlColumnEx('id', 0, skInt64, 'int8', 0, 0, False);
end;

{ TO3FakeCursor }

constructor TO3FakeCursor.Create;
begin
  inherited Create();
  FPos := -1;
end;

function TO3FakeCursor.ColumnCount: Int;
begin
  Result := 1;
end;

function TO3FakeCursor.Column(AIndex: Int): TSqlColumn;
begin
  Result := O3FakeColumn();
end;

function TO3FakeCursor.Fetch(const AOp: TSqlOperation): Boolean;
begin
  FPos := FPos + 1;
  Result := FPos < 2;
end;

function TO3FakeCursor.Value(AIndex: Int): TSqlValue;
begin
  Result := SqlInt64(Int64(FPos) + Int64(1));
end;

procedure TO3FakeCursor.Finish(const AOp: TSqlOperation);
begin
end;

{ TO3FakeSession }

function TO3FakeSession.BindCommand(const ASql: string;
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

function TO3FakeSession.Exec(const ACmd: TSqlBoundCommand;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result.HasRowsAffected := True;
  Result.RowsAffected := 1;
end;

function TO3FakeSession.OpenCursor(const ACmd: TSqlBoundCommand;
  const AOp: TSqlOperation): TSqlDriverCursor;
begin
  Result := TO3FakeCursor.Create();
end;

procedure TO3FakeSession.CheckTransactional(
  const ACmd: TSqlBoundCommand; const AOp: TSqlOperation);
begin
end;

procedure TO3FakeSession.BeginTx(const AOptions: TSqlTxOptions;
  const AOp: TSqlOperation);
begin
end;

procedure TO3FakeSession.CreateSavepoint(const AName: string;
  const AOp: TSqlOperation);
begin
end;

procedure TO3FakeSession.RollbackToSavepoint(const AName: string;
  const AOp: TSqlOperation);
begin
end;

procedure TO3FakeSession.ReleaseSavepoint(const AName: string;
  const AOp: TSqlOperation);
begin
end;

procedure TO3FakeSession.Commit(const AOp: TSqlOperation);
begin
end;

procedure TO3FakeSession.Rollback(const AOp: TSqlOperation);
begin
end;

procedure TO3FakeSession.ResetForReuse(const AOp: TSqlOperation);
begin
end;

procedure TO3FakeSession.Discard;
begin
end;

{ TO3FakeConnector }

function TO3FakeConnector.Open(const AOp: TSqlOperation): TSqlDriverSession;
begin
  Result := TO3FakeSession.Create();
end;

end.
