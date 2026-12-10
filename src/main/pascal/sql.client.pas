{ blaise-sql — public commands and handles.

  Unit Sql.Client publishes the public command factories, prepared and
  batch statements, command sets, row sets, rows, value/row enumerators,
  direct connections, transactions, guarded capabilities and SqlConnect.

  Prepared-statement Bind methods and BindTextStream return the prepared
  statement so calls can be chained. AddBatch is declared on the prepared
  statement so a chain can queue a batch entry; its base implementation
  rejects non-batch statements, while TBatchStatement performs the queue
  snapshot and clear.

  A connection carries DefaultOperation and DefaultTxOptions for its
  parameterless BeginTransaction overload. A transaction records the
  operation supplied when it was created, and its parameterless Commit
  overload uses that recorded operation.

  Design context: docs/design.adoc. Application use: docs/userguide.adoc. }

unit Sql.Client;

interface

uses
  DateUtils, Json.Types, Numerics.Decimal, Sql.Core, Sql.Driver, Sql.Types,
  Streams, SysUtils, Uuid, Xml.Types;

type
  TSqlValueEnumerator = class
  public
    function MoveNext: Boolean; virtual; abstract;
    function GetCurrent: TSqlValue; virtual; abstract;
    property Current: TSqlValue read GetCurrent;
  end;

  TSqlRow = class
  private
    function GetIndexedItem(AIndex: Int): TSqlValue;
  protected
    function GetColumnCount: Int; virtual; abstract;
    function GetColumns: TSqlColumnArray; virtual; abstract;
    function GetNames: TStringArray; virtual; abstract;
  public
    property ColumnCount: Int read GetColumnCount;
    property Columns: TSqlColumnArray read GetColumns;
    property Names: TStringArray read GetNames;
    function GetEnumerator: TSqlValueEnumerator; virtual; abstract;
    function GetItem(AIndex: Int): TSqlValue; overload; virtual; abstract;
    function GetItem(const AName: string): TSqlValue; overload;
      virtual; abstract;
    property Items[AIndex: Int]: TSqlValue read GetIndexedItem; default;

    function Has(AIndex: Int): Boolean; overload;
    function Has(const AName: string): Boolean; overload;
    function ReadString(AIndex: Int; out AValue: string): Boolean; overload;
    function ReadString(const AName: string; out AValue: string): Boolean;
      overload;
    function ReadString(AIndex: Int; out AValues: TStringArray): Boolean;
      overload;
    function ReadString(const AName: string; out AValues: TStringArray): Boolean;
      overload;
    function ReadBoolean(AIndex: Int; out AValue: Boolean): Boolean; overload;
    function ReadBoolean(const AName: string; out AValue: Boolean): Boolean;
      overload;
    function ReadBoolean(AIndex: Int; out AValues: TBooleanArray): Boolean;
      overload;
    function ReadBoolean(const AName: string; out AValues: TBooleanArray): Boolean;
      overload;
    function ReadInt64(AIndex: Int; out AValue: Int64): Boolean; overload;
    function ReadInt64(const AName: string; out AValue: Int64): Boolean;
      overload;
    function ReadInt64(AIndex: Int; out AValues: TInt64Array): Boolean;
      overload;
    function ReadInt64(const AName: string; out AValues: TInt64Array): Boolean;
      overload;
    function ReadUInt64(AIndex: Int; out AValue: UInt64): Boolean; overload;
    function ReadUInt64(const AName: string; out AValue: UInt64): Boolean;
      overload;
    function ReadUInt64(AIndex: Int; out AValues: TUInt64Array): Boolean;
      overload;
    function ReadUInt64(const AName: string; out AValues: TUInt64Array): Boolean;
      overload;
    function ReadFloat64(AIndex: Int; out AValue: Float64): Boolean; overload;
    function ReadFloat64(const AName: string; out AValue: Float64): Boolean;
      overload;
    function ReadFloat64(AIndex: Int; out AValues: TFloat64Array): Boolean;
      overload;
    function ReadFloat64(const AName: string; out AValues: TFloat64Array): Boolean;
      overload;
    function ReadDecimal(AIndex: Int; out ADecimal: TDecimal): Boolean;
      overload;
    function ReadDecimal(const AName: string; out ADecimal: TDecimal): Boolean;
      overload;
    function ReadDecimal(AIndex: Int; out AValues: TDecimalArray): Boolean;
      overload;
    function ReadDecimal(const AName: string; out AValues: TDecimalArray): Boolean;
      overload;
    function ReadUuid(AIndex: Int; out AValue: TUuid): Boolean; overload;
    function ReadUuid(const AName: string; out AValue: TUuid): Boolean;
      overload;
    function ReadUuid(AIndex: Int; out AValues: TUuidArray): Boolean; overload;
    function ReadUuid(const AName: string; out AValues: TUuidArray): Boolean;
      overload;
    function ReadDate(AIndex: Int; out AValue: TDate): Boolean; overload;
    function ReadDate(const AName: string; out AValue: TDate): Boolean;
      overload;
    function ReadDate(AIndex: Int; out AValues: TDateArray): Boolean; overload;
    function ReadDate(const AName: string; out AValues: TDateArray): Boolean;
      overload;
    function ReadTime(AIndex: Int; out AValue: TTime): Boolean; overload;
    function ReadTime(const AName: string; out AValue: TTime): Boolean;
      overload;
    function ReadTime(AIndex: Int; out AValues: TTimeArray): Boolean; overload;
    function ReadTime(const AName: string; out AValues: TTimeArray): Boolean;
      overload;
    function ReadDateTime(AIndex: Int; out AValue: TDateTime): Boolean;
      overload;
    function ReadDateTime(const AName: string; out AValue: TDateTime): Boolean;
      overload;
    function ReadDateTime(AIndex: Int; out AValues: TDateTimeArray): Boolean;
      overload;
    function ReadDateTime(const AName: string; out AValues: TDateTimeArray): Boolean;
      overload;
    function ReadInstant(AIndex: Int; out AValue: TInstant): Boolean; overload;
    function ReadInstant(const AName: string; out AValue: TInstant): Boolean;
      overload;
    function ReadInstant(AIndex: Int; out AValues: TInstantArray): Boolean;
      overload;
    function ReadInstant(const AName: string; out AValues: TInstantArray): Boolean;
      overload;
    function ReadDuration(AIndex: Int; out AValue: TDuration): Boolean;
      overload;
    function ReadDuration(const AName: string; out AValue: TDuration): Boolean;
      overload;
    function ReadDuration(AIndex: Int; out AValues: TDurationArray): Boolean;
      overload;
    function ReadDuration(const AName: string; out AValues: TDurationArray): Boolean;
      overload;
    function ReadOriginalOffset(AIndex: Int;
      out AValue: TTimeZoneOffset): Boolean; overload;
    function ReadOriginalOffset(const AName: string;
      out AValue: TTimeZoneOffset): Boolean; overload;
    function ReadStream(AIndex: Int; out AValue: IInputStream): Boolean;
      overload;
    function ReadStream(const AName: string;
      out AValue: IInputStream): Boolean; overload;
    function ReadTextStream(AIndex: Int; out AValue: TStreamReader): Boolean;
      overload;
    function ReadTextStream(const AName: string;
      out AValue: TStreamReader): Boolean; overload;
    function ReadJSONObject(AIndex: Int; out AValue: TJSONObject): Boolean;
      overload;
    function ReadJSONObject(const AName: string;
      out AValue: TJSONObject): Boolean; overload;
    function ReadXMLDocument(AIndex: Int; out AValue: TXMLDocument): Boolean;
      overload;
    function ReadXMLDocument(const AName: string;
      out AValue: TXMLDocument): Boolean; overload;
  end;

  TSqlRowEnumerator = class
  public
    function MoveNext: Boolean; virtual; abstract;
    function GetCurrent: TSqlRow; virtual; abstract;
    property Current: TSqlRow read GetCurrent;
  end;

  TSqlRowSet = class(TObject, ICloseable)
  protected
    function GetColumns: TSqlColumnArray; virtual; abstract;
    procedure DoClose; virtual; abstract;
  public
    procedure Close;
    property Columns: TSqlColumnArray read GetColumns;
    function GetEnumerator: TSqlRowEnumerator; virtual; abstract;
    function ColumnCount: Int; virtual; abstract;
    function Column(AIndex: Int): TSqlColumn; virtual; abstract;
  end;

  { Shared binder. Implemented once here (card S1 owns the bodies);
    both statement siblings inherit every overload. The statement keeps
    the originating owner, the SQL, the marker pattern captured at
    preparation and the current bindings in bind order. Every Bind
    converts its typed argument first and replaces the slot atomically:
    a failed conversion or stream snapshot leaves the prior binding
    intact. Binding Missing raises; typed NULL binds intentionally. }
  TSqlPreparedStatement = class
  protected
    FOwner: TSqlOwner;
    FSql: string;
    FPattern: TSqlNamedVariablePattern;
    FBindings: array of TSqlBinding;
    constructor Create;
    procedure InitBindings(AOwner: TSqlOwner; const ASql: string;
      APattern: TSqlNamedVariablePattern);
    procedure SetBinding(const ABinding: TSqlBinding);
    procedure ClearBindings;
  public
    { Detached capture of the SQL, captured pattern and current bindings
      in bind order. Rebasing, AddBatch and command-set Add all build on
      this; rebinding afterwards leaves the snapshot intact. }
    function Snapshot: TSqlStatementSnapshot;
    function Bind(APosition: Int; const AValue: TSqlValue): TSqlPreparedStatement; overload;
    function Bind(APosition: Int; const AValues: array of string): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValues: array of string): TSqlPreparedStatement;
      overload;
    function Bind(APosition: Int; const AValues: array of Boolean): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValues: array of Boolean): TSqlPreparedStatement;
      overload;
    function Bind(APosition: Int; const AValues: array of Int64): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValues: array of Int64): TSqlPreparedStatement;
      overload;
    function Bind(APosition: Int; const AValues: array of UInt64): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValues: array of UInt64): TSqlPreparedStatement;
      overload;
    function Bind(APosition: Int; const AValues: array of Float64): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValues: array of Float64): TSqlPreparedStatement;
      overload;
    function Bind(APosition: Int; const AValues: array of TDecimal): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValues: array of TDecimal): TSqlPreparedStatement;
      overload;
    function Bind(APosition: Int; const AValues: array of TUuid): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValues: array of TUuid): TSqlPreparedStatement;
      overload;
    function Bind(APosition: Int; const AValues: array of TDate): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValues: array of TDate): TSqlPreparedStatement;
      overload;
    function Bind(APosition: Int; const AValues: array of TTime): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValues: array of TTime): TSqlPreparedStatement;
      overload;
    function Bind(APosition: Int; const AValues: array of TDateTime): TSqlPreparedStatement;
      overload;
    function Bind(const AName: string; const AValues: array of TDateTime): TSqlPreparedStatement;
      overload;
    function Bind(APosition: Int; const AValues: array of TInstant): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValues: array of TInstant): TSqlPreparedStatement;
      overload;
    function Bind(APosition: Int; const AValues: array of TDuration): TSqlPreparedStatement;
      overload;
    function Bind(const AName: string; const AValues: array of TDuration): TSqlPreparedStatement;
      overload;
    function Bind(const AName: string; const AValue: TSqlValue): TSqlPreparedStatement; overload;
    function Bind(const AName: string; AValue: Boolean): TSqlPreparedStatement; overload;
    function Bind(const AName: string; AValue: Int64): TSqlPreparedStatement; overload;
    function Bind(const AName: string; AValue: UInt64): TSqlPreparedStatement; overload;
    function Bind(const AName: string; AValue: Float64): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValue: string): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValue: array of Byte): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValue: TDecimal): TSqlPreparedStatement; overload;
    function Bind(APosition: Int; const AValue: TUuid): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValue: TUuid): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValue: TDate): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValue: TTime): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValue: TDateTime): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValue: TInstant): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValue: TDuration): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValue: TInstant;
      const AOriginalOffset: TTimeZoneOffset): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValue: IInputStream): TSqlPreparedStatement; overload;
    function BindTextStream(const AName: string; const AValue: IInputStream): TSqlPreparedStatement;
    function Bind(const AName: string; const AValue: TJSONObject): TSqlPreparedStatement; overload;
    function Bind(const AName: string; const AValue: TXMLDocument): TSqlPreparedStatement; overload;
    { Fluent queue step: only a batch statement queues entries.
      The base implementation raises; TBatchStatement overrides.
      Declared here so Bind(...).AddBatch() chains on any prepared
      statement handle. }
    function AddBatch: TSqlPreparedStatement; virtual;
  end;

  TSqlStatement = class(TSqlPreparedStatement)
  public
    function Query: TSqlRowSet; overload; virtual; abstract;
    function Query(const AOp: TSqlOperation): TSqlRowSet; overload;
      virtual; abstract;
    function Exec: TSqlCommandResult; overload; virtual; abstract;
    function Exec(const AOp: TSqlOperation): TSqlCommandResult; overload;
      virtual; abstract;
  end;

  TBatchStatement = class(TSqlPreparedStatement)
  private
    constructor Create;
    FQueue: TSqlStatementSnapshotArray;
  public
    { Append an owned snapshot of the current bindings, then clear them.
      Performs no I/O. Card S2 owns batch execution; card C1 owns
      set-level capture of the queue. }
    function AddBatch: TSqlPreparedStatement; override;
    { Number of queued entries. }
    function QueuedCount: Int;
    { One queued entry by zero-based position. }
    function QueuedEntry(AIndex: Int): TSqlStatementSnapshot;
    { Take the whole queue and clear it. Batch Exec consumes entries
      through this so a submission can never replay. }
    function DetachQueue: TSqlStatementSnapshotArray;
    { Card S2: validate every entry, detach the queue and dispatch
      (optional driver batch path, else one Exec per entry in order).
      The base default raises; concrete owners override. }
    function Exec: TSqlCommandResultArray; overload; virtual;
    function Exec(const AOp: TSqlOperation): TSqlCommandResultArray; overload;
      virtual;
  end;

  TSqlCommandSet = class(TObject, ICloseable)
  protected
    procedure DoClose; virtual; abstract;
  public
    procedure Close;
    function GetOutcome: TSqlCommandSetOutcome; virtual; abstract;
    property Outcome: TSqlCommandSetOutcome read GetOutcome;
    procedure Add(const AStatement: TSqlStatement); overload; virtual; abstract;
    procedure Add(const ABatch: TBatchStatement); overload; virtual; abstract;
    function Exec: TSqlCommandResultArray; overload; virtual; abstract;
    function Exec(const AOp: TSqlOperation): TSqlCommandResultArray; overload;
      virtual; abstract;
  end;

  { Driver-supplied extension factory. The factory receives the core-owned
    lease guard for the checkout and mints a capability handle bound to
    that generation; a retained handle goes stale with its checkout. }
  TSqlCapability = class
  protected
    FGuard: TSqlLeaseGuard;
    procedure RequireLive;
  public
    constructor Create(AGuard: TSqlLeaseGuard);
  end;

  TSqlCapabilityFactory = class
    function CreateCapability(AGuard: TSqlLeaseGuard): TSqlCapability;
      virtual; abstract;
  end;

  TSqlTransaction = class;

  TSqlCommands = class
  protected
    { The operation parameterless overloads on this owner use.
      Connection: its DefaultOperation. Transaction: the operation
      it was created with. Pool: the pool default. Base: no deadline. }
    function GetDefaultOperation: TSqlOperation; virtual;
  public
    { FX3 (lsc/plan/sql-fix/fixes.adoc): the two shorter forms are
      concrete and delegate to the full form, so a subclass that
      overrides only the full form (the only cross-unit override the
      compiler currently matches) still has every vtable slot
      pointing at a defined symbol. Previously all three were
      abstract and a partial subclass left abstract symbols
      undefined at Mach-O link time. Subclasses that override all
      three are unaffected. }
    function CreateCommandSet: TSqlCommandSet; overload; virtual;
    function CreateCommandSet(const ASavepointName: string): TSqlCommandSet;
      overload; virtual;
    function CreateCommandSet(const ASavepointName: string;
      const AOp: TSqlOperation): TSqlCommandSet; overload; virtual; abstract;
    function Prepare(const ASql: string): TSqlStatement; virtual; abstract;
    function PrepareBatch(const ASql: string): TBatchStatement;
      virtual; abstract;
    function Exec(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlCommandResult; overload;
      virtual; abstract;
    { One-shot with this owner's default operation. }
    function Exec(const ASql: string; const AParams: array of TSqlParam):
      TSqlCommandResult; overload;
    function Query(const ASql: string; const AParams: array of TSqlParam;
      const AOp: TSqlOperation): TSqlRowSet; overload;
      virtual; abstract;
    { One-shot with this owner's default operation. }
    function Query(const ASql: string; const AParams: array of TSqlParam):
      TSqlRowSet; overload;
  end;

  { One exclusive checkout: either a pooled borrow or a directly opened
    session. The pattern selects the spelling for ordinary SQL on this
    checkout; prepares capture it at preparation time. }
  TSqlConnection = class(TSqlCommands)
  private
    FDefaultOperation: TSqlOperation;
    FDefaultTxOptions: TSqlTxOptions;
  protected
    function GetNamedVariablePattern: TSqlNamedVariablePattern;
      virtual; abstract;
    procedure SetNamedVariablePattern(
      APattern: TSqlNamedVariablePattern); virtual; abstract;
  public
    property NamedVariablePattern: TSqlNamedVariablePattern
      read GetNamedVariablePattern write SetNamedVariablePattern;
    { Defaults used by the parameterless BeginTransaction below.
      Both start as the library defaults (SqlNoDeadline /
      SqlDefaultTxOptions); set them per connection. }
    property DefaultOperation: TSqlOperation read FDefaultOperation
      write FDefaultOperation;
    property DefaultTxOptions: TSqlTxOptions read FDefaultTxOptions
      write FDefaultTxOptions;
    { Begin with this connection's DefaultTxOptions and
      DefaultOperation; the transaction remembers that operation. }
    function GetDefaultOperation: TSqlOperation; override;
    function BeginTransaction: TSqlTransaction; overload;
    { Begin with default tx options and the given operation. }
    function BeginTransaction(const AOp: TSqlOperation): TSqlTransaction;
      overload;
    { Begin with the given tx options and the default operation. }
    function BeginTransaction(const AOptions: TSqlTxOptions):
      TSqlTransaction; overload;
    function BeginTransaction(const AOptions: TSqlTxOptions;
      const AOp: TSqlOperation): TSqlTransaction; overload;
      virtual; abstract;
    function Capability(
      AFactory: TSqlCapabilityFactory): TSqlCapability; virtual; abstract;
    procedure Close; virtual; abstract;
  end;

  { Carries the right to commit or roll back. Captures the checkout's
    pattern at begin; the transaction handle also carries the terminal
    commit/rollback/unknown state (card T1). }
  TSqlTransaction = class(TSqlCommands)
  protected
    { The operation this transaction was created with, recorded by
      its BeginTransaction factory (SetBeginOperation). }
    FBeginOperation: TSqlOperation;
    function GetNamedVariablePattern: TSqlNamedVariablePattern;
      virtual; abstract;
    function GetState: TSqlTxState; virtual; abstract;
  public
    property NamedVariablePattern: TSqlNamedVariablePattern
      read GetNamedVariablePattern;
    property State: TSqlTxState read GetState;
    { The operation recorded at BeginTransaction time. }
    property BeginOperation: TSqlOperation read FBeginOperation;
    { Factory seam: BeginTransaction implementations record the
      creation operation here. Application code does not call this. }
    procedure SetBeginOperation(const AOp: TSqlOperation);
    function Capability(
      AFactory: TSqlCapabilityFactory): TSqlCapability; virtual; abstract;
    function GetDefaultOperation: TSqlOperation; override;
    { Commit using the operation this transaction was created with. }
    procedure Commit; overload;
    { Roll back using the operation this transaction was created with. }
    procedure Rollback; overload;
    procedure Commit(const AOp: TSqlOperation); overload;
      virtual; abstract;
    procedure Rollback(const AOp: TSqlOperation); overload;
      virtual; abstract;
    procedure Close; virtual; abstract;
  end;

function SqlConnect(AConnector: TSqlConnector): TSqlConnection; overload;
function SqlConnect(AConnector: TSqlConnector;
  const AOp: TSqlOperation): TSqlConnection; overload;

implementation

uses
  async.fibers, Sql.Leases, Sql.RowSets, Sql.Sets;

type
  TSqlDirectTransaction = class;

  { Direct (non-pooled) checkout. Owns one physical session, one owner
    identity, a session-bound execution port and the L1 checkout that
    carries the single active wire operation and the single attached
    cursor. Card X1 owns this route; pool, transaction and command-set
    owners arrive with cards P1, T1, C1/C2 and reuse the same port.
    Query results are R2 cursor row sets streaming on the checkout
    (card R2 owns rows and row sets); a settled checkout is replaced
    with a fresh generation, and superseded generations stay alive
    until the connection is destroyed so retained row sets keep
    raising ESqlStateError instead of touching a freed checkout.
    Card T1 adds the single active transaction slot; cards C1/C2 add
    the set-execution busy mark. }
  TSqlDirectConnection = class(TSqlConnection)
  private
    FConnector: TSqlConnector;
    FSession: TSqlDriverSession;
    FPort: TSqlSessionPort;
    FOwner: TSqlOwner;
    FCheckout: TSqlCheckout;
    FRetired: array of TSqlCheckout;
    FGeneration: Int64;
    FPattern: TSqlNamedVariablePattern;
    FTx: TSqlDirectTransaction;
    FSetBusy: Boolean;
    FClosed: Boolean;
    procedure RequireNoTx(const AOp: string);
  public
    constructor Create(AConnector: TSqlConnector;
      ASession: TSqlDriverSession; APattern: TSqlNamedVariablePattern);
    destructor Destroy; override;
    procedure RequireOpen(const AOp: string);
    procedure RequireIdle(const AOp: string);
    procedure EnsureLiveCheckout;
    function WrapCursor(ACursor: TSqlDriverCursor;
      const AOp: TSqlOperation): TSqlRowSet;
    function ExecSnapshot(const ASnap: TSqlStatementSnapshot;
      const AOp: TSqlOperation): TSqlCommandResult;
    function OpenSnapshot(const ASnap: TSqlStatementSnapshot;
      const AOp: TSqlOperation): TSqlDriverCursor;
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
    procedure SetNamedVariablePattern(
      APattern: TSqlNamedVariablePattern); override;
    function BeginTransaction(const AOptions: TSqlTxOptions;
      const AOp: TSqlOperation): TSqlTransaction; override;
    function Capability(
      AFactory: TSqlCapabilityFactory): TSqlCapability; override;
    procedure Close; override;
  end;

  { Statement bound to one direct checkout. Uses the inherited S1
    bindings; execution goes through the checkout's guarded port.
    Card T1 adds the optional transaction binding: a transaction
    statement checks its transaction's liveness on every call, so the
    handle goes stale when the transaction ends. }
  TSqlDirectStatement = class(TSqlStatement)
  private
    FConn: TSqlDirectConnection;
    FTxTracker: TSqlTxTracker;
  public
    constructor Create(AConn: TSqlDirectConnection; const ASql: string;
      APattern: TSqlNamedVariablePattern);
    constructor CreateOwned(AConn: TSqlDirectConnection;
      AOwner: TSqlOwner; ATx: TSqlTxTracker; const ASql: string;
      APattern: TSqlNamedVariablePattern);
    procedure RequireTxUsable(const AOp: string);
    function Query: TSqlRowSet; overload; override;
    function Query(const AOp: TSqlOperation): TSqlRowSet; overload;
      override;
    function Exec: TSqlCommandResult; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResult; overload;
      override;
  end;

  { Batch sibling bound to one direct checkout. AddBatch is the shared
    S1 primitive; card S2 implements Exec: pure preflight of every
    entry with the queue intact, then detach and dispatch (optional
    driver batch path, else one Exec per entry in order). }
  TSqlDirectBatch = class(TBatchStatement)
  private
    FConn: TSqlDirectConnection;
    FTxTracker: TSqlTxTracker;
    function RunEntries(const AEntries: TSqlStatementSnapshotArray;
      const AOp: TSqlOperation): TSqlCommandResultArray;
  public
    constructor Create(AConn: TSqlDirectConnection; const ASql: string;
      APattern: TSqlNamedVariablePattern);
    constructor CreateOwned(AConn: TSqlDirectConnection;
      AOwner: TSqlOwner; ATx: TSqlTxTracker; const ASql: string;
      APattern: TSqlNamedVariablePattern);
    procedure RequireTxUsable(const AOp: string);
    function RunOp(const AOp: TSqlOperation): TSqlCommandResultArray;
    function Exec: TSqlCommandResultArray; overload; override;
    function Exec(const AOp: TSqlOperation): TSqlCommandResultArray; overload;
      override;
  end;

  { Transaction on a direct checkout. Captures the checkout's pattern
    at begin and carries the shared T1 state machine; the parent
    connection rejects commands until the transaction ends. }
  TSqlDirectTransaction = class(TSqlTransaction)
  private
    FConn: TSqlDirectConnection;
    FOwner: TSqlOwner;
    FPattern: TSqlNamedVariablePattern;
    FTracker: TSqlTxTracker;
    FSavepoints: TSqlSavepointTracker;
    FParentGone: Boolean;
    procedure CheckParent(const AOperation: string);
    procedure CheckUsable(const AOperation: string);
    procedure DetachFromParent;
    procedure PoisonParentOnUnknown;
    procedure DoRollbackCleanup(const AOp: TSqlOperation);
  public
    constructor Create(AConn: TSqlDirectConnection;
      APattern: TSqlNamedVariablePattern);
    destructor Destroy; override;
    function GetNamedVariablePattern: TSqlNamedVariablePattern;
      override;
    function GetState: TSqlTxState; override;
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
    function Capability(
      AFactory: TSqlCapabilityFactory): TSqlCapability; override;
    procedure Commit(const AOp: TSqlOperation); override;
    procedure Rollback(const AOp: TSqlOperation); override;
    procedure Close; override;
  end;

  { Set leases over a direct checkout (cards C1/C2). The unnamed
    lease borrows the parent session for one Exec; the named lease
    adds a private transaction plus the factory-established
    savepoint; the joined lease runs on a live direct transaction. }
  TSqlDirectSetLease = class(TSqlSetLease)
  private
    FConn: TSqlDirectConnection;
    FTxBegun: Boolean;
  public
    constructor Create(AConn: TSqlDirectConnection);
    function LeaseSession: TSqlDriverSession; override;
    function LeaseGuard: TSqlLeaseGuard; override;
    function IsJoined: Boolean; override;
    procedure EnsureAcquired(const AOp: TSqlOperation); override;
    procedure BeginOwnedTx(const AOp: TSqlOperation); override;
    procedure CommitOwnedTx(const AOp: TSqlOperation); override;
    procedure RollbackOwnedTx(const AOp: TSqlOperation); override;
    function HasSavepoint: Boolean; override;
    function SavepointName: string; override;
    procedure EstablishSavepoint(const AOp: TSqlOperation); override;
    procedure RecoverToSavepoint(const AOp: TSqlOperation); override;
    procedure ReleaseSavepointScope(const AOp: TSqlOperation); override;
    procedure AbandonSavepointScope(const AOp: TSqlOperation); override;
    procedure NoteJoinedFailure; override;
    function LeaseLive: Boolean; override;
    procedure ReleaseLease; override;
    procedure RetireLease(ADisposition: TSqlSessionDisposition);
      override;
  end;

  TSqlDirectNamedSetLease = class(TSqlDirectSetLease)
  private
    FName: string;
    FEstablished: Boolean;
  public
    constructor Create(AConn: TSqlDirectConnection; const AName: string);
    function HasSavepoint: Boolean; override;
    function SavepointName: string; override;
    procedure EstablishSavepoint(const AOp: TSqlOperation); override;
    procedure RecoverToSavepoint(const AOp: TSqlOperation); override;
    procedure ReleaseSavepointScope(const AOp: TSqlOperation); override;
    procedure AbandonSavepointScope(const AOp: TSqlOperation); override;
  end;

  TSqlDirectJoinedLease = class(TSqlSetLease)
  private
    FTx: TSqlDirectTransaction;
    FName: string;
  public
    constructor Create(ATx: TSqlDirectTransaction; const AName: string);
    function LeaseSession: TSqlDriverSession; override;
    function LeaseGuard: TSqlLeaseGuard; override;
    function IsJoined: Boolean; override;
    procedure EnsureAcquired(const AOp: TSqlOperation); override;
    procedure BeginOwnedTx(const AOp: TSqlOperation); override;
    procedure CommitOwnedTx(const AOp: TSqlOperation); override;
    procedure RollbackOwnedTx(const AOp: TSqlOperation); override;
    function HasSavepoint: Boolean; override;
    function SavepointName: string; override;
    procedure EstablishSavepoint(const AOp: TSqlOperation); override;
    procedure RecoverToSavepoint(const AOp: TSqlOperation); override;
    procedure ReleaseSavepointScope(const AOp: TSqlOperation); override;
    procedure AbandonSavepointScope(const AOp: TSqlOperation); override;
    procedure NoteJoinedFailure; override;
    function LeaseLive: Boolean; override;
    procedure ReleaseLease; override;
    procedure RetireLease(ADisposition: TSqlSessionDisposition);
      override;
  end;

procedure FailBindClient(const AOp, AMsg: string);
begin
  raise ESqlBindingError.Create(AMsg, 'blaise-sql', AOp, '', 0,
    sdUsable);
end;

procedure CheckBindName(const AName: string; const AOp: string);
begin
  if AName = '' then
  begin
    FailBindClient(AOp, 'Bind requires a non-empty parameter name');
    Exit;
  end;
end;

procedure CheckBindPosition(APosition: Int; const AOp: string);
begin
  if APosition < 0 then
  begin
    FailBindClient(AOp,
      'Bind position out of range: ' + IntToStr(APosition));
    Exit;
  end;
end;

procedure CheckBindDates(const AValues: array of TDate);
var
  I: Int;
  Probe: TSqlValue;
begin
  for I := 0 to High(AValues) do
    Probe := SqlDate(AValues[I]);
end;

procedure CheckBindTimes(const AValues: array of TTime);
var
  I: Int;
  Probe: TSqlValue;
begin
  for I := 0 to High(AValues) do
    Probe := SqlTime(AValues[I]);
end;

procedure CheckBindDateTimes(const AValues: array of TDateTime);
var
  I: Int;
  Probe: TSqlValue;
begin
  for I := 0 to High(AValues) do
    Probe := SqlDateTime(AValues[I]);
end;

{ Snapshot one one-shot parameter array: duplicate names, empty names
  and Missing values are rejected before any driver call. The snapshot
  carries the caller's owner for command-set Add validation. }
function ParamsSnapshot(AOwner: TSqlOwner; const ASql: string;
  APattern: TSqlNamedVariablePattern;
  const AParams: array of TSqlParam): TSqlStatementSnapshot;
var
  I: Int;
begin
  SqlCheckNoDuplicateParams(AParams);
  SetLength(Result.Bindings, Length(AParams));
  Result.Sql := ASql;
  Result.Pattern := APattern;
  Result.Owner := AOwner;
  for I := 0 to High(AParams) do
  begin
    if AParams[I].Name = '' then
    begin
      FailBindClient('bind',
        'One-shot call requires a non-empty parameter name');
      Exit;
    end;
    if not AParams[I].Value.Exists then
    begin
      FailBindClient('bind', 'Cannot bind Missing as a SQL parameter: ' +
        AParams[I].Name);
      Exit;
    end;
    Result.Bindings[I] := SqlNamedBinding(AParams[I].Name,
      AParams[I].Value);
  end;
end;

function NotYet(const AWhat: string): ESqlNotImplemented;
begin
  Result := ESqlNotImplemented.Create(AWhat + ' is not implemented yet',
    'blaise-sql', AWhat, '', 0, sdUsable);
end;

function SqlConnect(AConnector: TSqlConnector): TSqlConnection;
begin
  Result := SqlConnect(AConnector, SqlNoDeadline());
end;

function SqlConnect(AConnector: TSqlConnector;
  const AOp: TSqlOperation): TSqlConnection;
var
  Session: TSqlDriverSession;
begin
  Session := AConnector.Open(AOp);
  Result := TSqlDirectConnection.Create(AConnector, Session, ColonPrefix);
end;

{ Connection/transaction defaults: BeginTransaction() uses the
  connection's two default properties, and Commit() reuses the
  operation recorded by SetBeginOperation at creation. }
function TSqlConnection.BeginTransaction: TSqlTransaction;
begin
  Result := BeginTransaction(FDefaultTxOptions, FDefaultOperation);
end;

procedure TSqlTransaction.SetBeginOperation(const AOp: TSqlOperation);
begin
  FBeginOperation := AOp;
end;

procedure TSqlTransaction.Commit;
begin
  Commit(FBeginOperation);
end;

procedure TSqlTransaction.Rollback;
begin
  Rollback(FBeginOperation);
end;

function TSqlCommands.GetDefaultOperation: TSqlOperation;
begin
  Result := SqlNoDeadline();
end;

function TSqlConnection.GetDefaultOperation: TSqlOperation;
begin
  Result := FDefaultOperation;
end;

function TSqlTransaction.GetDefaultOperation: TSqlOperation;
begin
  Result := FBeginOperation;
end;

function TSqlConnection.BeginTransaction(
  const AOp: TSqlOperation): TSqlTransaction;
begin
  Result := BeginTransaction(FDefaultTxOptions, AOp);
end;

function TSqlConnection.BeginTransaction(
  const AOptions: TSqlTxOptions): TSqlTransaction;
begin
  Result := BeginTransaction(AOptions, FDefaultOperation);
end;

function TSqlCommands.Exec(const ASql: string;
  const AParams: array of TSqlParam): TSqlCommandResult;
begin
  Result := Exec(ASql, AParams, GetDefaultOperation());
end;

function TSqlCommands.Query(const ASql: string;
  const AParams: array of TSqlParam): TSqlRowSet;
begin
  Result := Query(ASql, AParams, GetDefaultOperation());
end;

{ FX3 delegating forms: see the TSqlCommands declaration. An empty
  savepoint name here means the unnamed form; a subclass that only
  overrides the full form decides how to treat it (the direct and
  pooled handles override all three and never inherit this path). }
function TSqlCommands.CreateCommandSet: TSqlCommandSet;
begin
  Result := CreateCommandSet('', GetDefaultOperation());
end;

function TSqlCommands.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
begin
  Result := CreateCommandSet(ASavepointName, GetDefaultOperation());
end;

constructor TSqlCapability.Create(AGuard: TSqlLeaseGuard);
begin
  inherited Create();
  FGuard := AGuard;
end;

procedure TSqlCapability.RequireLive;
begin
  if FGuard = nil then
    raise ESqlStateError.Create('Capability has no checkout guard',
      'blaise-sql', 'capability', '', 0, sdRetire);
  FGuard.Check();
end;

function TSqlRow.GetIndexedItem(AIndex: Int): TSqlValue;
begin
  Result := GetItem(AIndex);
end;

procedure TSqlRowSet.Close;
begin
  DoClose();
end;

procedure TSqlCommandSet.Close;
begin
  DoClose();
end;

constructor TSqlPreparedStatement.Create;
begin
  inherited Create();
end;

constructor TBatchStatement.Create;
begin
  inherited Create();
end;

{ S1 binder: every overload converts first, then replaces one slot
  atomically. A failed conversion or stream snapshot raises before
  SetBinding runs, so the prior binding survives. }

procedure TSqlPreparedStatement.InitBindings(AOwner: TSqlOwner;
  const ASql: string; APattern: TSqlNamedVariablePattern);
begin
  FOwner := AOwner;
  FSql := ASql;
  FPattern := APattern;
  SetLength(FBindings, 0);
end;

procedure TSqlPreparedStatement.SetBinding(const ABinding: TSqlBinding);
var
  I: Int;
begin
  for I := 0 to High(FBindings) do
  begin
    if ABinding.IsPositional and FBindings[I].IsPositional and
      (FBindings[I].Position = ABinding.Position) then
    begin
      FBindings[I].Value := ABinding.Value;
      Exit;
    end;
    if (not ABinding.IsPositional) and (not FBindings[I].IsPositional) and
      (FBindings[I].Name = ABinding.Name) then
    begin
      FBindings[I].Value := ABinding.Value;
      Exit;
    end;
  end;
  SetLength(FBindings, Length(FBindings) + 1);
  FBindings[High(FBindings)] := ABinding;
end;

procedure TSqlPreparedStatement.ClearBindings;
begin
  SetLength(FBindings, 0);
end;

function TSqlPreparedStatement.Snapshot: TSqlStatementSnapshot;
var
  I: Int;
begin
  Result.Sql := FSql;
  Result.Pattern := FPattern;
  Result.Owner := FOwner;
  SetLength(Result.Bindings, Length(FBindings));
  for I := 0 to High(FBindings) do
    Result.Bindings[I] := FBindings[I];
end;

function TSqlPreparedStatement.Bind(APosition: Int;
  const AValue: TSqlValue): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindPosition(APosition, 'Bind');
  if not AValue.Exists then
  begin
    FailBindClient('Bind', 'Cannot bind Missing as a SQL parameter');
    Exit;
  end;
  SetBinding(SqlPositionalBinding(APosition, AValue));
end;

function TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of string): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of string): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of Boolean): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of Boolean): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of Int64): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of Int64): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of UInt64): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of UInt64): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of Float64): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of Float64): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TDecimal): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TDecimal): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TUuid): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TUuid): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TDate): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindPosition(APosition, 'Bind');
  CheckBindDates(AValues);
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TDate): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  CheckBindDates(AValues);
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TTime): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindPosition(APosition, 'Bind');
  CheckBindTimes(AValues);
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TTime): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  CheckBindTimes(AValues);
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TDateTime): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindPosition(APosition, 'Bind');
  CheckBindDateTimes(AValues);
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TDateTime): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  CheckBindDateTimes(AValues);
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TInstant): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TInstant): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(APosition: Int;
  const AValues: array of TDuration): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValues: array of TDuration): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlArray(AValues)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TSqlValue): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  if not AValue.Exists then
  begin
    FailBindClient('Bind', 'Cannot bind Missing as a SQL parameter');
    Exit;
  end;
  SetBinding(SqlNamedBinding(AName, AValue));
end;

function TSqlPreparedStatement.Bind(const AName: string; AValue: Boolean): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlBool(AValue)));
end;

function TSqlPreparedStatement.Bind(const AName: string; AValue: Int64): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlInt64(AValue)));
end;

function TSqlPreparedStatement.Bind(const AName: string; AValue: UInt64): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlUInt64(AValue)));
end;

function TSqlPreparedStatement.Bind(const AName: string; AValue: Float64): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlFloat64(AValue)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValue: string): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlText(AValue)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValue: array of Byte): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlBytes(AValue)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TDecimal): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlDecimal(AValue)));
end;

function TSqlPreparedStatement.Bind(APosition: Int;
  const AValue: TUuid): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindPosition(APosition, 'Bind');
  SetBinding(SqlPositionalBinding(APosition, SqlUuid(AValue)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TUuid): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlUuid(AValue)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TDate): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlDate(AValue)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TTime): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlTime(AValue)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TDateTime): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlDateTime(AValue)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TInstant): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlInstant(AValue)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TDuration): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlDuration(AValue)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TInstant; const AOriginalOffset: TTimeZoneOffset): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlInstant(AValue, AOriginalOffset)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValue: IInputStream): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlBinaryStream(AValue)));
end;

function TSqlPreparedStatement.BindTextStream(const AName: string;
  const AValue: IInputStream): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'BindTextStream');
  SetBinding(SqlNamedBinding(AName, SqlTextStream(AValue)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TJSONObject): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlJson(AValue)));
end;

function TSqlPreparedStatement.Bind(const AName: string;
  const AValue: TXMLDocument): TSqlPreparedStatement;
begin
  Result := Self;
  CheckBindName(AName, 'Bind');
  SetBinding(SqlNamedBinding(AName, SqlXml(AValue)));
end;

function TSqlPreparedStatement.AddBatch: TSqlPreparedStatement;
begin
  Result := Self;
  raise ESqlStateError.Create(
    'AddBatch requires a batch statement (use PrepareBatch)',
    'blaise-sql', 'batch', '', 0, sdUsable);
end;

function TBatchStatement.AddBatch: TSqlPreparedStatement;
begin
  Result := Self;
  SetLength(FQueue, Length(FQueue) + 1);
  FQueue[High(FQueue)] := Snapshot();
  ClearBindings();
end;

function TBatchStatement.QueuedCount: Int;
begin
  Result := Length(FQueue);
end;

function TBatchStatement.QueuedEntry(AIndex: Int): TSqlStatementSnapshot;
begin
  if (AIndex < 0) or (AIndex >= Length(FQueue)) then
    raise ESqlStateError.Create(
      'Batch queue index out of range: ' + IntToStr(AIndex),
      'blaise-sql', 'queue', '', 0, sdUsable);
  Result := FQueue[AIndex];
end;

function TBatchStatement.DetachQueue: TSqlStatementSnapshotArray;
var
  I: Int;
begin
  SetLength(Result, Length(FQueue));
  for I := 0 to High(FQueue) do
    Result[I] := FQueue[I];
  SetLength(FQueue, 0);
end;

function TBatchStatement.Exec: TSqlCommandResultArray;
begin
  raise NotYet('TBatchStatement.Exec');
end;

function TBatchStatement.Exec(const AOp: TSqlOperation): TSqlCommandResultArray;
begin
  raise NotYet('TBatchStatement.Exec with op');
end;

function TSqlRow.Has(AIndex: Int): Boolean;
begin
  Result := GetItem(AIndex).Exists;
end;

function TSqlRow.Has(const AName: string): Boolean;
begin
  Result := GetItem(AName).Exists;
end;

function TSqlRow.ReadString(AIndex: Int; out AValue: string): Boolean;
begin
  Result := GetItem(AIndex).ReadString(AValue);
end;

function TSqlRow.ReadString(const AName: string; out AValue: string): Boolean;
begin
  Result := GetItem(AName).ReadString(AValue);
end;

function TSqlRow.ReadString(AIndex: Int;
  out AValues: TStringArray): Boolean;
begin
  Result := GetItem(AIndex).ReadString(AValues);
end;

function TSqlRow.ReadString(const AName: string;
  out AValues: TStringArray): Boolean;
begin
  Result := GetItem(AName).ReadString(AValues);
end;

function TSqlRow.ReadBoolean(AIndex: Int; out AValue: Boolean): Boolean;
begin
  Result := GetItem(AIndex).ReadBoolean(AValue);
end;

function TSqlRow.ReadBoolean(const AName: string;
  out AValue: Boolean): Boolean;
begin
  Result := GetItem(AName).ReadBoolean(AValue);
end;

function TSqlRow.ReadBoolean(AIndex: Int;
  out AValues: TBooleanArray): Boolean;
begin
  Result := GetItem(AIndex).ReadBoolean(AValues);
end;

function TSqlRow.ReadBoolean(const AName: string;
  out AValues: TBooleanArray): Boolean;
begin
  Result := GetItem(AName).ReadBoolean(AValues);
end;

function TSqlRow.ReadInt64(AIndex: Int; out AValue: Int64): Boolean;
begin
  Result := GetItem(AIndex).ReadInt64(AValue);
end;

function TSqlRow.ReadInt64(const AName: string; out AValue: Int64): Boolean;
begin
  Result := GetItem(AName).ReadInt64(AValue);
end;

function TSqlRow.ReadInt64(AIndex: Int; out AValues: TInt64Array): Boolean;
begin
  Result := GetItem(AIndex).ReadInt64(AValues);
end;

function TSqlRow.ReadInt64(const AName: string;
  out AValues: TInt64Array): Boolean;
begin
  Result := GetItem(AName).ReadInt64(AValues);
end;

function TSqlRow.ReadUInt64(AIndex: Int; out AValue: UInt64): Boolean;
begin
  Result := GetItem(AIndex).ReadUInt64(AValue);
end;

function TSqlRow.ReadUInt64(const AName: string;
  out AValue: UInt64): Boolean;
begin
  Result := GetItem(AName).ReadUInt64(AValue);
end;

function TSqlRow.ReadUInt64(AIndex: Int;
  out AValues: TUInt64Array): Boolean;
begin
  Result := GetItem(AIndex).ReadUInt64(AValues);
end;

function TSqlRow.ReadUInt64(const AName: string;
  out AValues: TUInt64Array): Boolean;
begin
  Result := GetItem(AName).ReadUInt64(AValues);
end;

function TSqlRow.ReadFloat64(AIndex: Int; out AValue: Float64): Boolean;
begin
  Result := GetItem(AIndex).ReadFloat64(AValue);
end;

function TSqlRow.ReadFloat64(const AName: string;
  out AValue: Float64): Boolean;
begin
  Result := GetItem(AName).ReadFloat64(AValue);
end;

function TSqlRow.ReadFloat64(AIndex: Int;
  out AValues: TFloat64Array): Boolean;
begin
  Result := GetItem(AIndex).ReadFloat64(AValues);
end;

function TSqlRow.ReadFloat64(const AName: string;
  out AValues: TFloat64Array): Boolean;
begin
  Result := GetItem(AName).ReadFloat64(AValues);
end;

function TSqlRow.ReadDecimal(AIndex: Int; out ADecimal: TDecimal): Boolean;
begin
  Result := GetItem(AIndex).ReadDecimal(ADecimal);
end;

function TSqlRow.ReadDecimal(const AName: string;
  out ADecimal: TDecimal): Boolean;
begin
  Result := GetItem(AName).ReadDecimal(ADecimal);
end;

function TSqlRow.ReadDecimal(AIndex: Int;
  out AValues: TDecimalArray): Boolean;
begin
  Result := GetItem(AIndex).ReadDecimal(AValues);
end;

function TSqlRow.ReadDecimal(const AName: string;
  out AValues: TDecimalArray): Boolean;
begin
  Result := GetItem(AName).ReadDecimal(AValues);
end;

function TSqlRow.ReadUuid(AIndex: Int; out AValue: TUuid): Boolean;
begin
  Result := GetItem(AIndex).ReadUuid(AValue);
end;

function TSqlRow.ReadUuid(const AName: string; out AValue: TUuid): Boolean;
begin
  Result := GetItem(AName).ReadUuid(AValue);
end;

function TSqlRow.ReadUuid(AIndex: Int; out AValues: TUuidArray): Boolean;
begin
  Result := GetItem(AIndex).ReadUuid(AValues);
end;

function TSqlRow.ReadUuid(const AName: string;
  out AValues: TUuidArray): Boolean;
begin
  Result := GetItem(AName).ReadUuid(AValues);
end;

function TSqlRow.ReadDate(AIndex: Int; out AValue: TDate): Boolean;
begin
  Result := GetItem(AIndex).ReadDate(AValue);
end;

function TSqlRow.ReadDate(const AName: string; out AValue: TDate): Boolean;
begin
  Result := GetItem(AName).ReadDate(AValue);
end;

function TSqlRow.ReadDate(AIndex: Int; out AValues: TDateArray): Boolean;
begin
  Result := GetItem(AIndex).ReadDate(AValues);
end;

function TSqlRow.ReadDate(const AName: string;
  out AValues: TDateArray): Boolean;
begin
  Result := GetItem(AName).ReadDate(AValues);
end;

function TSqlRow.ReadTime(AIndex: Int; out AValue: TTime): Boolean;
begin
  Result := GetItem(AIndex).ReadTime(AValue);
end;

function TSqlRow.ReadTime(const AName: string; out AValue: TTime): Boolean;
begin
  Result := GetItem(AName).ReadTime(AValue);
end;

function TSqlRow.ReadTime(AIndex: Int; out AValues: TTimeArray): Boolean;
begin
  Result := GetItem(AIndex).ReadTime(AValues);
end;

function TSqlRow.ReadTime(const AName: string;
  out AValues: TTimeArray): Boolean;
begin
  Result := GetItem(AName).ReadTime(AValues);
end;

function TSqlRow.ReadDateTime(AIndex: Int; out AValue: TDateTime): Boolean;
begin
  Result := GetItem(AIndex).ReadDateTime(AValue);
end;

function TSqlRow.ReadDateTime(const AName: string;
  out AValue: TDateTime): Boolean;
begin
  Result := GetItem(AName).ReadDateTime(AValue);
end;

function TSqlRow.ReadDateTime(AIndex: Int;
  out AValues: TDateTimeArray): Boolean;
begin
  Result := GetItem(AIndex).ReadDateTime(AValues);
end;

function TSqlRow.ReadDateTime(const AName: string;
  out AValues: TDateTimeArray): Boolean;
begin
  Result := GetItem(AName).ReadDateTime(AValues);
end;

function TSqlRow.ReadInstant(AIndex: Int; out AValue: TInstant): Boolean;
begin
  Result := GetItem(AIndex).ReadInstant(AValue);
end;

function TSqlRow.ReadInstant(const AName: string;
  out AValue: TInstant): Boolean;
begin
  Result := GetItem(AName).ReadInstant(AValue);
end;

function TSqlRow.ReadInstant(AIndex: Int;
  out AValues: TInstantArray): Boolean;
begin
  Result := GetItem(AIndex).ReadInstant(AValues);
end;

function TSqlRow.ReadInstant(const AName: string;
  out AValues: TInstantArray): Boolean;
begin
  Result := GetItem(AName).ReadInstant(AValues);
end;

function TSqlRow.ReadDuration(AIndex: Int; out AValue: TDuration): Boolean;
begin
  Result := GetItem(AIndex).ReadDuration(AValue);
end;

function TSqlRow.ReadDuration(const AName: string;
  out AValue: TDuration): Boolean;
begin
  Result := GetItem(AName).ReadDuration(AValue);
end;

function TSqlRow.ReadDuration(AIndex: Int;
  out AValues: TDurationArray): Boolean;
begin
  Result := GetItem(AIndex).ReadDuration(AValues);
end;

function TSqlRow.ReadDuration(const AName: string;
  out AValues: TDurationArray): Boolean;
begin
  Result := GetItem(AName).ReadDuration(AValues);
end;

function TSqlRow.ReadOriginalOffset(AIndex: Int;
  out AValue: TTimeZoneOffset): Boolean;
begin
  Result := GetItem(AIndex).ReadOriginalOffset(AValue);
end;

function TSqlRow.ReadOriginalOffset(const AName: string;
  out AValue: TTimeZoneOffset): Boolean;
begin
  Result := GetItem(AName).ReadOriginalOffset(AValue);
end;

function TSqlRow.ReadStream(AIndex: Int; out AValue: IInputStream): Boolean;
begin
  Result := GetItem(AIndex).ReadStream(AValue);
end;

function TSqlRow.ReadStream(const AName: string;
  out AValue: IInputStream): Boolean;
begin
  Result := GetItem(AName).ReadStream(AValue);
end;

function TSqlRow.ReadTextStream(AIndex: Int;
  out AValue: TStreamReader): Boolean;
begin
  Result := GetItem(AIndex).ReadTextStream(AValue);
end;

function TSqlRow.ReadTextStream(const AName: string;
  out AValue: TStreamReader): Boolean;
begin
  Result := GetItem(AName).ReadTextStream(AValue);
end;

function TSqlRow.ReadJSONObject(AIndex: Int;
  out AValue: TJSONObject): Boolean;
begin
  Result := GetItem(AIndex).ReadJSONObject(AValue);
end;

function TSqlRow.ReadJSONObject(const AName: string;
  out AValue: TJSONObject): Boolean;
begin
  Result := GetItem(AName).ReadJSONObject(AValue);
end;

function TSqlRow.ReadXMLDocument(AIndex: Int;
  out AValue: TXMLDocument): Boolean;
begin
  Result := GetItem(AIndex).ReadXMLDocument(AValue);
end;

function TSqlRow.ReadXMLDocument(const AName: string;
  out AValue: TXMLDocument): Boolean;
begin
  Result := GetItem(AName).ReadXMLDocument(AValue);
end;

{ ---- X1: direct connection and statement wiring ---- }

constructor TSqlDirectConnection.Create(AConnector: TSqlConnector;
  ASession: TSqlDriverSession; APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FConnector := AConnector;
  FSession := ASession;
  FOwner := TSqlOwner.Create(NextOwnerId());
  FGeneration := 1;
  FCheckout := TSqlCheckout.Create(ASession, FOwner, FGeneration);
  SetLength(FRetired, 0);
  FPort := TSqlSessionPort.Create(ASession);
  FPattern := APattern;
  FTx := nil;
  FSetBusy := False;
  FClosed := False;
end;

destructor TSqlDirectConnection.Destroy;
var
  I: Int;
begin
  try
    Close();
  except
    on E: Exception do
    begin
    end;
  end;
  FPort.Free();
  if FCheckout <> nil then
    FCheckout.Free();
  for I := 0 to High(FRetired) do
    FRetired[I].Free();
  FOwner.Free();
  inherited Destroy();
end;

procedure TSqlDirectConnection.RequireOpen(const AOp: string);
begin
  if FClosed then
    raise ESqlStateError.Create('Connection is closed', 'blaise-sql',
      AOp, '', 0, sdUsable);
end;

procedure TSqlDirectConnection.RequireIdle(const AOp: string);
begin
  if (FCheckout <> nil) and (FCheckout.State = lsActive) and
    FCheckout.CursorAttached then
    raise ESqlStateError.Create(
      'Connection has an open row set; close it before issuing another command',
      'blaise-sql', AOp, '', 0, sdUsable);
  if FSetBusy then
    raise ESqlStateError.Create(
      'Connection is executing a command set', 'blaise-sql', AOp,
      '', 0, sdUsable);
end;

procedure TSqlDirectConnection.RequireNoTx(const AOp: string);
begin
  if FTx <> nil then
    raise ESqlStateError.Create(
      'Connection has an active transaction; use the transaction handle',
      'blaise-sql', AOp, '', 0, sdUsable);
end;

{ A settled checkout is terminal: row-set EOF, Close, retirement or a
  failed stream all settle it. The next command mints a fresh
  generation on the same session; the superseded object is retained
  so live row sets still reference a valid checkout. }
procedure TSqlDirectConnection.EnsureLiveCheckout;
var
  N: Int;
begin
  if (FCheckout <> nil) and (FCheckout.State = lsActive) then
    Exit;
  if FCheckout <> nil then
  begin
    N := Length(FRetired);
    SetLength(FRetired, N + 1);
    FRetired[N] := FCheckout;
  end;
  FGeneration := FGeneration + 1;
  FCheckout := TSqlCheckout.Create(FSession, FOwner, FGeneration);
  { A generation minted under an active transaction stays reset-free:
    row sets closing on it settle without touching the tx-owned
    session (card T1 over card R2). }
  if FTx <> nil then
    FCheckout.SuppressReset := True;
end;

{ Snapshot the cursor projection, then stream it as an R2 row set on
  the checkout. The row set acquires the single wire operation and
  cursor slot; a construction failure finishes the cursor so the
  checkout stays idle. }
function TSqlDirectConnection.WrapCursor(ACursor: TSqlDriverCursor;
  const AOp: TSqlOperation): TSqlRowSet;
var
  Cols: TSqlColumnArray;
  I: Int;
begin
  SetLength(Cols, ACursor.ColumnCount());
  for I := 0 to High(Cols) do
    Cols[I] := ACursor.Column(I);
  try
    Result := NewSqlRowSet(FCheckout, ACursor, Cols, AOp);
  except
    on E: Exception do
    begin
      try
        ACursor.Finish(AOp);
      except
        on F: Exception do
        begin
        end;
      end;
      raise;
    end;
  end;
end;

function TSqlDirectConnection.ExecSnapshot(
  const ASnap: TSqlStatementSnapshot;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  RequireOpen('exec');
  EnsureLiveCheckout();
  RequireIdle('exec');
  Result := FPort.ExecCommand(FOwner, FCheckout.Guard, ASnap, AOp);
end;

function TSqlDirectConnection.OpenSnapshot(
  const ASnap: TSqlStatementSnapshot;
  const AOp: TSqlOperation): TSqlDriverCursor;
begin
  RequireOpen('query');
  EnsureLiveCheckout();
  RequireIdle('query');
  Result := FPort.OpenCursor(FOwner, FCheckout.Guard, ASnap, AOp);
end;

function TSqlDirectConnection.CreateCommandSet: TSqlCommandSet;
var
  Lease: TSqlDirectSetLease;
begin
  RequireOpen('create-command-set');
  RequireIdle('create-command-set');
  RequireNoTx('create-command-set');
  Lease := TSqlDirectSetLease.Create(Self);
  Result := NewCommandSet(Lease, FOwner, '', DefaultOperation);
end;

function TSqlDirectConnection.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
var
  Lease: TSqlDirectNamedSetLease;
begin
  { Named overloads reject an empty name up front (and enforce
    the portable length limit) with zero driver calls. }
  SqlCheckSavepointName(ASavepointName);
  RequireOpen('create-command-set');
  RequireIdle('create-command-set');
  RequireNoTx('create-command-set');
  Lease := TSqlDirectNamedSetLease.Create(Self, ASavepointName);
  Result := NewCommandSet(Lease, FOwner, ASavepointName,
    DefaultOperation);
end;

function TSqlDirectConnection.CreateCommandSet(
  const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
var
  Lease: TSqlDirectNamedSetLease;
begin
  { Named overloads reject an empty name up front (and enforce
    the portable length limit) with zero driver calls. }
  SqlCheckSavepointName(ASavepointName);
  RequireOpen('create-command-set');
  RequireIdle('create-command-set');
  RequireNoTx('create-command-set');
  Lease := TSqlDirectNamedSetLease.Create(Self, ASavepointName);
  Result := NewCommandSet(Lease, FOwner, ASavepointName, AOp);
end;

function TSqlDirectConnection.Prepare(const ASql: string): TSqlStatement;
begin
  RequireOpen('prepare');
  RequireNoTx('prepare');
  Result := TSqlDirectStatement.Create(Self, ASql, FPattern);
end;

function TSqlDirectConnection.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  RequireOpen('prepare');
  RequireNoTx('prepare');
  Result := TSqlDirectBatch.Create(Self, ASql, FPattern);
end;

function TSqlDirectConnection.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  RequireNoTx('exec');
  Result := ExecSnapshot(ParamsSnapshot(FOwner, ASql, FPattern,
    AParams), AOp);
end;

function TSqlDirectConnection.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
var
  Cursor: TSqlDriverCursor;
begin
  RequireNoTx('query');
  Cursor := OpenSnapshot(ParamsSnapshot(FOwner, ASql, FPattern,
    AParams), AOp);
  Result := WrapCursor(Cursor, AOp);
end;

function TSqlDirectConnection.GetNamedVariablePattern:
  TSqlNamedVariablePattern;
begin
  Result := FPattern;
end;

procedure TSqlDirectConnection.SetNamedVariablePattern(
  APattern: TSqlNamedVariablePattern);
begin
  FPattern := APattern;
end;

function TSqlDirectConnection.BeginTransaction(
  const AOptions: TSqlTxOptions;
  const AOp: TSqlOperation): TSqlTransaction;
var
  Tx: TSqlDirectTransaction;
begin
  RequireOpen('begin');
  RequireIdle('begin');
  RequireNoTx('begin');
  { Apply the requested isolation and read-only intent on the existing
    checkout before any user SQL runs; an unsupported guarantee is
    rejected here by the driver. }
  FSession.BeginTx(AOptions, AOp);
  Tx := TSqlDirectTransaction.Create(Self, FPattern);
  Tx.SetBeginOperation(AOp);
  FTx := Tx;
  { The session is now transaction-owned: row sets closing on the
    live checkout settle without resetting it. }
  if FCheckout <> nil then
    FCheckout.SuppressReset := True;
  Result := Tx;
end;

function TSqlDirectConnection.Capability(
  AFactory: TSqlCapabilityFactory): TSqlCapability;
begin
  RequireOpen('capability');
  if AFactory = nil then
    raise ESqlBindingError.Create('Capability factory is nil',
      'blaise-sql', 'capability', '', 0, sdUsable);
  EnsureLiveCheckout();
  FCheckout.Guard.Check();
  Result := AFactory.CreateCapability(FCheckout.Guard);
end;

procedure TSqlDirectConnection.Close;
var
  Tx: TSqlDirectTransaction;
  I: Int;
begin
  if FClosed then
    Exit;
  FClosed := True;
  if FSession = nil then
    Exit;
  Tx := FTx;
  FTx := nil;
  if Tx <> nil then
  begin
    Tx.FParentGone := True;
    try
      Tx.FTracker.MarkRolledBack();
    except
      on E: Exception do
      begin
      end;
    end;
  end;
  { Retiring revokes every checkout guard, so live row sets fail their
    next fetch with ESqlStateError; the session is discarded once. }
  try
    if FCheckout <> nil then
      FCheckout.Retire(sdRetire);
  except
    on E: Exception do
    begin
    end;
  end;
  for I := 0 to High(FRetired) do
  begin
    try
      FRetired[I].Retire(sdRetire);
    except
      on E: Exception do
      begin
      end;
    end;
  end;
  try
    FSession.Discard();
  except
    on E: Exception do
    begin
    end;
  end;
end;

{ TSqlDirectStatement }

constructor TSqlDirectStatement.Create(AConn: TSqlDirectConnection;
  const ASql: string; APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FConn := AConn;
  FTxTracker := nil;
  InitBindings(AConn.FOwner, ASql, APattern);
end;

constructor TSqlDirectStatement.CreateOwned(
  AConn: TSqlDirectConnection; AOwner: TSqlOwner; ATx: TSqlTxTracker;
  const ASql: string; APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FConn := AConn;
  FTxTracker := ATx;
  InitBindings(AOwner, ASql, APattern);
end;

procedure TSqlDirectStatement.RequireTxUsable(const AOp: string);
begin
  if FTxTracker <> nil then
    FTxTracker.CheckUsable(AOp);
end;

function TSqlDirectStatement.Query: TSqlRowSet;
var
  Cursor: TSqlDriverCursor;
  Op: TSqlOperation;
begin
  Op := SqlNoDeadline();
  RequireTxUsable('query');
  Cursor := FConn.OpenSnapshot(Snapshot(), Op);
  Result := FConn.WrapCursor(Cursor, Op);
end;

function TSqlDirectStatement.Query(const AOp: TSqlOperation): TSqlRowSet;
var
  Cursor: TSqlDriverCursor;
begin
  RequireTxUsable('query');
  Cursor := FConn.OpenSnapshot(Snapshot(), AOp);
  Result := FConn.WrapCursor(Cursor, AOp);
end;

function TSqlDirectStatement.Exec: TSqlCommandResult;
var
  Op: TSqlOperation;
begin
  Op := SqlNoDeadline();
  RequireTxUsable('exec');
  try
    Result := FConn.ExecSnapshot(Snapshot(), Op);
  except
    on E: EFiberCancelled do
    begin
      if FTxTracker <> nil then
        FTxTracker.NoteCommandFailure();
      raise;
    end;
    on E: Exception do
    begin
      if FTxTracker <> nil then
        FTxTracker.NoteCommandFailure();
      raise;
    end;
  end;
end;

function TSqlDirectStatement.Exec(
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  RequireTxUsable('exec');
  try
    Result := FConn.ExecSnapshot(Snapshot(), AOp);
  except
    on E: EFiberCancelled do
    begin
      if FTxTracker <> nil then
        FTxTracker.NoteCommandFailure();
      raise;
    end;
    on E: Exception do
    begin
      if FTxTracker <> nil then
        FTxTracker.NoteCommandFailure();
      raise;
    end;
  end;
end;

{ TSqlDirectBatch }

constructor TSqlDirectBatch.Create(AConn: TSqlDirectConnection;
  const ASql: string; APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FConn := AConn;
  FTxTracker := nil;
  InitBindings(AConn.FOwner, ASql, APattern);
end;

constructor TSqlDirectBatch.CreateOwned(AConn: TSqlDirectConnection;
  AOwner: TSqlOwner; ATx: TSqlTxTracker; const ASql: string;
  APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FConn := AConn;
  FTxTracker := ATx;
  InitBindings(AOwner, ASql, APattern);
end;

procedure TSqlDirectBatch.RequireTxUsable(const AOp: string);
begin
  if FTxTracker <> nil then
    FTxTracker.CheckUsable(AOp);
end;

{ S2 batch dispatch on a direct checkout: pure preflight of every
  queued entry with the queue intact (zero sends on rejection), then
  detach and bind-plus-dispatch (optional driver batch path, else
  one Exec per entry in order). A failure consumes the queue without
  replay and reports the acknowledged count plus the zero-based
  entry index when known; cancellation propagates untouched. }
function TSqlDirectBatch.RunEntries(
  const AEntries: TSqlStatementSnapshotArray;
  const AOp: TSqlOperation): TSqlCommandResultArray;
var
  Bound: array of TSqlBoundCommand;
  I: Int;
begin
  Result := nil;
  SetLength(Bound, Length(AEntries));
  for I := 0 to High(AEntries) do
  begin
    try
      Bound[I] := SqlBindEntry(FConn.FSession, AEntries[I], AOp);
    except
      on E: Exception do
      begin
        if FTxTracker <> nil then
          FTxTracker.NoteCommandFailure();
        SqlNoteBatchFailure(E, I, 0);
        raise;
      end;
    end;
  end;
  try
    Result := SqlRunBatchEntries(FConn.FSession, Bound, AOp);
  except
    on E: Exception do
    begin
      if FTxTracker <> nil then
        FTxTracker.NoteCommandFailure();
      raise;
    end;
  end;
end;

function TSqlDirectBatch.Exec: TSqlCommandResultArray;
begin
  Result := RunOp(SqlNoDeadline());
end;

function TSqlDirectBatch.Exec(
  const AOp: TSqlOperation): TSqlCommandResultArray;
begin
  Result := RunOp(AOp);
end;

function TSqlDirectBatch.RunOp(
  const AOp: TSqlOperation): TSqlCommandResultArray;
var
  Entries: TSqlStatementSnapshotArray;
  I: Int;
begin
  RequireTxUsable('batch-exec');
  FConn.RequireOpen('batch-exec');
  FConn.RequireIdle('batch-exec');
  if Length(FBindings) > 0 then
    raise ESqlBindingError.Create(
      'Batch has an unfinished entry: call AddBatch() before Exec()',
      'blaise-sql', 'batch-exec', '', 0, sdUsable);
  for I := 0 to High(FQueue) do
    SqlValidateEntryPure(FQueue[I]);
  Entries := DetachQueue();
  Result := RunEntries(Entries, AOp);
end;

{ TSqlDirectTransaction }

constructor TSqlDirectTransaction.Create(AConn: TSqlDirectConnection;
  APattern: TSqlNamedVariablePattern);
begin
  inherited Create();
  FConn := AConn;
  FOwner := TSqlOwner.Create(NextOwnerId());
  FPattern := APattern;
  FTracker := TSqlTxTracker.Create();
  FSavepoints := TSqlSavepointTracker.Create();
  FParentGone := False;
end;

destructor TSqlDirectTransaction.Destroy;
begin
  try
    Close();
  except
    on E: Exception do
    begin
    end;
  end;
  FSavepoints.Free();
  FTracker.Free();
  FOwner.Free();
  inherited Destroy();
end;

procedure TSqlDirectTransaction.CheckParent(const AOperation: string);
begin
  if FParentGone or FConn.FClosed or (FConn.FTx <> Self) then
    raise ESqlStateError.Create(
      'Transaction handle is no longer usable', 'blaise-sql',
      AOperation, '', 0, sdRetire);
end;

procedure TSqlDirectTransaction.CheckUsable(const AOperation: string);
begin
  CheckParent(AOperation);
  FTracker.CheckUsable(AOperation);
end;

procedure TSqlDirectTransaction.DetachFromParent;
begin
  if (not FParentGone) and (FConn.FTx = Self) then
  begin
    FConn.FTx := nil;
    { The session is transaction-owned no longer: later row-set
      closes may reset it for reuse again. }
    if FConn.FCheckout <> nil then
      FConn.FCheckout.SuppressReset := False;
  end;
  FSavepoints.InvalidateAll();
end;

procedure TSqlDirectTransaction.PoisonParentOnUnknown;
var
  I: Int;
begin
  DetachFromParent();
  FConn.FClosed := True;
  { Unknown outcome retires the session: live row sets fail their next
    fetch with ESqlStateError and the session is discarded once. }
  try
    if FConn.FCheckout <> nil then
      FConn.FCheckout.Retire(sdRetire);
  except
    on E: Exception do
    begin
    end;
  end;
  for I := 0 to High(FConn.FRetired) do
  begin
    try
      FConn.FRetired[I].Retire(sdRetire);
    except
      on E: Exception do
      begin
      end;
    end;
  end;
  try
    FConn.FSession.Discard();
  except
    on E: Exception do
    begin
    end;
  end;
end;

procedure TSqlDirectTransaction.DoRollbackCleanup(
  const AOp: TSqlOperation);
begin
  NonCancellable(procedure
    begin
      FConn.FSession.Rollback(AOp);
    end);
end;

function TSqlDirectTransaction.GetNamedVariablePattern:
  TSqlNamedVariablePattern;
begin
  Result := FPattern;
end;

function TSqlDirectTransaction.GetState: TSqlTxState;
begin
  Result := FTracker.State;
end;

function TSqlDirectTransaction.CreateCommandSet: TSqlCommandSet;
var
  Lease: TSqlDirectJoinedLease;
begin
  CheckUsable('create-command-set');
  Lease := TSqlDirectJoinedLease.Create(Self, '');
  Result := NewCommandSet(Lease, FOwner, '', BeginOperation);
end;

function TSqlDirectTransaction.CreateCommandSet(
  const ASavepointName: string): TSqlCommandSet;
var
  Lease: TSqlDirectJoinedLease;
begin
  { Named overloads reject an empty name up front (and enforce
    the portable length limit) with zero driver calls. }
  SqlCheckSavepointName(ASavepointName);
  CheckUsable('create-command-set');
  Lease := TSqlDirectJoinedLease.Create(Self, ASavepointName);
  Result := NewCommandSet(Lease, FOwner, ASavepointName,
    BeginOperation);
end;

function TSqlDirectTransaction.CreateCommandSet(
  const ASavepointName: string;
  const AOp: TSqlOperation): TSqlCommandSet;
var
  Lease: TSqlDirectJoinedLease;
begin
  { Named overloads reject an empty name up front (and enforce
    the portable length limit) with zero driver calls. }
  SqlCheckSavepointName(ASavepointName);
  CheckUsable('create-command-set');
  Lease := TSqlDirectJoinedLease.Create(Self, ASavepointName);
  Result := NewCommandSet(Lease, FOwner, ASavepointName, AOp);
end;

function TSqlDirectTransaction.Prepare(
  const ASql: string): TSqlStatement;
begin
  CheckUsable('prepare');
  Result := TSqlDirectStatement.CreateOwned(FConn, FOwner, FTracker,
    ASql, FPattern);
end;

function TSqlDirectTransaction.PrepareBatch(
  const ASql: string): TBatchStatement;
begin
  CheckUsable('prepare');
  Result := TSqlDirectBatch.CreateOwned(FConn, FOwner, FTracker, ASql,
    FPattern);
end;

function TSqlDirectTransaction.Exec(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  CheckUsable('exec');
  FConn.RequireOpen('exec');
  FConn.EnsureLiveCheckout();
  FConn.RequireIdle('exec');
  try
    Result := FConn.FPort.ExecCommand(FOwner, FConn.FCheckout.Guard,
      ParamsSnapshot(FOwner, ASql, FPattern, AParams), AOp);
  except
    on E: Exception do
    begin
      FTracker.NoteCommandFailure();
      raise;
    end;
  end;
end;

function TSqlDirectTransaction.Query(const ASql: string;
  const AParams: array of TSqlParam;
  const AOp: TSqlOperation): TSqlRowSet;
var
  Cursor: TSqlDriverCursor;
begin
  CheckUsable('query');
  FConn.RequireOpen('query');
  FConn.EnsureLiveCheckout();
  FConn.RequireIdle('query');
  try
    Cursor := FConn.FPort.OpenCursor(FOwner, FConn.FCheckout.Guard,
      ParamsSnapshot(FOwner, ASql, FPattern, AParams), AOp);
  except
    on E: Exception do
    begin
      FTracker.NoteCommandFailure();
      raise;
    end;
  end;
  Result := FConn.WrapCursor(Cursor, AOp);
end;

function TSqlDirectTransaction.Capability(
  AFactory: TSqlCapabilityFactory): TSqlCapability;
begin
  CheckUsable('capability');
  if AFactory = nil then
    raise ESqlBindingError.Create('Capability factory is nil',
      'blaise-sql', 'capability', '', 0, sdUsable);
  FConn.EnsureLiveCheckout();
  FConn.FCheckout.Guard.Check();
  Result := AFactory.CreateCapability(FConn.FCheckout.Guard);
end;

procedure TSqlDirectTransaction.Commit(const AOp: TSqlOperation);
begin
  CheckParent('commit');
  FTracker.CheckCommitAllowed('commit');
  FConn.RequireOpen('commit');
  FConn.RequireIdle('commit');
  try
    FConn.FSession.Commit(AOp);
  except
    on E: ESqlUnknownOutcomeError do
    begin
      FTracker.MarkUnknown();
      PoisonParentOnUnknown();
      raise;
    end;
    on E: EFiberCancelled do
    begin
      { Same unknown-outcome rule as the command-set path: a cancel
        after COMMIT reached the wire is unknown, never rolled back. }
      if (FConn <> nil) and (FConn.FSession <> nil) and
        FConn.FSession.CommitLostToCancel() then
      begin
        FTracker.MarkUnknown();
        PoisonParentOnUnknown();
      end
      else
        FTracker.NoteCommandFailure();
      raise;
    end;
    on E: Exception do
    begin
      FTracker.NoteCommandFailure();
      raise;
    end;
  end;
  FTracker.MarkCommitted();
  DetachFromParent();
end;

{ Rollback on a finished handle raises: the handle is unusable
  after its transaction completed (only Close is harmless after a
  terminal outcome). }
procedure TSqlDirectTransaction.Rollback(const AOp: TSqlOperation);
begin
  CheckParent('rollback');
  if (FTracker.State <> stActive) and
    (FTracker.State <> stRollbackRequired) then
    Exit;
  FConn.FSession.Rollback(AOp);
  FTracker.MarkRolledBack();
  DetachFromParent();
end;

procedure TSqlDirectTransaction.Close;
var
  Op: TSqlOperation;
begin
  if (FTracker.State <> stActive) and
    (FTracker.State <> stRollbackRequired) then
    Exit;
  if FParentGone or FConn.FClosed then
  begin
    FTracker.MarkRolledBack();
    DetachFromParent();
    Exit;
  end;
  Op := SqlNoDeadline();
  try
    DoRollbackCleanup(Op);
  except
    on E: Exception do
    begin
      PoisonParentOnUnknown();
      FTracker.MarkRolledBack();
      raise;
    end;
  end;
  FTracker.MarkRolledBack();
  DetachFromParent();
end;

{ TSqlDirectSetLease }

constructor TSqlDirectSetLease.Create(AConn: TSqlDirectConnection);
begin
  inherited Create();
  FConn := AConn;
  FTxBegun := False;
end;

function TSqlDirectSetLease.LeaseSession: TSqlDriverSession;
begin
  Result := FConn.FSession;
end;

function TSqlDirectSetLease.LeaseGuard: TSqlLeaseGuard;
begin
  FConn.EnsureLiveCheckout();
  Result := FConn.FCheckout.Guard;
end;

function TSqlDirectSetLease.IsJoined: Boolean;
begin
  Result := False;
end;

procedure TSqlDirectSetLease.EnsureAcquired(const AOp: TSqlOperation);
begin
  FConn.RequireOpen('exec');
  FConn.RequireIdle('exec');
  FConn.RequireNoTx('exec');
  FConn.FSetBusy := True;
end;

procedure TSqlDirectSetLease.BeginOwnedTx(const AOp: TSqlOperation);
begin
  if FTxBegun then
    raise ESqlStateError.Create(
      'Set-owned transaction already began', 'blaise-sql',
      'begin', '', 0, sdUsable);
  { The reservation (factory checks plus EnsureAcquired) already
    verified parent idleness; re-checking it here would reject the
    set's own reservation. }
  FConn.RequireOpen('begin');
  FConn.RequireNoTx('begin');
  FConn.FSession.BeginTx(SqlDefaultTxOptions(), AOp);
  FTxBegun := True;
end;

procedure TSqlDirectSetLease.CommitOwnedTx(const AOp: TSqlOperation);
begin
  FConn.FSession.Commit(AOp);
  FTxBegun := False;
end;

procedure TSqlDirectSetLease.RollbackOwnedTx(const AOp: TSqlOperation);
begin
  if not FTxBegun then
    Exit;
  try
    NonCancellable(procedure
      begin
        FConn.FSession.Rollback(AOp);
      end);
  finally
    FTxBegun := False;
  end;
end;

function TSqlDirectSetLease.HasSavepoint: Boolean;
begin
  Result := False;
end;

function TSqlDirectSetLease.SavepointName: string;
begin
  Result := '';
end;

procedure TSqlDirectSetLease.EstablishSavepoint(const AOp: TSqlOperation);
begin
  raise ESqlStateError.Create(
    'Unnamed set lease has no savepoint', 'blaise-sql',
    'savepoint', '', 0, sdUsable);
end;

procedure TSqlDirectSetLease.RecoverToSavepoint(const AOp: TSqlOperation);
begin
  raise ESqlStateError.Create(
    'Unnamed set lease has no savepoint', 'blaise-sql',
    'savepoint', '', 0, sdUsable);
end;

procedure TSqlDirectSetLease.ReleaseSavepointScope(
  const AOp: TSqlOperation);
begin
  raise ESqlStateError.Create(
    'Unnamed set lease has no savepoint', 'blaise-sql',
    'savepoint', '', 0, sdUsable);
end;

procedure TSqlDirectSetLease.AbandonSavepointScope(
  const AOp: TSqlOperation);
begin
  raise ESqlStateError.Create(
    'Unnamed set lease has no savepoint', 'blaise-sql',
    'savepoint', '', 0, sdUsable);
end;

procedure TSqlDirectSetLease.NoteJoinedFailure;
begin
end;

function TSqlDirectSetLease.LeaseLive: Boolean;
begin
  Result := not FConn.FClosed;
end;

procedure TSqlDirectSetLease.ReleaseLease;
begin
  try
    RollbackOwnedTx(SqlNoDeadline());
  except
    on E: Exception do
    begin
    end;
  end;
  FConn.FSetBusy := False;
end;

procedure TSqlDirectSetLease.RetireLease(
  ADisposition: TSqlSessionDisposition);
var
  I: Int;
begin
  FTxBegun := False;
  FConn.FSetBusy := False;
  FConn.FClosed := True;
  try
    if FConn.FCheckout <> nil then
      FConn.FCheckout.Retire(sdRetire);
  except
    on E: Exception do
    begin
    end;
  end;
  for I := 0 to High(FConn.FRetired) do
  begin
    try
      FConn.FRetired[I].Retire(sdRetire);
    except
      on E: Exception do
      begin
      end;
    end;
  end;
  try
    FConn.FSession.Discard();
  except
    on E: Exception do
    begin
    end;
  end;
end;

{ TSqlDirectNamedSetLease }

constructor TSqlDirectNamedSetLease.Create(
  AConn: TSqlDirectConnection; const AName: string);
begin
  inherited Create(AConn);
  FName := AName;
  FEstablished := False;
end;

function TSqlDirectNamedSetLease.HasSavepoint: Boolean;
begin
  Result := True;
end;

function TSqlDirectNamedSetLease.SavepointName: string;
begin
  Result := FName;
end;

procedure TSqlDirectNamedSetLease.EstablishSavepoint(
  const AOp: TSqlOperation);
begin
  if FEstablished then
    raise ESqlStateError.Create('Savepoint already established',
      'blaise-sql', 'savepoint', '', 0, sdUsable);
  FConn.FSession.CreateSavepoint(FName, AOp);
  FEstablished := True;
end;

procedure TSqlDirectNamedSetLease.RecoverToSavepoint(
  const AOp: TSqlOperation);
begin
  raise ESqlStateError.Create(
    'Owned set lease recovers through full rollback', 'blaise-sql',
    'savepoint', '', 0, sdUsable);
end;

procedure TSqlDirectNamedSetLease.ReleaseSavepointScope(
  const AOp: TSqlOperation);
begin
  if not FEstablished then
    Exit;
  FConn.FSession.ReleaseSavepoint(FName, AOp);
  FEstablished := False;
end;

procedure TSqlDirectNamedSetLease.AbandonSavepointScope(
  const AOp: TSqlOperation);
begin
  if not FEstablished then
    Exit;
  try
    try
      FConn.FSession.RollbackToSavepoint(FName, AOp);
    except
      on E: Exception do
      begin
      end;
    end;
    try
      FConn.FSession.ReleaseSavepoint(FName, AOp);
    except
      on E: Exception do
      begin
      end;
    end;
  finally
    FEstablished := False;
  end;
end;

{ TSqlDirectJoinedLease }

constructor TSqlDirectJoinedLease.Create(
  ATx: TSqlDirectTransaction; const AName: string);
begin
  inherited Create();
  FTx := ATx;
  FName := AName;
end;

function TSqlDirectJoinedLease.LeaseSession: TSqlDriverSession;
begin
  Result := FTx.FConn.FSession;
end;

function TSqlDirectJoinedLease.LeaseGuard: TSqlLeaseGuard;
begin
  FTx.FConn.EnsureLiveCheckout();
  Result := FTx.FConn.FCheckout.Guard;
end;

function TSqlDirectJoinedLease.IsJoined: Boolean;
begin
  Result := True;
end;

procedure TSqlDirectJoinedLease.EnsureAcquired(const AOp: TSqlOperation);
begin
  FTx.CheckUsable('exec');
  FTx.FConn.RequireOpen('exec');
  FTx.FConn.RequireIdle('exec');
end;

procedure TSqlDirectJoinedLease.BeginOwnedTx(const AOp: TSqlOperation);
begin
end;

procedure TSqlDirectJoinedLease.CommitOwnedTx(const AOp: TSqlOperation);
begin
end;

procedure TSqlDirectJoinedLease.RollbackOwnedTx(const AOp: TSqlOperation);
begin
end;

function TSqlDirectJoinedLease.HasSavepoint: Boolean;
begin
  Result := FName <> '';
end;

function TSqlDirectJoinedLease.SavepointName: string;
begin
  Result := FName;
end;

procedure TSqlDirectJoinedLease.EstablishSavepoint(
  const AOp: TSqlOperation);
begin
  FTx.FSavepoints.Register(FName);
  try
    FTx.FConn.FSession.CreateSavepoint(FName, AOp);
  except
    on E: Exception do
    begin
      FTx.FSavepoints.Unregister(FName);
      raise;
    end;
  end;
end;

procedure TSqlDirectJoinedLease.RecoverToSavepoint(
  const AOp: TSqlOperation);
begin
  FTx.FConn.FSession.RollbackToSavepoint(FName, AOp);
  try
    FTx.FConn.FSession.ReleaseSavepoint(FName, AOp);
  except
    on E: Exception do
    begin
      raise ESqlSavepointReleaseError.Create(
        'Savepoint release failed after a successful rollback-to; ' +
        'the caller transaction recovered and remains usable: ' +
        E.Message, 'blaise-sql', 'release-savepoint', '', 0,
        sdUsable);
    end;
  end;
  FTx.FSavepoints.Unregister(FName);
end;

procedure TSqlDirectJoinedLease.ReleaseSavepointScope(
  const AOp: TSqlOperation);
begin
  FTx.FConn.FSession.ReleaseSavepoint(FName, AOp);
  FTx.FSavepoints.Unregister(FName);
end;

procedure TSqlDirectJoinedLease.AbandonSavepointScope(
  const AOp: TSqlOperation);
var
  RolledBack: Boolean;
begin
  RolledBack := False;
  try
    FTx.FConn.FSession.RollbackToSavepoint(FName, AOp);
    RolledBack := True;
  except
    on E: Exception do
    begin
    end;
  end;
  if RolledBack then
  begin
    try
      FTx.FConn.FSession.ReleaseSavepoint(FName, AOp);
    except
      on E: Exception do
        RolledBack := False;
    end;
  end;
  if RolledBack then
    FTx.FSavepoints.Unregister(FName);
end;

procedure TSqlDirectJoinedLease.NoteJoinedFailure;
begin
  FTx.FTracker.NoteCommandFailure();
end;

function TSqlDirectJoinedLease.LeaseLive: Boolean;
begin
  try
    FTx.CheckUsable('exec');
  except
    on E: Exception do
    begin
      Result := False;
      Exit;
    end;
  end;
  Result := not FTx.FConn.FClosed;
end;

procedure TSqlDirectJoinedLease.ReleaseLease;
begin
end;

procedure TSqlDirectJoinedLease.RetireLease(
  ADisposition: TSqlSessionDisposition);
begin
end;

end.
