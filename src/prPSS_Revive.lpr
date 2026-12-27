program prPSS_Revive;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  {$IFDEF HASAMIGA}
  athreads,
  {$ENDIF}
  Forms,
  Interfaces, // this includes the LCL widgetset
  untMain,
  untVMEM_View,
  untLog;

{$R *.res}

begin
  RequireDerivedFormResource := True;
  Application.Title := 'PSS Revive';
  Application.Scaled := True;
  Application.Initialize;
  Application.CreateForm(TfrmMain, frmMain);
  Application.CreateForm(TfrmVMEM_View, frmVMEM_View);
  Application.CreateForm(TfrmMIDILog, frmMIDILog);
  Application.Run;
end.
