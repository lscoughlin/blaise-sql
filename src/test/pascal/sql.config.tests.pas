{
  blaise-sql — configuration tests.
  TOML -> TConfiguration/TPoolConfig, env expansion, SqlCreatePool
  against the fake driver. }

unit Sql.Config.Tests;

interface

uses
  blaise.testing, Sql.Client, Sql.Config, Sql.Driver, Sql.Pool,
  Sql.Test.Driver, Sql.Types, SysUtils;

type
  TConfigTests = class(TTestCase)
  published
    procedure TestRegistryFakeAndUnknown;
    procedure TestParseExampleShape;
    procedure TestEnvExpansionAndFailure;
    procedure TestParseErrors;
    procedure TestPoolConfigTypedGetters;
    procedure TestCreatePoolFromConfigAndMap;
    procedure TestAcquireUsesPoolDefaultFromConfig;
  end;

implementation

type
  TFakeConnectorFactory = class(TSqlConnectorFactory)
  public
    LastConfig: TPoolConfig;
    function CreateConnector(const AConfig: TPoolConfig):
      TSqlConnector; override;
  end;

var
  GFactory: TFakeConnectorFactory;

function TFakeConnectorFactory.CreateConnector(
  const AConfig: TPoolConfig): TSqlConnector;
begin
  LastConfig := AConfig;
  Result := TSqlFakeConnector.Create(nil);
end;

const
  ExampleToml =
    '[datasource.primary_db]'#10 +
    'type = "postgres"'#10 +
    'host = "db-primary.internal"'#10 +
    'port = 5432'#10 +
    'database = "app_prod"'#10 +
    'username = "app_user"'#10 +
    'password = "${HOME}"'#10 +
    'ssl_mode = "require"'#10 +
    'max_connections = 25'#10 +
    '[logging]'#10 +
    'level = "info"'#10;

procedure TConfigTests.TestRegistryFakeAndUnknown;
var
  F: TSqlConnectorFactory;
  Raised: Boolean;
begin
  SqlDriverRegistry().Register('fake', TFakeConnectorFactory.Create());
  AssertTrue('fake registered', SqlDriverRegistry().Has('fake'));
  AssertTrue('case-insensitive', SqlDriverRegistry().Has('FAKE'));
  F := SqlDriverRegistry().FactoryFor('Fake');
  AssertTrue('factory returned', F <> nil);
  GFactory := TFakeConnectorFactory(F);
  Raised := False;
  try
    SqlDriverRegistry().FactoryFor('nope');
  except
    on E: ESqlConfigError do
      Raised := True;
  end;
  AssertTrue('unknown type raises', Raised);
end;

procedure TConfigTests.TestParseExampleShape;
var
  C: TConfiguration;
  Map: TPoolConfig;
begin
  C := SqlParseConfiguration(ExampleToml);
  try
    AssertEquals('one datasource', 1, C.Count);
    AssertTrue('has primary', C.Has('primary_db'));
    Map := C.PoolConfig('primary_db');
    AssertEquals('type key', 'postgres', Map['type']);
    AssertEquals('host key', 'db-primary.internal', Map['host']);
    AssertEquals('port canonical', '5432', Map['port']);
    AssertEquals('max conn', '25', Map['max_connections']);
    AssertEquals('eight keys', 8, Map.Count);
  finally
    C.Free();
  end;
end;

procedure TConfigTests.TestEnvExpansionAndFailure;
var
  C: TConfiguration;
  Raised: Boolean;
begin
  C := SqlParseConfiguration(ExampleToml);
  try
    AssertEquals('password expanded from HOME',
      GetEnvironmentVariable('HOME'),
      C.PoolConfig('primary_db')['password']);
  finally
    C.Free();
  end;
  Raised := False;
  try
    C := SqlParseConfiguration(
      '[datasource.x]'#10'type = "fake"'#10 +
      'password = "${BLAISE_SQL_UNSET_VAR_9Z}"'#10);
    C.Free();
  except
    on E: ESqlConfigError do
      Raised := True;
  end;
  AssertTrue('unset env var fails closed', Raised);
end;

procedure TConfigTests.TestParseErrors;
var
  C: TConfiguration;
  Raised: Int;
begin
  Raised := 0;
  try
    C := SqlParseConfiguration('[datasource.x]'#10'host = "h"'#10);
    C.Free();
  except
    on E: ESqlConfigError do
      Raised := Raised + 1;
  end;
  try
    C := SqlParseConfiguration(
      '[datasource.x]'#10'type = "fake"'#10'tags = ["a"]'#10);
    C.Free();
  except
    on E: ESqlConfigError do
      Raised := Raised + 1;
  end;
  AssertEquals('missing type and array value rejected', 2, Raised);
end;

procedure TConfigTests.TestPoolConfigTypedGetters;
var
  Map: TPoolConfig;
  Raised: Boolean;
begin
  Map := TPoolConfig.Create();
  try
    Map.Add('port', '5432');
    Map.Add('flag', 'true');
    AssertEquals('int reads', 5432, Map.GetInt('port', 0));
    AssertEquals('absent defaults', 9, Map.GetInt('nope', 9));
    AssertTrue('bool reads', Map.GetBool('flag', False));
    Map.Add('bad', 'abc');
    Raised := False;
    try
      Map.GetInt('bad', 0);
    except
      on E: ESqlConfigError do
        Raised := True;
    end;
    AssertTrue('invalid int raises', Raised);
  finally
    Map.Free();
  end;
end;

procedure TConfigTests.TestCreatePoolFromConfigAndMap;
var
  C: TConfiguration;
  Pool: TSqlPool;
  Map: TPoolConfig;
begin
  if GFactory = nil then
    SqlDriverRegistry().Register('fake', TFakeConnectorFactory.Create());
  { The registry test normally runs first; keep this self-sufficient
    about the factory handle only when it already exists. }
  C := SqlParseConfiguration(
    '[datasource.primary_db]'#10'type = "fake"'#10 +
    'max_connections = 25'#10);
  try
    Pool := SqlCreatePool(C, 'primary_db');
    try
      AssertEquals('max sessions from file', 25,
        Pool.Options.MaxSessions);
    finally
      Pool.Free();
    end;
  finally
    C.Free();
  end;
  Map := TPoolConfig.Create();
  try
    Map.Add('type', 'fake');
    Pool := SqlCreatePool(Map);
    try
      AssertEquals('default max sessions', 10,
        Pool.Options.MaxSessions);
    finally
      Pool.Free();
    end;
  finally
    Map.Free();
  end;
end;

procedure TConfigTests.TestAcquireUsesPoolDefaultFromConfig;
var
  C: TConfiguration;
  Pool: TSqlPool;
  Conn: TSqlConnection;
begin
  C := SqlParseConfiguration(
    '[datasource.primary_db]'#10'type = "fake"'#10 +
    'acquire_timeout_ms = 5000'#10);
  try
    Pool := SqlCreatePool(C, 'primary_db');
    try
      AssertTrue('timeout mapped to pool default',
        Pool.Options.DefaultAcquireTimeoutMs = 5000);
      Conn := Pool.Acquire();
      try
        AssertTrue('parameterless acquire returns a connection',
          Conn <> nil);
      finally
        Conn.Free();
      end;
    finally
      Pool.Free();
    end;
  finally
    C.Free();
  end;
end;

initialization
  RegisterTest(TConfigTests);
end.
