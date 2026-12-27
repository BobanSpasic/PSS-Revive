{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Author: Boban Spasic

}

unit untMain;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ComCtrls, ExtCtrls,
  Grids, Spin, atshapeline, ECEditBtns, ECLink, ECSlider, ECSpinCtrls, Types,
  LCLIntf, LazFileUtils, LCLType, MaskEdit, Buttons, AdvLed, LazUTF8, Dynlibs,
  TAGraph, TASeries, TAGUIConnectorBGRA, Math, SyncObjs, VersionSupport,
  MidiBackendPortMidiAPI, MidiBackend, MidiInputFrontend, MidiDeviceFrontend, MidiOutputFrontend
  , untPSSx80Voice, untPSSx80Bank, untSQLProxy, untPSSx80Utils,
  untMiniINI, untPopUp, untVMEM_View, untLog, untConversions,
  untEnvelopeGraph
  {$IFDEF WINDOWS}, Windows{$ENDIF}
  {$IFDEF UNIX}, Unix{$ENDIF},
  untUtils;

type

  { TfrmMain }

  TfrmMain = class(TForm)
    alBank1: TAdvLed;
    alBank2: TAdvLed;
    alBank3: TAdvLed;
    alBank4: TAdvLed;
    alBank5: TAdvLed;
    btDeleteVoiceDB: TButton;
    btStore: TButton;
    btRandomize: TButton;
    btRefreshMidi: TButton;
    CarrierRR: TLineSeries;
    CarrierSRR: TLineSeries;
    cbAutoPreview: TCheckBox;
    cbMidiIn: TComboBox;
    cbMidiOut: TComboBox;
    cbMidiBackend: TComboBox;
    ChartGUIConnectorBGRA1: TChartGUIConnectorBGRA;
    cbLivePreview: TCheckBox;
    cbShowLog: TCheckBox;
    gbLKS: TGroupBox;
    gbENV: TGroupBox;
    Graph: TChart;
    Divider: TLineSeries;
    ilLKS_HI: TImageList;
    ilLKS_LO: TImageList;
    ilSIN_TBL: TImageList;
    imM_SIN_TBL: TImage;
    imC_SIN_TBL: TImage;
    imLogo: TImage;
    imLKS_HI: TImage;
    imLKS_LO: TImage;
    lbAutoPreviewBank: TLabel;
    lbInfo: TLabel;
    lbMod: TLabel;
    lbCredits1: TLabel;
    lbFontSize: TLabel;
    lbMidiIn: TLabel;
    lbMidiOut: TLabel;
    lbMidiBackend: TLabel;
    lbCar: TLabel;
    lbPopUpDur: TLabel;
    lnkCredits2: TECLink;
    lnkCredits3: TECLink;
    lnkVisit: TECLink;
    MaskEdit1: TMaskEdit;
    MaskEdit10: TMaskEdit;
    MaskEdit11: TMaskEdit;
    MaskEdit12: TMaskEdit;
    MaskEdit13: TMaskEdit;
    MaskEdit14: TMaskEdit;
    MaskEdit15: TMaskEdit;
    MaskEdit16: TMaskEdit;
    MaskEdit17: TMaskEdit;
    MaskEdit18: TMaskEdit;
    MaskEdit19: TMaskEdit;
    MaskEdit2: TMaskEdit;
    MaskEdit21: TMaskEdit;
    MaskEdit22: TMaskEdit;
    MaskEdit23: TMaskEdit;
    MaskEdit24: TMaskEdit;
    MaskEdit25: TMaskEdit;
    MaskEdit26: TMaskEdit;
    MaskEdit27: TMaskEdit;
    MaskEdit28: TMaskEdit;
    MaskEdit29: TMaskEdit;
    MaskEdit3: TMaskEdit;
    MaskEdit30: TMaskEdit;
    MaskEdit31: TMaskEdit;
    MaskEdit32: TMaskEdit;
    MaskEdit33: TMaskEdit;
    MaskEdit34: TMaskEdit;
    MaskEdit35: TMaskEdit;
    MaskEdit36: TMaskEdit;
    MaskEdit5: TMaskEdit;
    MaskEdit6: TMaskEdit;
    MaskEdit7: TMaskEdit;
    MaskEdit8: TMaskEdit;
    MaskEdit9: TMaskEdit;
    mmInfo: TMemo;
    ModulatorRR: TLineSeries;
    ModulatorSRR: TLineSeries;
    pnLivePreview: TPanel;
    pnCredits: TPanel;
    pnInfo: TPanel;
    S: TECSlider;
    AMS: TECSlider;
    seFontSize: TSpinEdit;
    sePopUpDur: TSpinEdit;
    slGen: TShapeLine;
    slMod: TShapeLine;
    slCar: TShapeLine;
    seAutoPreviewBank: TSpinEdit;
    tsSettings: TTabSheet;
    VDT: TECSlider;
    PMS: TECSlider;
    V: TECSlider;
    edbtSelSysExDir: TECEditBtn;
    edSlot01: TLabeledEdit;
    edSlot02: TLabeledEdit;
    edSlot03: TLabeledEdit;
    edSlot04: TLabeledEdit;
    edSlot05: TLabeledEdit;
    C_AM_EN: TECSlider;
    C_AR: TECSlider;
    C_D1L: TECSlider;
    C_D1R: TECSlider;
    C_D2R: TECSlider;
    C_DT1: TECSlider;
    C_DT2: TECSlider;
    C_LKS_HI: TECSlider;
    C_LKS_LO: TECSlider;
    M_MUL: TECSlider;
    M_DT1: TECSlider;
    C_MUL: TECSlider;
    C_RKS: TECSlider;
    C_RR: TECSlider;
    C_SIN_TBL: TECSlider;
    M_SRR: TECSlider;
    M_RKS: TECSlider;
    M_LKS_LO: TECSlider;
    M_LKS_HI: TECSlider;
    M_FB: TECSlider;
    C_SRR: TECSlider;
    M_TL: TECSlider;
    M_DT2: TECSlider;
    M_SIN_TBL: TECSlider;
    M_AM_EN: TECSlider;
    M_AR: TECSlider;
    M_D1R: TECSlider;
    M_D1L: TECSlider;
    M_D2R: TECSlider;
    M_RR: TECSlider;
    C_TL: TECSlider;
    pnSlot01: TPanel;
    pnSlot02: TPanel;
    pnSlot03: TPanel;
    pnSlot04: TPanel;
    pnSlot05: TPanel;
    tbBank: TToolBar;
    tbbtSaveBank: TToolButton;
    tbbtSendVoiceDump: TToolButton;
    tbSearch: TEdit;
    lbFiles: TListBox;
    lbVoices: TListBox;
    tbpnSearch: TPanel;
    pcFilesDatabase: TPageControl;
    pnBankSlots: TPanel;
    pnFileManager: TPanel;
    pnVoiceManager: TPanel;
    ilToolbarBankPerformance: TImageList;
    SaveBankDialog1: TSaveDialog;
    SelectSysExDirectoryDialog1: TSelectDirectoryDialog;
    sl3: TShapeLine;
    sl4: TShapeLine;
    Splitter1: TSplitter;
    sgDB: TStringGrid;
    tbDatabase: TToolBar;
    tbbtRefresh: TToolButton;
    tbbtCommit: TToolButton;
    tbSeparator1: TToolButton;
    tbSeparator2: TToolButton;
    tbSeparator5: TToolButton;
    tbbtDelVoice: TToolButton;
    tbSeparator6: TToolButton;
    tbSeparator7: TToolButton;
    tbStoreToDB: TToolButton;
    tsFiles: TTabSheet;
    tsDatabase: TTabSheet;
    procedure alBankClick(Sender: TObject);
    procedure btDeleteVoiceDBClick(Sender: TObject);
    procedure btRandomizeClick(Sender: TObject);
    procedure btSelectDirClick(Sender: TObject);
    procedure btStoreClick(Sender: TObject);
    procedure cbMidiInChange(Sender: TObject);
    procedure cbMidiOutChange(Sender: TObject);
    procedure cbMidiBackendChange(Sender: TObject);
    procedure btRefreshMidiClick(Sender: TObject);
    procedure cbShowLogChange(Sender: TObject);
    procedure C_LKSChange(Sender: TObject);
    procedure edSlotChange(Sender: TObject);
    procedure edSlotEditingDone(Sender: TObject);
    procedure edSlotDragDrop(Sender, Source: TObject; X, Y: integer);
    procedure edSlotDragOver(Sender, Source: TObject; X, Y: integer;
      State: TDragState; var Accept: boolean);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCloseQuery(Sender: TObject; var CanClose: boolean);
    procedure FormCreate(Sender: TObject);
    procedure imLKS_LOClick(Sender: TObject);
    procedure imLogoClick(Sender: TObject);
    procedure lbFilesClick(Sender: TObject);
    procedure lbFilesDblClick(Sender: TObject);
    procedure lbFilesStartDrag(Sender: TObject; var DragObject: TDragObject);
    procedure lbVoicesClick(Sender: TObject);
    procedure lbVoicesStartDrag(Sender: TObject; var DragObject: TDragObject);
    procedure lnkCreditsClick(Sender: TObject);
    procedure MaskEditLinkedEdit(Sender: TObject);
    procedure M_LKSChange(Sender: TObject);
    procedure SliderLinkedEdit(Sender: TObject);
    procedure SliderChange(Sender: TObject);
    procedure pnSlotClick(Sender: TObject);
    procedure seFontSizeChange(Sender: TObject);
    procedure sePopUpDurChange(Sender: TObject);
    procedure sgDBBeforeSelection(Sender: TObject; aCol, aRow: integer);
    procedure sgDBClick(Sender: TObject);
    procedure sgDBDragOver(Sender, Source: TObject; X, Y: integer;
      State: TDragState; var Accept: boolean);
    procedure sgDBEditingDone(Sender: TObject);
    procedure sgDBStartDrag(Sender: TObject; var DragObject: TDragObject);
    procedure tbbtCommitClick(Sender: TObject);
    procedure tbbtDelVoiceClick(Sender: TObject);
    procedure tbbtRefreshClick(Sender: TObject);
    procedure tbbtSaveBankClick(Sender: TObject);
    procedure tbbtSendVoiceDumpClick(Sender: TObject);
    procedure LoadLastStateBank;
    procedure FillFilesList(aFolder: string);
    procedure OpenSysEx(aName: string);
    procedure tbSearchKeyUp(Sender: TObject; var Key: word; Shift: TShiftState);
    procedure tbStoreToDBClick(Sender: TObject);
    procedure SendSimpleMelody(aCh: integer);
    procedure VoiceToGUI(aVoiceNr: integer);
    procedure GUIToVoice(aVoiceNr: integer);
    procedure RefreshGraph;
    function LoadVoiceNames(aSysExName: string): boolean;
    function SaveVoiceNames(aSysExName: string): boolean;
    procedure RefreshGui;
    procedure LEDs(aVoiceNr: integer);
    procedure LEDGreen(aVoiceNr: integer);
    procedure LEDYellow(aVoiceNr: integer);

  private
    FCriticalSection: SyncObjs.TCriticalSection;
    FMidiReader: TMidiInputReader;
    FMidiDevices: TMidiDeviceEnumerator;
    FMidiOutput: TMidiOutputTransport;
    FMidiBackend: TMidiBackend;
    FLoadingMidiSettings: Boolean;
    FLastMidiError: string;
    FEditorUpdateDepth: Integer;
    FGraphRefreshPending: Boolean;
    FBenchmarkButton: TToolButton;
    procedure PaintBenchmarkClick(Sender: TObject);
    procedure DisableDatabaseFeatures(const AReason: string);
    procedure BeginEditorUpdate;
    procedure EndEditorUpdate;
    procedure RequestGraphRefresh;
    procedure RefreshMidiDevices;
    procedure StopMidiInput;
    procedure CloseMidiOutput;
    procedure OnMidiInputError(const AMessage: string);
    function SendMidiSysEx(const AStream: TMemoryStream): TPmError;
    procedure SendMidiShort(AStatus, AData1, AData2: Byte);
  public
    procedure OnMidiInData(const aDeviceIndex: integer;
      const aStatus, aData1, aData2: byte);
    procedure OnSysExData(const aDeviceIndex: integer; const aStream: TMemoryStream);
  end;

var
  dragItem: integer;
  sgSyxDragItem: integer;
  FMidiIn: string;
  FMidiInInt: integer;
  FMidiOut: string;
  FMidiOutInt: integer;
  frmMain: TfrmMain;
  LastSysExOpenDir: string;
  LastSysExSaveDir: string;
  LastSysEx: string;
  FUpdatingForm: boolean;
  DBName: string;
  HomeDir: string;
  //AppDir: string;
  compArray: array [0..1] of string;
  compList: TStringList;
  LastSelectedRow: integer;
  SQLProxy: TSQLProxy;
  LastClickedFile: integer;
  PopUpDuration: integer;
  FTmpVoice: TPSSx80VoiceContainer;
  FEditVoice: TPSSx80VoiceContainer;
  FTmpBank: TPSSx80BankContainer;
  FBank: TPSSx80BankContainer;
  CurrentBank: integer;
  LoadingBank: boolean;

implementation

{$R *.lfm}

{$IFDEF WINDOWS}
//uses JWAwindows;
{$ENDIF}

function SQLiteLibraryAvailable: Boolean;
var
  LibraryHandle: TLibHandle;
  LibraryNames: array[0..2] of string;
  I: Integer;
begin
  LibraryNames[0] := '';
  LibraryNames[1] := '';
  LibraryNames[2] := '';
  {$IFDEF WINDOWS}
  LibraryNames[0] := 'sqlite3.dll';
  LibraryNames[1] := 'libsqlite3.dll';
  {$ELSE}
    {$IFDEF DARWIN}
    LibraryNames[0] := 'libsqlite3.dylib';
    LibraryNames[1] := '/usr/lib/libsqlite3.dylib';
    {$ELSE}
    LibraryNames[0] := 'libsqlite3.so';
    LibraryNames[1] := 'libsqlite3.so.0';
    {$ENDIF}
  {$ENDIF}

  Result := False;
  for I := Low(LibraryNames) to High(LibraryNames) do
    if LibraryNames[I] <> '' then
    begin
      LibraryHandle := Dynlibs.LoadLibrary(LibraryNames[I]);
      if LibraryHandle <> Dynlibs.NilHandle then
      begin
        Dynlibs.UnloadLibrary(LibraryHandle);
        Exit(True);
      end;
    end;
end;

{ TfrmMain }

procedure TfrmMain.DisableDatabaseFeatures(const AReason: string);
begin
  // Hide the database page and disable every entry point that can access it.
  tsDatabase.TabVisible := False;
  tbDatabase.Enabled := False;
  tbStoreToDB.Enabled := False;
  btDeleteVoiceDB.Enabled := False;
  cbAutoPreview.Enabled := False;
  tbSearch.Enabled := False;
  sgDB.Enabled := False;
  tbbtRefresh.Enabled := False;
  tbbtCommit.Enabled := False;
  tbbtDelVoice.Enabled := False;
  ShowMessage('Database features have been disabled.' + LineEnding + AReason);
end;

procedure TfrmMain.tbSearchKeyUp(Sender: TObject; var Key: word; Shift: TShiftState);
begin
  Unused(Shift);
  if Key = VK_RETURN then tbbtRefresh.Click;
end;

procedure TfrmMain.tbStoreToDBClick(Sender: TObject);
var
  voiceStream: TMemoryStream;
  i: integer;
begin
  if not Assigned(SQLProxy) then Exit;
  for i := 1 to 5 do
  begin
    try
      voiceStream := TMemoryStream.Create;
      FBank.GetVoice(i, FTmpVoice);
      FTmpVoice.Save_VMEM_ToStream(i, voiceStream);
      SQLProxy.AddVoice(FTmpVoice.CalculateHash, FBank.GetVoiceName(i),
        voiceStream);

    finally
      voiceStream.Free;
    end;
  end;
  PopUp('Done!', PopUpDuration);
end;

procedure TfrmMain.OnMidiInData(const aDeviceIndex: integer;
  const aStatus, aData1, aData2: byte);
begin
  Unused(aDeviceIndex);
  Unused(aData1);
  Unused(aData2);
  // Threaded backends queue this callback onto the main thread. Short MIDI
  // input is currently reserved for future live-control functionality.
  if (aStatus = $FE) or (aStatus = $F8) then Exit;
end;

procedure TfrmMain.OnSysExData(const aDeviceIndex: integer;
  const aStream: TMemoryStream);
var
  VoiceNr: integer;
  Received: boolean;
begin
  Unused(aDeviceIndex);
  Received := False;
  try
    FCriticalSection.Acquire;
    try
      VoiceNr := 1;
      if aStream.Size = 72 then
      begin
        if Assigned(frmMIDILog) then frmMIDILog.InLog(StreamToVCEDHex(aStream));
        if ContainsPSSx80Voice(aStream, VoiceNr) and
          FEditVoice.Load_VMEM_FromStream(aStream, 0) then
        begin
          FBank.SetVoice(VoiceNr, FEditVoice);
          FBank.SetVoiceName(VoiceNr, 'Received ' + IntToStr(VoiceNr));
          Received := True;
        end;
      end;
    finally
      FCriticalSection.Release;
    end;

    // Input reader delivers events on the main thread, so all LCL updates are
    // safe here and never run in a PortMidi/RtMidi worker thread.
    if Received then
    begin
      CurrentBank := VoiceNr;
      VoiceToGUI(VoiceNr);
      LEDYellow(VoiceNr);
      edSlot01.Text := FBank.GetVoiceName(1);
      edSlot02.Text := FBank.GetVoiceName(2);
      edSlot03.Text := FBank.GetVoiceName(3);
      edSlot04.Text := FBank.GetVoiceName(4);
      edSlot05.Text := FBank.GetVoiceName(5);
    end;
  except
    on E: Exception do ShowMessage('MIDI input exception:' + #13#10 + E.Message);
  end;
end;

procedure TfrmMain.btSelectDirClick(Sender: TObject);
begin
  if SelectSysExDirectoryDialog1.Execute then
  begin
    lbVoices.Clear;
    LastSysExOpenDir := IncludeTrailingPathDelimiter(
      SelectSysExDirectoryDialog1.FileName);
    edbtSelSysExDir.Text := ShortenFileName(LastSysExOpenDir);
    FillFilesList(SelectSysExDirectoryDialog1.FileName);
  end;
end;

procedure TfrmMain.btStoreClick(Sender: TObject);
begin
  LoadingBank := True;
  GUIToVoice(CurrentBank);
  LEDGreen(CurrentBank);
  LoadingBank := False;
end;

procedure TfrmMain.RefreshGraph;
const
  PlotWidth = 256.0;
  EnvelopeMaximum = 15;
var
  M_off, C_off: integer;

  procedure BuildEnvelope(ASeries: TLineSeries; AAttackRate, ADecay1Rate,
    ADecay2Rate, ADecay1Level, AReleaseRate, AOffset: integer);
  var
    StageWidth: array[0..3] of double;
    X: double;
  begin
    // Each stage is scaled independently. This is a symbolic visual aid,
    // not a conversion to milliseconds. Identical rates always have the
    // same width, regardless of the other envelope parameters.
    StageWidth[0] := SymbolicEnvelopeStageWidth(AAttackRate, 63);
    StageWidth[1] := SymbolicEnvelopeStageWidth(ADecay1Rate, 63);
    StageWidth[2] := SymbolicEnvelopeStageWidth(ADecay2Rate, 63);
    StageWidth[3] := SymbolicEnvelopeStageWidth(AReleaseRate, 15);

    ASeries.Clear;
    X := 0;
    ASeries.AddXY(X, AOffset);
    X := X + StageWidth[0];
    ASeries.AddXY(X, AOffset + EnvelopeMaximum);

    // D1L is an attenuation/level code: 0 is highest, 15 is lowest.
    X := X + StageWidth[1];
    ASeries.AddXY(X, AOffset + EnvelopeMaximum -
      EnsureRange(ADecay1Level, 0, EnvelopeMaximum));

    // D2R is the second decay toward zero; RR/SRR are alternate release traces.
    X := X + StageWidth[2];
    ASeries.AddXY(X, AOffset);
    X := X + StageWidth[3];
    ASeries.AddXY(X, AOffset);
  end;

begin
  M_off := 20;
  C_off := 0;
  with Graph do
  begin
    Divider.Clear;
    Divider.AddXY(0, M_off - 2);
    Divider.AddXY(PlotWidth, M_off - 2);

    BuildEnvelope(ModulatorRR, Trunc(M_AR.Position), Trunc(M_D1R.Position),
      Trunc(M_D2R.Position), Trunc(M_D1L.Position), Trunc(M_RR.Position), M_off);
    BuildEnvelope(ModulatorSRR, Trunc(M_AR.Position), Trunc(M_D1R.Position),
      Trunc(M_D2R.Position), Trunc(M_D1L.Position), Trunc(M_SRR.Position), M_off);
    BuildEnvelope(CarrierRR, Trunc(C_AR.Position), Trunc(C_D1R.Position),
      Trunc(C_D2R.Position), Trunc(C_D1L.Position), Trunc(C_RR.Position), C_off);
    BuildEnvelope(CarrierSRR, Trunc(C_AR.Position), Trunc(C_D1R.Position),
      Trunc(C_D2R.Position), Trunc(C_D1L.Position), Trunc(C_SRR.Position), C_off);
  end;
end;


procedure TfrmMain.PaintBenchmarkClick(Sender: TObject);
const
  SampleCount = 20;
  WarmupPasses = 2;
  PanelPasses = 20;
  SliderPasses = 10;
  ControlPasses = 10;
  GraphPasses = 20;
  SliderChangePasses = 3;
var
  Log: TStringList;
  SliderControls: array of TECSlider;
  SavedPositions: array of Integer;
  EditorChildren: array of TControl;
  SavedVisibility: array of Boolean;
  SampleTimes: array[1..SampleCount] of QWord;
  MedianTime, P95Time: QWord;
  P95Index: Integer;
  SliderValuesCaptured: Boolean;
  VisibilityCaptured: Boolean;
  I, J, SliderCount, EditCount, OtherCount: Integer;
  T0, Elapsed, Total, Worst: QWord;
  LogName: string;
  C: TControl;

  function BenchmarkTimestamp: QWord;
  {$IFDEF WINDOWS}
  var Counter, Frequency: Int64;
  {$ELSE}
  var TV: timeval;
  {$ENDIF}
  begin
    {$IFDEF WINDOWS}
    if not QueryPerformanceFrequency(Frequency) or (Frequency <= 0) then
    begin
      Result := GetTickCount64 * 1000;
      Exit;
    end;
    if not QueryPerformanceCounter(Counter) then
    begin
      Result := GetTickCount64 * 1000;
      Exit;
    end;
    Result := (QWord(Counter) div QWord(Frequency)) * 1000000 +
      ((QWord(Counter) mod QWord(Frequency)) * 1000000) div
      QWord(Frequency);
    {$ELSE}
    fpgettimeofday(@TV, nil);
    Result := QWord(TV.tv_sec) * 1000000 + QWord(TV.tv_usec);
    {$ENDIF}
  end;

  procedure AddTiming(const AName: string; APasses: Integer;
    ATotalMicroseconds, AMedianMicroseconds, AP95Microseconds,
    AWorstMicroseconds: QWord);
  begin
    Log.Add(Format('%s: passes_per_sample=%d total_us=%d average_us_per_pass=%.1f median_sample_us=%d p95_sample_us=%d worst_sample_us=%d',
      [AName, APasses, ATotalMicroseconds,
       ATotalMicroseconds / Max(1, APasses * SampleCount),
       AMedianMicroseconds, AP95Microseconds, AWorstMicroseconds]));
  end;

  procedure RunPanelPass;
  begin
    pnBankSlots.Invalidate;
    pnBankSlots.Update;
  end;

  procedure RunSliderPass;
  var
    K: Integer;
    Item: TControl;
  begin
    for K := 0 to pnBankSlots.ControlCount - 1 do
    begin
      Item := pnBankSlots.Controls[K];
      if (Item is TECSlider) and Item.Visible then
      begin
        Item.Invalidate;
        Item.Update;
      end;
    end;
  end;

  procedure RunSliderChangePass;
  var
    K: Integer;
    OldLoadingBank: Boolean;
  begin
    OldLoadingBank := LoadingBank;
    LoadingBank := True; // Keep synthetic changes local; never transmit MIDI.
    BeginEditorUpdate;
    try
      for K := 0 to Length(SliderControls) - 1 do
        if SliderControls[K].Position >= SliderControls[K].Max then
          SliderControls[K].Position := SliderControls[K].Min
        else
          SliderControls[K].Position := SliderControls[K].Position + 1;
      RequestGraphRefresh;
    finally
      try
        EndEditorUpdate;
      finally
        LoadingBank := OldLoadingBank;
      end;
    end;
  end;

  procedure RestoreSliderValues;
  var
    K: Integer;
    OldLoadingBank: Boolean;
  begin
    if not SliderValuesCaptured then Exit;
    OldLoadingBank := LoadingBank;
    LoadingBank := True;
    BeginEditorUpdate;
    try
      for K := 0 to Length(SliderControls) - 1 do
        SliderControls[K].Position := SavedPositions[K];
      RequestGraphRefresh;
    finally
      try
        EndEditorUpdate;
      finally
        LoadingBank := OldLoadingBank;
      end;
    end;
    SliderValuesCaptured := False;
  end;

  procedure HideEditorChildren;
  var
    K: Integer;
  begin
    if not VisibilityCaptured then Exit;
    for K := 0 to Length(EditorChildren) - 1 do
      EditorChildren[K].Visible := False;
  end;

  procedure RestoreEditorChildVisibility;
  var
    K: Integer;
  begin
    if not VisibilityCaptured then Exit;
    for K := 0 to Length(EditorChildren) - 1 do
      EditorChildren[K].Visible := SavedVisibility[K];
    VisibilityCaptured := False;
  end;

  // AGroup: 1 = TECSlider, 2 = TMaskEdit, 3 = all other direct children.
  // Original visibility is respected, so controls intentionally hidden by
  // the form are never made visible just for the benchmark.
  procedure ShowOnlyEditorGroup(AGroup: Integer);
  var
    K: Integer;
    IsInGroup: Boolean;
  begin
    if not VisibilityCaptured then Exit;
    for K := 0 to Length(EditorChildren) - 1 do
    begin
      case AGroup of
        1: IsInGroup := EditorChildren[K] is TECSlider;
        2: IsInGroup := EditorChildren[K] is TMaskEdit;
        3: IsInGroup := not (EditorChildren[K] is TECSlider) and
              not (EditorChildren[K] is TMaskEdit);
        else IsInGroup := False;
      end;
      EditorChildren[K].Visible := SavedVisibility[K] and IsInGroup;
    end;
  end;

  procedure RunEditPass;
  var
    K: Integer;
    Item: TControl;
  begin
    for K := 0 to pnBankSlots.ControlCount - 1 do
    begin
      Item := pnBankSlots.Controls[K];
      if (Item is TMaskEdit) and Item.Visible then
      begin
        Item.Invalidate;
        Item.Update;
      end;
    end;
  end;

  procedure RunOtherPass;
  var
    K: Integer;
    Item: TControl;
  begin
    for K := 0 to pnBankSlots.ControlCount - 1 do
    begin
      Item := pnBankSlots.Controls[K];
      if Item.Visible and not (Item is TECSlider) and
        not (Item is TMaskEdit) then
      begin
        Item.Invalidate;
        Item.Update;
      end;
    end;
  end;

  procedure RunAllControlPass;
  var
    K: Integer;
  begin
    for K := 0 to pnBankSlots.ControlCount - 1 do
      if pnBankSlots.Controls[K].Visible then
      begin
        pnBankSlots.Controls[K].Invalidate;
        pnBankSlots.Controls[K].Update;
      end;
  end;

  procedure RunGraphPass;
  begin
    RefreshGraph;
    Graph.Invalidate;
    Graph.Update;
  end;

  procedure Measure(const AName: string; APasses, AMode: Integer);
  var
    SampleIndex, PassIndex, SortIndex, CompareIndex: Integer;
  begin
    Total := 0;
    Worst := 0;
    for SampleIndex := 1 to SampleCount do
    begin
      T0 := BenchmarkTimestamp;
      for PassIndex := 1 to APasses do
        case AMode of
          0: RunPanelPass;
          1: RunSliderPass;
          2: RunAllControlPass;
          3: RunGraphPass;
          4: RunSliderChangePass;
          5: RunEditPass;
          6: RunOtherPass;
          7: RunPanelPass;
          8: RunPanelPass;
          9: RunPanelPass;
          10: RunPanelPass;
        end;
      Elapsed := BenchmarkTimestamp - T0;
      Inc(Total, Elapsed);
      SampleTimes[SampleIndex] := Elapsed;
      if Elapsed > Worst then Worst := Elapsed;
      Log.Add(Format('%s sample %d: %d us', [AName, SampleIndex, Elapsed]));
      Application.ProcessMessages;
    end;
    // Sort the small sample set to report a median and a useful tail value.
    for SortIndex := 1 to SampleCount - 1 do
      for CompareIndex := SortIndex + 1 to SampleCount do
        if SampleTimes[CompareIndex] < SampleTimes[SortIndex] then
        begin
          Elapsed := SampleTimes[SortIndex];
          SampleTimes[SortIndex] := SampleTimes[CompareIndex];
          SampleTimes[CompareIndex] := Elapsed;
        end;
    MedianTime := SampleTimes[(SampleCount + 1) div 2];
    P95Index := Ceil(SampleCount * 0.95);
    P95Time := SampleTimes[P95Index];
    AddTiming(AName, APasses, Total, MedianTime, P95Time, Worst);
    Log.Add('');
  end;

begin
  if not Assigned(FBenchmarkButton) then Exit;
  SliderValuesCaptured := False;
  VisibilityCaptured := False;
  FBenchmarkButton.Enabled := False;
  Log := TStringList.Create;
  try
    Log.Add('PSS-Revive GUI Paint Benchmark');
    Log.Add('Date/time: ' + DateTimeToStr(Now));
    Log.Add('Application: ' + Application.ExeName);
    {$IFDEF WINDOWS}
    Log.Add('Platform: Windows');
    {$ELSE}
    {$IFDEF DARWIN}
    Log.Add('Platform: macOS');
    {$ELSE}
    Log.Add('Platform: Unix-like');
    {$ENDIF}
    {$ENDIF}
    Log.Add(Format('Screen: %dx%d; form: %dx%d',
      [Screen.Width, Screen.Height, Width, Height]));
    Log.Add(Format('Editor panel: %dx%d; direct child controls: %d',
      [pnBankSlots.Width, pnBankSlots.Height, pnBankSlots.ControlCount]));

    SetLength(EditorChildren, pnBankSlots.ControlCount);
    SetLength(SavedVisibility, pnBankSlots.ControlCount);
    SliderCount := 0;
    EditCount := 0;
    OtherCount := 0;
    for I := 0 to pnBankSlots.ControlCount - 1 do
    begin
      C := pnBankSlots.Controls[I];
      EditorChildren[I] := C;
      SavedVisibility[I] := C.Visible;
      if C is TECSlider then Inc(SliderCount)
      else if C is TMaskEdit then Inc(EditCount)
      else Inc(OtherCount);
    end;
    Log.Add(Format('Direct children: TECSlider=%d; TMaskEdit=%d; other=%d',
      [SliderCount, EditCount, OtherCount]));
    SetLength(SliderControls, SliderCount);
    SetLength(SavedPositions, SliderCount);
    SliderCount := 0;
    for I := 0 to pnBankSlots.ControlCount - 1 do
      if pnBankSlots.Controls[I] is TECSlider then
      begin
        SliderControls[SliderCount] := TECSlider(pnBankSlots.Controls[I]);
        SavedPositions[SliderCount] := Round(SliderControls[SliderCount].Position);
        Inc(SliderCount);
      end;
    SliderValuesCaptured := True;
    VisibilityCaptured := True;
    Log.Add('Timing source: QueryPerformanceCounter on Windows; gettimeofday on Unix (microseconds).');
    Log.Add('Method: synchronous LCL Invalidate/Update calls plus synthetic slider changes; MIDI transmission is suppressed.');
    Log.Add('Note: this measures application-side repaint/update work, not final display presentation or GPU/compositor latency.');
    Log.Add('Panel isolation: panel repaint is measured with all children hidden and with only TECSlider, TMaskEdit, or other direct children visible; visibility transitions are excluded from timing.');
    Log.Add('');

    // Warm up the widgetset and cached control drawing paths.
    for I := 1 to WarmupPasses do
    begin
      RunPanelPass;
      RunSliderPass;
      RunEditPass;
      RunOtherPass;
      RunAllControlPass;
      RunGraphPass;
      RunSliderChangePass;
    end;

    Measure('Editor panel repaint (children visible)', PanelPasses, 0);

    // Isolate the panel's own background/paint path from child-control
    // invalidation. Visibility changes are deliberately outside the timer.
    HideEditorChildren;
    try
      for I := 1 to WarmupPasses do RunPanelPass;
      Measure('Editor panel repaint (children hidden)', PanelPasses, 7);
    finally
      RestoreEditorChildVisibility;
    end;

    // Keep one control class visible at a time while invalidating the parent
    // panel. This separates the cost of each child-control family from the
    // panel background and from the other child classes.
    ShowOnlyEditorGroup(1);
    try
      for I := 1 to WarmupPasses do RunPanelPass;
      Measure('Editor panel repaint (TECSlider only visible)', PanelPasses, 8);
    finally
      RestoreEditorChildVisibility;
    end;

    ShowOnlyEditorGroup(2);
    try
      for I := 1 to WarmupPasses do RunPanelPass;
      Measure('Editor panel repaint (TMaskEdit only visible)', PanelPasses, 9);
    finally
      RestoreEditorChildVisibility;
    end;

    ShowOnlyEditorGroup(3);
    try
      for I := 1 to WarmupPasses do RunPanelPass;
      Measure('Editor panel repaint (other controls only visible)', PanelPasses, 10);
    finally
      RestoreEditorChildVisibility;
    end;

    Measure('All TECSlider controls repaint', SliderPasses, 1);
    Measure('All direct editor controls repaint', ControlPasses, 2);
    Measure('All TMaskEdit controls repaint', SliderPasses, 5);
    Measure('Other direct controls repaint', SliderPasses, 6);
    Measure('Envelope graph rebuild + repaint', GraphPasses, 3);
    Measure('Synthetic slider changes + linked UI updates', SliderChangePasses, 4);

    RestoreEditorChildVisibility;
    RestoreSliderValues;
    Log.Add('Benchmark completed. All slider values and original editor child visibility states were restored; voice data, bank contents, and MIDI state were not changed.');
    LogName := HomeDir + 'paint-benchmark-' +
      FormatDateTime('yyyymmdd-hhnnss', Now) + '.log';
    Log.SaveToFile(LogName);
    ShowMessage('Paint benchmark completed.' + LineEnding +
      'Log saved to:' + LineEnding + LogName);
  except
    on E: Exception do
    begin
      try
        RestoreEditorChildVisibility;
      except
        Log.Add('WARNING: editor child visibility restoration also failed.');
      end;
      try
        RestoreSliderValues;
      except
        Log.Add('WARNING: slider restoration also failed.');
      end;
      Log.Add('BENCHMARK ERROR: ' + E.ClassName + ': ' + E.Message);
      try
        LogName := HomeDir + 'paint-benchmark-error-' +
          FormatDateTime('yyyymmdd-hhnnss', Now) + '.log';
        Log.SaveToFile(LogName);
      except
        // Preserve the original exception if even the diagnostic file fails.
      end;
      ShowMessage('Paint benchmark failed: ' + E.Message);
    end;
  end;
  Log.Free;
  FBenchmarkButton.Enabled := True;
end;

procedure TfrmMain.btDeleteVoiceDBClick(Sender: TObject);
begin
  if not Assigned(SQLProxy) then Exit;
  if MessageDlg('Confirm deletion of Voices database',
    'This operation is not reversible.' + #13#10 + 'Are you sure?',
    mtWarning, mbYesNo, 0) = mrYes then
  begin
    SQLProxy.CleanTable('VOICES');
    SQLProxy.Vacuum;
  end;
end;

procedure TfrmMain.btRandomizeClick(Sender: TObject);
var
  dtSgn, dtVal: integer;
begin
  Randomize;
  LoadingBank := True; //stop Live Preview while changing the complete voice
  BeginEditorUpdate;
  try
    M_MUL.Position := trunc((M_MUL.Max + 1) * Random);
    dtSgn := Random(2);
    dtVal := trunc((M_DT1.Max + 1) * Random);
    if dtSgn = 1 then dtVal := -dtVal;
    M_DT1.Position := dtVal;
    M_DT2.Position := trunc((M_DT2.Max + 1) * Random);
    M_SIN_TBL.Position := trunc((M_SIN_TBL.Max + 1) * Random);
    M_AM_EN.Position := trunc((M_AM_EN.Max + 1) * Random);

    M_AR.Position := max(30, trunc((M_AR.Max + 1) * Random));
    M_D1R.Position := trunc((M_D1R.Max + 1) * Random);
    M_D1L.Position := trunc((M_D1L.Max + 1) * Random);
    M_D2R.Position := trunc((M_D2R.Max + 1) * Random);
    M_RR.Position := trunc((M_RR.Max + 1) * Random);
    M_SRR.Position := trunc((M_SRR.Max + 1) * Random);
    M_RKS.Position := trunc((M_RKS.Max + 1) * Random);
    M_LKS_LO.Position := trunc((M_LKS_LO.Max + 1) * Random);
    M_LKS_HI.Position := trunc((M_LKS_HI.Max + 1) * Random);
    M_FB.Position := trunc((M_FB.Max + 1) * Random);
    M_TL.Position := trunc((M_TL.Max + 1) * Random);

    C_MUL.Position := trunc((C_MUL.Max + 1) * Random);
    dtSgn := trunc(Random);
    dtVal := trunc((C_DT1.Max + 1) * Random);
    if dtSgn > 0 then dtVal := -dtVal;
    C_DT1.Position := dtVal;
    C_DT2.Position := trunc((C_DT2.Max + 1) * Random);
    C_SIN_TBL.Position := trunc((C_SIN_TBL.Max + 1) * Random);
    C_AM_EN.Position := trunc((C_AM_EN.Max + 1) * Random);

    C_AR.Position := max(30, trunc((C_AR.Max + 1) * Random));
    C_D1R.Position := trunc((C_D1R.Max + 1) * Random);
    C_D1L.Position := trunc((C_D1L.Max + 1) * Random);
    C_D2R.Position := trunc((C_D2R.Max + 1) * Random);
    C_RR.Position := trunc((C_RR.Max + 1) * Random);
    C_SRR.Position := trunc((C_SRR.Max + 1) * Random);
    C_RKS.Position := trunc((C_RKS.Max + 1) * Random);
    C_LKS_LO.Position := trunc((C_LKS_LO.Max + 1) * Random);
    C_LKS_HI.Position := trunc((C_LKS_HI.Max + 1) * Random);
    C_TL.Position := 90;

    PMS.Position := trunc((PMS.Max + 1) * Random);
    AMS.Position := trunc((AMS.Max + 1) * Random);
    VDT.Position := trunc((VDT.Max + 1) * Random);
    V.Position := trunc((V.Max + 1) * Random);

    RequestGraphRefresh;
  finally
    try
      EndEditorUpdate;
    finally
      LoadingBank := False;
    end;
  end;

  // Preserve the original single final Live Preview trigger.
  S.Position := trunc((S.Max + 1) * Random);
end;

procedure TfrmMain.alBankClick(Sender: TObject);
begin
  LoadingBank := True;
  //Save editor state to the current bank before changing bank
  GUIToVoice(CurrentBank);
  CurrentBank := (Sender as TAdvLed).Tag;
  //Change bank
  VoiceToGUI(CurrentBank);
  LoadingBank := False;
  frmVMEM_View.ShowModal;
  //after close
  if untVMEM_View.SaveToBank <> 0 then
    //zero means the form is closed without click on Save to Bank X
  begin
    if Assigned(untVMEM_View.TmpVoice) then
    begin
      CurrentBank := untVMEM_View.SaveToBank;
      FBank.SetVoice(CurrentBank, untVMEM_View.TmpVoice);
      FBank.SetVoiceName(CurrentBank, copy(untVMEM_View.VoiceName,
        10, Length(untVMEM_View.VoiceName) - 10));
      VoiceToGUI(CurrentBank);
      LEDYellow(CurrentBank);
    end;
  end;
end;

procedure TfrmMain.StopMidiInput;
begin
  FreeAndNil(FMidiReader);
  FMidiInInt := -1;
  FMidiIn := '';
end;

procedure TfrmMain.CloseMidiOutput;
begin
  if Assigned(FMidiOutput) then FMidiOutput.Close;
  FMidiOutInt := -1;
  FMidiOut := '';
end;

procedure TfrmMain.RefreshMidiDevices;
begin
  StopMidiInput;
  CloseMidiOutput;
  FreeAndNil(FMidiOutput);
  FreeAndNil(FMidiDevices);
  cbMidiIn.Items.Clear;
  cbMidiOut.Items.Clear;

  FMidiDevices := TMidiDeviceEnumerator.Create(FMidiBackend);
  cbMidiIn.Items.Assign(FMidiDevices.Inputs);
  cbMidiOut.Items.Assign(FMidiDevices.Outputs);

  if FMidiDevices.LastError <> '' then
    if Assigned(frmMIDILog) then
      frmMIDILog.InLog('MIDI device enumeration: ' + FMidiDevices.LastError);

  if MidiBackendAvailable(FMidiBackend) then
  begin
    FMidiOutput := TMidiOutputTransport.Create(FMidiBackend);
    FMidiOutput.Refresh;
  end;
end;

procedure TfrmMain.OnMidiInputError(const AMessage: string);
begin
  if Assigned(frmMIDILog) then frmMIDILog.InLog('MIDI input error: ' + AMessage);
end;

function TfrmMain.SendMidiSysEx(const AStream: TMemoryStream): TPmError;
begin
  if FMidiOutInt < 0 then
  begin
    FLastMidiError := 'No MIDI output selected';
    Exit(pmInvalidDeviceId);
  end;
  if Assigned(FMidiOutput) and FMidiOutput.SendSysEx(AStream) then
  begin
    Result := pmNoError;
    FLastMidiError := '';
  end
  else
  begin
    Result := pmHostError;
    if Assigned(FMidiOutput) then FLastMidiError := FMidiOutput.ErrorText
    else FLastMidiError := 'MIDI output transport is not available';
  end;
end;

procedure TfrmMain.SendMidiShort(AStatus, AData1, AData2: Byte);
begin
  if FMidiOutInt < 0 then Exit;
  if (not Assigned(FMidiOutput)) or
    (not FMidiOutput.SendShort(AStatus, AData1, AData2)) then
  begin
    if Assigned(FMidiOutput) then FLastMidiError := FMidiOutput.ErrorText
    else FLastMidiError := 'MIDI output transport is not available';
  end
  else FLastMidiError := '';
end;

procedure TfrmMain.cbMidiBackendChange(Sender: TObject);
begin
  Unused(Sender);
  if FLoadingMidiSettings then Exit;
  FMidiBackend := MidiBackendFromName(cbMidiBackend.Text);
  FMidiInInt := -1;
  FMidiOutInt := -1;
  cbMidiIn.ItemIndex := -1;
  cbMidiOut.ItemIndex := -1;
  RefreshMidiDevices;
end;

procedure TfrmMain.btRefreshMidiClick(Sender: TObject);
var
  OldInput, OldOutput: string;
begin
  OldInput := FMidiIn;
  OldOutput := FMidiOut;
  RefreshMidiDevices;
  cbMidiIn.ItemIndex := cbMidiIn.Items.IndexOf(OldInput);
  if cbMidiIn.ItemIndex >= 0 then cbMidiInChange(Self);
  cbMidiOut.ItemIndex := cbMidiOut.Items.IndexOf(OldOutput);
  if cbMidiOut.ItemIndex >= 0 then cbMidiOutChange(Self);
end;

procedure TfrmMain.cbMidiInChange(Sender: TObject);
var
  DeviceID: TPmDeviceID;
begin
  Unused(Sender);
  StopMidiInput;
  if cbMidiIn.ItemIndex < 0 then Exit;

  FMidiIn := cbMidiIn.Text;
  FMidiInInt := cbMidiIn.ItemIndex;
  if FMidiBackend = mibPortMidi then
  begin
    if Assigned(FMidiDevices) then
      DeviceID := FMidiDevices.PortMidiInputDeviceID(FMidiInInt)
    else
      DeviceID := pmNoDevice;
  end
  else
    DeviceID := -1;

  FMidiReader := TMidiInputReader.Create(FMidiBackend, FMidiInInt, DeviceID,
    @Self.OnMidiInData, @Self.OnSysExData, @Self.OnMidiInputError);
  if FMidiReader.StartAndWait then
  begin
    if Assigned(frmMIDILog) then frmMIDILog.InLog('Opened ' + cbMidiBackend.Text + ' input: ' + FMidiIn);
  end
  else
  begin
    if Assigned(frmMIDILog) then frmMIDILog.InLog('Could not open MIDI input: ' + FMidiReader.ErrorText);
    FreeAndNil(FMidiReader);
    FMidiInInt := -1;
    cbMidiIn.ItemIndex := -1;
  end;
end;

procedure TfrmMain.cbMidiOutChange(Sender: TObject);
begin
  Unused(Sender);
  CloseMidiOutput;
  if cbMidiOut.ItemIndex < 0 then Exit;
  FMidiOut := cbMidiOut.Text;
  FMidiOutInt := cbMidiOut.ItemIndex;
  if (not Assigned(FMidiOutput)) or (not FMidiOutput.Open(FMidiOutInt)) then
  begin
    if Assigned(FMidiOutput) then FLastMidiError := FMidiOutput.ErrorText
    else FLastMidiError := 'MIDI output transport is not available';
    if Assigned(frmMIDILog) then frmMIDILog.OutLog('Could not open MIDI output: ' + FLastMidiError);
    FMidiOutInt := -1;
    cbMidiOut.ItemIndex := -1;
    Exit;
  end;
  if Assigned(frmMIDILog) then frmMIDILog.OutLog('Opened ' + cbMidiBackend.Text + ' output: ' + FMidiOut);
end;

procedure TfrmMain.cbShowLogChange(Sender: TObject);
begin
  if cbShowLog.Checked then
    frmMIDILog.Show
  else
    frmMIDILog.Close;
end;

procedure TfrmMain.C_LKSChange(Sender: TObject);
begin
  gbLKS.Caption := 'LKS Carrier';
  ilLKS_HI.GetBitmap(trunc(C_LKS_HI.Position), imLKS_HI.Picture.Bitmap);
  ilLKS_LO.GetBitmap(trunc(C_LKS_LO.Position), imLKS_LO.Picture.Bitmap);
  SliderLinkedEdit(Sender);
end;

procedure TfrmMain.edSlotChange(Sender: TObject);
begin
  (Sender as TLabeledEdit).Hint := (Sender as TLabeledEdit).Text;
end;

procedure TfrmMain.edSlotEditingDone(Sender: TObject);
begin
  FBank.SetVoiceName((Sender as TLabeledEdit).Tag, (Sender as TLabeledEdit).Text);
end;

procedure TfrmMain.edSlotDragDrop(Sender, Source: TObject; X, Y: integer);
var
  dmp: TMemoryStream;
  i: integer;
begin
  Unused(X, Y);
  if Source = lbFiles then
  begin
    if lbFiles.ItemIndex = -1 then exit;
    dmp := TMemoryStream.Create;
    try
      FTmpBank.AppendSysExBankToStream(dmp);
      if not FBank.LoadBankFromStream(dmp, 0) then
      begin
        ShowMessage('The selected bank could not be loaded. The current bank was not changed.');
        Exit;
      end;
      for i := 1 to 5 do
      begin
        LEDGreen(i);
        FBank.SetVoiceName(i, FTmpBank.GetVoiceName(i));
      end;
      edSlot01.Text := FBank.GetVoiceName(1);
      edSlot02.Text := FBank.GetVoiceName(2);
      edSlot03.Text := FBank.GetVoiceName(3);
      edSlot04.Text := FBank.GetVoiceName(4);
      edSlot05.Text := FBank.GetVoiceName(5);
      VoiceToGUI(1);
      LEDGreen(1);
    finally
      dmp.Free;
    end;
  end;

  if Source = lbVoices then
  begin
    if (lbVoices.ItemIndex = -1) or (lbFiles.ItemIndex = -1) then Exit;
    //FTmpVoice.InitVoice;
    FTmpBank.GetVoice(lbVoices.ItemIndex + 1, FTmpVoice);
    FBank.SetVoice((Sender as TLabeledEdit).Tag, FTmpVoice);
    FBank.SetVoiceName((Sender as TLabeledEdit).Tag,
      FTmpBank.GetVoiceName(lbVoices.ItemIndex + 1));
    (Sender as TLabeledEdit).Text :=
      FBank.GetVoiceName((Sender as TLabeledEdit).Tag);
    LEDGreen((Sender as TLabeledEdit).Tag);
    VoiceToGUI((Sender as TLabeledEdit).Tag);
    LEDGreen((Sender as TLabeledEdit).Tag);
  end;

  if Source = sgDB then
  begin
    if not Assigned(SQLProxy) then Exit;
    dmp := TMemoryStream.Create;
    SQLProxy.GetVoice(sgDB.Cells[1, dragItem], dmp);
    FTmpVoice.Load_VMEM_FromStream(dmp, 0);
    if FBank.SetVoice((Sender as TLabeledEdit).Tag, FTmpVoice) then
    begin
      FBank.SetVoiceName((Sender as TLabeledEdit).Tag, sgDB.Cells[0, dragItem]);
      (Sender as TLabeledEdit).Text :=
        FBank.GetVoiceName((Sender as TLabeledEdit).Tag);
      LEDGreen((Sender as TLabeledEdit).Tag);
      VoiceToGUI((Sender as TLabeledEdit).Tag);
      LEDGreen((Sender as TLabeledEdit).Tag);
    end;
    dmp.Free;
  end;
end;

procedure TfrmMain.edSlotDragOver(Sender, Source: TObject; X, Y: integer;
  State: TDragState; var Accept: boolean);
begin
  Unused(Source, State);
  Unused(X, Y);
  if (Sender = lbFiles) and (dragItem <> -1) then Accept := True;
  if (Sender = lbVoices) and (dragItem <> -1) then Accept := True;
  if (Sender = sgDB) and (dragItem <> -1) then Accept := True;
end;

procedure TfrmMain.FillFilesList(aFolder: string);
var
  sl: TStringList;
begin
  sl := TStringList.Create;
  FindSYX(IncludeTrailingPathDelimiter(aFolder), sl);
  FindImportable(IncludeTrailingPathDelimiter(aFolder), sl);
  lbFiles.Items.Clear;
  lbFiles.Items.AddStrings(sl);
  sl.Free;
end;

procedure TfrmMain.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  Unused(CloseAction);
  StopMidiInput;
  CloseMidiOutput;
  FreeAndNil(FMidiOutput);
  FreeAndNil(FMidiDevices);
  FreeAndNil(FCriticalSection);
  FTmpVoice.Free;
  FEditVoice.Free;
  FTmpBank.Free;
  FBank.Free;
  FreeAndNil(SQLProxy);
  compList.Free;
end;

procedure TfrmMain.FormCloseQuery(Sender: TObject; var CanClose: boolean);
var
  ini: TMiniINIFile;
begin
  CanClose := False;
  try
    ini := TMiniINIFile.Create;
    ini.LoadFromFile(HomeDir + 'settings.ini');
    ini.WriteString('MIDIBackend', cbMidiBackend.Text);
    if cbMIDIIn.ItemIndex <> -1 then
      ini.WriteString('MIDIInput', cbMidiIn.Text);
    if cbMidiOut.ItemIndex <> -1 then
      ini.WriteString('MIDIOutput', cbMidiOut.Text);
    ini.WriteString('LastSysExOpenDir', LastSysExOpenDir);
    ini.WriteString('LastSysExSaveDir', LastSysExSaveDir);
    ini.WriteString('LastSysEx', LastSysEx);
    ini.WriteInteger('FontSize', frmMain.Font.Height);
    ini.WriteInteger('PopUpDuration', PopUpDuration);
    ini.WriteInteger('PanelPosition1', pcFilesDatabase.Width);
    ini.WriteInteger('PanelPosition2', pnFileManager.Width);
    ini.WriteInteger('PanelPosition3', frmMain.Width);
    ini.SaveToFile(HomeDir + 'settings.ini');
    FBank.SaveBankToSysExFile(HomeDir + 'lastState.syx');
    SaveVoiceNames(HomeDir + 'lastState.syx');
  finally
    ini.Free;
  end;
  StopMidiInput;
  CloseMidiOutput;
  CanClose := True;
end;

procedure TfrmMain.FormCreate(Sender: TObject);
var
  i: integer;
  ini: TMiniINIFile;
begin
  FCriticalSection := SyncObjs.TCriticalSection.Create;
  CurrentBank := 1;
  LoadingBank := False;
  frmMain.FormStyle := fsNormal;
  //something in Lazarus changes the lfm file and puts fsStayOnTop
  HomeDir := IncludeTrailingPathDelimiter(IncludeTrailingPathDelimiter(GetUserDir) +
    'PSS Revive');
  if not DirectoryExists(HomeDir) then CreateDir(HomeDir);
  FTmpVoice := TPSSx80VoiceContainer.Create;
  FEditVoice := TPSSx80VoiceContainer.Create;
  FTmpBank := TPSSx80BankContainer.Create;
  FBank := TPSSx80BankContainer.Create;
  FTmpVoice.InitVoice;
  FTmpBank.InitBank;
  FBank.InitBank;

  for i := 1 to 5 do
  begin
    TLabeledEdit(FindComponent(Format('edSlot%.2d', [i]))).Text :=
      FBank.GetVoiceName(i);
    LEDGreen(i);
  end;

  for i := 1 to 36 do
  begin
    if (i <> 4) and (i <> 20) then
    begin
      TMaskEdit(FindComponent('MaskEdit' + IntToStr(i))).EditMask := '##;1; ';
      TMaskEdit(FindComponent('MaskEdit' + IntToStr(i))).AutoSelect := False;
    end;
  end;

  pcFilesDatabase.ActivePage := tsFiles;

  // Add the diagnostic button without changing the streamed form layout.
  FBenchmarkButton := TToolButton.Create(Self);
  FBenchmarkButton.Parent := tbBank;
  FBenchmarkButton.Style := tbsButton;
  FBenchmarkButton.Width := 90;
  FBenchmarkButton.Caption := 'Paint test';
  tbBank.ShowCaptions := True;
  tbbtSaveBank.Caption := 'Save bank';
  tbStoreToDB.Caption := 'Add to DB';
  FBenchmarkButton.Hint := 'Run GUI repaint benchmark and save a diagnostic log';
  FBenchmarkButton.ShowHint := True;
  FBenchmarkButton.OnClick := @PaintBenchmarkClick;

  FMidiInInt := -1;
  FMidiOutInt := -1;
  FMidiIn := '';
  FMidiOut := '';
  FMidiReader := nil;
  FMidiOutput := nil;
  FMidiDevices := nil;
  FLoadingMidiSettings := False;
  FLastMidiError := '';

  // Database support is optional. Probe the SQLite runtime before creating
  // SQLDB objects so a missing sqlite3 runtime never prevents the editor
  // itself from starting.
  DBName := HomeDir + 'PSSSysExDB.sqlite';
  SQLProxy := nil;
  if SQLiteLibraryAvailable then
  begin
    try
      SQLProxy := TSQLProxy.Create;
      SQLProxy.DbFileName := DBName;
      SQLProxy.Connect;
      SQLProxy.CreateTables;
    except
      on E: Exception do
      begin
        FreeAndNil(SQLProxy);
        DisableDatabaseFeatures('SQLite could not be initialized: ' + E.Message);
      end;
    end;
  end
  else
    DisableDatabaseFeatures('SQLite runtime library was not found.');

  sgDB.RowCount := 1;

  //stringgrid sgDB list of changed rows
  compList := TStringList.Create;
  compList.Sorted := True;
  compList.Duplicates := dupIgnore;
  lastSelectedRow := -1;
  sgDB.FastEditing := False;

  LastSysExOpenDir := '';
  LastSysExSaveDir := '';
  LastSysEx := '';

  lastClickedFile := -1;

  ilLKS_HI.GetBitmap(16, imLKS_HI.Picture.Bitmap);
  ilLKS_LO.GetBitmap(16, imLKS_LO.Picture.Bitmap);

  try
    ini := TMiniINIFile.Create;
    ini.LoadFromFile(HomeDir + 'settings.ini');

    // Populate only backends whose shared libraries are present and usable.
    FLoadingMidiSettings := True;
    cbMidiBackend.Items.Clear;
    if MidiBackendAvailable(mibPortMidi) then cbMidiBackend.Items.Add(MidiBackendDisplayName(mibPortMidi));
    if MidiBackendAvailable(mibRtMidi) then cbMidiBackend.Items.Add(MidiBackendDisplayName(mibRtMidi));
    if MidiBackendAvailable(mibAlsa) then cbMidiBackend.Items.Add(MidiBackendDisplayName(mibAlsa));
    if MidiBackendAvailable(mibCoreMidi) then cbMidiBackend.Items.Add(MidiBackendDisplayName(mibCoreMidi));
    if MidiBackendAvailable(mibJack) then cbMidiBackend.Items.Add(MidiBackendDisplayName(mibJack));
    cbMidiBackend.Enabled := cbMidiBackend.Items.Count > 0;
    btRefreshMidi.Enabled := cbMidiBackend.Items.Count > 0;
    if cbMidiBackend.Items.Count = 0 then
      lbMidiBackend.Caption := 'No MIDI backend available';
    i := cbMidiBackend.Items.IndexOf(ini.ReadString('MIDIBackend', 'PortMidi'));
    if (i < 0) and (cbMidiBackend.Items.Count > 0) then i := 0;
    cbMidiBackend.ItemIndex := i;
    if i >= 0 then
      FMidiBackend := MidiBackendFromName(cbMidiBackend.Text)
    else
      FMidiBackend := mibPortMidi;
    FLoadingMidiSettings := False;
    RefreshMidiDevices;

    cbMidiIn.ItemIndex := cbMidiIn.Items.IndexOf(ini.ReadString('MIDIInput', ''));
    if cbMidiIn.ItemIndex <> -1 then
      cbMidiInChange(Self);

    cbMidiOut.ItemIndex := cbMidiOut.Items.IndexOf(ini.ReadString('MIDIOutput', ''));
    if cbMidiOut.ItemIndex <> -1 then
      cbMidiOutChange(Self);
    LastSysExOpenDir := ini.ReadString('LastSysExOpenDir', '');
    LastSysExSaveDir := ini.ReadString('LastSysExSaveDir', '');
    LastSysEx := ini.ReadString('LastSysEx', '');
    frmMain.Font.Height := ini.ReadInteger('FontSize', 11);
    PopUpDuration := ini.ReadInteger('PopUpDuration', 2);
    sePopUpDur.Value := PopUpDuration;
    seFontSize.Value := frmMain.Font.Height;
    pcFilesDatabase.Width := ini.ReadInteger('PanelPosition1', 680);
    pnFileManager.Width := ini.ReadInteger('PanelPosition2', 360);
    frmMain.Width := ini.ReadInteger('PanelPosition3', 1490);
    if DirectoryExists(LastSysExOpenDir) then
    begin
      SelectSysExDirectoryDialog1.InitialDir := LastSysExOpenDir;
      edbtSelSysExDir.Text := ShortenFileName(LastSysExOpenDir);
      FillFilesList(LastSysExOpenDir);
    end;
    if DirectoryExists(LastSysExSaveDir) then
      SaveBankDialog1.InitialDir := LastSysExSaveDir;
    if lbFiles.Items.IndexOf(LastSysEx) <> -1 then
    begin
      lbFiles.ItemIndex := lbFiles.Items.IndexOf(LastSysEx);
      if FileExists(LastSysExOpenDir + LastSysEx) then
        OpenSysEx(LastSysExOpenDir + LastSysEx);
    end;

    LoadLastStateBank;
    LoadingBank := True;
    VoiceToGUI(CurrentBank);
    LoadingBank := False;
    lbFilesClick(Self);
  finally
    ini.Free;
  end;
  mmInfo.Lines.Add('PSS Revive version ' + GetFileVersion);
  mmInfo.Lines.Add('');
  mmInfo.Lines.Add('Built for ' + GetTargetInfo);
  mmInfo.Lines.Add('Compiler ' + GetCompilerInfo + ' on ' + GetCompiledDate);
  mmInfo.Lines.Add('Widgetset ' + GetLCLVersion + ' and ' + GetWidgetset);
end;

procedure TfrmMain.imLKS_LOClick(Sender: TObject);
begin
  if gbLKS.Caption = 'LKS Modulator' then
  begin
    gbLKS.Caption := 'LKS Carrier';
    ilLKS_HI.GetBitmap(trunc(C_LKS_HI.Position), imLKS_HI.Picture.Bitmap);
    ilLKS_LO.GetBitmap(trunc(C_LKS_LO.Position), imLKS_LO.Picture.Bitmap);
  end
  else
  begin
    gbLKS.Caption := 'LKS Modulator';
    ilLKS_HI.GetBitmap(trunc(M_LKS_HI.Position), imLKS_HI.Picture.Bitmap);
    ilLKS_LO.GetBitmap(trunc(M_LKS_LO.Position), imLKS_LO.Picture.Bitmap);
  end;
end;

procedure TfrmMain.imLogoClick(Sender: TObject);
begin
  untVMEM_View.Editing := False;
  frmVMEM_View.Show;
end;

procedure TfrmMain.LoadLastStateBank;
var
  dmp: TMemoryStream;
  i: integer;
  Itm: string;
  isBank: boolean;
begin
  isBank := False;
  Itm := HomeDir + 'lastState.syx';
  if FileExists(itm) then
  begin
    dmp := TMemoryStream.Create;
    dmp.LoadFromFile(itm);
    i := 0;
    if ContainsPSSx80Data(dmp, i, isBank) then
    begin
      if isBank and (i <> -1) then
      begin
        if FBank.LoadBankFromStream(dmp, i) then
        begin
          if LoadVoiceNames(itm) then
            for i := 1 to 5 do
              FBank.SetVoiceName(i, FTmpBank.GetVoiceName(i));
          for i := 1 to 5 do
          begin
            TLabeledEdit(FindComponent(Format('edSlot%.2d', [i]))).Text :=
              FBank.GetVoiceName(i);
          end;
        end
        else
          ShowMessage('The saved bank file is invalid or incomplete. The current bank was not changed.');
      end;
    end;
    dmp.Free;
  end;
end;

procedure TfrmMain.lbFilesClick(Sender: TObject);
var
  dbg: string;
  Itm: string;
  sLastClickedFile: string;
begin
  if lbFiles.ItemIndex <> -1 then
  begin
    lastClickedFile := lbFiles.ItemIndex;
    sLastClickedFile := lbFiles.Items[LastClickedFile];
    Itm := lbFiles.Items[lbFiles.ItemIndex];
    if (LowerCase(ExtractFileExt(itm)) = '.ved') or
      (LowerCase(ExtractFileExt(itm)) = '.lib') then
    begin
      if (LowerCase(ExtractFileExt(itm)) = '.ved') then
        itm := Ved2Syx(IncludeTrailingPathDelimiter(LastSysExOpenDir) + Itm);
      if (LowerCase(ExtractFileExt(itm)) = '.lib') then
        itm := BW2Syx(IncludeTrailingPathDelimiter(LastSysExOpenDir) + Itm);
      PopUp('Converting', PopUpDuration);
      FillFilesList(LastSysExOpenDir);
    end;
    if itm <> '' then
    begin
      LastSysEx := itm;
      dbg := IncludeTrailingPathDelimiter(LastSysExOpenDir) + Itm;
      lbVoices.Clear;
      OpenSysEx(dbg);
      if LowerCase(ExtractFileExt(dbg)) = '.mbk' then
      begin
        PopUp('Converting', PopUpDuration);
        FTmpBank.SaveBankToSysExFile(ChangeFileExt(dbg, '.syx'));
        FillFilesList(LastSysExOpenDir);
      end;
      if lbFiles.Items.IndexOf(sLastClickedFile) <> -1 then
        lbFiles.ItemIndex := lbFiles.Items.IndexOf(sLastClickedFile);
      LastClickedFile := lbFiles.ItemIndex;
    end;
  end;
end;

procedure TfrmMain.lbFilesDblClick(Sender: TObject);
var
  dbg: string;
  Itm: string;
  dmp: TMemoryStream;
  i: integer;
begin
  if lbFiles.ItemIndex <> -1 then
  begin
    lastClickedFile := lbFiles.ItemIndex;
    Itm := lbFiles.Items[lbFiles.ItemIndex];
    LastSysEx := itm;
    dbg := IncludeTrailingPathDelimiter(LastSysExOpenDir) + Itm;
    lbVoices.Clear;
    OpenSysEx(dbg);
    if (lastClickedFile <> -1) and ((lastClickedFile) < lbFiles.Items.Count) then
      lbFiles.ItemIndex := lastClickedFile;

    dmp := TMemoryStream.Create;
    dmp.Clear;
    FTmpBank.AppendSysExBankToStream(dmp);
    FBank.LoadBankFromStream(dmp, 0);
    for i := 1 to 5 do
    begin
      LEDGreen(i);
      FBank.SetVoiceName(i, FTmpBank.GetVoiceName(i));
      TLabeledEdit(FindComponent(Format('edSlot%.2d', [i]))).Text :=
        FBank.GetVoiceName(i);
    end;
    VoiceToGUI(1);
    LEDGreen(1);
    dmp.Free;
  end;
end;

procedure TfrmMain.lbFilesStartDrag(Sender: TObject; var DragObject: TDragObject);
begin
  Unused(DragObject);
  if lbFiles.ItemIndex <> -1 then
    dragItem := lbFiles.ItemIndex;
end;

procedure TfrmMain.lbVoicesClick(Sender: TObject);
begin
  if (lbVoices.ItemIndex = -1) or (lbFiles.ItemIndex = -1) then Exit;
  FTmpBank.GetVoice(lbVoices.ItemIndex + 1, FTmpVoice);
  untVMEM_View.VoiceName := lbVoices.Items[lbVoices.ItemIndex];
  frmVMEM_View.FillSG(FTmpVoice.Get_VMEM_Params);
end;

procedure TfrmMain.lbVoicesStartDrag(Sender: TObject; var DragObject: TDragObject);
begin
  Unused(DragObject);
  if lbVoices.ItemIndex <> -1 then
    dragItem := lbVoices.ItemIndex;
end;

procedure TfrmMain.lnkCreditsClick(Sender: TObject);
begin
  OpenURL((Sender as TECLink).Hint);
end;

procedure TfrmMain.MaskEditLinkedEdit(Sender: TObject);
var
  i: integer;
  currVal: integer;
  minVal, maxVal: integer;
begin
  currVal := StrToIntDef(UTF8StringReplace(trim((Sender as TMaskEdit).Text),
    '_', '', [rfReplaceAll]), 0);

  for i := 0 to pnBankSlots.ControlCount - 1 do
    if (pnBankSlots.Controls[i].Tag = (Sender as TMaskEdit).Tag) and
      (pnBankSlots.Controls[i] is TECSlider) then
    begin
      minVal := trunc((pnBankSlots.Controls[i] as TECSlider).Min);
      maxVal := trunc((pnBankSlots.Controls[i] as TECSlider).Max);
      if currVal > maxVal then currVal := maxVal;
      if currVal < minVal then currVal := minVal;

      // A changed slider raises SliderChange, which performs the one and
      // only Live Preview transmission. Do not send a second copy here.
      (pnBankSlots.Controls[i] as TECSlider).Position := currVal;
      Break;
    end;

  // Also normalize the edit when the clamped value equals the current slider
  // position and therefore no slider change event is generated.
  (Sender as TMaskEdit).Text := IntToStr(currVal);
end;

procedure TfrmMain.M_LKSChange(Sender: TObject);
begin
  gbLKS.Caption := 'LKS Modulator';
  ilLKS_HI.GetBitmap(trunc(M_LKS_HI.Position), imLKS_HI.Picture.Bitmap);
  ilLKS_LO.GetBitmap(trunc(M_LKS_LO.Position), imLKS_LO.Picture.Bitmap);
  SliderLinkedEdit(Sender);
end;

procedure TfrmMain.SliderLinkedEdit(Sender: TObject);
var
  i: integer;
  voiceStream: TMemoryStream;
begin
  if not LoadingBank then LEDYellow(CurrentBank);
  for i := 0 to pnBankSlots.ControlCount - 1 do
    if (pnBankSlots.Controls[i].Tag = (Sender as TECSlider).Tag) and
      (pnBankSlots.Controls[i] is TMaskEdit) then
      (pnBankSlots.Controls[i] as TMaskEdit).Text :=
        IntToStr(Trunc(TECSlider(Sender).Position));
  if Sender = M_SIN_TBL then
    ilSIN_TBL.GetBitmap(trunc(M_SIN_TBL.Position), imM_SIN_TBL.Picture.Bitmap);
  if Sender = C_SIN_TBL then
    ilSIN_TBL.GetBitmap(trunc(C_SIN_TBL.Position), imC_SIN_TBL.Picture.Bitmap);

  if cbLivePreview.Checked and not LoadingBank then
  begin
    GUIToVoice(CurrentBank);
    if FMidiOutInt <> -1 then
    begin
      try
        voiceStream := TMemoryStream.Create;
        FEditVoice.SysExVoiceToStream(CurrentBank, voiceStream);
        frmMIDILog.OutLog('Live preview: ' + StreamToVCEDHex(voiceStream));
        SendMidiSysEx(voiceStream);
        SendMidiShort($C0, 99 + CurrentBank, 0);
      finally
        voiceStream.Free;
      end;
    end
    else
    begin
      ShowMessage('Please set-up the MIDI Output first');
      pcFilesDatabase.ActivePage := tsSettings;
    end;
  end;
end;

procedure TfrmMain.BeginEditorUpdate;
begin
  Inc(FEditorUpdateDepth);
end;

procedure TfrmMain.EndEditorUpdate;
begin
  if FEditorUpdateDepth <= 0 then Exit;
  Dec(FEditorUpdateDepth);
  if (FEditorUpdateDepth = 0) and FGraphRefreshPending then
  begin
    FGraphRefreshPending := False;
    RefreshGraph;
  end;
end;

procedure TfrmMain.RequestGraphRefresh;
begin
  if FEditorUpdateDepth > 0 then
    FGraphRefreshPending := True
  else
    RefreshGraph;
end;

procedure TfrmMain.SliderChange(Sender: TObject);
begin
  RequestGraphRefresh;
  SliderLinkedEdit(Sender);
end;

procedure TfrmMain.pnSlotClick(Sender: TObject);
begin
  LoadingBank := True;
  //Save editor state to the current bank before changing bank
  GUIToVoice(CurrentBank);
  CurrentBank := (Sender as TPanel).Tag;
  //Change bank
  VoiceToGUI(CurrentBank);
  LoadingBank := False;
end;

procedure TfrmMain.OpenSysEx(aName: string);
var
  dmp: TMemoryStream;
  i, j: integer;
  nr: integer;
  isBank: boolean;
  fName: string;
begin
  if aName = '' then exit;
  if FileExists(aName) then
  begin
    isBank := False;
    dmp := TMemoryStream.Create;
    dmp.LoadFromFile(aName);
    fName := ExtractFileNameWithoutExt(ExtractFileNameOnly(aName));
    i := 0;
    if ContainsPSSx80Data(dmp, i, isBank) then
    begin
      if (isBank = False) and (i <> -1) then
      begin
        for j := 1 to 5 do
        begin
          FBank.GetVoice(j, FTmpVoice);
          FTmpBank.SetVoice(j, FTmpVoice);
          FTmpBank.SetVoiceName(j, FBank.GetVoiceName(j));
        end;
        lbVoices.Items.Clear;
        lbVoices.Items.Add(fName);
        FTmpVoice.Load_VMEM_FromStream(dmp, i);
        untVMEM_View.VoiceName := fName;
        frmVMEM_View.FillSG(FTmpVoice.Get_VMEM_Params);
        FTmpVoice.SetVoiceName(fName);
        FTmpBank.SetVoice(1, FTmpVoice);
        FTmpBank.SetVoiceName(1, FTmpVoice.GetVoiceName);
      end;
      if isBank and (i <> -1) then
      begin
        lbVoices.Items.Clear;
        FTmpBank.LoadBankFromStream(dmp, i);
        for nr := 1 to 5 do
        begin
          if not LoadVoiceNames(aName) then    //from .ins files if any
            FTmpBank.SetVoiceName(nr, fName + ' ' + IntToStr(nr));
          lbVoices.Items.Add(FTmpBank.GetVoiceName(nr));
        end;
      end;
    end;
    dmp.Free;
  end;
end;

procedure TfrmMain.tbbtSendVoiceDumpClick(Sender: TObject);
var
  bankStream: TMemoryStream;
  err: TPmError;
begin
  if FMidiOutInt <> -1 then
  begin
    try
      bankStream := TMemoryStream.Create;
      FBank.SysExBankToStream(bankStream);
      frmMIDILog.OutLog('Send dump: ' + StreamToVCEDHex(bankStream));
      err := SendMidiSysEx(bankStream);
      if err = pmNoError then
      begin
        PopUp('Bank sent', PopUpDuration);
      end
      else
        PopUp('Bank sending failed!' + #13 + 'Error message:' +
          #13 + FLastMidiError, PopUpDuration);
    finally
      bankStream.Free;
    end;
  end
  else
  begin
    ShowMessage('Please set-up the MIDI Output first');
    pcFilesDatabase.ActivePage := tsSettings;
  end;
end;

procedure TfrmMain.SendSimpleMelody(aCh: integer);
const
  notes: array [0..8] of integer = (24, 36, 48, 60, 72, 84, 96, 108, 120);
var
  i: integer;
begin
  if FMidiOutInt <> -1 then
  begin
    if aCh < 1 then aCh := 1;
    if aCh > 16 then aCh := 16;
    aCh := aCh - 1;
    for i := 0 to 8 do
    begin
      SendMidiShort(144 + aCh, notes[i], 100);
      sleep(200);
      SendMidiShort(128 + aCh, notes[i], 0);
      sleep(50);
    end;
  end
  else
  begin
    ShowMessage('Please set-up the MIDI Output first');
    pcFilesDatabase.ActivePage := tsSettings;
  end;
end;

procedure TfrmMain.seFontSizeChange(Sender: TObject);
begin
  frmMain.Font.Height := seFontSize.Value;
  frmMain.Invalidate;
end;

procedure TfrmMain.sePopUpDurChange(Sender: TObject);
begin
  PopUpDuration := sePopUpDur.Value;
end;

procedure TfrmMain.sgDBBeforeSelection(Sender: TObject; aCol, aRow: integer);
var
  c: integer;
begin
  Unused(aCol);
  for c := 0 to 1 do
  begin
    if aRow < sgDB.RowCount then
    begin
      //sometimes aRow is greater than the row count
      compArray[c] := sgDB.Cells[c, aRow];
      lastSelectedRow := aRow;
    end;
  end;
end;

procedure TfrmMain.sgDBClick(Sender: TObject);
var
  ID: string;
  Row: integer;
  dmp: TMemoryStream;
  voiceStream: TMemoryStream;
begin
  if not Assigned(SQLProxy) then Exit;
  Row := sgDB.Row;
  if (cbAutoPreview.Checked) and (Row > 0) then
  begin
    try
      ID := sgDB.Cells[1, Row];
      dmp := TMemoryStream.Create;
      voiceStream := TMemoryStream.Create;
      SQLProxy.GetVoice(ID, dmp);
      FTmpVoice.Load_VMEM_FromStream(dmp, 0);
      FTmpVoice.SysExVoiceToStream(seAutoPreviewBank.Value, voiceStream);
      SendMidiSysEx(voiceStream);
      SendMidiShort($C0, 99 + seAutoPreviewBank.Value, 0);
      frmMIDILog.OutLog('DB Auto-preview: ' + StreamToVCEDHex(voiceStream));
    finally
      dmp.Free;
      voiceStream.Free;
    end;
  end;
end;

procedure TfrmMain.sgDBDragOver(Sender, Source: TObject; X, Y: integer;
  State: TDragState; var Accept: boolean);
begin
  Unused(State, X, Y);
  if Source = sgDB then Accept := False;
end;

procedure TfrmMain.sgDBEditingDone(Sender: TObject);
var
  chg: boolean;
  c: integer;
begin
  chg := False;
  if lastSelectedRow <> -1 then
  begin
    for c := 0 to 1 do
      if compArray[c] <> sgDB.Cells[c, lastSelectedRow] then chg := True;
    if chg then compList.Add(IntToStr(lastSelectedRow));
  end;
end;

procedure TfrmMain.sgDBStartDrag(Sender: TObject; var DragObject: TDragObject);
var
  P: TPoint;
  PCol, PRow: longint;
begin
  Unused(DragObject);
  P := Default(TPoint);
  GetCursorPos(P);
  with sgDB do
  begin
    P := ScreenToClient(P);
    MouseToCell(P.x, P.y, PCol, PRow);
  end;
  if PRow <> -1 then
    dragItem := PRow;
end;

procedure TfrmMain.tbbtCommitClick(Sender: TObject);
var
  i: integer;
  nr: integer;
  FName, FId: string;
begin
  if not Assigned(SQLProxy) then Exit;
  for i := 0 to compList.Count - 1 do
  begin
    nr := StrToInt(compList[i]);
    FName := sgDB.Cells[0, nr];
    FId := sgDB.Cells[1, nr];
    SQLProxy.Commit(FId, FName);
  end;
  compList.Clear;
end;

procedure TfrmMain.tbbtDelVoiceClick(Sender: TObject);
var
  FID, FName: string;
begin
  if not Assigned(SQLProxy) then Exit;
  if sgDB.Row > 0 then
  begin
    FID := sgDB.Cells[1, sgDB.Row];
    FName := sgDB.Cells[0, sgDB.Row];
    if MessageDlg('Delete confirmation', 'Are you sure you want to delete' +
      #13#10 + FName + ' from database?', mtConfirmation, mbYesNo, 0) = mrYes then
    begin
      SQLProxy.DeleteVoice(FID);
      SQLProxy.GUIGridRefresh(sgDB);
      compList.Clear;
    end;
  end;
end;

procedure TfrmMain.tbbtRefreshClick(Sender: TObject);
var
  vc: integer;
begin
  if not Assigned(SQLProxy) then Exit;
  if trim(tbSearch.Text) = '' then
    SQLProxy.GUIGridRefresh(sgDB)
  else
  begin
    SQLProxy.GUIGridRefreshFiltered(sgDB, tbSearch.Text);
  end;
  vc := SQLProxy.GetVoiceCount;
  compList.Clear;
  PopUp('Total voices:' + #13#10 + IntToStr(vc), PopUpDuration);
end;

procedure TfrmMain.tbbtSaveBankClick(Sender: TObject);
begin
  if SaveBankDialog1.Execute then
  begin
    FBank.SaveBankToSysExFile(SaveBankDialog1.FileName);
    SaveVoiceNames(SaveBankDialog1.FileName);
    LastSysExSaveDir := IncludeTrailingPathDelimiter(
      ExtractFileDir(SaveBankDialog1.FileName));
  end;
end;

procedure TfrmMain.VoiceToGUI(aVoiceNr: integer);
var
  dtSgn: integer;
  dtVal: integer;
  i: integer;
  PreviousLoadingBank: Boolean;
begin
  PreviousLoadingBank := LoadingBank;
  LoadingBank := True;
  BeginEditorUpdate;
  try
  //FBank.GetVoice(aVoiceNr, FEditVoice);    //just VMEM
  FEditVoice.Set_VCED_Params(FBank.GetVCED(aVoiceNr)); //VMEM and VCED
  untVMEM_View.VoiceName := 'Bank ' + IntToStr(CurrentBank) + ' - ' +
    FBank.GetVoiceName(aVoiceNr);
  untVMEM_View.Editing := True;
  frmVMEM_View.FillSG(FEditVoice.Get_VMEM_Params);

  LEDs(aVoiceNr);
  CurrentBank := aVoiceNr;

  M_MUL.Position := FEditVoice.Get_VCED_Params.M_MUL;
  dtSgn := FEditVoice.Get_VCED_Params.M_DT1 and 8;
  dtVal := FEditVoice.Get_VCED_Params.M_DT1 and 7;
  if dtSgn > 0 then dtVal := -dtVal;
  M_DT1.Position := dtVal;
  M_DT2.Position := FEditVoice.Get_VCED_Params.M_DT2;
  M_SIN_TBL.Position := FEditVoice.Get_VCED_Params.M_SIN_TBL;
  M_AM_EN.Position := FEditVoice.Get_VCED_Params.M_AM_EN;

  M_AR.Position := FEditVoice.Get_VCED_Params.M_AR;
  M_D1R.Position := FEditVoice.Get_VCED_Params.M_D1R;
  M_D1L.Position := FEditVoice.Get_VCED_Params.M_D1L;
  M_D2R.Position := FEditVoice.Get_VCED_Params.M_D2R;
  M_RR.Position := FEditVoice.Get_VCED_Params.M_RR;
  M_SRR.Position := FEditVoice.Get_VCED_Params.M_SRR;
  M_RKS.Position := FEditVoice.Get_VCED_Params.M_RKS;
  M_LKS_LO.Position := FEditVoice.Get_VCED_Params.M_LKS_LO;
  M_LKS_HI.Position := FEditVoice.Get_VCED_Params.M_LKS_HI;
  M_FB.Position := FEditVoice.Get_VCED_Params.M_FB;
  M_TL.Position := 99 - min(99, FEditVoice.Get_VCED_Params.M_TL);

  C_MUL.Position := FEditVoice.Get_VCED_Params.C_MUL;
  dtSgn := FEditVoice.Get_VCED_Params.C_DT1 and 8;
  dtVal := FEditVoice.Get_VCED_Params.C_DT1 and 7;
  if dtSgn > 0 then dtVal := -dtVal;
  C_DT1.Position := dtVal;
  C_DT2.Position := FEditVoice.Get_VCED_Params.C_DT2;
  C_SIN_TBL.Position := FEditVoice.Get_VCED_Params.C_SIN_TBL;
  C_AM_EN.Position := FEditVoice.Get_VCED_Params.C_AM_EN;

  C_AR.Position := FEditVoice.Get_VCED_Params.C_AR;
  C_D1R.Position := FEditVoice.Get_VCED_Params.C_D1R;
  C_D1L.Position := FEditVoice.Get_VCED_Params.C_D1L;
  C_D2R.Position := FEditVoice.Get_VCED_Params.C_D2R;
  C_RR.Position := FEditVoice.Get_VCED_Params.C_RR;
  C_SRR.Position := FEditVoice.Get_VCED_Params.C_SRR;
  C_RKS.Position := FEditVoice.Get_VCED_Params.C_RKS;
  C_LKS_LO.Position := FEditVoice.Get_VCED_Params.C_LKS_LO;
  C_LKS_HI.Position := FEditVoice.Get_VCED_Params.C_LKS_HI;
  C_TL.Position := 99 - min(99, FEditVoice.Get_VCED_Params.C_TL);

  PMS.Position := FEditVoice.Get_VCED_Params.PMS;
  AMS.Position := FEditVoice.Get_VCED_Params.AMS;
  VDT.Position := FEditVoice.Get_VCED_Params.VDT;
  V.Position := FEditVoice.Get_VCED_Params.V;
  S.Position := FEditVoice.Get_VCED_Params.S;

  for i := 0 to pnBankSlots.ControlCount - 1 do
    if (pnBankSlots.Controls[i] is TECSlider) then
      SliderLinkedEdit(pnBankSlots.Controls[i] as TECSlider);

  // Ensure the chart is refreshed once even when all slider values were
  // already equal to the values being loaded.
  RequestGraphRefresh;
  finally
    try
      EndEditorUpdate;
    finally
      LoadingBank := PreviousLoadingBank;
    end;
  end;
end;

procedure TfrmMain.GUIToVoice(aVoiceNr: integer);
var
  dtSgn: integer;
  dtVal: integer;
begin
  FEditVoice.FPSSx80_VCED_Params.M_MUL := trunc(M_MUL.Position);
  if M_DT1.Position < 0 then dtSgn := 8
  else
    dtSgn := 0;
  dtVal := abs(trunc(M_DT1.Position)) + dtSgn;
  FEditVoice.FPSSx80_VCED_Params.M_DT1 := dtVal;
  FEditVoice.FPSSx80_VCED_Params.M_DT2 := trunc(M_DT2.Position);
  FEditVoice.FPSSx80_VCED_Params.M_SIN_TBL := trunc(M_SIN_TBL.Position);
  FEditVoice.FPSSx80_VCED_Params.M_AM_EN := trunc(M_AM_EN.Position);
  FEditVoice.FPSSx80_VCED_Params.M_AR := trunc(M_AR.Position);
  FEditVoice.FPSSx80_VCED_Params.M_D1R := trunc(M_D1R.Position);
  FEditVoice.FPSSx80_VCED_Params.M_D1L := trunc(M_D1L.Position);
  FEditVoice.FPSSx80_VCED_Params.M_D2R := trunc(M_D2R.Position);
  FEditVoice.FPSSx80_VCED_Params.M_RR := trunc(M_RR.Position);
  FEditVoice.FPSSx80_VCED_Params.M_SRR := trunc(M_SRR.Position);
  FEditVoice.FPSSx80_VCED_Params.M_RKS := trunc(M_RKS.Position);
  FEditVoice.FPSSx80_VCED_Params.M_LKS_LO := trunc(M_LKS_LO.Position);
  FEditVoice.FPSSx80_VCED_Params.M_LKS_HI := trunc(M_LKS_HI.Position);
  FEditVoice.FPSSx80_VCED_Params.M_FB := trunc(M_FB.Position);
  FEditVoice.FPSSx80_VCED_Params.M_TL := 99 - trunc(M_TL.Position);

  FEditVoice.FPSSx80_VCED_Params.C_MUL := trunc(C_MUL.Position);
  if C_DT1.Position < 0 then dtSgn := 8
  else
    dtSgn := 0;
  dtVal := abs(trunc(C_DT1.Position)) + dtSgn;
  FEditVoice.FPSSx80_VCED_Params.C_DT1 := dtVal;
  FEditVoice.FPSSx80_VCED_Params.C_DT2 := trunc(C_DT2.Position);
  FEditVoice.FPSSx80_VCED_Params.C_SIN_TBL := trunc(C_SIN_TBL.Position);
  FEditVoice.FPSSx80_VCED_Params.C_AM_EN := trunc(C_AM_EN.Position);
  FEditVoice.FPSSx80_VCED_Params.C_AR := trunc(C_AR.Position);
  FEditVoice.FPSSx80_VCED_Params.C_D1R := trunc(C_D1R.Position);
  FEditVoice.FPSSx80_VCED_Params.C_D1L := trunc(C_D1L.Position);
  FEditVoice.FPSSx80_VCED_Params.C_D2R := trunc(C_D2R.Position);
  FEditVoice.FPSSx80_VCED_Params.C_RR := trunc(C_RR.Position);
  FEditVoice.FPSSx80_VCED_Params.C_SRR := trunc(C_SRR.Position);
  FEditVoice.FPSSx80_VCED_Params.C_RKS := trunc(C_RKS.Position);
  FEditVoice.FPSSx80_VCED_Params.C_LKS_LO := trunc(C_LKS_LO.Position);
  FEditVoice.FPSSx80_VCED_Params.C_LKS_HI := trunc(C_LKS_HI.Position);
  FEditVoice.FPSSx80_VCED_Params.C_TL := 99 - trunc(C_TL.Position);

  FEditVoice.FPSSx80_VCED_Params.PMS := trunc(PMS.Position);
  FEditVoice.FPSSx80_VCED_Params.AMS := trunc(AMS.Position);
  FEditVoice.FPSSx80_VCED_Params.VDT := trunc(VDT.Position);
  FEditVoice.FPSSx80_VCED_Params.V := trunc(V.Position);
  FEditVoice.FPSSx80_VCED_Params.S := trunc(S.Position);

  FEditVoice.Set_VMEM_Params(VCEDtoVMEM(FEditVoice.Get_VCED_Params));

  FBank.SetVoice(aVoiceNr, FEditVoice);
  LEDGreen(aVoiceNr);
end;

function TfrmMain.LoadVoiceNames(aSysExName: string): boolean;
var
  insName: string;
  insDir: string;
  sl: TStringList;
  i: integer;
begin
  Result := False;
  insName := ExtractFileNameWithoutExt(ExtractFileName(aSysExName)) + '.ins';
  insDir := IncludeTrailingPathDelimiter(ExtractFileDir(aSysExName));
  if FileExistsUTF8(insDir + insName) then
  begin
    sl := TStringList.Create;
    sl.LoadFromFile(insDir + insName);
    if sl.Count = 5 then
    begin
      for i := 1 to 5 do
        FTmpBank.SetVoiceName(i, sl[i - 1]);
      Result := True;
    end;
    sl.Free;
  end;
end;

function TfrmMain.SaveVoiceNames(aSysExName: string): boolean;
var
  insName: string;
  insDir: string;
  sl: TStringList;
  i: integer;
begin
  Result := False;
  insName := ExtractFileNameWithoutExt(ExtractFileName(aSysExName)) + '.ins';
  insDir := IncludeTrailingPathDelimiter(ExtractFileDir(aSysExName));
  sl := TStringList.Create;
  for i := 1 to 5 do
    sl.Add(FBank.GetVoiceName(i));
  try
    sl.SaveToFile(insDir + insName);
    Result := True;
  except
    on e: Exception do
      Result := False;
  end;
  sl.Free;
end;

procedure TfrmMain.RefreshGui;
begin
  SliderChange(M_AR);
  M_LKSChange(M_LKS_HI);
  C_LKSChange(C_LKS_HI);
end;

procedure TfrmMain.LEDs(aVoiceNr: integer);
begin
  case aVoiceNr of
    1: begin
      alBank1.Enabled := True;
      alBank1.State := lsOn;
      alBank2.Enabled := False;
      alBank2.State := lsOff;
      alBank3.Enabled := False;
      alBank3.State := lsOff;
      alBank4.Enabled := False;
      alBank4.State := lsOff;
      alBank5.Enabled := False;
      alBank5.State := lsOff;
    end;
    2: begin
      alBank1.Enabled := False;
      alBank1.State := lsOff;
      alBank2.Enabled := True;
      alBank2.State := lsOn;
      alBank3.Enabled := False;
      alBank3.State := lsOff;
      alBank4.Enabled := False;
      alBank4.State := lsOff;
      alBank5.Enabled := False;
      alBank5.State := lsOff;
    end;
    3: begin
      alBank1.Enabled := False;
      alBank1.State := lsOff;
      alBank2.Enabled := False;
      alBank2.State := lsOff;
      alBank3.Enabled := True;
      alBank3.State := lsOn;
      alBank4.Enabled := False;
      alBank4.State := lsOff;
      alBank5.Enabled := False;
      alBank5.State := lsOff;
    end;
    4: begin
      alBank1.Enabled := False;
      alBank1.State := lsOff;
      alBank2.Enabled := False;
      alBank2.State := lsOff;
      alBank3.Enabled := False;
      alBank3.State := lsOff;
      alBank4.Enabled := True;
      alBank4.State := lsOn;
      alBank5.Enabled := False;
      alBank5.State := lsOff;
    end;
    5: begin
      alBank1.Enabled := False;
      alBank1.State := lsOff;
      alBank2.Enabled := False;
      alBank2.State := lsOff;
      alBank3.Enabled := False;
      alBank3.State := lsOff;
      alBank4.Enabled := False;
      alBank4.State := lsOff;
      alBank5.Enabled := True;
      alBank5.State := lsOn;
    end;
    else
    begin
      alBank1.Enabled := False;
      alBank1.State := lsOff;
      alBank2.Enabled := False;
      alBank2.State := lsOff;
      alBank3.Enabled := False;
      alBank3.State := lsOff;
      alBank4.Enabled := False;
      alBank4.State := lsOff;
      alBank5.Enabled := False;
      alBank5.State := lsOff;
    end;
  end;
end;

procedure TfrmMain.LEDGreen(aVoiceNr: integer);
begin
  case aVoiceNr of
    1: alBank1.Kind := lkGreenLight;
    2: alBank2.Kind := lkGreenLight;
    3: alBank3.Kind := lkGreenLight;
    4: alBank4.Kind := lkGreenLight;
    5: alBank5.Kind := lkGreenLight;
  end;
end;

procedure TfrmMain.LEDYellow(aVoiceNr: integer);
begin
  case aVoiceNr of
    1: alBank1.Kind := lkYellowLight;
    2: alBank2.Kind := lkYellowLight;
    3: alBank3.Kind := lkYellowLight;
    4: alBank4.Kind := lkYellowLight;
    5: alBank5.Kind := lkYellowLight;
  end;
end;

end.
