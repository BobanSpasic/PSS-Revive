program test_midi_backend_compile;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils, untPortMidiDyn, untPortMIDI, untRtMidiAPI,
  untRtMidiOutput, untMidiInputThread;

begin
  WriteLn('PortMidi available: ', PortMidiAvailable);
  WriteLn('RtMidi available: ', RtMidiAvailable);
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
  WriteLn('Both MIDI runtimes detected; threaded input units initialized.');
end.
