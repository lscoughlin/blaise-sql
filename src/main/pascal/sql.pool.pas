{
  blaise-sql — pooled leases (card K0).

  Unit Sql.Pool publishes the pool options and the shareable TSqlPool
  subclass of TSqlCommands. One pool uses one configured connector and
  authentication identity; every new checkout starts with the pool's
  configured named-variable pattern, including when a physical session
  is reused. Admission, reset, retire and waiter handoff belong to
  card P1; every stub raises ESqlNotImplemented.
}

unit Sql.Pool;

interface

uses
  Sql.Client, Sql.Core, Sql.Driver, Sql.Types, SysUtils;

type
  TSqlPoolOptions = record
    NamedVariablePattern: TSqlNamedVariablePattern;
    MaxSessions: Int;
  end;

  { Shareable subclass of TSqlCommands. The pool is the object intended
    for simultaneous use; every other handle has exactly one logical
    owner at a time. }
  TSqlPool = class(TSqlCommands)
  private
    FConnector: TSqlConnector;
    FOptions: TSqlPoolOptions;
    FOwner: TSqlOwner;
  public
    constructor Create(AConnector: TSqlConnector;
      const AOptions: TSqlPoolOptions);
    property Options: TSqlPoolOptions read FOptions;
    function DefaultPattern: TSqlNamedVariablePattern;
    function Acquire(const AOp: TSqlOperation): TSqlConnection;
      virtual; abstract;
  end;

function SqlDefaultPoolOptions: TSqlPoolOptions;

implementation

function NotYet(const AWhat: string): ESqlNotImplemented;
begin
  Result := ESqlNotImplemented.Create(AWhat + ' is not implemented yet',
    'blaise-sql', AWhat, '', 0, sdUsable);
end;

function SqlDefaultPoolOptions: TSqlPoolOptions;
begin
  Result.NamedVariablePattern := ColonPrefix;
  Result.MaxSessions := 10;
end;

constructor TSqlPool.Create(AConnector: TSqlConnector;
  const AOptions: TSqlPoolOptions);
begin
  inherited Create();
  FConnector := AConnector;
  FOptions := AOptions;
  FOwner := TSqlOwner.Create(NextOwnerId());
end;

function TSqlPool.DefaultPattern: TSqlNamedVariablePattern;
begin
  Result := FOptions.NamedVariablePattern;
end;

end.
