program test_midi_backend_compile;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils, untPortMidiDyn, untPortMIDI, untRtMidiAPI,
  untRtMidiOutput, untMidiInputThread;

begin
  WriteLn('PortMidi available: ', PortMidiAvailable);
  WriteLn('RtMidi available: ', RtMidiAvailable);
  WriteLn('Threaded input backends compile and initialize.');
end.
