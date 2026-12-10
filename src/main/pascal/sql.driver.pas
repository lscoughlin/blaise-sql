{
  blaise-sql — driver-author API.

  Unit Sql.Driver publishes the abstract connector/session/cursor hooks.
  A fake connector uses the same injection path as a production driver.
  Real session semantics (bind, exec, cursors, transactions, reset) belong
  to the concrete drivers; the optional batch hook defaults to scalar fallback.

  Design context: docs/design.adoc in this repository. }

unit Sql.Driver;

interface

uses
  Generics.Collections, Sql.Types, SysUtils;

type
  { One bound parameter in bind order. Name and Position resolve to the
    same logical slot; the driver lexes the SQL in the session's pattern
    mode at preflight to map them onto native slots. }
  TSqlBinding = record
    IsPositional: Boolean;
    Position: Int;
    Name: string;
    Value: TSqlValue;
  end;

  { Rewritten command handed to the driver: final SQL plus ordered typed
    binds, one slot per logical parameter in SQL order. }
  TSqlBoundCommand = record
    Sql: string;
    Pattern: TSqlNamedVariablePattern;
    Binds: array of TSqlValue;
  end;

  TSqlBoundCommandArray = array of TSqlBoundCommand;

  TSqlDriverCursor = class
    function ColumnCount: Int; virtual; abstract;
    function Column(AIndex: Int): TSqlColumn; virtual; abstract;
    function Fetch(const AOp: TSqlOperation): Boolean; virtual; abstract;
    function Value(AIndex: Int): TSqlValue; virtual; abstract;
    procedure Finish(const AOp: TSqlOperation); virtual; abstract;
  end;

  TSqlDriverSession = class
    function BindCommand(const ASql: string;
      APattern: TSqlNamedVariablePattern;
      const ABindings: array of TSqlBinding): TSqlBoundCommand;
      virtual; abstract;
    function Exec(const ACmd: TSqlBoundCommand;
      const AOp: TSqlOperation): TSqlCommandResult; virtual; abstract;
    function OpenCursor(const ACmd: TSqlBoundCommand;
      const AOp: TSqlOperation): TSqlDriverCursor; virtual; abstract;
    { Check the driver's transaction boundary for the requested writes.
      Rejects transaction control, savepoint manipulation and
      backend-specific implicit-commit or nontransactional writes. }
    procedure CheckTransactional(const ACmd: TSqlBoundCommand;
      const AOp: TSqlOperation); virtual; abstract;
    procedure BeginTx(const AOptions: TSqlTxOptions;
      const AOp: TSqlOperation); virtual; abstract;
    procedure CreateSavepoint(const AName: string;
      const AOp: TSqlOperation); virtual; abstract;
    procedure RollbackToSavepoint(const AName: string;
      const AOp: TSqlOperation); virtual; abstract;
    procedure ReleaseSavepoint(const AName: string;
      const AOp: TSqlOperation); virtual; abstract;
    procedure Commit(const AOp: TSqlOperation); virtual; abstract;
    procedure Rollback(const AOp: TSqlOperation); virtual; abstract;
    { True when the most recent Commit transmitted COMMIT and lost the
      acknowledgement to fibre cancellation: the commit may have taken
      effect even though EFiberCancelled propagated. Sticky: a session
      in this state is retired and never reused. Drivers that report
      an unknown commit only through ESqlUnknownOutcomeError leave the
      default False. The core consults this in its EFiberCancelled
      commit paths so a cancelled commit is never reported as
      not-committed when it may have committed. }
    function CommitLostToCancel: Boolean; virtual;
    procedure ResetForReuse(const AOp: TSqlOperation); virtual; abstract;
    { Retire the session immediately. Idempotent: repeated calls are
      safe (the pool may retire an already-discarded session while
      settling concurrent failures). }
    procedure Discard; virtual; abstract;
    { Optional batch hook (rewrite contract). Return True and fill AResults
      with one entry per input, in order, when the driver executes the whole
      batch itself (for example one binary-array Execute per eligible chunk).
      Return False to take the core scalar fallback: one execution per
      entry. The default implementation returns False. A driver that
      accepts only some entries must reject the batch before sending
      anything; partial driver execution is not negotiated. }
    function TryExecBatch(const AEntries: array of TSqlBoundCommand;
      const AOp: TSqlOperation;
      out AResults: TSqlCommandResultArray): Boolean; virtual;
  end;

  { One configured driver factory. Immutable and safe to share; explicit
    factory injection lets two pools use different credentials and lets
    tests supply a scripted driver. }
  TSqlConnector = class
  public
    function Open(const AOp: TSqlOperation): TSqlDriverSession;
      virtual; abstract;
  end;

function SqlPositionalBinding(APosition: Int;
  const AValue: TSqlValue): TSqlBinding;
function SqlNamedBinding(const AName: string;
  const AValue: TSqlValue): TSqlBinding;

implementation

function SqlPositionalBinding(APosition: Int;
  const AValue: TSqlValue): TSqlBinding;
begin
  Result.IsPositional := True;
  Result.Position := APosition;
  Result.Name := '';
  Result.Value := AValue;
end;

function SqlNamedBinding(const AName: string;
  const AValue: TSqlValue): TSqlBinding;
begin
  Result.IsPositional := False;
  Result.Position := -1;
  Result.Name := AName;
  Result.Value := AValue;
end;

function TSqlDriverSession.TryExecBatch(
  const AEntries: array of TSqlBoundCommand; const AOp: TSqlOperation;
  out AResults: TSqlCommandResultArray): Boolean;
begin
  AResults := nil;
  Result := False;
end;

function TSqlDriverSession.CommitLostToCancel: Boolean;
begin
  Result := False;
end;

end.
