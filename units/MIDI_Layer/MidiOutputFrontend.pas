unit MidiOutputFrontend;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, MidiInputFrontend, MidiBackendPortMidi, MidiBackendPortMidiAPI, MidiBackendRtMidi;

type
  TMidiOutputFrontendBackend = TMidiInputBackend;

  { Backend-neutral output facade. Device indices refer to the list returned
    by Devices and remain valid until Refresh is called. }
  TMidiOutputTransport = class
  private
    FBackend: TMidiOutputFrontendBackend;
    FDevices: TStringList;
    FRtOutput: TRtMidiOutput;
    FOpenIndex: Integer;
    FLastError: string;
  public
    constructor Create(ABackend: TMidiOutputFrontendBackend);
    destructor Destroy; override;
    procedure Refresh;
    function Open(ADeviceIndex: Integer): Boolean;
    procedure Close;
    function SendShort(AStatus, AData1, AData2: Byte): Boolean;
    function SendSysEx(AStream: TMemoryStream): Boolean;
    function ErrorText: string;
    property Backend: TMidiOutputFrontendBackend read FBackend;
    property Devices: TStringList read FDevices;
    property OpenDeviceIndex: Integer read FOpenIndex;
  end;

implementation

constructor TMidiOutputTransport.Create(ABackend: TMidiOutputFrontendBackend);
begin
  inherited Create;
  FBackend := ABackend;
  FDevices := TStringList.Create;
  FOpenIndex := -1;
  if FBackend <> mibPortMidi then
    FRtOutput := TRtMidiOutput.Create(RtMidiApiForBackend(FBackend));
  Refresh;
end;

destructor TMidiOutputTransport.Destroy;
begin
  Close;
  FreeAndNil(FRtOutput);
  FreeAndNil(FDevices);
  inherited Destroy;
end;

procedure TMidiOutputTransport.Refresh;
var
  I: Integer;
begin
  Close;
  FDevices.Clear;
  if FBackend = mibPortMidi then
  begin
    if not PortMidiAvailable then
    begin
      FLastError := 'PortMidi runtime is unavailable';
      Exit;
    end;
    MidiOutput.Refresh;
    FDevices.Assign(MidiOutput.Devices);
  end
  else
  begin
    if not MidiBackendAvailable(FBackend) then
    begin
      FLastError := 'Selected RtMidi API is not available in this runtime';
      Exit;
    end;
    FRtOutput.Refresh;
    FDevices.Assign(FRtOutput.Devices);
  end;
  FLastError := '';
end;

function TMidiOutputTransport.Open(ADeviceIndex: Integer): Boolean;
var
  Err: PmError;
begin
  Close;
  Result := False;
  if (ADeviceIndex < 0) or (ADeviceIndex >= FDevices.Count) then
  begin
    FLastError := 'MIDI output device index is invalid';
    Exit;
  end;

  if FBackend = mibPortMidi then
  begin
    Err := MidiOutput.Open(ADeviceIndex);
    Result := Err = pmNoError;
    if not Result then
      FLastError := MidiErrorText(Err);
  end
  else
  begin
    Result := FRtOutput.Open(ADeviceIndex);
    if not Result then
      FLastError := FRtOutput.ErrorText;
  end;

  if Result then
  begin
    FOpenIndex := ADeviceIndex;
    FLastError := '';
  end;
end;

procedure TMidiOutputTransport.Close;
begin
  if FOpenIndex >= 0 then
  begin
    if FBackend = mibPortMidi then
      MidiOutput.Close(FOpenIndex)
    else
      FRtOutput.Close;
  end;
  FOpenIndex := -1;
end;

function TMidiOutputTransport.SendShort(AStatus, AData1, AData2: Byte): Boolean;
var
  Err: PmError;
begin
  Result := False;
  if not IsValidMidiShortMessage(AStatus, AData1, AData2) then
  begin
    FLastError := 'Invalid MIDI short message';
    Exit;
  end;
  if FOpenIndex < 0 then
  begin
    FLastError := 'MIDI output port is not open';
    Exit;
  end;
  if FBackend = mibPortMidi then
  begin
    Err := MidiOutput.SendShort(FOpenIndex, AStatus, AData1, AData2);
    Result := Err = pmNoError;
    if not Result then FLastError := MidiErrorText(Err);
  end
  else
  begin
    Result := FRtOutput.SendShort(AStatus, AData1, AData2);
    if not Result then FLastError := FRtOutput.ErrorText;
  end;
  if Result then FLastError := '';
end;

function TMidiOutputTransport.SendSysEx(AStream: TMemoryStream): Boolean;
var
  Err: PmError;
begin
  Result := False;
  if FOpenIndex < 0 then
  begin
    FLastError := 'MIDI output port is not open';
    Exit;
  end;
  if FBackend = mibPortMidi then
  begin
    Err := MidiOutput.SendSysEx(FOpenIndex, AStream);
    Result := Err = pmNoError;
    if not Result then FLastError := MidiErrorText(Err);
  end
  else
  begin
    Result := FRtOutput.SendSysEx(AStream);
    if not Result then FLastError := FRtOutput.ErrorText;
  end;
  if Result then FLastError := '';
end;

function TMidiOutputTransport.ErrorText: string;
begin
  Result := FLastError;
  if Result = '' then Result := 'No MIDI transport error';
end;

end.
