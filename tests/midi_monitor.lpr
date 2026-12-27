program midi_monitor;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils, MidiBackendPortMidiAPI, MidiBackend,
  MidiInputFrontend, MidiDeviceFrontend;

type
  TMidiMonitor = class
  public
    procedure OnShort(const ADeviceIndex: Integer;
      const AStatus, AData1, AData2: Byte);
    procedure OnSysEx(const ADeviceIndex: Integer;
      const AStream: TMemoryStream);
    procedure OnError(const AMessage: string);
  end;

procedure TMidiMonitor.OnShort(const ADeviceIndex: Integer;
  const AStatus, AData1, AData2: Byte);
begin
  WriteLn(Format('MIDI  %02X %02X %02X', [AStatus, AData1, AData2]));
end;

procedure TMidiMonitor.OnSysEx(const ADeviceIndex: Integer;
  const AStream: TMemoryStream);
var
  Data: PByte;
  I, Limit: PtrInt;
  Line: string;
begin
  if AStream = nil then Exit;
  Data := PByte(AStream.Memory);
  Limit := AStream.Size;
  Line := Format('SysEx (%d bytes):', [Limit]);
  for I := 0 to Limit - 1 do
  begin
    if I >= 32 then
    begin
      Line := Line + ' ...';
      Break;
    end;
    Line := Line + Format(' %02X', [Data[I]]);
  end;
  WriteLn(Line);
end;

procedure TMidiMonitor.OnError(const AMessage: string);
begin
  WriteLn(StdErr, 'MIDI input error: ', AMessage);
end;

procedure PrintUsage;
begin
  WriteLn('PSS-Revive MIDI monitor');
  WriteLn('Usage: midi_monitor --backend portmidi|rtmidi --device INDEX [--seconds N]');
  WriteLn('Use --list to list input ports for both available backends.');
  WriteLn('A duration of 0 monitors until interrupted. Default: 30 seconds.');
end;

procedure ListPorts;
var
  Backend: TMidiInputBackend;
  Devices: TMidiDeviceEnumerator;
  I: Integer;
begin
  for Backend := Low(TMidiInputBackend) to High(TMidiInputBackend) do
    if MidiBackendAvailable(Backend) then
    begin
      Devices := TMidiDeviceEnumerator.Create(Backend);
      try
        WriteLn(MidiBackendDisplayName(Backend), ':');
        WriteLn('  Input ports:');
        if Devices.Inputs.Count = 0 then WriteLn('    (none)');
        for I := 0 to Devices.Inputs.Count - 1 do
          WriteLn(Format('    %d: %s', [I, Devices.Inputs[I]]));
        WriteLn('  Output ports:');
        if Devices.Outputs.Count = 0 then WriteLn('    (none)');
        for I := 0 to Devices.Outputs.Count - 1 do
          WriteLn(Format('    %d: %s', [I, Devices.Outputs[I]]));
      finally
        Devices.Free;
      end;
    end;
end;

var
  BackendText: string;
  Backend: TMidiInputBackend;
  DeviceIndex, Seconds, I: Integer;
  Duration, StartedAt: QWord;
  Reader: TMidiInputReader;
  Monitor: TMidiMonitor;
  Devices: TMidiDeviceEnumerator;
  DeviceID: TPmDeviceID;
  FoundBackend, FoundDevice: Boolean;
begin
  if (ParamCount = 0) or (ParamStr(1) = '--help') or
    (ParamStr(1) = '-h') then
  begin
    PrintUsage;
    Halt(0);
  end;

  if ParamStr(1) = '--list' then
  begin
    ListPorts;
    Halt(0);
  end;

  BackendText := '';
  DeviceIndex := -1;
  Seconds := 30;
  I := 1;
  while I <= ParamCount do
  begin
    if (ParamStr(I) = '--backend') and (I < ParamCount) then
    begin
      Inc(I);
      BackendText := LowerCase(ParamStr(I));
    end
    else if (ParamStr(I) = '--device') and (I < ParamCount) then
    begin
      Inc(I);
      DeviceIndex := StrToIntDef(ParamStr(I), -1);
    end
    else if (ParamStr(I) = '--seconds') and (I < ParamCount) then
    begin
      Inc(I);
      Seconds := StrToIntDef(ParamStr(I), -1);
    end
    else
    begin
      WriteLn(StdErr, 'Unknown or incomplete argument: ', ParamStr(I));
      PrintUsage;
      Halt(1);
    end;
    Inc(I);
  end;

  FoundBackend := True;
  if BackendText = 'portmidi' then Backend := mibPortMidi
  else if BackendText = 'rtmidi' then Backend := mibRtMidi
  else FoundBackend := False;

  if (not FoundBackend) or (DeviceIndex < 0) or (Seconds < 0) then
  begin
    PrintUsage;
    Halt(1);
  end;

  FoundDevice := False;
  DeviceID := pmNoDevice;
  Devices := TMidiDeviceEnumerator.Create(Backend);
  try
    if DeviceIndex < Devices.Inputs.Count then
    begin
      if Backend = mibPortMidi then
        DeviceID := Devices.PortMidiInputDeviceID(DeviceIndex);
      FoundDevice := True;
      WriteLn('Selected input: ', Devices.Inputs[DeviceIndex]);
    end;
  finally
    Devices.Free;
  end;

  if not FoundDevice then
  begin
    WriteLn(StdErr, 'Input device index is not available. Run with --list.');
    Halt(3);
  end;

  Monitor := TMidiMonitor.Create;
  Reader := TMidiInputReader.Create(Backend, DeviceIndex, DeviceID,
    @Monitor.OnShort, @Monitor.OnSysEx, @Monitor.OnError);
  try
    if not Reader.StartAndWait then
    begin
      WriteLn(StdErr, 'Could not open MIDI input: ', Reader.ErrorText);
      Halt(4);
    end;
    if Seconds = 0 then
      WriteLn('Monitoring; press Ctrl+C to stop.')
    else
      WriteLn('Monitoring for ', Seconds, ' seconds...');

    StartedAt := GetTickCount64;
    Duration := QWord(Seconds) * 1000;
    while (Seconds = 0) or (GetTickCount64 - StartedAt < Duration) do
    begin
      CheckSynchronize(20);
      Sleep(1);
    end;
    CheckSynchronize(0);
  finally
    Reader.StopAndWait;
    Reader.Free;
    Monitor.Free;
  end;
  WriteLn('MIDI monitor stopped.');
end.
