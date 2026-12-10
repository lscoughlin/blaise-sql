{ Sharing proof: a separate observed-side implementation on the
  existing public SQL types.

  TProofObservedPool retains an ordinary TSqlPool and
  TProofObservedConnection retains an ordinary TSqlConnection; both
  forward every call to the wrapped ordinary handle. No existing unit
  was modified to admit them: they use only the public interface
  sections of Sql.Client, Sql.Pool, Sql.Driver and Sql.Types. This is
  the same architecture used by Sql.Observability (observed-only
  concrete code wrapping the ordinary implementation): the real
  TSqlObservedPool/TSqlObservedConnection follow the same shape with
  real observation events around the forwarded calls.

  The wrappers use containment rather than inheritance because the
  pinned compiler does not resolve overload-group overrides declared
  in a unit built against the cached interface (see the toolchain
  note in the adjacent source examples). Calls to overload-group members route
  through the base static type — the same AsCommands idiom the
  library's own suites use at every CreateCommandSet call site. The
  inheritance shape itself is proved by source_proof/, which builds
  the deriving version from source. }

unit P0Observed;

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
  TProofObservedPool = class
  private
    FPool: TSqlPool;
  public
    constructor Create(APool: TSqlPool);
    function CreateCommandSet: TSqlCommandSet; overload;
    function CreateCommandSet(const ASavepointName: string): TSqlCommandSet;
      overload;
    function CreateCommandSet(const ASavepointName: string;
      const AOp: TSqlOperation): TSqlCommandSet; overload;
    function Prepare(const ASql: string): TSqlStatement;
    function PrepareBatch(const ASql: string): TBatchStatement;
    function Exec(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlCommandResult;
    function Query(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlRowSet;
    property WrappedPool: TSqlPool read FPool;
  end;

  { Observed-side direct handle. Retains the ordinary connection
    without owning it and exposes the same command surface. }
  TProofObservedConnection = class
  private
    FConn: TSqlConnection;
  public
    constructor Create(AConn: TSqlConnection);
    function GetNamedVariablePattern: TSqlNamedVariablePattern;
    procedure SetNamedVariablePattern(
      APattern: TSqlNamedVariablePattern);
    function BeginTransaction(const AOptions: TSqlTxOptions;
      const AOp: TSqlOperation): TSqlTransaction;
    function Capability(
      AFactory: TSqlCapabilityFactory): TSqlCapability;
    function CreateCommandSet: TSqlCommandSet; overload;
    function CreateCommandSet(const ASavepointName: string): TSqlCommandSet;
      overload;
    function CreateCommandSet(const ASavepointName: string;
      const AOp: TSqlOperation): TSqlCommandSet; overload;
    function Prepare(const ASql: string): TSqlStatement;
    function PrepareBatch(const ASql: string): TBatchStatement;
    function Exec(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlCommandResult;
    function Query(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlRowSet;
    procedure Close;
    property WrappedConnection: TSqlConnection read FConn;
  end;

implementation

function AsCommands(const DB: TSqlCommands): TSqlCommands;
begin
  Result := DB;
end;

{ TProofObservedPool }

constructor TProofObservedPool.Create(APool: TSqlPool);
begin
  inherited Create();
  FPool := APool;
end;

function TProofObservedPool.CreateCommandSet: TSqlCommandSet;
begin
  Result := AsCommands(FPool).CreateCommandSet();
end;

function TProofObservedPool.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
begin
  Result := AsCommands(FPool).CreateCommandSet(ASavepointName);
end;

function TProofObservedPool.CreateCommandSet(
  const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
begin
  Result := AsCommands(FPool).CreateCommandSet(ASavepointName, AOp);
end;

function TProofObservedPool.Prepare(const ASql: string): TSqlStatement;
begin
  Result := FPool.Prepare(ASql);
end;

function TProofObservedPool.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  Result := FPool.PrepareBatch(ASql);
end;

function TProofObservedPool.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result := FPool.Exec(ASql, AParams, AOp);
end;

function TProofObservedPool.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
begin
  Result := FPool.Query(ASql, AParams, AOp);
end;

{ TProofObservedConnection }

constructor TProofObservedConnection.Create(AConn: TSqlConnection);
begin
  inherited Create();
  FConn := AConn;
end;

function TProofObservedConnection.GetNamedVariablePattern:
  TSqlNamedVariablePattern;
begin
  Result := FConn.NamedVariablePattern;
end;

procedure TProofObservedConnection.SetNamedVariablePattern(
  APattern: TSqlNamedVariablePattern);
begin
  FConn.NamedVariablePattern := APattern;
end;

function TProofObservedConnection.BeginTransaction(
  const AOptions: TSqlTxOptions;
  const AOp: TSqlOperation): TSqlTransaction;
begin
  Result := FConn.BeginTransaction(AOptions, AOp);
end;

function TProofObservedConnection.Capability(
  AFactory: TSqlCapabilityFactory): TSqlCapability;
begin
  Result := FConn.Capability(AFactory);
end;

function TProofObservedConnection.CreateCommandSet: TSqlCommandSet;
begin
  Result := AsCommands(FConn).CreateCommandSet();
end;

function TProofObservedConnection.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
begin
  Result := AsCommands(FConn).CreateCommandSet(ASavepointName);
end;

function TProofObservedConnection.CreateCommandSet(
  const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
begin
  Result := AsCommands(FConn).CreateCommandSet(ASavepointName, AOp);
end;

function TProofObservedConnection.Prepare(
  const ASql: string): TSqlStatement;
begin
  Result := FConn.Prepare(ASql);
end;

function TProofObservedConnection.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  Result := FConn.PrepareBatch(ASql);
end;

function TProofObservedConnection.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  Result := FConn.Exec(ASql, AParams, AOp);
end;

function TProofObservedConnection.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
begin
  Result := FConn.Query(ASql, AParams, AOp);
end;

procedure TProofObservedConnection.Close;
begin
  FConn.Close();
end;

end.
