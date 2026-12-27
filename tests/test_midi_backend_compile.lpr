program test_midi_backend_compile;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils, MidiBackendPortMidiAPI, MidiBackendPortMidi, MidiBackendRtMidiAPI,
  MidiBackendRtMidi, MidiBackend, MidiInputFrontend, MidiDeviceFrontend,
  MidiOutputFrontend;

var
  Reader: TMidiInputReader;
  RtOutput: TRtMidiOutput;
  UnifiedOutput: TMidiOutputTransport;
  Devices: TMidiDeviceEnumerator;
  Backend: TMidiInputBackend;

begin
  WriteLn('PortMidi available: ', PortMidiAvailable);
  WriteLn('RtMidi available: ', RtMidiAvailable, ' (', RtMidiVersion, ')');
  if not PortMidiAvailable then
  begin
    WriteLn(StdErr, 'PortMidi runtime was not detected.');
    Halt(2);
  end;
  if not RtMidiAvailable then
  begin
    WriteLn(StdErr, 'RtMidi runtime was not detected.');
    Halt(3);
  end;
  RtOutput := TRtMidiOutput.Create;
  try
    RtOutput.Refresh;
    WriteLn('RtMidi output ports: ', RtOutput.Devices.Count);
  finally
    RtOutput.Free;
  end;

  UnifiedOutput := TMidiOutputTransport.Create(mibPortMidi);
  try
    WriteLn('Unified PortMidi output ports: ', UnifiedOutput.Devices.Count);
  finally
    UnifiedOutput.Free;
  end;
  UnifiedOutput := TMidiOutputTransport.Create(mibRtMidi);
  try
    WriteLn('Unified RtMidi output ports: ', UnifiedOutput.Devices.Count);
  finally
    UnifiedOutput.Free;
  end;

  Reader := TMidiInputReader.Create(mibPortMidi, 0, -1, nil, nil, nil);
  try
    if Reader.StartAndWait then
    begin
      WriteLn(StdErr, 'PortMidi unexpectedly opened an invalid input device.');
      Halt(4);
    end;
  finally
    Reader.Free;
  end;

  Reader := TMidiInputReader.Create(mibRtMidi, -1, -1, nil, nil, nil);
  try
    if Reader.StartAndWait then
    begin
      WriteLn(StdErr, 'RtMidi unexpectedly opened an invalid input device.');
      Halt(5);
    end;
  finally
    Reader.Free;
  end;

  if MidiBackendAvailable(mibJack) then
  begin
    WriteLn(StdErr, 'Experimental JACK API must not be advertised yet.');
    Halt(7);
  end;

  UnifiedOutput := TMidiOutputTransport.Create(mibJack);
  try
    if UnifiedOutput.ErrorText = '' then
    begin
      WriteLn(StdErr, 'Experimental JACK output should report unavailable.');
      Halt(8);
    end;
  finally
    UnifiedOutput.Free;
  end;

  Reader := TMidiInputReader.Create(mibJack, -1, -1, nil, nil, nil);
  try
    if Reader.StartAndWait then
    begin
      WriteLn(StdErr, 'Experimental JACK input should not start.');
      Halt(9);
    end;
  finally
    Reader.Free;
  end;

  for Backend := mibCoreMidi to mibJack do
    if MidiBackendAvailable(Backend) then
    begin
      Devices := TMidiDeviceEnumerator.Create(Backend);
      try
        WriteLn(MidiBackendDisplayName(Backend), ' input ports: ',
          Devices.Inputs.Count);
      finally
        Devices.Free;
      end;

      UnifiedOutput := TMidiOutputTransport.Create(Backend);
      try
        WriteLn(MidiBackendDisplayName(Backend), ' output ports: ',
          UnifiedOutput.Devices.Count);
      finally
        UnifiedOutput.Free;
      end;

      Reader := TMidiInputReader.Create(Backend, -1, -1, nil, nil, nil);
      try
        if Reader.StartAndWait then
        begin
          WriteLn(StdErr, MidiBackendDisplayName(Backend),
            ' unexpectedly opened an invalid input device.');
          Halt(6);
        end;
      finally
        Reader.Free;
      end;
    end;

  WriteLn('Both MIDI runtimes loaded; threaded input startup/shutdown checks passed.');
end.
