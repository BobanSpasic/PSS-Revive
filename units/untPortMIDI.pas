{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Unit description:
 Cross-platform PortMidi transport used by PSS-Revive on Windows and Unix.
 Output handles are owned per device; no shared stream is used.
}

unit untPortMIDI;

{$mode objfpc}{$H+}

interface

uses
  Classes, PortMidi, SysUtils;

type
  EMidiDevices = Exception;

  TMidiDevices = class
  private
    FDevices: TStringList;
  public
    constructor Create; virtual;
    destructor Destroy; override;
    function Open(const aDeviceIndex: integer): PmError; virtual; abstract;
    procedure Close(const aDeviceIndex: integer); virtual; abstract;
    procedure CloseAll;
    function IsOpen(ADeviceIndex: integer): boolean;
    property Devices: TStringList read FDevices;
  end;

  TMidiInput = class(TMidiDevices)
  private
    FInDevice: array of PmDeviceID;
    FInStream: array of PortMidiStream;
  public
    constructor Create; override;
    function Open(const aDeviceIndex: integer): PmError; override;
    procedure Close(const aDeviceIndex: integer); override;
  end;

  TMidiOutput = class(TMidiDevices)
  private
    FOutDevice: array of PmDeviceID;
    FOutStream: array of PortMidiStream;
  public
    constructor Create; override;
    function Open(const aDeviceIndex: integer): PmError; override;
    procedure Close(const aDeviceIndex: integer); override;
    function SendSysEx(const aDeviceIndex: integer;
      const aStream: TMemoryStream): PmError;
    procedure Send(aDeviceIndex: integer; MidiMessage: byte;
      Data1: byte; Data2: byte);
    function SendShort(aDeviceIndex: integer; MidiMessage: byte;
      Data1: byte; Data2: byte): PmError;
  end;

function MidiInput: TMidiInput;
function MidiOutput: TMidiOutput;
function MidiErrorText(const AError: PmError): string;
function ValidateSysExStream(const AStream: TMemoryStream): PmError;

implementation

var
  gMidiInput: TMidiInput = nil;
  gMidiOutput: TMidiOutput = nil;

function MidiInput: TMidiInput;
begin
  if not Assigned(gMidiInput) then
    gMidiInput := TMidiInput.Create;
  Result := gMidiInput;
end;

function MidiOutput: TMidiOutput;
begin
  if not Assigned(gMidiOutput) then
    gMidiOutput := TMidiOutput.Create;
  Result := gMidiOutput;
end;

function MidiErrorText(const AError: PmError): string;
var
  P: PChar;
begin
  P := Pm_GetErrorText(AError);
  if P <> nil then
    Result := StrPas(P)
  else
    Result := 'Unknown PortMidi error (' + IntToStr(AError) + ')';
end;

function ValidateSysExStream(const AStream: TMemoryStream): PmError;
var
  Data: PByte;
  DataSize, Offset: PtrInt;
begin
  if AStream = nil then
    Exit(pmBadPtr);
  DataSize := AStream.Size;
  if DataSize <= 0 then
    Exit(pmBadData);
  Data := PByte(AStream.Memory);

  // A bank dump is a concatenation of complete F0...F7 messages.
  Offset := 0;
  while Offset < DataSize do
  begin
    if Data[Offset] <> $F0 then
      Exit(pmBadData);
    Inc(Offset);
    while (Offset < DataSize) and (Data[Offset] <> $F7) do
    begin
      if (Data[Offset] > $7F) or (Data[Offset] = $F0) then
        Exit(pmBadData);
      Inc(Offset);
    end;
    if Offset >= DataSize then
      Exit(pmBadData);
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
  I: integer;
begin
  for I := 0 to FDevices.Count - 1 do
    Close(I);
end;

function TMidiDevices.IsOpen(ADeviceIndex: integer): boolean;
begin
  Result := (ADeviceIndex >= 0) and (ADeviceIndex < FDevices.Count) and
    (FDevices.Objects[ADeviceIndex] <> nil);
end;

constructor TMidiInput.Create;
var
  Info: PPMDeviceInfo;
  I, N: integer;
begin
  inherited Create;
  N := Pm_CountDevices;
  if N < 0 then Exit;
  for I := 0 to N - 1 do
  begin
    Info := Pm_GetDeviceInfo(I);
    if (Info <> nil) and (Info^.input <> 0) then
    begin
      FDevices.Add(IntToStr(I) + #9 + StrPas(Info^.name) + #9 +
        StrPas(Info^.interf));
      SetLength(FInDevice, Length(FInDevice) + 1);
      SetLength(FInStream, Length(FInStream) + 1);
      FInDevice[High(FInDevice)] := I;
      FInStream[High(FInStream)] := nil;
    end;
  end;
end;

function TMidiInput.Open(const aDeviceIndex: integer): PmError;
begin
  if (aDeviceIndex < 0) or (aDeviceIndex >= Length(FInDevice)) then
    Exit(pmInvalidDeviceId);
  if FInStream[aDeviceIndex] <> nil then
    Exit(pmNoError);

  Result := Pm_OpenInput(@FInStream[aDeviceIndex], FInDevice[aDeviceIndex],
    nil, 256, nil, nil);
  if (Result = pmNoError) or (Result = pmGotData) then
    FDevices.Objects[aDeviceIndex] := TObject(FInStream[aDeviceIndex])
  else
    FInStream[aDeviceIndex] := nil;
end;

procedure TMidiInput.Close(const aDeviceIndex: integer);
begin
  if (aDeviceIndex < 0) or (aDeviceIndex >= Length(FInStream)) then Exit;
  if FInStream[aDeviceIndex] <> nil then
  begin
    Pm_Close(FInStream[aDeviceIndex]);
    FInStream[aDeviceIndex] := nil;
  end;
  FDevices.Objects[aDeviceIndex] := nil;
end;

constructor TMidiOutput.Create;
var
  Info: PPMDeviceInfo;
  I, N: integer;
begin
  inherited Create;
  N := Pm_CountDevices;
  if N < 0 then Exit;
  for I := 0 to N - 1 do
  begin
    Info := Pm_GetDeviceInfo(I);
    if (Info <> nil) and (Info^.output <> 0) then
    begin
      FDevices.Add(IntToStr(I) + #9 + StrPas(Info^.name) + #9 +
        StrPas(Info^.interf));
      SetLength(FOutDevice, Length(FOutDevice) + 1);
      SetLength(FOutStream, Length(FOutStream) + 1);
      FOutDevice[High(FOutDevice)] := I;
      FOutStream[High(FOutStream)] := nil;
    end;
  end;
end;

function TMidiOutput.Open(const aDeviceIndex: integer): PmError;
begin
  if (aDeviceIndex < 0) or (aDeviceIndex >= Length(FOutDevice)) then
    Exit(pmInvalidDeviceId);
  if FOutStream[aDeviceIndex] <> nil then
    Exit(pmNoError);

  Result := Pm_OpenOutput(@FOutStream[aDeviceIndex], FOutDevice[aDeviceIndex],
    nil, 256, nil, nil, 0);
  if (Result = pmNoError) or (Result = pmGotData) then
    FDevices.Objects[aDeviceIndex] := TObject(FOutStream[aDeviceIndex])
  else
    FOutStream[aDeviceIndex] := nil;
end;

procedure TMidiOutput.Close(const aDeviceIndex: integer);
begin
  if (aDeviceIndex < 0) or (aDeviceIndex >= Length(FOutStream)) then Exit;
  if FOutStream[aDeviceIndex] <> nil then
  begin
    Pm_Close(FOutStream[aDeviceIndex]);
    FOutStream[aDeviceIndex] := nil;
  end;
  FDevices.Objects[aDeviceIndex] := nil;
end;

function TMidiOutput.SendSysEx(const aDeviceIndex: integer;
  const aStream: TMemoryStream): PmError;
var
  Data: PByte;
  DataSize, Offset, MessageStart: PtrInt;
begin
  if (aDeviceIndex < 0) or (aDeviceIndex >= Length(FOutStream)) then
    Exit(pmInvalidDeviceId);
  if FOutStream[aDeviceIndex] = nil then
    Exit(pmInvalidDeviceId);

  Result := ValidateSysExStream(aStream);
  if Result <> pmNoError then
    Exit;

  DataSize := aStream.Size;
  Data := PByte(aStream.Memory);

  // PortMidi's Pm_WriteSysEx sends one message per call. Split concatenated
  // bank dumps at F7 while preserving the exact original bytes.
  Offset := 0;
  Result := pmNoError;
  while Offset < DataSize do
  begin
    MessageStart := Offset;
    while (Offset < DataSize) and (Data[Offset] <> $F7) do
      Inc(Offset);
    Inc(Offset);
    Result := Pm_WriteSysEx(FOutStream[aDeviceIndex], 0,
      PChar(@Data[MessageStart]));
    if Result <> pmNoError then
      Exit;
  end;
end;

function TMidiOutput.SendShort(aDeviceIndex: integer; MidiMessage: byte;
  Data1: byte; Data2: byte): PmError;
begin
  if (aDeviceIndex < 0) or (aDeviceIndex >= Length(FOutStream)) then
    Exit(pmInvalidDeviceId);
  if FOutStream[aDeviceIndex] = nil then
    Exit(pmInvalidDeviceId);
  Result := Pm_WriteShort(FOutStream[aDeviceIndex], 0,
    Pm_Message(MidiMessage, Data1, Data2));
end;

procedure TMidiOutput.Send(aDeviceIndex: integer; MidiMessage: byte;
  Data1: byte; Data2: byte);
begin
  SendShort(aDeviceIndex, MidiMessage, Data1, Data2);
end;

initialization
  Pm_Initialize;

finalization
  FreeAndNil(gMidiInput);
  FreeAndNil(gMidiOutput);
  Pm_Terminate;

end.
