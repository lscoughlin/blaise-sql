{
  blaise-sql K0 contract tests.

  Proves the scaffold compiles against the design surface and freezes the
  K0-owned seams: pattern/option plumbing, lease-guard revocation, owner
  identity, snapshot records, driver-hook signatures, the optional batch
  hook default, class-typed factories, enumerator mechanics and the
  error/disposition vocabulary. Leaf behavior (values, rows, bindings,
  execution, pooling, sets) is asserted by its owning card's suite.
}

unit Sql.K0.Tests;

interface

uses
  blaise.testing, DateUtils, Json.Types, Sql.Client, Sql.Core, Sql.Driver,
  Sql.Pool, Sql.Types, Streams, SysUtils, Uuid, Xml.Types;

type
  TK0Session = class(TSqlDriverSession)
  public
    LastPattern: TSqlNamedVariablePattern;
    LastSql: string;
    LastBindingCount: Int;
    Discarded: Boolean;
    function BindCommand(const ASql: string;
      APattern: TSqlNamedVariablePattern;
      const ABindings: array of TSqlBinding): TSqlBoundCommand; override;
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

  TK0Cursor = class(TSqlDriverCursor)
  private
    FColumns: TSqlColumnArray;
    FRows: array of array of TSqlValue;
    FPos: Int;
  public
    constructor Create(const AColumns: TSqlColumnArray;
      const ARows: array of array of TSqlValue);
    function ColumnCount: Int; override;
    function Column(AIndex: Int): TSqlColumn; override;
    function Fetch(const AOp: TSqlOperation): Boolean; override;
    function Value(AIndex: Int): TSqlValue; override;
    procedure Finish(const AOp: TSqlOperation); override;
  end;

  TK0Connector = class(TSqlConnector)
  public
    OpenCount: Int;
    LastSession: TK0Session;
    function Open(const AOp: TSqlOperation): TSqlDriverSession; override;
  end;

  TK0ValueEnumerator = class(TSqlValueEnumerator)
  private
    FRow: TSqlRow;
    FValues: array of TSqlValue;
    FPos: Int;
  public
    constructor Create(ARow: TSqlRow; const AValues: array of TSqlValue);
    function MoveNext: Boolean; override;
    function GetCurrent: TSqlValue; override;
  end;

  TK0Row = class(TSqlRow)
  private
    FColumns: TSqlColumnArray;
    FValues: array of TSqlValue;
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

  TK0RowEnumerator = class(TSqlRowEnumerator)
  private
    FRows: array of TSqlRow;
    FPos: Int;
  public
    constructor Create(const ARows: array of TSqlRow);
    function MoveNext: Boolean; override;
    function GetCurrent: TSqlRow; override;
  end;

  TK0RowSet = class(TSqlRowSet)
  private
    FColumns: TSqlColumnArray;
    FRows: array of TSqlRow;
    FClosed: Boolean;
  public
    constructor Create(const AColumns: TSqlColumnArray;
      const ARows: array of TSqlRow);
    property Closed: Boolean read FClosed;
    function GetColumns: TSqlColumnArray; override;
    procedure DoClose; override;
    function GetEnumerator: TSqlRowEnumerator; override;
    function ColumnCount: Int; override;
    function Column(AIndex: Int): TSqlColumn; override;
  end;

  TK0Statement = class(TSqlStatement)
  public
    constructor Create;
    Sql: string;
    Pattern: TSqlNamedVariablePattern;
    QueryCount: Int;
    ExecCount: Int;
    CannedRows: TK0RowSet;
    function Query: TSqlRowSet; overload; override;
    function Query(const AOp: TSqlOperation): TSqlRowSet; overload; override;
    function Exec: TSqlCommandResult; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResult; overload;
      override;
  end;

  TK0CommandSet = class(TSqlCommandSet)
  public
    OutcomeValue: TSqlCommandSetOutcome;
    AddCount: Int;
    ExecCount: Int;
    Closed: Boolean;
    constructor Create;
    function GetOutcome: TSqlCommandSetOutcome; override;
    procedure DoClose; override;
    procedure Add(const AStatement: TSqlStatement); overload; override;
    procedure Add(const ABatch: TBatchStatement); overload; override;
    function Exec: TSqlCommandResults; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResults; overload;
      override;
  end;

  TK0Transaction = class(TSqlTransaction)
  public
    CapturedPattern: TSqlNamedVariablePattern;
    Committed: Boolean;
    RolledBack: Boolean;
    Closed: Boolean;
    constructor Create(APattern: TSqlNamedVariablePattern);
    function CreateCommandSet: TSqlCommandSet; overload; override;
    function CreateCommandSet(const ASavepointName: string): TSqlCommandSet;
      overload; override;
    function CreateCommandSet(const ASavepointName: string;
      const AOp: TSqlOperation): TSqlCommandSet; overload; override;
    function Prepare(const ASql: string): TSqlStatement; override;
    function PrepareBatch(const ASql: string): TBatchStatement; override;
    function Exec(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlCommandResult; override;
    function Query(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlRowSet; override;
    function GetNamedVariablePattern: TSqlNamedVariablePattern; override;
    function GetState: TSqlTxState; override;
    function Capability(
      AFactory: TSqlCapabilityFactory): TSqlCapability; override;
    procedure Commit(const AOp: TSqlOperation); override;
    procedure Rollback(const AOp: TSqlOperation); override;
    procedure Close; override;
  end;

  TK0Connection = class(TSqlConnection)
  public
    Pattern: TSqlNamedVariablePattern;
    Closed: Boolean;
    constructor Create(APattern: TSqlNamedVariablePattern);
    function GetNamedVariablePattern: TSqlNamedVariablePattern; override;
    procedure SetNamedVariablePattern(
      APattern: TSqlNamedVariablePattern); override;
    function BeginTransaction(const AOptions: TSqlTxOptions;
      const AOp: TSqlOperation): TSqlTransaction; override;
    function Capability(
      AFactory: TSqlCapabilityFactory): TSqlCapability; override;
    procedure Close; override;
    function CreateCommandSet: TSqlCommandSet; overload; override;
    function CreateCommandSet(const ASavepointName: string): TSqlCommandSet;
      overload; override;
    function CreateCommandSet(const ASavepointName: string;
      const AOp: TSqlOperation): TSqlCommandSet; overload; override;
    function Prepare(const ASql: string): TSqlStatement; override;
    function PrepareBatch(const ASql: string): TBatchStatement; override;
    function Exec(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlCommandResult; override;
    function Query(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlRowSet; override;
  end;

  TK0Pool = class(TSqlPool)
  public
    AcquireCount: Int;
    function Acquire(const AOp: TSqlOperation): TSqlConnection; override;
    function CreateCommandSet: TSqlCommandSet; overload; override;
    function CreateCommandSet(const ASavepointName: string): TSqlCommandSet;
      overload; override;
    function CreateCommandSet(const ASavepointName: string;
      const AOp: TSqlOperation): TSqlCommandSet; overload; override;
    function Prepare(const ASql: string): TSqlStatement; override;
    function PrepareBatch(const ASql: string): TBatchStatement; override;
    function Exec(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlCommandResult; override;
    function Query(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlRowSet; override;
  end;

  { Guarded capability example: a native-marker style handle reached
    through the checkout's capability factory, checked against the lease
    generation on every call. }
  TK0NativeHandle = class(TSqlCapability)
  public
    function CountArgs(const AArgs: array of TSqlValue): Int;
  end;

  TK0NativeFactory = class(TSqlCapabilityFactory)
  public
    LastGuard: TSqlLeaseGuard;
    function CreateCapability(AGuard: TSqlLeaseGuard): TSqlCapability;
      override;
  end;

  TK0ContractTests = class(TTestCase)
  published
    procedure TestPatternOrdinals;
    procedure TestOutcomeDefault;
    procedure TestTypedNull;
    procedure TestMissing;
    procedure TestErrorVocabulary;
    procedure TestTxOptionsDefault;
    procedure TestOperations;
    procedure TestSqlParam;
    procedure TestGuardRevocation;
    procedure TestOwnerIdentity;
    procedure TestBindCommandCapturesPattern;
    procedure TestBatchHookDefaultsToScalarFallback;
    procedure TestFactoriesReturnClassTypes;
    procedure TestBindSeamImplementedByS1;
    procedure TestNestedForIn;
    procedure TestCloseThroughClassAndInterface;
    procedure TestPoolDefaultPattern;
    procedure TestCapabilityGuard;
    procedure TestCommandResultsList;
    procedure TestSnapshotRecord;
  end;

implementation

function TwoColumns: TSqlColumnArray;
begin
  SetLength(Result, 2);
  Result[0].Name := 'id';
  Result[0].Ordinal := 0;
  Result[0].SqlKind := skInt64;
  Result[1].Name := 'total';
  Result[1].Ordinal := 1;
  Result[1].SqlKind := skInt64;
end;

function TwoRows(const AColumns: TSqlColumnArray): TK0RowSet;
var
  R1, R2: TK0Row;
  V1, V2: array of TSqlValue;
begin
  SetLength(V1, 2);
  V1[0] := SqlInt64(1);
  V1[1] := SqlInt64(2);
  SetLength(V2, 2);
  V2[0] := SqlInt64(3);
  V2[1] := SqlNull(skInt64);
  R1 := TK0Row.Create(AColumns, V1);
  R2 := TK0Row.Create(AColumns, V2);
  Result := TK0RowSet.Create(AColumns, [R1, R2]);
end;

{ TK0Session }

function TK0Session.BindCommand(const ASql: string;
  APattern: TSqlNamedVariablePattern;
  const ABindings: array of TSqlBinding): TSqlBoundCommand;
var
  I: Int;
begin
  LastSql := ASql;
  LastPattern := APattern;
  LastBindingCount := Length(ABindings);
  Result.Sql := ASql;
  Result.Pattern := APattern;
  SetLength(Result.Binds, Length(ABindings));
  for I := 0 to High(ABindings) do
    Result.Binds[I] := ABindings[I].Value;
end;

function TK0Session.Exec(const ACmd: TSqlBoundCommand;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result.HasRowsAffected := True;
  Result.RowsAffected := 1;
end;

function TK0Session.OpenCursor(const ACmd: TSqlBoundCommand;
  const AOp: TSqlOperation): TSqlDriverCursor;
var
  Empty: array of array of TSqlValue;
begin
  SetLength(Empty, 0);
  Result := TK0Cursor.Create(TwoColumns(), Empty);
end;

procedure TK0Session.CheckTransactional(const ACmd: TSqlBoundCommand;
  const AOp: TSqlOperation);
begin
end;

procedure TK0Session.BeginTx(const AOptions: TSqlTxOptions;
  const AOp: TSqlOperation);
begin
end;

procedure TK0Session.CreateSavepoint(const AName: string;
  const AOp: TSqlOperation);
begin
end;

procedure TK0Session.RollbackToSavepoint(const AName: string;
  const AOp: TSqlOperation);
begin
end;

procedure TK0Session.ReleaseSavepoint(const AName: string;
  const AOp: TSqlOperation);
begin
end;

procedure TK0Session.Commit(const AOp: TSqlOperation);
begin
end;

procedure TK0Session.Rollback(const AOp: TSqlOperation);
begin
end;

procedure TK0Session.ResetForReuse(const AOp: TSqlOperation);
begin
end;

procedure TK0Session.Discard;
begin
  Discarded := True;
end;

{ TK0Cursor }

constructor TK0Cursor.Create(const AColumns: TSqlColumnArray;
  const ARows: array of array of TSqlValue);
var
  I: Int;
begin
  inherited Create();
  FColumns := AColumns;
  SetLength(FRows, Length(ARows));
  for I := 0 to High(ARows) do
    FRows[I] := ARows[I];
  FPos := -1;
end;

function TK0Cursor.ColumnCount: Int;
begin
  Result := Length(FColumns);
end;

function TK0Cursor.Column(AIndex: Int): TSqlColumn;
begin
  Result := FColumns[AIndex];
end;

function TK0Cursor.Fetch(const AOp: TSqlOperation): Boolean;
begin
  FPos := FPos + 1;
  Result := FPos < Length(FRows);
end;

function TK0Cursor.Value(AIndex: Int): TSqlValue;
begin
  Result := FRows[FPos][AIndex];
end;

procedure TK0Cursor.Finish(const AOp: TSqlOperation);
begin
end;

{ TK0Connector }

function TK0Connector.Open(const AOp: TSqlOperation): TSqlDriverSession;
begin
  OpenCount := OpenCount + 1;
  LastSession := TK0Session.Create();
  Result := LastSession;
end;

{ TK0ValueEnumerator }

constructor TK0ValueEnumerator.Create(ARow: TSqlRow;
  const AValues: array of TSqlValue);
var
  I: Int;
begin
  inherited Create();
  FRow := ARow;
  SetLength(FValues, Length(AValues));
  for I := 0 to High(AValues) do
    FValues[I] := AValues[I];
  FPos := -1;
end;

function TK0ValueEnumerator.MoveNext: Boolean;
begin
  FPos := FPos + 1;
  Result := FPos < Length(FValues);
end;

function TK0ValueEnumerator.GetCurrent: TSqlValue;
begin
  Result := FValues[FPos];
end;

{ TK0Row }

constructor TK0Row.Create(const AColumns: TSqlColumnArray;
  const AValues: array of TSqlValue);
var
  I: Int;
begin
  inherited Create();
  FColumns := AColumns;
  SetLength(FValues, Length(AValues));
  for I := 0 to High(AValues) do
    FValues[I] := AValues[I];
end;

function TK0Row.GetColumnCount: Int;
begin
  Result := Length(FColumns);
end;

function TK0Row.GetColumns: TSqlColumnArray;
begin
  Result := FColumns;
end;

function TK0Row.GetNames: TStringArray;
var
  I: Int;
begin
  SetLength(Result, Length(FColumns));
  for I := 0 to High(FColumns) do
    Result[I] := FColumns[I].Name;
end;

function TK0Row.GetEnumerator: TSqlValueEnumerator;
begin
  Result := TK0ValueEnumerator.Create(Self, FValues);
end;

function TK0Row.GetItem(AIndex: Int): TSqlValue;
begin
  if (AIndex < 0) or (AIndex >= Length(FValues)) then
    Result := SqlMissing()
  else
    Result := FValues[AIndex];
end;

function TK0Row.GetItem(const AName: string): TSqlValue;
var
  I: Int;
begin
  for I := 0 to High(FColumns) do
    if FColumns[I].Name = AName then
    begin
      Result := FValues[I];
      Exit;
    end;
  Result := SqlMissing();
end;

{ TK0RowEnumerator }

constructor TK0RowEnumerator.Create(const ARows: array of TSqlRow);
var
  I: Int;
begin
  inherited Create();
  SetLength(FRows, Length(ARows));
  for I := 0 to High(ARows) do
    FRows[I] := ARows[I];
  FPos := -1;
end;

function TK0RowEnumerator.MoveNext: Boolean;
begin
  FPos := FPos + 1;
  Result := FPos < Length(FRows);
end;

function TK0RowEnumerator.GetCurrent: TSqlRow;
begin
  Result := FRows[FPos];
end;

{ TK0RowSet }

constructor TK0RowSet.Create(const AColumns: TSqlColumnArray;
  const ARows: array of TSqlRow);
var
  I: Int;
begin
  inherited Create();
  FColumns := AColumns;
  SetLength(FRows, Length(ARows));
  for I := 0 to High(ARows) do
    FRows[I] := ARows[I];
  FClosed := False;
end;

function TK0RowSet.GetColumns: TSqlColumnArray;
begin
  Result := FColumns;
end;

procedure TK0RowSet.DoClose;
begin
  FClosed := True;
end;

function TK0RowSet.GetEnumerator: TSqlRowEnumerator;
begin
  Result := TK0RowEnumerator.Create(FRows);
end;

function TK0RowSet.ColumnCount: Int;
begin
  Result := Length(FColumns);
end;

function TK0RowSet.Column(AIndex: Int): TSqlColumn;
begin
  Result := FColumns[AIndex];
end;

{ TK0Statement }

constructor TK0Statement.Create;
begin
  inherited Create();
end;

function TK0Statement.Query: TSqlRowSet;
begin
  QueryCount := QueryCount + 1;
  Result := CannedRows;
end;

function TK0Statement.Query(const AOp: TSqlOperation): TSqlRowSet;
begin
  QueryCount := QueryCount + 1;
  Result := CannedRows;
end;

function TK0Statement.Exec: TSqlCommandResult;
begin
  ExecCount := ExecCount + 1;
  Result.HasRowsAffected := True;
  Result.RowsAffected := 1;
end;

function TK0Statement.Exec(const AOp: TSqlOperation): TSqlCommandResult;
begin
  ExecCount := ExecCount + 1;
  Result.HasRowsAffected := True;
  Result.RowsAffected := 1;
end;

{ TK0CommandSet }

constructor TK0CommandSet.Create;
begin
  inherited Create();
  OutcomeValue := scoPending;
  AddCount := 0;
  ExecCount := 0;
  Closed := False;
end;

function TK0CommandSet.GetOutcome: TSqlCommandSetOutcome;
begin
  Result := OutcomeValue;
end;

procedure TK0CommandSet.DoClose;
begin
  Closed := True;
end;

procedure TK0CommandSet.Add(const AStatement: TSqlStatement);
begin
  AddCount := AddCount + 1;
end;

procedure TK0CommandSet.Add(const ABatch: TBatchStatement);
begin
  AddCount := AddCount + 1;
end;

function TK0CommandSet.Exec: TSqlCommandResults;
begin
  ExecCount := ExecCount + 1;
  Result := TSqlCommandResults.Create();
end;

function TK0CommandSet.Exec(const AOp: TSqlOperation): TSqlCommandResults;
begin
  ExecCount := ExecCount + 1;
  Result := TSqlCommandResults.Create();
end;

{ TK0Transaction }

constructor TK0Transaction.Create(APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  CapturedPattern := APattern;
  Committed := False;
  RolledBack := False;
  Closed := False;
end;

function TK0Transaction.GetNamedVariablePattern: TSqlNamedVariablePattern;
begin
  Result := CapturedPattern;
end;

function TK0Transaction.GetState: TSqlTxState;
begin
  Result := stActive;
end;

function TK0Transaction.CreateCommandSet: TSqlCommandSet;
begin
  Result := TK0CommandSet.Create();
end;

function TK0Transaction.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
begin
  Result := TK0CommandSet.Create();
end;

function TK0Transaction.CreateCommandSet(const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
begin
  Result := TK0CommandSet.Create();
end;

function TK0Transaction.Prepare(const ASql: string): TSqlStatement;
begin
  Result := TK0Statement.Create();
end;

function TK0Transaction.PrepareBatch(const ASql: string): TBatchStatement;
begin
  Result := TBatchStatement.Create();
end;

function TK0Transaction.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result.HasRowsAffected := False;
  Result.RowsAffected := 0;
end;

function TK0Transaction.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
begin
  Result := TwoRows(TwoColumns());
end;

function TK0Transaction.Capability(
  AFactory: TSqlCapabilityFactory): TSqlCapability;
begin
  Result := nil;
end;

procedure TK0Transaction.Commit(const AOp: TSqlOperation);
begin
  Committed := True;
end;

procedure TK0Transaction.Rollback(const AOp: TSqlOperation);
begin
  RolledBack := True;
end;

procedure TK0Transaction.Close;
begin
  Closed := True;
end;

{ TK0Connection }

constructor TK0Connection.Create(APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  Pattern := APattern;
  Closed := False;
end;

function TK0Connection.GetNamedVariablePattern: TSqlNamedVariablePattern;
begin
  Result := Pattern;
end;

procedure TK0Connection.SetNamedVariablePattern(
  APattern: TSqlNamedVariablePattern);
begin
  Pattern := APattern;
end;

function TK0Connection.BeginTransaction(const AOptions: TSqlTxOptions;
  const AOp: TSqlOperation): TSqlTransaction;
begin
  Result := TK0Transaction.Create(Pattern);
end;

function TK0Connection.Capability(
  AFactory: TSqlCapabilityFactory): TSqlCapability;
begin
  Result := nil;
end;

procedure TK0Connection.Close;
begin
  Closed := True;
end;

function TK0Connection.CreateCommandSet: TSqlCommandSet;
begin
  Result := TK0CommandSet.Create();
end;

function TK0Connection.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
begin
  Result := TK0CommandSet.Create();
end;

function TK0Connection.CreateCommandSet(const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
begin
  Result := TK0CommandSet.Create();
end;

function TK0Connection.Prepare(const ASql: string): TSqlStatement;
begin
  Result := TK0Statement.Create();
  TK0Statement(Result).Sql := ASql;
  TK0Statement(Result).Pattern := Pattern;
end;

function TK0Connection.PrepareBatch(const ASql: string): TBatchStatement;
begin
  { The private constructor is reachable from outside the unit on the
    tested compilers; K0/T0 record this as a toolchain limitation. }
  Result := TBatchStatement.Create();
end;

function TK0Connection.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result.HasRowsAffected := False;
  Result.RowsAffected := 0;
end;

function TK0Connection.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
begin
  Result := TwoRows(TwoColumns());
end;

{ TK0Pool }

function TK0Pool.Acquire(const AOp: TSqlOperation): TSqlConnection;
begin
  AcquireCount := AcquireCount + 1;
  Result := TK0Connection.Create(DefaultPattern());
end;

function TK0Pool.CreateCommandSet: TSqlCommandSet;
begin
  Result := TK0CommandSet.Create();
end;

function TK0Pool.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
begin
  Result := TK0CommandSet.Create();
end;

function TK0Pool.CreateCommandSet(const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
begin
  Result := TK0CommandSet.Create();
end;

function TK0Pool.Prepare(const ASql: string): TSqlStatement;
begin
  Result := TK0Statement.Create();
end;

function TK0Pool.PrepareBatch(const ASql: string): TBatchStatement;
begin
  Result := TBatchStatement.Create();
end;

function TK0Pool.Exec(const ASql: string; const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result.HasRowsAffected := False;
  Result.RowsAffected := 0;
end;

function TK0Pool.Query(const ASql: string; const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
begin
  Result := TwoRows(TwoColumns());
end;

{ TK0NativeHandle }

function TK0NativeHandle.CountArgs(const AArgs: array of TSqlValue): Int;
var
  I: Int;
begin
  RequireLive();
  Result := 0;
  for I := 0 to High(AArgs) do
    Result := Result + 1;
end;

{ TK0NativeFactory }

function TK0NativeFactory.CreateCapability(
  AGuard: TSqlLeaseGuard): TSqlCapability;
begin
  LastGuard := AGuard;
  Result := TK0NativeHandle.Create(AGuard);
end;

{ TK0ContractTests }

procedure TK0ContractTests.TestPatternOrdinals;
begin
  AssertEquals('ColonPrefix is the default ordinal', 0, Ord(ColonPrefix));
  AssertEquals('AtPrefix ordinal', 1, Ord(AtPrefix));
  AssertEquals('Mustash ordinal', 2, Ord(Mustash));
end;

procedure TK0ContractTests.TestOutcomeDefault;
var
  Cmds: TK0CommandSet;
begin
  Cmds := TK0CommandSet.Create();
  AssertTrue('new set is pending', Cmds.Outcome = scoPending);
  AssertTrue('getter agrees', Cmds.GetOutcome() = scoPending);
end;

procedure TK0ContractTests.TestTypedNull;
var
  V: TSqlValue;
begin
  V := SqlNull(skInt64);
  AssertTrue('typed null exists', V.Exists);
  AssertTrue('typed null is null', V.IsNull);
  AssertTrue('typed null keeps its kind', V.SqlKind = skInt64);
  AssertEquals('standalone value has no name', '', V.Name);
  AssertEquals('standalone value has no ordinal', -1, V.Ordinal);
end;

procedure TK0ContractTests.TestMissing;
var
  V: TSqlValue;
begin
  V := SqlMissing();
  AssertTrue('missing does not exist', not V.Exists);
  AssertTrue('missing is not null', not V.IsNull);
  AssertTrue('missing kind is unknown', V.SqlKind = skUnknown);
  AssertEquals('missing has no name', '', V.Name);
  AssertEquals('missing ordinal is -1', -1, V.Ordinal);
end;

procedure TK0ContractTests.TestErrorVocabulary;
var
  E: ESqlBindingError;
begin
  E := ESqlBindingError.Create('bad bind', 'test', 'bind', '', 0, sdUsable);
  AssertTrue('binding error is an sql error', E is ESqlError);
  AssertEquals('driver name', 'test', E.DriverName);
  AssertEquals('operation', 'bind', E.Operation);
  AssertTrue('disposition', E.Disposition = sdUsable);
  AssertTrue('not-implemented is an sql error',
    ESqlNotImplemented.Create('x', 'd', 'o', '', 0, sdUsable) is ESqlError);
end;

procedure TK0ContractTests.TestTxOptionsDefault;
var
  O: TSqlTxOptions;
begin
  O := SqlDefaultTxOptions();
  AssertTrue('default isolation is driver default',
    O.Isolation = siDriverDefault);
  AssertTrue('default is not read-only', not O.ReadOnly);
end;

procedure TK0ContractTests.TestOperations;
var
  Op: TSqlOperation;
begin
  Op := SqlNoDeadline();
  AssertTrue('no deadline by default', not Op.HasDeadline);
  Op := SqlDeadline(123456789);
  AssertTrue('deadline stored', Op.HasDeadline);
  AssertEquals('deadline value', Int64(123456789), Op.DeadlineNs);
end;

procedure TK0ContractTests.TestSqlParam;
var
  P: TSqlParam;
begin
  P := SqlParam('id', SqlInt64(7));
  AssertEquals('param name', 'id', P.Name);
  AssertTrue('param kind', P.Value.SqlKind = skInt64);
end;

procedure TK0ContractTests.TestGuardRevocation;
var
  G: TSqlLeaseGuard;
  Raised: Boolean;
begin
  G := TSqlLeaseGuard.Create(7, 42);
  AssertTrue('guard is current', G.IsCurrent(7, 42));
  AssertTrue('wrong generation is stale', not G.IsCurrent(8, 42));
  AssertTrue('wrong owner is stale', not G.IsCurrent(7, 43));
  G.Check();
  G.Revoke();
  AssertTrue('revoked guard is stale', not G.IsCurrent(7, 42));
  Raised := False;
  try
    G.Check();
  except
    on E: ESqlStateError do
      Raised := True;
  end;
  AssertTrue('revoked guard raises', Raised);
end;

procedure TK0ContractTests.TestOwnerIdentity;
var
  A, B: TSqlOwner;
begin
  A := TSqlOwner.Create(NextOwnerId());
  B := TSqlOwner.Create(NextOwnerId());
  AssertTrue('owner matches itself', A.IsSame(A));
  AssertTrue('distinct owners differ', not A.IsSame(B));
  AssertTrue('nil never matches', not A.IsSame(nil));
  AssertTrue('ids are unique', A.Id <> B.Id);
end;

procedure TK0ContractTests.TestBindCommandCapturesPattern;
var
  S: TK0Session;
  Cmd: TSqlBoundCommand;
  B: array of TSqlBinding;
begin
  S := TK0Session.Create();
  SetLength(B, 1);
  B[0] := SqlNamedBinding('customer', SqlInt64(9));
  Cmd := S.BindCommand('select :x', Mustash, B);
  AssertEquals('sql passes through', 'select :x', Cmd.Sql);
  AssertTrue('pattern captured', Cmd.Pattern = Mustash);
  AssertEquals('binding count', 1, S.LastBindingCount);
  AssertEquals('binding count on command', 1, Length(Cmd.Binds));
  Cmd := S.BindCommand('select @x', AtPrefix, B);
  AssertTrue('at-pattern captured', S.LastPattern = AtPrefix);
  Cmd := S.BindCommand('select :x', ColonPrefix, B);
  AssertTrue('colon-pattern captured', S.LastPattern = ColonPrefix);
end;

procedure TK0ContractTests.TestBatchHookDefaultsToScalarFallback;
var
  S: TK0Session;
  Entries: array of TSqlBoundCommand;
  Res: TSqlCommandResults;
begin
  S := TK0Session.Create();
  SetLength(Entries, 0);
  AssertTrue('default hook declines', not S.TryExecBatch(Entries,
    SqlNoDeadline(), Res));
  AssertTrue('no results on decline', Res = nil);
end;

procedure TK0ContractTests.TestFactoriesReturnClassTypes;
var
  Conn: TK0Connection;
  DB: TSqlCommands;
  Stmt: TSqlStatement;
  Batch: TBatchStatement;
  Cmds: TSqlCommandSet;
  Res: TSqlCommandResults;
begin
  Conn := TK0Connection.Create(ColonPrefix);
  { Overloaded virtuals resolve through base-typed receivers only: a call
    through a concrete subclass type sees the base and override candidates
    as duplicates. The design's base-typed receiver rule is load-bearing. }
  DB := Conn;
  Stmt := DB.Prepare('select 1');
  AssertTrue('prepare returns a statement', Stmt is TSqlStatement);
  AssertTrue('prepare captures pattern',
    TK0Statement(Stmt).Pattern = ColonPrefix);
  Batch := DB.PrepareBatch('update t set a = :a');
  AssertTrue('prepare-batch returns a batch', Batch is TBatchStatement);
  Cmds := DB.CreateCommandSet();
  AssertTrue('set factory works', Cmds is TSqlCommandSet);
  Cmds.Add(Stmt);
  Cmds.Add(Batch);
  AssertEquals('both adds recorded', 2, TK0CommandSet(Cmds).AddCount);
  Res := Cmds.Exec();
  AssertTrue('exec returns a list', Res is TSqlCommandResults);
  AssertEquals('empty set maps to empty list', 0, Res.Count);
  Cmds := DB.CreateCommandSet('ship_order');
  AssertTrue('named set factory works', Cmds is TSqlCommandSet);
  Cmds := DB.CreateCommandSet('ship_order', SqlNoDeadline());
  AssertTrue('named set with op works', Cmds is TSqlCommandSet);
end;

procedure TK0ContractTests.TestBindSeamImplementedByS1;
var
  Conn: TK0Connection;
  Stmt: TSqlStatement;
  Snap: TSqlStatementSnapshot;
  I: Int64;
begin
  Conn := TK0Connection.Create(ColonPrefix);
  Stmt := Conn.Prepare('select :x');
  Stmt.Bind('x', Int64(1));
  Snap := Stmt.Snapshot();
  AssertEquals('S1 captures one binding', 1, Length(Snap.Bindings));
  AssertEquals('binding name kept', 'x', Snap.Bindings[0].Name);
  AssertTrue('binding is named', not Snap.Bindings[0].IsPositional);
  AssertTrue('bound value reads back', Snap.Bindings[0].Value.ReadInt64(I));
  AssertEquals('bound value is 1', Int64(1), I);
end;

procedure TK0ContractTests.TestNestedForIn;
var
  Rows: TSqlRowSet;
  Row: TSqlRow;
  Value: TSqlValue;
  RowCount, ValueCount, NullCount: Int;
begin
  Rows := TwoRows(TwoColumns());
  AssertEquals('two projected columns', 2, Rows.ColumnCount());
  AssertEquals('descriptor count matches', 2, Length(Rows.Columns));
  AssertEquals('first label', 'id', Rows.Column(0).Name);
  RowCount := 0;
  ValueCount := 0;
  NullCount := 0;
  for Row in Rows do
  begin
    RowCount := RowCount + 1;
    AssertEquals('row width matches projection', 2, Row.ColumnCount);
    for Value in Row do
    begin
      ValueCount := ValueCount + 1;
      if Value.IsNull then
        NullCount := NullCount + 1;
    end;
  end;
  AssertEquals('two rows visited', 2, RowCount);
  AssertEquals('four cells visited', 4, ValueCount);
  AssertEquals('one null cell', 1, NullCount);
  AssertTrue('negative index is missing, not null',
    not Row.GetItem(-1).Exists);
  AssertTrue('unknown label is missing, not null',
    not Row.GetItem('nope').Exists);
end;

procedure TK0ContractTests.TestCloseThroughClassAndInterface;
var
  Rows: TK0RowSet;
  C: ICloseable;
begin
  Rows := TwoRows(TwoColumns());
  AssertTrue('starts open', not Rows.Closed);
  Rows.Close();
  AssertTrue('class close reaches DoClose', Rows.Closed);
  Rows := TwoRows(TwoColumns());
  C := Rows;
  C.Close();
  AssertTrue('interface close reaches DoClose', Rows.Closed);
end;

procedure TK0ContractTests.TestPoolDefaultPattern;
var
  Pool: TK0Pool;
  Opts: TSqlPoolOptions;
  Conn: TSqlConnection;
  Tx: TSqlTransaction;
begin
  Opts := SqlDefaultPoolOptions();
  AssertTrue('pool default is colon prefix',
    Opts.NamedVariablePattern = ColonPrefix);
  Opts.NamedVariablePattern := AtPrefix;
  Pool := TK0Pool.Create(nil, Opts);
  AssertTrue('pool exposes its default',
    Pool.DefaultPattern() = AtPrefix);
  Conn := Pool.Acquire(SqlNoDeadline());
  AssertTrue('checkout starts with pool default',
    Conn.NamedVariablePattern = AtPrefix);
  Conn.NamedVariablePattern := Mustash;
  AssertTrue('checkout override sticks',
    Conn.NamedVariablePattern = Mustash);
  Tx := TK0Connection(Conn).BeginTransaction(SqlDefaultTxOptions(),
    SqlNoDeadline());
  AssertTrue('transaction captures pattern at begin',
    Tx.NamedVariablePattern = Mustash);
  AssertTrue('transaction starts active', Tx.State = stActive);
end;

procedure TK0ContractTests.TestCapabilityGuard;
var
  G: TSqlLeaseGuard;
  F: TK0NativeFactory;
  H: TK0NativeHandle;
  Args: array of TSqlValue;
  Raised: Boolean;
begin
  G := TSqlLeaseGuard.Create(3, 9);
  F := TK0NativeFactory.Create();
  H := TK0NativeHandle(F.CreateCapability(G));
  AssertTrue('factory saw the guard', F.LastGuard = G);
  SetLength(Args, 2);
  Args[0] := SqlInt64(1);
  Args[1] := SqlNull(skText);
  AssertEquals('open-array call counts args', 2, H.CountArgs(Args));
  G.Revoke();
  Raised := False;
  try
    H.CountArgs(Args);
  except
    on E: ESqlStateError do
      Raised := True;
  end;
  AssertTrue('stale handle is rejected', Raised);
end;

procedure TK0ContractTests.TestCommandResultsList;
var
  Res: TSqlCommandResults;
  R: TSqlCommandResult;
begin
  Res := TSqlCommandResults.Create();
  R.HasRowsAffected := True;
  R.RowsAffected := 1;
  Res.Add(R);
  R.HasRowsAffected := False;
  R.RowsAffected := 0;
  Res.Add(R);
  AssertEquals('one entry per add', 2, Res.Count);
  AssertTrue('first result known', Res[0].HasRowsAffected);
  AssertEquals('first count', Int64(1), Res[0].RowsAffected);
  AssertTrue('unknown count is distinct from zero',
    not Res[1].HasRowsAffected);
end;

procedure TK0ContractTests.TestSnapshotRecord;
var
  Snap: TSqlStatementSnapshot;
  B: array of TSqlBinding;
begin
  SetLength(B, 1);
  B[0] := SqlNamedBinding('id', SqlInt64(5));
  Snap.Sql := 'update orders set shipped = :flag where id = :id';
  Snap.Pattern := ColonPrefix;
  Snap.Bindings := B;
  AssertEquals('snapshot keeps sql',
    'update orders set shipped = :flag where id = :id', Snap.Sql);
  AssertTrue('snapshot keeps pattern', Snap.Pattern = ColonPrefix);
  AssertEquals('snapshot keeps bindings', 1, Length(Snap.Bindings));
  AssertEquals('snapshot keeps names', 'id', Snap.Bindings[0].Name);
end;

initialization
  RegisterTest(TK0ContractTests);
end.
