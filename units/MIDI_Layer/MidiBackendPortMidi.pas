unit MidiBackendPortMidi;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, MidiBackendPortMidiAPI;

type
  PmError = TPmError;
  PmDeviceID = TPmDeviceID;
  PortMidiStream = TPortMidiStream;
  PPMDeviceInfo = MidiBackendPortMidiAPI.PPMDeviceInfo;

  TMidiDevices = class
  private
    FDevices: TStringList;
  public
    constructor Create; virtual;
    destructor Destroy; override;
    procedure Refresh; virtual; abstract;
    procedure Close(const ADeviceIndex: integer); virtual; abstract;
    procedure CloseAll; virtual;
    function IsOpen(ADeviceIndex: integer): boolean;
    property Devices: TStringList read FDevices;
  end;

  TMidiInput = class(TMidiDevices)
  private
    FInDevice: array of PmDeviceID;
    FInStream: array of PortMidiStream;
  public
    constructor Create; override;
    procedure Refresh; override;
    function DeviceID(ADeviceIndex: integer): PmDeviceID;
    function Open(const ADeviceIndex: integer): PmError;
    procedure Close(const ADeviceIndex: integer); override;
  end;

  TMidiOutput = class(TMidiDevices)
  private
    FOutDevice: array of PmDeviceID;
    FOutStream: array of PortMidiStream;
  public
    constructor Create; override;
    procedure Refresh; override;
    function Open(const ADeviceIndex: integer): PmError;
    procedure Close(const ADeviceIndex: integer); override;
    function SendSysEx(const ADeviceIndex: integer;
      const AStream: TMemoryStream): PmError;
    procedure Send(ADeviceIndex: integer; MidiMessage: byte;
      Data1: byte; Data2: byte);
    function SendShort(ADeviceIndex: integer; MidiMessage: byte;
      Data1: byte; Data2: byte): PmError;
  end;

function MidiInput: TMidiInput;
function MidiOutput: TMidiOutput;
function MidiErrorText(const AError: PmError): string;
function ValidateSysExStream(const AStream: TMemoryStream): PmError;
function IsValidMidiShortMessage(AStatus, AData1, AData2: Byte): Boolean;

implementation

var
  gMidiInput: TMidiInput = nil;
  gMidiOutput: TMidiOutput = nil;

function MidiInput: TMidiInput;
begin
  if not Assigned(gMidiInput) then gMidiInput := TMidiInput.Create;
  Result := gMidiInput;
end;

function MidiOutput: TMidiOutput;
begin
  if not Assigned(gMidiOutput) then gMidiOutput := TMidiOutput.Create;
  Result := gMidiOutput;
end;

function MidiErrorText(const AError: PmError): string;
begin
  Result := PortMidiErrorText(AError);
end;

function IsValidMidiShortMessage(AStatus, AData1, AData2: Byte): Boolean;
begin
  case AStatus of
    $80..$BF, $E0..$EF:
      Result := (AData1 < $80) and (AData2 < $80);
    $C0..$DF:
      Result := AData1 < $80;
    $F1, $F3:
      Result := AData1 < $80;
    $F2:
      Result := (AData1 < $80) and (AData2 < $80);
    $F6, $F8, $FA, $FB, $FC, $FE, $FF:
      Result := True;
  else
    // F0/F7 belong to SysEx framing; F4/F5 and F9/FD are undefined.
    Result := False;
  end;
end;

function ValidateSysExStream(const AStream: TMemoryStream): PmError;
var
  Data: PByte;
  DataSize, Offset: PtrInt;
begin
  if AStream = nil then Exit(pmBadPtr);
  DataSize := AStream.Size;
  if DataSize <= 0 then Exit(pmBadData);
  Data := PByte(AStream.Memory);
  Offset := 0;
  while Offset < DataSize do
  begin
    if Data[Offset] <> $F0 then Exit(pmBadData);
    Inc(Offset);
    while (Offset < DataSize) and (Data[Offset] <> $F7) do
    begin
      if (Data[Offset] > $7F) or (Data[Offset] = $F0) then
        Exit(pmBadData);
      Inc(Offset);
    end;
    if Offset >= DataSize then Exit(pmBadData);
    Inc(Offset);
  end;
  Result := pmNoError;
end;

constructor TMidiDevices.Create;
begin
  inherited Create;
  FDevices := TStringList.Create;
end;

destructor TMidiDevices.Destroy;
begin
  CloseAll;
  FreeAndNil(FDevices);
  inherited Destroy;
end;

procedure TMidiDevices.CloseAll;
var
  I: Integer;
begin
  for I := 0 to FDevices.Count - 1 do Close(I);
end;

function TMidiDevices.IsOpen(ADeviceIndex: integer): boolean;
begin
  Result := (ADeviceIndex >= 0) and (ADeviceIndex < FDevices.Count) and
    (FDevices.Objects[ADeviceIndex] <> nil);
end;

constructor TMidiInput.Create;
begin
  inherited Create;
  Refresh;
end;

procedure TMidiInput.Refresh;
var
  Info: PPMDeviceInfo;
  I, N: Integer;
begin
  CloseAll;
  FDevices.Clear;
  SetLength(FInDevice, 0);
  SetLength(FInStream, 0);
  if not PortMidiAvailable then Exit;
  N := Pm_CountDevices();
  if N < 0 then Exit;
  for I := 0 to N - 1 do
  begin
    Info := Pm_GetDeviceInfo(I);
    if (Info <> nil) and (Info^.input <> 0) then
    begin
      FDevices.Add(IntToStr(I) + #9 + StrPas(Info^.name) + #9 + StrPas(Info^.interf));
      SetLength(FInDevice, Length(FInDevice) + 1);
      SetLength(FInStream, Length(FInStream) + 1);
      FInDevice[High(FInDevice)] := I;
      FInStream[High(FInStream)] := nil;
    end;
  end;
end;

function TMidiInput.DeviceID(ADeviceIndex: integer): PmDeviceID;
begin
  if (ADeviceIndex < 0) or (ADeviceIndex >= Length(FInDevice)) then
    Exit(pmNoDevice);
  Result := FInDevice[ADeviceIndex];
end;

function TMidiInput.Open(const ADeviceIndex: integer): PmError;
begin
  if not PortMidiAvailable then Exit(pmHostError);
  if (ADeviceIndex < 0) or (ADeviceIndex >= Length(FInDevice)) then
    Exit(pmInvalidDeviceId);
  if FInStream[ADeviceIndex] <> nil then Exit(pmNoError);
  Result := Pm_OpenInput(@FInStream[ADeviceIndex], FInDevice[ADeviceIndex],
    nil, 1024, nil, nil);
  if Result = pmNoError then
    FDevices.Objects[ADeviceIndex] := TObject(FInStream[ADeviceIndex])
  else
    FInStream[ADeviceIndex] := nil;
end;

procedure TMidiInput.Close(const ADeviceIndex: integer);
begin
  if (ADeviceIndex < 0) or (ADeviceIndex >= Length(FInStream)) then Exit;
  if FInStream[ADeviceIndex] <> nil then
  begin
    Pm_Close(FInStream[ADeviceIndex]);
    FInStream[ADeviceIndex] := nil;
  end;
  FDevices.Objects[ADeviceIndex] := nil;
end;

constructor TMidiOutput.Create;
begin
  inherited Create;
  Refresh;
end;

procedure TMidiOutput.Refresh;
var
  Info: PPMDeviceInfo;
  I, N: Integer;
begin
  CloseAll;
  FDevices.Clear;
  SetLength(FOutDevice, 0);
  SetLength(FOutStream, 0);
  if not PortMidiAvailable then Exit;
  N := Pm_CountDevices();
  if N < 0 then Exit;
  for I := 0 to N - 1 do
  begin
    Info := Pm_GetDeviceInfo(I);
    if (Info <> nil) and (Info^.output <> 0) then
    begin
      FDevices.Add(IntToStr(I) + #9 + StrPas(Info^.name) + #9 + StrPas(Info^.interf));
      SetLength(FOutDevice, Length(FOutDevice) + 1);
      SetLength(FOutStream, Length(FOutStream) + 1);
      FOutDevice[High(FOutDevice)] := I;
      FOutStream[High(FOutStream)] := nil;
    end;
  end;
end;

function TMidiOutput.Open(const ADeviceIndex: integer): PmError;
begin
  if not PortMidiAvailable then Exit(pmHostError);
  if (ADeviceIndex < 0) or (ADeviceIndex >= Length(FOutDevice)) then
    Exit(pmInvalidDeviceId);
  if FOutStream[ADeviceIndex] <> nil then Exit(pmNoError);
  Result := Pm_OpenOutput(@FOutStream[ADeviceIndex], FOutDevice[ADeviceIndex],
    nil, 256, nil, nil, 0);
  if Result = pmNoError then
    FDevices.Objects[ADeviceIndex] := TObject(FOutStream[ADeviceIndex])
  else
    FOutStream[ADeviceIndex] := nil;
end;

procedure TMidiOutput.Close(const ADeviceIndex: integer);
begin
  if (ADeviceIndex < 0) or (ADeviceIndex >= Length(FOutStream)) then Exit;
  if FOutStream[ADeviceIndex] <> nil then
  begin
    Pm_Close(FOutStream[ADeviceIndex]);
    FOutStream[ADeviceIndex] := nil;
  end;
  FDevices.Objects[ADeviceIndex] := nil;
end;

function TMidiOutput.SendSysEx(const ADeviceIndex: integer;
  const AStream: TMemoryStream): PmError;
var
  Data: PByte;
  DataSize, Offset, MessageStart: PtrInt;
begin
  if (ADeviceIndex < 0) or (ADeviceIndex >= Length(FOutStream)) or
    (FOutStream[ADeviceIndex] = nil) then Exit(pmInvalidDeviceId);
  Result := ValidateSysExStream(AStream);
  if Result <> pmNoError then Exit;
  DataSize := AStream.Size;
  Data := PByte(AStream.Memory);
  Offset := 0;
  Result := pmNoError;
  while Offset < DataSize do
  begin
    MessageStart := Offset;
    while (Offset < DataSize) and (Data[Offset] <> $F7) do Inc(Offset);
    Inc(Offset);
    Result := Pm_WriteSysEx(FOutStream[ADeviceIndex], 0,
      PChar(@Data[MessageStart]));
    if Result <> pmNoError then Exit;
  end;
end;

function TMidiOutput.SendShort(ADeviceIndex: integer; MidiMessage: byte;
  Data1: byte; Data2: byte): PmError;
begin
  if not IsValidMidiShortMessage(MidiMessage, Data1, Data2) then
    Exit(pmBadData);
  if (ADeviceIndex < 0) or (ADeviceIndex >= Length(FOutStream)) or
    (FOutStream[ADeviceIndex] = nil) then Exit(pmInvalidDeviceId);
  Result := Pm_WriteShort(FOutStream[ADeviceIndex], 0,
    PortMidiMessage(MidiMessage, Data1, Data2));
end;

procedure TMidiOutput.Send(ADeviceIndex: integer; MidiMessage: byte;
  Data1: byte; Data2: byte);
begin
  SendShort(ADeviceIndex, MidiMessage, Data1, Data2);
end;

finalization
  FreeAndNil(gMidiInput);
  FreeAndNil(gMidiOutput);

end.
