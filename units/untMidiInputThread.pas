unit untMidiInputThread;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, untPortMidiDyn, untRtMidiAPI;

type
  TMidiInputBackend = (mibPortMidi, mibRtMidi, mibCoreMidi, mibAlsa, mibJack);

function RtMidiApiForBackend(ABackend: TMidiInputBackend): LongInt;
function MidiBackendAvailable(ABackend: TMidiInputBackend): Boolean;
function MidiBackendDisplayName(ABackend: TMidiInputBackend): string;
function MidiBackendFromName(const AName: string): TMidiInputBackend;

type
  TOnMidiInData = procedure(const ADeviceIndex: integer;
    const AStatus, AData1, AData2: byte) of object;
  TOnSysExData = procedure(const ADeviceIndex: integer;
    const AStream: TMemoryStream) of object;
  TOnMidiInputError = procedure(const AMessage: string) of object;

  TMidiInputReader = class;

  TMidiQueuedEventKind = (qekShort, qekSysEx, qekError);
  TMidiQueuedEvent = class
    Kind: TMidiQueuedEventKind;
    Status, Data1, Data2: Byte;
    Stream: TMemoryStream;
    ErrorText: string;
    destructor Destroy; override;
  end;

  TMidiInputReader = class(TThread)
  private
    FBackend: TMidiInputBackend;
    FDeviceIndex: Integer;
    FPortMidiDeviceID: TPmDeviceID;
    FOnMidiData: TOnMidiInData;
    FOnSysExData: TOnSysExData;
    FOnError: TOnMidiInputError;
    FReady: PRTLEvent;
    FReadySignaled: Boolean;
    FStarted: Boolean;
    FOpenOK: Boolean;
    FErrorText: string;
    FPortStream: TPortMidiStream;
    FRtDevice: TRtMidiHandle;
    FRtOpened: Boolean;
    FRtCallbackSet: Boolean;
    FSysExStream: TMemoryStream;
    FQueueLock: TRTLCriticalSection;
    FPending: TList;
    FDispatchQueued: Boolean;
    FQueueOverflow: Boolean;
    FPendingSysExBytes: QWord;
    FSysExStartedAt: QWord;
    procedure QueueShort(AStatus, AData1, AData2: Byte);
    procedure QueueSysEx(AStream: TMemoryStream);
    procedure QueueError(const AMessage: string);
    procedure DispatchPending;
    procedure ProcessByte(AValue: Byte);
    procedure CheckSysExTimeout;
    procedure ProcessRtMessage(const AData: array of Byte);
    procedure ProcessPortMidiEvent(const AMessage: TPmMessage);
    procedure RunPortMidi;
    procedure RunRtMidi;
    procedure SetOpenResult(AOK: Boolean; const AError: string);
  protected
    procedure Execute; override;
  public
    constructor Create(ABackend: TMidiInputBackend; ADeviceIndex: Integer;
      APortMidiDeviceID: TPmDeviceID; AOnMidiData: TOnMidiInData;
      AOnSysExData: TOnSysExData; AOnError: TOnMidiInputError);
    destructor Destroy; override;
    function StartAndWait: Boolean;
    procedure StopAndWait;
    property ErrorText: string read FErrorText;
  end;

implementation

function RtMidiApiForBackend(ABackend: TMidiInputBackend): LongInt;
begin
  case ABackend of
    mibCoreMidi: Result := 1;
    mibAlsa: Result := 2;
    mibJack: Result := 3;
  else
    Result := 0;
  end;
end;

function MidiBackendAvailable(ABackend: TMidiInputBackend): Boolean;
begin
  case ABackend of
    mibPortMidi: Result := PortMidiAvailable;
    mibRtMidi: Result := RtMidiAvailable;
    mibJack: Result := False; // Experimental until JACK server lifecycle is tested.
  else
    Result := RtMidiApiAvailable(RtMidiApiForBackend(ABackend));
  end;
end;

function MidiBackendDisplayName(ABackend: TMidiInputBackend): string;
begin
  case ABackend of
    mibPortMidi: Result := 'PortMidi';
    mibRtMidi: Result := 'RtMidi (automatic)';
    mibCoreMidi: Result := 'CoreMIDI';
    mibAlsa: Result := 'ALSA Sequencer';
    mibJack: Result := 'JACK MIDI';
  else
    Result := 'Unknown MIDI backend';
  end;
end;

function MidiBackendFromName(const AName: string): TMidiInputBackend;
begin
  if SameText(AName, 'CoreMIDI') then Exit(mibCoreMidi);
  if SameText(AName, 'ALSA Sequencer') then Exit(mibAlsa);
  if SameText(AName, 'JACK MIDI') then Exit(mibJack);
  if SameText(AName, 'RtMidi') or SameText(AName, 'RtMidi (automatic)') then
    Exit(mibRtMidi);
  Result := mibPortMidi;
end;

const
  MAX_PENDING_EVENTS = 4096;
  MAX_PENDING_SYSEX_BYTES = 16 * 1024 * 1024;
  MAX_SYSEX_MESSAGE_BYTES = 1024 * 1024;
  SYSEX_TIMEOUT_MS = 30000;

procedure RtMidiInputCallback(TimeStamp: Double; MessageData: PByte;
  MessageSize: SizeUInt; UserData: Pointer); cdecl;
var
  Reader: TMidiInputReader;
  Data: array of Byte;
  I: SizeUInt;
begin
  if (UserData = nil) or (MessageData = nil) or (MessageSize = 0) then Exit;
  Reader := TMidiInputReader(UserData);
  if MessageSize > MAX_SYSEX_MESSAGE_BYTES then
  begin
    Reader.QueueError('RtMidi message exceeded the configured maximum size');
    Exit;
  end;
  if MessageSize > High(SizeInt) then Exit;
  try
    SetLength(Data, SizeInt(MessageSize));
    for I := 0 to MessageSize - 1 do Data[I] := MessageData[I];
    Reader.ProcessRtMessage(Data);
  except
    on E: Exception do Reader.QueueError(E.Message);
  end;
end;

destructor TMidiQueuedEvent.Destroy;
begin
  FreeAndNil(Stream);
  inherited Destroy;
end;

constructor TMidiInputReader.Create(ABackend: TMidiInputBackend;
  ADeviceIndex: Integer; APortMidiDeviceID: TPmDeviceID;
  AOnMidiData: TOnMidiInData; AOnSysExData: TOnSysExData;
  AOnError: TOnMidiInputError);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FBackend := ABackend;
  FDeviceIndex := ADeviceIndex;
  FPortMidiDeviceID := APortMidiDeviceID;
  FOnMidiData := AOnMidiData;
  FOnSysExData := AOnSysExData;
  FOnError := AOnError;
  FReady := RTLEventCreate;
  FReadySignaled := False;
  InitCriticalSection(FQueueLock);
  FPending := TList.Create;
  FQueueOverflow := False;
  FPendingSysExBytes := 0;
  FSysExStartedAt := 0;
  FPortStream := nil;
  FRtDevice := nil;
  FRtOpened := False;
  FRtCallbackSet := False;
  FSysExStream := nil;
end;

destructor TMidiInputReader.Destroy;
var
  I: Integer;
begin
  StopAndWait;
  TThread.RemoveQueuedEvents(Self);
  EnterCriticalSection(FQueueLock);
  try
    for I := 0 to FPending.Count - 1 do TObject(FPending[I]).Free;
    FPending.Clear;
  finally
    LeaveCriticalSection(FQueueLock);
  end;
  FPending.Free;
  DoneCriticalSection(FQueueLock);
  RTLEventDestroy(FReady);
  inherited Destroy;
end;

procedure TMidiInputReader.SetOpenResult(AOK: Boolean; const AError: string);
begin
  FOpenOK := AOK;
  FErrorText := AError;
  FReadySignaled := True;
  RTLEventSetEvent(FReady);
end;

function TMidiInputReader.StartAndWait: Boolean;
begin
  if FStarted then Exit(FOpenOK);
  FStarted := True;
  Start;
  RTLEventWaitFor(FReady, 30000);
  if not FReadySignaled then
  begin
    Terminate;
    WaitFor;
    FErrorText := 'Timed out while opening MIDI input';
    Exit(False);
  end;
  Result := FOpenOK;
  if not Result then WaitFor;
end;

procedure TMidiInputReader.StopAndWait;
begin
  if FStarted and (not Finished) then
  begin
    Terminate;
    WaitFor;
  end;
end;

procedure TMidiInputReader.QueueShort(AStatus, AData1, AData2: Byte);
var
  E: TMidiQueuedEvent;
  NeedQueue, Accepted: Boolean;
begin
  E := TMidiQueuedEvent.Create;
  E.Kind := qekShort;
  E.Status := AStatus;
  E.Data1 := AData1;
  E.Data2 := AData2;
  Accepted := False;
  EnterCriticalSection(FQueueLock);
  try
    if FPending.Count < MAX_PENDING_EVENTS then
    begin
      FPending.Add(E);
      Accepted := True;
      NeedQueue := not FDispatchQueued;
      FDispatchQueued := True;
    end
    else
      FQueueOverflow := True;
  finally
    LeaveCriticalSection(FQueueLock);
  end;
  if not Accepted then E.Free
  else if NeedQueue then TThread.Queue(Self, @DispatchPending);
end;

procedure TMidiInputReader.QueueSysEx(AStream: TMemoryStream);
var
  E: TMidiQueuedEvent;
  NeedQueue, Accepted: Boolean;
begin
  if not Assigned(AStream) then Exit;
  E := TMidiQueuedEvent.Create;
  E.Kind := qekSysEx;
  E.Stream := AStream;
  Accepted := False;
  EnterCriticalSection(FQueueLock);
  try
    if (AStream.Size <= MAX_SYSEX_MESSAGE_BYTES) and
      (FPending.Count < MAX_PENDING_EVENTS) and
      (FPendingSysExBytes + QWord(AStream.Size) <= MAX_PENDING_SYSEX_BYTES) then
    begin
      FPending.Add(E);
      Inc(FPendingSysExBytes, QWord(AStream.Size));
      Accepted := True;
      NeedQueue := not FDispatchQueued;
      FDispatchQueued := True;
    end
    else
      FQueueOverflow := True;
  finally
    LeaveCriticalSection(FQueueLock);
  end;
  if not Accepted then E.Free
  else if NeedQueue then TThread.Queue(Self, @DispatchPending);
end;

procedure TMidiInputReader.QueueError(const AMessage: string);
var
  E: TMidiQueuedEvent;
  NeedQueue, Accepted: Boolean;
begin
  E := TMidiQueuedEvent.Create;
  E.Kind := qekError;
  E.ErrorText := AMessage;
  Accepted := False;
  EnterCriticalSection(FQueueLock);
  try
    if FPending.Count < MAX_PENDING_EVENTS then
    begin
      FPending.Add(E);
      Accepted := True;
      NeedQueue := not FDispatchQueued;
      FDispatchQueued := True;
    end
    else
      FQueueOverflow := True;
  finally
    LeaveCriticalSection(FQueueLock);
  end;
  if not Accepted then E.Free
  else if NeedQueue then TThread.Queue(Self, @DispatchPending);
end;

procedure TMidiInputReader.DispatchPending;
var
  Local: TList;
  E: TMidiQueuedEvent;
  I: Integer;
  Overflowed: Boolean;
begin
  Local := TList.Create;
  EnterCriticalSection(FQueueLock);
  try
    Local.Assign(FPending);
    FPending.Clear;
    FPendingSysExBytes := 0;
    Overflowed := FQueueOverflow;
    FQueueOverflow := False;
    FDispatchQueued := False;
  finally
    LeaveCriticalSection(FQueueLock);
  end;
  if Overflowed then
  begin
    E := TMidiQueuedEvent.Create;
    E.Kind := qekError;
    E.ErrorText := 'MIDI input queue limit reached; incoming events were dropped';
    Local.Add(E);
  end;
  try
    for I := 0 to Local.Count - 1 do
    begin
      E := TMidiQueuedEvent(Local[I]);
      try
        case E.Kind of
          qekShort:
            if Assigned(FOnMidiData) then
              FOnMidiData(FDeviceIndex, E.Status, E.Data1, E.Data2);
          qekSysEx:
            if Assigned(FOnSysExData) then
              FOnSysExData(FDeviceIndex, E.Stream);
          qekError:
            if Assigned(FOnError) then FOnError(E.ErrorText);
        end;
      finally
        E.Free;
      end;
    end;
  finally
    Local.Free;
  end;
end;

procedure TMidiInputReader.CheckSysExTimeout;
begin
  if (FSysExStream <> nil) and
    ((GetTickCount64 - FSysExStartedAt) > SYSEX_TIMEOUT_MS) then
  begin
    FreeAndNil(FSysExStream);
    QueueError('Timed out while receiving an incomplete SysEx message');
  end;
end;

procedure TMidiInputReader.ProcessByte(AValue: Byte);
var
  S: TMemoryStream;
begin
  // MIDI real-time bytes may be interleaved with a SysEx message.
  if AValue >= $F8 then
  begin
    if (AValue <> $F8) and (AValue <> $FE) then QueueShort(AValue, 0, 0);
    Exit;
  end;

  CheckSysExTimeout;

  if FSysExStream <> nil then
  begin
    if FSysExStream.Size >= MAX_SYSEX_MESSAGE_BYTES then
    begin
      FreeAndNil(FSysExStream);
      QueueError('SysEx message exceeded the configured maximum size');
      Exit;
    end;

    if AValue = $F7 then
    begin
      FSysExStream.WriteByte(AValue);
      S := FSysExStream;
      FSysExStream := nil;
      QueueSysEx(S);
    end
    else if AValue = $F0 then
    begin
      FreeAndNil(FSysExStream);
      QueueError('Unexpected F0 inside an unfinished SysEx message');
      FSysExStream := TMemoryStream.Create;
      FSysExStream.WriteByte(AValue);
      FSysExStartedAt := GetTickCount64;
    end
    else if AValue <= $7F then
      FSysExStream.WriteByte(AValue)
    else
    begin
      FreeAndNil(FSysExStream);
      QueueError('Invalid status byte inside SysEx message');
    end;
    Exit;
  end;

  if AValue = $F0 then
  begin
    FSysExStream := TMemoryStream.Create;
    FSysExStream.WriteByte(AValue);
    FSysExStartedAt := GetTickCount64;
  end
  else if AValue >= $80 then
    QueueShort(AValue, 0, 0);
end;

procedure TMidiInputReader.ProcessPortMidiEvent(const AMessage: TPmMessage);
var
  B: array[0..3] of Byte;
  I: Integer;
begin
  B[0] := AMessage and $FF;
  B[1] := (AMessage shr 8) and $FF;
  B[2] := (AMessage shr 16) and $FF;
  B[3] := (AMessage shr 24) and $FF;

  if (FSysExStream = nil) and (B[0] >= $80) and (B[0] <> $F0) then
  begin
    if B[0] >= $F8 then
    begin
      if (B[0] <> $F8) and (B[0] <> $FE) then QueueShort(B[0], 0, 0);
    end
    else
      QueueShort(B[0], B[1], B[2]);
    Exit;
  end;

  for I := 0 to 3 do
  begin
    if (FSysExStream = nil) and (B[I] = 0) then Break;
    ProcessByte(B[I]);
    if (FSysExStream = nil) and (I > 0) and (B[I] = $F7) then Break;
  end;
end;

procedure TMidiInputReader.ProcessRtMessage(const AData: array of Byte);
var
  I: Integer;
  S: TMemoryStream;
  B1, B2: Byte;
begin
  if Length(AData) = 0 then Exit;
  if AData[0] = $F0 then
  begin
    if Length(AData) > MAX_SYSEX_MESSAGE_BYTES then
    begin
      QueueError('RtMidi SysEx message exceeded the configured maximum size');
      Exit;
    end;
    if AData[High(AData)] <> $F7 then
    begin
      QueueError('RtMidi delivered an incomplete SysEx message');
      Exit;
    end;
    for I := 1 to High(AData) - 1 do
      if (AData[I] > $7F) or (AData[I] = $F0) then
      begin
        QueueError('RtMidi delivered malformed SysEx data');
        Exit;
      end;
    S := TMemoryStream.Create;
    for I := 0 to High(AData) do S.WriteByte(AData[I]);
    QueueSysEx(S);
    Exit;
  end;
  if (AData[0] >= $80) and (AData[0] <> $F8) and (AData[0] <> $FE) then
  begin
    B1 := 0;
    B2 := 0;
    if Length(AData) > 1 then B1 := AData[1];
    if Length(AData) > 2 then B2 := AData[2];
    QueueShort(AData[0], B1, B2);
  end;
end;

procedure TMidiInputReader.RunPortMidi;
var
  Events: array[0..63] of TPmEvent;
  N, I: Integer;
  PollResult: TPmError;
begin
  FPortStream := nil;
  PollResult := Pm_OpenInput(@FPortStream, FPortMidiDeviceID, nil, 1024, nil, nil);
  if PollResult <> pmNoError then
  begin
    SetOpenResult(False, PortMidiErrorText(PollResult));
    Exit;
  end;
  SetOpenResult(True, '');
  while not Terminated do
  begin
    CheckSysExTimeout;
    PollResult := Pm_Poll(FPortStream);
    if PollResult < 0 then
    begin
      FErrorText := PortMidiErrorText(PollResult);
      QueueError(FErrorText);
      Break;
    end;
    if PollResult = pmGotData then
    begin
      N := Pm_Read(FPortStream, @Events[0], Length(Events));
      if N < 0 then
      begin
        FErrorText := PortMidiErrorText(N);
        QueueError(FErrorText);
        Break;
      end;
      for I := 0 to N - 1 do ProcessPortMidiEvent(Events[I].message_);
    end
    else
      Sleep(1);
  end;
  if FPortStream <> nil then
  begin
    Pm_Close(FPortStream);
    FPortStream := nil;
  end;
end;

procedure TMidiInputReader.RunRtMidi;
var
  PortCount: Cardinal;
  PortName: string;
begin
  if not MidiBackendAvailable(FBackend) then
  begin
    SetOpenResult(False, 'Selected RtMidi API is unavailable or experimental');
    Exit;
  end;
  FRtDevice := nil;
  FRtOpened := False;
  FRtCallbackSet := False;
  FRtDevice := RtMidiCreateInputForApi(RtMidiApiForBackend(FBackend));
  try
    if (FRtDevice = nil) or (FRtDevice^.Ptr = nil) or (not RtMidiDeviceOK(FRtDevice)) then
    begin
      SetOpenResult(False, RtMidiErrorText(FRtDevice));
      Exit;
    end;

    PortCount := rtmidi_in_get_port_count(FRtDevice);
    if not RtMidiDeviceOK(FRtDevice) then
    begin
      SetOpenResult(False, RtMidiErrorText(FRtDevice));
      Exit;
    end;
    if (FDeviceIndex < 0) or (Cardinal(FDeviceIndex) >= PortCount) then
    begin
      SetOpenResult(False, 'RtMidi input device index is no longer available');
      Exit;
    end;

    PortName := 'PSS-Revive Input';
    rtmidi_open_port(FRtDevice, FDeviceIndex, PChar(PortName));
    if not RtMidiDeviceOK(FRtDevice) then
    begin
      SetOpenResult(False, RtMidiErrorText(FRtDevice));
      Exit;
    end;
    FRtOpened := True;
    rtmidi_in_ignore_types(FRtDevice, False, False, False);
    if not RtMidiDeviceOK(FRtDevice) then
    begin
      SetOpenResult(False, RtMidiErrorText(FRtDevice));
      Exit;
    end;
    rtmidi_in_set_callback(FRtDevice, @RtMidiInputCallback, Self);
    FRtCallbackSet := True;
    if not RtMidiDeviceOK(FRtDevice) then
    begin
      SetOpenResult(False, RtMidiErrorText(FRtDevice));
      Exit;
    end;
    SetOpenResult(True, '');

    // RtMidi owns the native input thread and calls RtMidiInputCallback for
    // each complete message. This worker remains the lifetime owner of the
    // C wrapper and performs close/cancel/free on the same thread.
    while not Terminated do Sleep(10);
  finally
    if FRtDevice <> nil then
    begin
      if FRtCallbackSet then
      begin
        rtmidi_in_cancel_callback(FRtDevice);
        FRtCallbackSet := False;
      end;
      if FRtOpened then
      begin
        rtmidi_close_port(FRtDevice);
        FRtOpened := False;
      end;
      rtmidi_in_free(FRtDevice);
      FRtDevice := nil;
    end;
  end;
end;

procedure TMidiInputReader.Execute;
begin
  try
    if FBackend = mibPortMidi then RunPortMidi else RunRtMidi;
  except
    on E: Exception do
    begin
      FErrorText := E.Message;
      if not FReadySignaled then SetOpenResult(False, E.Message)
      else QueueError(E.Message);
    end;
  end;
  FreeAndNil(FSysExStream);
  if not FReadySignaled then SetOpenResult(False, 'MIDI input worker stopped before opening');
end;

end.
