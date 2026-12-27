unit MidiBackendRtMidi;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, MidiBackendRtMidiAPI, MidiBackendPortMidi, MidiBackendPortMidiAPI;

type
  TRtMidiOutput = class
  private
    FDevice: TRtMidiHandle;
    FDevices: TStringList;
    FOpenIndex: Integer;
    FLastError: string;
    FApi: LongInt;
  public
    constructor Create(AApi: LongInt = 0);
    destructor Destroy; override;
    procedure Refresh;
    function Open(ADeviceIndex: Integer): Boolean;
    procedure Close;
    function SendShort(AStatus, AData1, AData2: Byte): Boolean;
    function SendSysEx(AStream: TMemoryStream): Boolean;
    function ErrorText: string;
    property Devices: TStringList read FDevices;
  end;

implementation

constructor TRtMidiOutput.Create(AApi: LongInt);
begin
  inherited Create;
  FDevices := TStringList.Create;
  FOpenIndex := -1;
  FLastError := '';
  FApi := AApi;
  Refresh;
end;

destructor TRtMidiOutput.Destroy;
begin
  Close;
  FreeAndNil(FDevices);
  inherited Destroy;
end;

procedure TRtMidiOutput.Refresh;
var
  D: TRtMidiHandle;
  N, I: Cardinal;
  L: LongInt;
  Buffer: array of Char;
  Name: string;
begin
  Close;
  FDevices.Clear;
  FLastError := '';
  if FApi = 3 then
  begin
    FLastError := 'JACK API is experimental and currently disabled';
    Exit;
  end;
  if (FApi = 0) and (not RtMidiAvailable) then Exit;
  if (FApi <> 0) and (not RtMidiApiAvailable(FApi)) then Exit;
  D := RtMidiCreateOutputForApi(FApi);
  try
    if (D = nil) or (D^.Ptr = nil) or (not RtMidiDeviceOK(D)) then Exit;
    N := rtmidi_out_get_port_count(D);
    if not RtMidiDeviceOK(D) then Exit;
    if N > 0 then
    for I := 0 to N - 1 do
    begin
      L := 0;
      rtmidi_out_get_port_name(D, I, nil, @L);
      if (not RtMidiDeviceOK(D)) or (L <= 0) then Continue;
      SetLength(Buffer, L + 1);
      rtmidi_out_get_port_name(D, I, @Buffer[0], @L);
      if not RtMidiDeviceOK(D) then Continue;
      Name := StrPas(@Buffer[0]);
      FDevices.Add(Name);
    end;
  finally
    if D <> nil then rtmidi_out_free(D);
  end;
end;

function TRtMidiOutput.Open(ADeviceIndex: Integer): Boolean;
var
  N: Cardinal;
  PortName: string;
begin
  Close;
  FLastError := '';
  Result := False;
  if FApi = 3 then
  begin
    FLastError := 'JACK API is experimental and currently disabled';
    Exit;
  end;
  if ((FApi = 0) and (not RtMidiAvailable)) or
    ((FApi <> 0) and (not RtMidiApiAvailable(FApi))) then
  begin
    FLastError := 'Selected RtMidi API is unavailable in this runtime';
    Exit;
  end;
  if (ADeviceIndex < 0) or (ADeviceIndex >= FDevices.Count) then
  begin
    FLastError := 'RtMidi output device index is invalid';
    Exit;
  end;
  FDevice := RtMidiCreateOutputForApi(FApi);
  if (FDevice = nil) or (FDevice^.Ptr = nil) or (not RtMidiDeviceOK(FDevice)) then
  begin
    FLastError := RtMidiErrorText(FDevice);
    Result := False;
    Exit;
  end;
  N := rtmidi_out_get_port_count(FDevice);
  if not RtMidiDeviceOK(FDevice) then
  begin
    FLastError := RtMidiErrorText(FDevice);
    Close;
    Exit;
  end;
  if Cardinal(ADeviceIndex) >= N then
  begin
    FLastError := 'RtMidi output device index is no longer available';
    Close;
    Exit;
  end;
  PortName := 'PSS-Revive Output';
  rtmidi_open_port(FDevice, ADeviceIndex, PChar(PortName));
  Result := RtMidiDeviceOK(FDevice);
  if Result then
    FOpenIndex := ADeviceIndex
  else
  begin
    FLastError := RtMidiErrorText(FDevice);
    Close;
  end;
end;

procedure TRtMidiOutput.Close;
begin
  if FDevice <> nil then
  begin
    if FDevice^.Ptr <> nil then
    begin
      if FOpenIndex >= 0 then rtmidi_close_port(FDevice);
      rtmidi_out_free(FDevice);
    end
    else
      rtmidi_out_free(FDevice);
    FDevice := nil;
  end;
  FOpenIndex := -1;
end;

function TRtMidiOutput.SendShort(AStatus, AData1, AData2: Byte): Boolean;
var
  Data: array[0..2] of Byte;
  N: LongInt;
begin
  Result := False;
  if not IsValidMidiShortMessage(AStatus, AData1, AData2) then
  begin
    FLastError := 'Invalid MIDI short message';
    Exit;
  end;
  if (FDevice = nil) or (FOpenIndex < 0) then
  begin
    FLastError := 'RtMidi output port is not open';
    Exit;
  end;
  Data[0] := AStatus;
  Data[1] := AData1;
  Data[2] := AData2;
  if (AStatus >= $F8) or (AStatus = $F6) or (AStatus = $F7) then
    N := 1
  else if ((AStatus and $F0) = $C0) or ((AStatus and $F0) = $D0) or
    (AStatus = $F1) or (AStatus = $F3) then
    N := 2
  else
    N := 3;
  Result := rtmidi_out_send_message(FDevice, @Data[0], N) = 0;
  if not RtMidiDeviceOK(FDevice) then
  begin
    FLastError := RtMidiErrorText(FDevice);
    Result := False;
  end
  else if not Result then
    FLastError := 'RtMidi short-message send failed';
end;

function TRtMidiOutput.SendSysEx(AStream: TMemoryStream): Boolean;
var
  Data: PByte;
  Size, Offset, Start: PtrInt;
begin
  Result := False;
  if (FDevice = nil) or (FOpenIndex < 0) then
  begin
    FLastError := 'RtMidi output port is not open';
    Exit;
  end;
  if ValidateSysExStream(AStream) <> pmNoError then
  begin
    FLastError := 'Invalid or malformed SysEx stream';
    Exit;
  end;
  Data := PByte(AStream.Memory);
  Size := AStream.Size;
  Offset := 0;
  while Offset < Size do
  begin
    Start := Offset;
    while (Offset < Size) and (Data[Offset] <> $F7) do Inc(Offset);
    Inc(Offset);
    if rtmidi_out_send_message(FDevice, @Data[Start], Offset - Start) <> 0 then
    begin
      FLastError := RtMidiErrorText(FDevice);
      if FLastError = 'Unknown RtMidi error' then
        FLastError := 'RtMidi SysEx send failed';
      Exit;
    end;
    if not RtMidiDeviceOK(FDevice) then
    begin
      FLastError := RtMidiErrorText(FDevice);
      Exit;
    end;
  end;
  Result := True;
end;

function TRtMidiOutput.ErrorText: string;
begin
  if (FDevice <> nil) and (not RtMidiDeviceOK(FDevice)) then
    Result := RtMidiErrorText(FDevice)
  else
    Result := FLastError;
  if Result = '' then Result := 'Unknown RtMidi error';
end;

end.
