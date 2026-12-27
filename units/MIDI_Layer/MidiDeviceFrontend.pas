unit MidiDeviceFrontend;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, MidiInputFrontend, MidiBackendPortMidiAPI, MidiBackendRtMidiAPI;

type
  { Enumerates devices through the selected native backend. For PortMidi,
    each list item's Objects[] stores its native PortMidi device ID + 1. }
  TMidiDeviceEnumerator = class
  private
    FBackend: TMidiInputBackend;
    FInputs: TStringList;
    FOutputs: TStringList;
    FLastError: string;
    procedure EnumeratePortMidi;
    procedure EnumerateRtMidi;
  public
    constructor Create(ABackend: TMidiInputBackend);
    destructor Destroy; override;
    procedure Refresh;
    function PortMidiInputDeviceID(AIndex: Integer): TPmDeviceID;
    function PortMidiOutputDeviceID(AIndex: Integer): TPmDeviceID;
    property Backend: TMidiInputBackend read FBackend;
    property Inputs: TStringList read FInputs;
    property Outputs: TStringList read FOutputs;
    property LastError: string read FLastError;
  end;

implementation

constructor TMidiDeviceEnumerator.Create(ABackend: TMidiInputBackend);
begin
  inherited Create;
  FBackend := ABackend;
  FInputs := TStringList.Create;
  FOutputs := TStringList.Create;
  Refresh;
end;

destructor TMidiDeviceEnumerator.Destroy;
begin
  FreeAndNil(FInputs);
  FreeAndNil(FOutputs);
  inherited Destroy;
end;

procedure TMidiDeviceEnumerator.EnumeratePortMidi;
var
  Count, I: Integer;
  Info: PPMDeviceInfo;
  Name: string;
begin
  if not PortMidiAvailable then
  begin
    FLastError := 'PortMidi runtime is unavailable';
    Exit;
  end;
  Count := Pm_CountDevices();
  if Count < 0 then
  begin
    FLastError := PortMidiErrorText(Count);
    Exit;
  end;
  for I := 0 to Count - 1 do
  begin
    Info := Pm_GetDeviceInfo(I);
    if Info = nil then Continue;
    Name := IntToStr(I) + #9;
    if Info^.name <> nil then Name := Name + StrPas(Info^.name);
    Name := Name + #9;
    if Info^.interf <> nil then Name := Name + StrPas(Info^.interf);
    if Info^.input <> 0 then
      FInputs.AddObject(Name, TObject(PtrInt(I + 1)));
    if Info^.output <> 0 then
      FOutputs.AddObject(Name, TObject(PtrInt(I + 1)));
  end;
end;

procedure TMidiDeviceEnumerator.EnumerateRtMidi;
var
  InHandle, OutHandle: TRtMidiHandle;
  Count, I: Cardinal;
begin
  InHandle := nil;
  OutHandle := nil;
  if not MidiBackendAvailable(FBackend) then
  begin
    FLastError := 'Selected RtMidi API is unavailable in this runtime';
    Exit;
  end;
  try
    InHandle := RtMidiCreateInputForApi(RtMidiApiForBackend(FBackend));
    if (InHandle = nil) or (InHandle^.Ptr = nil) or
      (not RtMidiDeviceOK(InHandle)) then
    begin
      FLastError := RtMidiErrorText(InHandle);
      Exit;
    end;
    Count := rtmidi_in_get_port_count(InHandle);
    if not RtMidiDeviceOK(InHandle) then
    begin
      FLastError := RtMidiErrorText(InHandle);
      Exit;
    end;
    for I := 0 to Count - 1 do
      FInputs.Add(RtMidiPortName(InHandle, I));
  finally
    if InHandle <> nil then rtmidi_in_free(InHandle);
  end;

  try
    OutHandle := RtMidiCreateOutputForApi(RtMidiApiForBackend(FBackend));
    if (OutHandle = nil) or (OutHandle^.Ptr = nil) or
      (not RtMidiDeviceOK(OutHandle)) then
    begin
      FLastError := RtMidiErrorText(OutHandle);
      Exit;
    end;
    Count := rtmidi_out_get_port_count(OutHandle);
    if not RtMidiDeviceOK(OutHandle) then
    begin
      FLastError := RtMidiErrorText(OutHandle);
      Exit;
    end;
    for I := 0 to Count - 1 do
      FOutputs.Add(RtMidiPortName(OutHandle, I));
  finally
    if OutHandle <> nil then rtmidi_out_free(OutHandle);
  end;
end;

procedure TMidiDeviceEnumerator.Refresh;
begin
  FInputs.Clear;
  FOutputs.Clear;
  FLastError := '';
  if FBackend = mibPortMidi then
    EnumeratePortMidi
  else
    EnumerateRtMidi;
end;

function TMidiDeviceEnumerator.PortMidiInputDeviceID(AIndex: Integer): TPmDeviceID;
begin
  Result := pmNoDevice;
  if (FBackend = mibPortMidi) and (AIndex >= 0) and
    (AIndex < FInputs.Count) then
    Result := TPmDeviceID(PtrInt(FInputs.Objects[AIndex])) - 1;
end;

function TMidiDeviceEnumerator.PortMidiOutputDeviceID(AIndex: Integer): TPmDeviceID;
begin
  Result := pmNoDevice;
  if (FBackend = mibPortMidi) and (AIndex >= 0) and
    (AIndex < FOutputs.Count) then
    Result := TPmDeviceID(PtrInt(FOutputs.Objects[AIndex])) - 1;
end;

end.
