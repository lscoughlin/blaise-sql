{ blaise-sql — driver registry and TOML configuration.

  Unit Sql.Config owns the process-wide driver registry (factories only,
  no configuration state), the TConfiguration model over
  [datasource.<name>] TOML sections, TPoolConfig (a flat string map whose
  keys are exactly as in the file) and the SqlCreatePool factories.

  The core never interprets driver keys. Core-owned keys consumed for
  every driver by SqlCreatePool are max_connections (>= 1),
  named_variable_pattern (colon|at|mustash) and acquire_timeout_ms
  (>= 0). Connection factories reject keys they cannot honour.

  Environment-variable expansion in string values runs at read time and
  fails closed, naming the variable and section.key. Expanded values live
  in the map; configuration errors do not log them.

  Design context: docs/design.adoc. Application use: docs/userguide.adoc. }

unit Sql.Config;

interface

uses
  async.mutex, Generics.Collections, Sql.Client, Sql.Driver, Sql.Pool,
  Sql.Types, Streams, SysUtils, Toml.Reader, Toml.Types;

type
  { Configuration failure: parse shape, unknown type/name/key,
    bad value, unset environment variable. }
  ESqlConfigError = class(ESqlError)
  end;

  { One datasource section as a flat string map (C2). }
  TPoolConfig = class(TDictionary<string, string>)
  public
    function GetString(const AKey, ADefault: string): string;
    function GetInt(const AKey: string; ADefault: Int): Int;
    function GetBool(const AKey: string; ADefault: Boolean): Boolean;
    { True when present (even if empty); typed getters above raise
      on a present-but-invalid value and default only when absent. }
    function HasKey(const AKey: string): Boolean;
  end;

  { Whole file: named sections (file order) and their maps.
    Caller-owned; built pools do not retain it. }
  TConfiguration = class
  private
    FNames: array of string;
    FConfigs: array of TPoolConfig;
    function GetCount: Int;
  public
    destructor Destroy; override;
    { Reader seam (C2 builds these; factories may return subclasses
      that still store through here). }
    procedure AddSection(const AName: string; AConfig: TPoolConfig);
    function Names: TStringArray;
    function PoolConfig(const AName: string): TPoolConfig;
    function TryPoolConfig(const AName: string;
      out AConfig: TPoolConfig): Boolean;
    function Has(const AName: string): Boolean;
    property Count: Int read GetCount;
  end;

  { Driver-side factory for one type = "..." value. }
  TSqlConnectorFactory = class
  public
    function CreateConnector(const AConfig: TPoolConfig):
      TSqlConnector; virtual; abstract;
    { Typed configuration hook: drivers override to return their
      subclass populated from the same sections. }
    function CreateConfiguration: TConfiguration; virtual;
  end;

  TSqlDriverRegistry = class
  private
    FMutex: TMutex;
    FTypes: array of string;
    FFactors: array of TSqlConnectorFactory;
    function IndexOfType(const AType: string): Int;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Register(const AType: string;
      AFactory: TSqlConnectorFactory);
    function FactoryFor(const AType: string): TSqlConnectorFactory;
    function Has(const AType: string): Boolean;
    function RegisteredTypes: TStringArray;
  end;

function SqlDriverRegistry: TSqlDriverRegistry;

function SqlReadConfiguration(const APath: string): TConfiguration;
function SqlParseConfiguration(const AText: string): TConfiguration;

function SqlCreatePool(const AConfig: TConfiguration;
  const AName: string): TSqlPool; overload;
function SqlCreatePool(const APoolConfig: TPoolConfig): TSqlPool;
  overload;

{ Helpers shared with driver config units (P1). }
function SqlConfigError(const AMsg: string): ESqlConfigError;
procedure SqlCheckKnownKeys(const AConfig: TPoolConfig;
  const ASection: string; const AKnown: array of string);
function SqlExpandEnv(const AValue, AContext: string): string;

implementation

var
  GRegistry: TSqlDriverRegistry;

function SqlConfigError(const AMsg: string): ESqlConfigError;
begin
  Result := ESqlConfigError.Create(AMsg, 'blaise-sql', 'config', '', 0,
    sdUsable);
end;

function SqlDriverRegistry: TSqlDriverRegistry;
begin
  if GRegistry = nil then
    GRegistry := TSqlDriverRegistry.Create();
  Result := GRegistry;
end;

{ --- TPoolConfig ------------------------------------------------ }

function TPoolConfig.HasKey(const AKey: string): Boolean;
begin
  Result := ContainsKey(AKey);
end;

function TPoolConfig.GetString(const AKey, ADefault: string): string;
var
  V: string;
begin
  if TryGetValue(AKey, V) then
    Result := V
  else
    Result := ADefault;
end;

function TPoolConfig.GetInt(const AKey: string; ADefault: Int): Int;
var
  V: string;
  Wide: Int64;
begin
  if not TryGetValue(AKey, V) then
  begin
    Result := ADefault;
    Exit;
  end;
  if not TryStrToInt64(V, Wide) then
    raise SqlConfigError('configuration key "' + AKey +
      '" must be an integer, got "' + V + '"');
  Result := Int(Wide);
end;

function TPoolConfig.GetBool(const AKey: string; ADefault: Boolean): Boolean;
var
  V: string;
begin
  if not TryGetValue(AKey, V) then
  begin
    Result := ADefault;
    Exit;
  end;
  if SameText(V, 'true') then
    Result := True
  else if SameText(V, 'false') then
    Result := False
  else
    raise SqlConfigError('configuration key "' + AKey +
      '" must be true or false, got "' + V + '"');
end;

{ --- TConfiguration --------------------------------------------- }

destructor TConfiguration.Destroy;
var
  I: Int;
begin
  for I := 0 to High(FConfigs) do
    FConfigs[I].Free();
  inherited Destroy();
end;

function TConfiguration.GetCount: Int;
begin
  Result := Length(FNames);
end;

procedure TConfiguration.AddSection(const AName: string;
  AConfig: TPoolConfig);
begin
  if Has(AName) then
    raise SqlConfigError('duplicate datasource "' + AName + '"');
  SetLength(FNames, Length(FNames) + 1);
  FNames[High(FNames)] := AName;
  SetLength(FConfigs, Length(FConfigs) + 1);
  FConfigs[High(FConfigs)] := AConfig;
end;

function TConfiguration.Names: TStringArray;
var
  I: Int;
begin
  SetLength(Result, Length(FNames));
  for I := 0 to High(FNames) do
    Result[I] := FNames[I];
end;

function TConfiguration.Has(const AName: string): Boolean;
var
  C: TPoolConfig;
begin
  Result := TryPoolConfig(AName, C);
end;

function TConfiguration.TryPoolConfig(const AName: string;
  out AConfig: TPoolConfig): Boolean;
var
  I: Int;
begin
  for I := 0 to High(FNames) do
    if FNames[I] = AName then
    begin
      AConfig := FConfigs[I];
      Result := True;
      Exit;
    end;
  AConfig := nil;
  Result := False;
end;

function TConfiguration.PoolConfig(const AName: string): TPoolConfig;
var
  I: Int;
  List: string;
begin
  if TryPoolConfig(AName, Result) then
    Exit;
  List := '';
  for I := 0 to High(FNames) do
  begin
    if I > 0 then
      List := List + ', ';
    List := List + FNames[I];
  end;
  raise SqlConfigError('unknown datasource "' + AName +
    '" (configured: ' + List + ')');
end;

{ --- TSqlConnectorFactory --------------------------------------- }

function TSqlConnectorFactory.CreateConfiguration: TConfiguration;
begin
  Result := TConfiguration.Create();
end;

{ --- Registry ---------------------------------------------------- }

constructor TSqlDriverRegistry.Create;
begin
  inherited Create();
  FMutex := TMutex.Create();
end;

destructor TSqlDriverRegistry.Destroy;
var
  I: Int;
begin
  for I := 0 to High(FFactors) do
    FFactors[I].Free();
  FMutex.Free();
  inherited Destroy();
end;

function TSqlDriverRegistry.IndexOfType(const AType: string): Int;
var
  I: Int;
  Key: string;
begin
  Key := LowerCase(AType);
  for I := 0 to High(FTypes) do
    if FTypes[I] = Key then
    begin
      Result := I;
      Exit;
    end;
  Result := -1;
end;

procedure TSqlDriverRegistry.Register(const AType: string;
  AFactory: TSqlConnectorFactory);
var
  I: Int;
begin
  if AFactory = nil then
    raise SqlConfigError('cannot register a nil factory for "' +
      AType + '"');
  FMutex.Lock();
  try
    I := IndexOfType(AType);
    if I >= 0 then
    begin
      { Same class re-registering (initialization run twice) is a
        no-op; a different class for the same type is shadowing. }
      if FFactors[I].ClassName = AFactory.ClassName then
      begin
        AFactory.Free();
        Exit;
      end;
      raise SqlConfigError('driver type "' + LowerCase(AType) +
        '" is already registered by ' + FFactors[I].ClassName);
    end;
    SetLength(FTypes, Length(FTypes) + 1);
    FTypes[High(FTypes)] := LowerCase(AType);
    SetLength(FFactors, Length(FFactors) + 1);
    FFactors[High(FFactors)] := AFactory;
  finally
    FMutex.Unlock();
  end;
end;

function TSqlDriverRegistry.Has(const AType: string): Boolean;
begin
  FMutex.Lock();
  try
    Result := IndexOfType(AType) >= 0;
  finally
    FMutex.Unlock();
  end;
end;

function TSqlDriverRegistry.RegisteredTypes: TStringArray;
var
  I: Int;
begin
  FMutex.Lock();
  try
    SetLength(Result, Length(FTypes));
    for I := 0 to High(FTypes) do
      Result[I] := FTypes[I];
  finally
    FMutex.Unlock();
  end;
end;

function TSqlDriverRegistry.FactoryFor(
  const AType: string): TSqlConnectorFactory;
var
  I: Int;
  Types: TStringArray;
  List: string;
  J: Int;
begin
  FMutex.Lock();
  try
    I := IndexOfType(AType);
    if I >= 0 then
    begin
      Result := FFactors[I];
      Exit;
    end;
  finally
    FMutex.Unlock();
  end;
  Types := RegisteredTypes();
  List := '';
  for J := 0 to High(Types) do
  begin
    if J > 0 then
      List := List + ', ';
    List := List + Types[J];
  end;
  raise SqlConfigError('unknown driver type "' + AType +
    '" (registered: ' + List + ')');
end;

{ --- env expansion ---------------------------------------------- }

function SqlExpandEnv(const AValue, AContext: string): string;
var
  I, Start, Stop: Int;
  Name, EnvVal: string;
begin
  Result := '';
  I := 0;
  while I < Length(AValue) do
  begin
    if (Copy(AValue, I, 1) = '$') and (I + 1 < Length(AValue)) and
      (Copy(AValue, I + 1, 1) = '{') then
    begin
      Start := I + 2;
      Stop := Start;
      while (Stop < Length(AValue)) and
        (Copy(AValue, Stop, 1) <> '}') do
        Stop := Stop + 1;
      if Stop >= Length(AValue) then
        raise SqlConfigError('unterminated "${" in ' + AContext);
      Name := Copy(AValue, Start, Stop - Start);
      EnvVal := GetEnvironmentVariable(Name);
      if EnvVal = '' then
        raise SqlConfigError('environment variable "' + Name +
          '" is not set (referenced by ' + AContext + ')');
      Result := Result + EnvVal;
      I := Stop + 1;
    end
    else
    begin
      Result := Result + Copy(AValue, I, 1);
      I := I + 1;
    end;
  end;
end;

{ --- TOML reading ------------------------------------------------- }

procedure SqlCheckKnownKeys(const AConfig: TPoolConfig;
  const ASection: string; const AKnown: array of string);
var
  Keys: TList<string>;
  I, J: Int;
  Found: Boolean;
  K: string;
begin
  Keys := AConfig.Keys();
  try
    for I := 0 to Keys.Count - 1 do
    begin
      K := Keys[I];
      if (K = 'type') or (K = 'max_connections') or
        (K = 'named_variable_pattern') or
        (K = 'acquire_timeout_ms') then
        Continue;
      Found := False;
      for J := 0 to High(AKnown) do
        if AKnown[J] = K then
        begin
          Found := True;
          Break;
        end;
      if not Found then
        raise SqlConfigError('unknown configuration key "' + K +
          '" in datasource "' + ASection + '"');
    end;
  finally
    Keys.Free();
  end;
end;

function ValueText(AData: TTOMLData; const ASection, AKey: string): string;
begin
  if AData.IsString() then
    Result := SqlExpandEnv(AData.AsString, 'datasource.' + ASection +
      '.' + AKey)
  else if AData.IsInteger() then
    Result := IntToStr(AData.AsInt64)
  else if AData.IsFloat() then
    Result := AData.AsString
  else if AData.IsBoolean() then
  begin
    if AData.AsBoolean then
      Result := 'true'
    else
      Result := 'false';
  end
  else
    raise SqlConfigError('configuration key "' + AKey +
      '" in datasource "' + ASection +
      '" must be a scalar (string, integer, float or boolean)');
end;

procedure AddConfigSections(ARoot: TTOMLTable; AConfig: TConfiguration);
var
  DS: TTOMLTable;
  I, J: Int;
  Name, Key: string;
  Section: TTOMLTable;
  Map: TPoolConfig;
  Data: TTOMLData;
begin
  DS := ARoot.FindTable('datasource');
  if DS = nil then
    Exit;
  for I := 0 to DS.Count - 1 do
  begin
    Name := DS.GetName(I);
    Section := DS.FindTable(Name);
    if Section = nil then
      raise SqlConfigError('"datasource.' + Name +
        '" must be a table ([datasource.' + Name + '])');
    Map := TPoolConfig.Create();
    try
      for J := 0 to Section.Count - 1 do
      begin
        Key := Section.GetName(J);
        Data := Section.GetItem(J);
        Map.Add(Key, ValueText(Data, Name, Key));
      end;
    except
      Map.Free();
      raise;
    end;
    if not Map.HasKey('type') then
    begin
      Map.Free();
      raise SqlConfigError('datasource "' + Name +
        '" has no "type" key');
    end;
    AConfig.AddSection(Name, Map);
  end;
end;

function SqlParseAs(const AText: string;
  AConfig: TConfiguration): TConfiguration;
var
  Root: TTOMLTable;
begin
  Root := GetTOML(AText);
  try
    AddConfigSections(Root, AConfig);
  finally
    Root.Free();
  end;
  Result := AConfig;
end;

function SqlParseConfiguration(const AText: string): TConfiguration;
begin
  Result := SqlParseAs(AText, TConfiguration.Create());
end;

function ReadFileText(const APath: string): string;
var
  S: TFileInputStream;
  Buf: array of Byte;
  N, I: Int;
begin
  S := TFileInputStream.Create(APath);
  try
    SetLength(Buf, 65536);
    Result := '';
    repeat
      N := S.Read(@Buf[0], Length(Buf));
      for I := 0 to N - 1 do
        Result := Result + Chr(Buf[I]);
    until N = 0;
  finally
    S.Free();
  end;
end;

function SqlReadConfiguration(const APath: string): TConfiguration;
begin
  Result := SqlParseConfiguration(ReadFileText(APath));
end;

{ --- pool construction ------------------------------------------- }

function SqlCreatePool(const APoolConfig: TPoolConfig): TSqlPool;
var
  TypeName: string;
  Factory: TSqlConnectorFactory;
  Connector: TSqlConnector;
  Options: TSqlPoolOptions;
  MaxConn: Int;
  Pattern: string;
begin
  TypeName := APoolConfig.GetString('type', '');
  if TypeName = '' then
    raise SqlConfigError('pool configuration has no "type" key');
  Factory := SqlDriverRegistry().FactoryFor(TypeName);
  Connector := Factory.CreateConnector(APoolConfig);
  Options := SqlDefaultPoolOptions();
  MaxConn := APoolConfig.GetInt('max_connections', Options.MaxSessions);
  if MaxConn < 1 then
  begin
    Connector.Free();
    raise SqlConfigError('"max_connections" must be at least 1');
  end;
  Options.MaxSessions := MaxConn;
  Options.DefaultAcquireTimeoutMs :=
    APoolConfig.GetInt('acquire_timeout_ms', -1);
  if Options.DefaultAcquireTimeoutMs < -1 then
  begin
    Connector.Free();
    raise SqlConfigError('"acquire_timeout_ms" must be -1 or greater');
  end;
  Pattern := APoolConfig.GetString('named_variable_pattern', '');
  if Pattern = 'colon' then
    Options.NamedVariablePattern := ColonPrefix
  else if Pattern = 'at' then
    Options.NamedVariablePattern := AtPrefix
  else if Pattern = 'mustash' then
    Options.NamedVariablePattern := Mustash
  else if Pattern <> '' then
  begin
    Connector.Free();
    raise SqlConfigError('"named_variable_pattern" must be ' +
      'colon, at or mustash, got "' + Pattern + '"');
  end;
  Result := TSqlPool.Create(Connector, Options);
end;

function SqlCreatePool(const AConfig: TConfiguration;
  const AName: string): TSqlPool;
begin
  Result := SqlCreatePool(AConfig.PoolConfig(AName));
end;

initialization
  GRegistry := nil;

finalization
  if GRegistry <> nil then
  begin
    GRegistry.Free();
    GRegistry := nil;
  end;

end.
