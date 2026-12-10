{
  blaise-sql — scripted fake driver and fixtures (card F0).

  Unit Sql.Test.Driver implements a fake connector/session/cursor with
  an ordered call log, versioned handles, a controllable clock and
  manual gates, plus scriptable injections: failures before send, after
  execution, during fetch, on reset and on rollback-to, and a lost
  commit acknowledgement. It simulates both a driver-owned implicit
  cursor transaction (Firebird-style) and a failed explicit transaction.

  The same injection path a production driver uses backs the fake: the
  core will treat these handles like any driver. Downstream tests can
  assert which SQL ran on which session from the connector log. The log
  is mutex-guarded so pool tests driving sessions from dedicated threads
  keep an exact order. One logical owner per session still applies:
  drive one session from one fibre at a time and move the log cursor
  only from the test thread.
}

unit Sql.Test.Driver;

interface

uses
  async.fibers, async.mutex, Numerics.Decimal, Sql.Driver, Sql.Types,
  SysUtils;

type
  { Manual monotonic clock. Tests advance time explicitly, so deadline
    and ordering assertions need no sleeps. }
  TSqlFakeClock = class
  private
    FNowNs: Int64;
  public
    constructor Create(AStartNs: Int64);
    function NowNs: Int64;
    procedure Advance(ADeltaNs: Int64);
    procedure SetTime(ANowNs: Int64);
  end;

  { Manual latch. Wait reports immediately whether the gate is released;
    it never sleeps. Fibre tests poll it between yields; single-threaded
    tests pre-release it before the gated step. }
  TSqlFakeGate = class
  private
    FReleased: Boolean;
  public
    constructor Create(AReleased: Boolean);
    procedure Release;
    function IsReleased: Boolean;
    function Wait: Boolean;
  end;

  TSqlFakeCallKind = (fckOpen, fckBind, fckExec, fckOpenCursor, fckFetch,
    fckFinish, fckCheckTx, fckBegin, fckSavepoint, fckRollbackTo,
    fckReleaseSavepoint, fckCommit, fckRollback, fckReset, fckDiscard,
    fckTryBatch);

  { One ordered log entry. Seq numbers the call across all sessions;
    SessionId names the session; AtNs stamps the fake clock. }
  TSqlFakeCall = record
    Seq: Int64;
    SessionId: Int;
    Kind: TSqlFakeCallKind;
    Sql: string;
    AtNs: Int64;
    Note: string;
  end;

  TSqlFakeCallArray = array of TSqlFakeCall;
  TSqlFakeRow = array of TSqlValue;
  TSqlFakeRows = array of TSqlFakeRow;

  { Scripted failure. Disposition tells the core what to do with the
    session behind the failed call. }
  TSqlFakeError = record
    Active: Boolean;
    SqlState: string;
    Message: string;
    Disposition: TSqlSessionDisposition;
  end;

  TSqlFakeConnector = class(TSqlConnector)
  private
    FClock: TSqlFakeClock;
    FOwnsClock: Boolean;
    FMutex: TMutex;
    FLog: TSqlFakeCallArray;
    FSeq: Int64;
    FNextSessionId: Int;
    FLastSession: TSqlFakeSession;
    FCursorColumns: TSqlColumnArray;
    FCursorRows: TSqlFakeRows;
  public
    { Most recently opened session, for suites that need driver-side
      state (recorded binds, injected failures, row counts). }
    function LastSession: TSqlFakeSession;
    constructor Create(AClock: TSqlFakeClock);
    destructor Destroy; override;
    function Open(const AOp: TSqlOperation): TSqlDriverSession; override;
    procedure LogCall(ASessionId: Int; AKind: TSqlFakeCallKind;
      const ASql, ANote: string);
    function CallCount: Int;
    function Calls: TSqlFakeCallArray;
    function CallsForSession(ASessionId: Int): TSqlFakeCallArray;
    function KindCount(AKind: TSqlFakeCallKind): Int;
    property Clock: TSqlFakeClock read FClock;
    property CursorColumns: TSqlColumnArray read FCursorColumns
      write FCursorColumns;
    property CursorRows: TSqlFakeRows read FCursorRows write FCursorRows;
  end;

  TSqlFakeSession = class(TSqlDriverSession)
  private
    FConnector: TSqlFakeConnector;
    FSessionId: Int;
    FGeneration: Int64;
    FAlive: Boolean;
    FTxActive: Boolean;
    FTxFailed: Boolean;
    FImplicitTx: Boolean;
    FImplicitOpen: Boolean;
    FExecCount: Int64;
    FRowsAffected: Int64;
    FUnknownCount: Boolean;
    FLostToCancel: Boolean;
  public
    { Last submitted BindCommand inputs (bind-order entries), recorded
      by the S1/X1 suites to observe binding behavior end to end.
      Untouched when preflight rejects before the driver call. }
    LastBindSql: string;
    LastBindPattern: TSqlNamedVariablePattern;
    LastBindings: array of TSqlBinding;
  public
    FailBeforeSend: TSqlFakeError;
    FailAfterExec: TSqlFakeError;
    FailFetchAt: Int;
    FailFetchError: TSqlFakeError;
    FailReset: TSqlFakeError;
    FailRollbackTo: TSqlFakeError;
    FailRelease: TSqlFakeError;
    LoseCommitAck: Boolean;
    { Lose the COMMIT acknowledgement to fibre cancellation instead:
      Commit logs 'sent', records the lost acknowledgement and raises
      EFiberCancelled, so the core must still report unknown. }
    LoseCommitAckToCancel: Boolean;
    { Last transaction options handed to BeginTx, for the T1 suite. }
    LastTxOptions: TSqlTxOptions;
    LastTxOptionsSeen: Boolean;
    { Fail the Nth Exec call (1-based; -1 disables). Uses
      FailExecError, with the same transaction-fatal handling as
      FailAfterExec. FailExecCancelAt raises EFiberCancelled instead. }
    FailExecAt: Int;
    FailExecError: TSqlFakeError;
    FailExecCancelAt: Int;
    { Last operation handed to Exec/OpenCursor, for deadline tests. }
    LastOp: TSqlOperation;
    LastOpSeen: Boolean;
    { Optional driver batch path: when True, TryExecBatch accepts the
      whole batch (one result per entry from RowsAffected/UnknownCount)
      instead of declining to scalar fallback. }
    AcceptBatch: Boolean;
    TxFatalOnExecError: Boolean;
    constructor Create(AConnector: TSqlFakeConnector; ASessionId: Int);
    property SessionId: Int read FSessionId;
    property Generation: Int64 read FGeneration;
    property TxActive: Boolean read FTxActive;
    property TxFailed: Boolean read FTxFailed;
    property ImplicitTx: Boolean read FImplicitTx write FImplicitTx;
    property ExecCount: Int64 read FExecCount write FExecCount;
    property RowsAffected: Int64 read FRowsAffected write FRowsAffected;
    property UnknownCount: Boolean read FUnknownCount write FUnknownCount;
    function IsCurrent(AGeneration: Int64): Boolean;
    procedure CheckAlive(const AOp: string);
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
    function CommitLostToCancel: Boolean; override;
    procedure Rollback(const AOp: TSqlOperation); override;
    procedure ResetForReuse(const AOp: TSqlOperation); override;
    procedure Discard; override;
    function TryExecBatch(const AEntries: array of TSqlBoundCommand;
      const AOp: TSqlOperation;
      out AResults: TSqlCommandResultArray): Boolean; override;
  end;

  TSqlFakeCursor = class(TSqlDriverCursor)
  private
    FSession: TSqlFakeSession;
    FGeneration: Int64;
    FColumns: TSqlColumnArray;
    FRows: TSqlFakeRows;
    FPos: Int;
    FFinished: Boolean;
    procedure CheckGeneration(const AOp: string);
  public
    constructor Create(ASession: TSqlFakeSession;
      const AColumns: TSqlColumnArray; const ARows: TSqlFakeRows);
    function ColumnCount: Int; override;
    function Column(AIndex: Int): TSqlColumn; override;
    function Fetch(const AOp: TSqlOperation): Boolean; override;
    function Value(AIndex: Int): TSqlValue; override;
    procedure Finish(const AOp: TSqlOperation); override;
    property Position: Int read FPos;
  end;

function FakeError(const ASqlState, AMessage: string;
  ADisposition: TSqlSessionDisposition): TSqlFakeError;
function NoFakeError: TSqlFakeError;

{ Reusable test vectors. Columns carry full metadata; rows are stamped
  with SqlCell so every cell agrees with its descriptor. }
function FakeTwoColumns: TSqlColumnArray;
function FakeTwoRows(const AColumns: TSqlColumnArray): TSqlFakeRows;

implementation

function FakeError(const ASqlState, AMessage: string;
  ADisposition: TSqlSessionDisposition): TSqlFakeError;
begin
  Result.Active := True;
  Result.SqlState := ASqlState;
  Result.Message := AMessage;
  Result.Disposition := ADisposition;
end;

function NoFakeError: TSqlFakeError;
begin
  Result.Active := False;
  Result.SqlState := '';
  Result.Message := '';
  Result.Disposition := sdUsable;
end;

procedure RaiseFake(const AErr: TSqlFakeError; const ADefaultOp: string);
begin
  raise ESqlError.Create(AErr.Message, 'fake', ADefaultOp, AErr.SqlState,
    0, AErr.Disposition);
end;

{ TSqlFakeClock }

constructor TSqlFakeClock.Create(AStartNs: Int64);
begin
  inherited Create();
  FNowNs := AStartNs;
end;

function TSqlFakeClock.NowNs: Int64;
begin
  Result := FNowNs;
end;

procedure TSqlFakeClock.Advance(ADeltaNs: Int64);
begin
  FNowNs := FNowNs + ADeltaNs;
end;

procedure TSqlFakeClock.SetTime(ANowNs: Int64);
begin
  FNowNs := ANowNs;
end;

{ TSqlFakeGate }

constructor TSqlFakeGate.Create(AReleased: Boolean);
begin
  inherited Create();
  FReleased := AReleased;
end;

procedure TSqlFakeGate.Release;
begin
  FReleased := True;
end;

function TSqlFakeGate.IsReleased: Boolean;
begin
  Result := FReleased;
end;

function TSqlFakeGate.Wait: Boolean;
begin
  Result := FReleased;
end;

{ TSqlFakeConnector }

constructor TSqlFakeConnector.Create(AClock: TSqlFakeClock);
begin
  inherited Create();
  if AClock = nil then
  begin
    FClock := TSqlFakeClock.Create(0);
    FOwnsClock := True;
  end
  else
  begin
    FClock := AClock;
    FOwnsClock := False;
  end;
  FMutex := TMutex.Create();
  SetLength(FLog, 0);
  FSeq := 0;
  FNextSessionId := 1;
  SetLength(FCursorColumns, 0);
  SetLength(FCursorRows, 0);
end;

destructor TSqlFakeConnector.Destroy;
begin
  FMutex.Free();
  if FOwnsClock then
    FClock.Free();
  inherited Destroy();
end;

function TSqlFakeConnector.Open(const AOp: TSqlOperation): TSqlDriverSession;
begin
  FMutex.Lock();
  try
    Result := TSqlFakeSession.Create(Self, FNextSessionId);
    FLastSession := TSqlFakeSession(Result);
    FNextSessionId := FNextSessionId + 1;
  finally
    FMutex.Unlock();
  end;
  LogCall(TSqlFakeSession(Result).SessionId, fckOpen, '', '');
end;

function TSqlFakeConnector.LastSession: TSqlFakeSession;
begin
  FMutex.Lock();
  try
    Result := FLastSession;
  finally
    FMutex.Unlock();
  end;
end;

procedure TSqlFakeConnector.LogCall(ASessionId: Int;
  AKind: TSqlFakeCallKind; const ASql, ANote: string);
var
  Entry: TSqlFakeCall;
begin
  FMutex.Lock();
  try
    FSeq := FSeq + 1;
    Entry.Seq := FSeq;
    Entry.SessionId := ASessionId;
    Entry.Kind := AKind;
    Entry.Sql := ASql;
    Entry.AtNs := FClock.NowNs();
    Entry.Note := ANote;
    SetLength(FLog, Length(FLog) + 1);
    FLog[High(FLog)] := Entry;
  finally
    FMutex.Unlock();
  end;
end;

function TSqlFakeConnector.CallCount: Int;
begin
  FMutex.Lock();
  try
    Result := Length(FLog);
  finally
    FMutex.Unlock();
  end;
end;

function TSqlFakeConnector.Calls: TSqlFakeCallArray;
var
  I: Int;
begin
  FMutex.Lock();
  try
    SetLength(Result, Length(FLog));
    for I := 0 to High(FLog) do
      Result[I] := FLog[I];
  finally
    FMutex.Unlock();
  end;
end;

function TSqlFakeConnector.CallsForSession(
  ASessionId: Int): TSqlFakeCallArray;
var
  All: TSqlFakeCallArray;
  I, N: Int;
begin
  All := Calls();
  N := 0;
  for I := 0 to High(All) do
    if All[I].SessionId = ASessionId then
      N := N + 1;
  SetLength(Result, N);
  N := 0;
  for I := 0 to High(All) do
    if All[I].SessionId = ASessionId then
    begin
      Result[N] := All[I];
      N := N + 1;
    end;
end;

function TSqlFakeConnector.KindCount(AKind: TSqlFakeCallKind): Int;
var
  I: Int;
begin
  FMutex.Lock();
  try
    Result := 0;
    for I := 0 to High(FLog) do
      if FLog[I].Kind = AKind then
        Result := Result + 1;
  finally
    FMutex.Unlock();
  end;
end;

{ TSqlFakeSession }

constructor TSqlFakeSession.Create(AConnector: TSqlFakeConnector;
  ASessionId: Int);
begin
  inherited Create();
  FConnector := AConnector;
  FSessionId := ASessionId;
  FGeneration := 1;
  FAlive := True;
  FTxActive := False;
  FTxFailed := False;
  FImplicitTx := False;
  FImplicitOpen := False;
  FExecCount := 0;
  FRowsAffected := 1;
  FUnknownCount := False;
  FailBeforeSend := NoFakeError();
  FailAfterExec := NoFakeError();
  FailFetchAt := -1;
  FailFetchError := NoFakeError();
  FailReset := NoFakeError();
  FailRollbackTo := NoFakeError();
  FailRelease := NoFakeError();
  LoseCommitAck := False;
  LoseCommitAckToCancel := False;
  FLostToCancel := False;
  LastTxOptionsSeen := False;
  FailExecAt := -1;
  FailExecError := NoFakeError();
  FailExecCancelAt := -1;
  LastOpSeen := False;
  AcceptBatch := False;
  TxFatalOnExecError := True;
end;

function TSqlFakeSession.IsCurrent(AGeneration: Int64): Boolean;
begin
  Result := FAlive and (AGeneration = FGeneration);
end;

procedure TSqlFakeSession.CheckAlive(const AOp: string);
begin
  if not FAlive then
    raise ESqlStateError.Create('Fake session is discarded', 'fake',
      AOp, '', 0, sdRetire);
end;

function TSqlFakeSession.BindCommand(const ASql: string;
  APattern: TSqlNamedVariablePattern;
  const ABindings: array of TSqlBinding): TSqlBoundCommand;
var
  I: Int;
begin
  CheckAlive('bind');
  FConnector.LogCall(FSessionId, fckBind, ASql, '');
  if FailBeforeSend.Active then
  begin
    RaiseFake(FailBeforeSend, 'bind');
    Exit;
  end;
  LastBindSql := ASql;
  LastBindPattern := APattern;
  SetLength(LastBindings, Length(ABindings));
  for I := 0 to High(ABindings) do
    LastBindings[I] := ABindings[I];
  Result.Sql := ASql;
  Result.Pattern := APattern;
  SetLength(Result.Binds, Length(ABindings));
  for I := 0 to High(ABindings) do
    Result.Binds[I] := ABindings[I].Value;
end;

function TSqlFakeSession.Exec(const ACmd: TSqlBoundCommand;
  const AOp: TSqlOperation): TSqlCommandResult;
begin
  CheckAlive('exec');
  LastOp := AOp;
  LastOpSeen := True;
  if FailBeforeSend.Active then
  begin
    FConnector.LogCall(FSessionId, fckExec, ACmd.Sql, 'rejected pre-send');
    RaiseFake(FailBeforeSend, 'exec');
    Exit;
  end;
  FExecCount := FExecCount + 1;
  if (FailExecCancelAt >= 0) and (FExecCount = FailExecCancelAt) then
  begin
    FConnector.LogCall(FSessionId, fckExec, ACmd.Sql,
      'cancelled mid-batch');
    if FTxActive and TxFatalOnExecError then
      FTxFailed := True;
    raise EFiberCancelled.Create('fake mid-batch cancellation');
  end;
  FConnector.LogCall(FSessionId, fckExec, ACmd.Sql, 'sent');
  if FailAfterExec.Active then
  begin
    if FTxActive and TxFatalOnExecError then
      FTxFailed := True;
    RaiseFake(FailAfterExec, 'exec');
    Exit;
  end;
  if (FailExecAt >= 0) and (FExecCount = FailExecAt) then
  begin
    if FTxActive and TxFatalOnExecError then
      FTxFailed := True;
    RaiseFake(FailExecError, 'exec');
    Exit;
  end;
  Result.HasRowsAffected := not FUnknownCount;
  Result.RowsAffected := FRowsAffected;
end;

function TSqlFakeSession.TryExecBatch(
  const AEntries: array of TSqlBoundCommand;
  const AOp: TSqlOperation;
  out AResults: TSqlCommandResultArray): Boolean;
var
  I: Int;
  One: TSqlCommandResult;
begin
  FConnector.LogCall(FSessionId, fckTryBatch, '', 'batch hook');
  if not AcceptBatch then
  begin
    AResults := nil;
    Result := False;
    Exit;
  end;
  SetLength(AResults, 0);
  for I := 0 to High(AEntries) do
  begin
    One.HasRowsAffected := not FUnknownCount;
    One.RowsAffected := FRowsAffected;
    SqlAppendCommandResult(AResults, One);
  end;
  Result := True;
end;

function TSqlFakeSession.OpenCursor(const ACmd: TSqlBoundCommand;
  const AOp: TSqlOperation): TSqlDriverCursor;
begin
  CheckAlive('open-cursor');
  LastOp := AOp;
  LastOpSeen := True;
  if FailBeforeSend.Active then
  begin
    FConnector.LogCall(FSessionId, fckOpenCursor, ACmd.Sql,
      'rejected pre-send');
    RaiseFake(FailBeforeSend, 'open-cursor');
    Exit;
  end;
  FConnector.LogCall(FSessionId, fckOpenCursor, ACmd.Sql, 'sent');
  if FImplicitTx and (not FTxActive) then
  begin
    FTxActive := True;
    FImplicitOpen := True;
    FConnector.LogCall(FSessionId, fckBegin, '', 'implicit cursor tx');
  end;
  if FailAfterExec.Active then
  begin
    if FTxActive and TxFatalOnExecError then
      FTxFailed := True;
    RaiseFake(FailAfterExec, 'open-cursor');
    Exit;
  end;
  Result := TSqlFakeCursor.Create(Self, FConnector.CursorColumns,
    FConnector.CursorRows);
end;

procedure TSqlFakeSession.CheckTransactional(const ACmd: TSqlBoundCommand;
  const AOp: TSqlOperation);
var
  Upper: string;
begin
  CheckAlive('check-tx');
  FConnector.LogCall(FSessionId, fckCheckTx, ACmd.Sql, '');
  Upper := UpperCase(ACmd.Sql);
  if (Pos('BEGIN', Upper) >= 0) or (Pos('COMMIT', Upper) >= 0) or
    (Pos('ROLLBACK', Upper) >= 0) or (Pos('SAVEPOINT', Upper) >= 0) then
    raise ESqlBindingError.Create(
      'Fake driver rejects transaction control SQL', 'fake', 'check-tx',
      '', 0, sdUsable);
end;

procedure TSqlFakeSession.BeginTx(const AOptions: TSqlTxOptions;
  const AOp: TSqlOperation);
begin
  CheckAlive('begin');
  if FTxActive then
    raise ESqlStateError.Create(
      'Fake session already has an active transaction', 'fake', 'begin',
      '', 0, sdUsable);
  FConnector.LogCall(FSessionId, fckBegin, '', 'explicit');
  LastOp := AOp;
  LastOpSeen := True;
  LastTxOptions := AOptions;
  LastTxOptionsSeen := True;
  FTxActive := True;
  FTxFailed := False;
  FImplicitOpen := False;
end;

procedure TSqlFakeSession.CreateSavepoint(const AName: string;
  const AOp: TSqlOperation);
begin
  CheckAlive('savepoint');
  FConnector.LogCall(FSessionId, fckSavepoint, '', AName);
  LastOp := AOp;
  LastOpSeen := True;
end;

procedure TSqlFakeSession.RollbackToSavepoint(const AName: string;
  const AOp: TSqlOperation);
begin
  CheckAlive('rollback-to');
  FConnector.LogCall(FSessionId, fckRollbackTo, '', AName);
  LastOp := AOp;
  LastOpSeen := True;
  if FailRollbackTo.Active then
  begin
    RaiseFake(FailRollbackTo, 'rollback-to');
    Exit;
  end;
  { A successful rollback-to recovers the transaction: a recoverable
    command failure no longer forces the caller to roll back. }
  FTxFailed := False;
end;

procedure TSqlFakeSession.ReleaseSavepoint(const AName: string;
  const AOp: TSqlOperation);
begin
  CheckAlive('release-savepoint');
  FConnector.LogCall(FSessionId, fckReleaseSavepoint, '', AName);
  LastOp := AOp;
  LastOpSeen := True;
  if FailRelease.Active then
  begin
    RaiseFake(FailRelease, 'release-savepoint');
    Exit;
  end;
end;

procedure TSqlFakeSession.Commit(const AOp: TSqlOperation);
begin
  CheckAlive('commit');
  if not FTxActive then
    raise ESqlStateError.Create('Fake session has no active transaction',
      'fake', 'commit', '', 0, sdUsable);
  if FTxFailed then
    raise ESqlStateError.Create(
      'Fake transaction requires rollback after a failed command',
      'fake', 'commit', '', 0, sdRetire);
  FConnector.LogCall(FSessionId, fckCommit, '', 'sent');
  LastOp := AOp;
  LastOpSeen := True;
  if LoseCommitAckToCancel then
  begin
    FTxActive := False;
    FImplicitOpen := False;
    FLostToCancel := True;
    raise EFiberCancelled.Create('fake commit acknowledgement lost ' +
      'to cancellation');
  end;
  if LoseCommitAck then
  begin
    FTxActive := False;
    FImplicitOpen := False;
    raise ESqlUnknownOutcomeError.Create(
      'Fake commit acknowledgement lost', 'fake', 'commit', '', 0,
      sdUnknown);
  end;
  FTxActive := False;
  FImplicitOpen := False;
end;

function TSqlFakeSession.CommitLostToCancel: Boolean;
begin
  Result := FLostToCancel;
end;

procedure TSqlFakeSession.Rollback(const AOp: TSqlOperation);
begin
  CheckAlive('rollback');
  if not FTxActive then
  begin
    FConnector.LogCall(FSessionId, fckRollback, '', 'no active tx');
    Exit;
  end;
  FConnector.LogCall(FSessionId, fckRollback, '', 'sent');
  LastOp := AOp;
  LastOpSeen := True;
  FTxActive := False;
  FTxFailed := False;
  FImplicitOpen := False;
end;

procedure TSqlFakeSession.ResetForReuse(const AOp: TSqlOperation);
begin
  CheckAlive('reset');
  FConnector.LogCall(FSessionId, fckReset, '', '');
  if FailReset.Active then
  begin
    RaiseFake(FailReset, 'reset');
    Exit;
  end;
  FGeneration := FGeneration + 1;
  FTxActive := False;
  FTxFailed := False;
  FImplicitOpen := False;
end;

procedure TSqlFakeSession.Discard;
begin
  if not FAlive then
    Exit;
  FConnector.LogCall(FSessionId, fckDiscard, '', '');
  FAlive := False;
  FGeneration := FGeneration + 1;
  FTxActive := False;
  FImplicitOpen := False;
end;

{ TSqlFakeCursor }

constructor TSqlFakeCursor.Create(ASession: TSqlFakeSession;
  const AColumns: TSqlColumnArray; const ARows: TSqlFakeRows);
var
  I, J: Int;
begin
  inherited Create();
  FSession := ASession;
  FGeneration := ASession.Generation;
  FColumns := AColumns;
  SetLength(FRows, Length(ARows));
  for I := 0 to High(ARows) do
  begin
    SetLength(FRows[I], Length(ARows[I]));
    for J := 0 to High(ARows[I]) do
      FRows[I][J] := ARows[I][J];
  end;
  FPos := -1;
  FFinished := False;
end;

procedure TSqlFakeCursor.CheckGeneration(const AOp: string);
begin
  if not FSession.IsCurrent(FGeneration) then
    raise ESqlStateError.Create(
      'Fake cursor handle is stale: its session was reset or discarded',
      'fake', AOp, '', 0, sdRetire);
end;

function TSqlFakeCursor.ColumnCount: Int;
begin
  CheckGeneration('column-count');
  Result := Length(FColumns);
end;

function TSqlFakeCursor.Column(AIndex: Int): TSqlColumn;
begin
  CheckGeneration('column');
  Result := FColumns[AIndex];
end;

function TSqlFakeCursor.Fetch(const AOp: TSqlOperation): Boolean;
begin
  CheckGeneration('fetch');
  if FFinished then
  begin
    Result := False;
    Exit;
  end;
  FPos := FPos + 1;
  FSession.FConnector.LogCall(FSession.SessionId, fckFetch, '',
    'row ' + IntToStr(FPos));
  if (FSession.FailFetchAt >= 0) and (FPos = FSession.FailFetchAt) then
  begin
    if not FSession.FailFetchError.Active then
    begin
      FSession.FConnector.LogCall(FSession.SessionId, fckFetch, '',
        'unclean EOF at row ' + IntToStr(FPos));
      FFinished := True;
      Result := False;
      Exit;
    end;
    if FSession.TxFatalOnExecError and FSession.FTxActive then
      FSession.FTxFailed := True;
    RaiseFake(FSession.FailFetchError, 'fetch');
    Exit;
  end;
  if FPos >= Length(FRows) then
  begin
    FFinished := True;
    Result := False;
    Exit;
  end;
  Result := True;
end;

function TSqlFakeCursor.Value(AIndex: Int): TSqlValue;
begin
  CheckGeneration('value');
  if (FPos < 0) or (FPos >= Length(FRows)) then
    raise ESqlStateError.Create('Fake cursor is not positioned on a row',
      'fake', 'value', '', 0, sdUsable);
  if (AIndex < 0) or (AIndex >= Length(FRows[FPos])) then
    raise ESqlStateError.Create('Fake column index out of range', 'fake',
      'value', '', 0, sdUsable);
  Result := FRows[FPos][AIndex];
end;

procedure TSqlFakeCursor.Finish(const AOp: TSqlOperation);
begin
  CheckGeneration('finish');
  FSession.FConnector.LogCall(FSession.SessionId, fckFinish, '', '');
  FFinished := True;
  if FSession.FImplicitOpen then
  begin
    FSession.FConnector.LogCall(FSession.SessionId, fckCommit, '',
      'implicit cursor tx');
    FSession.FTxActive := False;
    FSession.FImplicitOpen := False;
  end;
end;

function FakeTwoColumns: TSqlColumnArray;
begin
  SetLength(Result, 2);
  Result[0] := SqlColumnEx('id', 0, skInt64, 'int8', 0, 0, False);
  Result[1] := SqlColumnEx('total', 1, skDecimal, 'numeric', 10, 2, True);
end;

function FakeTwoRows(const AColumns: TSqlColumnArray): TSqlFakeRows;
begin
  SetLength(Result, 2);
  SetLength(Result[0], 2);
  Result[0][0] := SqlCell(AColumns[0], SqlInt64(1));
  Result[0][1] := SqlCell(AColumns[1], SqlDecimal(DecFromStr('19.99')));
  SetLength(Result[1], 2);
  Result[1][0] := SqlCell(AColumns[0], SqlInt64(2));
  Result[1][1] := SqlCell(AColumns[1], SqlNull(skDecimal));
end;

end.
