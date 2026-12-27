unit midi_monitor_main;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls, ExtCtrls, ComCtrls, Dialogs,
  untPortMidiDyn, untPortMIDI, untRtMidiAPI, untMidiInputThread,
  PSSMidiTransport;

type
  TMidiMonitorForm = class(TForm)
  private
    FBackend: TMidiInputBackend;
    FInput: TMidiInputReader;
    FOutput: TMidiOutputTransport;
    FLeft, FRight: TPanel;
    FBackendBox, FInputBox, FOutputBox: TComboBox;
    FHexMemo, FIncomingMemo: TMemo;
    FSendButton, FStartButton, FStopButton, FRefreshButton: TButton;
    FStatus: TStatusBar;
    procedure BuildUI;
    procedure RefreshBackends;
    procedure RefreshPorts;
    procedure BackendChanged(Sender: TObject);
    procedure RefreshClick(Sender: TObject);
    procedure StartClick(Sender: TObject);
    procedure StopClick(Sender: TObject);
    procedure SendClick(Sender: TObject);
    procedure InputShort(const ADeviceIndex: Integer;
      const AStatus, AData1, AData2: Byte);
    procedure InputSysEx(const ADeviceIndex: Integer;
      const AStream: TMemoryStream);
    procedure InputError(const AMessage: string);
    procedure AppendIncoming(const S: string);
    function SelectedBackend: TMidiInputBackend;
    function DecodeHex(const S: string; out Data: TBytes;
      out ErrorText: string): Boolean;
    procedure StopInput;
    procedure CloseOutput;
  public
    constructor Create(TheOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  MidiMonitorForm: TMidiMonitorForm;

implementation

constructor TMidiMonitorForm.Create(TheOwner: TComponent);
begin
  inherited CreateNew(TheOwner, 1);
  Caption := 'PSS MIDI Monitor';
  Width := 1100;
  Height := 680;
  Position := poScreenCenter;
  BuildUI;
  RefreshBackends;
  RefreshPorts;
end;

destructor TMidiMonitorForm.Destroy;
begin
  StopInput;
  CloseOutput;
  inherited Destroy;
end;

procedure TMidiMonitorForm.BuildUI;
var
  TopPanel, LeftHeader, RightHeader, BottomPanel: TPanel;
  Splitter: TSplitter;
  L: TLabel;
begin
  TopPanel := TPanel.Create(Self);
  TopPanel.Parent := Self;
  TopPanel.Align := alTop;
  TopPanel.Height := 42;
  TopPanel.BevelOuter := bvNone;

  L := TLabel.Create(Self);
  L.Parent := TopPanel;
  L.Caption := 'Backend:';
  L.Left := 10;
  L.Top := 14;

  FBackendBox := TComboBox.Create(Self);
  FBackendBox.Parent := TopPanel;
  FBackendBox.Left := 78;
  FBackendBox.Top := 8;
  FBackendBox.Width := 245;
  FBackendBox.Style := csDropDownList;
  FBackendBox.OnChange := @BackendChanged;

  FRefreshButton := TButton.Create(Self);
  FRefreshButton.Parent := TopPanel;
  FRefreshButton.Caption := 'Refresh ports';
  FRefreshButton.SetBounds(335, 7, 105, 27);
  FRefreshButton.OnClick := @RefreshClick;

  FLeft := TPanel.Create(Self);
  FLeft.Parent := Self;
  FLeft.Align := alLeft;
  FLeft.Width := 490;
  FLeft.BevelOuter := bvNone;

  Splitter := TSplitter.Create(Self);
  Splitter.Parent := Self;
  Splitter.Align := alLeft;
  Splitter.Width := 6;

  FRight := TPanel.Create(Self);
  FRight.Parent := Self;
  FRight.Align := alClient;
  FRight.BevelOuter := bvNone;

  LeftHeader := TPanel.Create(Self);
  LeftHeader.Parent := FLeft;
  LeftHeader.Align := alTop;
  LeftHeader.Height := 76;
  LeftHeader.BevelOuter := bvNone;

  L := TLabel.Create(Self);
  L.Parent := LeftHeader;
  L.Caption := 'MIDI output:';
  L.Left := 8;
  L.Top := 8;
  FOutputBox := TComboBox.Create(Self);
  FOutputBox.Parent := LeftHeader;
  FOutputBox.SetBounds(8, 27, 465, 26);
  FOutputBox.Style := csDropDownList;

  FHexMemo := TMemo.Create(Self);
  FHexMemo.Parent := FLeft;
  FHexMemo.Align := alClient;
  FHexMemo.ScrollBars := ssBoth;
  FHexMemo.WordWrap := False;
  FHexMemo.Font.Name := 'Consolas';
  FHexMemo.Lines.Text := 'F0 7E 7F 06 01 F7';

  BottomPanel := TPanel.Create(Self);
  BottomPanel.Parent := FLeft;
  BottomPanel.Align := alBottom;
  BottomPanel.Height := 44;
  BottomPanel.BevelOuter := bvNone;
  FSendButton := TButton.Create(Self);
  FSendButton.Parent := BottomPanel;
  FSendButton.Caption := 'SEND';
  FSendButton.SetBounds(8, 7, 90, 29);
  FSendButton.OnClick := @SendClick;

  RightHeader := TPanel.Create(Self);
  RightHeader.Parent := FRight;
  RightHeader.Align := alTop;
  RightHeader.Height := 76;
  RightHeader.BevelOuter := bvNone;

  L := TLabel.Create(Self);
  L.Parent := RightHeader;
  L.Caption := 'MIDI input:';
  L.Left := 8;
  L.Top := 8;
  FInputBox := TComboBox.Create(Self);
  FInputBox.Parent := RightHeader;
  FInputBox.SetBounds(8, 27, 390, 26);
  FInputBox.Style := csDropDownList;

  FStartButton := TButton.Create(Self);
  FStartButton.Parent := RightHeader;
  FStartButton.Caption := 'Start';
  FStartButton.SetBounds(8, 48, 75, 25);
  FStartButton.OnClick := @StartClick;
  FStopButton := TButton.Create(Self);
  FStopButton.Parent := RightHeader;
  FStopButton.Caption := 'Stop';
  FStopButton.SetBounds(89, 48, 75, 25);
  FStopButton.OnClick := @StopClick;

  FIncomingMemo := TMemo.Create(Self);
  FIncomingMemo.Parent := FRight;
  FIncomingMemo.Align := alClient;
  FIncomingMemo.ReadOnly := True;
  FIncomingMemo.ScrollBars := ssBoth;
  FIncomingMemo.WordWrap := False;
  FIncomingMemo.Font.Name := 'Consolas';

  FStatus := TStatusBar.Create(Self);
  FStatus.Parent := Self;
  FStatus.SimplePanel := True;
  FStatus.SimpleText := 'Ready';
end;

procedure TMidiMonitorForm.RefreshBackends;
begin
  FBackendBox.Items.Clear;
  {$IFDEF WINDOWS}
  if PortMidiAvailable then
    FBackendBox.Items.Add('Windows Multimedia (PortMidi)');
  {$ELSE}
  if PortMidiAvailable then
    FBackendBox.Items.Add('PortMidi');
  {$ENDIF}
  if RtMidiAvailable then
    {$IFDEF WINDOWS}
    FBackendBox.Items.Add('RtMidi / Windows Multimedia (' + RtMidiVersion + ')');
  {$ELSE}
    FBackendBox.Items.Add('RtMidi (' + RtMidiVersion + ')');
  {$ENDIF}
  if FBackendBox.Items.Count > 0 then FBackendBox.ItemIndex := 0;
end;

function TMidiMonitorForm.SelectedBackend: TMidiInputBackend;
begin
  {$IFDEF WINDOWS}
  if (FBackendBox.ItemIndex = 0) and PortMidiAvailable then
    Exit(mibPortMidi);
  if (FBackendBox.Text <> '') and (Pos('RtMidi', FBackendBox.Text) = 1) then
    Exit(mibRtMidi);
  {$ELSE}
  if (FBackendBox.Text = 'PortMidi') then Exit(mibPortMidi);
  {$ENDIF}
  Result := mibRtMidi;
end;

procedure TMidiMonitorForm.BackendChanged(Sender: TObject);
begin
  RefreshPorts;
end;

procedure TMidiMonitorForm.RefreshClick(Sender: TObject);
begin
  RefreshBackends;
  RefreshPorts;
end;

procedure TMidiMonitorForm.RefreshPorts;
var
  D: TRtMidiHandle;
  N, I: Cardinal;
begin
  StopInput;
  CloseOutput;
  FInputBox.Items.Clear;
  FOutputBox.Items.Clear;
  if FBackendBox.ItemIndex < 0 then Exit;
  FBackend := SelectedBackend;
  if FBackend = mibPortMidi then
  begin
    MidiInput.Refresh;
    MidiOutput.Refresh;
    FInputBox.Items.Assign(MidiInput.Devices);
    FOutputBox.Items.Assign(MidiOutput.Devices);
  end
  else if RtMidiAvailable then
  begin
    D := rtmidi_in_create_default();
    try
      if (D <> nil) and (D^.Ptr <> nil) and RtMidiDeviceOK(D) then
      begin
        N := rtmidi_in_get_port_count(D);
        if RtMidiDeviceOK(D) and (N > 0) then
          for I := 0 to N - 1 do
            FInputBox.Items.Add(RtMidiPortName(D, I));
      end;
    finally
      if D <> nil then rtmidi_in_free(D);
    end;
    FOutput := TMidiOutputTransport.Create(mibRtMidi);
    FOutputBox.Items.Assign(FOutput.Devices);
    FreeAndNil(FOutput);
  end;
  if FInputBox.Items.Count > 0 then FInputBox.ItemIndex := 0;
  if FOutputBox.Items.Count > 0 then FOutputBox.ItemIndex := 0;
  FStatus.SimpleText := Format('%d input / %d output ports',
    [FInputBox.Items.Count, FOutputBox.Items.Count]);
end;

procedure TMidiMonitorForm.StopInput;
begin
  if FInput <> nil then
  begin
    FInput.StopAndWait;
    FreeAndNil(FInput);
  end;
end;

procedure TMidiMonitorForm.CloseOutput;
begin
  FreeAndNil(FOutput);
end;

procedure TMidiMonitorForm.StartClick(Sender: TObject);
var
  DeviceID: TPmDeviceID;
begin
  StopInput;
  if FInputBox.ItemIndex < 0 then
  begin
    FStatus.SimpleText := 'Select a MIDI input port first';
    Exit;
  end;
  FBackend := SelectedBackend;
  DeviceID := pmNoDevice;
  if FBackend = mibPortMidi then
    DeviceID := MidiInput.DeviceID(FInputBox.ItemIndex);
  FInput := TMidiInputReader.Create(FBackend, FInputBox.ItemIndex, DeviceID,
    @InputShort, @InputSysEx, @InputError);
  if not FInput.StartAndWait then
  begin
    FStatus.SimpleText := 'Input open failed: ' + FInput.ErrorText;
    FreeAndNil(FInput);
    Exit;
  end;
  FStatus.SimpleText := 'Listening on ' + FInputBox.Text;
end;

procedure TMidiMonitorForm.StopClick(Sender: TObject);
begin
  StopInput;
  FStatus.SimpleText := 'MIDI input stopped';
end;

procedure TMidiMonitorForm.AppendIncoming(const S: string);
begin
  FIncomingMemo.Lines.Add(FormatDateTime('hh:nn:ss.zzz', Now) + '  ' + S);
  if FIncomingMemo.Lines.Count > 10000 then
    FIncomingMemo.Lines.Delete(0);
end;

procedure TMidiMonitorForm.InputShort(const ADeviceIndex: Integer;
  const AStatus, AData1, AData2: Byte);
begin
  AppendIncoming(Format('%02X %02X %02X',
    [AStatus, AData1, AData2]));
end;

procedure TMidiMonitorForm.InputSysEx(const ADeviceIndex: Integer;
  const AStream: TMemoryStream);
var
  P: PByte;
  I: PtrInt;
  S: string;
begin
  if AStream = nil then Exit;
  P := PByte(AStream.Memory);
  S := 'SysEx (' + IntToStr(AStream.Size) + ' bytes):';
  for I := 0 to AStream.Size - 1 do
    S := S + Format(' %02X', [P[I]]);
  AppendIncoming(S);
end;

procedure TMidiMonitorForm.InputError(const AMessage: string);
begin
  AppendIncoming('ERROR: ' + AMessage);
end;

function TMidiMonitorForm.DecodeHex(const S: string; out Data: TBytes;
  out ErrorText: string): Boolean;
var
  Tokens: TStringList;
  I, V: Integer;
  Token: string;
begin
  Result := False;
  ErrorText := '';
  SetLength(Data, 0);
  Tokens := TStringList.Create;
  try
    ExtractStrings([' ', #9, #10, #13, ',', ';'], [], PChar(S), Tokens);
    if Tokens.Count = 0 then
    begin
      ErrorText := 'Enter hexadecimal MIDI bytes first';
      Exit;
    end;
    SetLength(Data, Tokens.Count);
    for I := 0 to Tokens.Count - 1 do
    begin
      Token := Trim(Tokens[I]);
      if (Length(Token) >= 2) and ((Copy(Token, 1, 2) = '0x') or
        (Copy(Token, 1, 2) = '0X')) then Delete(Token, 1, 2);
      if (Length(Token) < 1) or (Length(Token) > 2) or
        (not TryStrToInt('$' + Token, V)) or (V < 0) or (V > 255) then
      begin
        ErrorText := 'Invalid hex byte: ' + Tokens[I];
        Exit;
      end;
      Data[I] := Byte(V);
    end;
    Result := True;
  finally
    Tokens.Free;
  end;
end;

procedure TMidiMonitorForm.SendClick(Sender: TObject);
var
  Data: TBytes;
  Err: string;
  Stream: TMemoryStream;
  I, P, MsgLen: Integer;
  Status: Byte;
begin
  if not DecodeHex(FHexMemo.Text, Data, Err) then
  begin
    MessageDlg(Err, mtError, [mbOK], 0);
    Exit;
  end;
  if FOutputBox.ItemIndex < 0 then
  begin
    MessageDlg('Select a MIDI output port first', mtError, [mbOK], 0);
    Exit;
  end;
  FBackend := SelectedBackend;
  CloseOutput;
  FOutput := TMidiOutputTransport.Create(FBackend);
  if not FOutput.Open(FOutputBox.ItemIndex) then
  begin
    MessageDlg('Could not open MIDI output: ' + FOutput.ErrorText,
      mtError, [mbOK], 0);
    Exit;
  end;
  try
    P := 0;
    while P < Length(Data) do
    begin
      Status := Data[P];
      if Status = $F0 then
      begin
        I := P;
        while (I < Length(Data)) and (Data[I] <> $F7) do Inc(I);
        if I >= Length(Data) then
          raise Exception.Create('SysEx message is missing F7 terminator');
        Stream := TMemoryStream.Create;
        try
          Stream.WriteBuffer(Data[P], I - P + 1);
          Stream.Position := 0;
          if not FOutput.SendSysEx(Stream) then
            raise Exception.Create(FOutput.ErrorText);
        finally
          Stream.Free;
        end;
        P := I + 1;
      end
      else
      begin
        if Status < $80 then
          raise Exception.CreateFmt('Expected MIDI status byte at position %d', [P + 1]);
        if Status >= $F8 then MsgLen := 1
        else if (Status = $F1) or (Status = $F3) or
          ((Status and $F0) = $C0) or ((Status and $F0) = $D0) then MsgLen := 2
        else if Status = $F6 then MsgLen := 1
        else MsgLen := 3;
        if P + MsgLen > Length(Data) then
          raise Exception.Create('Incomplete MIDI message at end of sequence');
        if MsgLen = 1 then
        begin
          if not FOutput.SendShort(Status, 0, 0) then
            raise Exception.Create(FOutput.ErrorText);
        end
        else if MsgLen = 2 then
        begin
          if not FOutput.SendShort(Status, Data[P + 1], 0) then
            raise Exception.Create(FOutput.ErrorText);
        end
        else if not FOutput.SendShort(Status, Data[P + 1], Data[P + 2]) then
          raise Exception.Create(FOutput.ErrorText);
        Inc(P, MsgLen);
      end;
    end;
    FStatus.SimpleText := Format('Sent %d MIDI bytes', [Length(Data)]);
  except
    on E: Exception do MessageDlg('MIDI send failed: ' + E.Message,
      mtError, [mbOK], 0);
  end;
end;

end.
