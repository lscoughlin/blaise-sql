{ Source-built sharing proof: the deriving half of the sharing shape.

  TInheritObservedPool retains an ordinary TSqlPool and
  TInheritObservedConnection retains an ordinary TSqlConnection; both
  forward every call to the wrapped ordinary handle. No existing unit
  was modified to admit them: they use only the public interface
  sections of Sql.Client, Sql.Pool, Sql.Driver and Sql.Types. This is
  the same architecture used by Sql.Observability (observed-only
  concrete code wrapping the ordinary implementation): the real
  TSqlObservedPool/TSqlObservedConnection follow the same shape with
  real observation events around the forwarded calls.

  The wrappers derive from the existing command types; this variant
  builds from source alongside the ordinary units (the shape used by Sql.Observability inside the library build). Calls to overload-group members route
  through the base static type — the same AsCommands idiom the
  library's own suites use at every CreateCommandSet call site. The
  inheritance shape itself is exercised from installed units by the mixed consumer. }

unit P0Inherit;

interface

uses
  Sql.Client, Sql.Driver, Sql.Pool, Sql.Types, SysUtils;

{ Base-typed routing for overload-group members. The CreateCommandSet
  group is first declared on TSqlCommands; a call through a
  re-declaring subclass static type does not resolve on the pinned
  compiler, so every forward below routes through the base type. }
function AsCommands(const DB: TSqlCommands): TSqlCommands;

type
  { Observed-side pool handle. Retains the ordinary pool without
    owning it and exposes the same command surface. }
  TInheritObservedPool = class(TSqlCommands)
  private
    FPool: TSqlPool;
  public
    constructor Create(APool: TSqlPool);
    function CreateCommandSet: TSqlCommandSet; overload; override;
    function CreateCommandSet(const ASavepointName: string): TSqlCommandSet; override;
      overload;
    function CreateCommandSet(const ASavepointName: string;
      const AOp: TSqlOperation): TSqlCommandSet; overload; override;
    function Prepare(const ASql: string): TSqlStatement; override;
    function PrepareBatch(const ASql: string): TBatchStatement; override;
    function Exec(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlCommandResult; override;
    function Query(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlRowSet; override;
    property WrappedPool: TSqlPool read FPool;
  end;

  { Observed-side direct handle. Retains the ordinary connection
    without owning it and exposes the same command surface. }
  TInheritObservedConnection = class(TSqlConnection)
  private
    FConn: TSqlConnection;
  public
    constructor Create(AConn: TSqlConnection);
    function GetNamedVariablePattern: TSqlNamedVariablePattern; override;
    procedure SetNamedVariablePattern(
      APattern: TSqlNamedVariablePattern); override;
    function BeginTransaction(const AOptions: TSqlTxOptions;
      const AOp: TSqlOperation): TSqlTransaction; override;
    function Capability(
      AFactory: TSqlCapabilityFactory): TSqlCapability; override;
    function CreateCommandSet: TSqlCommandSet; overload; override;
    function CreateCommandSet(const ASavepointName: string): TSqlCommandSet; override;
      overload;
    function CreateCommandSet(const ASavepointName: string;
      const AOp: TSqlOperation): TSqlCommandSet; overload; override;
    function Prepare(const ASql: string): TSqlStatement; override;
    function PrepareBatch(const ASql: string): TBatchStatement; override;
    function Exec(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlCommandResult; override;
    function Query(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlRowSet; override;
    procedure Close; override;
    property WrappedConnection: TSqlConnection read FConn;
  end;

implementation

function AsCommands(const DB: TSqlCommands): TSqlCommands;
begin
  Result := DB;
end;

{ TInheritObservedPool }

constructor TInheritObservedPool.Create(APool: TSqlPool);
begin
  inherited Create();
  FPool := APool;
end;

function TInheritObservedPool.CreateCommandSet: TSqlCommandSet;
begin
  Result := AsCommands(FPool).CreateCommandSet();
end;

function TInheritObservedPool.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
begin
  Result := AsCommands(FPool).CreateCommandSet(ASavepointName);
end;

function TInheritObservedPool.CreateCommandSet(
  const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
begin
  Result := AsCommands(FPool).CreateCommandSet(ASavepointName, AOp);
end;

function TInheritObservedPool.Prepare(const ASql: string): TSqlStatement;
begin
  Result := FPool.Prepare(ASql);
end;

function TInheritObservedPool.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  Result := FPool.PrepareBatch(ASql);
end;

function TInheritObservedPool.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result := FPool.Exec(ASql, AParams, AOp);
end;

function TInheritObservedPool.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
begin
  Result := FPool.Query(ASql, AParams, AOp);
end;

{ TInheritObservedConnection }

constructor TInheritObservedConnection.Create(AConn: TSqlConnection);
begin
  inherited Create();
  FConn := AConn;
end;

function TInheritObservedConnection.GetNamedVariablePattern:
  TSqlNamedVariablePattern;
begin
  Result := FConn.NamedVariablePattern;
end;

procedure TInheritObservedConnection.SetNamedVariablePattern(
  APattern: TSqlNamedVariablePattern);
begin
  FConn.NamedVariablePattern := APattern;
end;

function TInheritObservedConnection.BeginTransaction(
  const AOptions: TSqlTxOptions;
  const AOp: TSqlOperation): TSqlTransaction;
begin
  Result := FConn.BeginTransaction(AOptions, AOp);
end;

function TInheritObservedConnection.Capability(
  AFactory: TSqlCapabilityFactory): TSqlCapability;
begin
  Result := FConn.Capability(AFactory);
end;

function TInheritObservedConnection.CreateCommandSet: TSqlCommandSet;
begin
  Result := AsCommands(FConn).CreateCommandSet();
end;

function TInheritObservedConnection.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
begin
  Result := AsCommands(FConn).CreateCommandSet(ASavepointName);
end;

function TInheritObservedConnection.CreateCommandSet(
  const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
begin
  Result := AsCommands(FConn).CreateCommandSet(ASavepointName, AOp);
end;

function TInheritObservedConnection.Prepare(
  const ASql: string): TSqlStatement;
begin
  Result := FConn.Prepare(ASql);
end;

function TInheritObservedConnection.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  Result := FConn.PrepareBatch(ASql);
end;

function TInheritObservedConnection.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result := FConn.Exec(ASql, AParams, AOp);
end;

function TInheritObservedConnection.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
begin
  Result := FConn.Query(ASql, AParams, AOp);
end;

procedure TInheritObservedConnection.Close;
begin
  FConn.Close();
end;

end.
