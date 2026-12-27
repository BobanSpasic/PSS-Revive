program test_midi_backend_compile;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils, untPortMidiDyn, untPortMIDI, untRtMidiAPI,
  untRtMidiOutput, untMidiInputThread, PSSMidiTransport;

var
  Reader: TMidiInputReader;
  RtOutput: TRtMidiOutput;
  UnifiedOutput: TMidiOutputTransport;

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

  WriteLn('Both MIDI runtimes loaded; threaded input startup/shutdown checks passed.');
end.
