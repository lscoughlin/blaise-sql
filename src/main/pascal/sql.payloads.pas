{
  blaise-sql — streaming and document payload storage.

  Unit Sql.Payloads owns the byte mechanics behind binary and text
  snapshots: chunked reads from the caller's current position through
  EOF, incremental UTF-8 validation, bounded in-memory buffering with
  spill to an owned temporary file, independent readers over shared
  backing storage, and cleanup of the spill when the last reference
  goes away or when an error aborts the snapshot.

  The unit deliberately does not use Sql.Types, so the dependency runs
  one way: Sql.Types calls into Sql.Payloads and maps failures onto the
  SQL error vocabulary (binding errors for bad input, stream errors for
  I/O failures). No interface cycle can form.

  Threading: a storage object is safe to share across readers once the
  snapshot completes (readers only read). Snapshotting itself is a
  single-owner operation.

  Design context: docs/design.adoc in this repository. }

unit Sql.Payloads;

interface

uses
  Streams, SysUtils, Uuid;

const
  { Largest single Read chunk during a snapshot. Bounded reads keep
    client memory flat for a single large field. }
  SqlPayloadChunkSize = 32768;

  { Snapshots up to this many bytes stay in memory; anything larger
    spills to an owned temporary file. }
  SqlPayloadMemoryBudget = 262144;

type
  TSqlByteArray = array of Byte;

  { Raised for snapshot input problems detected here: a nil source or
    invalid/truncated UTF-8. Sql.Types maps these onto ESqlBindingError.
    Transport and spill I/O failures surface as EStreamError. }
  ESqlPayloadError = class(Exception)
  end;

  { Owned backing storage for one binary or UTF-8 text snapshot.
    Either a memory copy (small) or an owned temporary file (spilled).
    Blaise ARC frees the storage when the last reference — value cell
    or reader — goes away; the destructor removes the spill file. }
  TSqlPayloadStorage = class
  private
    FSize: Int64;
    FSpilled: Boolean;
    FBytes: array of Byte;
    FPath: string;
  public
    constructor CreateMemory(const AData: array of Byte; ACount: Int);
    constructor CreateSpilled(const APath: string; ASize: Int64);
    destructor Destroy; override;
    property Size: Int64 read FSize;
    property Spilled: Boolean read FSpilled;
    property SpillPath: string read FPath;
    { Open an independent reader at offset zero. The caller closes it.
      Every reader has its own position; readers stay usable after the
      owning value is released because they retain this storage. }
    function OpenStream: IInputStream;
    { Open an independent text reader at byte zero over the stored
      UTF-8 bytes. The caller closes it. Line endings are preserved. }
    function OpenTextReader: TStreamReader;
    { Fresh copy of the stored bytes. }
    function ToBytes: TSqlByteArray;
    { Stored bytes as a string, byte for byte. }
    function ToText: string;
  end;

  { Independent in-memory reader over a storage object. Retains the
    storage so the bytes survive the owning value. }
  TSqlMemoryStream = class(TInputStream, IInputStream, ICloseable)
  private
    FStorage: TSqlPayloadStorage;
    FPos: Int64;
    FClosed: Boolean;
  public
    constructor Create(AStorage: TSqlPayloadStorage);
    function Read(Buf: Pointer; Count: Int): Int; override;
    procedure Close; override;
  end;

{ Snapshot the bytes from the caller's current position through EOF.
  The source stays open; its position advances. A source read failure
  propagates and any partial spill is removed. }
function SnapshotBinary(Source: IInputStream): TSqlPayloadStorage;

{ As SnapshotBinary, but every byte must be valid UTF-8. Validation is
  incremental across chunk boundaries, so a multibyte character split
  across reads is accepted while an invalid or truncated sequence
  raises ESqlPayloadError. Original bytes (including CRLF) are kept. }
function SnapshotText(Source: IInputStream): TSqlPayloadStorage;

{ Validate a complete byte buffer as UTF-8. Used by tests and by
  callers that already hold the bytes. Raises ESqlPayloadError. }
procedure CheckUtf8(const AData: array of Byte; ACount: Int);

implementation

type
  { Incremental UTF-8 validator. Feed one byte at a time; the
    continuation state carries across chunk boundaries. }
  TUtf8Validator = record
    FNeed: Int;
    FLo: Int;
    FHi: Int;
    procedure Reset;
    procedure Feed(B: Byte);
    procedure CheckComplete;
  end;

procedure TUtf8Validator.Reset;
begin
  FNeed := 0;
  FLo := 0;
  FHi := 0;
end;

procedure TUtf8Validator.Feed(B: Byte);
var
  V: Int;
begin
  V := Int(B);
  if FNeed = 0 then
  begin
    if V < $80 then
      Exit;
    if (V >= $C2) and (V <= $DF) then
    begin
      FNeed := 1;
      FLo := $80;
      FHi := $BF;
      Exit;
    end;
    if V = $E0 then
    begin
      FNeed := 2;
      FLo := $A0;
      FHi := $BF;
      Exit;
    end;
    if ((V >= $E1) and (V <= $EC)) or ((V >= $EE) and (V <= $EF)) then
    begin
      FNeed := 2;
      FLo := $80;
      FHi := $BF;
      Exit;
    end;
    if V = $ED then
    begin
      FNeed := 2;
      FLo := $80;
      FHi := $9F;
      Exit;
    end;
    if V = $F0 then
    begin
      FNeed := 3;
      FLo := $90;
      FHi := $BF;
      Exit;
    end;
    if (V >= $F1) and (V <= $F3) then
    begin
      FNeed := 3;
      FLo := $80;
      FHi := $BF;
      Exit;
    end;
    if V = $F4 then
    begin
      FNeed := 3;
      FLo := $80;
      FHi := $8F;
      Exit;
    end;
    raise ESqlPayloadError.Create(
      'Invalid UTF-8 lead byte in stream snapshot');
  end;
  if (V < FLo) or (V > FHi) then
    raise ESqlPayloadError.Create(
      'Invalid UTF-8 continuation byte in stream snapshot');
  FLo := $80;
  FHi := $BF;
  FNeed := FNeed - 1;
end;

procedure TUtf8Validator.CheckComplete;
begin
  if FNeed <> 0 then
    raise ESqlPayloadError.Create(
      'Truncated UTF-8 sequence in stream snapshot');
end;

procedure CheckUtf8(const AData: array of Byte; ACount: Int);
var
  V: TUtf8Validator;
  I: Int;
begin
  V.Reset();
  for I := 0 to ACount - 1 do
    V.Feed(AData[I]);
  V.CheckComplete();
end;

{ Build a spill path inside the process temporary directory with a
  random leaf so concurrent jobs never share a file. }
function TempPayloadPath: string;
var
  Dir: string;
begin
  Dir := GetEnvironmentVariable('TMPDIR');
  if Dir = '' then
    Dir := '/tmp';
  Result := Dir + DirectorySeparator + 'blaise-sql-payload-' +
    TUuid.RandomUuid().ToString() + '.bin';
end;

constructor TSqlPayloadStorage.CreateMemory(const AData: array of Byte;
  ACount: Int);
var
  I: Int;
begin
  inherited Create();
  SetLength(FBytes, ACount);
  for I := 0 to ACount - 1 do
    FBytes[I] := AData[I];
  FSize := Int64(ACount);
  FSpilled := False;
  FPath := '';
end;

constructor TSqlPayloadStorage.CreateSpilled(const APath: string;
  ASize: Int64);
begin
  inherited Create();
  SetLength(FBytes, 0);
  FSize := ASize;
  FSpilled := True;
  FPath := APath;
end;

destructor TSqlPayloadStorage.Destroy;
begin
  if FSpilled and (FPath <> '') then
  begin
    if FileExists(FPath) then
      DeleteFile(FPath);
    FPath := '';
  end;
  inherited Destroy();
end;

function TSqlPayloadStorage.OpenStream: IInputStream;
begin
  if FSpilled then
    Result := TFileInputStream.Create(FPath)
  else
    Result := TSqlMemoryStream.Create(Self);
end;

function TSqlPayloadStorage.OpenTextReader: TStreamReader;
begin
  if FSpilled then
    Result := TStreamReader.Create(TFileInputStream.Create(FPath))
  else
    Result := TStreamReader.Create(TSqlMemoryStream.Create(Self));
end;

function TSqlPayloadStorage.ToBytes: TSqlByteArray;
var
  InStream: IInputStream;
  Got, Total, I: Int;
  Buf: array[0..32767] of Byte;
begin
  SetLength(Result, 0);
  if not FSpilled then
  begin
    SetLength(Result, Length(FBytes));
    for I := 0 to High(FBytes) do
      Result[I] := FBytes[I];
    Exit;
  end;
  InStream := TFileInputStream.Create(FPath);
  try
    Total := 0;
    repeat
      Got := InStream.Read(@Buf[0], 32768);
      if Got < 0 then
        raise EStreamError.Create('Read failed on spill file: ' + FPath);
      if Got = 0 then
        Break;
      SetLength(Result, Total + Got);
      for I := 0 to Got - 1 do
        Result[Total + I] := Buf[I];
      Total := Total + Got;
    until False;
  finally
    InStream.Close();
  end;
end;

function TSqlPayloadStorage.ToText: string;
var
  Raw: TSqlByteArray;
  I: Int;
begin
  Result := '';
  Raw := ToBytes();
  for I := 0 to High(Raw) do
    Result := Result + Chr(Raw[I]);
end;

constructor TSqlMemoryStream.Create(AStorage: TSqlPayloadStorage);
begin
  inherited Create();
  FStorage := AStorage;
  FPos := 0;
  FClosed := False;
end;

function TSqlMemoryStream.Read(Buf: Pointer; Count: Int): Int;
var
  Avail: Int64;
  I, Base: Int;
  PB: ^Byte;
begin
  if FClosed then
  begin
    Result := 0;
    Exit;
  end;
  if Count <= 0 then
  begin
    Result := 0;
    Exit;
  end;
  Avail := FStorage.FSize - FPos;
  if Avail <= 0 then
  begin
    Result := 0;
    Exit;
  end;
  if Int64(Count) > Avail then
    Count := Int(Avail);
  Base := Int(FPos);
  for I := 0 to Count - 1 do
  begin
    PB := Pointer(Int64(Buf) + Int64(I));
    PB^ := FStorage.FBytes[Base + I];
  end;
  FPos := FPos + Int64(Count);
  Result := Count;
end;

procedure TSqlMemoryStream.Close;
begin
  FClosed := True;
end;

{ Shared snapshot engine. When AValidate is True every byte passes the
  incremental UTF-8 validator. Buffers in memory up to the budget, then
  spills to an owned temp file. Never closes Source. }
function Snapshot(Source: IInputStream;
  AValidate: Boolean): TSqlPayloadStorage;
var
  Buf: array[0..32767] of Byte;
  Mem: array of Byte;
  MemLen: Int;
  Total: Int64;
  Spilled: Boolean;
  Path: string;
  Spill: TFileOutputStream;
  Validator: TUtf8Validator;
  N, I, OldLen: Int;
begin
  if Source = nil then
    raise ESqlPayloadError.Create('Cannot snapshot a nil stream');
  Validator.Reset();
  SetLength(Mem, 0);
  MemLen := 0;
  Total := 0;
  Spilled := False;
  Path := '';
  Spill := nil;
  try
    repeat
      N := Source.Read(@Buf[0], 32768);
      if N < 0 then
        raise EStreamError.Create('Stream snapshot read failed');
      if N = 0 then
        Break;
      if AValidate then
        for I := 0 to N - 1 do
          Validator.Feed(Buf[I]);
      if (not Spilled) and (Total + Int64(N) > Int64(SqlPayloadMemoryBudget)) then
      begin
        Path := TempPayloadPath();
        Spill := TFileOutputStream.Create(Path);
        if MemLen > 0 then
          Spill.Write(@Mem[0], MemLen);
        Spill.Write(@Buf[0], N);
        Spilled := True;
        SetLength(Mem, 0);
        MemLen := 0;
      end
      else if Spilled then
        Spill.Write(@Buf[0], N)
      else
      begin
        OldLen := MemLen;
        MemLen := MemLen + N;
        SetLength(Mem, MemLen);
        for I := 0 to N - 1 do
          Mem[OldLen + I] := Buf[I];
      end;
      Total := Total + Int64(N);
    until False;
    if AValidate then
      Validator.CheckComplete();
    if Spilled then
    begin
      Spill.Close();
      Spill := nil;
      Result := TSqlPayloadStorage.CreateSpilled(Path, Total);
      Path := '';
    end
    else
      Result := TSqlPayloadStorage.CreateMemory(Mem, MemLen);
  except
    on E: Exception do
    begin
      if Spill <> nil then
      begin
        Spill.Close();
        Spill := nil;
      end;
      if Path <> '' then
      begin
        if FileExists(Path) then
          DeleteFile(Path);
        Path := '';
      end;
      raise;
    end;
  end;
end;

function SnapshotBinary(Source: IInputStream): TSqlPayloadStorage;
begin
  Result := Snapshot(Source, False);
end;

function SnapshotText(Source: IInputStream): TSqlPayloadStorage;
begin
  Result := Snapshot(Source, True);
end;

end.
