program midi_monitor;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Interfaces, Forms, midi_monitor_main;

begin
  RequireDerivedFormResource := False;
  Application.Initialize;
  Application.Title := 'PSS MIDI Monitor';
  Application.CreateForm(TMidiMonitorForm, MidiMonitorForm);
  Application.Run;
end.
